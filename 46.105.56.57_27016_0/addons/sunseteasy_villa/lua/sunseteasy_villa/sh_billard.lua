-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_billard.lua
--[[
    Villa sur l'île : le billard américain. Le calcul des billes est ici, le même sur le serveur et chez les joueurs : le serveur n'envoie que
    le coup (direction, force, effet) et tout le monde voit rouler la même chose. Le serveur calcule aussi le coup et décide des points.
    Repère de la table : x dans la longueur, y dans la largeur, milieu = 0, 0. Mesures de deco_ile.py (billard).
]]
local V = SunsetVilla
local B = {}
V.Billard = B
B.X, B.Y, B.Z = -352, 212, 184.4 + 30.2                 -- milieu du tapis dans la villa
B.R = 1.36                                              -- rayon d'une bille
B.TETE = -22.6                                          -- place de la blanche
B.MAX, B.TEMPS = 340, 45                                -- vitesse maximum ; secondes pour jouer
local R, sqrt, floor, max, abs = B.R, math.sqrt, math.floor, math.max, math.abs
local NX, NY = 42.7, 20.7                               -- nez des bandes

-- Bandes : segments que les billes ne traversent pas (nez, puis les côtés coupés vers les poches)
local S = {}
local function seg(a, b, c, d) S[#S + 1] = { a, b, c, d } end
for _, sy in ipairs({ -1, 1 }) do
    for _, sx in ipairs({ -1, 1 }) do
        seg(sx * 5.1, sy * NY, sx * 39.1, sy * NY)
        seg(sx * 5.1, sy * NY, sx * 3.4, sy * 23.6)
        seg(sx * 39.1, sy * NY, sx * 41.2, sy * 23.8)
        seg(sx * NX, sy * 17.1, sx * 45.8, sy * 19.2)
    end
end
for _, sx in ipairs({ -1, 1 }) do seg(sx * NX, -17.1, sx * NX, 17.1) end
local POCHES = { { -45, -23, 4 }, { 0, -24.4, 3.5 }, { 45, -23, 4 }, { -45, 23, 4 }, { 0, 24.4, 3.5 }, { 45, 23, 4 } }
B.Poches, B.Bandes = POCHES, S

-- Triangle de départ. Valeurs arrondies au 1/256 : identiques après l'envoi sur le réseau.
local function rond(v) return floor(v * 256 + .5) / 256 end
B.Rond = rond
local ORDRE = { 1, 9, 2, 10, 8, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15 }
function B.Placer()
    local b, k = { x = {}, y = {} }, 0
    b.x[0], b.y[0] = rond(B.TETE), 0
    for i = 0, 4 do
        for j = 0, i do
            k = k + 1
            b.x[ORDRE[k]], b.y[ORDRE[k]] = rond(22.6 + i * R * 1.76), rond((j - i / 2) * R * 2.04)
        end
    end
    return b
end

-- Coup en cours : positions, vitesses, roulement (wx, wy = vitesse du bas de la bille si elle roulait)
function B.Lancer(b, dx, dy, force, effet)
    local s = { x = {}, y = {}, vx = {}, vy = {}, wx = {}, wy = {}, n = 0, tombees = {}, bandes = 0 }
    for i = 0, 15 do
        if b.x[i] then s.x[i], s.y[i], s.vx[i], s.vy[i], s.wx[i], s.wy[i] = b.x[i], b.y[i], 0, 0, 0, 0 end
    end
    s.vx[0], s.vy[0] = dx * force, dy * force
    s.wx[0], s.wy[0] = s.vx[0] * effet, s.vy[0] * effet
    return s
end

local PAS = 1 / 100
B.Pas = PAS
-- Avance le coup d'un centième de seconde. Rend faux quand tout est arrêté. Seulement + - * / et racine : même résultat partout.
function B.Avancer(s)
    local x, y, vx, vy, wx, wy = s.x, s.y, s.vx, s.vy, s.wx, s.wy
    local vite = 0
    for i = 0, 15 do
        if x[i] then
            local v2 = vx[i] * vx[i] + vy[i] * vy[i]
            if v2 > vite then vite = v2 end
        end
    end
    vite = sqrt(vite)
    local n = max(1, floor(vite * PAS / .5) + 1)
    local dt = PAS / n
    for _ = 1, n do
        for i = 0, 15 do
            if x[i] then
                local a, c = vx[i], vy[i]
                -- le bas de la bille glisse sur le tapis : elle finit par rouler
                local gx, gy = a - wx[i], c - wy[i]
                local g = sqrt(gx * gx + gy * gy)
                if g > .01 then
                    local f = 78 * dt / g
                    if f * 3.5 > 1 then f = 1 / 3.5 end
                    a, c = a - gx * f, c - gy * f
                    wx[i], wy[i] = wx[i] + gx * f * 2.5, wy[i] + gy * f * 2.5
                end
                local v = sqrt(a * a + c * c)
                if v > 0 then
                    local f = (4.2 + .16 * v) * dt / v
                    if f >= 1 or v < .35 and g < .5 then a, c, wx[i], wy[i] = 0, 0, 0, 0 else a, c, wx[i], wy[i] = a * (1 - f), c * (1 - f), wx[i] * (1 - f), wy[i] * (1 - f) end
                end
                vx[i], vy[i] = a, c
                x[i], y[i] = x[i] + a * dt, y[i] + c * dt
            end
        end
        for i = 0, 14 do
            if x[i] then
                for j = i + 1, 15 do
                    if x[j] then
                        local dx, dy = x[j] - x[i], y[j] - y[i]
                        local d2 = dx * dx + dy * dy
                        if d2 < 4 * R * R and d2 > 0 then
                            local d = sqrt(d2)
                            dx, dy = dx / d, dy / d
                            local e = R - d / 2
                            x[i], y[i], x[j], y[j] = x[i] - dx * e, y[i] - dy * e, x[j] + dx * e, y[j] + dy * e
                            local q = (vx[i] - vx[j]) * dx + (vy[i] - vy[j]) * dy
                            if q > 0 then
                                q = q * .975
                                vx[i], vy[i], vx[j], vy[j] = vx[i] - q * dx, vy[i] - q * dy, vx[j] + q * dx, vy[j] + q * dy
                                if i == 0 and not s.touchee then s.touchee = j end
                                if s.choc then s.choc(x[j], y[j], q, 1) end
                            end
                        end
                    end
                end
            end
        end
        for i = 0, 15 do
            local px, py = x[i], y[i]
            if px and (abs(px) > 37 or abs(py) > 18) then
                for _, p in ipairs(POCHES) do
                    if (px - p[1]) * (px - p[1]) + (py - p[2]) * (py - p[2]) < p[3] * p[3] then
                        if s.choc then s.choc(px, py, sqrt(vx[i] * vx[i] + vy[i] * vy[i]), 3, i, p) end
                        s.tombees[#s.tombees + 1] = i
                        x[i], y[i], px = nil, nil, nil
                        break
                    end
                end
                if px then
                    for _, q in ipairs(S) do
                        local ax, ay = q[1], q[2]
                        local ux, uy = q[3] - ax, q[4] - ay
                        local k = ((px - ax) * ux + (py - ay) * uy) / (ux * ux + uy * uy)
                        if k < 0 then k = 0 elseif k > 1 then k = 1 end
                        local nx, ny = px - ax - ux * k, py - ay - uy * k
                        local d2 = nx * nx + ny * ny
                        if d2 < R * R and d2 > 0 then
                            local d = sqrt(d2)
                            nx, ny = nx / d, ny / d
                            px, py = px + nx * (R - d), py + ny * (R - d)
                            local v = vx[i] * nx + vy[i] * ny
                            if v < 0 then
                                vx[i], vy[i] = vx[i] - 1.76 * v * nx, vy[i] - 1.76 * v * ny
                                wx[i], wy[i] = vx[i] * .6, vy[i] * .6
                                s.bandes = s.bandes + 1
                                if s.choc then s.choc(px, py, -v, 2) end
                            end
                        end
                    end
                    -- filet : jamais hors de la table
                    if abs(px) > 47 or abs(py) > 27 then px, py, vx[i], vy[i] = px > 0 and 40 or -40, py > 0 and 18 or -18, 0, 0 end
                    x[i], y[i] = px, py
                end
            end
        end
    end
    s.n = s.n + 1
    if s.n > 3000 then return false end
    for i = 0, 15 do
        if x[i] and (vx[i] ~= 0 or vy[i] ~= 0 or wx[i] ~= 0 or wy[i] ~= 0) then return true end
    end
    return false
end

-- Place libre pour une bille, au plus près de x, y
function B.Libre(b, x, y)
    for k = 0, 40 do
        for _, s in ipairs({ 1, -1 }) do
            local px, ok = x - s * k * .7, abs(x - s * k * .7) < 40
            for i = 0, 15 do
                if ok and b.x[i] and (b.x[i] - px) ^ 2 + (b.y[i] - y) ^ 2 < 4.4 * R * R then ok = false end
            end
            if ok then return rond(px), rond(y) end
        end
    end
    return rond(x), rond(y)
end

-- 1 = pleines (1 à 7), 2 = rayées (9 à 15)
function B.Camp(i) return i >= 1 and i <= 7 and 1 or i >= 9 and 2 or nil end
function B.Reste(b, camp)
    local n = 0
    for i = 1, 15 do if b.x[i] and B.Camp(i) == camp then n = n + 1 end end
    return n
end

if CLIENT then return end

--[[
    T : b = billes { x, y }, camp = { camp du joueur 1, du joueur 2 } (absent = table ouverte), coup = { dx, dy, f, e, t } pendant que ça roule,
    limite = heure où le tour passe, info = dernière nouvelle, no = numéro du coup
]]
local J = V.Jeux.billard
function J.debut(P)
    local T = P.T
    T.b, T.camp, T.no, T.info = B.Placer(), nil, 0, nil
    T.limite = P.j2 and CurTime() + B.TEMPS + 8 or nil
    P.casse, P.retards = true, { 0, 0 }
end

local function tour(P, change, info)
    local T = P.T
    if change then V.Passer(P) end
    T.info = info
    T.limite = P.j2 and CurTime() + B.TEMPS or nil
end

local function nomDe(P, n) return P.T.j[n].nom end

-- Toutes les billes sont arrêtées : fautes, points, tour suivant
local function juger(P, s)
    local T, n = P.T, P.T.tour
    T.coup, P.sim = nil, nil
    local blanche, noire, bonnes = false, false, 0
    local camp = T.camp and T.camp[n]
    local restait = camp and B.Reste(T.b, camp) or 99
    for _, i in ipairs(s.tombees) do if i == 0 then blanche = true elseif i == 8 then noire = true end end
    local b = { x = {}, y = {} }
    for i = 0, 15 do if s.x[i] then b.x[i], b.y[i] = rond(s.x[i]), rond(s.y[i]) end end
    T.b = b
    if blanche then b.x[0], b.y[0] = B.Libre(b, B.TETE, 0) end

    if not P.j2 then
        if noire or B.Reste(b, 1) + B.Reste(b, 2) == 0 then T.b = B.Placer() T.info = "Nouvelle partie" else T.info = blanche and "La blanche est tombée" or nil end
        return V.Publier(P)
    end

    if noire then
        if P.casse then -- à la casse, elle revient sur la table
            b.x[8], b.y[8] = B.Libre(b, 22.6, 0)
        else
            local gagne = restait == 0 and not blanche and s.touchee == 8
            return V.Finir(P, gagne and n or 3 - n, gagne and "la noire est rentrée" or nomDe(P, n) .. " a rentré la noire " .. (restait == 0 and "avec une faute" or "trop tôt"))
        end
    end
    local faute
    if blanche then faute = "la blanche est tombée"
    elseif not s.touchee then faute = "aucune bille touchée"
    elseif camp and restait > 0 and B.Camp(s.touchee) ~= camp then faute = "mauvaise bille touchée"
    elseif camp and restait == 0 and s.touchee ~= 8 then faute = "il fallait toucher la noire" end
    if not T.camp and not faute and not P.casse then
        for _, i in ipairs(s.tombees) do
            local c = B.Camp(i)
            if c then
                T.camp = n == 1 and { c, 3 - c } or { 3 - c, c }
                camp = c
                break
            end
        end
    end
    for _, i in ipairs(s.tombees) do if B.Camp(i) and (not camp or B.Camp(i) == camp) then bonnes = bonnes + 1 end end
    P.casse = false
    tour(P, faute or bonnes == 0, faute and "Faute de " .. nomDe(P, n) .. " : " .. faute or nil)
    V.Publier(P)
end

J.ordres = {
    -- v = { dx, dy (en 32768e), force (0 à 1000), effet (-100 à 100) }
    tirer = function(P, n, v, t)
        local T = P.T
        if T.phase ~= "jeu" or T.coup or (P.j2 and T.tour ~= n) or not istable(v) then return end
        for i = 1, 4 do if not isnumber(v[i]) or v[i] ~= v[i] or abs(v[i]) > 40000 then return end v[i] = floor(v[i]) end
        local l = sqrt(v[1] * v[1] + v[2] * v[2])
        if l < 30000 or l > 35000 then return end
        local f, e = math.Clamp(v[3], 10, 1000), math.Clamp(v[4], -100, 100)
        T.no = T.no + 1
        T.coup = { v[1], v[2], f, e, t + .15 }
        T.limite, T.info = nil, nil
        P.retards[n] = 0
        P.sim, P.calcule = B.Lancer(T.b, v[1] / 32768, v[2] / 32768, f / 1000 * B.MAX, e / 100), nil
        V.Publier(P)
    end,
    -- la queue du joueur qui vise, pour les autres : pas enregistrée, juste relayée
    viser = function(P, n, v, t)
        if P.T.coup or (P.j2 and P.T.tour ~= n) or (P.relais or 0) > t or not istable(v) or not isnumber(v[1]) or not isnumber(v[2]) then return end
        P.relais = t + .1
        local L = {}
        for _, ply in ipairs(V.Membres(P.g)) do if ply ~= P.j[n] then L[#L + 1] = ply end end
        if not L[1] then return end
        net.Start("SunsetVilla.Queue", true)
        net.WriteFloat(v[1])
        net.WriteFloat(math.Clamp(v[2], 0, 1))
        net.Send(L)
    end,
}
util.AddNetworkString("SunsetVilla.Queue")

function J.suivre(P, t)
    local T, s = P.T, P.sim
    if s then -- le coup est calculé en avance, par petits morceaux, et jugé quand les joueurs le voient finir
        if not P.calcule then
            for _ = 1, 60 do if not B.Avancer(s) then P.calcule = true break end end
        end
        if P.calcule and t >= T.coup[5] + s.n * PAS + .25 then juger(P, s) end
        return
    end
    if P.j2 and T.limite and t > T.limite then
        local n = T.tour
        P.retards[n] = P.retards[n] + 1
        if P.retards[n] >= 2 then return V.Finir(P, 3 - n, nomDe(P, n) .. " ne joue plus") end
        tour(P, true, nomDe(P, n) .. " n'a pas joué à temps")
        V.Publier(P)
    end
end

