-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/clientside/ui/currencyframe_lua.lua
--[[
    ConfirmMenu - sunset_afk_v2 (version Lua pure, clients 32 bits)

    Même popup que currencyFrame.lua (DHTML), dessinée en VGUI + surface avec
    le kit SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua). En 32 bits,
    chaque DHTML lance un Chromium qui fait déborder la mémoire du jeu.

    Routage : sunsetAFK:GenerateConfirmMenu bascule ici quand
    SunsetUI.UseLua() est vrai (même signature, mêmes callbacks).

    Raccourcis : Entrée = Oui, Échap / clic sur le fond / X = Non.
    Une seule réponse par popup ; une nouvelle popup remplace l'ancienne sans
    appeler ses callbacks (comme la version HTML).

    Définit aussi le bouton "SunsetAFK.Button", réutilisé par body_lua.lua.
]]

local sunsetAFK = sunsetAFK
local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas

-- Couleurs du CSS pré-mélangées sur le fond de la carte (opaques)
local cDim     = Color(6, 8, 18, 200)     -- radial rgba(10,13,28,.62) -> rgba(4,6,14,.9)
local cYesBg   = Color(21, 49, 60)        -- rgba(46,230,168,.14)
local cYesLine = Color(29, 104, 92)       -- rgba(46,230,168,.4)
local cYesTxtH = Color(6, 40, 28)         -- #06281c (texte sur vert plein)
local cNoBg    = Color(46, 29, 50)        -- rgba(255,93,108,.12)
local cNoLine  = Color(112, 49, 68)       -- rgba(255,93,108,.4)

-- ============================================================================
-- STENCIL SANS FONCTION ANONYME (rien d'alloué par image)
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

-- ============================================================================
-- BOUTON "SunsetAFK.Button" : fond / liseré / texte qui glissent vers les
-- couleurs de survol, icône seule ou icône + texte centrés.
-- (aussi utilisé par l'écran AFK : body_lua.lua)
-- ============================================================================

local BUTTON = {}

function BUTTON:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.fHover = 0
    self.iRadius = 6
    self.iIcon = 16
    self.iGap = 0
    self.iTextW = 0
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
end

-- Couleurs repos -> survol : fond, liseré, texte (et icône)
function BUTTON:SetColors(cBg, cBgH, cLine, cLineH, cTxt, cTxtH)
    self.cBg, self.cBgH = cBg, cBgH
    self.cLine, self.cLineH = cLine, cLineH
    self.cTxt, self.cTxtH = cTxt, cTxtH
end

-- Contenu : icône seule (sLabel nil) ou icône + texte
function BUTTON:SetContent(sIcon, iIcon, sLabel, sFont, iGap)
    self.sIcon, self.iIcon = sIcon, iIcon
    self.sLabel, self.sFont = sLabel, sFont
    self.iGap = iGap or 0
    self.iTextW = (sLabel and sFont) and SUI.TextSize(sLabel, sFont) or 0
end

-- Largeur idéale avec iPadX de chaque côté
function BUTTON:GetContentWide(iPadX)
    local iW = self.iIcon + self.iTextW
    if self.sLabel then iW = iW + self.iGap end
    return iW + (iPadX or 0) * 2
end

function BUTTON:OnCursorEntered()
    if self.OnHover then self:OnHover() end
end

function BUTTON:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local f = self.fHover

    SUI.BoxStroke(self.iRadius, 0, 0, w, h,
        SUI.LerpColor(f, self.cBg, self.cBgH, self.cTmpBg),
        SUI.LerpColor(f, self.cLine, self.cLineH, self.cTmpLine))
    local cTxt = SUI.LerpColor(f, self.cTxt, self.cTxtH, self.cTmpTxt)

    local iIcon = self.iIcon
    local y = math.Round((h - iIcon) / 2)
    if not self.sLabel then
        SUI.DrawIcon(self.sIcon, math.Round((w - iIcon) / 2), y, iIcon, cTxt)
        return true
    end

    local x = math.Round((w - iIcon - self.iGap - self.iTextW) / 2)
    SUI.DrawIcon(self.sIcon, x, y, iIcon, cTxt)
    draw.SimpleText(self.sLabel, self.sFont, x + iIcon + self.iGap, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return true
end

vgui.Register("SunsetAFK.Button", BUTTON, "DButton")

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function sunsetAFK:GenerateConfirmMenuLua(sTitle, sDesc, fcYes, fcNo)

    -- Une nouvelle popup remplace l'ancienne (sans réponse, comme en HTML)
    if IsValid(self.vConfirmMenu) then
        self.vConfirmMenu:Remove()
    end

    sTitle = tostring(sTitle or "Êtes-vous sûr ?")
    sDesc = tostring(sDesc or "")

    local R = SUI.R

    -- Polices (résolues une fois, jamais dans un Paint)
    local sFontHead    = SUI.Font("Bold", 1)
    local sFontHeadSub = SUI.Font("SemiBold", 0.72)
    local sFontTitle   = SUI.Font("Bold", 1.12)
    local sFontDesc    = SUI.Font("SemiBold", 0.84)
    local sFontBtn     = SUI.Font("Bold", 0.88)
    local sFontHintB   = SUI.Font("Bold", 0.68)
    local sFontHint    = SUI.Font("SemiBold", 0.68)

    -- Mise en page (rem du CSS d'origine)
    local iW = math.min(R(30), ScrW() - R(1))
    local iPadX = R(1.5)
    local iTextW = iW - iPadX * 2

    local iHeadPadX = R(1.2)
    local iTile = R(2.6)
    local iHeadH = R(1.05) * 2 + iTile
    local iHeadMid = math.Round(iHeadH / 2)
    local iHeadTextX = iHeadPadX + iTile + R(0.8)
    local iCloseS = R(2.2)

    -- Titre / description : "white-space:pre-line" (retours à la ligne + césure)
    local tTitle = SUI.Wrap(sTitle, sFontTitle, iTextW)
    local tDesc = (sDesc ~= "") and SUI.Wrap(sDesc, sFontDesc, iTextW) or {}
    local iTitleStep = R(1.12 * 1.4)
    local iDescStep = R(0.84 * 1.55)

    local iTitleY = iHeadH + 1 + R(1.35)
    local iDescY = iTitleY + #tTitle * iTitleStep + R(0.55)
    local iBodyEnd = (#tDesc > 0) and (iDescY + #tDesc * iDescStep) or (iTitleY + #tTitle * iTitleStep)
    iBodyEnd = iBodyEnd + R(1.15)

    local iBtnY = iBodyEnd
    local iBtnH = R(2.8)
    local iBtnGap = R(0.8)
    local iBtnW = math.floor((iTextW - iBtnGap) / 2)

    local iHintCY = iBtnY + iBtnH + R(1.4) + math.Round(R(0.68 * 1.4) / 2)
    local iH = iHintCY + math.Round(R(0.68 * 1.4) / 2) + R(1.1)

    -- Indice clavier : "<b>Entrée</b> pour confirmer - <b>Échap</b> pour annuler"
    local tHint = {
        { "Entrée", sFontHintB, C.Muted },
        { " pour confirmer - ", sFontHint, C.Muted2 },
        { "Échap", sFontHintB, C.Muted },
        { " pour annuler", sFontHint, C.Muted2 },
    }
    local iHintW = 0
    for _, t in ipairs(tHint) do
        t[4] = SUI.TextSize(t[1], t[2])
        iHintW = iHintW + t[4]
    end

    -- Menu plein écran assombri (Échap / clic dehors = SUI.Menu:Close)
    local vMenu, vWin = SUI.CreateMenu({ w = 30, h = 20, cDim = cDim })
    vMenu.bSunsetLua = true
    vWin:SetSize(iW, math.min(iH, ScrH() - R(1)))
    vWin:Center()

    -- Réponse unique : Oui / Non (Échap, fond, X et Non passent tous par ici)
    local bAnswered = false
    local function Answer(bYes)
        if bAnswered then return end
        bAnswered = true

        SUI.Sound("click")
        if IsValid(vMenu) then vMenu:Close() end

        local fcCallback = bYes and fcYes or fcNo
        if isfunction(fcCallback) then
            local bOk, sError = pcall(fcCallback)
            if not bOk then print("[SunsetAFK] Confirm callback error:", sError) end
        end
    end

    -- Toute fermeture qui n'est pas un "Oui" vaut "Non"
    function vMenu:OnClose()
        Answer(false)
    end

    -- Petite entrée en glissant vers le haut + Entrée = Oui
    local iY0 = vWin:GetY()
    local iSlide = R(0.6)
    local fSlide = 1
    vWin:SetY(iY0 + iSlide)
    vMenu.bEnterArmed = false

    function vMenu:OnThink()
        if fSlide > 0 then
            fSlide = SUI.Approach(fSlide, 0, 12)
            if IsValid(vWin) then vWin:SetY(iY0 + math.Round(iSlide * fSlide)) end
        end

        -- État brut du clavier : marche quel que soit le focus. On attend que la
        -- touche soit relâchée (la popup peut s'ouvrir sur l'Entrée du chat).
        if input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER) then
            if self.bEnterArmed and not self.bClosing and SUI.tOpen[#SUI.tOpen] == self and not gui.IsGameUIVisible() then
                self.bEnterArmed = false
                Answer(true)
            end
        else
            self.bEnterArmed = true
        end
    end

    function vWin:Paint(w, h)
        PaintWindow(self.iRadius, w, h)

        -- En-tête : tuile dégradée + lune, titres, séparateur
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, iHeadH, w - 2, 1)

        local iTileY = iHeadMid - iTile / 2
        AccentBox(R(0.75), iHeadPadX, iTileY, iTile, iTile)
        SUI.DrawIconC("moon", iHeadPadX + iTile / 2, iHeadMid, R(1.3), C.White)

        draw.SimpleText("Zone AFK", sFontHead, iHeadTextX, iHeadMid + R(0.12), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("Menu de confirmation", sFontHeadSub, iHeadTextX, iHeadMid + R(0.06), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Titre + description centrés
        local cx = w / 2
        for i = 1, #tTitle do
            draw.SimpleText(tTitle[i], sFontTitle, cx, iTitleY + (i - 0.5) * iTitleStep, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        for i = 1, #tDesc do
            draw.SimpleText(tDesc[i], sFontDesc, cx, iDescY + (i - 0.5) * iDescStep, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Indice clavier
        local x = math.Round((w - iHintW) / 2)
        for i = 1, #tHint do
            local t = tHint[i]
            draw.SimpleText(t[1], t[2], x, iHintCY, t[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + t[4]
        end
    end

    -- Bouton X (= Non)
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetRadius(R(0.6))
    vClose:SetClickSound(false) -- le son est joué par Answer
    vClose:SetSize(iCloseS, iCloseS)
    vClose:SetPos(iW - iHeadPadX - iCloseS, math.Round((iHeadH - iCloseS) / 2))
    function vClose:DoClick() Answer(false) end

    -- Oui (vert) / Non (rouge) : fond teinté, plein au survol
    local vYes = vWin:Add("SunsetAFK.Button")
    vYes:SetPos(iPadX, iBtnY)
    vYes:SetSize(iBtnW, iBtnH)
    vYes.iRadius = R(0.8)
    vYes:SetColors(cYesBg, C.Green, cYesLine, C.Green, C.Green, cYesTxtH)
    vYes:SetContent("check", R(1), "Oui, je suis sûr", sFontBtn, R(0.55))
    function vYes:OnHover() SUI.Sound("hover") end
    function vYes:DoClick() Answer(true) end

    local vNo = vWin:Add("SunsetAFK.Button")
    vNo:SetPos(iPadX + iTextW - iBtnW, iBtnY)
    vNo:SetSize(iBtnW, iBtnH)
    vNo.iRadius = R(0.8)
    vNo:SetColors(cNoBg, C.Red, cNoLine, C.Red, C.Red, C.White)
    vNo:SetContent("x", R(1), "Non, j'annule", sFontBtn, R(0.55))
    function vNo:OnHover() SUI.Sound("hover") end
    function vNo:DoClick() Answer(false) end

    self.vConfirmMenu = vMenu
    return vMenu

end

