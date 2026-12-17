-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_fete.lua
--[[
    Villa sur l'île : la soirée. Projecteurs autour de la piscine, boule à facettes dans le salon, reflets qui tournent.
    Les jets d'eau, les flammes et les bandeaux lumineux suivent aussi le rythme (cl_effets.lua et cl_ambiance.lua).
    Rien n'est envoyé par le serveur : tout se calcule à partir de l'heure de début et du rythme du groupe, donc pareil pour tous ses membres.
]]
local V = SunsetVilla
local D = V.Dessin
local sin, cos, pi, floor, min, max, sqrt, abs = math.sin, math.cos, math.pi, math.floor, math.min, math.max, math.sqrt, math.abs
local LUMIERE, FEUX, LUEUR, h = D.LUMIERE, D.FEUX, D.LUEUR, D.h

-- Projecteurs : pied du faisceau, direction de repos (degrés), longueur
local PROJOS = {
    { -512, -700, 18, 60, 420 }, { 384, -700, 18, 120, 420 }, { -512, -296, 18, -50, 420 }, { 372, -296, 18, -130, 420 },
    { -90, -744, 14, 90, 460 }, { 190, -744, 14, 100, 460 }, { -330, -744, 14, 80, 460 },
}
local SALON = { -222, 216, -54, 330, 12.6, 384 } -- pièce où tournent les reflets de la boule
local BOULE = { -60, 10, 296, 15 }

-- Faisceau : deux voiles l'un dans l'autre, qui s'effacent vers le bout
local function faisceau(x, y, z, dx, dy, dz, l, r, g, b, a)
    D.baton(LUMIERE, x, y, z, x + dx * l, y + dy * l, z + dz * l, 3, 34, r, g, b, a * .34, 0)
    D.baton(LUMIERE, x, y, z, x + dx * l * .8, y + dy * l * .8, z + dz * l * .8, 1.4, 11, r, g, b, a * .5, 0)
    D.sprite(LUMIERE, LUEUR, x, y, z, 15, 15, r, g, b, a)
end

-- Où le rayon parti de la boule touche la pièce : point et côté
local function mur(x, y, z, dx, dy, dz)
    local t, cote = 1e9
    local function essai(d, p, a, b, c)
        if d > 1e-4 then local q = (b - p) / d if q < t then t, cote = q, c end elseif d < -1e-4 then local q = (a - p) / d if q < t then t, cote = q, c end end
    end
    essai(dx, x, SALON[1], SALON[2], 1) essai(dy, y, SALON[3], SALON[4], 2) essai(dz, z, SALON[5], SALON[6], 3)
    return x + dx * t, y + dy * t, z + dz * t, cote, t
end

local function boule(t, monte, pouls)
    local ox, oy, oz = D.Oeil()
    local x, y, r = BOULE[1], BOULE[2], BOULE[4]
    local z = BOULE[3] + 90 * (1 - monte) -- elle descend du plafond
    if (ox - x) ^ 2 + (oy - y) ^ 2 > 1690000 then return end
    D.aplat(FEUX, x - .3, y, z + r, x + .3, y, z + r, x + .3, y, 392, x - .3, y, 392, 60, 60, 66, 1)
    local tour, N, M = t * .55, 18, 9
    for i = 0, M - 1 do
        local a0, a1 = pi * i / M, pi * (i + 1) / M
        local s0, c0, s1, c1 = sin(a0) * r, cos(a0) * r, sin(a1) * r, cos(a1) * r
        for k = 0, N - 1 do
            local b0, b1 = tour + 2 * pi * k / N, tour + 2 * pi * (k + 1) / N
            local bm = (b0 + b1) / 2
            if cos(bm) * (ox - x) + sin(bm) * (oy - y) > -r then -- seulement les facettes tournées vers l'oeil
                local eclat = h(k + floor(tour * 3), i) -- chacune renvoie un autre coin de la pièce
                local q = eclat > .86 and 1 or .16 + .38 * eclat
                local u, v, w = V.Arc(eclat * 3 + t * .1)
                if q < 1 then u, v, w = .75 + .25 * u, .75 + .25 * v, .78 + .22 * w end
                D.aplat(FEUX, x + cos(b0) * s0, y + sin(b0) * s0, z + c0, x + cos(b1) * s0, y + sin(b1) * s0, z + c0, x + cos(b1) * s1, y + sin(b1) * s1, z + c1, x + cos(b0) * s1, y + sin(b0) * s1, z + c1, 255 * u * q, 255 * v * q, 255 * w * q, 1)
            end
        end
    end
    if monte < 1 then return end
    for k = 1, 120 do -- reflets sur les murs, le sol et le plafond
        local a, b = 2 * pi * h(k, 1) + tour, -.95 + 1.75 * h(k, 2)
        local q = sqrt(1 - min(.98, b * b))
        local px, py, pz, cote, l = mur(x, y, z, cos(a) * q, sin(a) * q, b)
        local u, v, w = V.Arc(h(k, 3) + V.Battement(t) / 16)
        local al, ta = (.75 + .25 * pouls) * min(1, 320 / l), 5 + l * .022
        u, v, w = 95 + 160 * u, 95 + 160 * v, 95 + 160 * w
        if cote == 3 then
            D.plat(LUMIERE, LUEUR, px, py, pz + (b < 0 and .9 or -1.2), ta * 1.7, u, v, w, al, a)
        elseif cote == 1 then
            px = px - (px > 0 and 2.6 or -2)
            D.carre(LUMIERE, px, py - ta, pz + ta, px, py + ta, pz + ta, px, py + ta, pz - ta, px, py - ta, pz - ta, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], u, v, w, al)
        elseif py > 200 then
            D.carre(LUMIERE, px - ta, py - 2, pz + ta, px + ta, py - 2, pz + ta, px + ta, py - 2, pz - ta, px - ta, py - 2, pz - ta, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], u, v, w, al)
        end
    end
end

function V.DessinerFete(t, depuis)
    local ox, oy = D.Oeil()
    local monte, b, pouls = min(1, depuis / 2.5), V.Battement(t), V.Pouls(t)
    local mesure = floor(b / 4)

    if oy < 200 then
        for k, p in ipairs(PROJOS) do
            local u, v, w = V.Arc(b / 16 + k * .19)
            -- toutes les quatre mesures, une autre chorégraphie : balayage, croix, vagues
            local choix = floor(mesure / 4) % 3
            local cap = math.rad(p[4]) + (choix == 0 and .8 * sin(b * pi / 8 + k) or choix == 1 and (k % 2 == 0 and .7 or -.7) * cos(b * pi / 4) or .5 * sin(b * pi / 4 + k * .8))
            local site = .85 + (choix == 1 and .25 or .38) * sin(b * pi / 8 + k * 1.3)
            local q = cos(site)
            faisceau(p[1], p[2], p[3], cos(cap) * q, sin(cap) * q, sin(site), p[5], 255 * u, 255 * v, 255 * w, monte * (.42 + .4 * pouls))
        end
        for k = 1, 5 do -- flaques de lumière qui glissent sur la terrasse
            local u, v, w = V.Arc(b / 8 + k / 5)
            D.plat(LUMIERE, LUEUR, -440 + k * 150 + 70 * sin(b * pi / 8 + k * 2), -205 + 38 * cos(b * pi / 6 + k), 8.1 + k * .05, 62 + 10 * pouls, 255 * u, 255 * v, 255 * w, monte * (.3 + .3 * pouls))
        end
    end
    if oy < 340 and ox > -320 and ox < 330 then boule(t, min(1, depuis / 3), pouls) end
end

