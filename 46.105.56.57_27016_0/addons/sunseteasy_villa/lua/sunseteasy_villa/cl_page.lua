-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_page.lua
--[[
    Villa sur l'île : les menus en DHTML (page dans cl_page_html.lua). Une seule fenêtre à la fois.
    En 32 bits le DHTML fait planter le jeu : ces joueurs gardent les menus en Lua (cl_media, cl_ambiance, cl_conso, cl_jeux).
    Chaque menu : Donnees(d) = ce que la page affiche, relu quatre fois par seconde ; Ordres = ce que font ses boutons.
]]
local V = SunsetVilla
local UI = V.UI
local fen -- { panneau, html, vue, d, envoye, trou, saisie }
local P = {}
V.Pages = P

function UI.EnLua()
    if V.ForcerLua then return true end
    if SunsetUI and SunsetUI.UseLua then return SunsetUI.UseLua() end
    return jit.arch ~= "x64"
end

local function argent(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or UI.Nombre(n) .. " €" end

-- ------------------------------------------------------------ la fenêtre
local fermerLua = UI.Fermer
local function fermer()
    local f = fen
    fen = nil
    if not f then return end
    if f.vue == "media" then V.VideoDans(f.d) end -- le lecteur repart sur la télé avant que la fenêtre disparaisse
    if IsValid(f.panneau) then f.panneau:Remove() end
end
function UI.Fermer()
    fermer()
    fermerLua()
end
function UI.PageOuverte() return fen and IsValid(fen.panneau) and fen.vue or nil end

-- Par morceaux : le moteur coupe les textes trop longs. Coupé entre deux caractères, échappé après la découpe.
local function envoyerJSON(html, s)
    html:QueueJavascript("window.__b='';")
    local i, n = 1, #s
    while i <= n do
        local j = math.min(i + 4095, n)
        while j < n and bit.band(s:byte(j + 1), 0xC0) == 0x80 do j = j - 1 end
        html:QueueJavascript("window.__b+='" .. s:sub(i, j):gsub("\\", "\\\\"):gsub("'", "\\'") .. "';")
        i = j + 1
    end
    html:QueueJavascript("Maj(JSON.parse(window.__b));")
end

local function donnees(f)
    local t = P[f.vue].Donnees(f.d)
    if not t then return end
    t.vue = f.vue
    local cle = util.TableToJSON(t)
    t.temps = math.Round(CurTime(), 2) -- change tout le temps : part avec le reste, mais ne suffit pas à renvoyer la page
    return t, cle
end

local function toucheE()
    local s = input.LookupBinding("+use")
    return s and input.GetKeyCode and input.GetKeyCode(s) or KEY_E
end

local function ouvrir(vue, d)
    UI.Fermer()
    local f = { vue = vue, d = d, suite = RealTime() + .25 }
    local t, cle = donnees(f)
    if not t then return end
    local p = vgui.Create("EditablePanel")
    f.panneau, f.envoye = p, cle
    fen = f
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    local html = vgui.Create("DHTML", p)
    f.html = html
    html:SetPos(0, 0)
    html:SetSize(ScrW(), ScrH())
    html:SetMouseInputEnabled(true)
    html:SetKeyboardInputEnabled(true)
    html.ConsoleMessage = function(_, txt) if V.DebugPage then print("[Villa, page] " .. tostring(txt)) end end
    html:AddFunction("villa", "fait", function(ordre, a, b)
        if fen ~= f or not isstring(ordre) then return end
        if ordre == "fermer" then return fermer() end
        if ordre == "son" then return surface.PlaySound("garrysmod/ui_click.wav") end
        if ordre == "saisie" then f.saisie = a == true return end
        local o = P[vue].Ordres[ordre]
        if o then o(d, a, b) end
    end)
    html:AddFunction("villa", "trou", function(x, y, l, h)
        if fen == f then f.trou = { tonumber(x) or 0, tonumber(y) or 0, tonumber(l) or 640, tonumber(h) or 360 } end
    end)
    local use, relachee = toucheE(), false
    p.Think = function()
        if fen ~= f then return end
        local dec = V.Decor()
        if not dec or not V.Dedans(dec) or not LocalPlayer():Alive() then return fermer() end
        -- E ou Échap ferment ; E seulement après avoir relâché l'appui qui a ouvert, et jamais pendant la frappe
        local e = input.IsKeyDown(use)
        if not e then relachee = true end
        if input.IsKeyDown(KEY_ESCAPE) or e and relachee and not f.saisie then return fermer() end
        if vue == "media" and f.trou then V.VideoDans(d, p, f.trou[1], f.trou[2], f.trou[3], f.trou[4]) end
        if RealTime() < f.suite then return end
        f.suite = RealTime() + .25
        local neuf, c = donnees(f)
        if not neuf then return fermer() end
        if c ~= f.envoye then
            f.envoye = c
            envoyerJSON(html, util.TableToJSON(neuf))
        end
    end
    local json = util.TableToJSON(t):gsub("</", "<\\/") -- un titre ou un pseudo ne peut pas fermer le script de la page
    html:SetHTML((V.PageHTML:gsub("__DONNEES__", function() return json end, 1)))
    html:RequestFocus()
end
V.OuvrirPage = ouvrir

local function mot(txt) if fen and IsValid(fen.html) then fen.html:QueueJavascript("Mot('" .. string.JavascriptSafe(txt) .. "');") end end

hook.Add("OnPauseMenuShow", "SunsetVilla.Page", function()
    if not UI.PageOuverte() then return end
    fermer()
    return false
end)

-- ------------------------------------------------------------ télé et musique
local RADIOS = {}
for i, r in ipairs(V.Radios) do RADIOS[i] = { cle = r.cle, nom = r.nom, de = r.de } end
P.media = {
    Donnees = function(id)
        local video, _, pause, titre, n = V.EtatMedia(id)
        local L = {}
        for i, q in ipairs(V.Titres()) do if i <= 12 then L[i] = { v = tostring(q.v), t = tostring(q.t) } end end
        local radio, morceau, rate = V.RadioEnCours(id)
        return { nom = V.MediaParNom[id].texte, radios = V.MediaParNom[id].radios and RADIOS or nil,
            radio = radio and { cle = radio.cle, nom = radio.nom, de = radio.de, morceau = morceau, rate = rate } or nil, sous = "La même chose pour tout le groupe.", video = video, titre = titre, pause = pause >= 0, file = n,
            volume = V.VolumeMedia(id), possible = V.MediaPossible, bloque = V.MediaBloque(id), titres = L }
    end,
    Ordres = {},
}
for _, o in ipairs({ "lire", "file" }) do
    P.media.Ordres[o] = function(id, v)
        v = tostring(v or "")
        if not V.LireLien(v) then return mot("Ce n'est pas un lien YouTube.") end
        V.EnvoyerMedia(id, o, v)
    end
end
for _, o in ipairs({ "suivant", "stop", "pause" }) do P.media.Ordres[o] = function(id) V.EnvoyerMedia(id, o) end end
function P.media.Ordres.radio(id, cle) if V.RadioDe(tostring(cle)) then V.EnvoyerMedia(id, "lire", tostring(cle)) end end
function P.media.Ordres.volume(id, n) V.EnvoyerMedia(id, "volume", tostring(math.Clamp(math.floor(tonumber(n) or 0), 0, 100))) end

local mediaLua = V.MenuMedia
function V.MenuMedia(id) if UI.EnLua() then mediaLua(id) else ouvrir("media", id) end end
-- Message du serveur pour cet appareil : dans la fenêtre si elle est ouverte
function V.NoterMenu(id, txt)
    if UI.PageOuverte() ~= "media" or fen.d ~= id then return false end
    mot(txt)
    return true
end

-- ------------------------------------------------------------ ambiance
P.maison = {
    Donnees = function()
        local L = {}
        for i, a in ipairs(V.Ambiances) do L[i] = { id = a[1], nom = a[2] } end
        return { nom = "Ambiance", sous = V.AvecAmbiances and "Pour toute ta villa." or "Il manque le contenu de la villa (ambiances).", ambs = L, amb = V.Lire(nil, "amb", "jour"),
            fete = V.Lire(nil, "fete") ~= nil, bpm = V.Lire(nil, "bpm", V.BPM), phase = V.Lire(nil, "phase", 0), coups = V.NombreCoups() }
    end,
    Ordres = {
        amb = function(_, a) V.EnvoyerMaison("amb", tostring(a)) end,
        fete = function() V.EnvoyerMaison("fete") end,
        rythme = function(_, n) V.EnvoyerMaison("rythme", V.Lire(nil, "bpm", V.BPM) + math.Clamp(tonumber(n) or 0, -10, 10)) end,
        tape = function() V.TaperRythme() end,
    },
}

-- ------------------------------------------------------------ bar et frigo
local function info(c)
    local i = c.ivre or 0
    return i > 0 and "Alcool" or i < 0 and "Dégrise un peu" or "Faim + " .. c.faim
end
P.conso = {
    Donnees = function(lieu)
        local L = {}
        for i, c in ipairs(V.Consos) do
            if c[lieu] then L[#L + 1] = { id = c.id, nom = c.nom, info = info(c), image = V.IconesConso and V.IconesConso[i] } end
        end
        return { nom = lieu == "bar" and "Le bar" or "Le frigo", sous = "Clic gauche pour boire ou manger, clic droit pour jeter.", produits = L }
    end,
    Ordres = {
        prendre = function(_, id)
            net.Start("SunsetVilla.Conso")
            net.WriteString(tostring(id))
            net.SendToServer()
            fermer()
        end,
    },
}

-- ------------------------------------------------------------ jeux
P.jeu = {
    Donnees = function(id)
        local moi, L = LocalPlayer(), {}
        for _, ply in ipairs(player.GetAll()) do
            if ply ~= moi and V.Groupe(ply) == V.Groupe(moi) and V.DansZone(ply) then L[#L + 1] = { uid = ply:UserID(), nom = ply:Nick() } end
        end
        return { nom = V.Jeux[id].nom, riche = moi.canAfford ~= nil, mises = V.Mises, joueurs = L }
    end,
    Ordres = {
        seul = function(id) V.EnvoyerJeu(id, "seul") fermer() end,
        defier = function(id, uid, mise)
            V.EnvoyerJeu(id, "defier", { uid = math.floor(tonumber(uid) or 0), mise = math.floor(tonumber(mise) or 0) })
            fermer()
        end,
    },
}
P.defi = {
    Donnees = function(D) return { nom = V.Jeux[D.id].nom, qui = D.nom, mise = D.mise, miseTxt = argent(D.mise) } end,
    Ordres = {
        accepter = function(D) V.EnvoyerJeu(D.id, "accepter") fermer() end,
        refuser = function(D) V.EnvoyerJeu(D.id, "refuser") fermer() end,
    },
}

for _, vue in ipairs({ "maison", "conso", "jeu", "defi" }) do
    local enLua = V.Menus[vue]
    V.Menus[vue] = function(d) if UI.EnLua() then enLua(d) else ouvrir(vue, d) end end
end

