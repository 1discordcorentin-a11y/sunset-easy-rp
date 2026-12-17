-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_ambiance.lua
--[[
    Villa sur l'île : les trois ambiances. Chaque éclairage est calculé d'avance dans des textures ; changer d'ambiance = changer les textures
    des matières de la villa, sur ce PC seulement. Les autres groupes ont leurs propres réglages sur le leur.
]]
local V = SunsetVilla
local CHEMIN = "models/sunseteasy/qg_villa/"
local min, max, sin, abs, floor, exp = math.min, math.max, math.sin, math.abs, math.floor, math.exp

--[[
    suffixe : textures à prendre ; teintes : couleur des matières sans lumière calculée ; eau, flamme : couleur des jets ;
    dedans, dehors : lumière reçue par les joueurs et les objets
]]
local AMB = {
    jour = { suffixe = "", teintes = {}, eau = { 1, 1, 1 }, dedans = { .78, .74, .68 }, dehors = { .95, .93, .88 } },
    soir = { suffixe = "_soir", eau = { 1, .84, .74 }, dedans = { .74, .58, .44 }, dehors = { .86, .58, .44 },
        teintes = { feuilles = { .92, .62, .44 }, mer = { .78, .62, .66 }, eau_piscine = { .86, .86, .90 }, eau_bassin = { .9, .86, .88 }, eau_film = { 1, .84, .76 }, verre = { 1, .80, .66 }, verre_clair = { 1, .86, .74 } } },
    nuit = { suffixe = "_nuit", eau = { .56, .74, .88 }, dedans = { .62, .50, .38 }, dehors = { .26, .29, .38 },
        teintes = { feuilles = { .20, .25, .24 }, mer = { .13, .17, .27 }, eau_piscine = { .42, .82, .96 }, eau_bassin = { .46, .82, .94 }, eau_film = { .5, .7, .84 }, verre = { .30, .36, .48 }, verre_clair = { .42, .5, .56 } } },
}
-- Zones de couleur du mode soirée : décalage dans l'arc-en-ciel
local ZONES = { mosaique = .33, frise = .33, eau_piscine = .33, eau_bassin = .33, eau_film = .33, parquet = .62, marbre = .62, plafond = .62, noyer = .62, chene = .62, deco = .62, led_villa = .62, led_jardin = .12 }
local LEDS = { led_villa = true, led_jardin = true }
local FIXES = { ciel = true, large = true, mer = true, braise = true, mur = true, verre = true, verre_clair = true, boules = true } -- pas touchées par la soirée

local mats                 -- { nom, matière, var, base, doublée }
local montree, voulue      -- ambiance affichée, ambiance demandée
local voile = 1            -- 0 = noir, 1 = normal
local calme = false        -- plus rien ne change : inutile de redire les teintes

-- Couleur vive : h de 0 à 1
function V.Arc(h)
    h = (h - floor(h)) * 6
    local function c(n) local k = (n + h) % 6 return 1 - max(0, min(1, min(k, 4 - k))) end
    return c(5), c(3), c(1)
end

-- Battement de la soirée à l'instant t : 1 sur le temps fort, puis redescend
function V.Pouls(t, force)
    local b = V.Battement(t)
    b = b - floor(b)
    return b < .08 and b / .08 or exp(-(b - .08) * (force or 3.2))
end

-- Depuis combien de temps la soirée est lancée, ou rien
function V.Fete(t)
    local d = V.Lire(nil, "fete")
    return d and t >= d and t - d or nil
end

local function lister()
    mats = {}
    for _, f in ipairs(file.Find("materials/" .. CHEMIN .. "*.vmt", "GAME") or {}) do
        local nom = string.StripExtension(f)
        local mat = Material(CHEMIN .. nom)
        local m = { nom = nom, mat = mat }
        if nom ~= "jet" and nom ~= "effets" and nom ~= "effets_lum" and not mat:IsError() then
            if mat:GetTexture("$texture2") then m.var, m.base = "$texture2", nom == "deco" and "deco_lum" or "lumiere" end
            if nom == "unies" or nom == "ciel" or nom == "large" then m.var, m.base = "$basetexture", nom end
            mats[#mats + 1] = m
        end
    end
    V.AvecAmbiances = file.Exists("materials/" .. CHEMIN .. "lumiere_nuit.vtf", "GAME")
end

local function poser(nom)
    montree = nom
    local suffixe = AMB[nom].suffixe
    for _, m in ipairs(mats) do
        if m.var and m.suffixe ~= suffixe and (suffixe == "" or file.Exists("materials/" .. CHEMIN .. m.base .. suffixe .. ".vtf", "GAME")) then
            m.mat:SetTexture(m.var, CHEMIN .. m.base .. suffixe)
            m.suffixe = suffixe
        end
    end
    calme = false
end

local teinte = Vector()
local function teinter(t)
    local a, fete = AMB[montree], V.Fete(t)
    local monte = fete and min(1, fete / 2) or 0
    local p = fete and V.Pouls(t) or 0
    for _, m in ipairs(mats) do
        local c = a.teintes[m.nom]
        local r, g, b = voile, voile, voile
        if c then r, g, b = r * c[1], g * c[2], b * c[3] end
        if fete and not FIXES[m.nom] then
            local x, y, z = V.Arc(V.Battement(t) / 16 + (ZONES[m.nom] or 0))
            local q = monte * (LEDS[m.nom] and 1 or .48)
            local f = LEDS[m.nom] and .75 + .5 * p or 1 - monte * (.14 - .22 * p)
            r, g, b = r * f * (1 - q + q * (x * 1.15 + .08)), g * f * (1 - q + q * (y * 1.15 + .08)), b * f * (1 - q + q * (z * 1.15 + .08))
        end
        teinte:SetUnpacked(r, g, b)
        m.mat:SetVector("$color2", teinte)
    end
    calme = not fete and voile >= 1
end

-- Lumière reçue à cet endroit (repère de la villa), pour ce qui bouge : joueurs, billes, verres
function V.Lumiere(x, y, z)
    local a, t = AMB[montree or "jour"], CurTime()
    local c = (y > -60 and y < 336 and x > -772 and x < 664) and a.dedans or a.dehors
    local r, g, b = c[1], c[2], c[3]
    local fete = V.Fete(t)
    if fete then
        local u, v, w = V.Arc(V.Battement(t) / 8 + x / 900)
        local q = .5 * min(1, fete / 2) * (.5 + .5 * V.Pouls(t))
        r, g, b = r * (1 - q) + u * q, g * (1 - q) + v * q, b * (1 - q) + w * q
    end
    return r * voile, g * voile, b * voile
end

-- Couleur de l'eau qui vole (jets, gouttes)
function V.TeinteEau()
    local c = AMB[montree or "jour"].eau
    return c[1] * voile, c[2] * voile, c[3] * voile
end
function V.AmbianceMontree() return montree or "jour" end

-- Les réglages sont relus à chaque image : le changement passe par un court fondu au noir des lumières
local avant = 0
hook.Add("PreRender", "SunsetVilla.Ambiance", function()
    local d = V.Decor()
    if not d or not V.Dedans(d) then return end
    if not mats then lister() end
    local t = RealTime()
    local dt = min(.1, t - avant)
    if t - avant > 1 then montree = nil end -- on vient d'arriver : l'ambiance du groupe, sans fondu
    avant = t
    voulue = V.Lire(nil, "amb", "jour")
    if not AMB[voulue] or not V.AvecAmbiances then voulue = "jour" end
    if not montree then
        voile = 1
        poser(voulue)
    elseif montree ~= voulue then
        voile = max(0, voile - dt / .45)
        calme = false
        if voile == 0 then poser(voulue) end
    elseif voile < 1 then
        voile = min(1, voile + dt / .8)
        calme = false
    end
    if not calme or V.Fete(CurTime()) then teinter(CurTime()) end
end)

-- ------------------------------------------------------------ joueurs éclairés comme la pièce
local force = false
local function rendre()
    if not force then return end
    force = false
    render.SuppressEngineLighting(false)
end
function V.Eclairer(x, y, z)
    local r, g, b = V.Lumiere(x, y, z)
    force = true
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(r * .72, g * .72, b * .72)
    render.SetModelLighting(BOX_TOP, r * 1.15, g * 1.15, b * 1.15)
    render.SetModelLighting(BOX_FRONT, r * .9, g * .9, b * .9)
    render.SetModelLighting(BOX_BOTTOM, r * .4, g * .4, b * .4)
end
V.FinEclairer = rendre

local function aEclairer(ent)
    local d = V.Decor()
    if not d or not V.Dedans(d) or V.AmbianceMontree() == "jour" and not V.Fete(CurTime()) then return end
    local p, o = ent:GetPos(), d:GetPos()
    return p.x - o.x, p.y - o.y, p.z - o.z
end
hook.Add("PrePlayerDraw", "SunsetVilla.Ambiance", function(ply)
    if V.Groupe(ply) ~= V.Groupe(LocalPlayer()) then return end -- caché par le QG : ne rien laisser d'ouvert
    local x, y, z = aEclairer(ply)
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostPlayerDraw", "SunsetVilla.Ambiance", rendre)
hook.Add("PreDrawViewModel", "SunsetVilla.Ambiance", function(_, ply)
    local x, y, z = aEclairer(IsValid(ply) and ply or LocalPlayer())
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostDrawViewModel", "SunsetVilla.Ambiance", rendre)
hook.Add("PreDrawPlayerHands", "SunsetVilla.Ambiance", function(_, _, ply)
    local x, y, z = aEclairer(IsValid(ply) and ply or LocalPlayer())
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostDrawPlayerHands", "SunsetVilla.Ambiance", rendre)
hook.Add("PostDrawTranslucentRenderables", "SunsetVilla.Ambiance", rendre)

-- ------------------------------------------------------------ menu
local envoyer = function(ordre, v, p)
    net.Start("SunsetVilla.Maison")
    net.WriteString(ordre)
    net.WriteType(v)
    net.WriteType(p)
    net.SendToServer()
end

net.Receive("SunsetVilla.Menu", function()
    local nom, donnees = net.ReadString(), net.ReadType()
    if V.Menus[nom] then V.Menus[nom](donnees) end
end)

V.EnvoyerMaison = envoyer

-- Taper en cadence : la moyenne des derniers coups donne le rythme, le dernier coup donne le temps fort
local coups = {}
function V.TaperRythme()
    local t = RealTime()
    if coups[1] and t - coups[#coups][1] > 2 then coups = {} end
    coups[#coups + 1] = { t, CurTime() }
    if #coups > 8 then table.remove(coups, 1) end
    if #coups >= 4 and t > coups[1][1] then envoyer("rythme", 60 * (#coups - 1) / (t - coups[1][1]), coups[#coups][2]) end
end
function V.NombreCoups() local n = #coups return n > 0 and RealTime() - coups[n][1] < 2 and n or 0 end

-- Version Lua du menu (joueurs en 32 bits). Les autres ont la page, voir cl_page.lua.
function V.Menus.maison()
    local UI = V.UI
    local u = UI.U
    local f = UI.Fenetre("Ambiance de la villa", 470, 246)
    f.Dessin = function(_, l, h)
        draw.SimpleText(V.AvecAmbiances and "Pour toute ta villa." or "Il manque le contenu de la villa (ambiances).", "SunsetVilla.MPetit", u(20), u(52), UI.GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Rythme des lumières", "SunsetVilla.MPetit", u(20), u(174), UI.GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if V.Fete(CurTime()) then draw.RoundedBox(u(5), l - u(34), u(169), u(10), u(10), Color(226, 182, 104, 60 + 195 * V.Pouls(CurTime()))) end
    end
    for i, a in ipairs(V.Ambiances) do
        UI.Poser(UI.Bouton(f, a[2], function() envoyer("amb", a[1]) end, function() return V.Lire(nil, "amb", "jour") == a[1] end), 20 + (i - 1) * 146, 68, 138, 40)
    end
    UI.Poser(UI.Bouton(f, function() return V.Lire(nil, "fete") and "Arrêter la soirée" or "Mode soirée" end, function() envoyer("fete") end, function() return V.Lire(nil, "fete") ~= nil end), 20, 116, 430, 40)
    local function regler(n) envoyer("rythme", V.Lire(nil, "bpm", V.BPM) + n) end
    UI.Poser(UI.Bouton(f, "−", function() regler(-2) end), 20, 190, 40, 36)
    UI.Poser(UI.Bouton(f, function() return math.Round(V.Lire(nil, "bpm", V.BPM)) .. " bpm" end, function() end), 66, 190, 92, 36)
    UI.Poser(UI.Bouton(f, "+", function() regler(2) end), 164, 190, 40, 36)
    UI.Poser(UI.Bouton(f, function() local n = V.NombreCoups() return n > 0 and n < 4 and "Encore " .. 4 - n .. "..." or "Tape en rythme avec la musique" end, function() end), 212, 190, 238, 36).OnMousePressed = V.TaperRythme
end

