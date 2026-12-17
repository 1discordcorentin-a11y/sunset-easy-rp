-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_arcade.lua
-- Villa sur l'île : l'écran de la borne d'arcade. Les règles du serpent sont dans sh_arcade.lua.
local V = SunsetVilla
local A, UI = V.Arcade, V.UI
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local J = {}
V.JeuxCl.arcade = J

-- Dalle de l'écran : coin haut gauche, inclinaison, taille en points (20 points par unité)
local COIN, PENCHE, L, H = Vector(-461, 304.86, 244.43), Angle(0, 0, 80.6), 520, 365
local C = 22                                                  -- points par case
local X0, Y0 = floor((L - A.L * C) / 2), 30
local FOND, NOIR, VERT, TETE, FRUIT, TXT, OR, CADRE = Color(10, 14, 26), Color(4, 6, 12), Color(74, 214, 130), Color(170, 255, 190), Color(255, 92, 84), Color(224, 236, 255), Color(255, 206, 96), Color(40, 60, 110)

local s, vir, graine, depart, recus          -- partie rejouée ici : serpent, virages par pas, recus = virages déjà comptés
local attente, prochain = {}, 0              -- mes virages pas encore confirmés ; premier pas libre
local moi = false

local function refaire(T)
    s, vir, recus = A.Neuf(T.graine), {}, #T.tours
    for i = 1, #T.tours, 2 do vir[T.tours[i]] = T.tours[i + 1] end
    for _, q in ipairs(attente) do vir[q[1]] = vir[q[1]] or q[2] end
end

net.Receive("SunsetVilla.Arcade", function()
    local pas, dir = net.ReadUInt(16), net.ReadUInt(3)
    local T = V.PartieDe("arcade")
    if not T or not T.tours or not s then return end
    T.tours[#T.tours + 1], T.tours[#T.tours + 2] = pas, dir
    if moi then
        local q = table.remove(attente, 1)
        if q and q[1] == pas and q[2] == dir then return end
        refaire(T) -- le serveur a joué ce virage à un autre pas : on s'aligne sur lui
    else
        vir[pas] = dir
        if s.n >= pas then refaire(T) end
    end
end)

local function avancer(T, t)
    moi = V.MonNumero(T) == T.tour
    if not T.depart then s, depart = nil, nil return end
    if not s or depart ~= T.depart or graine ~= T.graine then
        depart, graine, attente, prochain = T.depart, T.graine, {}, 0
        refaire(T)
    end
    local retard = moi and 0 or A.RETARD + .25
    for _ = 1, 4000 do
        if s.mort or T.depart + s.t + A.Duree(s) + retard > t then break end
        local avant = s.score
        A.Pas(s, vir[s.n + 1])
        if t - T.depart - s.t - retard < .4 then
            if s.mort then V.Son("perdu", J.Lieu, .6) elseif s.score > avant then V.Son("point", J.Lieu, .5, min(150, 96 + s.score)) end
        end
    end
end
J.Lieu = Vector(-448, 303, 236)

local function rect(c, x, y, l, h) surface.SetDrawColor(c) surface.DrawRect(x, y, l, h) end
local function case(c, n, r) rect(c, X0 + (n % 64 - 1) * C + r, Y0 + (floor(n / 64) - 1) * C + r, C - 2 * r, C - 2 * r) end
local function texte(t, p, x, y, c, a) draw.SimpleText(t, "SunsetVilla.A" .. p, x, y, c or TXT, a or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end

local pret
function J.Dessiner(T, t, o)
    if not pret then
        pret = true
        surface.CreateFont("SunsetVilla.A1", { font = "Courier New", size = 26, weight = 900, extended = true, antialias = true })
        surface.CreateFont("SunsetVilla.A2", { font = "Courier New", size = 62, weight = 900, extended = true, antialias = true })
    end
    if T then avancer(T, t) else s, depart = nil, nil end
    local ox, oy = V.Dessin.Oeil()
    if oy > 304 or (ox + 448) ^ 2 + (oy - 304) ^ 2 > 122500 then return end
    local rec = V.Lire(nil, "rec")
    cam.Start3D2D(o + COIN, PENCHE, .05)
    rect(NOIR, 0, 0, L, H)
    if T and (s or T.scores and T.scores[T.tour]) then
        local score = s and s.score or T.scores[T.tour]
        texte(UI.Couper(T.j[T.tour].nom, "SunsetVilla.A1", 250), "1", X0, 15, TXT, TEXT_ALIGN_LEFT)
        texte(string.format("%03d", score), "1", L - X0, 15, OR, TEXT_ALIGN_RIGHT)
        rect(CADRE, X0 - 3, Y0 - 3, A.L * C + 6, A.H * C + 6)
        rect(FOND, X0, Y0, A.L * C, A.H * C)
        if s then
            for i = s.queue, s.tete - 1 do case(VERT, s.c[i], 1) end
            case(TETE, s.c[s.tete], 0)
            if s.f and not s.mort then case(FRUIT, s.f, 3 + 1.5 * sin(t * 6)) end
        end
        if not s or s.mort then
            rect(Color(4, 6, 12, 190), 0, 130, L, 120)
            texte("PERDU", "2", L / 2, 172, FRUIT)
            texte(T.nouveau == T.tour and "NOUVEAU RECORD !" or "SCORE " .. score, "1", L / 2, 222, OR)
        elseif t < T.depart then
            texte(math.ceil(T.depart - t), "2", L / 2, 190, OR)
        end
    elseif T and T.phase == "jeu" then
        texte(UI.Couper(T.j[T.tour].nom, "SunsetVilla.A2", L - 40), "2", L / 2, 120, VERT)
        texte("À TOI DE JOUER", "1", L / 2, 186)
        if t % 1 < .65 then texte("ESPACE POUR COMMENCER", "1", L / 2, 236, OR) end
        if T.scores[1] then texte("À BATTRE : " .. T.scores[1], "1", L / 2, 306) end
    else
        texte("SERPENT", "2", L / 2, 96, VERT)
        for i = 0, 9 do rect(i == 9 and TETE or VERT, (t * 70 + i * 24) % (L + 260) - 240, 162 + 14 * sin(t * 2.4 + i * .55), 21, 21) end
        if t % 1 < .65 then texte("E POUR JOUER", "1", L / 2, 244, OR) end
        if rec and rec.score > 0 then texte("RECORD " .. rec.score .. "  " .. UI.Couper(rec.nom, "SunsetVilla.A1", 260), "1", L / 2, 312) end
    end
    surface.SetDrawColor(0, 0, 0, 46) -- lignes d'un vieil écran
    for y = 0, H, 4 do surface.DrawRect(0, y, L, 1) end
    cam.End3D2D()
end

-- ------------------------------------------------------------ commandes
local DIR = { [KEY_UP] = 1, [KEY_RIGHT] = 2, [KEY_DOWN] = 3, [KEY_LEFT] = 4, [KEY_Z] = 1, [KEY_W] = 1, [KEY_D] = 2, [KEY_S] = 3, [KEY_Q] = 4, [KEY_A] = 4 }
function J.Touche(T, n, k)
    if T.phase == "fini" then
        if (k == KEY_SPACE or k == KEY_ENTER) and not T.deux then V.EnvoyerJeu("arcade", "seul") end
        return
    end
    if T.tour ~= n then return end
    if not T.depart then
        if k == KEY_SPACE or k == KEY_ENTER then V.EnvoyerJeu("arcade", "pret") end
        return
    end
    local d = DIR[k]
    if not d or not s or s.mort or not moi then return end
    local pas = max(s.n + 1, prochain)
    if pas > s.n + 3 then return end -- deux virages d'avance au plus
    local avant = s.dir
    for p = s.n + 1, pas - 1 do avant = vir[p] or avant end
    if (d - avant) % 2 == 0 then return end
    prochain = pas + 1
    vir[pas] = d
    attente[#attente + 1] = { pas, d }
    V.EnvoyerJeu("arcade", "tourner", { pas, d })
end
function J.Clic(T, n) J.Touche(T, n, KEY_SPACE) end

function J.Vue() return Vector(-448, 279, 249), Vector(-448, 303.4, 235.2), 54 end
function J.Resume(T) return T.deux and T.j[1].nom .. " contre " .. T.j[2].nom or "Serpent : " .. T.j[1].nom end
function J.Tete(T, n, l, h)
    local TJ, U = V.TexteJeu, UI.U
    if T.deux then TJ(T.j[1].nom .. " " .. (T.scores[1] or "-") .. "     " .. T.j[2].nom .. " " .. (T.scores[2] or "-"), "Moyen", l / 2, U(34)) end
    if T.phase == "fini" then
        if not T.deux then TJ("Espace : rejouer", "Petit", l / 2, h - U(52)) end
    elseif T.tour ~= n then
        TJ("C'est à " .. T.j[3 - n].nom .. " de jouer", "Moyen", l / 2, h - U(58))
    else
        TJ("Flèches ou ZQSD : tourner", "Petit", l / 2, h - U(52))
    end
end

