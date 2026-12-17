-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_media.lua
--[[
    Villa sur l'île : la télé du salon et la chaîne hi-fi de la terrasse passent des vidéos YouTube, les mêmes pour tout le groupe.
    Le serveur ne garde que le numéro de la vidéo, l'heure de départ et la file d'attente ; chaque joueur la lit de son côté (cl_media.lua).
    État du groupe : m_<id> = { v = vidéo, t = titre, d = heure de départ, p = position en pause (-1 = lecture), n = dans la file },
    vol_<id> = volume, le même pour tout le monde.
    La chaîne hi-fi passe aussi des radios en direct : v = "radio:<id>".
]]
local V = SunsetVilla
V.FileMax = 20
V.VolumeDepart = 60
function V.VolumeMedia(id, g) return V.Lire(g, "vol_" .. id, V.VolumeDepart) end

-- Numéro d'une vidéo dans un lien YouTube, ou rien
function V.LireLien(txt)
    txt = string.Trim(tostring(txt or ""))
    if #txt > 300 then return end
    if string.match(txt, "^[%w_%-]+$") and #txt == 11 then return txt end
    if not string.find(string.lower(txt), "youtu", 1, true) then return end
    for _, motif in ipairs({ "[?&]v=([%w_%-]+)", "youtu%.be/([%w_%-]+)", "/shorts/([%w_%-]+)", "/live/([%w_%-]+)", "/embed/([%w_%-]+)" }) do
        local id = string.match(txt, motif)
        if id and #id == 11 then return id end
    end
end

-- Radios sans pub, lues par le moteur audio du jeu (donc aussi en 32 bits). Que du MP3 : l'AAC met près d'une minute à partir.
-- Vérifier les adresses : _outils/qg_dubai/radios.py
local FIP = "http://icecast.radiofrance.fr/fip"
V.Radios = {
    { id = "hiphop", nom = "Hip-hop", de = "FIP", url = FIP .. "hiphop-midfi.mp3" },
    { id = "electro", nom = "Électro", de = "FIP", url = FIP .. "electro-midfi.mp3" },
    { id = "groove", nom = "R'n'B, funk", de = "FIP", url = FIP .. "groove-midfi.mp3" },
    { id = "reggae", nom = "Reggae", de = "FIP", url = FIP .. "reggae-midfi.mp3" },
    { id = "pop", nom = "Pop", de = "Radio Swiss Pop", url = "http://stream.srg-ssr.ch/m/rsp/mp3_128" },
    { id = "rock", nom = "Rock", de = "FIP", url = FIP .. "rock-midfi.mp3" },
    { id = "francais", nom = "Francophone", de = "FIP", url = FIP .. "sacrefrancais-midfi.mp3" },
    { id = "cultes", nom = "Titres cultes", de = "FIP", url = FIP .. "cultes-midfi.mp3" },
    { id = "nouveautes", nom = "Nouveautés", de = "FIP", url = FIP .. "nouveautes-midfi.mp3" },
    { id = "jazz", nom = "Jazz", de = "Radio Swiss Jazz", url = "http://stream.srg-ssr.ch/m/rsj/mp3_128" },
    { id = "mix", nom = "Découverte", de = "Radio Paradise", url = "http://stream.radioparadise.com/mp3-128" },
    { id = "fip", nom = "Tous styles", de = "FIP", url = FIP .. "-midfi.mp3" },
}
local parCle = {}
for _, r in ipairs(V.Radios) do r.cle = "radio:" .. r.id parCle[r.cle] = r end
function V.RadioDe(video) return parCle[video or ""] end

-- Vidéo, heure de départ, position en pause (-1 = lecture), titre, nombre dans la file
local RIEN = {}
function V.EtatMedia(id, g)
    local m = V.Lire(g, "m_" .. id, RIEN)
    return m.v or "", m.d or 0, m.p or -1, m.t or "", m.n or 0
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Media")
local M = {} -- groupe -> id -> { video, titre, duree, qui, file = { { video, qui } } }
local function media(g, id)
    M[g] = M[g] or {}
    M[g][id] = M[g][id] or { file = {} }
    return M[g][id]
end

local function ecrire(g, id, change)
    local video, depart, pause, titre = V.EtatMedia(id, g)
    local e = { v = video, d = depart, p = pause, t = titre, n = #media(g, id).file }
    for k, v in pairs(change) do e[k] = v end
    V.Ecrire(g, "m_" .. id, e)
end

local function lancer(g, id, video, qui)
    local m = media(g, id)
    if not video or video ~= m.video then m.titre, m.duree = "", nil end -- la même relancée : les lecteurs déjà ouverts ne redonnent ni titre ni durée
    local r = V.RadioDe(video)
    if r then m.titre, m.duree = "Radio " .. r.nom, 0 end -- en direct : pas de fin
    m.video, m.qui = video, qui
    ecrire(g, id, { v = video or "", d = CurTime() + (video and 1 or 0), p = -1, t = m.titre }) -- une seconde pour laisser la page s'ouvrir
end

function V.MediaSuivant(g, id)
    local s = table.remove(media(g, id).file, 1)
    lancer(g, id, s and s[1], s and s[2])
end

local function prevenir(ply, id, txt)
    if not IsValid(ply) then return end
    net.Start("SunsetVilla.Media")
    net.WriteString(id)
    net.WriteString(txt)
    net.Send(ply)
end
function V.OuvrirMedia(ply, id) prevenir(ply, id, "") end

-- Qui a le droit de toucher à la télé et à la musique : ceux qui sont dans la villa, pour leur groupe seulement
function V.PeutMedia(ply) return ply:Alive() and V.Presents[ply] == V.Groupe(ply) end

local ORDRES = {}
function ORDRES.lire(ply, g, id, txt)
    local video = V.MediaParNom[id].radios and V.RadioDe(txt) and txt or V.LireLien(txt)
    if not video then return prevenir(ply, id, "Ce n'est pas un lien YouTube.") end
    lancer(g, id, video, ply)
end
function ORDRES.file(ply, g, id, txt)
    local m, video = media(g, id), V.LireLien(txt)
    if not video then return prevenir(ply, id, "Ce n'est pas un lien YouTube.") end
    if not m.video or V.RadioDe(m.video) then return lancer(g, id, video, ply) end -- une radio ne finit jamais
    if #m.file >= V.FileMax then return prevenir(ply, id, "La file d'attente est pleine.") end
    m.file[#m.file + 1] = { video, ply }
    ecrire(g, id, {})
    prevenir(ply, id, "Ajouté à la file d'attente.")
end
function ORDRES.suivant(_, g, id) V.MediaSuivant(g, id) end
function ORDRES.stop(_, g, id) media(g, id).file = {} lancer(g, id) end
function ORDRES.pause(_, g, id)
    local video, depart, pause = V.EtatMedia(id, g)
    if video == "" then return end
    ecrire(g, id, pause >= 0 and { d = CurTime() - pause, p = -1 } or { p = math.max(0, CurTime() - depart) })
end
function ORDRES.volume(_, g, id, txt)
    local n = tonumber(txt)
    if not n or n ~= n then return end
    V.Ecrire(g, "vol_" .. id, math.Clamp(math.Round(n), 0, 100))
end
-- Durée et titre, donnés par le premier lecteur ouvert : « vidéo|durée|titre »
function ORDRES.info(_, g, id, txt)
    local m, video, duree, titre = media(g, id), string.match(txt, "^([%w_%-]+)|(%d+)|(.*)$")
    if not video or video ~= m.video or m.duree then return end
    m.duree = math.Clamp(tonumber(duree) or 0, 0, 6 * 3600)
    m.titre = V.Tronquer((string.gsub(titre, "%c", " ")), 120)
    ecrire(g, id, { t = m.titre })
end
-- Vidéo que YouTube refuse de lire ailleurs que chez lui : seulement si c'est celui qui l'a lancée qui le dit
function ORDRES.erreur(ply, g, id, txt)
    local m = media(g, id)
    if txt ~= m.video or m.duree or ply ~= m.qui then return end
    prevenir(ply, id, "YouTube refuse cette vidéo en dehors de son site. Essaie une autre.")
    V.MediaSuivant(g, id)
end
local FREIN = { info = "VillaInfo", erreur = "VillaInfo", volume = "VillaVolume" }

net.Receive("SunsetVilla.Media", function(_, ply)
    local id, ordre, txt = net.ReadString(), net.ReadString(), net.ReadString()
    if not V.MediaParNom[id] or not ORDRES[ordre] or #txt > 400 then return end
    local t, cle = CurTime(), FREIN[ordre] or "VillaOrdre"
    if (ply[cle] or 0) > t or not V.PeutMedia(ply) then return end
    ply[cle] = t + (ordre == "volume" and .1 or .3)
    ORDRES[ordre](ply, V.Groupe(ply), id, txt)
end)

timer.Create("SunsetVilla.Media", 1, 0, function()
    for g, L in pairs(M) do
        for id, m in pairs(L) do
            if m.video then
                local _, depart, pause = V.EtatMedia(id, g)
                if pause < 0 and (m.duree or 0) > 0 and CurTime() - depart > m.duree + 1.5 then V.MediaSuivant(g, id) end
            end
        end
    end
end)
hook.Add("SunsetVilla.Oubli", "SunsetVilla.Media", function(g) M[g] = nil end)

