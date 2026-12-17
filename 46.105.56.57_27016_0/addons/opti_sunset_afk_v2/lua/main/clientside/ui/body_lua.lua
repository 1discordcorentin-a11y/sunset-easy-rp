-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/clientside/ui/body_lua.lua
--[[
    UI CLIENT - sunset_afk_v2 (écran AFK, version Lua pure pour clients 32 bits)

    Même écran que body.lua (DHTML), dessiné en VGUI + surface avec le kit
    SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua) : en 32 bits, un
    Chromium plein écran ouvert pendant des heures fait déborder la mémoire.

    Routage : sunsetAFK.ui.createBody / closeBody (body.lua) basculent ici
    quand SunsetUI.UseLua() est vrai. Données : sunsetAFK.ui.BuildPayload
    (le même payload que le HTML). API gardée pour clientside/network.lua :
    frame.moneyFrame.onGeneration / frame.sunCoinFrame.onGeneration.

    L'écran reste ouvert toute la session AFK, il est donc fait pour coûter
    peu : rien n'est alloué dans les Paint (couleurs pré-calculées, textes
    reconstruits une fois par seconde, stencil sans fonction anonyme), pas de
    flou, une seule lueur en dégradé et 26 étoiles qui scintillent.
    Mode nuit : écran noir, le reste n'est plus dessiné du tout.

    Le bouton "SunsetAFK.Button" est défini dans currencyFrame_lua.lua.
]]

local sunsetAFK = sunsetAFK
local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas
local mOpaqueBottom = Material("vgui/gradient-d") -- opaque en bas -> transparent en haut

-- Sons UI (même liste blanche que body.lua)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
    ["money"] = "garrysmod/save_load1.wav",
    ["sun"]   = "garrysmod/save_load2.wav",
}

-- Palette du CSS, translucides pré-mélangées sur le fond #070a18 (opaques)
local cBg       = Color(7, 10, 24)          -- --bg0
local cGlowSun  = Color(255, 96, 92, 26)    -- lueur chaude en bas (.glowSun)
local cBtnBg    = Color(27, 30, 42)         -- --card2
local cBtnBgH   = Color(37, 39, 52)         -- rgba(255,255,255,.12)
local cBtnLine  = Color(29, 32, 45)         -- --stroke
local cBtnLineH = Color(52, 54, 65)         -- --stroke2
local cOffLine  = Color(94, 39, 54)         -- rgba(255,93,108,.35)
local cQuitBg   = Color(37, 20, 34)         -- rgba(255,93,108,.12)
local cQuitLine = Color(106, 43, 58)        -- rgba(255,93,108,.4)
local cPillBg   = Color(17, 20, 33)         -- --card
local cTrack    = Color(33, 37, 59)         -- rgba(255,255,255,.07) sur la carte
local cNightSub = Color(154, 160, 195)      -- #9aa0c3

-- Thèmes des cartes (--cc, dégradé --ca, --csoft / --cline sur la carte)
local tThemes = {
    money = {
        cc = Color(46, 230, 168), cc2 = Color(25, 184, 132),
        cSoft = Color(23, 50, 68), cLine = Color(28, 87, 88),
    },
    sun = {
        cc = Color(255, 194, 75), cc2 = Color(255, 157, 43),
        cSoft = Color(48, 46, 57), cLine = Color(91, 76, 60),
    },
}

-- Ponctuation hors Latin-1 (absente des polices) -> équivalent ASCII
local tTypo = {
    ["\226\128\147"] = "-", ["\226\128\148"] = "-",       -- tirets
    ["\226\128\152"] = "'", ["\226\128\153"] = "'",       -- apostrophes
    ["\226\128\156"] = "\"", ["\226\128\157"] = "\"",     -- guillemets
    ["\226\128\166"] = "...",                             -- points de suspension
}

-- ============================================================================
-- HELPERS
-- ============================================================================

local function Latin(s)
    local sOut = tostring(s or ""):gsub("\226\128[\147\148\152\153\156\157\166]", tTypo)
    return sOut
end

-- "a || b || c" du JS : nil, false, 0 et "" passent au suivant
local function JsOr(...)
    local n = select("#", ...)
    for i = 1, n do
        local v = select(i, ...)
        if v and v ~= 0 and v ~= "" then return v end
    end
    return (select(n, ...))
end

-- 12345 -> "12 345" (fmt() du JS)
local function FormatSpaced(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    local sOut = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.Trim(sOut)
end

-- Secondes -> "MM:SS" ou "H:MM:SS" (mmss() du JS, arrondi au-dessus)
local function FormatDuration(fSeconds)
    local s = math.max(0, math.ceil(fSeconds))
    local h = math.floor(s / 3600)
    s = s - h * 3600
    local m = math.floor(s / 60)
    s = s - m * 60
    if h > 0 then return ("%d:%02d:%02d"):format(h, m, s) end
    return ("%02d:%02d"):format(m, s)
end

-- Lettres espacées (letter-spacing du CSS) : positions calculées une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

-- tL[3] = couleur propre à la lettre (sinon cColor)
local function DrawSpaced(t, x, y, cColor, iAlignY)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, tL[3] or cColor, TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
    end
end

-- Stencil sans fonction anonyme (Sunset:DrawStencilMask en alloue 2 par appel)
local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Dégradé horizontal plein (cLeft -> cRight), à utiliser sous stencil
local function HGrad(x, y, w, h, cLeft, cRight)
    surface.SetDrawColor(cLeft)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Boîte arrondie au dégradé d'accent (orange -> corail -> rose)
local function AccentBox(r, x, y, w, h)
    StencilBegin()
    draw.RoundedBox(r, x, y, w, h, color_white)
    StencilApply()
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueLeft)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- ============================================================================
-- CARTE DE GAIN (Argent / Suncoins)
-- ============================================================================

local CARD = {}

function CARD:Init()
    self:SetMouseInputEnabled(false)
    self.iTotal = 0
    self.cTmpVal = Color(0, 0, 0)
    -- matrice / vecteurs réutilisés pour l'effet "pop" (aucune allocation)
    self.mPop = Matrix()
    self.vScale = Vector(1, 1, 1)
    self.vTrans = Vector(0, 0, 0)
end

--[[
    t = {
        tTheme, sIcon, sName, sRate, tF (polices)
        fPeriod     durée d'un cycle de gain (s)
        fDeadline   RealTime() du prochain gain
        fnFormat    total -> texte affiché ("500 €")
    }
]]
function CARD:Setup(t)
    local R = SUI.R
    self.tTheme = t.tTheme
    self.sIcon = t.sIcon
    self.sRate = t.sRate
    self.tF = t.tF
    self.fPeriod = math.max(tonumber(t.fPeriod) or 60, 0.001)
    self.fDeadline = t.fDeadline
    self.fnFormat = t.fnFormat
    self.sVal = self.fnFormat(0)

    self.iRadius = R(1.2)
    self.iBar = math.max(2, R(0.15))
    self.iPadX = R(1.6)

    -- En-tête : tuile icône, nom (majuscules espacées), pastille de gain
    self.iIco = R(2.6)
    self.iIcoR = R(0.75)
    self.iIcoGlyph = R(1.25)
    self.iHeadCY = R(1.5) + math.Round(self.iIco / 2)
    self.iNameX = self.iPadX + self.iIco + R(0.8)
    self.tName = BuildSpaced(SUI.Upper(t.sName), self.tF.name, R(0.72 * 0.14))

    local iRateW, iRateH = SUI.TextSize(self.sRate, self.tF.rate)
    self.iPillW = iRateW + R(0.7) * 2
    self.iPillH = iRateH + R(0.32) * 2
    self.iPillR = math.floor(self.iPillH / 2)
    self.iPillY = self.iHeadCY - math.Round(self.iPillH / 2)

    -- Valeur, sous-titre, barre, pied (hauteurs de ligne du CSS)
    local iValY = R(1.5) + self.iIco + R(1.05)
    local iValH = R(2.5 * 1.1)
    self.iValCY = iValY + math.Round(iValH / 2)
    self.iSubY = iValY + iValH + R(0.15)
    self.iTrackY = self.iSubY + R(0.78 * 1.26) + R(1.15)
    self.iTrackH = R(0.55)
    self.iTrackR = R(0.3)
    local iFootH = R(0.74 * 1.26)
    self.iFootCY = self.iTrackY + self.iTrackH + R(0.6) + math.Round(iFootH / 2)

    -- "+X" flottant : part de top 4.2rem (+.6rem) et monte jusqu'à -2.6rem
    self.iGainY = R(4.2)
    self.iGainFrom = R(0.6)
    self.iGainTo = -R(2.6)
    self.iGainR = R(1.4)
    self.iShadow = math.max(1, R(0.1))

    self:SetSize(R(25), self.iFootCY + math.Round(iFootH / 2) + R(1.5))
end

-- Gain reçu du serveur : total, barre remise à zéro, pop + "+X"
function CARD:OnGain(iGain, sGain)
    local fNow = RealTime()
    self.iTotal = self.iTotal + iGain
    self.sVal = self.fnFormat(self.iTotal)
    self.fDeadline = fNow + self.fPeriod
    self.iCdSec = nil
    self.fPopStart = fNow
    self.fGainStart = fNow
    self.sGain = sGain
end

function CARD:Paint(w, h)
    local th = self.tTheme
    local tF = self.tF
    local r = self.iRadius
    local fNow = RealTime()

    -- Fond (dégradé vertical) + barre d'accent du haut : un seul stencil
    draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
    StencilBegin()
    draw.RoundedBox(r - 1, 1, 1, w - 2, h - 2, color_white)
    StencilApply()
    surface.SetDrawColor(C.WinBot)
    surface.DrawRect(1, 1, w - 2, h - 2)
    surface.SetMaterial(mOpaqueTop)
    surface.SetDrawColor(C.WinTop)
    surface.DrawTexturedRect(1, 1, w - 2, h - 2)
    HGrad(1, 1, w - 2, self.iBar, th.cc, th.cc2)
    StencilEnd()

    local x = self.iPadX

    -- En-tête
    local iIco = self.iIco
    SUI.BoxStroke(self.iIcoR, x, self.iHeadCY - iIco / 2, iIco, iIco, th.cSoft, th.cLine)
    SUI.DrawIconC(self.sIcon, x + iIco / 2, self.iHeadCY, self.iIcoGlyph, th.cc)
    DrawSpaced(self.tName, self.iNameX, self.iHeadCY, C.Muted, TEXT_ALIGN_CENTER)

    local iPillX = w - x - self.iPillW
    SUI.BoxStroke(self.iPillR, iPillX, self.iPillY, self.iPillW, self.iPillH, th.cSoft, th.cLine)
    draw.SimpleText(self.sRate, tF.rate, iPillX + self.iPillW / 2, self.iHeadCY, th.cc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Total de la session : grossit (x1.12) et prend la couleur de la carte
    local fPop = 0
    if self.fPopStart then
        local t = (fNow - self.fPopStart) / 0.45
        if t >= 1 then
            self.fPopStart = nil
        else
            local k = (t < 0.35) and (t / 0.35) or (1 - (t - 0.35) / 0.65)
            fPop = k * k * (3 - 2 * k)
        end
    end

    if fPop > 0 then
        local cVal = SUI.LerpColor(fPop, C.Txt, th.cc, self.cTmpVal)
        local fScale = 1 + 0.12 * fPop
        local sx, sy = self:LocalToScreen(x, self.iValCY)
        self.vScale:SetUnpacked(fScale, fScale, 1)
        self.vTrans:SetUnpacked(sx * (1 - fScale), sy * (1 - fScale), 0)
        self.mPop:Identity()
        self.mPop:SetTranslation(self.vTrans)
        self.mPop:SetScale(self.vScale)
        render.PushFilterMag(TEXFILTER.LINEAR)
        render.PushFilterMin(TEXFILTER.LINEAR)
        cam.PushModelMatrix(self.mPop, true)
        draw.SimpleText(self.sVal, tF.val, x, self.iValCY, cVal, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
        render.PopFilterMin()
        render.PopFilterMag()
    else
        draw.SimpleText(self.sVal, tF.val, x, self.iValCY, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText("gagnés cette session", tF.sub, x, self.iSubY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Barre jusqu'au prochain gain (pleine = gain imminent)
    local fRemain = math.max(0, self.fDeadline - fNow)
    local iTrackW = w - x * 2
    draw.RoundedBox(self.iTrackR, x, self.iTrackY, iTrackW, self.iTrackH, cTrack)
    local iFill = math.Round(iTrackW * math.Clamp(1 - fRemain / self.fPeriod, 0, 1))
    if iFill >= 1 then
        StencilBegin()
        draw.RoundedBox(self.iTrackR, x, self.iTrackY, iFill, self.iTrackH, color_white)
        StencilApply()
        HGrad(x, self.iTrackY, iFill, self.iTrackH, th.cc, th.cc2)
        StencilEnd()
    end

    -- Pied : "Prochain gain" + compte à rebours (texte refait 1 fois / s)
    local iSec = math.ceil(fRemain)
    if iSec ~= self.iCdSec then
        self.iCdSec = iSec
        self.sCd = FormatDuration(iSec)
    end
    draw.SimpleText("Prochain gain", tF.name, x, self.iFootCY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.sCd, tF.name, w - x, self.iFootCY, th.cc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- "+X" qui monte et s'efface (1.5 s)
    if self.fGainStart then
        local t = (fNow - self.fGainStart) / 1.5
        if t >= 1 then
            self.fGainStart = nil
        else
            local fA = (t < 0.15) and (t / 0.15) or (1 - (t - 0.15) / 0.85)
            local e = t * t * (3 - 2 * t)
            local y = self.iGainY + self.iGainFrom + (self.iGainTo - self.iGainFrom) * e
            local xG = w - self.iGainR
            draw.SimpleText(self.sGain, tF.gain, xG + self.iShadow, y + self.iShadow, SUI.Alpha(C.Black, 130 * fA), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText(self.sGain, tF.gain, xG, y, SUI.Alpha(th.cc, 255 * fA), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
end

vgui.Register("SunsetAFK.Card", CARD, "DPanel")

-- ============================================================================
-- CRÉATION / FERMETURE
-- ============================================================================

function sunsetAFK.ui.createBodyLua(moneyRemaining, sunRemaining)

    if IsValid(sunsetAFK.ui.body) then sunsetAFK.ui.body:Remove() end

    local R = SUI.R
    local W, H = ScrW(), ScrH()
    local t = sunsetAFK.ui.BuildPayload(moneyRemaining, sunRemaining)

    -- Valeurs du payload, avec les mêmes replis que le JS
    local iMoneyPerGen = JsOr(t.moneyPerGen, 0)
    local iSunPerGen = JsOr(t.sunPerGen, 0)
    local iSunShown = JsOr(t.sunPerGen, 1)
    local fMoneyPeriod = JsOr(t.moneySeconds, 60)
    local fSunPeriod = JsOr(t.sunSeconds, 600)
    local iSunMinutes = math.Round(fSunPeriod / 60)
    local sWelcome = Latin(t.welcome)
    local sMotivation = Latin(t.motivation)
    local sNightHint = Latin(JsOr(t.nightHint, "Appuie sur n'importe quelle touche pour quitter le mode nuit."))

    -- Polices (résolues une fois)
    local tF = {
        brand      = SUI.Font("Bold", 1.15),
        brandSub   = SUI.Font("SemiBold", 0.78),
        quit       = SUI.Font("Bold", 0.9),
        hero       = SUI.Font("Bold", 3.4),
        heroSub    = SUI.Font("SemiBold", 0.95),
        small      = SUI.Font("Bold", 0.8),      -- pastille "En AFK depuis", gras du pied
        foot       = SUI.Font("SemiBold", 0.8),
        name       = SUI.Font("Bold", 0.72),     -- nom de carte, pied de carte
        rate       = SUI.Font("Bold", 0.68),
        val        = SUI.Font("Bold", 2.5),
        sub        = SUI.Font("SemiBold", 0.78),
        gain       = SUI.Font("Bold", 1.05),
        nightTitle = SUI.Font("Bold", 1.25),
        nightSub   = SUI.Font("SemiBold", 0.85),
    }

    local tState = {
        bSound = true,
        fOpenAt = RealTime(),
    }

    local function Snd(sKey)
        if not tState.bSound then return end
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end

    -- ------------------------------------------------------------------------
    -- Cadre plein écran opaque : fond, lueur, étoiles (ou noir en mode nuit)
    -- ------------------------------------------------------------------------
    local frame = vgui.Create("EditablePanel")
    frame:SetSize(W, H)
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame.bSunsetLua = true
    frame.bNight = false

    local tStars = {}
    local fPx = math.max(1, H / 1080)
    for i = 1, 26 do
        tStars[i] = {
            x = math.floor(math.random() * W),
            y = math.floor(math.random() * H * 0.55),
            s = math.max(1, math.Round((1 + math.random() * 2.2) * fPx)),
            fSpeed = (math.pi * 2) / (2.2 + math.random() * 3),
            fPhase = math.random() * 3,
        }
    end
    local iGlowH = math.Round(H * 0.42)

    function frame:Paint(w, h)
        if self.bNight then
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, h)
            return
        end

        surface.SetDrawColor(cBg)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(mOpaqueBottom)
        surface.SetDrawColor(cGlowSun)
        surface.DrawTexturedRect(0, h - iGlowH, w, iGlowH)

        -- Étoiles : opacité .12 <-> .65 (keyframes "tw")
        local fNow = RealTime()
        for i = 1, #tStars do
            local st = tStars[i]
            local f = 0.5 - 0.5 * math.cos((fNow + st.fPhase) * st.fSpeed)
            surface.SetDrawColor(255, 255, 255, 31 + 135 * f)
            surface.DrawRect(st.x, st.y, st.s, st.s)
        end
    end

    -- Contenu (masqué en mode nuit), fondu d'entrée comme #stage
    local vStage = frame:Add("DPanel")
    vStage:SetPos(0, 0)
    vStage:SetSize(W, H)
    vStage:SetAlpha(0)
    vStage:AlphaTo(255, 0.45, 0.05)

    -- Mode nuit : écran noir, n'importe quelle touche ou clic pour sortir
    local vNight = frame:Add("DPanel")
    vNight:SetPos(0, 0)
    vNight:SetSize(W, H)
    vNight:SetVisible(false)
    vNight:SetCursor("hand")

    local iKeyLast = KEY_LAST or 106
    local tKeyPrev = {}

    local function ExitNight()
        if not frame.bNight then return end
        frame.bNight = false
        vNight:SetVisible(false)
        vStage:SetVisible(true)
    end

    local function EnterNight()
        if frame.bNight then return end
        frame.bNight = true
        vStage:SetVisible(false)
        vNight.fStart = RealTime()
        vNight.iLeft = nil
        vNight.bQuiet = false
        vNight:SetVisible(true)
        -- état des touches à l'entrée : seule une NOUVELLE pression fait sortir
        for i = 1, iKeyLast do tKeyPrev[i] = input.IsKeyDown(i) end
        frame.fNextKeyScan = 0
    end

    -- Touche : événement VGUI si le cadre a le focus, sinon lecture brute du
    -- clavier 20 fois par seconde (marche quel que soit le focus)
    function frame:OnKeyCodePressed()
        if self.bNight then ExitNight() end
    end

    function frame:Think()
        if not self.bNight then return end
        local fNow = RealTime()
        if fNow < self.fNextKeyScan then return end
        self.fNextKeyScan = fNow + 0.05
        for i = 1, iKeyLast do
            local bDown = input.IsKeyDown(i)
            if bDown and not tKeyPrev[i] then
                ExitNight()
                return
            end
            tKeyPrev[i] = bDown
        end
    end

    function vNight:OnMousePressed()
        ExitNight()
    end

    local iNightGap = R(0.45)
    function vNight:Paint(w, h)
        if self.bQuiet then return end
        -- "Ce message disparaît dans : 30s" puis plus rien
        local iLeft = 30 - math.floor(RealTime() - self.fStart)
        if iLeft <= 0 then
            self.bQuiet = true
            return
        end
        if iLeft ~= self.iLeft then
            self.iLeft = iLeft
            self.sCd = "Ce message disparaît dans : " .. iLeft .. "s"
        end
        draw.SimpleText(sNightHint, tF.nightTitle, w / 2, h / 2 - iNightGap / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(self.sCd, tF.nightSub, w / 2, h / 2 + iNightGap / 2, cNightSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- ------------------------------------------------------------------------
    -- Barre du haut : logo, titre, son, mode nuit, quitter
    -- ------------------------------------------------------------------------
    local iTopPadX = R(2.2)
    local iTopCY = R(1.5) + R(1.55)
    local iTopH = R(1.5) * 2 + R(3.1)

    -- Logo serveur (SF4.Config.LogoImgur), "cover" dans 9.5 x 3rem ; tuile
    -- soleil si pas de logo ou s'il n'est pas arrivé au bout de 1.5 s
    local sLogo = (isstring(t.logo) and t.logo ~= "") and t.logo or nil
    local iLogoW, iLogoH = R(9.5), R(3)
    local iTile, iTileR, iTileGlyph = R(3.1), R(0.95), R(1.6)
    local fLogoFallbackAt = RealTime() + 1.5
    local mLogo
    if sLogo then
        mLogo = SUI.WebMaterial(sLogo, function(m) mLogo = m end)
    end
    local iBrandTextX = iTopPadX + (sLogo and iLogoW or iTile) + R(0.95)
    local iBrandOffT, iBrandOffB = R(0.14), R(0.08)

    local iBtnS = R(2.8)
    local iBtnY = iTopCY - math.Round(iBtnS / 2)
    local iTopGap = R(0.9)

    local vQuit = vStage:Add("SunsetAFK.Button")
    vQuit.iRadius = R(0.8)
    vQuit:SetColors(cQuitBg, C.Red, cQuitLine, C.Red, C.Red, C.White)
    vQuit:SetContent("logout", R(1), "Quitter la zone AFK", tF.quit, R(0.6))
    vQuit:SetSize(vQuit:GetContentWide(R(1.35)), iBtnS)
    vQuit:SetPos(W - iTopPadX - vQuit:GetWide(), iBtnY)
    function vQuit:OnHover() Snd("hover") end
    function vQuit:DoClick()
        Snd("click")
        RunConsoleCommand("sunsetAFK_returnFromAFK")
    end

    local vNightBtn = vStage:Add("SunsetAFK.Button")
    vNightBtn.iRadius = R(0.8)
    vNightBtn:SetColors(cBtnBg, cBtnBgH, cBtnLine, cBtnLineH, C.Muted, C.White)
    vNightBtn:SetContent("moon", R(1.15))
    vNightBtn:SetSize(iBtnS, iBtnS)
    vNightBtn:SetPos(vQuit:GetX() - iTopGap - iBtnS, iBtnY)
    function vNightBtn:DoClick()
        Snd("click")
        EnterNight()
    end

    local vSound = vStage:Add("SunsetAFK.Button")
    vSound.iRadius = R(0.8)
    vSound:SetSize(iBtnS, iBtnS)
    vSound:SetPos(vNightBtn:GetX() - iTopGap - iBtnS, iBtnY)

    -- Son coupé : icône et liseré rouges (même au survol, comme .iconBtn.off)
    local function RefreshSound()
        if tState.bSound then
            vSound:SetContent("soundon", R(1.15))
            vSound:SetColors(cBtnBg, cBtnBgH, cBtnLine, cBtnLineH, C.Muted, C.White)
        else
            vSound:SetContent("soundoff", R(1.15))
            vSound:SetColors(cBtnBg, cBtnBgH, cOffLine, cOffLine, C.Red, C.Red)
        end
    end
    RefreshSound()

    function vSound:DoClick()
        tState.bSound = not tState.bSound
        RefreshSound()
        Snd("click")
    end

    -- ------------------------------------------------------------------------
    -- Zone centrale : titre, motivation, "En AFK depuis", cartes
    -- ------------------------------------------------------------------------

    -- "ZONE AFK" : lettres espacées (.14em), dégradé orange -> corail par lettre
    local tHero = BuildSpaced("ZONE AFK", tF.hero, R(3.4 * 0.14))
    for i, tL in ipairs(tHero) do
        local f = (#tHero > 1) and ((i - 1) / (#tHero - 1)) or 0
        tL[3] = SUI.LerpColor(f, C.Acc1, C.Acc2, Color(0, 0, 0))
    end
    local iHeroH = draw.GetFontHeight(tF.hero)
    local iHeroX = math.Round((W - tHero.iWide) / 2)

    local tMotiv = SUI.Wrap(sMotivation, tF.heroSub, W - R(4))
    local iMotivStep = R(0.95 * 1.4)

    -- Pastille "En AFK depuis HH:MM:SS"
    local sElapsedLabel = "En AFK depuis "
    local iPillPadX, iPillGap, iClock = R(1.05), R(0.55), R(0.95)
    local iPillH = R(0.5) * 2 + R(1.12)
    local iPillR = math.floor(iPillH / 2)
    local iLabelW = SUI.TextSize(sElapsedLabel, tF.small)

    -- Pied de page : "Tu gagnes <b>500 €</b> par minute et <b>1 Suncoin</b> ..."
    local tFoot = {
        { "Tu gagnes ", tF.foot, C.Muted2 },
        { FormatSpaced(iMoneyPerGen) .. " €", tF.small, C.Acc1 },
        { " par minute et ", tF.foot, C.Muted2 },
        { FormatSpaced(iSunShown) .. " Suncoin", tF.small, C.Acc1 },
        { " toutes les " .. iSunMinutes .. " minutes tant que tu restes ici.", tF.foot, C.Muted2 },
    }
    local iFootW = 0
    for _, tSeg in ipairs(tFoot) do
        tSeg[4] = SUI.TextSize(tSeg[1], tSeg[2])
        iFootW = iFootW + tSeg[4]
    end
    local iFootH = R(1.5) + R(0.8 * 1.4) + R(1.8)
    local iFootCY = H - R(1.8) - math.Round(R(0.8 * 1.4) / 2)
    local iFootX = math.Round((W - iFootW) / 2)

    -- Cartes
    local fNow = RealTime()
    local vMoney = vStage:Add("SunsetAFK.Card")
    vMoney:Setup({
        tTheme = tThemes.money,
        sIcon = "wallet",
        sName = "Argent",
        sRate = FormatSpaced(iMoneyPerGen) .. " € / min",
        tF = tF,
        fPeriod = fMoneyPeriod,
        fDeadline = fNow + JsOr(t.moneyRemaining, t.moneySeconds, 60),
        fnFormat = function(n) return FormatSpaced(n) .. " €" end,
    })

    local vSun = vStage:Add("SunsetAFK.Card")
    vSun:Setup({
        tTheme = tThemes.sun,
        sIcon = "star",
        sName = "Suncoins",
        sRate = FormatSpaced(iSunShown) .. " Suncoin / " .. iSunMinutes .. " min",
        tF = tF,
        fPeriod = fSunPeriod,
        fDeadline = fNow + JsOr(t.sunRemaining, t.sunSeconds, 600),
        fnFormat = function(n) return FormatSpaced(n) end,
    })

    -- Centrage vertical du bloc titre + cartes entre la barre et le pied
    local iCardGap = R(1.6)
    local iCardH = vMoney:GetTall()
    local iHeroBlockH = iHeroH + R(0.5) + #tMotiv * iMotivStep + R(1) + iPillH
    local iContentH = iHeroBlockH + R(2.2) + iCardH
    local iMidH = H - iFootH - iTopH
    local iHeroY = iTopH + math.max(0, math.Round((iMidH - iContentH) / 2))
    local iMotivY = iHeroY + iHeroH + R(0.5)
    local iPillY = iMotivY + #tMotiv * iMotivStep + R(1)
    local iPillCY = iPillY + math.Round(iPillH / 2)
    local iCardsY = iPillY + iPillH + R(2.2)

    local iCardsX = math.Round((W - vMoney:GetWide() * 2 - iCardGap) / 2)
    vMoney:SetPos(iCardsX, iCardsY)
    vSun:SetPos(iCardsX + vMoney:GetWide() + iCardGap, iCardsY)

    function vStage:Paint(w, h)
        local fT = RealTime()

        -- Logo serveur ou tuile soleil
        if mLogo then
            SUI.DrawMaterialCover(mLogo, iTopPadX, iTopCY - iLogoH / 2, iLogoW, iLogoH)
        elseif not sLogo or fT > fLogoFallbackAt then
            AccentBox(iTileR, iTopPadX, iTopCY - iTile / 2, iTile, iTile)
            SUI.DrawIconC("sun", iTopPadX + iTile / 2, iTopCY, iTileGlyph, C.White)
        end
        draw.SimpleText("Zone AFK", tF.brand, iBrandTextX, iTopCY + iBrandOffT, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sWelcome, tF.brandSub, iBrandTextX, iTopCY + iBrandOffB, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Titre + motivation
        DrawSpaced(tHero, iHeroX, iHeroY, nil, TEXT_ALIGN_TOP)
        for i = 1, #tMotiv do
            draw.SimpleText(tMotiv[i], tF.heroSub, w / 2, iMotivY + (i - 0.5) * iMotivStep, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- "En AFK depuis" : texte et largeur refaits une fois par seconde
        local iSec = math.ceil(fT - tState.fOpenAt)
        if iSec ~= self.iElapsedSec then
            self.iElapsedSec = iSec
            self.sElapsed = FormatDuration(iSec)
            self.iPillW = iPillPadX * 2 + iClock + iPillGap + iLabelW + SUI.TextSize(self.sElapsed, tF.small)
            self.iPillX = math.Round((w - self.iPillW) / 2)
        end
        SUI.BoxStroke(iPillR, self.iPillX, iPillY, self.iPillW, iPillH, cPillBg, cBtnLine)
        local x = self.iPillX + iPillPadX
        SUI.DrawIcon("clock", x, iPillCY - iClock / 2, iClock, C.Acc1)
        x = x + iClock + iPillGap
        draw.SimpleText(sElapsedLabel, tF.small, x, iPillCY, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self.sElapsed, tF.small, x + iLabelW, iPillCY, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Pied de page
        local xF = iFootX
        for i = 1, #tFoot do
            local tSeg = tFoot[i]
            draw.SimpleText(tSeg[1], tSeg[2], xF, iFootCY, tSeg[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            xF = xF + tSeg[4]
        end
    end

    -- ------------------------------------------------------------------------
    -- API conservée pour clientside/network.lua (événements de génération)
    -- ------------------------------------------------------------------------
    frame.moneyFrame = {
        onGeneration = function()
            if not IsValid(vMoney) then return end
            vMoney:OnGain(iMoneyPerGen, "+" .. FormatSpaced(iMoneyPerGen) .. " €")
            Snd("money")
        end
    }
    frame.sunCoinFrame = {
        onGeneration = function()
            if not IsValid(vSun) then return end
            vSun:OnGain(iSunPerGen, "+" .. FormatSpaced(iSunPerGen) .. " Suncoin" .. (iSunPerGen > 1 and "s" or ""))
            Snd("sun")
        end
    }

    sunsetAFK.ui.body = frame
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(frame) end
    return frame

end

-- Fermeture douce : fondu puis suppression (appelée par sunsetAFK.ui.closeBody)
function sunsetAFK.ui.closeBodyLua(frame)

    if not IsValid(frame) or frame.bClosing then return end
    frame.bClosing = true

    frame:SetMouseInputEnabled(false)
    frame:SetKeyboardInputEnabled(false)
    frame:AlphaTo(0, 0.22, 0, function()
        if IsValid(frame) then frame:Remove() end
    end)

    -- Filet de sécurité si l'animation ne tourne pas
    timer.Simple(0.35, function()
        if IsValid(frame) then frame:Remove() end
    end)

end

-- Écran AFK Lua opaque et plein écran : le monde derrière n'est jamais vu,
-- on ne le rend pas (gros gain GPU/CPU sur une session AFK de plusieurs heures).
-- Seulement une fois le fondu d'ouverture terminé (alpha 255).
hook.Add("RenderScene", "SunsetAFK:LuaSkipWorld", function()
    local frame = sunsetAFK and sunsetAFK.ui and sunsetAFK.ui.body
    if IsValid(frame) and frame.bSunsetLua and frame:IsVisible() and frame:GetAlpha() >= 255 then
        return true
    end
end)

