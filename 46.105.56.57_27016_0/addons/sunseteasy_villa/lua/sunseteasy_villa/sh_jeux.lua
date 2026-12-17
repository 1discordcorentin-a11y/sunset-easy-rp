-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_jeux.lua
--[[
    Villa sur l'île : les parties (billard, fléchettes, borne d'arcade), seul ou à deux, avec une mise si on veut.
    Une partie appartient à un groupe : chaque groupe a son billard, sa cible et sa borne. Rien n'est posé dans la map, les billes et les
    fléchettes sont dessinées chez les joueurs du groupe.
    État du groupe : j_<jeu> = la partie en cours, d_<jeu> = un défi en attente.
    Le serveur décide de tout (coups, points, argent). Chaque jeu remplit V.Jeux[<jeu>] : debut(P), ordres, suivre(P, t).
]]
local V = SunsetVilla
V.Jeux = {
    billard = { id = "billard", nom = "Billard", c = Vector(-352, 212, 215) },
    flechettes = { id = "flechettes", nom = "Fléchettes", c = Vector(-400, 152, 215) },
    arcade = { id = "arcade", nom = "Borne d'arcade", c = Vector(-448, 290, 215) },
}
V.Mises = { 0, 500, 1000, 5000, 10000, 50000 }
V.DefiDuree = 60

function V.PartieDe(id, g) return V.Lire(g, "j_" .. id) end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Jeu")
local parties = {} -- groupe -> jeu -> P. P = { g, id, j = { joueur, joueur }, T = ce que voit le groupe }
-- T = { phase = "jeu" ou "fini", mise, tour = 1 ou 2, deux = vrai à deux, j = { { uid, nom }, { uid, nom } }, gagnant } + ce que chaque jeu ajoute
V.Parties = parties
local mise = {}
for _, m in ipairs(V.Mises) do mise[m] = true end

function V.Dire(ply, txt, genre)
    if not IsValid(ply) then return end
    if DarkRP and DarkRP.notify then DarkRP.notify(ply, genre or 0, 5, txt) else ply:ChatPrint("[Villa] " .. txt) end
end
local function argent(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or n .. " €" end

function V.Partie(g, id) return parties[g] and parties[g][id] end
function V.Publier(P) V.Ecrire(P.g, "j_" .. P.id, P.T) end

local function oublier(P)
    if parties[P.g] then parties[P.g][P.id] = nil end
    V.Ecrire(P.g, "j_" .. P.id, nil)
end

-- gagnant : 1, 2, ou rien (partie annulée ou égalité : chacun reprend sa mise). vite : effacée tout de suite, sans écran de fin
function V.Finir(P, gagnant, raison, vite)
    if P.finie then return end
    P.finie = true
    local T = P.T
    if P.j2 then
        local pot = T.mise * 2
        local a, b = P.j[1], P.j[2]
        if gagnant then
            local g, p = P.j[gagnant], P.j[3 - gagnant]
            if T.mise > 0 and IsValid(g) then g:addMoney(pot) end
            V.Dire(g, "Tu gagnes" .. (raison and " : " .. raison or " !") .. (T.mise > 0 and " Tu remportes " .. argent(pot) .. "." or ""))
            V.Dire(p, "Tu as perdu" .. (raison and " : " .. raison or "."))
            hook.Run("SunsetVilla.Pari", g, p, P.id, T.mise)
            if T.mise > 0 and DarkRP and DarkRP.log then DarkRP.log("[Villa] " .. T.j[1].nom .. " contre " .. T.j[2].nom .. " (" .. V.Jeux[P.id].nom .. ") : " .. argent(T.mise) .. " chacun, gagné par " .. T.j[gagnant].nom) end
        else
            for _, ply in ipairs({ a, b }) do
                if T.mise > 0 and IsValid(ply) then ply:addMoney(T.mise) end
                V.Dire(ply, (raison or "Égalité") .. (T.mise > 0 and " : tu reprends ta mise." or "."))
            end
        end
    end
    T.phase, T.gagnant, T.finA = "fini", gagnant, CurTime()
    V.Publier(P)
    timer.Simple(vite and 0 or P.j2 and 8 or 12, function() if V.Partie(P.g, P.id) == P then oublier(P) end end)
end

local function commencer(g, id, j1, j2, m)
    if V.Partie(g, id) then V.Partie(g, id).finie = true oublier(V.Partie(g, id)) end
    if m > 0 then j1:addMoney(-m) j2:addMoney(-m) end
    local P = { g = g, id = id, j = { j1, j2 }, j2 = j2 ~= nil }
    P.T = { phase = "jeu", mise = m, tour = 1, deux = P.j2, j = { { uid = j1:UserID(), nom = j1:Nick() }, j2 and { uid = j2:UserID(), nom = j2:Nick() } or nil } }
    parties[g] = parties[g] or {}
    parties[g][id] = P
    V.Jeux[id].debut(P)
    V.Publier(P)
    for _, ply in ipairs(P.j) do V.Menu(ply, "jouer", id) end
    return P
end
V.Commencer = commencer

-- Numéro du joueur dans cette partie
function V.Numero(P, ply) return P.j[1] == ply and 1 or P.j[2] == ply and 2 or nil end
function V.Passer(P) if P.j2 then P.T.tour = 3 - P.T.tour end end

local function occupe(ply) -- déjà dans une autre partie à deux
    for _, L in pairs(parties) do
        for _, P in pairs(L) do if not P.finie and P.j2 and V.Numero(P, ply) then return P end end
    end
end

local function pres(ply, id)
    local d = V.Decor()
    return d and (ply:GetPos() - d:GetPos()):DistToSqr(V.Jeux[id].c) < 90000
end

local function ouvrir(ply, g, id)
    local P = V.Partie(g, id)
    if P and not P.finie then
        if V.Numero(P, ply) then return V.Menu(ply, "jouer", id) end
        return V.Dire(ply, P.j2 and "Partie en cours : " .. P.T.j[1].nom .. " contre " .. P.T.j[2].nom .. "." or P.T.j[1].nom .. " joue, attends ton tour.")
    end
    local D = V.Lire(g, "d_" .. id)
    if D and D.fin > CurTime() and D.vers == ply:UserID() then return V.Menu(ply, "defi", { id = id, nom = D.nom, mise = D.mise }) end
    V.Menu(ply, "jeu", id)
end
for id in pairs(V.Jeux) do V.Ouvrir[id] = function(ply, g) ouvrir(ply, g, id) end end

local ORDRES = {}
function ORDRES.seul(ply, g, id)
    local P = V.Partie(g, id)
    if P and not P.finie then return end
    commencer(g, id, ply, nil, 0)
end
function ORDRES.defier(ply, g, id, v)
    if not istable(v) or not mise[v.mise] then return end
    local P, vers = V.Partie(g, id), Player(tonumber(v.uid) or 0)
    if P and not P.finie then return end
    if not IsValid(vers) or vers == ply or V.Presents[vers] ~= g then return V.Dire(ply, "Ce joueur n'est plus là.", 1) end
    if occupe(ply) or occupe(vers) then return V.Dire(ply, "Une partie est déjà en cours.", 1) end
    if v.mise > 0 then
        if not ply.canAfford then return V.Dire(ply, "Pas de mise possible ici.", 1) end
        if not ply:canAfford(v.mise) then return V.Dire(ply, "Tu n'as pas assez d'argent.", 1) end
    end
    local D = V.Lire(g, "d_" .. id)
    if D and D.fin > CurTime() and D.de ~= ply:UserID() then return V.Dire(ply, "Un défi attend déjà une réponse.", 1) end
    V.Ecrire(g, "d_" .. id, { de = ply:UserID(), nom = ply:Nick(), vers = vers:UserID(), mise = v.mise, fin = CurTime() + V.DefiDuree })
    local quoi = (id == "arcade" and "à la borne d'arcade" or id == "billard" and "au billard" or "aux fléchettes")
    V.Dire(vers, ply:Nick() .. " te défie " .. quoi .. (v.mise > 0 and " pour " .. argent(v.mise) or "") .. ". Va devant et appuie sur E.", 3)
    V.Dire(ply, "Défi envoyé à " .. vers:Nick() .. ".")
end
local function defi(ply, g, id)
    local D = V.Lire(g, "d_" .. id)
    if not D or D.vers ~= ply:UserID() then return end
    V.Ecrire(g, "d_" .. id, nil)
    return D.fin > CurTime() and D or nil, Player(D.de)
end
function ORDRES.refuser(ply, g, id)
    local D, de = defi(ply, g, id)
    if D then V.Dire(de, ply:Nick() .. " refuse le défi.", 1) end
end
function ORDRES.accepter(ply, g, id)
    local D, de = defi(ply, g, id)
    if not D then return V.Dire(ply, "Ce défi n'est plus valable.", 1) end
    local P = V.Partie(g, id)
    if P and not P.finie or not IsValid(de) or V.Presents[de] ~= g or occupe(de) or occupe(ply) then return V.Dire(ply, "Ce défi n'est plus valable.", 1) end
    if D.mise > 0 and not (ply:canAfford(D.mise) and de:canAfford(D.mise)) then
        for _, p in ipairs({ ply, de }) do V.Dire(p, "L'un de vous n'a pas assez d'argent.", 1) end
        return
    end
    commencer(g, id, de, ply, D.mise)
end
function ORDRES.abandonner(ply, g, id)
    local P = V.Partie(g, id)
    local n = P and not P.finie and V.Numero(P, ply)
    if n then V.Finir(P, P.j2 and 3 - n or nil, P.j2 and P.T.j[n].nom .. " abandonne", not P.j2) end
end

net.Receive("SunsetVilla.Jeu", function(_, ply)
    local id, ordre, v = net.ReadString(), net.ReadString(), net.ReadType()
    local J, t = V.Jeux[id], CurTime()
    if not J or not V.PeutMedia(ply) then return end
    local g = V.Groupe(ply)
    if J.ordres[ordre] then -- un coup : seulement par un joueur de la partie
        local P = V.Partie(g, id)
        local n = P and not P.finie and V.Numero(P, ply)
        if n then J.ordres[ordre](P, n, v, t) end
        return
    end
    if not ORDRES[ordre] or (ply.VillaJeu or 0) > t or not pres(ply, id) then return end
    ply.VillaJeu = t + .3
    ORDRES[ordre](ply, g, id, v)
end)

-- Départ d'un joueur : l'autre gagne. Plus personne : la partie est oubliée.
hook.Add("SunsetVilla.Sort", "SunsetVilla.Jeux", function(ply, g)
    for _, P in pairs(table.Copy(parties[g] or {})) do
        P = V.Partie(g, P.id)
        local n = P and not P.finie and V.Numero(P, ply)
        if n then V.Finir(P, P.j2 and 3 - n or nil, P.j2 and P.T.j[n].nom .. " est parti", not P.j2) end
    end
end)
timer.Create("SunsetVilla.Jeux", .1, 0, function()
    local t = CurTime()
    for _, L in pairs(parties) do
        for _, P in pairs(L) do
            if not P.finie then V.Jeux[P.id].suivre(P, t) end
        end
    end
end)
hook.Add("SunsetVilla.Oubli", "SunsetVilla.Jeux", function(g) parties[g] = nil end)
-- Arrêt du serveur en pleine partie : chacun reprend sa mise
hook.Add("ShutDown", "SunsetVilla.Jeux", function()
    for _, L in pairs(parties) do
        for _, P in pairs(L) do if not P.finie then V.Finir(P, nil, "Partie annulée") end end
    end
end)

