-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/client/cl_interface_lua.lua
--[[
    Sunset - Menu Échap (version Lua pure, clients 32 bits)

    Même menu que cl_interface.lua (DHTML), dessiné en VGUI + surface avec le
    kit SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua) : en 32 bits,
    chaque DHTML lance un Chromium qui fait déborder la mémoire du jeu.

    Routage : SEchap:Create() bascule ici quand SunsetUI.UseLua() est vrai.
    Données : SEchap.BuildPayload() (le même payload que le HTML). Actions :
    mêmes callbacks de la config (pcall), même net "SEchap:SuggestPlayer".

    Le menu est un SUI.Menu (inscrit dans SunsetUI.tOpen) : Échap le ferme
    via SunsetUI.CloseTop() (cf. SEchap:Activate dans cl_functions.lua).

    Simplifications : pas de lueurs radiales dans la fenêtre, anneau de
    l'avatar en dégradé tournant (au lieu du conic-gradient), accroche AFK en
    texte + flèche droite (au lieu de la police pixel et de la flèche courbe).
]]

SEchap = SEchap or {}

local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas

-- Fond moyen de la fenêtre : les rgba() du CSS y sont pré-mélangées (opaques)
local function Blend(r, g, b, a)
    return Color(math.Round(18 + (r - 18) * a), math.Round(21 + (g - 21) * a), math.Round(44 + (b - 44) * a))
end

local cDim        = Color(6, 8, 18, 200)          -- radial rgba(10,13,28,.62) -> rgba(4,6,14,.9)
local cActBg      = Blend(255, 255, 255, 0.035)   -- --card
local cActBgH     = Blend(255, 255, 255, 0.07)    -- --card2
local cActLine    = Blend(255, 255, 255, 0.08)    -- --stroke
local cActLineH   = Blend(255, 255, 255, 0.16)    -- --stroke2
local cBlurple    = Color(88, 101, 242)           -- --blurple
local cGold       = Color(255, 194, 75)           -- --gold
local cGreen      = Color(46, 230, 168)           -- --green
local cGoldLine   = Blend(255, 194, 75, 0.5)
local cGoldSoft   = Blend(255, 194, 75, 0.16)
local cGreenLine  = Blend(46, 230, 168, 0.5)
local cGreenSoft  = Blend(46, 230, 168, 0.16)
local cMainSoft   = Blend(255, 122, 72, 0.14)
local cDiscordIco = Color(113, 124, 244)          -- rgba(255,255,255,.15) sur #5865f2
local cAfkInner   = Color(17, 20, 43)             -- #11142b
local cAfkIco     = Color(46, 39, 48)             -- rgba(255,177,85,.12) sur #11142b
local cTagGoldA   = Color(255, 211, 75)           -- #ffd34b
local cTagGoldB   = Color(255, 157, 43)           -- #ff9d2b
local cTagGoldTxt = Color(58, 35, 0)              -- #3a2300
local cTagGreen   = Color(30, 66, 74)             -- rgba(46,230,168,.18) sur le bouton
local cMoneyBg    = Blend(46, 230, 168, 0.1)
local cMoneyLine  = Blend(46, 230, 168, 0.25)
local cSlot       = Color(12, 15, 32)             -- #0c0f20
local cDotRing    = Color(14, 17, 38)
local cCallout    = Color(255, 215, 106)          -- #ffd76a
local cCalloutSh1 = Color(107, 61, 0)             -- #6b3d00
local cCalloutSh2 = Color(185, 116, 26)           -- #b9741a
local cArrow      = Color(255, 208, 85)           -- #ffd055

-- Contour arc-en-ciel animé du bouton ZONE AFK (le dernier = le premier)
local tRainbow = {
    Color(255, 77, 109), Color(255, 177, 85), Color(46, 230, 168), Color(88, 101, 242), Color(255, 77, 109),
}

-- Icône + étiquette par type de bouton (KINDMETA du JS)
local tKinds = {
    discord = { sIcon = "msg" },
    web     = { sIcon = "crown", sTag = "WEB" },
    ingame  = { sIcon = "cart",  sTag = "F1" },
    afk     = { sIcon = "moon" },
    main    = { sIcon = "home" },
    default = { sIcon = "zap" },
}

-- ============================================================================
-- HELPERS DE DESSIN (aucune allocation par image)
-- ============================================================================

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

-- Fond de fenêtre (liseré + dégradé vertical), équivalent de SUI.DrawWindow
local function PaintWindow(r, w, h)
    draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
    StencilBegin()
    draw.RoundedBox(math.max(r - 1, 0), 1, 1, w - 2, h - 2, color_white)
    StencilApply()
    surface.SetDrawColor(C.WinBot)
    surface.DrawRect(1, 1, w - 2, h - 2)
    surface.SetMaterial(mOpaqueTop)
    surface.SetDrawColor(C.WinTop)
    surface.DrawTexturedRect(1, 1, w - 2, h - 2)
    StencilEnd()
end

-- Anneau de l'avatar (conic-gradient tournant du CSS) : dégradé linéaire
-- orange -> corail -> rose qui tourne, découpé en disque par le stencil
local function DrawRing(cx, cy, iRadius, fAngle)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    StencilBegin()
    SUI.Disc(cx, cy, iRadius, color_white)
    StencilApply()
    local iSize = iRadius * 2
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(cx - iRadius, cy - iRadius, iSize, iSize)
    local iRot = math.ceil(iSize * 1.42)
    surface.SetMaterial(mOpaqueLeft)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRectRotated(cx, cy, iRot, iRot, fAngle)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRectRotated(cx, cy, iRot, iRot, fAngle)
    StencilEnd()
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

local function DrawSpaced(t, x, y, cColor, iAlignY)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, cColor, TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
    end
end

-- ============================================================================
-- ACTIONS (mêmes codes que le pont JS -> Lua du HTML)
-- ============================================================================

-- gmod.ButtonAction : callback du bouton de la config, protégé
local function ButtonAction(iIndex)
    local tButton = SEchap.Config.Buttons[math.Round(tonumber(iIndex) or 0)]
    if not tButton or not isfunction(tButton.fcCallback) then return end

    local bOk, sError = pcall(tButton.fcCallback)
    if not bOk then
        print("[SEchap] Button error:", sError)
    end
end

-- gmod.Suggest : envoi de la suggestion au serveur
local function SendSuggest(sText)
    if not isstring(sText) or #sText < (SEchap.Config.MinChars or 10) then return end
    if #sText > 500 then sText = sText:sub(1, 500) end

    net.Start("SEchap:SuggestPlayer")
        net.WriteString(sText)
    net.SendToServer()
end

-- ============================================================================
-- BOUTON DE RACCOURCI ("SEchap.LuaAct")
-- ============================================================================

local ACT = {}

function ACT:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.fHover = 0
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
    self.cTmpTile = Color(0, 0, 0)
    self.cTmpIco = Color(0, 0, 0)
end

-- tBtn = entrée du payload { i, text, kind }
function ACT:Setup(tBtn, tF)
    local R = SUI.R
    self.tBtn = tBtn
    self.sKind = tKinds[tBtn.kind] and tBtn.kind or "default"
    self.tMeta = tKinds[self.sKind]
    self.bHero = self.sKind == "afk"     -- ZONE AFK : pleine largeur, centré
    self.sLabel = tostring(tBtn.text or "")
    self.sFont = self.bHero and tF.hero or tF.act
    self.sFontTag = tF.tag

    self.iLift = math.max(2, R(0.1))     -- translateY(-2px) au survol
    self.iRadius = R(0.85)
    self.iPadX = R(0.85)
    self.iTile = self.bHero and R(2.5) or R(2.15)
    self.iTileR = self.bHero and R(0.7) or R(0.6)
    self.iGlyph = self.bHero and R(1.3) or R(1.1)
    self.iGap = self.bHero and R(0.85) or R(0.7)
    self.iLabelW = SUI.TextSize(self.sLabel, self.sFont)

    if self.tMeta.sTag then
        local tw, th = SUI.TextSize(self.tMeta.sTag, tF.tag)
        self.iTagW = tw + R(0.45) * 2
        self.iTagH = th + R(0.18) * 2
        self.iTagR = R(0.4)
    end
end

function ACT:PerformLayout(w, h)
    -- texte tronqué une seule fois (largeur fixe)
    if self.bHero then
        self.sShown = self.sLabel
        return
    end
    local iMax = w - self.iPadX * 2 - self.iTile - self.iGap
    if self.iTagW then iMax = iMax - self.iTagW - self.iGap end
    self.sShown = SUI.Ellipsis(self.sLabel, self.sFont, iMax)
end

function ACT:OnCursorEntered()
    SUI.Sound("hover")
end

-- Contour dégradé qui défile (background-size:300%, 2 cycles en 5 s)
function ACT:PaintRainbow(r, y, w, h)
    StencilBegin()
    draw.RoundedBox(r, 0, y, w, h, color_white)
    StencilApply()
    local fSeg = w * 0.75
    local fPeriod = fSeg * 4
    local x = -((RealTime() * w * 1.2) % fPeriod)
    local i = 1
    while x < w do
        if x + fSeg > 0 then
            surface.SetDrawColor(tRainbow[i])
            surface.DrawRect(x, y, fSeg + 1, h)
            surface.SetMaterial(mOpaqueRight)
            surface.SetDrawColor(tRainbow[i + 1])
            surface.DrawTexturedRect(x, y, fSeg + 1, h)
        end
        x = x + fSeg
        i = (i % 4) + 1
    end
    StencilEnd()
end

function ACT:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local f = self.fHover
    local k = self.sKind
    local r = self.iRadius
    local y = math.Round(self.iLift * (1 - f))
    local bh = h - self.iLift

    -- Fond, liseré et couleurs du contenu selon le type
    local cTxt, cTile, cIco
    if k == "afk" then
        self:PaintRainbow(r, y, w, bh)
        draw.RoundedBox(math.max(r - 1, 0), 1, y + 1, w - 2, bh - 2, cAfkInner)
        cTxt, cTile, cIco = C.Txt, cAfkIco, C.Acc1
    else
        local cBgTo, cLineTo = cActBgH, cActLineH
        if k == "discord" then
            cBgTo, cLineTo = cBlurple, cBlurple
        elseif k == "web" then
            cLineTo = cGoldLine
        elseif k == "ingame" then
            cLineTo = cGreenLine
        end
        SUI.BoxStroke(r, 0, y, w, bh, SUI.LerpColor(f, cActBg, cBgTo, self.cTmpBg), SUI.LerpColor(f, cActLine, cLineTo, self.cTmpLine))

        if k == "discord" then
            cTxt = SUI.LerpColor(f, C.Muted, C.White, self.cTmpTxt)
            cTile = SUI.LerpColor(f, cActBgH, cDiscordIco, self.cTmpTile)
            cIco = SUI.LerpColor(f, cBlurple, C.White, self.cTmpIco)
        else
            cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
            if k == "web" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cGoldSoft, self.cTmpTile), cGold
            elseif k == "ingame" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cGreenSoft, self.cTmpTile), cGreen
            elseif k == "main" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cMainSoft, self.cTmpTile), SUI.LerpColor(f, C.Muted, C.Acc1, self.cTmpIco)
            else
                cTile, cIco = cActBgH, cTxt
            end
        end
    end

    -- Tuile icône + texte
    local iTile = self.iTile
    local cy = y + bh / 2
    local x = self.bHero and math.Round((w - iTile - self.iGap - self.iLabelW) / 2) or self.iPadX
    draw.RoundedBox(self.iTileR, x, cy - iTile / 2, iTile, iTile, cTile)
    SUI.DrawIconC(self.tMeta.sIcon, x + iTile / 2, cy, self.iGlyph, cIco)
    draw.SimpleText(self.sShown or self.sLabel, self.sFont, x + iTile + self.iGap, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Étiquette F1 / WEB à droite
    if self.iTagW then
        local tx = w - self.iPadX - self.iTagW
        local ty = math.Round(cy - self.iTagH / 2)
        if k == "web" then
            StencilBegin()
            draw.RoundedBox(self.iTagR, tx, ty, self.iTagW, self.iTagH, color_white)
            StencilApply()
            HGrad(tx, ty, self.iTagW, self.iTagH, cTagGoldA, cTagGoldB)
            StencilEnd()
            draw.SimpleText(self.tMeta.sTag, self.sFontTag, tx + self.iTagW / 2, cy, cTagGoldTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(self.iTagR, tx, ty, self.iTagW, self.iTagH, cTagGreen)
            draw.SimpleText(self.tMeta.sTag, self.sFontTag, tx + self.iTagW / 2, cy, cGreen, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    return true
end

vgui.Register("SEchap.LuaAct", ACT, "DButton")

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function SEchap:CreateLua()

    local R = SUI.R
    local tData = self.BuildPayload()
    local tPlayer = tData.player or {}
    local iMin = tonumber(tData.minChars) or 10

    -- Polices (résolues une fois, jamais dans un Paint)
    local tF = {
        head    = SUI.Font("Bold", 1.2),
        headSub = SUI.Font("Medium", 0.78),
        name    = SUI.Font("Bold", 1.1),
        steam   = SUI.Font("SemiBold", 0.72),
        money   = SUI.Font("Bold", 0.95),
        sep     = SUI.Font("Bold", 0.62),      -- "RACCOURCIS", étiquettes F1 / WEB
        act     = SUI.Font("Bold", 0.86),
        hero    = SUI.Font("Bold", 1.05),
        count   = SUI.Font("Bold", 0.66),
        send    = SUI.Font("Bold", 0.85),
        callout = SUI.Font("Bold", 0.78),
    }
    tF.tag = tF.sep

    -- ------------------------------------------------------------------------
    -- Mise en page (rem du CSS d'origine)
    -- ------------------------------------------------------------------------
    local iW = math.min(R(44), ScrW() - R(1))
    local iPadX = R(1.3)
    local iInnerW = iW - iPadX * 2

    -- En-tête : logo 9.5 x 3rem (ou tuile soleil 3rem), titres, bouton X
    local iHeadH = R(1.2) * 2 + R(3)
    local iHeadMid = math.Round(iHeadH / 2)
    local sLogo = (isstring(tData.logo) and tData.logo ~= "") and tData.logo or nil
    local iLogoW, iLogoH = R(9.5), R(3)
    local iTile, iTileR, iTileGlyph = R(3), R(0.85), R(1.6)
    local iHeadTextX = iPadX + (sLogo and iLogoW or iTile) + R(0.9)
    local iCloseS = R(2.4)
    local iCloseX = iW - iPadX - iCloseS
    local iHeadOffT, iHeadOffB = R(0.18), R(0.1)

    local sHeadSub = (isstring(tPlayer.name) and tPlayer.name ~= "") and ("Bienvenue, " .. tPlayer.name) or "Accès rapide"
    sHeadSub = SUI.Ellipsis(sHeadSub, tF.headSub, iCloseX - R(0.9) - iHeadTextX)

    -- Profil : avatar 4.4rem dans son anneau, nom / SteamID, argent
    local iProfY = iHeadH + 1
    local iProfH = R(1.1) * 2 + R(4.4)
    local iProfCY = iProfY + math.Round(iProfH / 2)
    local iRing = R(4.4)
    local iRingCX = iPadX + math.Round(iRing / 2)
    local iSlot = iRing - R(0.22) * 2
    local iSlotX, iSlotY = iRingCX - math.Round(iSlot / 2), iProfCY - math.Round(iSlot / 2)
    local iDotX, iDotY = iSlotX + iSlot * 0.84, iSlotY + iSlot * 0.84
    local iDotR, iDotR2 = R(0.36), R(0.23)
    local iInfoX = iPadX + iRing + R(1)
    local iNameOff, iSteamOff = R(0.15), R(0.22)

    local sMoney = tostring(tPlayer.money or "$0")
    local iMoneyIco = R(1)
    local iMoneyPad = R(1)
    local iMoneyH = R(0.55) * 2 + R(0.95 * 1.26)
    local iMoneyR = math.floor(iMoneyH / 2)
    local iMoneyW = iMoneyPad * 2 + iMoneyIco + R(0.5) + SUI.TextSize(sMoney, tF.money)
    local iMoneyX = iW - iPadX - iMoneyW
    local iMoneyY = iProfCY - math.Round(iMoneyH / 2)
    local iMoneyTX = iMoneyX + iMoneyPad + iMoneyIco + R(0.5)

    local iInfoMaxW = iMoneyX - R(1) - iInfoX
    local sName = SUI.Ellipsis(tostring(tPlayer.name or ""), tF.name, iInfoMaxW)
    local sSteam = SUI.Ellipsis(tostring(tPlayer.steamid or ""), tF.steam, iInfoMaxW)

    -- Séparateur "RACCOURCIS" (majuscules espacées .16em)
    local iSepY = iProfY + iProfH
    local iSepH = R(0.62 * 1.26)
    local iSepX = R(1.4)
    local tSep = BuildSpaced(SUI.Upper("Raccourcis"), tF.sep, R(0.62 * 0.16))
    local iActsY = iSepY + iSepH + R(0.6)

    -- Grille : un bouton "afk" prend toute une rangée (grid-column:1/-1),
    -- les autres remplissent 2 colonnes dans l'ordre de la config
    local iGap = R(0.7)
    local iColW = math.floor((iInnerW - iGap) / 2)
    local iRowH = R(0.78) * 2 + R(2.15)
    local iHeroH = R(1.05) * 2 + R(2.5)
    local tPlace = {}
    local iCol, iY = 0, 0
    for _, tBtn in ipairs(tData.buttons or {}) do
        if tBtn.kind == "afk" then
            if iCol ~= 0 then
                iY = iY + iRowH + iGap
                iCol = 0
            end
            tPlace[#tPlace + 1] = { tBtn, 0, iY, iInnerW, iHeroH }
            iY = iY + iHeroH + R(0.15) + iGap
        else
            local iX = (iCol == 0) and 0 or (iColW + iGap)
            local iCW = (iCol == 0) and iColW or (iInnerW - iColW - iGap)
            tPlace[#tPlace + 1] = { tBtn, iX, iY, iCW, iRowH }
            iCol = iCol + 1
            if iCol == 2 then
                iCol = 0
                iY = iY + iRowH + iGap
            end
        end
    end
    if iCol ~= 0 then iY = iY + iRowH + iGap end
    local iActsH = math.max(0, iY - iGap)

    -- Suggestion : tuile ampoule, champ + compteur, bouton Envoyer
    local iCompY = iActsY + iActsH + R(0.3) + R(1.1)
    local iCompH = R(2.6)
    local iCompTile, iCompTileR, iCompGlyph = R(2.6), R(0.7), R(1.2)
    local iSendPad, iSendIco, iSendGap = R(1.2), R(0.95), R(0.5)
    local iSendW = iSendPad * 2 + iSendIco + iSendGap + SUI.TextSize("Envoyer", tF.send)
    local iSendR = R(0.75)
    local iEntryX = iPadX + iCompTile + R(0.8)
    local iEntryW = iW - iPadX - iSendW - R(0.8) - iEntryX

    local iWinH = iCompY + iCompH + R(1.3)

    -- ------------------------------------------------------------------------
    -- Menu plein écran assombri + fenêtre centrée
    -- ------------------------------------------------------------------------
    local vMenu, vWin = SUI.CreateMenu({ w = 44, h = 30, cDim = cDim })
    vMenu.bSunsetLua = true
    vWin.iRadius = R(1.3)
    vWin:SetSize(iW, math.min(iWinH, ScrH() - R(1)))
    vWin:Center()

    -- Entrée en glissant vers le haut (popIn du CSS, sans mise à l'échelle)
    local iY0 = vWin:GetY()
    local iSlide = R(0.8)
    local fSlide = 1
    local fOpenAt = RealTime()
    vWin:SetY(iY0 + iSlide)

    function vMenu:OnThink()
        if fSlide > 0 then
            fSlide = SUI.Approach(fSlide, 0, 11)
            if IsValid(vWin) then vWin:SetY(iY0 + math.Round(iSlide * fSlide)) end
        end
    end

    -- Logo serveur ; tuile soleil si absent ou pas arrivé au bout de 1.5 s
    local fLogoFallbackAt = RealTime() + 1.5
    local mLogo
    if sLogo then
        mLogo = SUI.WebMaterial(sLogo, function(m) mLogo = m end)
    end

    function vWin:Paint(w, h)
        PaintWindow(self.iRadius, w, h)

        -- En-tête
        if mLogo then
            SUI.DrawMaterialCover(mLogo, iPadX, iHeadMid - iLogoH / 2, iLogoW, iLogoH)
        elseif not sLogo or RealTime() > fLogoFallbackAt then
            AccentBox(iTileR, iPadX, iHeadMid - iTile / 2, iTile, iTile)
            SUI.DrawIconC("sun", iPadX + iTile / 2, iHeadMid, iTileGlyph, C.White)
        end
        draw.SimpleText("Menu Échap", tF.head, iHeadTextX, iHeadMid + iHeadOffT, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sHeadSub, tF.headSub, iHeadTextX, iHeadMid + iHeadOffB, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, iHeadH, w - 2, 1)

        -- Profil : anneau qui tourne (6 s / tour), fond de l'avatar, infos
        DrawRing(iRingCX, iProfCY, iRing / 2, (RealTime() * 60) % 360)
        SUI.Disc(iRingCX, iProfCY, iSlot / 2, cSlot)
        draw.SimpleText(sName, tF.name, iInfoX, iProfCY + iNameOff, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sSteam, tF.steam, iInfoX, iProfCY + iSteamOff, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        SUI.BoxStroke(iMoneyR, iMoneyX, iMoneyY, iMoneyW, iMoneyH, cMoneyBg, cMoneyLine)
        SUI.DrawIcon("wallet", iMoneyX + iMoneyPad, iProfCY - iMoneyIco / 2, iMoneyIco, cGreen)
        draw.SimpleText(sMoney, tF.money, iMoneyTX, iProfCY, cGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Séparateur
        DrawSpaced(tSep, iSepX, iSepY + iSepH / 2, C.Muted2, TEXT_ALIGN_CENTER)

        -- Tuile ampoule de la suggestion
        AccentBox(iCompTileR, iPadX, iCompY, iCompTile, iCompTile)
        SUI.DrawIconC("bulb", iPadX + iCompTile / 2, iCompY + iCompTile / 2, iCompGlyph, C.White)
    end

    -- Point "en ligne" par-dessus l'avatar
    function vWin:PaintOver(w, h)
        SUI.Disc(iDotX, iDotY, iDotR, cDotRing)
        SUI.Disc(iDotX, iDotY, iDotR2, cGreen)
    end

    -- Bouton X
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetRadius(R(0.65))
    vClose:SetSize(iCloseS, iCloseS)
    vClose:SetPos(iCloseX, iHeadMid - math.Round(iCloseS / 2))
    function vClose:DoClick() SEchap:Close() end

    -- Avatar Steam rond (dans l'anneau)
    local vAvatar = vWin:Add("Sunset:CercleAvatar")
    vAvatar:SetPos(iSlotX, iSlotY)
    vAvatar:SetSize(iSlot, iSlot)
    vAvatar:SetMouseInputEnabled(false)
    vAvatar:SetPlayer(LocalPlayer(), 184)

    -- ------------------------------------------------------------------------
    -- Raccourcis
    -- ------------------------------------------------------------------------
    local tHero
    for _, tP in ipairs(tPlace) do
        local tBtn = tP[1]
        local vAct = vWin:Add("SEchap.LuaAct")
        vAct:Setup(tBtn, tF)
        -- la marge du haut laisse la place au décalage de survol (-2px)
        vAct:SetPos(iPadX + tP[2], iActsY + tP[3] - vAct.iLift)
        vAct:SetSize(tP[4], tP[5] + vAct.iLift)
        function vAct:DoClick()
            SUI.Sound("click")
            ButtonAction(tBtn.i)
        end
        if vAct.bHero and not tHero then
            tHero = { y = iActsY + tP[3], h = tP[5] }
        end
    end

    -- ------------------------------------------------------------------------
    -- Suggestion
    -- ------------------------------------------------------------------------
    local vEntry = vWin:Add("SUI.Entry")
    vEntry:SetPos(iEntryX, iCompY)
    vEntry:SetSize(iEntryW, iCompH)
    vEntry:SetFontSize(0.88)
    vEntry:SetPlaceholder("Une idée pour améliorer le serveur ?")
    local iCountW = SUI.TextSize("000 / " .. iMin, tF.count)
    vEntry:DockPadding(vEntry.iPadX, 0, vEntry.iPadX + iCountW + R(0.6), 0)
    vEntry.sCount = "0 / " .. iMin
    vEntry.bOk = false

    -- Compteur "n / MinChars" (vert une fois le minimum atteint)
    function vEntry:PaintOver(w, h)
        draw.SimpleText(self.sCount, tF.count, w - self.iPadX, h / 2, self.bOk and cGreen or C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local vSend = vWin:Add("DButton")
    vSend:SetText("")
    vSend:SetCursor("hand")
    vSend:SetPos(iW - iPadX - iSendW, iCompY)
    vSend:SetSize(iSendW, iCompH)
    vSend.fHover = 0
    vSend.bOn = false

    -- Gris tant que le minimum n'est pas atteint, dégradé ensuite (toujours
    -- cliquable : le clic trop tôt affiche le rappel, comme en HTML)
    function vSend:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, (self.bOn and self:IsHovered()) and 1 or 0, 14)
        local cTxt
        if self.bOn then
            AccentBox(iSendR, 0, 0, w, h)
            if self.fHover > 0 then draw.RoundedBox(iSendR, 0, 0, w, h, SUI.Alpha(C.White, 28 * self.fHover)) end
            cTxt = C.White
        else
            draw.RoundedBox(iSendR, 0, 0, w, h, cActBgH)
            cTxt = C.Muted2
        end
        SUI.DrawIcon("send", iSendPad, math.Round((h - iSendIco) / 2), iSendIco, cTxt)
        draw.SimpleText("Envoyer", tF.send, iSendPad + iSendIco + iSendGap, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end

    local function Refresh()
        local sTxt = string.Trim(vEntry:GetValue())
        local iLen = utf8.len(sTxt) or #sTxt
        vEntry.bOk = iLen >= iMin
        vEntry.sCount = iLen .. " / " .. iMin
        vSend.bOn = vEntry.bOk
    end

    local function DoSend()
        local sTxt = string.Trim(vEntry:GetValue())
        if (utf8.len(sTxt) or #sTxt) < iMin then
            SUI.Toast(vWin, "Votre suggestion doit contenir au moins " .. iMin .. " caractères.", 1.8)
            return
        end
        SendSuggest(sTxt)
        vEntry:SetValue("")
        Refresh()
        SUI.Toast(vWin, "Suggestion envoyée, merci !", 1.8)
    end

    function vEntry:OnChange() Refresh() end
    function vEntry:OnEnter()
        DoSend()
        if IsValid(self) then self:RequestFocus() end
    end
    function vSend:DoClick()
        SUI.Sound("click")
        DoSend()
    end

    -- ------------------------------------------------------------------------
    -- Accroche "Argent et Suncoins à gagner gratuitement !" à droite du menu,
    -- flèche pointée sur ZONE AFK, va-et-vient horizontal (coNudge 1.15 s)
    -- ------------------------------------------------------------------------
    if tHero then
        local tLines = { "Argent et Suncoins", "à gagner", "gratuitement !" }
        local iLineStep = R(0.78 * 1.6)
        local iTextW = 0
        for _, s in ipairs(tLines) do iTextW = math.max(iTextW, SUI.TextSize(s, tF.callout)) end

        local iArrow = R(3.2)
        local iNudge = R(0.7)
        local iSh = math.max(1, R(0.1))
        local iArrowX = vWin:GetX() + iW + R(0.3)                -- position de repos
        local iArrowCY = iY0 + tHero.y + math.Round(tHero.h / 2)
        local iTextCX = iArrowX + R(2.6) + math.Round(iTextW / 2)
        local iTextY = iArrowCY - R(1.1) - #tLines * iLineStep

        local iPanX = iArrowX - iNudge - R(0.2)
        local iPanY = iTextY - R(0.2)
        local iPanW = iTextCX + math.ceil(iTextW / 2) + R(0.4) - iPanX
        local iPanH = iArrowCY + math.ceil(iArrow / 2) + R(0.2) - iPanY

        -- seulement s'il y a la place à droite du menu
        if iPanX + iPanW <= ScrW() then
            local vCallout = vMenu:Add("DPanel")
            vCallout:SetPos(iPanX, iPanY)
            vCallout:SetSize(iPanW, iPanH)
            vCallout:SetMouseInputEnabled(false)

            -- coordonnées locales au panel
            local iAX, iACY = iArrowX - iPanX, iArrowCY - iPanY
            local iTCX, iTY = iTextCX - iPanX, iTextY - iPanY

            function vCallout:Paint(w, h)
                local fT = RealTime() - fOpenAt
                local fA = math.Clamp((fT - 0.4) / 0.5, 0, 1)
                if fA <= 0 then return end

                local dx = -iNudge * (0.5 - 0.5 * math.cos(fT / 1.15 * math.pi * 2))
                local cMain = SUI.Alpha(cCallout, 255 * fA)
                local cSh1 = SUI.Alpha(cCalloutSh1, 255 * fA)
                local cSh2 = SUI.Alpha(cCalloutSh2, 255 * fA)
                for i = 1, #tLines do
                    local ly = iTY + (i - 1) * iLineStep
                    local lx = iTCX + dx
                    draw.SimpleText(tLines[i], tF.callout, lx, ly + iSh * 2, cSh1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(tLines[i], tF.callout, lx + iSh, ly + iSh, cSh2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(tLines[i], tF.callout, lx, ly, cMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                end
                SUI.DrawIcon("arrowl", iAX + dx, iACY - iArrow / 2, iArrow, SUI.Alpha(cArrow, 255 * fA))
            end
        end
    end

    Refresh()

    return vMenu

end

