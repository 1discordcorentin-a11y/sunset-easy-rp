-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/cl_sui.lua
--[[---------------------------------------------------------------------------
    Sunset UI - kit des menus en Lua pur (clients 32 bits)

    POURQUOI
    En 32 bits, GMod plafonne a ~4 Go d'espace memoire, deja presque rempli
    par le contenu du serveur. Chaque menu DHTML lance un navigateur Chromium
    plein ecran : a l'ouverture l'allocation echoue -> freeze puis crash.
    Les menus gardent leur version HTML en 64 bits et basculent sur une
    version Lua (VGUI + surface) en 32 bits.

    INTERRUPTEUR
        SunsetUI.UseLua()   true si le menu doit etre rendu en Lua
        convar client "sunset_ui_lua" :
            0 = auto (Lua en 32 bits, HTML en 64 bits)
            1 = toujours Lua (pour tester depuis un client 64 bits)
            2 = toujours HTML

    POLICES
    Tout passe par Sunset:CreateFont (Montserrat, jeu latin) avec des tailles
    arrondies sur une echelle fixe : les menus partagent les polices du HUD,
    l'atlas de glyphes ne grossit presque pas (cf. aaa_sunset_fontopti).

    UNITES
    SunsetUI.R(n) = n "rem" du CSS d'origine (1rem = min(ScrH/52, ScrW/82)),
    pour reprendre telles quelles les dimensions des maquettes HTML.

    ICONES
    PNG blancs 64x64 dans materials/sunset_ui/icons (meme jeu que les SVG
    des menus HTML), generes par tools/sunset_ui_icons/gen_icons.py.
---------------------------------------------------------------------------]]

SunsetUI = SunsetUI or {}
local SUI = SunsetUI

-- ---------------------------------------------------------------------------
-- Interrupteur HTML / Lua
-- ---------------------------------------------------------------------------
local cvMode = CreateClientConVar("sunset_ui_lua", "0", true, false,
    "Menus Sunset : 0 = auto (Lua en 32 bits), 1 = toujours Lua, 2 = toujours HTML", 0, 2)

function SUI.UseLua()
    local iMode = cvMode:GetInt()
    if iMode == 1 then return true end
    if iMode == 2 then return false end
    return not (jit and jit.arch == "x64")
end

function Sunset:UseLuaUI()
    return SUI.UseLua()
end

-- ---------------------------------------------------------------------------
-- Palette (tokens du CSS des menus HTML)
-- Les variantes "O" sont pre-melangees sur le fond de fenetre (opaques) :
-- pas de superposition de transparences, pas de stencil pour les lisérés.
-- ---------------------------------------------------------------------------
SUI.Col = {
    Bg0     = Color(10, 13, 28),
    Bg1     = Color(15, 19, 38),
    Bg2     = Color(21, 26, 51),

    WinTop  = Color(20, 26, 54),          -- #141a36
    WinBot  = Color(14, 16, 36),          -- #0d1024 / #120f22
    Side    = Color(11, 13, 30),          -- barre latérale (rgba(7,9,20,.55) sur la fenêtre)
    Modal   = Color(25, 30, 64),          -- popups (#1d2348 -> #131734)
    ModalB  = Color(19, 23, 52),

    -- Translucides (sur le monde 3D / fonds variables)
    Card    = Color(255, 255, 255, 9),
    Card2   = Color(255, 255, 255, 18),
    Stroke  = Color(255, 255, 255, 20),
    Stroke2 = Color(255, 255, 255, 41),

    -- Opaques pré-mélangées sur la fenêtre
    CardO   = Color(24, 27, 50),          -- --card
    Card2O  = Color(33, 36, 57),          -- --card2
    RowO    = Color(26, 29, 51),          -- rgba(255,255,255,.04)
    HoverO  = Color(34, 37, 58),          -- rgba(255,255,255,.075)
    StrokeO = Color(35, 38, 59),          -- --stroke
    Stroke2O = Color(54, 57, 76),         -- --stroke2

    Txt     = Color(238, 240, 255),
    Muted   = Color(154, 160, 195),
    Muted2  = Color(110, 116, 148),

    Acc1    = Color(255, 177, 85),        -- orange
    Acc2    = Color(255, 122, 72),        -- corail
    Acc3    = Color(255, 77, 109),        -- rose

    Green   = Color(46, 230, 168),
    Red     = Color(255, 93, 108),
    Gold    = Color(255, 194, 75),
    Silver  = Color(201, 212, 239),
    Bronze  = Color(226, 154, 99),

    Dim     = Color(5, 7, 16, 215),       -- fond assombri derrière un menu
    ModalDim = Color(5, 8, 18, 160),      -- fond derrière un popup interne
    Scroll  = Color(255, 255, 255, 30),
    ScrollH = Color(255, 255, 255, 64),
    White   = Color(255, 255, 255),
    Black   = Color(0, 0, 0),
}
local C = SUI.Col

-- Couleur avec alpha (cache indexé par la valeur RGBA : marche aussi avec
-- une couleur tampon qui change, ex. LerpColor ; taille plafonnée)
local tAlphaCache, iAlphaCount = {}, 0
function SUI.Alpha(c, a)
    a = math.Clamp(math.Round(a), 0, 255)
    local k = ((math.floor(c.r) * 256 + math.floor(c.g)) * 256 + math.floor(c.b)) * 256 + a
    local r = tAlphaCache[k]
    if not r then
        if iAlphaCount >= 4096 then tAlphaCache, iAlphaCount = {}, 0 end
        r = Color(c.r, c.g, c.b, a)
        tAlphaCache[k] = r
        iAlphaCount = iAlphaCount + 1
    end
    return r
end

-- Interpolation de couleur dans une couleur tampon (pas d'allocation)
function SUI.LerpColor(f, a, b, out)
    out = out or Color(0, 0, 0)
    out.r = a.r + (b.r - a.r) * f
    out.g = a.g + (b.g - a.g) * f
    out.b = a.b + (b.b - a.b) * f
    out.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * f
    return out
end

-- Couleur stable dérivée d'un texte (fond des avatars par initiales)
function SUI.HashColor(s, fSat, fVal)
    s = tostring(s or "?")
    local h = 0
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 360 end
    return HSVToColor(h, fSat or 0.65, fVal or 0.75)
end

-- Majuscules UTF-8 : string.upper ne touche pas aux lettres accentuées
-- ("Légal" -> "LéGAL"). Équivalent du text-transform:uppercase du CSS.
local tUpperAccents = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È",
    ["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
    ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["æ"] = "Æ", -- œ / ÿ : majuscules hors Latin-1, laissées telles quelles
}
local tUpperCache = {}
function SUI.Upper(s)
    s = tostring(s or "")
    local sOut = tUpperCache[s]
    if sOut then return sOut end
    sOut = string.upper(s):gsub("[\195\197][\128-\191]", tUpperAccents)
    if table.Count(tUpperCache) > 256 then tUpperCache = {} end
    tUpperCache[s] = sOut
    return sOut
end

function SUI.Initials(s)
    s = string.Trim(tostring(s or "?"))
    local a, b = s:match("^(%S)%S*%s+(%S)")
    if a then return (a .. b):upper() end
    return (s:sub(1, 1) ~= "" and s:sub(1, 1) or "?"):upper()
end

-- ---------------------------------------------------------------------------
-- Unités
-- ---------------------------------------------------------------------------
local fRemPx, fScale = 20, 1

local function updateUnits()
    fRemPx = math.min(ScrH() / 52, ScrW() / 82)
    fScale = math.min(ScrW() / 1920, ScrH() / 1080)
end
updateUnits()

-- n rem du CSS -> pixels écran
function SUI.R(n)
    return math.Round(n * fRemPx)
end

-- pixels d'une maquette 1920x1080 -> pixels écran
function SUI.S(n)
    return math.Round(n * fScale)
end

-- ---------------------------------------------------------------------------
-- Polices : poids "Medium" | "SemiBold" | "Bold", taille en rem.
-- La taille est ramenée sur une échelle fixe pour réutiliser les polices
-- déjà créées par les autres addons Sunset (Sunset:CreateFont).
-- ---------------------------------------------------------------------------
local tSizes = { 12, 13, 14, 15, 16, 18, 20, 22, 24, 26, 30, 34, 40, 48, 60 }
local tFontCache = {}

local function snapSize(fNominal)
    local iBest, fBestDiff = tSizes[1], math.huge
    for _, i in ipairs(tSizes) do
        local f = math.abs(i - fNominal)
        if f < fBestDiff then iBest, fBestDiff = i, f end
    end
    return iBest
end

function SUI.Font(sWeight, fRem)
    local tW = tFontCache[sWeight]
    if not tW then tW = {} tFontCache[sWeight] = tW end
    local sFont = tW[fRem]
    if sFont then return sFont end

    -- Sunset:CreateFont multiplie la taille par ScrW/1920 : on vise des pixels réels
    local fPixels = fRem * fRemPx
    local iNominal = snapSize(fPixels * 1920 / ScrW())

    sFont = Sunset:CreateFont(sWeight, iNominal) or "DermaDefault"
    tW[fRem] = sFont
    return sFont
end

-- ---------------------------------------------------------------------------
-- Icônes
-- ---------------------------------------------------------------------------
local tIconMats = {}
local GLYPH_RATIO = 64 / 56 -- le PNG a une marge (cf. gen_icons.py)

function SUI.IconMat(sName)
    if not sName then return end
    local m = tIconMats[sName]
    if m == nil then
        m = Material("sunset_ui/icons/" .. string.lower(sName) .. ".png", "smooth mips")
        if m:IsError() then m = false end
        tIconMats[sName] = m
    end
    return m or nil
end

-- Dessine l'icône dans le carré (x, y, iSize)
function SUI.DrawIcon(sName, x, y, iSize, cColor)
    local m = SUI.IconMat(sName)
    if not m then return end
    local fFull = iSize * GLYPH_RATIO
    local fOff = (fFull - iSize) / 2
    surface.SetMaterial(m)
    surface.SetDrawColor(cColor or C.Txt)
    surface.DrawTexturedRect(x - fOff, y - fOff, fFull, fFull)
end

-- Variante centrée sur (cx, cy)
function SUI.DrawIconC(sName, cx, cy, iSize, cColor)
    SUI.DrawIcon(sName, cx - iSize / 2, cy - iSize / 2, iSize, cColor)
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- Sens vérifié dans les VTF du jeu (garrysmod_dir.vpk)
local mGradL = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mGradR = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mGradU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas
local mGradD = Material("vgui/gradient-d") -- opaque en bas   -> transparent en haut

SUI.Mat = { GradR = mGradR, GradL = mGradL, GradD = mGradD, GradU = mGradU }

function SUI.Box(r, x, y, w, h, c)
    draw.RoundedBox(r, x, y, w, h, c)
end

-- Boîte opaque avec liseré 1px (fond opaque obligatoire)
function SUI.BoxStroke(r, x, y, w, h, cFill, cStroke, iThick)
    iThick = iThick or 1
    draw.RoundedBox(r, x, y, w, h, cStroke)
    draw.RoundedBox(math.max(r - iThick, 0), x + iThick, y + iThick, w - iThick * 2, h - iThick * 2, cFill)
end

-- Stencil sans closure (mêmes réglages que Sunset:DrawStencilMask) :
-- appelé à chaque frame par les boutons, on n'alloue rien.
--   StencilMask(bInvert) -> dessin du masque -> StencilDraw(bInvert) -> rendu -> StencilEnd()
local function StencilMask(bInvert)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilDraw(bInvert)
    -- KEEP : sinon le premier dessin réécrit le stencil hors masque et les
    -- couches suivantes ne sont plus découpées
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(bInvert and 0 or 1)
end

-- Masque arrondi en polygone : draw.RoundedBox écrit le carré entier de ses
-- coins dans le stencil (pas de test d'alpha). Table de sommets réutilisée.
local iSeg = 8
local tCos, tSin = {}, {}
for i = 0, iSeg do
    local a = (i / iSeg) * math.pi / 2
    tCos[i], tSin[i] = math.cos(a), math.sin(a)
end
local tPoly, iPolyN = {}, 0

local function PolyAdd(px, py)
    iPolyN = iPolyN + 1
    local v = tPoly[iPolyN]
    if not v then v = {} tPoly[iPolyN] = v end
    v.x, v.y = px, py
end

-- iQuarter : 0 = haut-gauche, 1 = haut-droit, 2 = bas-droit, 3 = bas-gauche
local function PolyCorner(cx, cy, r, iQuarter)
    for i = 0, iSeg do
        local c, sn = tCos[i], tSin[i]
        if iQuarter == 0 then PolyAdd(cx - c * r, cy - sn * r)
        elseif iQuarter == 1 then PolyAdd(cx + sn * r, cy - c * r)
        elseif iQuarter == 2 then PolyAdd(cx + c * r, cy + sn * r)
        else PolyAdd(cx - sn * r, cy + c * r) end
    end
end

local function MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    r = math.max(0, math.min(r, w / 2, h / 2))
    iPolyN = 0
    if tl ~= false and r > 0 then PolyCorner(x + r, y + r, r, 0) else PolyAdd(x, y) end
    if tr ~= false and r > 0 then PolyCorner(x + w - r, y + r, r, 1) else PolyAdd(x + w, y) end
    if br ~= false and r > 0 then PolyCorner(x + w - r, y + h - r, r, 2) else PolyAdd(x + w, y + h) end
    if bl ~= false and r > 0 then PolyCorner(x + r, y + h - r, r, 3) else PolyAdd(x, y + h) end
    for i = #tPoly, iPolyN + 1, -1 do tPoly[i] = nil end
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(tPoly)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Découpe arrondie réutilisable (sans closure) :
--   SUI.ClipBegin(r, x, y, w, h) ... dessins découpés ... SUI.ClipEnd()
function SUI.ClipBegin(r, x, y, w, h, tl, tr, bl, br)
    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
end
SUI.ClipEnd = StencilEnd

-- Liseré seul (anneau via stencil) : pour les fonds translucides
function SUI.Outline(r, x, y, w, h, c, iThick)
    iThick = iThick or 1
    StencilMask(true)
    MaskRounded(math.max(r - iThick, 0), x + iThick, y + iThick, w - iThick * 2, h - iThick * 2)
    StencilDraw(true)
    draw.RoundedBox(r, x, y, w, h, c)
    StencilEnd()
end

-- Dégradé horizontal arrondi (base cMid, teinte cLeft/cRight aux bords)
function SUI.Gradient(r, x, y, w, h, cMid, cLeft, cRight, tCorners)
    if w <= 0 or h <= 0 then return end
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local tl, tr, bl, br = true, true, true, true
    if tCorners then tl, tr, bl, br = tCorners[1], tCorners[2], tCorners[3], tCorners[4] end

    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
    surface.SetDrawColor(cMid)
    surface.DrawRect(x, y, w, h)
    if cLeft then
        surface.SetMaterial(mGradL)
        surface.SetDrawColor(cLeft)
        surface.DrawTexturedRect(x, y, w, h)
    end
    if cRight then
        surface.SetMaterial(mGradR)
        surface.SetDrawColor(cRight)
        surface.DrawTexturedRect(x, y, w, h)
    end
    StencilEnd()
end

-- Dégradé vertical arrondi (haut cTop -> bas cBot)
function SUI.GradientV(r, x, y, w, h, cTop, cBot, tCorners)
    if w <= 0 or h <= 0 then return end
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local tl, tr, bl, br = true, true, true, true
    if tCorners then tl, tr, bl, br = tCorners[1], tCorners[2], tCorners[3], tCorners[4] end

    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
    surface.SetDrawColor(cBot)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradU)
    surface.SetDrawColor(cTop)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Dégradé d'accent des menus (orange -> corail -> rose)
function SUI.Accent(r, x, y, w, h, tCorners, iAlpha)
    if iAlpha and iAlpha < 255 then
        SUI.Gradient(r, x, y, w, h, SUI.Alpha(C.Acc2, iAlpha), SUI.Alpha(C.Acc1, iAlpha), SUI.Alpha(C.Acc3, iAlpha), tCorners)
        return
    end
    SUI.Gradient(r, x, y, w, h, C.Acc2, C.Acc1, C.Acc3, tCorners)
end

-- Ombre douce bon marché (quelques boîtes translucides)
local tShadowCols = { Color(0, 0, 0, 22), Color(0, 0, 0, 16), Color(0, 0, 0, 10), Color(0, 0, 0, 6) }
function SUI.Shadow(r, x, y, w, h, iSpread)
    iSpread = iSpread or SUI.R(0.35)
    for i = 1, 4 do
        local e = math.Round(iSpread * i / 2)
        draw.RoundedBox(r + e, x - e, y - e + iSpread, w + e * 2, h + e * 2, tShadowCols[i])
    end
end

-- Fond de fenêtre (dégradé vertical + liseré), opaque
function SUI.DrawWindow(r, x, y, w, h)
    draw.RoundedBox(r, x, y, w, h, C.StrokeO)
    SUI.GradientV(math.max(r - 1, 0), x + 1, y + 1, w - 2, h - 2, C.WinTop, C.WinBot)
end

function SUI.Disc(cx, cy, iRadius, c)
    Sunset:DrawDisc(cx, cy, iRadius, nil, c)
end

-- ---------------------------------------------------------------------------
-- Texte
-- ---------------------------------------------------------------------------
function SUI.Text(s, sFont, x, y, c, iAlignX, iAlignY)
    return draw.SimpleText(s, sFont, x, y, c, iAlignX or TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
end

function SUI.TextSize(s, sFont)
    surface.SetFont(sFont)
    return surface.GetTextSize(s)
end

-- Texte tronqué avec "..." (résultat mis en cache par police / largeur)
local tEllipsis = {}
function SUI.Ellipsis(s, sFont, iMaxW)
    s = tostring(s or "")
    local tF = tEllipsis[sFont]
    if not tF then tF = {} tEllipsis[sFont] = tF end
    local tE = tF[s]
    if tE and tE[1] == iMaxW then return tE[2] end

    surface.SetFont(sFont)
    local sOut = s
    if surface.GetTextSize(s) > iMaxW then
        local iLo, iHi = 0, #s
        while iLo < iHi do
            local iMid = math.ceil((iLo + iHi) / 2)
            if surface.GetTextSize(s:sub(1, iMid) .. "...") <= iMaxW then iLo = iMid else iHi = iMid - 1 end
        end
        -- ne coupe pas au milieu d'un caractère UTF-8
        while iLo > 0 and s:byte(iLo + 1) and s:byte(iLo + 1) >= 128 and s:byte(iLo + 1) < 192 do iLo = iLo - 1 end
        sOut = s:sub(1, iLo) .. "..."
    end

    if table.Count(tF) > 512 then tEllipsis[sFont] = {} tF = tEllipsis[sFont] end
    tF[s] = { iMaxW, sOut }
    return sOut
end

-- Découpe en lignes tenant dans iMaxW (gère les \n). Résultat en cache.
local tWrapCache = {}
function SUI.Wrap(s, sFont, iMaxW, iMaxLines)
    s = tostring(s or "")
    local sKey = sFont .. "\1" .. iMaxW .. "\1" .. (iMaxLines or 0) .. "\1" .. s
    local tCached = tWrapCache[sKey]
    if tCached then return tCached end

    surface.SetFont(sFont)
    local tLines = {}
    for _, sPara in ipairs(string.Explode("\n", s)) do
        local sCur = ""
        for _, sWord in ipairs(string.Explode(" ", sPara)) do
            local sTry = (sCur == "") and sWord or (sCur .. " " .. sWord)
            if sCur ~= "" and surface.GetTextSize(sTry) > iMaxW then
                tLines[#tLines + 1] = sCur
                sCur = sWord
            else
                sCur = sTry
            end
        end
        tLines[#tLines + 1] = sCur
    end

    if iMaxLines and #tLines > iMaxLines then
        local sLast = tLines[iMaxLines]
        for i = #tLines, iMaxLines, -1 do tLines[i] = nil end
        tLines[iMaxLines] = SUI.Ellipsis(sLast .. " ...", sFont, iMaxW)
    end

    if table.Count(tWrapCache) > 256 then tWrapCache = {} end
    tWrapCache[sKey] = tLines
    return tLines
end

-- Dessine des lignes (renvoie la hauteur totale)
function SUI.DrawLines(tLines, sFont, x, y, c, iAlignX, fLineH)
    surface.SetFont(sFont)
    local _, iH = surface.GetTextSize("Ag")
    local iStep = math.Round(iH * (fLineH or 1.15))
    for i, sLine in ipairs(tLines) do
        draw.SimpleText(sLine, sFont, x, y + (i - 1) * iStep, c, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return #tLines * iStep
end

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
local tSounds = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav",
}

function SUI.Sound(sKey)
    local s = tSounds[sKey or "click"]
    if s then surface.PlaySound(s) end
end

-- ---------------------------------------------------------------------------
-- Animation : rapproche une valeur de sa cible (indépendant des FPS)
-- ---------------------------------------------------------------------------
function SUI.Approach(fCur, fTarget, fSpeed)
    local f = math.min(FrameTime() * (fSpeed or 12), 1)
    fCur = fCur + (fTarget - fCur) * f
    if math.abs(fTarget - fCur) < 0.002 then return fTarget end
    return fCur
end

-- ---------------------------------------------------------------------------
-- Images distantes (logos imgur, icônes de métiers...) -> Material
-- PNG / JPG uniquement. Fichier gardé dans data/sunset_ui/ (réutilisé aux
-- connexions suivantes), un seul téléchargement par URL et par session.
-- ---------------------------------------------------------------------------
local tWebMats, tWebPending = {}, {}

local function webFile(sUrl, sExt)
    return ("sunset_ui/%s.%s"):format(util.CRC(sUrl), sExt)
end

local function webResolve(sUrl, m)
    tWebMats[sUrl] = m or false
    local tCbs = tWebPending[sUrl]
    tWebPending[sUrl] = nil
    if not m or not tCbs then return end
    for _, fn in ipairs(tCbs) do ProtectedCall(function() fn(m) end) end
end

-- Renvoie le Material s'il est prêt, sinon lance le téléchargement et
-- appelle fnCallback(mat) quand il arrive. nil = indisponible.
function SUI.WebMaterial(sUrl, fnCallback)
    if not isstring(sUrl) then return end

    -- Image du jeu référencée façon HTML : asset://garrysmod/materials/<chemin>
    local sAsset = sUrl:match("^asset://garrysmod/materials/(.+)$")
    if sAsset then
        local m = tWebMats[sUrl]
        if m == nil then
            m = Material(sAsset, "smooth mips")
            if m:IsError() then m = false end
            tWebMats[sUrl] = m
        end
        if m and fnCallback then fnCallback(m) end
        return m or nil
    end

    if not sUrl:find("^https?://") then return end

    local m = tWebMats[sUrl]
    if m then
        if fnCallback then fnCallback(m) end
        return m
    end
    if m == false then return end

    if tWebPending[sUrl] then
        if fnCallback then table.insert(tWebPending[sUrl], fnCallback) end
        return
    end

    -- Déjà téléchargé lors d'une session précédente
    for _, sExt in ipairs({ "png", "jpg" }) do
        local sFile = webFile(sUrl, sExt)
        if file.Exists(sFile, "DATA") then
            local mat = Material("../data/" .. sFile, "smooth mips")
            if not mat:IsError() then
                tWebMats[sUrl] = mat
                if fnCallback then fnCallback(mat) end
                return mat
            end
        end
    end

    tWebPending[sUrl] = fnCallback and { fnCallback } or {}

    http.Fetch(sUrl, function(sBody, _, _, iCode)
        if (iCode and iCode ~= 200) or not isstring(sBody) or #sBody < 8 then return webResolve(sUrl, nil) end

        local sExt
        if sBody:sub(1, 4) == "\137PNG" then sExt = "png"
        elseif sBody:sub(1, 2) == "\255\216" then sExt = "jpg" end
        if not sExt then return webResolve(sUrl, nil) end

        if not file.IsDir("sunset_ui", "DATA") then file.CreateDir("sunset_ui") end
        local sFile = webFile(sUrl, sExt)
        file.Write(sFile, sBody)

        local mat = Material("../data/" .. sFile, "smooth mips")
        webResolve(sUrl, (not mat:IsError()) and mat or nil)
    end, function()
        webResolve(sUrl, nil)
    end)
end

-- Dessine un Material dans (x, y, w, h) en mode "contain" (ratio conservé)
function SUI.DrawMaterialContain(m, x, y, w, h, c)
    local tw, th = m:Width(), m:Height()
    if tw <= 0 or th <= 0 then return end
    local f = math.min(w / tw, h / th)
    local dw, dh = tw * f, th * f
    surface.SetMaterial(m)
    surface.SetDrawColor(c or color_white)
    surface.DrawTexturedRect(x + (w - dw) / 2, y + (h - dh) / 2, dw, dh)
end

-- Mode "cover" : remplit la zone, rogne le surplus (UV)
function SUI.DrawMaterialCover(m, x, y, w, h, c)
    local tw, th = m:Width(), m:Height()
    if tw <= 0 or th <= 0 or w <= 0 or h <= 0 then return end
    local fTex, fBox = tw / th, w / h
    local u0, v0, u1, v1 = 0, 0, 1, 1
    if fTex > fBox then
        local fCut = (1 - fBox / fTex) / 2
        u0, u1 = fCut, 1 - fCut
    else
        local fCut = (1 - fTex / fBox) / 2
        v0, v1 = fCut, 1 - fCut
    end
    surface.SetMaterial(m)
    surface.SetDrawColor(c or color_white)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- ---------------------------------------------------------------------------
-- Menus ouverts : Échap ferme le dernier menu Lua au lieu d'ouvrir la pause
-- ---------------------------------------------------------------------------
SUI.tOpen = SUI.tOpen or {}

function SUI.PushMenu(v)
    table.insert(SUI.tOpen, v)
end

function SUI.PopMenu(v)
    for i = #SUI.tOpen, 1, -1 do
        if SUI.tOpen[i] == v then table.remove(SUI.tOpen, i) end
    end
end

-- Ferme le menu Lua du dessus. Renvoie true si Échap a été "consommé"
-- (menu fermé, ou menu verrouillé qui bloque la pause).
-- Appelé aussi par le menu Échap Sunset avant de s'ouvrir : l'ordre des
-- hooks OnPauseMenuShow n'est pas garanti.
function SUI.CloseTop()
    for i = #SUI.tOpen, 1, -1 do
        local v = SUI.tOpen[i]
        if not IsValid(v) or v.bClosing then
            table.remove(SUI.tOpen, i)
        else
            if v.bCloseOnEscape ~= false then v:Close() end
            return true
        end
    end
    return false
end

hook.Add("OnPauseMenuShow", "SunsetUI:EscapeCloses", function()
    if SUI.CloseTop() then return false end
end)

hook.Add("OnScreenSizeChanged", "SunsetUI:Units", function()
    updateUnits()
    tFontCache = {}
    tEllipsis = {}
    tWrapCache = {}
end)

