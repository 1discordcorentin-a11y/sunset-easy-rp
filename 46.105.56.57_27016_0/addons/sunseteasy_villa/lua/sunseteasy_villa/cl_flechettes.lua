-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_flechettes.lua
-- Villa sur l'île : les fléchettes à l'écran. Les règles sont dans sh_flechettes.lua.
local V = SunsetVilla
local F, D, UI = V.Flechettes, V.Dessin, V.UI
local sin, cos, min, max, pi = math.sin, math.cos, math.min, math.max, math.pi
local J = {}
V.JeuxCl.flechettes = J

local u, v, appui = 0, 0, nil -- endroit visé, heure de l'appui
local plantees = {}           -- heure de chaque fléchette déjà entendue
local COULEURS = { { 206, 48, 40 }, { 40, 110, 190 } }

-- La main tremble, un peu plus quand on garde trop longtemps
local function tremble(t)
    local k = .6 + (appui and max(0, RealTime() - appui - 1) * .9 or 0)
    return k * (sin(t * 1.7) * .9 + sin(t * 3.1 + 1) * .5), k * (sin(t * 2.1 + 2) * .8 + sin(t * 3.7) * .5)
end
local function vise()
    local a, b = tremble(RealTime())
    return u + a, v + b
end

-- Une fléchette : pointe, corps, tige, ailettes. x, y, z = la pointe ; elle arrive vers -x
local function flechette(x, y, z, monte, c, lr, lv, lb)
    local L, B = D.FEUX, D.baton
    local function p(d) return x + d, y, z + d * monte end
    local ax, ay, az = p(0)
    for _, s in ipairs({ { 1.2, .06, 190, 192, 198 }, { 3.6, .24, 206, 168, 92 }, { 5.2, .11, 40, 38, 42 } }) do
        local bx, by, bz = p(s[1])
        B(L, ax, ay, az, bx, by, bz, s[2], s[2], s[3] * lr, s[4] * lv, s[5] * lb, 1)
        ax, ay, az = bx, by, bz
    end
    local x1, _, z1 = p(4.8)
    local x2, _, z2 = p(7)
    for k = 0, 1 do
        local dy, dz = k == 0 and .85 or 0, k == 1 and .85 or 0
        D.aplat(L, x1, y, z1, x1 + .5, y + dy, z1 + dz, x2, y + dy, z2 + dz, x2, y, z2, c[1] * lr, c[2] * lv, c[3] * lb, 1)
        D.aplat(L, x1, y, z1, x1 + .5, y - dy, z1 - dz, x2, y - dy, z2 - dz, x2, y, z2, c[1] * lr * .8, c[2] * lv * .8, c[3] * lb * .8, 1)
    end
end

local function cercle(x, y, z, r, l, a, rr, g, b)
    for k = 0, 23 do
        local a1, a2 = k * pi / 12, (k + 1) * pi / 12
        local c1, s1, c2, s2 = cos(a1), sin(a1), cos(a2), sin(a2)
        D.aplat(D.FEUX, x, y + c1 * r, z + s1 * r, x, y + c2 * r, z + s2 * r, x, y + c2 * (r + l), z + s2 * (r + l), x, y + c1 * (r + l), z + s1 * (r + l), rr, g, b, a)
    end
end

function J.Dessiner(T, t)
    if not T then return end
    local lr, lv, lb = V.Lumiere(F.X + 10, F.Y, F.Z)
    local c = COULEURS[T.tour] or COULEURS[1]
    for i, f in ipairs(T.fl) do
        local a = (t - f[4]) / .22 -- en vol, puis plantée
        local y, z = F.Y + f[1], F.Z + f[2]
        if a < 1 then
            a = max(0, a)
            flechette(F.X + 76 * (1 - a), F.Y + f[1] * a, F.Z + 2 + (f[2] - 2) * a + 9 * a * (1 - a), .25 - .3 * a, c, lr, lv, lb)
        else
            local choc = max(0, 1 - (a - 1) / 1.6)
            flechette(F.X - .5, y, z, .05 + (i % 3) * .03 + .12 * choc * sin(t * 60), c, lr, lv, lb)
            if plantees[i] ~= f[4] then
                plantees[i] = f[4]
                if a < 3 then V.Son("flechette", Vector(F.X, y, z), .8, 96 + i * 3) end
            end
        end
    end
    if V.EnJeu() ~= "flechettes" or T.phase ~= "jeu" or V.MonNumero(T) ~= T.tour or T.reste <= 0 then return end
    local a, b = vise()
    local q = appui and F.Cercle(RealTime() - appui) or 1
    cercle(F.X + .6, F.Y + a, F.Z + b, .22, .1, 1, 255, 255, 255)
    cercle(F.X + .6, F.Y + a, F.Z + b, .5 + F.Ecart(q) * 1.15, .16, appui and .95 or .4, 255, 214 - 60 * q, 120 - 40 * q)
end

function J.Ouvrir() u, v, appui = 0, -2, nil end
function J.Penser(T, n)
    local dx, dy = V.Souris()
    u, v = math.Clamp(u + dx * .022, -17, 17), math.Clamp(v - dy * .022, -17, 17)
    if T.tour ~= n or T.reste <= 0 or T.phase ~= "jeu" then appui = nil end
end
function J.Clic(T, n, b)
    if T.phase ~= "jeu" or T.tour ~= n or T.reste <= 0 then return end
    if b ~= MOUSE_LEFT then appui = nil return end
    appui = RealTime()
    V.EnvoyerJeu("flechettes", "armer")
end
function J.Lacher(T, n, b)
    if b ~= MOUSE_LEFT or not appui then return end
    local a, c = vise()
    local d = RealTime() - appui
    appui = nil
    if d > .12 then V.EnvoyerJeu("flechettes", "lancer", { a, c }) end
end

function J.Vue() return Vector(F.X + 78, F.Y, F.Z + 3), Vector(F.X, F.Y + u * .12, F.Z + v * .12), 36 end
function J.Resume(T) return T.deux and T.j[1].nom .. " " .. T.tot[1] .. "  contre  " .. T.j[2].nom .. " " .. T.tot[2] or "Fléchettes : " .. T.j[1].nom .. " " .. T.tot[1] end

function J.Tete(T, n, l, h)
    local U, TJ = UI.U, V.TexteJeu
    TJ("Volée " .. min(T.volee, T.max) .. " / " .. T.max, "Petit", l / 2, U(28), UI.GRIS)
    if T.deux then
        TJ(T.j[1].nom .. "   " .. T.tot[1], "Titre", l / 2 - U(30), U(56), T.tour == 1 and UI.OR or UI.CLAIR, TEXT_ALIGN_RIGHT)
        TJ(T.tot[2] .. "   " .. T.j[2].nom, "Titre", l / 2 + U(30), U(56), T.tour == 2 and UI.OR or UI.CLAIR, TEXT_ALIGN_LEFT)
    else
        TJ(T.tot[1], "Geant", l / 2, U(64), UI.OR)
    end
    local f = T.fl[#T.fl]
    if f and T.derniere and CurTime() - f[4] > .22 then
        local s = 0
        for _, q in ipairs(T.fl) do s = s + q[3] end
        TJ(T.derniere .. "     Volée : " .. s, "Moyen", l / 2, h - U(92))
    end
    if T.phase ~= "jeu" then return end
    if T.tour ~= n then return TJ("C'est à " .. T.j[3 - n].nom .. " de lancer", "Moyen", l / 2, h - U(58)) end
    local r = T.limite and math.ceil(T.limite - CurTime()) or 99
    if r <= 10 then TJ(max(0, r) .. " s", "Titre", l / 2, U(98), UI.OR) end
    if T.reste > 0 then TJ("Souris : viser     Clic maintenu, lâche quand le cercle est petit     Il te reste " .. T.reste .. (T.reste > 1 and " fléchettes" or " fléchette"), "Petit", l / 2, h - U(58)) end
end

