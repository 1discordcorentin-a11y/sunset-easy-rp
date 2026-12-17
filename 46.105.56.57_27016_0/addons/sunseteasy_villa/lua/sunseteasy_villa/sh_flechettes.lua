-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_flechettes.lua
--[[
    Villa sur l'île : les fléchettes. Cinq volées de trois, le plus gros total gagne (à égalité, une volée de plus, deux fois au maximum).
    On vise à la souris, la main tremble un peu ; clic maintenu : un cercle se resserre puis s'élargit, on lâche quand il est petit.
    Le serveur mesure lui-même la durée de l'appui et tire la dispersion : le client n'envoie que l'endroit visé.
]]
local V = SunsetVilla
local F = {}
V.Flechettes = F
F.X, F.Y, F.Z = -464.3, 152, 246.4  -- milieu de la cible, qui regarde vers +x
F.VOLEES, F.TEMPS, F.TOUR = 5, 30, 1.15 -- secondes pour lancer ; durée d'un aller-retour du cercle
local ORDRE = { 20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5 }
local U = 34 / 768 -- unités par point de l'image de la cible

-- Points d'une fléchette plantée à u (vers la droite du joueur) et v (vers le haut) du milieu, et son nom
function F.Points(u, v)
    local r = math.sqrt(u * u + v * v) / U
    if r < 16 then return 50, "Plein centre" end
    if r < 32 then return 25, "Centre" end
    if r > 300 then return 0, "À côté" end
    local n = ORDRE[math.floor((math.deg(math.atan2(u, v)) + 369) / 18) % 20 + 1]
    if r > 280 then return n * 2, "Double " .. n end
    if r > 168 and r < 184 then return n * 3, "Triple " .. n end
    return n, tostring(n)
end

-- Taille du cercle après d secondes d'appui : 1 = large, 0 = serré
function F.Cercle(d) return .5 + .5 * math.cos(2 * math.pi * math.max(0, d) / F.TOUR) end
-- Écart type de la dispersion, en unités
function F.Ecart(c) return .34 + 4.4 * c ^ 1.2 end

if CLIENT then return end

--[[
    T : fl = fléchettes de la volée { u, v, points, heure }, tot = { total 1, total 2 }, volee, reste = fléchettes en main, derniere = texte,
    limite = heure où la volée passe
]]
local J = V.Jeux.flechettes
function J.debut(P)
    local T = P.T
    T.fl, T.tot, T.volee, T.reste, T.max = {}, { 0, 0 }, 1, 3, F.VOLEES
    T.limite = CurTime() + F.TEMPS + 8
    P.retards = { 0, 0 }
end

local function finVolee(P)
    local T = P.T
    P.pause = nil
    if not P.j2 or T.tour == 2 then
        if T.volee >= T.max then
            if not P.j2 then
                T.derniere = "Total : " .. T.tot[1]
                return V.Finir(P)
            end
            local a, b = T.tot[1], T.tot[2]
            if a ~= b then return V.Finir(P, a > b and 1 or 2, math.max(a, b) .. " à " .. math.min(a, b)) end
            if T.max >= F.VOLEES + 2 then return V.Finir(P, nil, "Égalité") end
            T.max = T.max + 1
        end
        T.volee = T.volee + 1
    end
    V.Passer(P)
    T.fl, T.reste, T.derniere = {}, 3, nil
    T.limite = CurTime() + F.TEMPS
    V.Publier(P)
end

J.ordres = {
    armer = function(P, n, _, t)
        if P.pause or P.T.tour ~= n or P.T.reste <= 0 then return end
        P.arme = t
    end,
    lancer = function(P, n, v, t)
        local T, d = P.T, P.arme and t - P.arme
        if P.pause or T.tour ~= n or T.reste <= 0 or not d or not istable(v) or not isnumber(v[1]) or not isnumber(v[2]) or v[1] ~= v[1] or v[2] ~= v[2] then return end
        P.arme = nil
        if d < .12 then return end
        -- le réseau décale un peu la mesure : on prend le meilleur moment à quatre centièmes près
        local c = math.min(F.Cercle(d - .04), F.Cercle(d), F.Cercle(d + .04))
        local e = F.Ecart(c)
        local r, a = e * math.sqrt(-2 * math.log(1 - math.random() * .98)), math.random() * 2 * math.pi
        local u, w = math.Clamp(v[1], -18, 18) + r * math.cos(a), math.Clamp(v[2], -18, 18) + r * math.sin(a)
        u, w = math.Round(math.Clamp(u, -26, 26), 2), math.Round(math.Clamp(w, -26, 26), 2)
        local pts, nom = F.Points(u, w)
        T.fl[#T.fl + 1] = { u, w, pts, t }
        T.reste = T.reste - 1
        T.tot[n] = T.tot[n] + pts
        T.derniere = nom
        T.limite = t + F.TEMPS
        P.retards[n] = 0
        if T.reste == 0 then P.pause, T.limite = t + 2.4, nil end
        V.Publier(P)
    end,
}

function J.suivre(P, t)
    local T = P.T
    if P.pause then
        if t > P.pause then finVolee(P) end
    elseif T.limite and t > T.limite then
        local n = T.tour
        P.retards[n] = P.retards[n] + 1
        if not P.j2 then return V.Finir(P) end
        if P.retards[n] >= 2 then return V.Finir(P, 3 - n, T.j[n].nom .. " ne joue plus") end
        finVolee(P)
    end
end

