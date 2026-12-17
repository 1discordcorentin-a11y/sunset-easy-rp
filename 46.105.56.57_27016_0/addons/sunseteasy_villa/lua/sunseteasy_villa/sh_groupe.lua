-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_groupe.lua
--[[
    Villa sur l'île : un état à part pour chaque groupe.
    Tout ce qui change dans la villa (ambiance, soirée, feux, jets d'eau, télé, places prises, parties en cours) est rangé par groupe,
    et n'est envoyé qu'aux joueurs de ce groupe. Deux groupes au même endroit ne voient donc jamais les réglages de l'autre.
    Groupe = numéro de session du QG (addon sunseteasy_qg), ou 0 quand il n'y en a pas (essai en solo).
]]
local V = SunsetVilla

-- Coupe un texte à n octets, jamais au milieu d'un « é » ou d'un emoji : utf8.offset plante sur un caractère abîmé
function V.Tronquer(s, n)
    if #s <= n then return s end
    while n > 0 and bit.band(string.byte(s, n + 1), 0xC0) == 0x80 do n = n - 1 end
    return string.sub(s, 1, n)
end

function V.Groupe(ply)
    local Q = SunsetQG
    return Q and Q.SessionDe and Q.SessionDe(ply) or 0
end

-- Cette position est dans la villa (même boîte que les limites du décor)
function V.Contient(p)
    local d, a, b = V.Decor(), V.Min, V.Max
    if not d or not a then return false end
    local o = d:GetPos()
    local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
    return x > a.x and x < b.x and y > a.y and y < b.y and z > a.z and z < b.z
end

function V.DansZone(ply) return V.Contient(ply:GetPos()) end

-- Le propriétaire du QG où se trouve ce joueur. Sans session (essai en solo, !villa) : un superadmin.
function V.EstProprio(ply)
    local Q = SunsetQG
    if Q and V.Groupe(ply) ~= 0 then
        if CLIENT then return Q.Etat ~= nil and Q.Etat.bMoi == true end
        return ply.SunsetQG ~= nil and ply:SteamID64() == ply.SunsetQG.proprio
    end
    return game.SinglePlayer() or ply:IsSuperAdmin()
end

-- Tracés : les joueurs ne comptent pas, ceux des autres groupes sont au même endroit sans qu'on les voie
function V.SansJoueurs(e) return not e:IsPlayer() end

if CLIENT then
    local moi = { g = -1, e = {} }

    -- Valeur dans l'état de mon groupe. Le premier nombre ne sert que côté serveur.
    function V.Lire(_, cle, defaut)
        local ply = LocalPlayer()
        if not IsValid(ply) or moi.g ~= V.Groupe(ply) then return defaut end
        local v = moi.e[cle]
        if v == nil then return defaut end
        return v
    end

    net.Receive("SunsetVilla.Etat", function()
        local complet, g = net.ReadBool(), net.ReadUInt(32)
        if complet then
            moi = { g = g, e = {} }
            for _ = 1, net.ReadUInt(10) do
                local cle = net.ReadString()
                moi.e[cle] = net.ReadType()
            end
            hook.Run("SunsetVilla.Etat")
            return
        end
        local cle = net.ReadString()
        local v = net.ReadType()
        if g ~= moi.g then return end
        moi.e[cle] = v
        hook.Run("SunsetVilla.Etat", cle, v)
    end)
    return
end

util.AddNetworkString("SunsetVilla.Etat")

-- Petit message pour un joueur
function V.Avis(ply, txt)
    if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 5, txt) else ply:ChatPrint(txt) end
end

-- Un QG dont l'arrivée est dans la villa occupe toute la villa : étage, fond de la piscine et plage compris. Sans ça, le rayon
-- réglé dans /qgadmin (600 au départ) ferait sortir les joueurs de leur session dès qu'ils s'éloignent de l'arrivée.
local function agrandir()
    local Q = SunsetQG
    if not Q or not Q.DansLieu or Q.DansLieu == V.DansLieu then return end
    local origine = Q.DansLieu
    V.DansLieu = function(l, v)
        if l.arrivee and V.Contient(l.arrivee) then return V.Contient(v) end
        return origine(l, v)
    end
    Q.DansLieu = V.DansLieu
end
hook.Add("InitPostEntity", "SunsetVilla.Lieu", agrandir)
local etats = {}                                       -- groupe -> { clé = valeur }
local presents = setmetatable({}, { __mode = "k" })    -- joueur -> groupe dont il connaît l'état
local vides = {}                                       -- groupe -> depuis quand il n'y a plus personne
V.Etats, V.Presents = etats, presents

function V.Lire(g, cle, defaut)
    local e = etats[g]
    local v = e and e[cle]
    if v == nil then return defaut end
    return v
end

-- Joueurs de ce groupe, dans la villa
function V.Membres(g)
    local L = {}
    for ply, q in pairs(presents) do
        if q == g and IsValid(ply) then L[#L + 1] = ply end
    end
    return L
end

-- Change une valeur (nil = oubliée) et prévient le groupe. Une table est toujours renvoyée en entier.
function V.Ecrire(g, cle, v)
    local e = etats[g]
    if not e then
        if v == nil then return end
        e = {}
        etats[g] = e
    end
    if e[cle] == v and not istable(v) then return end
    e[cle] = v
    local L = V.Membres(g)
    if not L[1] then return end
    net.Start("SunsetVilla.Etat")
    net.WriteBool(false)
    net.WriteUInt(g, 32)
    net.WriteString(cle)
    net.WriteType(v)
    net.Send(L)
end

local function toutEnvoyer(ply, g)
    local e = etats[g] or {}
    net.Start("SunsetVilla.Etat")
    net.WriteBool(true)
    net.WriteUInt(g, 32)
    net.WriteUInt(table.Count(e), 10)
    for cle, v in pairs(e) do
        net.WriteString(cle)
        net.WriteType(v)
    end
    net.Send(ply)
end

-- Arrivée, départ ou changement de groupe
local function suivre(ply)
    local g = V.DansZone(ply) and V.Groupe(ply) or nil
    local avant = presents[ply]
    if g == avant then return end
    presents[ply] = g
    if avant then hook.Run("SunsetVilla.Sort", ply, avant) end
    if g then
        vides[g] = nil
        toutEnvoyer(ply, g)
        hook.Run("SunsetVilla.Entre", ply, g)
    end
end
V.Suivre = suivre

timer.Create("SunsetVilla.Presence", .2, 0, function()
    for _, ply in ipairs(player.GetAll()) do suivre(ply) end
end)

hook.Add("PlayerDisconnected", "SunsetVilla.Presence", function(ply)
    local g = presents[ply]
    presents[ply] = nil
    if g then hook.Run("SunsetVilla.Sort", ply, g) end
end)

-- Groupe fini : on oublie ses réglages. Tant que sa session existe, on les garde.
timer.Create("SunsetVilla.Oubli", 5, 0, function()
    agrandir() -- un lua refresh du QG remet sa fonction d'origine
    local la, t = {}, CurTime()
    for ply, g in pairs(presents) do if IsValid(ply) then la[g] = true end end
    for g in pairs(etats) do
        local Q = SunsetQG
        if la[g] or (V.Decor() and g ~= 0 and Q and Q.Sessions and Q.Sessions[g]) then
            vides[g] = nil
        else
            vides[g] = vides[g] or t
            if not V.Decor() or t - vides[g] > 60 then
                etats[g], vides[g] = nil, nil
                hook.Run("SunsetVilla.Oubli", g)
            end
        end
    end
end)

