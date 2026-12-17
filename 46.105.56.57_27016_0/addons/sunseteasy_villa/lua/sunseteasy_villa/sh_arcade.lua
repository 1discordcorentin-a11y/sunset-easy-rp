-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_arcade.lua
--[[
    Villa sur l'île : la borne d'arcade, un serpent. Le parcours des fruits et la vitesse dépendent seulement d'un nombre de départ :
    le joueur joue chez lui sans attendre le serveur, le serveur rejoue les mêmes virages un instant après et c'est son score qui compte.
    À deux, chacun joue à son tour avec les mêmes fruits ; le meilleur score gagne.
]]
local V = SunsetVilla
local A = {}
V.Arcade = A
A.L, A.H = 22, 15      -- cases
A.RETARD = .6          -- le serveur attend ce temps avant de jouer un pas, pour laisser arriver les virages
A.DIRS = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } -- haut, droite, bas, gauche

local function hasard(s) s.g = (s.g * 16807) % 2147483647 return s.g end

local function fruit(s)
    local libre = {}
    for y = 1, A.H do for x = 1, A.L do if not s.occ[y * 64 + x] then libre[#libre + 1] = y * 64 + x end end end
    if not libre[1] then s.mort = true return end
    s.f = libre[hasard(s) % #libre + 1]
end

-- Durée du pas en cours : de plus en plus court
function A.Duree(s) return math.max(.068, .15 - .0022 * s.score) end

function A.Neuf(graine)
    local s = { g = graine, c = {}, occ = {}, dir = 2, score = 0, n = 0, t = 0, tete = 4 }
    for x = 1, 4 do s.c[x] = 7 * 64 + 4 + x s.occ[s.c[x]] = true end -- c : cases, de la queue (1er) à la tête
    s.queue = 1
    fruit(s)
    return s
end

-- Un pas. Un serpent de longueur L occupe c[queue] .. c[tete]
function A.Pas(s, dir)
    if s.mort then return end
    s.t = s.t + A.Duree(s)
    s.n = s.n + 1
    if dir and (dir - s.dir) % 2 ~= 0 then s.dir = dir end -- pas de demi-tour
    local d, q = A.DIRS[s.dir], s.c[s.tete]
    local x, y = q % 64 + d[1], math.floor(q / 64) + d[2]
    local n = y * 64 + x
    if n ~= s.f then
        s.occ[s.c[s.queue]] = nil
        s.c[s.queue] = nil
        s.queue = s.queue + 1
    end
    if x < 1 or x > A.L or y < 1 or y > A.H or s.occ[n] then s.mort = true return end
    s.tete = s.tete + 1
    s.c[s.tete], s.occ[n] = n, true
    if n == s.f then
        s.score = s.score + 1
        fruit(s)
    end
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Arcade")
local FICHIER = "sunset_villa_arcade.txt"
local record = util.JSONToTable(file.Read(FICHIER, "DATA") or "") or { nom = "", score = 0 }

--[[
    T : graine, depart (heure du premier pas, absent = attend « prêt »), tours = virages { pas, direction, ... }, scores = { s1, s2 },
    nouveau = numéro de celui qui a battu le record, limite = heure où le tour est perdu s'il n'a pas commencé
]]
hook.Add("SunsetVilla.Entre", "SunsetVilla.Arcade", function(_, g) if V.Lire(g, "rec") ~= record then V.Ecrire(g, "rec", record) end end) -- meilleur score du serveur

local J = V.Jeux.arcade
function J.debut(P)
    local T = P.T
    T.graine, T.scores, T.tours = math.random(1, 2 ^ 30), {}, {}
    T.limite = P.j2 and CurTime() + 60 or CurTime() + 120
end

local function finManche(P, score)
    local T, n = P.T, P.T.tour
    local nom = T.j[n].nom
    P.s = nil
    T.scores[n], T.depart, T.tours = score, nil, {}
    if score > (record.score or 0) then
        record = { nom = V.Tronquer(nom, 20), score = score }
        T.nouveau = n
        file.Write(FICHIER, util.TableToJSON(record))
        V.Ecrire(P.g, "rec", record)
    end
    if not P.j2 then return V.Finir(P) end
    if n == 1 then
        T.tour, T.limite = 2, CurTime() + 60
        return V.Publier(P)
    end
    local a, b = T.scores[1], T.scores[2]
    V.Finir(P, a > b and 1 or b > a and 2 or nil, a == b and "Égalité" or math.max(a, b) .. " à " .. math.min(a, b))
end

J.ordres = {
    pret = function(P, n, _, t)
        local T = P.T
        if T.tour ~= n or T.depart then return end
        T.depart, T.tours, T.limite = t + 1.2, {}, nil
        P.s, P.vir = A.Neuf(T.graine), {}
        V.Publier(P)
    end,
    tourner = function(P, n, v, t)
        local T, s = P.T, P.s
        if T.tour ~= n or not s or s.mort or not istable(v) or not isnumber(v[1]) or not A.DIRS[v[2]] then return end
        local pas = math.floor(v[1])
        if pas > s.n + 60 then return end
        if pas <= s.n then pas = s.n + 1 end -- arrivé trop tard : joué au prochain pas
        while P.vir[pas] do pas = pas + 1 end
        P.vir[pas] = v[2]
        T.tours[#T.tours + 1], T.tours[#T.tours + 2] = pas, v[2]
        local L = V.Membres(P.g)
        if not L[1] then return end
        net.Start("SunsetVilla.Arcade")
        net.WriteUInt(pas, 16)
        net.WriteUInt(v[2], 3)
        net.Send(L)
    end,
}

function J.suivre(P, t)
    local T, s = P.T, P.s
    if s then
        while not s.mort and T.depart + s.t + A.Duree(s) + A.RETARD <= t do
            local p = s.n + 1
            A.Pas(s, P.vir[p])
            P.vir[p] = nil
        end
        if s.mort then finManche(P, s.score) end
    elseif T.limite and t > T.limite then
        if not P.j2 then return V.Finir(P) end
        finManche(P, 0)
    end
end

