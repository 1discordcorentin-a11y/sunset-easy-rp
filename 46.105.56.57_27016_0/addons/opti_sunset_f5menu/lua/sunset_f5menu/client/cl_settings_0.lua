-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/sunset_f5menu/client/cl_settings.lua
--[[---------------------------------------------------------------------------
    F6 : réglages du joueur (refonte du 12/12/2026)

    - Les options du F6 sont maintenant des convars sauvegardées : avant, le
      HUD, les noms et le « mode performances » revenaient à zéro à chaque
      connexion (simples variables en mémoire).
    - SF5Menu.GlobalVars reste rempli pour le HUD et la librairie, qui le lisent
      (bShowLocalHUD, bShowPlayerHUD, bFPSActive = ombres coupées).
    - Compteur de FPS, mode cinéma, mode PC modeste, volume des voix,
      voix coupée d'un joueur, remise à zéro des réglages.
    - 13/12/2026 : filtres photo + bandes noires visibles sous le menu.
    - 14/12/2026 : qualité des effets en 4 niveaux (Basse à Ultra).
---------------------------------------------------------------------------]]

SF5Menu = SF5Menu or {}
SF5Menu.GlobalVars = SF5Menu.GlobalVars or {}
local GV = SF5Menu.GlobalVars

local cvHUD    = CreateClientConVar("sunset_f6_hud", "1", true, false, "HUD Sunset (0 = masqué)", 0, 1)
local cvNoms   = CreateClientConVar("sunset_f6_noms", "1", true, false, "Noms au-dessus des joueurs (0 = masqués)", 0, 1)
local cvOmbres = CreateClientConVar("sunset_f6_ombres", "1", true, false, "Ombres des menus et du HUD (0 = coupées, un peu plus de FPS)", 0, 1)
local cvFPS    = CreateClientConVar("sunset_f6_fps", "0", true, false, "Compteur de FPS en haut à droite (1 = affiché)", 0, 1)
local cvVoix   = CreateClientConVar("sunset_f6_voix", "100", true, false, "Volume des voix des autres joueurs, en %", 0, 100)
local cvPC     = CreateClientConVar("sunset_f6_pc_modeste", "0", true, false, "Mode PC modeste (1 = actif)", 0, 1)

SF5Menu.CV = { HUD = cvHUD, Noms = cvNoms, Ombres = cvOmbres, FPS = cvFPS, Voix = cvVoix, PC = cvPC }

-- Mode cinéma : 0 coupé, 1 sans HUD, 2 sans HUD + bandes noires.
-- Jamais sauvegardé : on ne veut pas qu'un joueur revienne sans HUD.
SF5Menu.iCinema = SF5Menu.iCinema or 0

function SF5Menu:SyncGlobalVars()
    GV.bShowLocalHUD = cvHUD:GetBool()
    GV.bShowPlayerHUD = cvNoms:GetBool() and (SF5Menu.iCinema or 0) == 0
    GV.bFPSActive = not cvOmbres:GetBool()
end
SF5Menu:SyncGlobalVars()

for _, s in ipairs({ "sunset_f6_hud", "sunset_f6_noms", "sunset_f6_ombres" }) do
    cvars.AddChangeCallback(s, function() SF5Menu:SyncGlobalVars() end, "SF5Menu")
end

-- ---------------------------------------------------------------------------
-- Petits outils sur les convars des autres addons
-- ---------------------------------------------------------------------------
function SF5Menu.Has(sCvar)
    return ConVarExists(sCvar)
end

function SF5Menu.GetNum(sCvar, fDefault)
    local cv = GetConVar(sCvar)
    if not cv then return fDefault or 0 end
    return cv:GetFloat()
end

function SF5Menu.GetBool(sCvar)
    local cv = GetConVar(sCvar)
    return cv and cv:GetBool() or false
end

function SF5Menu.Set(sCvar, v)
    if not ConVarExists(sCvar) then return end
    if isbool(v) then v = v and 1 or 0 end
    RunConsoleCommand(sCvar, tostring(v))
end

-- ---------------------------------------------------------------------------
-- Compteur de FPS
-- ---------------------------------------------------------------------------
local iFrames, fStart, iFPS = 0, 0, 0
local cFpsBg = Color(10, 13, 28, 215)
local cGood, cMid, cBad = Color(46, 230, 168), Color(255, 194, 75), Color(255, 93, 108)
local sFpsFont
hook.Add("Sunset:Library:OnScreenSizeChanged", "SF5Menu:PoliceFPS", function() sFpsFont = nil end)

hook.Add("HUDPaint", "SF5Menu:CompteurFPS", function()

    if not cvFPS:GetBool() then return end

    local t = RealTime()
    iFrames = iFrames + 1
    if t - fStart >= 0.5 then
        iFPS = math.Round(iFrames / (t - fStart))
        iFrames, fStart = 0, t
    end

    local sText = iFPS .. " FPS"
    sFpsFont = sFpsFont or Sunset:CreateFont("Bold", 16) or "DermaDefault"
    surface.SetFont(sFpsFont)
    local tw, th = surface.GetTextSize(sText)
    local w, h = tw + Sunset:RX(20), th + Sunset:RY(8)
    local x, y = ScrW() - w - Sunset:RX(16), Sunset:RY(16)

    draw.RoundedBox(6, x, y, w, h, cFpsBg)
    draw.SimpleText(sText, sFpsFont, x + w / 2, y + h / 2, iFPS >= 60 and cGood or (iFPS >= 30 and cMid or cBad), 1, 1)

end)

-- ---------------------------------------------------------------------------
-- Mode cinéma
-- ---------------------------------------------------------------------------
function SF5Menu:SetCinema(iMode)
    SF5Menu.iCinema = math.Clamp(math.floor(tonumber(iMode) or 0), 0, 2)
    SF5Menu:SyncGlobalVars()
    if IsValid(g_VoicePanelList) then
        g_VoicePanelList:SetVisible(SF5Menu.iCinema == 0)
    end
end

-- « CHudGMod » coupé = plus aucun HUDPaint (HUD Sunset, DarkRP, addons)
hook.Add("HUDShouldDraw", "SF5Menu:ModeCinema", function()
    if (SF5Menu.iCinema or 0) ~= 0 then return false end
end)

-- ---------------------------------------------------------------------------
-- Filtres photo (inspirés des filtres des applis photo) et bandes noires du
-- mode cinéma (13/12/2026).
-- Tout est dessiné sur le décor, SOUS le HUD et les menus : le F6 reste net
-- et le joueur voit le rendu en direct derrière lui. Avant, les bandes
-- étaient en DrawOverlay et cachées tant que le F6 était ouvert : on ne
-- voyait jamais rien en les choisissant.
--
-- Réglages d'un filtre (tous facultatifs, « neutre » si absent) :
--   sat  saturation (1 = normal, 0 = noir et blanc)
--   k    contraste autour du gris moyen (1 = normal)
--   b    luminosité ajoutée (0 = normal)
--   mul  teinte multipliée {r, g, b} : colore l'image, les noirs restent noirs
--   scr  teinte « écran » {r, g, b} : colore et éclaircit les zones sombres
--   fade voile {r, g, b, a} posé sur toute l'image (a de 0 à 1)
--   vig  coins assombris (0 à 1)
-- ---------------------------------------------------------------------------
local cvFiltre = CreateClientConVar("sunset_f6_filtre", "aucun", true, false, "Filtre photo de l'écran (aucun, eclat, dore, rose, givre, vintage, pastel, cine, neon, sepia, nb, noir)")
local cvForce  = CreateClientConVar("sunset_f6_filtre_force", "100", true, false, "Force du filtre photo, en %", 10, 100)
SF5Menu.CV.Filtre, SF5Menu.CV.FiltreForce = cvFiltre, cvForce

SF5Menu.tFiltres = {
    { id = "aucun",   label = "Aucun",
      desc = "L'image normale du serveur." },
    { id = "eclat",   label = "Éclat",
      desc = "Couleurs vives et plus de contraste : l'image claque.",
      sat = 1.3, k = 1.12, scr = { 0, 6, 14 }, vig = 0.18 },
    { id = "dore",    label = "Doré",
      desc = "Lumière chaude de fin de journée, comme au coucher du soleil.",
      sat = 1.12, k = 1.04, b = 0.01, mul = { 255, 232, 196 }, scr = { 42, 22, 0 }, vig = 0.22 },
    { id = "rose",    label = "Rosé",
      desc = "Une touche rose et douce, ambiance été.",
      sat = 1.02, k = 0.95, b = 0.01, mul = { 255, 228, 236 }, scr = { 48, 16, 30 } },
    { id = "givre",   label = "Givré",
      desc = "Tons froids et bleutés, parfait avec la neige.",
      sat = 0.85, k = 1.04, b = 0.01, mul = { 222, 238, 255 }, scr = { 0, 12, 34 } },
    { id = "vintage", label = "Vintage",
      desc = "Couleurs passées et voile crème, comme une vieille photo de vacances.",
      sat = 0.7, k = 0.9, mul = { 255, 236, 204 }, fade = { 245, 224, 186, 0.14 }, vig = 0.32 },
    { id = "pastel",  label = "Pastel",
      desc = "Doux et lumineux, avec peu de contraste.",
      sat = 0.8, k = 0.85, b = 0.03, fade = { 255, 248, 240, 0.12 } },
    { id = "cine",    label = "Ciné",
      desc = "Ombres bleu-vert et tons chauds, façon film d'action.",
      sat = 1.1, k = 1.08, mul = { 255, 236, 212 }, scr = { 0, 36, 46 }, vig = 0.25 },
    { id = "neon",    label = "Néon",
      desc = "Violet et bleu électrique, pour les photos de nuit.",
      sat = 1.35, k = 1.1, b = -0.02, mul = { 236, 206, 255 }, scr = { 40, 0, 62 }, vig = 0.3 },
    { id = "sepia",   label = "Sépia",
      desc = "Tons bruns d'une photo d'époque.",
      sat = 0, k = 0.95, mul = { 255, 224, 178 }, scr = { 40, 20, 0 }, vig = 0.25 },
    { id = "nb",      label = "Noir et blanc",
      desc = "Noir et blanc doux, sans aucune couleur.",
      sat = 0, k = 1.02 },
    { id = "noir",    label = "Noir intense",
      desc = "Noir et blanc très contrasté, ambiance film policier.",
      sat = 0, k = 1.35, b = -0.03, vig = 0.4 },
}

local tFiltreById = {}
for _, f in ipairs(SF5Menu.tFiltres) do tFiltreById[f.id] = f end

function SF5Menu.GetFiltre()
    return tFiltreById[cvFiltre:GetString()] or SF5Menu.tFiltres[1]
end

-- Valeurs finales calculées une fois par changement de réglage, jamais par image
local tFiltre
-- Toujours passer les 9 champs : DrawColorModify garde sinon la valeur
-- laissée par le dernier addon qui l'a appelé.
local tCM = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

function SF5Menu:ComputeFiltre()
    local f = SF5Menu.GetFiltre()
    if f.id == "aucun" then tFiltre = nil return end

    local s = math.Clamp(cvForce:GetInt(), 10, 100) / 100
    local k = Lerp(s, 1, f.k or 1)
    local t = {
        sat = Lerp(s, 1, f.sat or 1),
        k = k,
        -- le contraste de GMod multiplie les couleurs : on recentre sur le gris
        b = (f.b or 0) * s + 0.5 * (1 - k),
        vig = (f.vig or 0) * s,
    }
    if f.mul then t.mul = { Lerp(s, 255, f.mul[1]), Lerp(s, 255, f.mul[2]), Lerp(s, 255, f.mul[3]) } end
    if f.scr then t.scr = { f.scr[1] * s, f.scr[2] * s, f.scr[3] * s } end
    if f.fade then t.fade = Color(f.fade[1], f.fade[2], f.fade[3], f.fade[4] * 255 * s) end
    tFiltre = t
end
SF5Menu:ComputeFiltre()

for _, s in ipairs({ "sunset_f6_filtre", "sunset_f6_filtre_force" }) do
    cvars.AddChangeCallback(s, function() SF5Menu:ComputeFiltre() end, "SF5Menu")
end

-- Bandes au format cinémascope (2,39:1), entre 6 % et 14 % de l'écran
local function BarHeight(w, h)
    return math.floor(math.Clamp((h - w / 2.39) / 2, h * 0.06, h * 0.14))
end

local mGradL, mGradR = Material("vgui/gradient-l"), Material("vgui/gradient-r") -- opaques à gauche / à droite
local mGradU, mGradD = Material("vgui/gradient-u"), Material("vgui/gradient-d") -- opaques en haut / en bas
local fBars = 0

hook.Add("RenderScreenspaceEffects", "SF5Menu:FiltresPhoto", function()

    -- Pas dans les rendus secondaires (caméras, écrans de télé…)
    if render.GetRenderTarget() ~= nil then return end

    fBars = math.Approach(fBars, SF5Menu.iCinema == 2 and 1 or 0, FrameTime() * 2.5)
    local t = tFiltre
    if not t and fBars <= 0 then return end

    if t then
        tCM["$pp_colour_brightness"] = t.b
        tCM["$pp_colour_contrast"] = t.k
        tCM["$pp_colour_colour"] = t.sat
        DrawColorModify(tCM)
    end

    local w, h = ScrW(), ScrH()
    cam.Start2D()

    if t then
        -- Teinte multipliée (résultat = image × couleur). L'alpha ne compte pas
        -- avec ce mélange : il est bas pour rester discret si le mélange
        -- n'était pas pris en compte.
        if t.mul then
            render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
            surface.SetDrawColor(t.mul[1], t.mul[2], t.mul[3], 40)
            surface.DrawRect(0, 0, w, h)
            render.OverrideBlend(false)
        end
        -- Teinte « écran » (résultat = 1 - (1 - image) × (1 - couleur))
        if t.scr then
            render.OverrideBlend(true, BLEND_ONE_MINUS_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetDrawColor(t.scr[1], t.scr[2], t.scr[3], 40)
            surface.DrawRect(0, 0, w, h)
            render.OverrideBlend(false)
        end
        if t.fade then
            surface.SetDrawColor(t.fade)
            surface.DrawRect(0, 0, w, h)
        end
        if t.vig > 0 then
            local vw, vh = math.floor(w * 0.3), math.floor(h * 0.35)
            surface.SetDrawColor(0, 0, 0, t.vig * 255)
            surface.SetMaterial(mGradL) surface.DrawTexturedRect(0, 0, vw, h)
            surface.SetMaterial(mGradR) surface.DrawTexturedRect(w - vw, 0, vw, h)
            surface.SetMaterial(mGradU) surface.DrawTexturedRect(0, 0, w, vh)
            surface.SetMaterial(mGradD) surface.DrawTexturedRect(0, h - vh, w, vh)
        end
    end

    if fBars > 0 then
        local fEase = fBars * fBars * (3 - 2 * fBars)
        local iBar = math.floor(BarHeight(w, h) * fEase)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, iBar)
        surface.DrawRect(0, h - iBar, w, iBar)
    end

    cam.End2D()

end)

-- ---------------------------------------------------------------------------
-- Volume des voix des autres joueurs
-- ---------------------------------------------------------------------------
local function ApplyVoice(ply)
    if not IsValid(ply) or ply == LocalPlayer() or not ply.SetVoiceVolumeScale then return end
    ply:SetVoiceVolumeScale(math.Clamp(cvVoix:GetInt(), 0, 100) / 100)
end

hook.Add("PlayerStartVoice", "SF5Menu:VolumeVoix", function(ply)
    ApplyVoice(ply)
end)

cvars.AddChangeCallback("sunset_f6_voix", function()
    for _, ply in ipairs(player.GetAll()) do ApplyVoice(ply) end
end, "SF5Menu")

-- ---------------------------------------------------------------------------
-- Qualité des effets (14/12/2026) : 4 niveaux au choix, à côté du mode PC
-- modeste. Un niveau règle d'un coup les effets du serveur (saisons, feu,
-- tags, routes HD, effets des armes…).
-- « Haute » = les réglages d'origine du serveur (ceux de cl_perf_tfa pour les
-- armes) : un nouveau joueur y est déjà. Si le joueur change un réglage à la
-- main, le menu affiche « Perso ».
-- Seulement des réglages du serveur : rien ne touche à la config de Garry's
-- Mod du joueur pour les autres serveurs. Un réglage absent est ignoré.
-- ---------------------------------------------------------------------------
SF5Menu.tQualites = {
    { id = "basse",   label = "Basse",
      desc = "Pour les petits PC : peu de neige et de feuilles, ni brouillard ni filtres de couleur, routes d'origine, feu simple, tags proches, et presque pas de fumée ni d'étincelles sur les armes." },
    { id = "moyenne", label = "Moyenne",
      desc = "Le bon compromis : neige et feuilles réduites, feu moyen, tags à distance moyenne, moins de fumée et pas de ricochets sur les armes." },
    { id = "haute",   label = "Haute",
      desc = "Le réglage d'origine du serveur : tous les effets, comme prévu." },
    { id = "ultra",   label = "Ultra",
      desc = "Pour les gros PC : tags visibles de très loin, images des télés éteintes, fumée au bout du canon, lunettes de visée nettes et détails des armes visibles de plus loin." },
}

-- Valeur de chaque réglage, dans l'ordre des niveaux ci-dessus
SF5Menu.tQualiteReglages = {
    --  réglage                              basse moyenne haute ultra
    { "saisons_qualite",                       1,    1,     2,    2 },    -- neige et feuilles qui tombent
    { "saisons_brouillard",                    0,    1,     1,    1 },
    { "saisons_filtre",                        0,    1,     1,    1 },
    { "sunset_visuel_enabled",                 0,    1,     1,    1 },    -- filtres visuels Sunset
    { "sunset_textures_hd",                    0,    1,     1,    1 },    -- routes et trottoirs HD
    { "pompier_qualite",                       0,    1,     2,    2 },    -- feu des pompiers
    { "cl_sunset_tag_distance",             1000, 2000,  3000, 5000 },
    { "mediaplayer_draw_thumbnails",           0,    0,     0,    1 },    -- images des télés éteintes
    { "sunset_f6_ombres",                      0,    1,     1,    1 },    -- ombres des menus
    { "cl_tfa_fx_impact_enabled",              0,    1,     1,    1 },    -- impacts de balles
    { "cl_tfa_fx_impact_ricochet_enabled",     0,    0,     1,    1 },    -- étincelles des ricochets
    { "cl_tfa_fx_muzzlesmoke",                 0,    1,     1,    1 },    -- traînée de fumée du canon
    { "cl_tfa_fx_muzzleflashsmoke",            0,    0,     0,    1 },    -- fumée à chaque tir
    { "cl_tfa_ballistics_fx_tracers_mp",       0,    1,     1,    1 },    -- traçantes des autres joueurs
    { "cl_tfa_3dscope_quality",                2,    1,     1,    0 },    -- lunettes (0 = pleine résolution)
    { "cl_tfa_fx_rtscopeblur_passes",          1,    1,     1,    3 },    -- flou autour des lunettes
    { "cl_tfa_perf_wmodel_distance",         800, 1000,  1500, 3000 },    -- détails des armes des autres
}

local tQualiteIdx = {}
for i, q in ipairs(SF5Menu.tQualites) do tQualiteIdx[q.id] = i end

function SF5Menu.GetQualiteInfo(sId)
    return SF5Menu.tQualites[tQualiteIdx[sId] or 0]
end

-- Valeur d'un réglage pour un niveau (nil si le réglage n'en fait pas partie)
function SF5Menu.QualiteValeur(sId, sCvar)
    local i = tQualiteIdx[sId]
    if not i then return end
    for _, r in ipairs(SF5Menu.tQualiteReglages) do
        if r[1] == sCvar then return r[i + 1] end
    end
end

-- Niveau qui correspond aux réglages actuels, sinon « perso ».
-- Les commandes ne s'appliquent qu'à l'image suivante : juste après un
-- choix, on garde le niveau choisi une demi-seconde pour que le menu ne
-- clignote pas sur « Perso ». Résultat gardé 0,2 s (lu à chaque image).
local sQualiteChoisie, fQualiteChoisie = nil, 0
local sQualiteCache, fQualiteCache = nil, 0

function SF5Menu.GetQualite()
    local t = RealTime()
    if sQualiteChoisie and t < fQualiteChoisie then return sQualiteChoisie end
    if sQualiteCache and t < fQualiteCache then return sQualiteCache end

    local sFound = "perso"
    for i, q in ipairs(SF5Menu.tQualites) do
        local bOk = true
        for _, r in ipairs(SF5Menu.tQualiteReglages) do
            local cv = GetConVar(r[1])
            if cv and math.abs(cv:GetFloat() - r[i + 1]) > 0.01 then bOk = false break end
        end
        if bOk then sFound = q.id break end
    end

    sQualiteCache, fQualiteCache = sFound, t + 0.2
    return sFound
end

-- Applique un niveau. Coupe le mode PC modeste s'il était actif (sans remettre
-- les réglages d'avant : le niveau choisi les remplace). Renvoie vrai si le
-- mode PC modeste vient d'être coupé.
function SF5Menu:SetQualite(sId)

    local i = tQualiteIdx[sId]
    if not i then return false end

    for _, r in ipairs(SF5Menu.tQualiteReglages) do
        if ConVarExists(r[1]) then RunConsoleCommand(r[1], tostring(r[i + 1])) end
    end

    local bPC = SF5Menu.CV.PC:GetBool()
    if bPC then
        RunConsoleCommand("sunset_f6_pc_modeste", "0")
        local sSave = "sunset_f6/avant_pc_modeste.json"
        if file.Exists(sSave, "DATA") then file.Delete(sSave) end
    end

    sQualiteChoisie, fQualiteChoisie = sId, RealTime() + 0.5
    sQualiteCache = nil
    return bPC

end

-- ---------------------------------------------------------------------------
-- Mode PC modeste : baisse tout d'un coup, et remet les réglages d'avant
-- quand on le coupe (gardés dans data/sunset_f6/)
-- ---------------------------------------------------------------------------
local SAVE_DIR, SAVE_FILE = "sunset_f6", "sunset_f6/avant_pc_modeste.json"

SF5Menu.tPCModeste = {
    { "saisons_qualite", "0" },             -- ni neige ni feuilles qui tombent
    { "saisons_brouillard", "0" },
    { "saisons_filtre", "0" },
    { "sunset_visuel_enabled", "0" },       -- filtres visuels Sunset
    { "sunset_f6_ombres", "0" },            -- ombres des menus
    { "cl_sunset_tag_distance", "1000" },   -- tags proches seulement
    { "mediaplayer_draw_thumbnails", "0" }, -- images des télés éteintes
    { "pompier_qualite", "0" },             -- feu des pompiers
    { "sunset_textures_hd", "0" },          -- routes et trottoirs HD (addon sunseteasy_textures_hd), ignoré s'il n'est pas là
    -- effets des armes (14/12/2026)
    { "cl_tfa_fx_impact_enabled", "0" },
    { "cl_tfa_fx_impact_ricochet_enabled", "0" },
    { "cl_tfa_fx_muzzlesmoke", "0" },
    { "cl_tfa_fx_muzzleflashsmoke", "0" },
    { "cl_tfa_ballistics_fx_tracers_mp", "0" },
    { "cl_tfa_3dscope_quality", "2" },
    { "cl_tfa_fx_rtscopeblur_passes", "1" },
    { "cl_tfa_perf_wmodel_distance", "600" },
    { "cl_multicore", "1" },
}

function SF5Menu:SetPCModeste(bOn)

    if bOn then
        local tSave = {}
        for _, t in ipairs(SF5Menu.tPCModeste) do
            local cv = GetConVar(t[1])
            if cv then
                tSave[t[1]] = cv:GetString()
                RunConsoleCommand(t[1], t[2])
            end
        end
        if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
        file.Write(SAVE_FILE, util.TableToJSON(tSave))
    else
        local tSave = util.JSONToTable(file.Read(SAVE_FILE, "DATA") or "") or {}
        for _, t in ipairs(SF5Menu.tPCModeste) do
            local cv = GetConVar(t[1])
            if cv then
                -- Sans sauvegarde : le niveau « Haute » (= réglages d'origine du
                -- serveur), sinon la valeur par défaut de l'addon
                local vHaute = SF5Menu.QualiteValeur("haute", t[1])
                RunConsoleCommand(t[1], tSave[t[1]] or (vHaute and tostring(vHaute)) or cv:GetDefault())
            end
        end
        if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
    end

    RunConsoleCommand("sunset_f6_pc_modeste", bOn and "1" or "0")

end

-- ---------------------------------------------------------------------------
-- Remettre les réglages par défaut
-- ---------------------------------------------------------------------------
SF5Menu.tResetList = {
    "sunset_f6_hud", "sunset_f6_noms", "sunset_f6_ombres", "sunset_f6_fps", "sunset_f6_voix", "sunset_f6_pc_modeste",
    "sunset_f6_filtre", "sunset_f6_filtre_force",
    "sunset_hud_style", "sunset_rappel_touches", "taxi_hud", "pompier_hud", "journal_hud", "sunseteasy_speedo",
    "cz_musictoggle", "cz_musicvolume", "mediaplayer_volume", "mediaplayer_mute_unfocused", "saisons_sons", "sunset_purge_sons",
    "saisons_qualite", "saisons_decors", "saisons_brouillard", "saisons_filtre", "saisons_textures",
    "sunset_visuel_enabled", "sunset_visuel_intensity", "cl_sunset_tag_distance", "mediaplayer_draw_thumbnails",
    "pompier_qualite", "sunset_textures_hd", "cl_multicore",
    "simple_thirdperson_enabled", "simple_thirdperson_cam_distance", "simple_thirdperson_cam_right", "simple_thirdperson_hide_crosshair",
    "svmod_camera_smooth",
    "sitting_ground_sit", "sitting_use_walk", "sitting_allow_on_me",
}

function SF5Menu:ResetSettings()
    for _, s in ipairs(SF5Menu.tResetList) do
        local cv = GetConVar(s)
        if cv then RunConsoleCommand(s, cv:GetDefault()) end
    end
    if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
    -- Effets des armes inclus : remis au niveau « Haute » (= origine du serveur)
    SF5Menu:SetQualite("haute")
    SF5Menu:SetCinema(0)
end

