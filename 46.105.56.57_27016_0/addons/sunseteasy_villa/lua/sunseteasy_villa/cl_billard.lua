-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_billard.lua
-- Villa sur l'île : le billard à l'écran. Billes, queue, visée. Les règles et le calcul du coup sont dans sh_billard.lua.
local V = SunsetVilla
local B, D, UI = V.Billard, V.Dessin, V.UI
local R, BX, BY, BZ = B.R, B.X, B.Y, B.Z
local sin, cos, sqrt, min, max, floor, abs, pi = math.sin, math.cos, math.sqrt, math.min, math.max, math.floor, math.abs, math.pi
local J = {}
V.JeuxCl.billard = J

local table0 = B.Placer()        -- table au repos : le triangle est en place
local vu, sim, simNo, reste       -- dernier état reçu, coup en cours, son numéro
local chutes = {}                 -- billes qui tombent dans une poche
local cap, site, effet, charge = 0, .42, 0, nil -- ma visée : direction, hauteur de la caméra, effet, début de l'appui
local autre = { a = 0, f = 0, va = 0, vf = 0, t = -9 } -- visée de l'adversaire
local envoi, libre, bascule = 0, false, 0

net.Receive("SunsetVilla.Queue", function()
    autre.va, autre.vf, autre.t = net.ReadFloat(), net.ReadFloat(), RealTime()
end)

-- ------------------------------------------------------------ le coup en cours
local direct = true -- faux quand on rattrape un coup déjà commencé : pas de bruit
local function choc(x, y, q, genre, i)
    if genre == 3 then chutes[#chutes + 1] = { i, x, y, RealTime() } end
    if not direct or q < 4 then return end
    local vol = min(1, q / 130) ^ .7
    if genre == 1 then V.Son("bille", Vector(BX + x, BY + y, BZ), vol * .8, 94 + math.random(0, 12))
    elseif genre == 2 then V.Son("bande", Vector(BX + x, BY + y, BZ), vol * .5, 94 + math.random(0, 12))
    else V.Son("poche", Vector(BX + x, BY + y, BZ), .7, 95 + math.random(0, 10)) end
end

local function avancer(T, t)
    if T ~= vu then
        vu = T
        if T.coup and simNo ~= T.no then
            local c = T.coup
            sim, simNo, reste = B.Lancer(T.b, c[1] / 32768, c[2] / 32768, c[3] / 1000 * B.MAX, c[4] / 100), T.no, true
            sim.choc, sim.frappe = choc, false
        elseif not T.coup then
            sim, simNo = nil, nil
        end
    end
    if not sim or t < T.coup[5] then return end
    if not sim.frappe then
        sim.frappe = true
        if t - T.coup[5] < .3 then V.Son("queue", Vector(BX + T.b.x[0], BY + T.b.y[0], BZ), .35 + .65 * T.coup[3] / 1000) end
    end
    local but = floor((t - T.coup[5]) / B.Pas)
    direct = but - sim.n < 40
    for _ = 1, 400 do
        if not reste or sim.n >= but then break end
        reste = B.Avancer(sim)
    end
end

-- ------------------------------------------------------------ billes : une sphère par numéro, qui roule vraiment
local MAT
local mailles, tours, derniers = {}, {}, {}
local function maille(i)
    local tri, N, M = {}, 14, 9
    local cx, cy = i % 4, floor(i / 4)
    local function p(a, b)
        local s = sin(pi * b / M)
        return { pos = Vector(cos(2 * pi * a / N) * s * R, sin(2 * pi * a / N) * s * R, cos(pi * b / M) * R), u = (cx + .03 + .94 * a / N) / 4, v = (cy + .03 + .94 * b / M) / 4, color = color_white }
    end
    for b = 0, M - 1 do
        for a = 0, N - 1 do
            if b > 0 then tri[#tri + 1] = p(a, b) tri[#tri + 1] = p(a + 1, b) tri[#tri + 1] = p(a + 1, b + 1) end
            if b < M - 1 then tri[#tri + 1] = p(a, b) tri[#tri + 1] = p(a + 1, b + 1) tri[#tri + 1] = p(a, b + 1) end
        end
    end
    local m = Mesh(MAT)
    m:BuildFromTriangles(tri)
    return m
end

-- Rotation d'une bille : neuf nombres (lignes x, y, z)
local function tourner(i, dx, dy)
    local m, d = tours[i], sqrt(dx * dx + dy * dy)
    if not m or d < 1e-5 then return end
    if d > 12 then return end -- replacée à la main
    local kx, ky, a = -dy / d, dx / d, d / R
    local c, s = cos(a), sin(a)
    local q = 1 - c
    local r1, r2, r3, r4, r5, r6, r7, r8, r9 = c + kx * kx * q, kx * ky * q, ky * s, kx * ky * q, c + ky * ky * q, -kx * s, -ky * s, kx * s, c
    for k = 1, 3 do
        local x, y, z = m[k], m[k + 3], m[k + 6]
        m[k], m[k + 3], m[k + 6] = r1 * x + r2 * y + r3 * z, r4 * x + r5 * y + r6 * z, r7 * x + r8 * y + r9 * z
    end
end
local function orienter(i) -- au hasard, mais un numéro vers le haut
    local a, p = i * 2.4, (i % 5 - 2) * .22 + pi / 2
    local c, s, cp, sp = cos(a), sin(a), cos(p), sin(p)
    tours[i] = { c * cp, -s, c * sp, s * cp, c, s * sp, -sp, 0, cp }
end

local place
local function bille(i, x, y, z, o)
    local m = tours[i]
    for k = 0, 2 do
        for q = 0, 2 do place:SetField(k + 1, q + 1, m[k * 3 + q + 1]) end
    end
    place:SetField(1, 4, o.x + x) place:SetField(2, 4, o.y + y) place:SetField(3, 4, o.z + z)
    cam.PushModelMatrix(place)
    mailles[i]:Draw()
    cam.PopModelMatrix()
end

-- Volume de la bille : ombre dessous et reflet dessus, sur un carré tourné vers l'oeil
local OMBRE = { 513 / 1024, 769 / 1024, 767 / 1024, 1023 / 1024 }
local function volume(x, y, z, fort)
    local ox, oy, oz = D.Oeil()
    local dx, dy, dz = ox - x, oy - y, oz - z
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d < 4 then return end
    local k = R / d
    local l = R * (1 - k) * 1.04
    D.sprite(D.FEUX, OMBRE, x + dx * k, y + dy * k, z + dz * k, l, l, 255 * fort, 255 * fort, 255 * fort, 1)
end

-- ------------------------------------------------------------ queue et ligne de visée
local function queue(x, y, a, recul, lr, lv, lb)
    local dx, dy = cos(a), sin(a)
    local d0, z0 = R + .5 + recul, BZ + R + .25
    local function p(d) return BX + x - dx * d, BY + y - dy * d, z0 + (d - R) * .115 end
    local L = D.FEUX
    for _, s in ipairs({ { 0, .5, .24, .25, 70, 120, 190 }, { .5, 1.6, .26, .28, 240, 236, 224 }, { 1.6, 33, .28, .46, 214, 172, 112 }, { 33, 34, .48, .48, 220, 178, 96 }, { 34, 56, .48, .66, 62, 34, 26 }, { 56, 57.4, .68, .66, 26, 24, 26 } }) do
        local ax, ay, az = p(d0 + s[1])
        local bx, by, bz = p(d0 + s[2])
        D.baton(L, ax, ay, az, bx, by, bz, s[3], s[4], s[5] * lr * .72, s[6] * lv * .72, s[7] * lb * .72, 1)
        D.baton(L, ax, ay, az + s[3] * .4, bx, by, bz + s[4] * .4, s[3] * .4, s[4] * .4, s[5] * lr, s[6] * lv, s[7] * lb, .8)
    end
end

local function trait(x1, y1, x2, y2, l, a)
    local dx, dy = x2 - x1, y2 - y1
    local d = sqrt(dx * dx + dy * dy)
    if d < .05 then return end
    dx, dy = -dy / d * l, dx / d * l
    local z = BZ + .16
    D.aplat(D.FEUX, BX + x1 + dx, BY + y1 + dy, z, BX + x2 + dx, BY + y2 + dy, z, BX + x2 - dx, BY + y2 - dy, z, BX + x1 - dx, BY + y1 - dy, z, 255, 255, 255, a)
end
local function rond(x, y, r, a)
    for k = 0, 15 do trait(x + cos(k * pi / 8) * r, y + sin(k * pi / 8) * r, x + cos((k + 1) * pi / 8) * r, y + sin((k + 1) * pi / 8) * r, .07, a) end
end

-- Jusqu'où va la blanche, et quelle bille elle touche
local function viser(b, dx, dy)
    local x, y, loin, touche = b.x[0], b.y[0], 200
    for i = 1, 15 do
        if b.x[i] then
            local ex, ey = b.x[i] - x, b.y[i] - y
            local p = ex * dx + ey * dy
            local e2 = ex * ex + ey * ey - p * p
            if p > 0 and e2 < 4 * R * R then
                local d = p - sqrt(4 * R * R - e2)
                if d < loin then loin, touche = d, i end
            end
        end
    end
    if abs(dx) > 1e-4 then local d = ((dx > 0 and 42.7 - R or R - 42.7) - x) / dx if d < loin then loin, touche = d, nil end end
    if abs(dy) > 1e-4 then local d = ((dy > 0 and 20.7 - R or R - 20.7) - y) / dy if d < loin then loin, touche = d, nil end end
    return max(0, loin), touche
end

local function force()
    if not charge then return 0 end
    local k = (RealTime() - charge) / 1.3 % 2
    k = k > 1 and 2 - k or k
    return .03 + .97 * k ^ 1.4
end

function J.Dessiner(T, t, o)
    if not MAT then
        MAT = Material("models/sunseteasy/qg_villa/boules")
        place = Matrix()
        for i = 0, 15 do mailles[i] = maille(i) orienter(i) end
    end
    if T then avancer(T, t) elseif vu then vu, sim, simNo = nil, nil, nil end
    local b = sim or T and T.b or table0
    local lr, lv, lb = V.Lumiere(BX, BY, BZ)
    lr, lv, lb = min(1, lr * 1.2), min(1, lv * 1.2), min(1, lb * 1.2)
    MAT:SetVector("$color2", Vector(lr, lv, lb))
    render.SetMaterial(MAT)
    local apres = sim and reste and T.coup and t > T.coup[5] and max(0, min(B.Pas, t - T.coup[5] - sim.n * B.Pas)) or 0
    for i = 0, 15 do
        local x, y = b.x[i], b.y[i]
        if x then
            if apres > 0 then x, y = x + sim.vx[i] * apres, y + sim.vy[i] * apres end
            local d = derniers[i]
            if d then tourner(i, x - d[1], y - d[2]) d[1], d[2] = x, y else derniers[i] = { x, y } end
            bille(i, BX + x, BY + y, BZ + R, o)
            volume(BX + x, BY + y, BZ + R, (lr + lv + lb) / 3)
            D.plat(D.SPRITES, D.LUEUR, BX + x, BY + y, BZ + .12, R * 1.9, 0, 0, 0, .75)
        end
    end
    local rt = RealTime()
    for k = #chutes, 1, -1 do
        local c = chutes[k]
        local a = (rt - c[4]) / .28
        if a >= 1 then table.remove(chutes, k) else bille(c[1], BX + c[2], BY + c[3], BZ + R - 7 * a * a, o) end
    end

    if not T or T.phase ~= "jeu" then return end
    local n = V.MonNumero(T)
    if T.coup then -- la queue finit son geste
        local a = t - T.coup[5]
        if a < .5 then queue(T.b.x[0], T.b.y[0], math.atan2(T.coup[2], T.coup[1]), a < 0 and 9 * T.coup[3] / 1000 * min(1, -a / .12) or -1.1 * min(1, a / .1), lr, lv, lb) end
        return
    end
    local x, y = T.b.x[0], T.b.y[0]
    if n == T.tour and V.EnJeu() == "billard" then
        local dx, dy = cos(cap), sin(cap)
        local d, i = viser(T.b, dx, dy)
        local gx, gy = x + dx * d, y + dy * d
        trait(x + dx * R, y + dy * R, gx - dx * R, gy - dy * R, .07, .55)
        rond(gx, gy, R, .7)
        if i then
            local ex, ey = (T.b.x[i] - gx) / (2 * R), (T.b.y[i] - gy) / (2 * R)
            local p = dx * ex + dy * ey
            trait(T.b.x[i] + ex * R, T.b.y[i] + ey * R, T.b.x[i] + ex * (R + 11 * p), T.b.y[i] + ey * (R + 11 * p), .07, .6)
            local sx, sy = dx - ex * p, dy - ey * p
            local q = sqrt(sx * sx + sy * sy)
            if q > .05 then trait(gx + sx / q * R, gy + sy / q * R, gx + sx / q * (R + 8 * q), gy + sy / q * (R + 8 * q), .05, .35) end
        end
        queue(x, y, cap, .6 + 9 * force(), lr, lv, lb)
    elseif rt - autre.t < 3 then
        local k = min(1, FrameTime() * 9)
        autre.a = autre.a + ((autre.va - autre.a + pi) % (2 * pi) - pi) * k
        autre.f = autre.f + (autre.vf - autre.f) * k
        queue(x, y, autre.a, .6 + 9 * autre.f, lr, lv, lb)
    end
end

-- ------------------------------------------------------------ écran de jeu
function J.Ouvrir() charge, effet, site = nil, 0, .42 end

local function aMoi(T, n) return T.phase == "jeu" and T.tour == n and not T.coup end

function J.Penser(T, n)
    local dx, dy = V.Souris()
    local a = aMoi(T, n)
    if a ~= libre then
        libre, bascule = a, RealTime()
        if a then
            charge, effet = nil, 0
            local i, mieux = nil, 1e9 -- on commence tourné vers la bille la plus proche qui compte
            local camp = T.camp and T.camp[n]
            if camp and B.Reste(T.b, camp) == 0 then camp = nil i = 8 end
            for k = 1, 15 do
                if i ~= 8 and T.b.x[k] and k ~= 8 and (not camp or B.Camp(k) == camp) then
                    local d = (T.b.x[k] - T.b.x[0]) ^ 2 + (T.b.y[k] - T.b.y[0]) ^ 2
                    if d < mieux then i, mieux = k, d end
                end
            end
            if i and T.b.x[i] then cap = math.atan2(T.b.y[i] - T.b.y[0], T.b.x[i] - T.b.x[0]) end
        end
    end
    if not a then return end
    local fin = (input.IsKeyDown(KEY_LSHIFT) or charge) and .16 or 1
    cap = (cap - dx * .0021 * fin) % (2 * pi)
    site = math.Clamp(site + dy * .0016, .2, 1.3)
    if T.b and RealTime() > envoi and T.b.x[0] then
        envoi = RealTime() + .12
        if #player.GetAll() > 1 then V.EnvoyerJeu("billard", "viser", { cap, force() }) end
    end
end

function J.Clic(T, n, b)
    if not aMoi(T, n) then return end
    if b == MOUSE_LEFT then charge = RealTime() elseif b == MOUSE_RIGHT then charge = nil end
end
function J.Lacher(T, n, b)
    if b ~= MOUSE_LEFT or not charge or not aMoi(T, n) then return end
    local f = force()
    charge = nil
    V.EnvoyerJeu("billard", "tirer", { floor(cos(cap) * 32768 + .5), floor(sin(cap) * 32768 + .5), floor(f * 1000), floor(effet * 100 + .5) })
end
function J.Molette(_, _, s) effet = math.Clamp(effet + s * .25, -1, 1) end

function J.Vue(T, n)
    if aMoi(T, n) then
        local x, y = BX + T.b.x[0], BY + T.b.y[0]
        local dx, dy, c, s = cos(cap), sin(cap), cos(site), sin(site)
        return Vector(x - dx * c * 44, y - dy * c * 44, BZ + 3 + s * 44), Vector(x + dx * 10, y + dy * 10, BZ + 1), 58, 6 + 24 * min(1, (RealTime() - bascule) / .7)
    end
    return Vector(BX, BY - 46, BZ + 58), Vector(BX, BY + 1, BZ), 66
end

local CAMPS = { "pleines", "rayées" }
local function joueur(T, i)
    local q, camp = T.j[i], T.camp and T.camp[i]
    if not camp then return q.nom end
    local r = B.Reste(T.b, camp)
    return q.nom .. " (" .. CAMPS[camp] .. " : " .. (r == 0 and "la noire !" or r) .. ")"
end
function J.Resume(T) return T.deux and joueur(T, 1) .. "  contre  " .. joueur(T, 2) or "Billard : " .. T.j[1].nom .. " s'entraîne" end

function J.Tete(T, n, l, h)
    local u, TJ = UI.U, V.TexteJeu
    local t = CurTime()
    if T.deux then
        TJ(joueur(T, 1), "Moyen", l / 2 - u(30), u(34), T.tour == 1 and UI.OR or UI.CLAIR, TEXT_ALIGN_RIGHT)
        TJ(joueur(T, 2), "Moyen", l / 2 + u(30), u(34), T.tour == 2 and UI.OR or UI.CLAIR, TEXT_ALIGN_LEFT)
    end
    if T.info then TJ(T.info, "Petit", l / 2, u(62), UI.CLAIR) end
    if T.phase ~= "jeu" or T.coup then return end
    if T.tour ~= n then return TJ("C'est à " .. T.j[3 - n].nom .. " de jouer", "Moyen", l / 2, h - u(64)) end
    if T.limite then
        local r = max(0, math.ceil(T.limite - t))
        if r <= 20 then TJ(r .. " s", "Titre", l / 2, u(92), r <= 8 and UI.OR or UI.CLAIR) end
    end
    local f = force()
    local x, y, w = l / 2 - u(130), h - u(86), u(260)
    surface.SetDrawColor(0, 0, 0, 130)
    surface.DrawRect(x, y, w, u(5))
    surface.SetDrawColor(226, 182 - 90 * f, 104 - 60 * f, 255)
    surface.DrawRect(x, y, w * f, u(5))
    TJ("Souris : viser     Clic maintenu puis lâché : tirer     Maj : viser plus fin     Molette : effet " .. (effet > 0 and "avant" or effet < 0 and "arrière" or "(aucun)") .. (effet ~= 0 and " " .. abs(effet) * 100 .. " %" or ""), "Petit", l / 2, h - u(58))
end

