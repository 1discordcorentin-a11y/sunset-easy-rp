-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_effets.lua
--[[
    Villa sur l'île : dessin des feux, des jets d'eau, des bulles et de la vapeur.
    Aucune entité ni particule du moteur : la position de chaque flamme, goutte ou filet d'eau se calcule à partir de l'heure.
    Tout part en quatre envois à la carte graphique (jets, sprites, feux, lumière), et rien n'est dessiné hors de vue ou trop loin.
]]
local V = SunsetVilla
local G = 420          -- pesanteur des jets (unités par seconde²)
local MAXI = 1400      -- carrés par envoi, au plus
local ATLAS = 1024
-- Morceaux de effets.png : x, y, largeur, hauteur (voir _outils/qg_dubai/textures_effets.py)
local function place(x, y, l, h) return { (x + 1) / ATLAS, (y + 1) / ATLAS, (x + l - 1) / ATLAS, (y + h - 1) / ATLAS } end
local ETINCELLE, GOUTTE, LUEUR = place(0, 512, 64, 64), place(64, 512, 64, 128), place(256, 512, 256, 256)
local ROND, VAPEUR, MOUSSE, GERBE = place(512, 512, 256, 256), place(768, 512, 256, 256), place(0, 768, 256, 256), place(256, 768, 256, 256)
local PLEIN = { 156 / ATLAS, 536 / ATLAS } -- un point blanc et opaque, pour les aplats
local FLAMMES = {}
for k = 0, 15 do FLAMMES[k] = place(k % 8 * 128, math.floor(k / 8) * 256, 128, 256) end

local CHEMIN = "models/sunseteasy/qg_villa/"
local M_JET, M_SPRITE, M_LUMIERE = Material(CHEMIN .. "jet"), Material(CHEMIN .. "effets"), Material(CHEMIN .. "effets_lum")

local sin, cos, floor, sqrt, min, max, abs, pi = math.sin, math.cos, math.floor, math.sqrt, math.min, math.max, math.abs, math.pi

-- Hasard toujours pareil pour les mêmes nombres, entre 0 et 1
local function h(a, b)
    local s = sin(a * 12.9898 + b * 78.233) * 43758.5453
    return s - floor(s)
end

-- ------------------------------------------------------------ envois
-- Un carré = 21 nombres à la suite : 4 coins, image, couleur, transparence des deux premiers puis des deux derniers coins
local function lot() return { n = 0 } end
local JETS, SPRITES, LUMIERE, FEUX = lot(), lot(), lot(), lot() -- FEUX : comme SPRITES, mais garde sa couleur la nuit
local FETE -- secondes depuis le début de la soirée, ou rien (réglé avant chaque dessin)

local function carre(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, u0, v0, u1, v1, r, g, b, a, a2)
    local n = L.n
    if n >= MAXI then return end
    local i = n * 21
    L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6] = x1, y1, z1, x2, y2, z2
    L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12] = x3, y3, z3, x4, y4, z4
    L[i + 13], L[i + 14], L[i + 15], L[i + 16] = u0, v0, u1, v1
    L[i + 17], L[i + 18], L[i + 19], L[i + 20], L[i + 21] = r, g, b, a, a2 or a
    L.n = n + 1
end

local coin = Vector()
local function envoyer(L, mat, tr, tv, tb) -- tr, tv, tb : lumière de l'ambiance sur l'eau
    tr, tv, tb = tr or 1, tv or 1, tb or 1
    local n = L.n
    if n == 0 then return end
    L.n = 0
    local pos, coul, uv, suivant, poser = mesh.Position, mesh.Color, mesh.TexCoord, mesh.AdvanceVertex, coin.SetUnpacked
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 0, (n - 1) * 21, 21 do
        local u0, v0, u1, v1, r, g, b = L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17] * tr, L[i + 18] * tv, L[i + 19] * tb
        local a, a2 = L[i + 20] * 255, L[i + 21] * 255
        poser(coin, L[i + 1], L[i + 2], L[i + 3]) pos(coin) uv(0, u0, v0) coul(r, g, b, a) suivant()
        poser(coin, L[i + 4], L[i + 5], L[i + 6]) pos(coin) uv(0, u1, v0) coul(r, g, b, a) suivant()
        poser(coin, L[i + 7], L[i + 8], L[i + 9]) pos(coin) uv(0, u1, v1) coul(r, g, b, a2) suivant()
        poser(coin, L[i + 10], L[i + 11], L[i + 12]) pos(coin) uv(0, u0, v1) coul(r, g, b, a2) suivant()
    end
    mesh.End()
end

-- Vue en cours : oeil, droite, haut, et droite à plat pour ce qui doit rester debout
local OX, OY, OZ, AX, AY, AZ, DX, DY, DZ, HX, HY, HZ, PX, PY

-- Carré tourné vers l'oeil
local function sprite(L, p, x, y, z, l, t, r, g, b, a)
    local dx, dy, dz, hx, hy, hz = DX * l, DY * l, DZ * l, HX * t, HY * t, HZ * t
    carre(L, x - dx + hx, y - dy + hy, z - dz + hz, x + dx + hx, y + dy + hy, z + dz + hz, x + dx - hx, y + dy - hy, z + dz - hz, x - dx - hx, y - dy - hy, z - dz - hz, p[1], p[2], p[3], p[4], r, g, b, a)
end

-- Carré debout, posé sur son pied ; penche décale le haut
local function debout(L, p, x, y, z, l, t, r, g, b, a, inverse, penche)
    local dx, dy, q = PX * l, PY * l, (penche or 0)
    local u0, u1 = p[1], p[3]
    if inverse then u0, u1 = u1, u0 end
    carre(L, x - dx + q, y - dy, z + t, x + dx + q, y + dy, z + t, x + dx, y + dy, z, x - dx, y - dy, z, u0, p[2], u1, p[4], r, g, b, a)
end

-- Carré couché sur l'eau
local function plat(L, p, x, y, z, l, r, g, b, a, tourne)
    local c, s = cos(tourne or 0) * l, sin(tourne or 0) * l
    carre(L, x - c + s, y - s - c, z, x + c + s, y + s - c, z, x + c - s, y + s + c, z, x - c - s, y - s + c, z, p[1], p[2], p[3], p[4], r, g, b, a)
end

-- ------------------------------------------------------------ feu
-- Foyer rond de rayon r, ou en longueur (demi-longueur ly) ; f : 0 = calme, 1 = attisé ; base : 0 éteint, 1 allumé
local function feu(x, y, z, r, ly, n, haut, f, base, t, s)
    local fort = (1 + 1.25 * f) * base
    if fort <= .02 then return end
    for k = 1, n do
        local ph = t * (.75 + .45 * h(k, s)) + h(k, s + 9)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 31, c))
        local fx, fy = ly and (h(k, c) - .5) * r or cos(an) * q * r * .78, ly and (h(k + 31, c) * 2 - 1) * ly or sin(an) * q * r * .78
        local t2 = haut * (.5 + .6 * h(k + 62, c)) * (ly and 1 or 1.15 - .45 * q) * fort * min(1, .45 + a * 2.4)
        local l = haut * (.24 + .12 * h(k + 93, c)) * (.65 + .35 * fort)
        local al = min(1, a * 5) * min(1, (1 - a) * 2.4) * min(1, base * 1.5)
        debout(FEUX, FLAMMES[floor(t * 15 + k * 5) % 16], x + fx, y + fy, z + a * haut * .22 * fort, l, t2, 255, 255, 255, al * .95, k % 2 == 0, sin(t * 1.3 + k) * t2 * .05)
    end
    -- les braises respirent
    local v = .5 + .22 * sin(t * 5.1 + s) + .16 * sin(t * 12.7 + s * 2) + .12 * sin(t * 23.3)
    if ly then
        carre(LUMIERE, x + 3.4, y - ly * 1.15, z + haut * 1.1, x + 3.4, y + ly * 1.15, z + haut * 1.1, x + 3.4, y + ly * 1.15, z - 2, x + 3.4, y - ly * 1.15, z - 2, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], 255, 110, 34, min(1, (.35 + .4 * v) * base))
    else
        plat(LUMIERE, LUEUR, x, y, z + .5, r * 1.25, 255, 120, 34, min(1, (.35 + .5 * v) * fort))
        sprite(LUMIERE, LUEUR, x, y, z + haut * .45 * fort, r * 2 * (.8 + .3 * f), haut * 1.1 * fort, 255, 112, 36, (.12 + .06 * v) * base)
    end
end

-- Une braise : grain orange plein (se voit aussi devant un ciel clair) et son halo ; chaud : 1 = jaune vif, 0 = rouge sombre
local function braise(x, y, z, ta, chaud, al)
    sprite(FEUX, LUEUR, x, y, z, ta * 2.6, ta * 2.6, 255, 104, 16, al * .55)
    sprite(FEUX, ETINCELLE, x, y, z, ta, ta * 1.3, 255, 84 + 130 * chaud, 10 + 90 * chaud * chaud, al)
end

-- Braises qui s'envolent, toujours là quand le feu brûle
local function braises(x, y, z, r, ly, n, haut, f, base, t, s)
    local r_ta = ly and 1.3 or 2.5 -- plus petites dans la cheminée
    for k = 1, n do
        local vie = 1.5 + 1.6 * h(k, s + 3)
        local ph = t / vie + h(k, s + 4)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k + 7, c), sqrt(h(k + 17, c)) * r * .8
        local monte = haut * (.8 + 1.1 * h(k + 27, c)) * (1 + .8 * f)
        local vire = (3 + 9 * a) * sin(t * (2 + 2 * h(k, 5)) + k * 2.4)
        local bx, by = ly and (h(k + 7, c) - .5) * r or cos(an) * q + vire + 16 * a * a, ly and (h(k + 17, c) * 2 - 1) * ly or sin(an) * q + vire * .7
        local brille = (1 - a) ^ .7 * min(1, a * 9) * (.62 + .38 * sin(t * 19 + k * 7)) * base
        local ta = (.7 + .7 * h(k + 37, c)) * (1 - .35 * a) * r_ta
        braise(x + bx, y + by, z + 2 + monte * a, ta, 1 - a, min(1, brille * 2))
    end
end

-- Gerbes d'étincelles quand on attise : trois souffles, chacun retombe
local function gerbes(x, y, z, r, t, debut, s)
    for j = 0, 2 do
        local t0 = t - debut - j * 1.5
        if t0 > 0 and t0 < 2.2 then
            for k = 1, 26 do
                local i = k + j * 40
                local vie = .9 + 1.2 * h(i, s)
                local a = t0 - .25 * h(i, s + 1)
                if a > 0 and a < vie then
                    local an, vl, vz = 2 * pi * h(i, s + 2), 12 + 46 * h(i, s + 3), 95 + 120 * h(i, s + 4)
                    local q = r * .4 * h(i, s + 5) + vl * a
                    local bz = z + 4 + vz * a - 60 * a * a
                    local reste = 1 - a / vie
                    local ta = (.8 + .8 * h(i, s + 6)) * (.5 + .5 * reste) * 2.4
                    braise(x + cos(an) * q + 5 * sin(a * 9 + i), y + sin(an) * q + 5 * cos(a * 8 + i), bz, ta, reste, reste ^ .6)
                end
            end
        end
    end
end

-- ------------------------------------------------------------ eau
-- Impact sur l'eau : deux ronds qui s'élargissent et une petite gerbe
local function impact(x, y, z, t, k, f, t2)
    for i = 0, 1 do
        local ph = t * 1.5 + k * .37 + i * .5
        ph = ph - floor(ph)
        plat(SPRITES, ROND, x, y, z + .35, (3 + 12 * ph) * t2, 255, 255, 255, (1 - ph) * .7 * f, k + i)
    end
    debout(SPRITES, GERBE, x, y, z, 6 * t2, (9 + 2 * sin(t * 17 + k)) * t2, 255, 255, 255, .6 * f, floor(t * 11 + k) % 2 == 0)
end

--[[
    Jet d'eau : chaque point du ruban est l'eau sortie il y a « a » secondes, avec la vitesse qu'avait la buse à ce moment-là.
    Une buse qui bouge ou qui change de force donne donc de vraies vagues dans l'air.
    vit(instant, k) : vitesse de sortie ; vmax : vitesse verticale maximum ; zb : hauteur où l'eau retombe
]]
local function jet(x, y, z, zb, vit, k, vmax, larg, n, gouttes, t, r, g, b)
    local duree = (vmax + sqrt(max(0, vmax * vmax - 2 * G * (zb - z)))) / G
    local pas, t0 = duree / n, floor(t)
    local px, py, pz, psx, psy, psz, pv, pa
    for j = 0, n do
        local a = j * pas
        local te = t - a
        local vx, vy, vz = vit(te, k)
        if vz <= 8 then
            px = nil
        else
            local cx, cy, cz, vc = x + vx * a, y + vy * a, z + vz * a - .5 * G * a * a, vz - G * a
            -- trop faible pour atteindre la hauteur voulue (démarrage, arrêt) : l'eau retombe à la hauteur de la buse
            local sol = vz * vz > 2 * G * (zb - z + 1) and zb or z
            local fini = vc < 0 and cz < sol
            if fini then
                if not px then return end
                local f = pz > sol and min(1, (pz - sol) / max(.01, pz - cz)) or 0
                cx, cy, cz = px + (cx - px) * f, py + (cy - py) * f, sol
            end
            local ex, ey, ez = cx - OX, cy - OY, cz - OZ
            local sx, sy, sz = vy * ez - vc * ey, vc * ex - vx * ez, vx * ey - vy * ex
            local l = larg * (.55 + .95 * a / duree) / max(.001, sqrt(sx * sx + sy * sy + sz * sz))
            sx, sy, sz = sx * l, sy * l, sz * l
            local v, al = (te - t0) * -2, .92 - .42 * a / duree
            if px then
                if sx * psx + sy * psy + sz * psz < 0 then sx, sy, sz = -sx, -sy, -sz end
                carre(JETS, px - psx, py - psy, pz - psz, px + psx, py + psy, pz + psz, cx + sx, cy + sy, cz + sz, cx - sx, cy - sy, cz - sz, 0, pv, 1, v, r, g, b, pa, al)
            end
            if fini then impact(cx, cy, cz, t, k, min(1, vz / 120), larg / 3.2) break end
            px, py, pz, psx, psy, psz, pv, pa = cx, cy, cz, sx, sy, sz, v, al
        end
    end
    for i = 1, gouttes do -- gouttes qui se détachent
        local ph = t / duree + h(k, i)
        local c = floor(ph)
        local a = (ph - c) * duree
        local vx, vy, vz = vit(t - a, k)
        local cz = z + vz * a - .5 * G * a * a
        if vz > 8 and cz > zb and (vz > G * a or zb <= z or vz * vz > 2 * G * (zb - z + 1)) then
            local e, ta = 5 + 12 * a, .7 + .8 * h(i, c)
            sprite(SPRITES, GOUTTE, x + vx * a + (h(i + 5, c + k) - .5) * e, y + vy * a + (h(i + 9, c + k) - .5) * e, cz + (h(i + 13, c + k) - .5) * e * .6, ta, ta * 1.7, 255, 255, 255, .85)
        end
    end
end

local function vapeur(x, y, z, r, n, haut, al, t, s)
    for k = 1, n do
        local ph = t * (.13 + .07 * h(k, s)) + h(k, s + 1)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 5, c)) * r
        local ta = 9 + 17 * a
        sprite(SPRITES, VAPEUR, x + cos(an) * q + 10 * a, y + sin(an) * q, z + 4 + haut * a, ta, ta, 255, 255, 255, sin(pi * a) * al)
    end
end

local function bulles(x, y, z, r, n, al, saut, t, s)
    for k = 1, n do
        local ph = t * (.8 + .7 * h(k, s)) + h(k, s + 1)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 5, c)) * r
        local bx, by = x + cos(an) * q, y + sin(an) * q
        plat(SPRITES, MOUSSE, bx, by, z + .3 + .02 * (k % 8), 5 + 7 * a, 255, 255, 255, sin(pi * a) * al, k + c)
        if k % 2 == 0 and saut > 0 then
            local a2 = a * .55
            local gz = (70 + 50 * h(k, c + 2)) * saut * a2 - .5 * G * a2 * a2
            if gz > 0 then sprite(SPRITES, GOUTTE, bx + 9 * a * (h(k, 3) - .5), by + 9 * a * (h(k, 4) - .5), z + gz, .8, 1.2, 255, 255, 255, .9 * al) end
        end
    end
end

-- Douche : filets qui tombent de la pomme, arrivent au sol puis s'arrêtent dans l'ordre
local function douche(x, y, z, sol, t, debut, fin)
    local a, b = t - debut, t - fin
    local bas = max(sol, z - .5 * G * a * a)
    local haut = b > 0 and z - .5 * G * b * b or z
    if a < 0 or haut <= sol then return end
    local v = t * 2.4
    v = v - floor(v)
    for k = 1, 11 do
        local an, q = k * 2.4, 6.6 * sqrt(k / 11)
        local fx, fy, l = x + cos(an) * q, y + sin(an) * q, .9 + .5 * h(k, 1)
        local dx, dy = PX * l, PY * l
        local v0 = v + h(k, 2)
        carre(JETS, fx - dx, fy - dy, haut, fx + dx, fy + dy, haut, fx + dx * 1.6, fy + dy * 1.6, bas, fx - dx * 1.6, fy - dy * 1.6, bas, 0, -v0, 1, (haut - bas) / 70 - v0, 235, 248, 255, .62, .42)
    end
    if bas <= sol then
        for k = 1, 5 do
            local ph = t * 2.2 + h(k, 8)
            local c = floor(ph)
            ph = ph - c
            local an, q = 2 * pi * h(k, c), 7 * h(k + 3, c)
            plat(SPRITES, ROND, x + cos(an) * q, y + sin(an) * q, sol + .3 + k * .03, 1.5 + 5 * ph, 255, 255, 255, (1 - ph) * .6, k)
            debout(SPRITES, GERBE, x + cos(an) * q, y + sin(an) * q, sol, 4, 5 + 3 * ph, 255, 255, 255, (1 - ph) * .55, k % 2 == 0)
        end
        vapeur(x, y, sol, 9, 4, 60, .13, t, 4)
    end
end

-- ------------------------------------------------------------ chorégraphie de la piscine
local DEBUT, FIN, EFFET = 0, 0, nil -- réglés avant chaque dessin

local function souffle(te, retard) -- force de l'eau sortie à l'instant te
    return V.Force(EFFET, te - retard, DEBUT, FIN - retard)
end
-- Soirée : hauteur selon le battement au moment où l'eau est sortie. ecart : décalage dans la mesure
local function cadence(te, ecart, bas)
    if not FETE then return 1 end
    local b = V.Battement(te) / 2 + (ecart or 0)
    return bas + (1 - bas) * (.5 + .5 * cos(2 * pi * b)) -- en douceur : une eau qui change de force trop vite se casse en pointes
end
local function couleur(k, t, r, g, b) -- couleur d'un jet : celle d'avant, ou une lumière qui tourne
    if not FETE then return r, g, b end
    local x, y, z = V.Arc(V.Battement(t) / 8 + k)
    return 70 + 185 * x, 70 + 185 * y, 70 + 185 * z
end
local function vertical(haut, f) return sqrt(2 * G * max(0, haut * f)) end

-- Tunnel au-dessus des pas sur l'eau : 5 arches de chaque côté, qui se croisent
local TUNNEL = vertical(128, 1)
local function arche(te, k)
    local rang, cote = floor((k - 1) / 2), k % 2 == 0 and 1 or -1
    local f = souffle(te, rang * .45) * cadence(te, rang * .1 + (cote > 0 and .5 or 0), .78)
    local vz = vertical(112 + 14 * sin(te * 1.8 - rang * .9), f)
    return -cote * 104 * G / (2 * max(vz, 120)) * f, 0, vz
end
-- Deux couronnes de 8 jets, penchées, qui tournent sur elles-mêmes
local COURONNE = vertical(104, 1)
local function couronne(te, k)
    local f, an = souffle(te, 5 + (k % 8) * .12), k * pi / 4
    local penche = an + pi * .5 * sin((te - DEBUT) * .55)
    local vz = vertical(72 + 30 * sin(te * 1.5 + k * pi / 2), f * cadence(te, k % 2 * .5, .6))
    return -cos(penche) * 30 * f, -sin(penche) * 30 * f, vz
end
-- Grand jet au milieu de chaque couronne, plus haut au final
local GRAND = vertical(190, 1)
local function grand(te, k)
    local s = te - DEBUT
    local vz = vertical(s > 26 and 178 or 96 + 22 * sin(te * 2.1 + k), souffle(te, 10) * cadence(te, 0, .5))
    return 7 * sin(te * 1.9 + k), 7 * cos(te * 1.6), vz
end
-- Rangée le long de la mer : une vague qui court d'un bout à l'autre
local RANGEE = vertical(96, 1)
local function rangee(te, k)
    local s = te - DEBUT
    local onde = .5 + .5 * sin(te * 2.6 - k * .62)
    if FETE then -- la rangée fait égaliseur : chaque jet saute à sa hauteur sur chaque temps
        local b = V.Battement(te)
        local c = floor(b)
        local a = b - c
        a = a * a * (3 - 2 * a)
        onde = .15 + .85 * (h(k, c) * (1 - a) + h(k, c + 1) * a)
    elseif s > 30 then onde = max(onde, .75 + .25 * sin(te * 5 + k * pi)) end
    return 3 * sin(te + k), 14, vertical(18 + 74 * onde, souffle(te, 14 + k * .12))
end

local function piscine(t, detail)
    local n, g = detail and 10 or 7, detail and 3 or 0
    for k = 1, 10 do
        local cote = k % 2 == 0 and 1 or -1
        jet(-50 + cote * 52, -440 + floor((k - 1) / 2) * 25, 2, 2, arche, k, TUNNEL, 2.9, n + 2, g, t, couleur(k * .05, t, 238, 250, 255))
    end
    local s = t - DEBUT
    if s > 5 then
        for k = 1, 16 do
            local c, an = k > 8 and 1 or 0, k * pi / 4
            local rose = max(0, min(1, (s - 24) / 3)) * .22 -- l'eau se teinte à peine au final
            jet((c == 1 and -335 or 215) + cos(an) * 46, -525 + sin(an) * 46, 2, 2, couronne, k, COURONNE, 2.5, n, g, t, couleur(.3 + k / 16, t, 255, 250 - 90 * rose, 255 - 60 * rose))
        end
    end
    if s > 10 then for k = 1, 2 do jet(k == 1 and 215 or -335, -525, 2, 2, grand, k, GRAND, 4.6, n + 3, g * 3, t, couleur(.5 + k * .25, t, 244, 252, 255)) end end
    if s > 14 then for k = 0, 10 do jet(-440 + k * 74, -708, 2, 2, rangee, k, RANGEE, 2.6, n, g, t, couleur(k / 11, t, 240, 251, 255)) end end
end

-- ------------------------------------------------------------ fontaine de l'entrée
local FX, FY, JCT = 0, 552, vertical(74, 1)
local VOL = (JCT + sqrt(JCT * JCT - 2 * G * 20.3)) / G
local function lys(te, k) -- dix jets du bassin vers la coupe
    local f = souffle(te, (k % 5) * .18) * (FETE and .75 + .25 * cadence(te, k % 2 * .5, 0) or 1)
    local vz, an = vertical(64 + 10 * sin(te * 1.7 + k * pi / 2.5 * 2), f), k * pi / 5
    return -cos(an) * 46 / VOL * f, -sin(an) * 46 / VOL * f, vz
end
local COEUR = vertical(70, 1)
local function coeur(te)
    return 3 * sin(te * 3), 3 * cos(te * 2.3), vertical(7 + 2 * sin(te * 5), 1) + (COEUR - vertical(9, 1)) * souffle(te, 1.2)
end

local function fontaine(t, marche, detail)
    local v = t * 1.5
    v = v - floor(v)
    local R1, R2, n = 34.8, 37.5, detail and 20 or 12
    for k = 0, n - 1 do -- la coupe déborde tout autour
        local a, b = 2 * pi * k / n, 2 * pi * (k + 1) / n
        local ca, sa, cb, sb = cos(a), sin(a), cos(b), sin(b)
        carre(JETS, FX + ca * R1, FY + sa * R1, 33.6, FX + cb * R1, FY + sb * R1, 33.6, FX + cb * R2, FY + sb * R2, 14.8, FX + ca * R2, FY + sa * R2, 14.8, k % 2, -v, k % 2 + 1, .3 - v, 232, 248, 255, .5, .34)
        if k % 2 == 0 then
            local ph = t * 1.2 + h(k, 1)
            ph = ph - floor(ph)
            plat(SPRITES, ROND, FX + ca * (R2 + 2), FY + sa * (R2 + 2), 14.9, 3 + 8 * ph, 255, 255, 255, (1 - ph) * .5, k)
        end
    end
    jet(FX, FY, 34.8, 34.9, coeur, 1, marche and COEUR or vertical(9, 1), 2.2, marche and 10 or 5, marche and 5 or 0, t, 240, 251, 255)
    if marche then for k = 1, 10 do jet(FX + cos(k * pi / 5) * 58, FY + sin(k * pi / 5) * 58, 14.5, 34.9, lys, k, JCT, 2.1, detail and 11 or 8, detail and 3 or 0, t, couleur(k / 10, t, 240, 251, 255)) end end
end

-- ------------------------------------------------------------ joueurs dans l'eau : remous et éclaboussures
local ECLATS = {} -- { x, y, surface, début, force }
local function nageurs(t, o)
    for _, ply in ipairs(player.GetAll()) do
        local p, prof, e = ply:GetPos(), nil, nil
        local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
        if ply:Alive() and not ply:InVehicle() and not ply:IsDormant() then prof, e = V.Eau(x, y, z) end
        if prof and prof > 3 then
            local v = ply:GetVelocity()
            if not ply.VillaMouille and v.z < -150 then
                ECLATS[#ECLATS + 1] = { x, y, e.z, t, min(1, -v.z / 480) }
                sound.Play("ambient/water/water_splash" .. math.random(3) .. ".wav", o + Vector(x, y, e.z), 75, math.random(92, 108), .7)
            end
            ply.VillaMouille = true
            if prof < 80 then
                local f = min(1, sqrt(v.x * v.x + v.y * v.y) / 130)
                for i = 0, 2 do
                    local ph = t * (.55 + .5 * f) + i / 3
                    ph = ph - floor(ph)
                    plat(SPRITES, ROND, x, y, e.z + .4 + i * .04, 12 + 26 * ph, 255, 255, 255, (1 - ph) * min(1, ph * 5) * (.22 + .4 * f), i)
                end
                if f > .25 then plat(SPRITES, MOUSSE, x, y, e.z + .55, 17 + 2 * sin(t * 9), 255, 255, 255, .5 * f, t) end
            end
        elseif not prof then
            ply.VillaMouille = nil
        end
    end
    for i = #ECLATS, 1, -1 do
        local s = ECLATS[i]
        local a, f = t - s[4], s[5]
        if a > 1.2 or a < 0 then
            table.remove(ECLATS, i)
        else
            local x, y, z, r = s[1], s[2], s[3], a / 1.2
            for j = 0, 2 do local q = min(1, r * (1.3 - j * .3)) plat(SPRITES, ROND, x, y, z + .5 + j * .04, 10 + 70 * q * f, 255, 255, 255, (1 - q) * .8, j) end
            plat(SPRITES, MOUSSE, x, y, z + .7, (14 + 34 * r) * f + 6, 255, 255, 255, (1 - r) * .9, i)
            for j = 1, 5 do local an = j * 1.2566 + i debout(SPRITES, GERBE, x + cos(an) * (8 + 26 * r), y + sin(an) * (8 + 26 * r), z, 15 * f + 5, max(1, (200 * a - 210 * a * a) * f), 255, 255, 255, (1 - r) * .8, j % 2 == 0) end
            for j = 1, 18 do
                local an, vl, vz = 2 * pi * h(j, i), 30 + 70 * h(j, 2), (120 + 130 * h(j, 3)) * (.4 + .6 * f)
                local bz = vz * a - .5 * G * a * a
                if bz > 0 then sprite(SPRITES, GOUTTE, x + cos(an) * vl * a, y + sin(an) * vl * a, z + bz, 1.2, 2, 255, 255, 255, .9) end
            end
        end
    end
end

-- Outils de dessin pour la soirée et les jeux (cl_fete.lua, cl_jeux.lua et les suivants). Positions dans le repère de la villa.
V.Dessin = {
    JETS = JETS, SPRITES = SPRITES, LUMIERE = LUMIERE, FEUX = FEUX, LUEUR = LUEUR, ROND = ROND, VAPEUR = VAPEUR, PLEIN = PLEIN, carre = carre, sprite = sprite, plat = plat, debout = debout, h = h,
    Oeil = function() return OX, OY, OZ end,
}
-- Aplat d'une couleur, par ses quatre coins
function V.Dessin.aplat(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, r, g, b, a, a2)
    carre(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], r, g, b, a, a2)
end
-- Bâton de a vers b, tourné vers l'oeil ; l1, l2 : demi-largeurs
function V.Dessin.baton(L, ax, ay, az, bx, by, bz, l1, l2, r, g, b, a, a2)
    local vx, vy, vz, ex, ey, ez = bx - ax, by - ay, bz - az, (ax + bx) / 2 - OX, (ay + by) / 2 - OY, (az + bz) / 2 - OZ
    local sx, sy, sz = vy * ez - vz * ey, vz * ex - vx * ez, vx * ey - vy * ex
    local q = sqrt(sx * sx + sy * sy + sz * sz)
    if q < .001 then return end
    sx, sy, sz = sx / q, sy / q, sz / q
    V.Dessin.aplat(L, ax - sx * l1, ay - sy * l1, az - sz * l1, ax + sx * l1, ay + sy * l1, az + sz * l1, bx + sx * l2, by + sy * l2, bz + sz * l2, bx - sx * l2, by - sy * l2, bz - sz * l2, r, g, b, a, a2)
end

-- ------------------------------------------------------------ tout dessiner
local E = V.EffetParNom
local MAT = Matrix()

-- Assez près et pas derrière l'oeil
local function enVue(x, y, z, r, loin)
    local dx, dy, dz = x - OX, y - OY, z - OZ
    local d2 = dx * dx + dy * dy + dz * dz
    if d2 > loin * loin then return false end
    return d2 < r * r or dx * AX + dy * AY + dz * AZ > -r, d2
end

-- Début et fin d'un jeu d'eau : celui lancé avec E, ou la soirée (à la fin, l'eau retombe au lieu de disparaître)
local soir
local function marche(e, t)
    local a, b = V.Etat(e)
    if FETE then
        soir = { t - FETE, t }
        return soir[1], 1e9
    end
    if soir and t - soir[2] < 6 and t >= soir[2] and not (t >= a and t < b) then return soir[1], soir[2] + e.baisse end
    return a, b
end

function V.DessinerEffets()
    local d = V.Decor() -- l'état est sur le décor, pas sur les vitres qui appellent ce dessin
    if not d then return end
    local t, o, oeil, ang = CurTime(), d:GetPos(), EyePos(), EyeAngles()
    local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
    OX, OY, OZ = oeil.x - o.x, oeil.y - o.y, oeil.z - o.z
    AX, AY, AZ, DX, DY, DZ, HX, HY, HZ = av.x, av.y, av.z, dr.x, dr.y, dr.z, ha.x, ha.y, ha.z
    local l = sqrt(AX * AX + AY * AY)
    if l > .05 then PX, PY = AY / l, -AX / l else PX, PY = DX, DY end

    FETE = V.Fete(t)

    -- piscine et bassins d'abord, feux ensuite : le plus transparent dessous. En soirée, les jets tournent tout seuls et suivent le rythme.
    local debut, fin = marche(E.piscine, t)
    if t >= debut and t < fin + 4 and enVue(-70, -525, 60, 460, 1900) then
        EFFET, DEBUT, FIN = E.piscine, debut, fin
        piscine(t, (OX + 70) ^ 2 + (OY + 525) ^ 2 < 722500)
    end

    local vu, d2 = enVue(FX, FY, 40, 100, 1100)
    if vu then
        debut, fin = marche(E.fontaine, t)
        EFFET, DEBUT, FIN = E.fontaine, debut, fin
        fontaine(t, t >= debut and t < fin + 2, d2 < 250000)
    end

    vu, d2 = enVue(452, -600, 45, 80, 900)
    if vu then
        debut, fin = marche(E.jacuzzi, t)
        local f = V.Force(E.jacuzzi, t, debut, fin)
        bulles(452, -600, 39.7, 47, f > 0 and 30 or 6, .4 + .45 * f, f, t, 2)
        vapeur(452, -600, 39, 42, f > 0 and 9 or 4, 62, .10 + .12 * f, t, 3)
    end

    if enVue(-700, -655, 50, 60, 700) then
        debut, fin = V.Etat(E.douche)
        douche(-700, -655, 89.5, 7.9, t, debut, fin)
    end
    if enVue(710, 198, 230, 60, 600) then
        debut, fin = V.Etat(E.douche_bain)
        douche(710, 198, 266.6, 185.8, t, debut, fin)
    end

    nageurs(t, o)
    if V.MediaJoue and V.MediaJoue("sono") and enVue(-520, -135, 30, 110, 1000) then -- le pied des enceintes bat au rythme
        local v = FETE and .3 + .7 * V.Pouls(t) or .45 + .55 * abs(cos(t * 3.4)) ^ 3
        for i = -1, 1, 2 do plat(LUMIERE, LUEUR, -520 + i * 52, -138, 6.7, 30 + 5 * v, 255, 168, 70, .5 * v) end
    end

    for i = 1, 2 do
        local e, x, y, z, r = E.feu, -645, -500, -8.7, 27
        if i == 2 then e, x, y, z, r = E.brasero, -50, -575, -3.2, 21 end
        vu, d2 = enVue(x, y, z + 30, 90, 1300)
        if vu then
            debut, fin = V.Etat(e)
            local f, pres = V.Force(e, t, debut, fin), d2 < 360000
            if FETE then f = max(f, .85 * V.Pouls(t, 2.4) * min(1, FETE / 2)) end -- les flammes sautent sur le temps fort
            feu(x, y, z, r, nil, pres and 14 or 8, r * 1.15, f, 1, t, i)
            braises(x, y, z, r, nil, pres and 34 or 12, r * 3.4, f, 1, t, i)
            if f > 0 then gerbes(x, y, z, r, t, debut, i) end
        end
    end
    if OX < 216 and enVue(220, 0, 46, 60, 700) then
        debut, fin = V.Etat(E.cheminee)
        local f = V.Force(E.cheminee, t, debut, fin)
        if f < .98 then -- éteinte : un voile sombre sur les braises
            local a = .95 * (1 - f)
            carre(SPRITES, 218.8, -36.2, 39.3, 218.8, 36.2, 39.3, 218.8, 36.2, 34.8, 218.8, -36.2, 34.8, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], 14, 11, 10, a)
            carre(SPRITES, 224.2, -36.2, 39.3, 224.2, 36.2, 39.3, 218.8, 36.2, 39.3, 218.8, -36.2, 39.3, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], 14, 11, 10, a)
        end
        feu(221, 0, 38.6, 3, 34, 13, 15, 0, f, t, 5)
        braises(221, 0, 38.6, 3, 34, 9, 10, 0, f, t, 5)
    end

    if V.DessinerJeux then V.DessinerJeux(t, o) end
    if FETE then V.DessinerFete(t, FETE, o) end
    if JETS.n + SPRITES.n + FEUX.n + LUMIERE.n == 0 then return end
    local tr, tv, tb = V.TeinteEau()
    MAT:SetTranslation(o)
    cam.PushModelMatrix(MAT)
    envoyer(JETS, M_JET, tr, tv, tb)
    envoyer(SPRITES, M_SPRITE, tr, tv, tb)
    envoyer(FEUX, M_SPRITE)
    envoyer(LUMIERE, M_LUMIERE)
    cam.PopModelMatrix()
end

-- ------------------------------------------------------------ sons et lumière du feu
-- Boucles du jeu de base. vol : volume de près ; portee : on n'entend plus rien au-delà ; effet : seulement quand il tourne
local SONS = {
    { "ambient/fire/fire_small_loop1.wav", Vector(-645, -500, 0), .45, 420 },
    { "ambient/fire/fire_small_loop2.wav", Vector(-50, -575, 4), .45, 380 },
    { "ambient/fire/fire_small_loop2.wav", Vector(214, 0, 46), .35, 300, "cheminee" },
    { "ambient/water/water_run1.wav", Vector(0, 552, 26), .30, 420 },
    { "ambient/water/water_flow_loop1.wav", Vector(0, 552, 30), .40, 600, "fontaine" },
    { "ambient/water/water_in_boat1.wav", Vector(452, -600, 40), .55, 420, "jacuzzi" },
    { "ambient/water/water_flow_loop1.wav", Vector(-70, -520, 20), .60, 1100, "piscine" },
    { "ambient/water/water_run1.wav", Vector(-700, -655, 50), .50, 320, "douche" },
    { "ambient/water/water_run1.wav", Vector(710, 198, 230), .50, 260, "douche_bain" },
}
-- Bruit au moment où l'effet démarre
local DEPARTS = {
    feu = { "ambient/fire/mtov_flame2.wav", Vector(-645, -500, 10) }, brasero = { "ambient/fire/mtov_flame2.wav", Vector(-50, -575, 10) },
    cheminee = { "ambient/fire/ignite.wav", Vector(214, 0, 46) }, toilettes = { "ambient/machines/usetoilet_flush1.wav", Vector(604, 176, 204) },
}

local function couper(s)
    if IsValid(s.canal) then s.canal:Stop() end
    s.canal, s.demande, s.fort = nil, nil, nil
end

local function charger(s)
    s.demande = true
    sound.PlayFile("sound/" .. s[1], "noplay noblock", function(c)
        if not IsValid(c) then return end
        if not s.demande or IsValid(s.canal) then c:Stop() return end
        s.canal, s.fort = c, 0
        c:EnableLooping(true)
        c:SetVolume(0)
        c:Play()
    end)
end

local function ecouter(d, t)
    local o, oeil, dr = d:GetPos(), EyePos(), EyeAngles():Right()
    local dedans = V.Dedans(d)
    for _, s in ipairs(SONS) do
        local v, dx, dy, dz = 0, s[2].x + o.x - oeil.x, s[2].y + o.y - oeil.y, s[2].z + o.z - oeil.z
        local dist = sqrt(dx * dx + dy * dy + dz * dz)
        if dedans and dist < s[4] then
            v = s[3] * (1 - dist / s[4]) ^ 1.6
            if s[5] then local a, b = V.Etat(E[s[5]]) v = v * V.Force(E[s[5]], t, a, b) end
        end
        if v > .004 then
            s.muet = nil
            if not s.demande then charger(s) end
        elseif s.demande then
            s.muet = s.muet or t
            if t - s.muet > 4 then couper(s) end
        end
        if IsValid(s.canal) then
            s.fort = s.fort + (v - s.fort) * .35
            s.canal:SetVolume(min(1, s.fort))
            s.canal:SetPan(dist > 1 and (dx * dr.x + dy * dr.y + dz * dr.z) / dist * .7 or 0)
        end
    end
    for id, s in pairs(DEPARTS) do
        local a = V.Etat(E[id])
        if s.vu and a > s.vu and t - a < 1 and dedans then sound.Play(s[1], o + s[2], 70, 100, .8) end
        s.vu = a
    end
end

-- Les joueurs près du feu sont éclairés par les flammes
local FOYERS = { { "feu", -645, -500, 18 }, { "brasero", -50, -575, 20 }, { "cheminee", 196, 0, 50 } }
local function eclairer(d, t)
    local o, oeil = d:GetPos(), EyePos()
    for i, s in ipairs(FOYERS) do
        local dx, dy, dz = s[2] + o.x - oeil.x, s[3] + o.y - oeil.y, s[4] + o.z - oeil.z
        if dx * dx + dy * dy + dz * dz < 250000 then
            local a, b = V.Etat(E[s[1]])
            local f = V.Force(E[s[1]], t, a, b)
            local force = s[1] == "cheminee" and f * .7 or .8 + f
            local l = force > .05 and DynamicLight(7300 + i, true)
            if l then
                l.pos = Vector(s[2] + o.x, s[3] + o.y, s[4] + o.z)
                l.r, l.g, l.b = 255, 132, 48
                l.brightness = force * (1 + .18 * sin(t * 9 + i) + .12 * sin(t * 21))
                l.Decay, l.Size, l.DieTime = 900, 200, t + .25
            end
        end
    end
end

-- ------------------------------------------------------------ la tête sous l'eau : vue trouble et sons étouffés
local COULEUR = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = .05, ["$pp_colour_addb"] = .07, ["$pp_colour_brightness"] = -.03, ["$pp_colour_contrast"] = .86, ["$pp_colour_colour"] = .85, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local function sousLEau()
    local d = V.Decor()
    if not d then return false end
    local o, oeil = d:GetPos(), EyePos()
    return (V.Eau(oeil.x - o.x, oeil.y - o.y, oeil.z - o.z)) ~= nil
end
hook.Add("RenderScreenspaceEffects", "SunsetVilla.SousLEau", function()
    if not sousLEau() then return end
    DrawMaterialOverlay("effects/water_warp01", .06)
    DrawColorModify(COULEUR)
end)
local etouffe = false

-- ------------------------------------------------------------ rappel « E » à l'écran, petit et sans boîte
local vise, texte, fondu, prochain, sonAvant = nil, nil, 0, 0, 0

function V.ArreterEffets()
    if etouffe and IsValid(LocalPlayer()) then etouffe = false LocalPlayer():SetDSP(0) end
    ECLATS = {}
    for _, s in ipairs(SONS) do couper(s) end
    for _, s in pairs(DEPARTS) do s.vu = nil end
    vise, texte, fondu = nil, nil, 0
end

hook.Add("Think", "SunsetVilla.Effets", function()
    local t = RealTime()
    if t < prochain then return end
    prochain = t + .1
    local d, ply = V.Decor(), LocalPlayer()
    if not d or not IsValid(ply) then
        if sonAvant ~= 0 then sonAvant = 0 V.ArreterEffets() end
        return
    end
    sonAvant = 1
    local ct = CurTime()
    ecouter(d, ct)
    local sous = sousLEau()
    if sous ~= etouffe then etouffe = sous ply:SetDSP(sous and 14 or 0) end
    vise = nil
    if not V.Dedans(d) then return end
    eclairer(d, ct)
    if not ply:Alive() or ply:InVehicle() then return end
    local e, g = V.Viser(ply)
    vise = e and V.TexteEffet(e, g, ct)
    if vise then texte = vise end
end)

local taille
local function polices()
    if taille == ScrH() then return end
    taille = ScrH()
    surface.CreateFont("SunsetVilla.Touche", { font = "Roboto", size = math.max(12, ScrH() * 15 / 1080), weight = 800, extended = true, antialias = true })
    surface.CreateFont("SunsetVilla.Texte", { font = "Roboto", size = math.max(13, ScrH() * 17 / 1080), weight = 600, extended = true, antialias = true })
end

hook.Add("HUDPaint", "SunsetVilla.Effets", function()
    fondu = math.Approach(fondu, vise and 1 or 0, FrameTime() * 7)
    if fondu <= 0 or not texte then return end
    local x, y, touche = ScrW() / 2, ScrH() * .62, string.upper(input.LookupBinding("+use") or "E")
    local P = Sunset and Sunset.Epure
    if P and P.Touche and P.Texte and Sunset.CreateFont then -- sur le serveur : le style du HUD
        local police, ecart = Sunset:CreateFont("Medium", 16), P.U(8)
        local lt = P.LargeurTouche(touche, 13)
        x = x - (lt + ecart + P.Largeur(texte, police)) / 2
        P.Touche(x, y, touche, 13, fondu)
        P.Texte(texte, police, x + lt + ecart, y, P.cTexte, nil, nil, fondu)
        return
    end
    polices()
    surface.SetFont("SunsetVilla.Touche")
    local tw, th = surface.GetTextSize(touche)
    surface.SetFont("SunsetVilla.Texte")
    local lw = surface.GetTextSize(texte)
    local c = math.max(tw + 10, th + 6)
    x = math.Round(x - (c + 8 + lw) / 2)
    draw.RoundedBox(5, x, math.Round(y - (th + 6) / 2), c, th + 6, Color(32, 37, 66, 235 * fondu))
    draw.SimpleText(touche, "SunsetVilla.Touche", x + c / 2, y, Color(238, 240, 255, 255 * fondu), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleTextOutlined(texte, "SunsetVilla.Texte", x + c + 8, y, Color(238, 240, 255, 255 * fondu), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 170 * fondu))
end)

