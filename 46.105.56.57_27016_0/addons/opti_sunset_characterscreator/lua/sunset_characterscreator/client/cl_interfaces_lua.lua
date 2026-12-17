-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/sunset_characterscreator/client/cl_interfaces_lua.lua
--[[
    Sunset Characters Creator - Interfaces Client (version Lua, clients 32 bits)

    Même menu que la version DHTML (cl_interfaces.lua), rendu en VGUI avec le
    kit SunsetUI (opti_lib_sunsetlibrary). Choisie par SCC:OpenMainMenu quand
    SunsetUI.UseLua() : client 32 bits (le navigateur Chromium du DHTML n'y
    trouve plus de mémoire et fait crasher le jeu), ou "sunset_ui_lua 1".

    Tout ce qui compte est partagé avec la version HTML (cl_interfaces.lua) :
      - SCC.BuildPayload        données des slots (utilisé / libre / VIP)
      - SCC.CheckIdentity       validation prénom + nom (mêmes messages)
      - SCC.QueueNetAction      file d'envoi (2.1 s entre deux actions) ; elle
                                appelle vMenu:SCCBusy / vMenu:SCCToast à la
                                place des fonctions JS du même nom
      - SCC.CreateModelOverlay  aperçus 3D (DModelPanel)
    Fermeture : net "SCC:OpenMenu" action 2 (cl_network.lua) -> vMenu:SCCClose()
    puis fondu + Remove, comme la version HTML.

    Le joueur ne peut PAS fermer ce menu (ni X, ni Échap, ni clic à côté) :
    il se ferme sur ordre du serveur, ou il est rouvert (sans animation)
    après chaque création / renommage / suppression.
]]

SCC = SCC or {}

local SUI = SunsetUI
local C = SUI and SUI.Col

-- Polices : 6 combinaisons (poids, rem) + celle des boutons du kit (Bold 0.9).
-- Peu de combinaisons = atlas de glyphes qui ne grossit pas (32 bits).
local tFontDefs = {
    title = { "Bold", 1.1 },        -- titres : slots, identité, popups, nom du serveur
    sub   = { "Bold", 0.85 },       -- sous-titre du header, pseudo Steam (= toasts du kit)
    small = { "Bold", 0.7 },        -- compteur de personnages, libellé du modèle
    tag   = { "Bold", 0.64 },       -- "SLOT n", libellés en capitales, compteurs, badge VIP
    text  = { "SemiBold", 0.85 },   -- texte courant (= champs de saisie du kit)
    hint  = { "Medium", 0.76 },     -- aides, pied de page, sous-titres des popups
}
local F = {}

local function ResolveFonts()
    for sKey, t in pairs(tFontDefs) do F[sKey] = SUI.Font(t[1], t[2]) end
end

local function R(n) return SUI.R(n) end

-- Couleurs propres au menu (créées une seule fois, pré-mélangées si opaques)
local cAreaLine = Color(47, 50, 70)             -- rgba(255,255,255,.10) sur la carte du slot
local cPvLine   = Color(255, 255, 255, 31)      -- rgba(255,255,255,.12) (aperçu du popup)
local cGlow     = Color(255, 122, 72, 38)       -- lueur orange au pied des aperçus 3D
local cHeadBg   = Color(255, 255, 255, 4)       -- rgba(255,255,255,.015)
local cLockLine = Color(69, 59, 52)             -- rgba(255,194,75,.22) sur la fenêtre
local cLockBg   = Color(42, 40, 52)             -- rgba(255,194,75,.08) sur la carte
local cLockRing = Color(93, 77, 58)             -- rgba(255,194,75,.30) sur la carte
local cVipA     = Color(255, 211, 75)           -- #ffd34b
local cVipB     = Color(255, 157, 43)           -- #ff9d2b
local cVipMid   = Color(255, 184, 59)
local cVipTxt   = Color(58, 35, 0)              -- #3a2300
local cAvatarBg = Color(12, 16, 36)             -- #0c1024
local cTileBg   = Color(31, 35, 64)             -- rgba(255,255,255,.045) sur le popup
local cTileBgH  = Color(40, 44, 71)             -- rgba(255,255,255,.08)
local cRedA     = Color(255, 93, 108)           -- #ff5d6c
local cRedB     = Color(255, 46, 99)            -- #ff2e63
local cRedMid   = Color(255, 70, 104)
local cToastErr = Color(136, 57, 77)            -- rgba(255,93,108,.5) sur le fond du toast
local cFootIco  = Color(255, 177, 85, 204)      -- --acc1, opacité .8

-- Logo distant lent ou en échec : les ouvertures suivantes affichent tout de
-- suite le repli (tuile soleil + nom du serveur) au lieu d'attendre
local bLogoSlow = false

-- ============================================
-- HELPERS
-- ============================================

-- Coupe une chaîne à iMax OCTETS sans casser un caractère UTF-8
local function CutBytes(s, iMax)
    if #s <= iMax then return s end
    local i = iMax
    while i > 0 do
        local iByte = s:byte(i + 1)
        if not iByte or iByte < 128 or iByte >= 192 then break end
        i = i - 1
    end
    return s:sub(1, i)
end

-- Contrôles de longueur du JS (checkNames), comptés en OCTETS comme
-- CheckIdentity et le serveur (#). Mêmes messages que la version HTML.
local function CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
    if #sFirst < 3 then return "Vous devez avoir un minimum de 3 caractères dans votre prénom" end
    if #sFirst > iMaxFirst then return ("Vous ne devez pas dépasser la limite de %i caractères dans votre prénom"):format(iMaxFirst) end
    if #sLast < 4 then return "Vous devez avoir un minimum de 4 caractères dans votre nom de famille" end
    if #sLast > iMaxLast then return ("Vous ne devez pas dépasser la limite de %i caractères dans votre nom"):format(iMaxLast) end
end

-- Texte multi-couleur découpé en lignes (mot par mot). Calculé une fois à la
-- création : renvoie { { mot, x, ligne, couleur }, ... } et le nombre de lignes
local function RichWrap(tSegments, sFont, iMaxW)
    surface.SetFont(sFont)
    local iSpace = surface.GetTextSize(" ")
    local tItems, iLine, x = {}, 1, 0
    for _, tSeg in ipairs(tSegments) do
        for sWord in string.gmatch(tSeg[1], "%S+") do
            local iW = surface.GetTextSize(sWord)
            if x > 0 and x + iSpace + iW > iMaxW then
                iLine = iLine + 1
                x = 0
            end
            if x > 0 then x = x + iSpace end
            tItems[#tItems + 1] = { sWord, x, iLine, tSeg[2] }
            x = x + iW
        end
    end
    return tItems, iLine
end

-- Angle de caméra figé une fois pour toutes : sinon DModelPanel le recalcule
-- (Vector + Angle alloués) à chaque frame
local function FixLookAng(vModel)
    if not IsValid(vModel) then return end
    vModel:SetLookAng((vModel:GetLookAt() - vModel:GetCamPos()):Angle())
end

-- Rotation lente sans allouer d'Angle par frame (remplace celle de
-- CreateModelOverlay, même vitesse)
local function SetSpin(vModel)
    if not IsValid(vModel) then return end
    vModel.aSpin = Angle(0, 0, 0)
    function vModel:LayoutEntity(eEnt)
        self.aSpin.y = RealTime() * 20 % 360
        eEnt:SetAngles(self.aSpin)
    end
end

-- Aperçu 3D en pied (slots + grand aperçu de la création) : même cadrage que
-- la version HTML (ShowSlotModel / ShowPreview)
local function CreateBodyModel(vParent, sModel)
    local vModel = SCC.CreateModelOverlay(vParent, sModel, 1, 1, vParent:GetWide() - 2, vParent:GetTall() - 2, Vector(0, 0, 38), 15, true)
    SetSpin(vModel)
    FixLookAng(vModel)
    return vModel
end

-- ---------------------------------------------------------------------------
-- Dessins sous stencil SANS closure par frame (SUI.Gradient / SUI.Accent /
-- SUI.Outline en créent deux à chaque appel) : les fonctions de masque et de
-- rendu sont créées une seule fois et lisent leurs paramètres ici.
-- ---------------------------------------------------------------------------
local mR, mX, mY, mW, mH = 0, 0, 0, 0, 0                -- masque
local gX, gY, gW, gH, gC, gCL, gCR = 0, 0, 0, 0, nil, nil, nil -- rendu

local function MaskRounded() draw.RoundedBox(mR, mX, mY, mW, mH, color_white) end
local function MaskRoundedInner() draw.RoundedBox(math.max(mR - 1, 0), mX + 1, mY + 1, mW - 2, mH - 2, color_white) end
local function MaskDisc() SUI.Disc(mX, mY, mR, color_white) end

-- Dégradé horizontal : gC au milieu, gCL à gauche, gCR à droite
-- (GradL = opaque à gauche, GradR = opaque à droite)
local function RenderGrad()
    surface.SetDrawColor(gC)
    surface.DrawRect(gX, gY, gW, gH)
    surface.SetMaterial(SUI.Mat.GradL)
    surface.SetDrawColor(gCL)
    surface.DrawTexturedRect(gX, gY, gW, gH)
    surface.SetMaterial(SUI.Mat.GradR)
    surface.SetDrawColor(gCR)
    surface.DrawTexturedRect(gX, gY, gW, gH)
end

-- Lueur qui monte du bas (remplace le radial-gradient du CSS)
-- GradD = opaque en bas -> transparent en haut
local function RenderGlow()
    surface.SetMaterial(SUI.Mat.GradD)
    surface.SetDrawColor(gC)
    surface.DrawTexturedRect(gX, gY, gW, gH)
end

local function RenderRing() draw.RoundedBox(mR, mX, mY, mW, mH, gC) end

-- Boîte arrondie en dégradé horizontal
local function DrawGradBox(r, x, y, w, h, cMid, cLeft, cRight)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    mR, mX, mY, mW, mH = r, x, y, w, h
    gX, gY, gW, gH, gC, gCL, gCR = x, y, w, h, cMid, cLeft, cRight
    Sunset:DrawStencilMask(MaskRounded, RenderGrad)
end

-- Boîte arrondie en dégradé d'accent du CSS (--grad : orange -> corail -> rose)
local function DrawAccentBox(r, x, y, w, h)
    DrawGradBox(r, x, y, w, h, C.Acc2, C.Acc1, C.Acc3)
end

-- Disque en dégradé d'accent (bouton +, anneau de l'avatar, pastille)
local function DrawAccentDisc(cx, cy, iRadius, iAlpha)
    iAlpha = iAlpha or 255
    mX, mY, mR = cx, cy, iRadius
    gX, gY, gW, gH = cx - iRadius, cy - iRadius, iRadius * 2, iRadius * 2
    gC, gCL, gCR = SUI.Alpha(C.Acc2, iAlpha), SUI.Alpha(C.Acc1, iAlpha), SUI.Alpha(C.Acc3, iAlpha)
    Sunset:DrawStencilMask(MaskDisc, RenderGrad)
end

-- Lueur orange au pied d'une zone arrondie
local function DrawBottomGlow(r, x, y, w, h, c)
    mR, mX, mY, mW, mH = r, x, y, w, h
    gX, gY, gW, gH, gC = x, y + math.Round(h * 0.35), w, h - math.Round(h * 0.35), c
    Sunset:DrawStencilMask(MaskRounded, RenderGlow)
end

-- Liseré 1px seul, sur fond translucide (anneau via stencil inversé)
local function DrawOutline(r, x, y, w, h, c)
    mR, mX, mY, mW, mH, gC = r, x, y, w, h, c
    Sunset:DrawStencilMask(MaskRoundedInner, RenderRing, true)
end

-- ---------------------------------------------------------------------------
-- Widgets locaux
-- ---------------------------------------------------------------------------

-- Bouton rouge plein (.btn.dangerFull du CSS), absent du kit : on dessine le
-- fond puis on laisse SUI.Button dessiner icône + texte (style inconnu du
-- kit = pas de fond, texte blanc)
local function MakeRedButton(vBtn)
    vBtn:SetStyle("sccred")
    local fnBase = vBtn.Paint
    function vBtn:Paint(w, h)
        local iA = self:IsEnabled() and 255 or 110
        local r = self.iRadius or R(0.7)
        DrawGradBox(r, 0, 0, w, h, SUI.Alpha(cRedMid, iA), SUI.Alpha(cRedA, iA), SUI.Alpha(cRedB, iA))
        local f = self.fHover or 0
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 25 * f)) end
        return fnBase(self, w, h)
    end
end

-- Champ prénom / nom. Longueur max en OCTETS : CheckIdentity et le serveur
-- comptent avec #, un "é" vaut 2. Sans ça, un nom accentué passerait le
-- compteur puis serait refusé à la validation. Compteur "n / max" dans sCount.
local function NameField(vParent, sPlaceholder, iMax, x, y, w, h)
    local vField = vParent:Add("SUI.Entry")
    vField:SetPos(x, y)
    vField:SetSize(w, h)
    vField:SetPlaceholder(sPlaceholder)
    vField:SetMaxLength(iMax) -- borne du kit en caractères (toujours >= octets)
    vField.sCount = "0 / " .. iMax

    vField:SetFilter(function(sChar)
        return #vField:GetValue() + #sChar <= iMax
    end)

    function vField:OnChange(sValue)
        sValue = sValue or ""
        if #sValue > iMax then
            -- collage trop long : coupé à la limite sans casser un caractère
            sValue = CutBytes(sValue, iMax)
            self.vEntry:SetText(sValue)
            self.vEntry:SetCaretPos(utf8.len(sValue) or #sValue)
        end
        self.sCount = #sValue .. " / " .. iMax
    end

    return vField
end

-- Bouton X d'un popup (.iconBtn)
local function CloseButton(vCard, vOv, x, y, iSize)
    local vX = vCard:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetRadius(R(0.6))
    vX:SetPos(x, y)
    vX:SetSize(iSize, iSize)
    function vX:DoClick() vOv:Close() end
    return vX
end

-- ============================================
-- MÉTHODES DU MENU (copiées sur le panel SUI.Menu)
-- ============================================

local LMENU = {}

-- ---- Équivalents Lua des fonctions JS SCCBusy / SCCToast / SCCClose ----

-- Bouton d'action à griser pendant la file d'envoi (body.busy .btn / .plus)
function LMENU:AddBusy(vBtn)
    self.tBusyBtns[vBtn] = true
    if self.bBusy then vBtn:SetEnabled(false) end
    return vBtn
end

function LMENU:UpdateBusy()
    local bBusy = RealTime() < self.fBusyUntil
    if bBusy == self.bBusy then return end
    self.bBusy = bBusy
    for vBtn in pairs(self.tBusyBtns) do
        if IsValid(vBtn) then vBtn:SetEnabled(not bBusy) else self.tBusyBtns[vBtn] = nil end
    end
end

-- Appelé par SUI.Menu:Think
LMENU.OnThink = LMENU.UpdateBusy

-- Anti-spam : grise les boutons d'action pendant iMs millisecondes
function LMENU:SCCBusy(iMs)
    local fMs = tonumber(iMs)
    if not fMs or fMs == 0 then fMs = 500 end
    self.fBusyUntil = RealTime() + math.max(120, fMs) / 1000
    self:UpdateBusy()
end

-- Message bref en bas de la fenêtre (rouge si bErr)
function LMENU:SCCToast(sMsg, bErr)
    if not IsValid(self.vWin) then return end
    SUI.Toast(self.vWin, tostring(sMsg or ""), 2.2, bErr and cToastErr or nil)
end

-- Fermeture demandée par le serveur (cl_network) : rend la souris et le
-- clavier au joueur tout de suite, cl_network fait le fondu puis le Remove
function LMENU:SCCClose()
    if self.bClosing then return end
    self.bClosing = true
    SUI.PopMenu(self)
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    if IsValid(self.vModal) then self.vModal:Remove() end
    -- Les DModelPanel ne suivent pas l'alpha de leur parent : fondu à part
    for _, vModel in pairs(self.tSlotModels) do
        if IsValid(vModel) then vModel:AlphaTo(0, 0.25) end
    end
end

-- ---- Aperçus 3D des slots ----

-- Retirés pendant un popup (comme hideOverlays / placeOverlays du JS) :
-- jusqu'à 18 DModelPanel en même temps, c'est trop pour un client 32 bits
function LMENU:ShowSlotModels(bShow)
    for _, vModel in pairs(self.tSlotModels) do
        if IsValid(vModel) then vModel:Remove() end
    end
    self.tSlotModels = {}
    if not bShow then return end

    for iSlot, vArea in pairs(self.tSlotAreas) do
        local tChar = SCC.tChars and SCC.tChars[iSlot]
        if IsValid(vArea) and tChar and isstring(tChar.sModel) then
            self.tSlotModels[iSlot] = CreateBodyModel(vArea, tChar.sModel)
        end
    end
end

-- ---- Popups ----

-- Un seul popup à la fois, au-dessus de la fenêtre
function LMENU:OpenModal(iW, iH, fnOnClose)
    if IsValid(self.vModal) then self.vModal:Remove() end
    self:ShowSlotModels(false)

    local vMenu = self
    local vCard, vOv = SUI.Modal(self.vWin, iW, iH)
    self.vModal = vOv

    function vOv:OnClose()
        if fnOnClose then fnOnClose() end
        if vMenu.vModal == self then
            vMenu.vModal = nil
            if not vMenu.bClosing then vMenu:ShowSlotModels(true) end
        end
    end

    return vCard, vOv
end

-- ---- Actions (mêmes contrôles et mêmes net que le pont JS -> Lua) ----

function LMENU:SelectChar(iSlot)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(4, 8)
            net.WriteUInt(iSlot, 8)
        net.SendToServer()
    end)
end

function LMENU:DeleteChar(iSlot)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(2, 8)
            net.WriteUInt(iSlot, 8)
        net.SendToServer()
    end)
end

function LMENU:CreateChar(iSlot, sFirstName, sLastName, iModel)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if iSlot < 1 or iSlot > 3 or SCC.tChars[iSlot] then return end

    if iSlot == 3 and not self.bAccessThree then
        return self:SCCToast("Vous devez être VIP pour accéder à cet emplacement de personnage", true)
    end

    local sError = SCC.CheckIdentity(sFirstName, sLastName)
    if sError then return self:SCCToast(sError, true) end

    iModel = math.floor(tonumber(iModel) or 0)
    if not SCC.Config.ModelsAvailable[iModel] then
        return self:SCCToast("Veuillez choisir un modèle", true)
    end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(1, 8)
            net.WriteUInt(iSlot, 8)
            net.WriteString(sFirstName)
            net.WriteString(sLastName)
            net.WriteUInt(iModel, 10)
        net.SendToServer()
    end)
end

function LMENU:RenameChar(iSlot, sFirstName, sLastName)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    local sError = SCC.CheckIdentity(sFirstName, sLastName)
    if sError then return self:SCCToast(sError, true) end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(3, 8)
            net.WriteUInt(iSlot, 8)
            net.WriteString(sFirstName)
            net.WriteString(sLastName)
        net.SendToServer()
    end)
end

-- ============================================
-- POPUP DE CRÉATION
-- ============================================

function LMENU:OpenCreation(iSlot)

    local vMenu = self
    local tData = self.tData
    local iModels = math.max(0, math.floor(tonumber(tData.models) or 0))
    local iMaxFirst, iMaxLast = tData.maxFirst, tData.maxLast

    -- Mise en page (rem du CSS : #crCard 47rem, padding 1.3rem, colonnes 15rem + 1.2rem)
    local iPad, iW = R(1.3), R(47)
    local iLeftW = R(15)
    local iRX = iPad + iLeftW + R(1.2)
    local iRW = iW - iRX - iPad
    local hTitle, hHint, hTag = draw.GetFontHeight(F.title), draw.GetFontHeight(F.hint), draw.GetFontHeight(F.tag)
    local iXBtn = R(2.2)
    local iSubY = iPad + hTitle + R(0.2)
    local iHeadB = iPad + math.max(hTitle + R(0.2) + hHint, iXBtn)
    local iLbl1Y = iHeadB + R(1)
    local iFieldY = iLbl1Y + hTag + R(0.45)
    local iFieldH = R(2.5)
    local iFieldGap = R(0.7)
    local iFieldW = math.floor((iRW - iFieldGap) / 2)
    local iCntY = iFieldY + iFieldH + R(0.25)
    local iLbl2Y = iCntY + hTag + R(0.95)
    local iTilesY = iLbl2Y + hTag + R(0.45)
    local iCols, iTileGap, iTileH = 7, R(0.5), R(3.5)
    local iTileW = math.floor((iRW - iTileGap * (iCols - 1)) / iCols)
    local iRows = math.max(1, math.ceil(iModels / iCols))
    local iCtaY = iTilesY + iRows * iTileH + (iRows - 1) * iTileGap + R(1.1)
    local iCtaH = R(2.8)
    local iNavH = R(1.7)
    local iH = math.max(iCtaY + iCtaH + iPad, iPad + R(18) + R(0.6) + iNavH + iPad)
    local iPvH = iH - iPad * 2 - R(0.6) - iNavH
    local iNavY = iPad + iPvH + R(0.6)

    local tState = { iSel = 0, sPv = "Choisissez un modèle" }
    local tTiles = {}

    -- Fermeture : les aperçus 3D partent tout de suite (HideCreationModels)
    local vCard, vOv = self:OpenModal(iW, iH, function()
        tState.bClosed = true
        if IsValid(tState.vPreview) then tState.vPreview:Remove() end
        for _, vTile in ipairs(tTiles) do
            if IsValid(vTile) and IsValid(vTile.vModel) then vTile.vModel:Remove() end
        end
    end)

    -- ---- Colonne gauche : grand aperçu + navigation ----
    local vPv = vCard:Add("DPanel")
    vPv:SetPos(iPad, iPad)
    vPv:SetSize(iLeftW, iPvH)
    vPv:SetMouseInputEnabled(false)
    local iPvR = R(0.9)
    function vPv:Paint(w, h)
        DrawBottomGlow(iPvR, 0, 0, w, h, cGlow)
        DrawOutline(iPvR, 0, 0, w, h, cPvLine)
    end

    local function SelectModel(iModel)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) or tState.bClosed then return end
        tState.iSel = iModel
        tState.sPv = ("Modèle %i / %i"):format(iModel, iModels)
        if IsValid(tState.vPreview) then tState.vPreview:Remove() end
        tState.vPreview = CreateBodyModel(vPv, sModel)
    end

    local vPrev = vCard:Add("SUI.Button")
    vPrev:SetStyle("flat")
    vPrev:SetIcon("chevl")
    vPrev:SetPos(iPad, iNavY)
    vPrev:SetSize(iNavH, iNavH)
    function vPrev:DoClick()
        if iModels < 1 then return end
        SelectModel(tState.iSel <= 1 and iModels or tState.iSel - 1)
    end

    local vNext = vCard:Add("SUI.Button")
    vNext:SetStyle("flat")
    vNext:SetIcon("chevr")
    vNext:SetPos(iPad + iLeftW - iNavH, iNavY)
    vNext:SetSize(iNavH, iNavH)
    function vNext:DoClick()
        if iModels < 1 then return end
        SelectModel(tState.iSel >= iModels and 1 or tState.iSel + 1)
    end

    -- ---- Colonne droite ----
    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vFirst = NameField(vCard, "Prénom", iMaxFirst, iRX, iFieldY, iFieldW, iFieldH)
    local vLast = NameField(vCard, "Nom de famille", iMaxLast, iRX + iFieldW + iFieldGap, iFieldY, iRW - iFieldW - iFieldGap, iFieldH)

    -- Tuiles des modèles (7 colonnes). Le DModelPanel de chaque tuile est
    -- figé (pas de rotation, LayoutEntity vide) : 14 aperçus restent légers
    local iTileR, iDot, iDotOff = R(0.6), R(0.55), R(0.25)
    for i = 1, iModels do
        local iCol, iRow = (i - 1) % iCols, math.floor((i - 1) / iCols)
        local vTile = vCard:Add("DButton")
        vTile:SetText("")
        vTile:SetCursor("hand")
        vTile:SetPos(iRX + iCol * (iTileW + iTileGap), iTilesY + iRow * (iTileH + iTileGap))
        vTile:SetSize(iTileW, iTileH)
        vTile.fHover = 0
        vTile.cTmpBg = Color(0, 0, 0)
        vTile.cTmpLine = Color(0, 0, 0)

        function vTile:Paint(w, h)
            self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
            local f = self.fHover
            local bSel = tState.iSel == i
            SUI.BoxStroke(iTileR, 0, 0, w, h, SUI.LerpColor(f, cTileBg, cTileBgH, self.cTmpBg),
                bSel and C.Acc2 or SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine), bSel and 2 or 1)
            return true
        end

        -- Pastille de sélection par-dessus le modèle
        function vTile:PaintOver(w, h)
            if tState.iSel == i then
                DrawAccentDisc(w - iDotOff - iDot / 2, iDotOff + iDot / 2, iDot / 2)
            end
        end

        function vTile:DoClick()
            SUI.Sound("click")
            SelectModel(i)
        end

        tTiles[i] = vTile
    end

    -- Aperçus des tuiles posés après le fondu du popup (comme le JS), puis
    -- focus sur le prénom
    timer.Simple(0.15, function()
        if not IsValid(vCard) or tState.bClosed then return end
        for i, vTile in ipairs(tTiles) do
            local sModel = SCC.Config.ModelsAvailable[i]
            if IsValid(vTile) and isstring(sModel) then
                -- Cadré buste/visage (lookat haut, FOV serré), comme ShowTile
                vTile.vModel = SCC.CreateModelOverlay(vTile, sModel, 2, 2, vTile:GetWide() - 4, vTile:GetTall() - 4, Vector(0, 0, 61), 5, false)
                FixLookAng(vTile.vModel)
            end
        end
        if IsValid(vFirst) then vFirst:RequestFocus() end
    end)

    local function Submit()
        if tState.bClosed then return end
        local sFirst = string.Trim(vFirst:GetValue())
        local sLast = string.Trim(vLast:GetValue())
        local sErr = CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
        if sErr then return vMenu:SCCToast(sErr, true) end
        if tState.iSel == 0 then return vMenu:SCCToast("Veuillez choisir un modèle", true) end
        vMenu:CreateChar(iSlot, sFirst, sLast, tState.iSel)
    end
    function vFirst:OnEnter() Submit() end
    function vLast:OnEnter() Submit() end

    -- Deux moitiés comme le CSS, sauf si le texte (Montserrat, plus large que
    -- la police du HTML) ne tient pas : le bouton principal s'élargit
    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vGo:SetStyle("accent")
    vGo:SetIcon("check")
    vGo:SetLabel("Créer le personnage")
    local iGoW = math.min(math.max(vGo:GetContentWide(), iRW - iFieldW - iFieldGap), iRW - iFieldGap - R(6))
    vGo:SetPos(iRX + iRW - iGoW, iCtaY)
    vGo:SetSize(iGoW, iCtaH)
    function vGo:DoClick() Submit() end

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iRX, iCtaY)
    vCancel:SetSize(iRW - iGoW - iFieldGap, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    -- ---- Textes ----
    local sTitle = "Création - emplacement #" .. iSlot
    local sSub = "Définissez l'identité et l'apparence de votre personnage."
    local sLbl1 = SUI.Upper("Identité du personnage")
    local sLbl2 = SUI.Upper("Modèle du personnage")
    local iFirstR, iLastR = iRX + iFieldW, iRX + iRW
    local iPvCX, iNavCY = iPad + iLeftW / 2, iNavY + iNavH / 2

    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iRX, iPad, C.Txt)
        draw.SimpleText(sSub, F.hint, iRX, iSubY, C.Muted)
        draw.SimpleText(sLbl1, F.tag, iRX, iLbl1Y, C.Muted2)
        draw.SimpleText(vFirst.sCount, F.tag, iFirstR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(vLast.sCount, F.tag, iLastR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(sLbl2, F.tag, iRX, iLbl2Y, C.Muted2)
        draw.SimpleText(tState.sPv, F.small, iPvCX, iNavCY, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

end

-- ============================================
-- POPUP DE RENOMMAGE
-- ============================================

function LMENU:OpenRename(iSlot)

    local vMenu = self
    local tData = self.tData
    local tSlot = tData.slots[iSlot] or {}
    local iMaxFirst, iMaxLast = tData.maxFirst, tData.maxLast

    -- Mise en page (#rnCard 30rem)
    local iPad, iW = R(1.3), R(30)
    local iInW = iW - iPad * 2
    local hTitle, hHint, hTag = draw.GetFontHeight(F.title), draw.GetFontHeight(F.hint), draw.GetFontHeight(F.tag)
    local iXBtn = R(2.2)
    local iSubY = iPad + hTitle + R(0.2)
    local iHeadB = iPad + math.max(hTitle + R(0.2) + hHint, iXBtn)
    local iLblY = iHeadB + R(1)
    local iFieldY = iLblY + hTag + R(0.45)
    local iFieldH = R(2.5)
    local iGap = R(0.7)
    local iFieldW = math.floor((iInW - iGap) / 2)
    local iCntY = iFieldY + iFieldH + R(0.25)
    local iCtaY = iCntY + hTag + R(1.1)
    local iCtaH = R(2.8)
    local iH = iCtaY + iCtaH + iPad

    local tState = {}
    local vCard, vOv = self:OpenModal(iW, iH, function() tState.bClosed = true end)

    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vFirst = NameField(vCard, "Prénom", iMaxFirst, iPad, iFieldY, iFieldW, iFieldH)
    local vLast = NameField(vCard, "Nom de famille", iMaxLast, iPad + iFieldW + iGap, iFieldY, iInW - iFieldW - iGap, iFieldH)

    local function Submit()
        if tState.bClosed then return end
        local sFirst = string.Trim(vFirst:GetValue())
        local sLast = string.Trim(vLast:GetValue())
        local sErr = CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
        if sErr then return vMenu:SCCToast(sErr, true) end
        vMenu:RenameChar(iSlot, sFirst, sLast)
    end
    function vFirst:OnEnter() Submit() end
    function vLast:OnEnter() Submit() end

    -- "Valider la nouvelle identité" ne tient pas sur une demi-largeur :
    -- le bouton prend la place dont il a besoin, Annuler le reste
    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vGo:SetStyle("accent")
    vGo:SetIcon("check")
    vGo:SetLabel("Valider la nouvelle identité")
    local iGoW = math.min(math.max(vGo:GetContentWide(), iFieldW), iInW - iGap - R(6))
    vGo:SetPos(iW - iPad - iGoW, iCtaY)
    vGo:SetSize(iGoW, iCtaH)
    function vGo:DoClick() Submit() end

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iPad, iCtaY)
    vCancel:SetSize(iInW - iGoW - iGap, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    timer.Simple(0.15, function()
        if IsValid(vFirst) and not tState.bClosed then vFirst:RequestFocus() end
    end)

    -- ---- Textes ----
    local sTitle = "Renommer - emplacement #" .. iSlot
    local sPrefix = "Identité actuelle : "
    local iPrefixW = SUI.TextSize(sPrefix, F.hint)
    local sName = SUI.Ellipsis(tostring(tSlot.name or ""), F.hint, iInW - iXBtn - R(0.6) - iPrefixW)
    local sLbl = SUI.Upper("Nouvelle identité")
    local iFirstR, iLastR = iPad + iFieldW, iPad + iInW

    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iPad, iPad, C.Txt)
        draw.SimpleText(sPrefix, F.hint, iPad, iSubY, C.Muted)
        draw.SimpleText(sName, F.hint, iPad + iPrefixW, iSubY, C.Txt)
        draw.SimpleText(sLbl, F.tag, iPad, iLblY, C.Muted2)
        draw.SimpleText(vFirst.sCount, F.tag, iFirstR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(vLast.sCount, F.tag, iLastR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
    end

end

-- ============================================
-- CONFIRMATION DE SUPPRESSION
-- ============================================

function LMENU:OpenConfirm(iSlot)

    local vMenu = self
    local tSlot = self.tData.slots[iSlot] or {}

    -- Mise en page (#cfCard 26rem)
    local iPad, iW = R(1.3), R(26)
    local iInW = iW - iPad * 2
    local iXBtn = R(2.2)
    local iHeadB = iPad + math.max(draw.GetFontHeight(F.title), iXBtn)
    local iTxtY = iHeadB + R(0.9)
    local tItems, iLines = RichWrap({
        { "Le personnage ", C.Muted },
        { tostring(tSlot.name or ""), C.Txt },
        { " (emplacement #" .. iSlot .. ") sera définitivement supprimé. Cette action est irréversible.", C.Muted },
    }, F.text, iInW)
    local iLineH = math.Round(draw.GetFontHeight(F.text) * 1.4)
    local iCtaY = iTxtY + iLines * iLineH + R(0.2) + R(1.1)
    local iCtaH = R(2.8)
    local iGap = R(0.7)
    local iBtnW = math.floor((iInW - iGap) / 2)
    local iH = iCtaY + iCtaH + iPad

    local vCard, vOv = self:OpenModal(iW, iH)

    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iPad, iCtaY)
    vCancel:SetSize(iBtnW, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    MakeRedButton(vGo)
    vGo:SetIcon("trash")
    vGo:SetLabel("Supprimer")
    vGo:SetPos(iPad + iBtnW + iGap, iCtaY)
    vGo:SetSize(iInW - iBtnW - iGap, iCtaH)
    function vGo:DoClick()
        -- comme le JS : on ferme d'abord, puis on envoie
        vOv:Close()
        vMenu:DeleteChar(iSlot)
    end

    local sTitle = "Supprimer ce personnage ?"
    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iPad, iPad, C.Txt)
        for i = 1, #tItems do
            local t = tItems[i]
            draw.SimpleText(t[1], F.text, iPad + t[2], iTxtY + (t[3] - 1) * iLineH, t[4])
        end
    end

end

-- ============================================
-- CONSTRUCTION DE LA FENÊTRE
-- ============================================

-- En-tête : logo (ou repli tuile soleil + nom du serveur), "Création de
-- personnage", pastille joueur (avatar rond, pseudo Steam, n personnage(s))
local function BuildHeader(vMenu, vWin, tData)

    local iWinW = vWin:GetWide()
    local iPadX = R(1.4)
    local iWinR = vWin.iRadius or R(1.2)

    local vHead = vWin:Add("DPanel")
    vHead:SetPos(0, 0)
    vHead:SetSize(iWinW, R(4.8))

    -- Logo distant (même visuel que le playerload)
    vHead.fFallbackAt = 0
    local sLogo = tData.logo
    if isstring(sLogo) and sLogo ~= "" then
        vHead.mLogo = SUI.WebMaterial(sLogo, function(m)
            if IsValid(vHead) then vHead.mLogo = m end
        end)
        if not vHead.mLogo and not bLogoSlow then vHead.fFallbackAt = RealTime() + 2.5 end
    end

    local iLogoH, iLogoMaxW, iLogoWait = R(3), R(15), R(10)
    local iIco, iIcoR, iSun = R(2.7), R(0.8), R(1.3)
    local iGapBrand, iGapIco, iSepH = R(0.9), R(0.7), R(2.1)
    local sServer = SUI.Ellipsis(tostring(tData.server or ""), F.title, R(15))
    local iServerW = SUI.TextSize(sServer, F.title)
    local sSub = "Création de personnage"

    function vHead:Paint(w, h)
        draw.RoundedBoxEx(iWinR, 0, 0, w, h, cHeadBg, true, true, false, false)
        surface.SetDrawColor(C.Stroke)
        surface.DrawRect(1, h - 1, w - 2, 1)

        local x, cy = iPadX, math.Round(h / 2)
        local m = self.mLogo
        if m then
            local iLW = math.min(iLogoMaxW, math.Round(iLogoH * m:Width() / math.max(m:Height(), 1)))
            SUI.DrawMaterialContain(m, x, cy - iLogoH / 2, iLW, iLogoH)
            x = x + iLW
        elseif RealTime() >= self.fFallbackAt then
            -- Repli : tuile dégradée + soleil, puis nom du serveur
            bLogoSlow = true
            DrawAccentBox(iIcoR, x, cy - iIco / 2, iIco, iIco)
            SUI.DrawIconC("sun", x + iIco / 2, cy, iSun, C.White)
            x = x + iIco + iGapIco
            draw.SimpleText(sServer, F.title, x, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + iServerW
        else
            x = x + iLogoWait -- logo en cours de téléchargement : place réservée
        end

        x = x + iGapBrand
        surface.SetDrawColor(C.Stroke2)
        surface.DrawRect(x, cy - iSepH / 2, 1, iSepH)
        x = x + 1 + iGapBrand
        draw.SimpleText(sSub, F.sub, x, cy, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- ---- Pastille joueur ----
    local iUsed = 0
    for i = 1, 3 do
        if tData.slots[i] and tData.slots[i].used then iUsed = iUsed + 1 end
    end
    local sCount = iUsed .. " personnage(s)"
    local sName = SUI.Ellipsis(tostring(tData.player or ""), F.sub, R(14))
    local iAv = R(2.7)
    local iPadL, iGapTxt = R(0.45), R(0.7)
    local iTxtW = math.max(SUI.TextSize(sName, F.sub), SUI.TextSize(sCount, F.small))
    local iChipH = iAv + R(0.9)
    local iChipW = iPadL + iAv + iGapTxt + iTxtW + R(0.4) + R(0.6)
    local iNameOff = R(0.06)

    local vChip = vHead:Add("DPanel")
    vChip:SetSize(iChipW, iChipH)
    vChip:SetPos(iWinW - iPadX - iChipW, math.Round((vHead:GetTall() - iChipH) / 2))
    vChip:SetMouseInputEnabled(false)
    function vChip:Paint(w, h)
        SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, C.CardO, C.StrokeO)
        local cx, cy = iPadL + iAv / 2, h / 2
        -- anneau dégradé (2px) autour de l'avatar
        DrawAccentDisc(cx, cy, iAv / 2)
        SUI.Disc(cx, cy, iAv / 2 - 2, cAvatarBg)
        local x = iPadL + iAv + iGapTxt
        draw.SimpleText(sName, F.sub, x, cy + iNameOff, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sCount, F.small, x, cy + iNameOff, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vAvatar = vChip:Add("Sunset:CercleAvatar")
    vAvatar:SetPos(iPadL + 2, math.Round((iChipH - iAv) / 2) + 2)
    vAvatar:SetSize(iAv - 4, iAv - 4)
    vAvatar:SetMouseInputEnabled(false)
    if IsValid(LocalPlayer()) then
        vAvatar:SetPlayer(LocalPlayer(), iAv > 64 and 184 or 64)
    end

    return vHead

end

-- Pile centrée des slots libres / VIP : renvoie les positions verticales
local function StackLayout(h, iIcon, iMidH, tHint, iLineH)
    local iTitleH = draw.GetFontHeight(F.title)
    local iGap = R(0.45)
    local iTotal = iIcon + R(0.7) + iGap + iTitleH + iGap + iMidH + iGap + R(0.4) + #tHint * iLineH
    local yIcon = math.Round((h - iTotal) / 2)
    local yTitle = yIcon + iIcon + R(0.7) + iGap
    local yMid = yTitle + iTitleH + iGap
    local yHint = yMid + iMidH + iGap + R(0.4)
    return yIcon, yTitle, yMid, yHint
end

-- Un slot : personnage existant, emplacement libre ou réservé VIP
local function BuildSlot(vMenu, vWin, i, tSlot, x, y, w, h, bNoAnim)

    local vSlot = vWin:Add("DPanel")
    vSlot:SetPos(x, y)
    vSlot:SetSize(w, h)

    local iCardR = R(1)
    local sTag = "SLOT " .. i
    local iTagY = R(0.95)
    local iPad = R(0.9)
    local cx = math.Round(w / 2)

    if tSlot.used then

        -- ---- Personnage existant ----
        local iBtnH, iGap = R(2.5), R(0.55)
        local iBtnsH = R(0.85) + iBtnH + iGap + iBtnH + R(0.9)
        local iIdentH = R(3.15)
        local iAreaY = R(2.4)
        local iAreaH = h - iAreaY - iIdentH - iBtnsH
        local iAreaR = R(0.8)

        local vArea = vSlot:Add("DPanel")
        vArea:SetPos(iPad, iAreaY)
        vArea:SetSize(w - iPad * 2, iAreaH)
        vArea:SetMouseInputEnabled(false)
        function vArea:Paint(aw, ah)
            SUI.BoxStroke(iAreaR, 0, 0, aw, ah, C.CardO, cAreaLine)
            DrawBottomGlow(iAreaR - 1, 1, 1, aw - 2, ah - 2, cGlow)
        end
        vMenu.tSlotAreas[i] = vArea

        local iIdentY = iAreaY + iAreaH + R(0.75)
        local iNameY = iIdentY + draw.GetFontHeight(F.tag) + R(0.15)
        local sIdent = SUI.Upper("Identité du personnage")
        local sName = SUI.Ellipsis(tostring(tSlot.name or ""), F.title, w - R(2))

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, C.StrokeO)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sIdent, F.tag, cx, iIdentY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sName, F.title, cx, iNameY, C.Txt, TEXT_ALIGN_CENTER)
        end

        local iBy = h - R(0.9) - iBtnH - iGap - iBtnH
        local iInW = w - iPad * 2

        local vGo = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vGo:SetStyle("accent")
        vGo:SetIcon("check")
        vGo:SetLabel("Choisir ce personnage")
        vGo:SetHoverSound(true)
        vGo:SetPos(iPad, iBy)
        vGo:SetSize(iInW, iBtnH)
        function vGo:DoClick() vMenu:SelectChar(i) end

        local iHalf = math.floor((iInW - iGap) / 2)

        local vRn = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vRn:SetStyle("ghost")
        vRn:SetIcon("edit")
        vRn:SetLabel("Renommer")
        vRn:SetHoverSound(true)
        vRn:SetPos(iPad, iBy + iBtnH + iGap)
        vRn:SetSize(iHalf, iBtnH)
        function vRn:DoClick() vMenu:OpenRename(i) end

        -- .btn.danger : neutre au repos, rouge au survol (= style "close" du kit)
        local vDel = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vDel:SetStyle("close")
        vDel:SetIcon("trash")
        vDel:SetLabel("Supprimer")
        vDel:SetHoverSound(true)
        vDel:SetPos(iPad + iHalf + iGap, iBy + iBtnH + iGap)
        vDel:SetSize(iInW - iHalf - iGap, iBtnH)
        function vDel:DoClick() vMenu:OpenConfirm(i) end

    elseif tSlot.locked then

        -- ---- Réservé VIP ----
        local iIcon, iGlyph = R(5.4), R(1.9)
        local sTitle = "Personnage #" .. i
        local sBadge = "RÉSERVÉ VIP"
        local iBdgTW, iBdgTH = SUI.TextSize(sBadge, F.tag)
        local iBdgW, iBdgH, iBdgR = iBdgTW + R(1.2), iBdgTH + R(0.5), R(0.4)
        local tHint = SUI.Wrap("Cet emplacement est réservé aux membres VIP. Rendez-vous sur la boutique pour le débloquer.", F.hint, R(14))
        local iLineH = math.Round(draw.GetFontHeight(F.hint) * 1.4)
        local yIcon, yTitle, yBdg, yHint = StackLayout(h, iIcon, iBdgH, tHint, iLineH)
        local cyIcon = yIcon + iIcon / 2

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, cLockLine)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            SUI.Disc(cx, cyIcon, iIcon / 2, cLockRing)
            SUI.Disc(cx, cyIcon, iIcon / 2 - 1, cLockBg)
            SUI.DrawIconC("lock", cx, cyIcon, iGlyph, C.Gold)
            draw.SimpleText(sTitle, F.title, cx, yTitle, C.Txt, TEXT_ALIGN_CENTER)
            DrawGradBox(iBdgR, cx - iBdgW / 2, yBdg, iBdgW, iBdgH, cVipMid, cVipA, cVipB)
            draw.SimpleText(sBadge, F.tag, cx, yBdg + iBdgH / 2, cVipTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            for k = 1, #tHint do
                draw.SimpleText(tHint[k], F.hint, cx, yHint + (k - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER)
            end
        end

    else

        -- ---- Emplacement libre : gros bouton + ----
        local iIcon, iGlyph = R(5.4), R(1.9)
        local sTitle = "Personnage #" .. i
        local sFree = "Emplacement libre"
        local tHint = SUI.Wrap("Cliquez sur le + pour créer un nouveau personnage.", F.hint, R(14))
        local iLineH = math.Round(draw.GetFontHeight(F.hint) * 1.4)
        local yIcon, yTitle, yFree, yHint = StackLayout(h, iIcon, draw.GetFontHeight(F.text), tHint, iLineH)

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, C.StrokeO)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sTitle, F.title, cx, yTitle, C.Txt, TEXT_ALIGN_CENTER)
            draw.SimpleText(sFree, F.text, cx, yFree, C.Muted, TEXT_ALIGN_CENTER)
            for k = 1, #tHint do
                draw.SimpleText(tHint[k], F.hint, cx, yHint + (k - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER)
            end
        end

        -- Anneau pointillé précalculé (bordure 2px dashed du CSS)
        local iBox = math.Round(iIcon * 1.1) -- marge pour le grossissement au survol
        local fRad = iIcon / 2 - 1
        local iDashes = 26
        local iDashL = math.max(2, math.Round(2 * math.pi * fRad / iDashes * 0.55))
        local iDashT = math.max(2, R(0.1))
        local tDash = {}
        for k = 1, iDashes do
            local fAng = (k - 1) / iDashes * math.pi * 2
            tDash[k] = { math.cos(fAng) * fRad, math.sin(fAng) * fRad, 90 - math.deg(fAng) }
        end

        local vPlus = vMenu:AddBusy(vSlot:Add("DButton"))
        vPlus:SetText("")
        vPlus:SetCursor("hand")
        vPlus:SetSize(iBox, iBox)
        vPlus:SetPos(cx - math.Round(iBox / 2), yIcon + math.Round((iIcon - iBox) / 2))
        vPlus.fHover = 0
        vPlus.cTmp = Color(0, 0, 0)

        function vPlus:Paint(pw, ph)
            local bOn = self:IsEnabled()
            self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
            local f = self.fHover
            local fA = bOn and 1 or 0.55
            local pcx, pcy = pw / 2, ph / 2
            local fS = 1 + 0.06 * f

            if f > 0.01 then
                DrawAccentDisc(pcx, pcy, math.Round(iIcon / 2 * fS), 255 * f * fA)
            end
            if f < 0.99 then
                draw.NoTexture()
                surface.SetDrawColor(SUI.Alpha(C.White, 56 * (1 - f) * fA))
                for k = 1, iDashes do
                    local d = tDash[k]
                    surface.DrawTexturedRectRotated(pcx + d[1] * fS, pcy + d[2] * fS, iDashL, iDashT, d[3])
                end
            end

            local cIco = SUI.LerpColor(f, C.Muted, C.White, self.cTmp)
            cIco.a = 255 * fA
            SUI.DrawIconC("plus", pcx, pcy, iGlyph, cIco)
            return true
        end

        function vPlus:OnCursorEntered()
            if self:IsEnabled() then SUI.Sound("hover") end
        end

        function vPlus:DoClick()
            SUI.Sound("click")
            vMenu:OpenCreation(i)
        end

    end

    -- Entrée en cascade des slots (pas d'animation à la réouverture)
    if not bNoAnim then
        vSlot:SetAlpha(0)
        vSlot:AlphaTo(255, 0.5, 0.10 + (i - 1) * 0.08)
    end

    return vSlot

end

-- Pied de page : info + rappel du PNJ
local function BuildFooter(vWin, iH)

    local vFoot = vWin:Add("DPanel")
    vFoot:SetPos(0, vWin:GetTall() - iH)
    vFoot:SetSize(vWin:GetWide(), iH)
    vFoot:SetMouseInputEnabled(false)

    local sFoot = "Choisissez un personnage pour entrer en ville - vous pourrez en changer auprès du PNJ « Menu Personnage »."
    local iIco, iGap = R(0.85), R(0.5)
    local iTotalW = iIco + iGap + SUI.TextSize(sFoot, F.hint)
    local iCY = R(0.65) + math.Round(draw.GetFontHeight(F.hint) / 2)

    function vFoot:Paint(w, h)
        local x = math.Round((w - iTotalW) / 2)
        SUI.DrawIcon("info", x, iCY - iIco / 2, iIco, cFootIco)
        draw.SimpleText(sFoot, F.hint, x + iIco + iGap, iCY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

end

-- ============================================
-- MENU PRINCIPAL (version Lua)
-- ============================================

function SCC:OpenMainMenuLua(tChars, bNoAnim)

    tChars = tChars or {}
    bNoAnim = bNoAnim or false

    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    self.tChars = tChars

    SUI = SunsetUI
    C = SUI.Col
    ResolveFonts()

    -- Mêmes données que le payload JSON de la version HTML
    local tData = SCC.BuildPayload(tChars, bNoAnim)

    -- Accès au slot 3 (VIP)
    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    -- Menu verrouillé : ni clic à côté, ni Échap (Échap est avalé tant
    -- qu'il est ouvert, le menu pause ne s'ouvre pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 70, h = 44.5, bCloseOnDim = false, bCloseOnEscape = false })
    self.vMainMenu = vMenu

    if bNoAnim then
        -- Réouverture après une action : pas de fondu d'entrée
        vMenu:Stop()
        vMenu:SetAlpha(255)
    end

    for sKey, fn in pairs(LMENU) do vMenu[sKey] = fn end
    vMenu.bSCCLua = true
    vMenu.vWin = vWin
    vMenu.tData = tData
    vMenu.bAccessThree = bAccessThree
    vMenu.tBusyBtns = {}
    vMenu.fBusyUntil = 0
    vMenu.bBusy = false
    vMenu.tSlotAreas = {}
    vMenu.tSlotModels = {}

    -- ---- Mise en page (rem du CSS) ----
    local iWinW, iWinH = vWin:GetWide(), vWin:GetTall()
    local iHeadH = R(4.8)
    local iFootH = R(0.65) + draw.GetFontHeight(F.hint) + R(0.95)
    local iPadX, iPadY, iGap = R(1.4), R(1.1), R(1)
    local iSlotW = math.floor((iWinW - iPadX * 2 - iGap * 2) / 3)
    local iSlotH = iWinH - iHeadH - iFootH - iPadY * 2

    BuildHeader(vMenu, vWin, tData)

    for i = 1, 3 do
        BuildSlot(vMenu, vWin, i, tData.slots[i] or {}, iPadX + (i - 1) * (iSlotW + iGap), iHeadH + iPadY, iSlotW, iSlotH, bNoAnim)
    end

    BuildFooter(vWin, iFootH)

    -- Aperçus 3D posés à la fin de l'entrée en cascade (les DModelPanel ne
    -- suivent pas l'alpha de leur parent), tout de suite à la réouverture
    if bNoAnim then
        vMenu:ShowSlotModels(true)
    else
        timer.Simple(0.75, function()
            if not IsValid(vMenu) or vMenu.bClosing or IsValid(vMenu.vModal) then return end
            if next(vMenu.tSlotModels) == nil then vMenu:ShowSlotModels(true) end
        end)
    end

    return vMenu

end

-- Changement de résolution : tailles figées en pixels, on reconstruit
-- (après le hook du kit qui recalcule les unités)
hook.Add("OnScreenSizeChanged", "SCC:RebuildLuaMenu", function()
    timer.Simple(0, function()
        local vMenu = SCC.vMainMenu
        if IsValid(vMenu) and vMenu.bSCCLua and not vMenu.bClosing then
            SCC:OpenMainMenuLua(SCC.tChars, true)
        end
    end)
end)

