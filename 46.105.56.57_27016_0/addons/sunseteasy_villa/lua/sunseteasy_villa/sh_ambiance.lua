-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_ambiance.lua
--[[
    Villa sur l'île : jour, coucher de soleil ou nuit, et mode soirée. Le réglage vaut pour tout le groupe, et seulement pour lui.
    Le serveur ne garde que quatre valeurs ; toutes les lumières sont faites sur le PC de chaque joueur (cl_ambiance.lua, cl_fete.lua).
    État du groupe : amb (ambiance), fete (heure de début, absent = pas de soirée), bpm (battements par minute), phase (heure d'un battement).
]]
local V = SunsetVilla
V.Ambiances = { { "jour", "Jour" }, { "soir", "Coucher de soleil" }, { "nuit", "Nuit" } }
V.BPM, V.BPMMin, V.BPMMax = 124, 60, 190
local CONNUE = {}
for _, a in ipairs(V.Ambiances) do CONNUE[a[1]] = true end

-- Nombre de battements depuis le début, à l'instant t : la partie entière change à chaque temps fort
function V.Battement(t, g)
    return (t - V.Lire(g, "phase", 0)) * V.Lire(g, "bpm", V.BPM) / 60
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Menu")
util.AddNetworkString("SunsetVilla.Maison")

-- Ouvre un menu de la villa chez ce joueur
function V.Menu(ply, nom, donnees)
    net.Start("SunsetVilla.Menu")
    net.WriteString(nom)
    net.WriteType(donnees)
    net.Send(ply)
end
-- Le réglage est pour tout le groupe : seul le propriétaire de la villa y touche
local RESERVE = "Seul le propriétaire de la villa peut changer l'ambiance."
function V.Ouvrir.maison(ply)
    if V.EstProprio(ply) then V.Menu(ply, "maison") else V.Avis(ply, RESERVE) end
end

local ORDRES = {}
function ORDRES.amb(g, v)
    if not CONNUE[v] then return end
    V.Ecrire(g, "amb", v)
    V.Ecrire(g, "avant", nil)
end
function ORDRES.fete(g)
    if V.Lire(g, "fete") then -- fin de soirée : on remet l'ambiance d'avant
        V.Ecrire(g, "fete", nil)
        if V.Lire(g, "avant") then V.Ecrire(g, "amb", V.Lire(g, "avant")) end
        V.Ecrire(g, "avant", nil)
        return
    end
    local amb = V.Lire(g, "amb", "jour")
    if amb ~= "nuit" then
        V.Ecrire(g, "avant", amb)
        V.Ecrire(g, "amb", "nuit")
    end
    if not V.Lire(g, "phase") then V.Ecrire(g, "phase", CurTime()) end
    V.Ecrire(g, "fete", CurTime())
end
-- Rythme choisi au bouton, ou tapé en cadence (v = battements par minute, t = heure du dernier coup)
function ORDRES.rythme(g, v, t)
    if not isnumber(v) or v ~= v then return end
    v = math.Clamp(math.Round(v, 1), V.BPMMin, V.BPMMax)
    local ici = CurTime()
    if not isnumber(t) or math.abs(t - ici) > 3 then -- on garde le battement en cours en place
        t = ici - (V.Battement(ici, g) % 1) * 60 / v
    end
    V.Ecrire(g, "bpm", v)
    V.Ecrire(g, "phase", t)
end

net.Receive("SunsetVilla.Maison", function(_, ply)
    local ordre, v, p = net.ReadString(), net.ReadType(), net.ReadType()
    local t = CurTime()
    if (ply.VillaMaison or 0) > t or not ORDRES[ordre] or not V.PeutMedia(ply) or not V.EstProprio(ply) then return end
    ply.VillaMaison = t + .25
    ORDRES[ordre](V.Groupe(ply), v, p)
end)

