-- oink.industries
-- lua source: addons/sunseteasy_visuel/lua/sunseteasy_visuel/cl_core.lua
--[[
    Sunset EasyRP - VISUEL
    cl_core.lua : etat des reglages + rendu des post-process.

    - Les valeurs viennent de SunsetVisuel.Config.Default (config serveur).
    - Ce que le joueur modifie dans le menu est stocke en LOCAL, uniquement
      pour les cles qui different du defaut (data/sunseteasy_visuel/settings.json).
      Consequence : si tu changes la config universelle, elle se propage
      immediatement a tout ce que le joueur n'a pas touche.
    - Rien n'est calcule par frame : la table "Active" (valeurs finales,
      dosage global applique) est reconstruite seulement quand un reglage change.
]]--

SunsetVisuel = SunsetVisuel or {}

local C = SunsetVisuel.Config

local SAVE_DIR  = "sunseteasy_visuel"
local SAVE_FILE = SAVE_DIR .. "/settings.txt"
local EXPORT_FILE = SAVE_DIR .. "/export.txt"

SunsetVisuel.Overrides = SunsetVisuel.Overrides or {}
SunsetVisuel.Active = SunsetVisuel.Active or {}
SunsetVisuel.Bypass = false

-- Index cle -> descripteur, pour les bornes / le dosage.
SunsetVisuel.ParamByKey = {}
for _, p in ipairs(SunsetVisuel.Params) do
    SunsetVisuel.ParamByKey[p.key] = p
end

-- Cles booleennes (toggles de groupe + master).
local BOOL_KEYS = { enabled = true }
for _, g in ipairs(SunsetVisuel.Groups) do
    if g.toggle then BOOL_KEYS[g.toggle] = true end
end
SunsetVisuel.BoolKeys = BOOL_KEYS

-- =====================================================================
--  Acces aux valeurs
-- =====================================================================

-- Outil de reglage : SUPERADMIN uniquement.
function SunsetVisuel.IsAdmin()
    local ply = LocalPlayer()
    return IsValid(ply) and ply:IsSuperAdmin()
end

-- Valeur brute (unite interne) : override local sinon config serveur.
function SunsetVisuel.Get(key)
    -- Config imposee : seul le on/off et le dosage restent au joueur.
    if C.ForceDefault and key ~= "enabled" and key ~= "intensity" then
        return C.Default[key]
    end

    local v = SunsetVisuel.Overrides[key]
    if v == nil then v = C.Default[key] end
    return v
end

local function clampParam(key, value)
    local p = SunsetVisuel.ParamByKey[key]
    if not p then return value end
    local lo, hi = p.min * p.scale, p.max * p.scale
    if lo > hi then lo, hi = hi, lo end
    return math.Clamp(value, lo, hi)
end

-- =====================================================================
--  Resolution : Overrides + defaut + dosage global -> Active
-- =====================================================================

function SunsetVisuel.Apply()
    local a = {}

    for key in pairs(C.Default) do
        a[key] = SunsetVisuel.Get(key)
    end

    local inten = math.Clamp(tonumber(a.intensity) or 1, 0, 1.5)

    for _, p in ipairs(SunsetVisuel.Params) do
        local v = tonumber(a[p.key]) or p.neutral
        if p.blend then
            v = p.neutral + (v - p.neutral) * inten
        end
        a[p.key] = clampParam(p.key, v)
    end

    -- Temperature -> decalage additif par canal (chaud = rouge, froid = bleu).
    local t = a.temperature or 0
    a._addr = math.max(0, t) * 0.001
    a._addg = 0
    a._addb = math.max(0, -t) * 0.001

    SunsetVisuel.Active = a
    SunsetVisuel.VignetteDirty = true
end

-- =====================================================================
--  Sauvegarde locale (uniquement les differences avec la config serveur)
-- =====================================================================

local function saveNow()
    local diff = {}
    local n = 0
    for key, def in pairs(C.Default) do
        local v = SunsetVisuel.Overrides[key]
        if v ~= nil and v ~= def then
            diff[key] = v
            n = n + 1
        end
    end

    if n == 0 then
        if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
        return
    end

    if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
    file.Write(SAVE_FILE, util.TableToJSON(diff))
end

local function scheduleSave()
    -- Debounce : on n'ecrit pas le fichier a chaque pixel de slider.
    timer.Create("SunsetVisuel_Save", 0.75, 1, saveNow)
end

function SunsetVisuel.Load()
    local raw = file.Read(SAVE_FILE, "DATA")
    local tbl = raw and util.JSONToTable(raw) or nil
    SunsetVisuel.Overrides = istable(tbl) and tbl or {}

    -- Nettoyage : on jette les cles inconnues (config qui a evolue).
    for key in pairs(SunsetVisuel.Overrides) do
        if C.Default[key] == nil then SunsetVisuel.Overrides[key] = nil end
    end

    SunsetVisuel.Apply()
end

-- =====================================================================
--  Modification
-- =====================================================================

local cvarLock = false

function SunsetVisuel.Set(key, value)
    if C.Default[key] == nil then return end

    if BOOL_KEYS[key] then
        value = value and true or false
    else
        value = tonumber(value)
        if not value then return end
        if key == "intensity" then
            value = math.Clamp(value, 0, 1.5)
        else
            value = clampParam(key, value)
        end
    end

    SunsetVisuel.Overrides[key] = value
    SunsetVisuel.Apply()
    scheduleSave()

    -- Miroir des convars du menu Options (sans reboucler).
    if not cvarLock then
        cvarLock = true
        if key == "enabled" then
            RunConsoleCommand("sunset_visuel_enabled", value and "1" or "0")
        elseif key == "intensity" then
            RunConsoleCommand("sunset_visuel_intensity", tostring(math.Round(value * 100)))
        end
        cvarLock = false
    end
end

-- Applique un preset (valeurs partielles fusionnees au defaut).
function SunsetVisuel.SetPreset(id)
    local preset
    for _, p in ipairs(SunsetVisuel.Presets) do
        if p.id == id then preset = p break end
    end
    if not preset then return false end

    for key, def in pairs(C.Default) do
        if key ~= "enabled" and key ~= "intensity" then
            local v = preset.values[key]
            if v == nil then v = def end
            SunsetVisuel.Overrides[key] = v
        end
    end

    SunsetVisuel.Apply()
    scheduleSave()
    return true
end

-- Retour complet a la config du serveur.
function SunsetVisuel.Reset()
    SunsetVisuel.Overrides = {}
    SunsetVisuel.Apply()
    saveNow()
    if not cvarLock then
        cvarLock = true
        RunConsoleCommand("sunset_visuel_enabled", C.Default.enabled and "1" or "0")
        RunConsoleCommand("sunset_visuel_intensity", tostring(math.Round((C.Default.intensity or 1) * 100)))
        cvarLock = false
    end
end

-- =====================================================================
--  Export de la config (pour la coller dans sh_config.lua)
-- =====================================================================

local function num2str(v)
    if math.abs(v - math.Round(v)) < 0.0001 then
        return tostring(math.Round(v))
    end
    local s = string.format("%.4f", v)
    s = string.gsub(s, "0+$", "")
    s = string.gsub(s, "%.$", "")
    return s
end

local function valueString(key)
    local v = SunsetVisuel.Get(key)
    if BOOL_KEYS[key] then return v and "true" or "false" end
    return num2str(tonumber(v) or 0)
end

function SunsetVisuel.Export()
    local out = {}
    local function add(s) out[#out + 1] = s end

    local function line(key, comment)
        local pad = string.rep(" ", math.max(1, 16 - #key))
        add(string.format("    %s%s= %s,%s", key, pad, valueString(key),
            comment and ("   -- " .. comment) or ""))
    end

    add("-- sunseteasy_visuel : config exportee le " .. os.date("%d/%m/%Y a %H:%M"))
    add("-- A coller a la place de C.Default dans lua/sunseteasy_visuel/sh_config.lua")
    add("C.Default = {")
    line("enabled")
    line("intensity", "dosage global")

    for _, g in ipairs(SunsetVisuel.Groups) do
        add("")
        add("    -- " .. g.label)
        if g.toggle then line(g.toggle) end
        for _, p in ipairs(SunsetVisuel.Params) do
            if p.group == g.id then line(p.key) end
        end
    end

    add("}")
    return table.concat(out, "\n")
end

-- =====================================================================
--  RENDU
-- =====================================================================

local colorTable = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
}

local function shouldRender()
    if SunsetVisuel.Bypass then return false end
    local a = SunsetVisuel.Active
    if not a or not a.enabled then return false end
    if not IsValid(LocalPlayer()) then return false end
    -- Pas de post-process dans les rendus secondaires (cameras, ecrans TV,
    -- render targets d'autres addons) : inutile et couteux.
    if render.GetRenderTarget() ~= nil then return false end
    return a
end

hook.Add("RenderScreenspaceEffects", "SunsetVisuel_PostProcess", function()
    local a = shouldRender()
    if not a then return end

    if a.motionblur and a.mbAdd > 0 then
        DrawMotionBlur(a.mbAdd, a.mbDraw, a.mbDelay)
    end

    if a.sunbeams and a.sunMultiply > 0 then
        local sun = util.GetSunInfo()
        if sun and sun.direction and (sun.obstruction or 1) < 1 then
            local screen = (EyePos() + sun.direction * 4096):ToScreen()
            if screen.visible then
                DrawSunbeams(a.sunDarken, a.sunMultiply * (1 - sun.obstruction),
                    a.sunSize, screen.x / ScrW(), screen.y / ScrH())
            end
        end
    end

    if a.bloom and a.bloomMultiply > 0 then
        DrawBloom(a.bloomDarken, a.bloomMultiply, a.bloomSize, a.bloomSize,
            math.floor(a.bloomPasses), 1, a.bloomR, a.bloomG, a.bloomB)
    end

    colorTable["$pp_colour_addr"] = a._addr
    colorTable["$pp_colour_addg"] = a._addg
    colorTable["$pp_colour_addb"] = a._addb
    colorTable["$pp_colour_brightness"] = a.brightness
    colorTable["$pp_colour_contrast"] = a.contrast
    colorTable["$pp_colour_colour"] = a.saturation
    colorTable["$pp_colour_mulr"] = a.tintR
    colorTable["$pp_colour_mulg"] = a.tintG
    colorTable["$pp_colour_mulb"] = a.tintB
    DrawColorModify(colorTable)

    if a.sharpen and a.sharpenContrast > 0 then
        DrawSharpen(a.sharpenContrast, a.sharpenDistance)
    end
end)

-- ---------------------------------------------------------------------
--  Vignette : 4 bandes degradees dessinees par tranches.
--  Les rectangles sont pre-calcules (pas de math par frame), et refaits
--  seulement si l'ecran ou les reglages changent.
-- ---------------------------------------------------------------------
local VIG_STEPS = 28
local vigRects = {}
local vigW, vigH = 0, 0

local function buildVignette()
    vigRects = {}
    vigW, vigH = ScrW(), ScrH()

    local a = SunsetVisuel.Active
    if not a or not a.vignette then return end

    local alpha = a.vignetteAlpha or 0
    if alpha <= 0 then return end

    local bandW = math.max(1, vigW * (a.vignetteSize or 0.28))
    local bandH = math.max(1, vigH * (a.vignetteSize or 0.28))
    local stepW = bandW / VIG_STEPS
    local stepH = bandH / VIG_STEPS

    for i = 0, VIG_STEPS - 1 do
        -- Attenuation quadratique : opaque au bord, transparent vers le centre.
        local f = (1 - i / VIG_STEPS) ^ 2
        local av = math.floor(255 * alpha * f)
        if av > 0 then
            local x = i * stepW
            local y = i * stepH
            vigRects[#vigRects + 1] = { x,                  0, stepW + 1, vigH, av } -- gauche
            vigRects[#vigRects + 1] = { vigW - x - stepW,   0, stepW + 1, vigH, av } -- droite
            vigRects[#vigRects + 1] = { 0,                  y, vigW, stepH + 1, av } -- haut
            vigRects[#vigRects + 1] = { 0, vigH - y - stepH, vigW, stepH + 1, av }   -- bas
        end
    end
end

hook.Add("HUDPaintBackground", "SunsetVisuel_Vignette", function()
    local a = shouldRender()
    if not a or not a.vignette then return end

    if SunsetVisuel.VignetteDirty or vigW ~= ScrW() or vigH ~= ScrH() then
        SunsetVisuel.VignetteDirty = false
        buildVignette()
    end

    for i = 1, #vigRects do
        local r = vigRects[i]
        surface.SetDrawColor(0, 0, 0, r[5])
        surface.DrawRect(r[1], r[2], r[3], r[4])
    end
end)

-- =====================================================================
--  Convars (menu Options du spawnmenu) + commandes
-- =====================================================================

if not ConVarExists("sunset_visuel_enabled") then
    CreateClientConVar("sunset_visuel_enabled", "1", false, false,
        "Active les filtres visuels Sunset (0 = rendu GMod d'origine).", 0, 1)
end
if not ConVarExists("sunset_visuel_intensity") then
    CreateClientConVar("sunset_visuel_intensity", "100", false, false,
        "Dosage global des filtres visuels Sunset, en % (0 = aucun effet).", 0, 150)
end

cvars.AddChangeCallback("sunset_visuel_enabled", function(_, _, new)
    if cvarLock then return end
    cvarLock = true
    SunsetVisuel.Overrides.enabled = (tonumber(new) or 1) >= 1
    SunsetVisuel.Apply()
    scheduleSave()
    cvarLock = false
end, "SunsetVisuel")

cvars.AddChangeCallback("sunset_visuel_intensity", function(_, _, new)
    if cvarLock then return end
    cvarLock = true
    SunsetVisuel.Overrides.intensity = math.Clamp((tonumber(new) or 100) / 100, 0, 1.5)
    SunsetVisuel.Apply()
    scheduleSave()
    cvarLock = false
end, "SunsetVisuel")

-- Chargement au demarrage du client.
SunsetVisuel.Load()

hook.Add("InitPostEntity", "SunsetVisuel_Init", function()
    -- Les convars refletent l'etat charge (le joueur peut les voir dans Options).
    cvarLock = true
    RunConsoleCommand("sunset_visuel_enabled", SunsetVisuel.Get("enabled") and "1" or "0")
    RunConsoleCommand("sunset_visuel_intensity",
        tostring(math.Round((tonumber(SunsetVisuel.Get("intensity")) or 1) * 100)))
    cvarLock = false
    SunsetVisuel.Apply()
end)

-- Ecriture du fichier d'export (utilise par le bouton du menu).
function SunsetVisuel.WriteExport()
    local txt = SunsetVisuel.Export()
    if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
    file.Write(EXPORT_FILE, txt)
    SetClipboardText(txt)
    return txt, "garrysmod/data/" .. EXPORT_FILE
end

-- =====================================================================
--  HDR : on le coupe chez le client (C.ForceNoHDR)
-- =====================================================================
--  L'auto-exposition HDR de GMod assombrit / eblouit la scene toute seule et
--  se bagarre avec les filtres (et avec le 3D2D). mat_hdr_level 0 = HDR coupe.
--  La convar est archivee cote client : une fois poussee, elle reste.

--  SUNSET 28/10/2026 : DESACTIVE. GMod bloque mat_hdr_level depuis le Lua
--  (RunConsoleCommand ET ConCommand : "Command is blocked!"), la commande n'a
--  donc jamais eu d'effet ; elle laissait seulement 3 erreurs Lua a chaque
--  connexion, chez presque tous les joueurs (233 dans clientside_errors.txt).
--  Le HDR ne peut etre coupe que par le joueur lui-meme (options video).
hook.Remove("InitPostEntity", "SunsetVisuel_NoHDR") -- version precedente (lua refresh)

