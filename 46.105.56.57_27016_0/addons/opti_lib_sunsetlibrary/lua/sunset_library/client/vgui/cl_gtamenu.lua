-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/vgui/cl_gtamenu.lua
--[[---------------------------------------------------------------------------
    Sunset:GTAMenu : menu au clavier façon RageUI (F6 des joueurs, F7 du staff)

    Look « version A » (refonte du 12/12/2026) :
      - plus de bannière : une barre de titre fine avec le soleil Sunset,
        le chemin de la page (« Menu › Options ») et le compteur de lignes ;
      - lignes sombres, la ligne choisie en blanc ;
      - sous la liste : une phrase d'aide sur la ligne choisie, puis le rappel
        des touches.

    API historique (gardée telle quelle pour le menu staff) :
      AddContentPanel, ClearContentPanel, SetPanelTitle, SetHeaderTitle,
      SetPreviousOnglet, CustomRemove, ActiveOpenAnim, ActiveCloseAnim.

    Nouveau :
      AddRow{...}        ligne typée : "button", "toggle", "slider", "choice", "info"
      AddSeparator(s)    titre de groupe (non sélectionnable)
      AddBlock(h, fc)    bloc dessiné à la main (fiche du joueur, chiffres)
      SetPath{...}       chemin affiché dans la barre de titre
      SetChip(s, col)    pastille à droite du titre (ex. « STAFF »)
      SetCloseKey(s)     touche qui ferme le menu, rappelée en bas (« F6 »)
      Flash(s, bOk)      message de 3 s à la place de la phrase d'aide
      OpenPage / Back    pages empilées : Effacer revient à la page d'avant,
                         sur la ligne d'où on venait
      vFrame.fcSide      panneau à droite du menu pour toute la page
      tRow.fcSide        panneau à droite tant que cette ligne est choisie
      vFrame.fcPageThink appelé à chaque image tant que la page est affichée
      GetState/SetState  garder la page et la ligne pour rouvrir au même endroit
---------------------------------------------------------------------------]]

local PANEL = {}

-- Palette (mêmes teintes que le kit SunsetUI)
local C = {
    Bar      = Color(10, 13, 28, 250),
    Row      = Color(10, 13, 28, 225),
    Block    = Color(15, 19, 38, 245),
    Sel      = Color(255, 255, 255),
    Txt      = Color(238, 240, 255),
    TxtSel   = Color(10, 13, 28),
    Muted    = Color(154, 160, 195),
    MutedSel = Color(75, 81, 112),
    Line     = Color(255, 255, 255, 30),
    Acc1     = Color(255, 177, 85),
    Acc2     = Color(255, 122, 72),
    Acc3     = Color(255, 77, 109),
    Green    = Color(46, 230, 168),
    Red      = Color(255, 93, 108),
    Gold     = Color(255, 194, 75),
    Blue     = Color(143, 155, 255),
    KeyLine  = Color(255, 255, 255, 75),
    Off      = Color(255, 255, 255, 46),
    OffSel   = Color(10, 13, 28, 40),
    Knob     = Color(154, 160, 195),
    White    = Color(255, 255, 255),
}
Sunset.GTAColors = C

-- Polices : peu de tailles, partagées avec le reste des menus Sunset
local tFonts = {}
local function F(sWeight, iSize)
    local k = sWeight .. iSize
    local s = tFonts[k]
    if not s then
        s = Sunset:CreateFont(sWeight, iSize) or "DermaDefault"
        tFonts[k] = s
    end
    return s
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "Sunset:GTAMenu:Polices", function() tFonts = {} end)

local function Upper(s)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(s) end
    return string.upper(s)
end

local function Mix(f, a, b, out)
    out.r = a.r + (b.r - a.r) * f
    out.g = a.g + (b.g - a.g) * f
    out.b = a.b + (b.b - a.b) * f
    out.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * f
    return out
end

-- Petits dessins ----------------------------------------------------------------
local tTri = { {}, {}, {} }
local function Triangle(cx, cy, iSize, sDir, col)
    local s = iSize / 2
    local a, b, c = tTri[1], tTri[2], tTri[3]
    if sDir == "r" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx - s * 0.6, cy - s, cx + s * 0.7, cy, cx - s * 0.6, cy + s
    elseif sDir == "l" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx + s * 0.6, cy + s, cx - s * 0.7, cy, cx + s * 0.6, cy - s
    elseif sDir == "u" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx - s, cy + s * 0.6, cx, cy - s * 0.7, cx + s, cy + s * 0.6
    else
        a.x, a.y, b.x, b.y, c.x, c.y = cx + s, cy - s * 0.6, cx, cy + s * 0.7, cx - s, cy - s * 0.6
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(tTri)
end

local function Toggle(xRight, cy, bOn, fSel, cOn)
    local w, h = Sunset:RX(34), Sunset:RY(18)
    local x, y = xRight - w, math.floor(cy - h / 2)
    local cBg = bOn and (cOn or C.Acc2) or (fSel > 0.5 and C.OffSel or C.Off)
    draw.RoundedBox(h / 2, x, y, w, h, cBg)
    local k = h - Sunset:RY(4)
    local kx = bOn and (x + w - k - Sunset:RY(2)) or (x + Sunset:RY(2))
    draw.RoundedBox(k / 2, kx, y + Sunset:RY(2), k, k, bOn and C.White or C.Knob)
    return w
end

-- Pastille arrondie, alignée à droite sur xRight ; renvoie sa largeur
local function Pill(sText, xRight, cy, cBg, cFg, sFont)
    sFont = sFont or F("Bold", 13)
    surface.SetFont(sFont)
    local tw, th = surface.GetTextSize(sText)
    local pw, ph = tw + Sunset:RX(16), th + Sunset:RY(4)
    draw.RoundedBox(ph / 2, xRight - pw, math.floor(cy - ph / 2), pw, ph, cBg)
    draw.SimpleText(sText, sFont, xRight - pw / 2, cy, cFg, 1, 1)
    return pw
end
Sunset.GTAPill = Pill

-- ---------------------------------------------------------------------------
-- Logo du serveur (barre de titre). Même image que le F4 (SF4.Config.LogoImgur),
-- chargée par SunsetUI.WebMaterial (fichier gardé dans data/sunset_ui/).
-- Le PNG est carré avec de grandes marges : on ne dessine que la partie visible.
-- Autre image : dessinée en « cover » dans un cadre 3,5 x 1.
-- ---------------------------------------------------------------------------
local LOGO_DEFAUT = "https://i.imgur.com/o0W9WLl.png"
local tLogoCrop = {
    ["https://i.imgur.com/o0W9WLl.png"] = { 156 / 1900, 748 / 1900, 1734 / 1900, 1201 / 1900 },
}

-- Dessine le logo (hauteur iH, centré sur cy) et renvoie sa largeur, ou nil
-- s'il n'est pas (encore) chargé
local function DrawLogo(x, cy, iH)
    local sUrl = (SF4 and SF4.Config and SF4.Config.LogoImgur) or LOGO_DEFAUT
    if not (SunsetUI and SunsetUI.WebMaterial) then return end
    local m = SunsetUI.WebMaterial(sUrl)
    if not m then return end

    local t = tLogoCrop[sUrl]
    if t and m:Width() > 0 and m:Height() > 0 then
        local iW = iH * ((t[3] - t[1]) * m:Width()) / ((t[4] - t[2]) * m:Height())
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(x, cy - iH / 2, iW, iH, t[1], t[2], t[3], t[4])
        return iW
    elseif SunsetUI.DrawMaterialCover then
        SunsetUI.DrawMaterialCover(m, x, cy - iH / 2, iH * 3.5, iH)
        return iH * 3.5
    end
end

-- ---------------------------------------------------------------------------
-- Photo Steam ronde (12/12/2026), à la place des initiales.
-- À appeler pendant le Paint d'un panneau : un AvatarImage (panneau natif de
-- GMod, pas de DHTML) enfant de ce panneau est peint à la main à travers un
-- masque rond (stencil). Dans un bloc (AddBlock) ou dans le panneau de droite
-- (fcSide), pas besoin de donner le panneau : il est connu.
-- Renvoie false sans rien dessiner si le joueur n'est pas valide.
-- ---------------------------------------------------------------------------
local tCircles = {}
local function CirclePoly(cx, cy, r)
    local sKey = cx .. ":" .. cy .. ":" .. r
    local t = tCircles[sKey]
    if t then return t end
    t = {}
    for i = 0, 31 do
        local a = math.rad(i / 32 * -360)
        t[#t + 1] = { x = cx + math.sin(a) * r, y = cy + math.cos(a) * r }
    end
    tCircles[sKey] = t
    return t
end

function Sunset.GTAAvatar(pPlayer, x, y, iSize, pnl)
    pnl = pnl or Sunset.vGTAPaintPanel
    if not IsValid(pnl) or not IsValid(pPlayer) then return false end
    x, y, iSize = math.Round(x), math.Round(y), math.Round(iSize)
    if iSize < 4 then return false end

    local av = pnl.vSunsetAvatar
    if not IsValid(av) then
        av = vgui.Create("AvatarImage", pnl)
        av:SetPaintedManually(true)
        av:SetMouseInputEnabled(false)
        pnl.vSunsetAvatar = av
    end
    local iRes = iSize > 64 and 184 or 64
    if av.pSunset ~= pPlayer or av.iSunsetRes ~= iRes then
        av:SetPlayer(pPlayer, iRes)
        av.pSunset, av.iSunsetRes = pPlayer, iRes
    end
    if av.iSunsetX ~= x or av.iSunsetY ~= y or av.iSunsetS ~= iSize then
        av:SetPos(x, y)
        av:SetSize(iSize, iSize)
        av.iSunsetX, av.iSunsetY, av.iSunsetS = x, y, iSize
    end

    -- Masque : un disque dans le stencil, puis la photo seulement dedans
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(CirclePoly(x + iSize / 2, y + iSize / 2, iSize / 2))
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    av:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
    return true
end

-- Touche du clavier dessinée (« Entrée », « F6 », flèches)
local function KeyCap(x, cy, sKey)
    local h = Sunset:RY(22)
    local y = math.floor(cy - h / 2)
    local w
    if sKey == "r" then
        w = Sunset:RX(22)
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        Triangle(x + w / 2, cy, Sunset:RY(8), "r", C.Txt)
    elseif sKey == "ud" or sKey == "lr" then
        w = Sunset:RX(30)
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        local t = Sunset:RY(8)
        if sKey == "ud" then
            Triangle(x + w * 0.32, cy, t, "u", C.Txt)
            Triangle(x + w * 0.68, cy, t, "d", C.Txt)
        else
            Triangle(x + w * 0.3, cy, t, "l", C.Txt)
            Triangle(x + w * 0.7, cy, t, "r", C.Txt)
        end
    else
        surface.SetFont(F("Bold", 13))
        local tw = surface.GetTextSize(sKey)
        w = math.max(Sunset:RX(22), tw + Sunset:RX(10))
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        draw.SimpleText(sKey, F("Bold", 13), x + w / 2, cy, C.Txt, 1, 1)
    end
    return w
end

-- Coupe un texte en lignes pour une largeur donnée (résultat gardé en cache)
local tWrapCache, iWrapCount = {}, 0
local function Wrap(sText, sFont, iWidth)
    local k = sFont .. "|" .. iWidth .. "|" .. sText
    local t = tWrapCache[k]
    if t then return t end
    if iWrapCount > 200 then tWrapCache, iWrapCount = {}, 0 end
    surface.SetFont(sFont)
    t = {}
    local sLine = ""
    for sWord in string.gmatch(sText, "%S+") do
        local sTry = (sLine == "") and sWord or (sLine .. " " .. sWord)
        if surface.GetTextSize(sTry) > iWidth and sLine ~= "" then
            t[#t + 1] = sLine
            sLine = sWord
        else
            sLine = sTry
        end
    end
    if sLine ~= "" then t[#t + 1] = sLine end
    tWrapCache[k] = t
    iWrapCount = iWrapCount + 1
    return t
end

-- Début du dernier caractère (UTF-8). utf8.offset de GMod plante quand le
-- texte finit par un accent (« initial position is a continuation byte »).
local function LastCharStart(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return i
end

local function Resolve(v, ...)
    if isfunction(v) then return v(...) end
    return v
end

-- ---------------------------------------------------------------------------
-- Création
-- ---------------------------------------------------------------------------
function PANEL:Init()

    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end
    Sunset.vGTAMenu = self

    self.bAnimClose = false
    self.iTallPanel = Sunset:RY(40)
    self.sHeaderTitle = "Sunset EasyRP"

    self.sPanelTitle = "Menu principal"
    self.tPath = { "Menu principal" }
    self.iSelected = 1
    self.iSelectedOnglet = 0

    self.tContentsPanel = {}
    self.tStack = {}
    self.cTmp = Color(0, 0, 0)

    self.vHeader = self:Add("DPanel")
    self.vHeader:SetText("")
    self.vHeader.Paint = function(pnl, w, h) self:PaintHeader(w, h) end

    self.vScroll = vgui.Create("DScrollPanel", self)
    self.vScroll:GetVBar():SetWide(0)
    self.vScroll.Paint = nil

end

-- ---------------------------------------------------------------------------
-- Lignes : API historique
-- ---------------------------------------------------------------------------
function PANEL:AddContentPanel(sPanelName, bIsCategory, fcContentPanel, fcCustomPaintPanel, fcActionPanel, fcHoveredPanel)

    sPanelName = sPanelName or "Example"
    bIsCategory = bIsCategory or false

    -- Ligne par défaut : le texte, et un chevron si elle ouvre quelque chose
    fcCustomPaintPanel = fcCustomPaintPanel or function(vContentPanel, w, h, cCustomColor)
        draw.SimpleText(sPanelName, F("Medium", 18), Sunset:RX(14), h / 2 - Sunset:RY(1), cCustomColor, 0, 1)
        if not bIsCategory then
            Triangle(w - Sunset:RX(18), h / 2, Sunset:RY(9), "r", (vContentPanel.iAlpha or 0) > 127 and C.Acc2 or C.Muted)
        end
    end

    fcActionPanel = fcActionPanel or function(vContentPanel, vFrame) end
    fcHoveredPanel = fcHoveredPanel or function(vContentPanel, vFrame) end

    local iContentId = #self.tContentsPanel + 1
    local vPanel = self.vScroll:Add("DPanel")
    vPanel:Dock(TOP)
    vPanel:DockMargin(0, 0, 0, 0)
    vPanel:SetTall(Sunset:RY(38))
    vPanel:SetText("")
    vPanel.iContentId = iContentId
    vPanel.bIsCategory = bIsCategory
    vPanel.sPanelName = sPanelName
    vPanel.fcActionPanel = fcActionPanel
    vPanel.Paint = function(pnl, w, h)

        local bActive = (self.iSelected == pnl.iContentId) or pnl:IsHovered()
        local iFrameTime = FrameTime() * 14

        pnl.iLerp = Lerp(iFrameTime, pnl.iLerp or 255, (bActive and not pnl.bIsCategory) and 0 or 255)
        pnl.iAlpha = Lerp(iFrameTime, pnl.iAlpha or 0, (bActive and not pnl.bIsCategory) and 255 or 0)

        -- Les lignes typées (AddRow) dessinent elles-mêmes leur sélection
        if not pnl.tRow then
            local cCustomColor = Color(pnl.iLerp, pnl.iLerp, pnl.iLerp)
            if pnl.iAlpha > 1 then
                draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(color_white, pnl.iAlpha))
            end
            if isfunction(fcCustomPaintPanel) then
                fcCustomPaintPanel(pnl, w, h, cCustomColor)
            end
        elseif isfunction(fcCustomPaintPanel) then
            fcCustomPaintPanel(pnl, w, h)
        end

    end
    vPanel.Think = function(pnl)
        if (self.iSelected == pnl.iContentId or pnl:IsHovered()) and isfunction(fcHoveredPanel) then
            fcHoveredPanel(pnl, self)
        end
    end

    if isfunction(fcContentPanel) then
        fcContentPanel(vPanel)
    end

    self.tContentsPanel[iContentId] = vPanel

    return vPanel

end

function PANEL:ClearContentPanel()

    self.iSelected = 1
    self.tFlash = nil

    self.vScroll:Clear()
    self.tContentsPanel = {}
    self.bNoSelectable = nil

    -- Réglages propres à la page : la page suivante les redonne si besoin
    self.fcSide = nil
    self.fcPageThink = nil

end

function PANEL:SetHeaderTitle(sText)
    self.sHeaderTitle = sText
end

function PANEL:SetPanelTitle(sText)
    self.sPanelTitle = sText
    self.tPath = { sText }
end

function PANEL:SetPath(tPath)
    self.tPath = tPath
    self.sPanelTitle = tPath[#tPath]
end

function PANEL:SetChip(sText, cColor)
    self.sChip = sText
    self.cChip = cColor or C.Red
end

function PANEL:SetCloseKey(sKey)
    self.sCloseKey = sKey
end

-- Phrase d'aide fixe (quand la ligne choisie n'en a pas)
function PANEL:SetDescription(sText)
    self.sDescription = sText
end

function PANEL:Flash(sText, bOk)
    self.tFlash = { sText = sText, bOk = bOk ~= false, fEnd = CurTime() + 3 }
end

-- ---------------------------------------------------------------------------
-- Lignes typées
-- ---------------------------------------------------------------------------
local function IsDisabled(t, vRow)
    return t.fcDisabled and t.fcDisabled(vRow) or false
end

--[[ t = {
        sType     = "button" | "toggle" | "slider" | "choice" | "info"
        sLabel    = texte, sSub = petite ligne dessous (texte ou fonction)
        sIcon     = icône du kit SunsetUI (rien n'est dessiné si elle manque)
        cIcon, cColor = couleurs de l'icône et du texte
        sHint     = petit texte gris à droite, sPill / cPill / cPillTxt = pastille
        bChevron  = la ligne ouvre une page
        sDesc     = phrase d'aide (texte ou fonction)
        fcGet / fcSet          interrupteur, curseur, choix
        iMin, iMax, iStep, fcFormat   curseur
        tChoices  = { { "Libellé", valeur }, ... }   choix
        fcValue, cValue        info : valeur à droite
        fcAction(vRow, vFrame) bouton (et Entrée sur un choix / interrupteur)
        bConfirm  = demande un 2e appui sur Entrée
        fcDisabled = fonction : ligne grisée et sans action
        cOn       = couleur de l'interrupteur allumé (orange par défaut)
        fcRight(vRow, vFrame)  action de la flèche droite (sRightLabel dans le rappel)
        fcPaint(vRow, w, h, bSel, f)  dessin libre de la ligne (fond déjà fait)
        key       = identifiant : la ligne reste choisie quand la page se recharge
        fcSide(w, h, vRow, vFrame)    panneau à droite, renvoie sa hauteur
        iTall     = hauteur de la ligne
     } ]]
function PANEL:AddRow(t)

    t = t or {}
    t.sType = t.sType or "button"

    local vRow = self:AddContentPanel(isstring(t.sLabel) and t.sLabel or "", false, nil,
        function(pnl, w, h) self:PaintRow(pnl, w, h) end,
        function(pnl) self:RowEnter(pnl) end)

    vRow.tRow = t
    if t.iTall then
        vRow:SetTall(t.iTall)
    elseif t.sSub then
        vRow:SetTall(Sunset:RY(46))
    end
    if t.sType == "toggle" or t.sType == "slider" or t.sType == "choice" then
        vRow.fcLeftRight = function(pnl, _, iDir) self:RowLeftRight(pnl, iDir) end
    elseif t.fcRight then
        vRow.fcLeftRight = function(pnl, _, iDir)
            if iDir > 0 and not IsDisabled(t, pnl) then t.fcRight(pnl, self) end
        end
    end

    return vRow

end

function PANEL:AddSeparator(sLabel)
    local vSep = self:AddContentPanel(sLabel or "", true, nil, function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Row)
        local sText = Upper(pnl.sPanelName)
        local sFont = F("Bold", 13)
        surface.SetFont(sFont)
        local tw = (sText ~= "") and surface.GetTextSize(sText) or 0
        local cx, cy = w / 2, math.floor(h / 2)
        local iPad = Sunset:RX(14)
        local iGap = (tw > 0) and (tw / 2 + Sunset:RX(10)) or 0
        surface.SetDrawColor(C.Line)
        surface.DrawRect(iPad, cy, cx - iGap - iPad, 1)
        surface.DrawRect(cx + iGap, cy, w - iPad - cx - iGap, 1)
        if tw > 0 then draw.SimpleText(sText, sFont, cx, cy, C.Muted, 1, 1) end
    end)
    vSep.tSep = true
    vSep:SetTall(Sunset:RY(28))
    return vSep
end

function PANEL:AddBlock(iTall, fcPaint)
    local vBlock = self:AddContentPanel(" ", true, nil, function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Block)
        if fcPaint then
            Sunset.vGTAPaintPanel = pnl
            fcPaint(pnl, w, h)
            Sunset.vGTAPaintPanel = nil
        end
    end)
    vBlock:SetTall(iTall)
    return vBlock
end

function PANEL:RowEnter(vRow)

    local t = vRow.tRow
    if not t or IsDisabled(t, vRow) then return end

    if t.bConfirm and t.sType == "button" then
        if not vRow.fConfirmUntil or vRow.fConfirmUntil < CurTime() then
            vRow.fConfirmUntil = CurTime() + 4
            self:Flash(Resolve(t.sConfirm, vRow) or "Appuie encore sur Entrée pour confirmer.", false)
            surface.PlaySound("buttons/lightswitch2.wav")
            return
        end
        vRow.fConfirmUntil = nil
    end

    if t.sType == "toggle" then
        t.fcSet(not t.fcGet(), vRow, self)
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    elseif t.sType == "choice" then
        if t.fcAction then return t.fcAction(vRow, self) end
        return self:RowLeftRight(vRow, 1)
    end

    if t.fcAction then
        t.fcAction(vRow, self)
    end

end

function PANEL:RowLeftRight(vRow, iDir)

    local t = vRow.tRow
    if not t or IsDisabled(t, vRow) then return end

    if t.sType == "toggle" then
        local bWant = iDir > 0
        if t.fcGet() ~= bWant then
            t.fcSet(bWant, vRow, self)
            surface.PlaySound("buttons/lightswitch2.wav")
        end
    elseif t.sType == "slider" then
        local iMin, iMax, iStep = t.iMin or 0, t.iMax or 100, t.iStep or 10
        local fCur = tonumber(t.fcGet()) or iMin
        local fNew = math.Clamp(math.Round((fCur + iDir * iStep) / iStep) * iStep, iMin, iMax)
        if fNew ~= fCur then
            t.fcSet(fNew, vRow, self)
            surface.PlaySound("buttons/button15.wav")
        end
    elseif t.sType == "choice" then
        local tC = t.tChoices or {}
        if #tC == 0 then return end
        local cur, iIdx = t.fcGet(), 1
        for i, c in ipairs(tC) do
            if c[2] == cur then iIdx = i break end
        end
        iIdx = ((iIdx - 1 + iDir) % #tC) + 1
        t.fcSet(tC[iIdx][2], vRow, self)
        surface.PlaySound("buttons/button15.wav")
    end

end

function PANEL:PaintRow(vRow, w, h)

    local t = vRow.tRow
    local f = (vRow.iAlpha or 0) / 255
    local bSel = f > 0.5
    local bOff = IsDisabled(t, vRow)

    if f > 0.004 then
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(C.Sel, vRow.iAlpha))
    end

    if t.fcPaint then return t.fcPaint(vRow, w, h, bSel, f) end

    local cy = h / 2
    local x = Sunset:RX(14)
    local xRight = w - Sunset:RX(14)

    -- Icône (seulement si le PNG existe chez le joueur)
    local sIcon = Resolve(t.sIcon, vRow)
    if sIcon and SunsetUI and SunsetUI.IconMat and SunsetUI.IconMat(sIcon) then
        local iSize = Sunset:RY(17)
        local cIcon = bSel and C.Acc2 or (t.cIcon or C.Muted)
        SunsetUI.DrawIconC(sIcon, x + iSize / 2, cy, iSize, cIcon)
        x = x + iSize + Sunset:RX(10)
    end

    -- Partie droite, de droite à gauche
    local cMuted = bSel and C.MutedSel or C.Muted
    local sType = t.sType

    if sType == "toggle" then
        xRight = xRight - Toggle(xRight, cy, t.fcGet() and true or false, f, Resolve(t.cOn, vRow)) - Sunset:RX(10)
    elseif sType == "slider" then
        local iMin, iMax = t.iMin or 0, t.iMax or 100
        local fVal = tonumber(t.fcGet()) or iMin
        local sVal = t.fcFormat and t.fcFormat(fVal) or (math.Round(fVal) .. " %")
        local iArrow = Sunset:RY(9)
        if bSel then
            Triangle(xRight - iArrow / 2, cy, iArrow, "r", C.Acc2)
            xRight = xRight - iArrow - Sunset:RX(6)
        end
        draw.SimpleText(sVal, F("Bold", 15), xRight, cy, bSel and C.TxtSel or C.Txt, 2, 1)
        xRight = xRight - Sunset:RX(46)
        local tw, th = Sunset:RX(96), Sunset:RY(6)
        local ty = math.floor(cy - th / 2)
        draw.RoundedBox(th / 2, xRight - tw, ty, tw, th, bSel and C.OffSel or C.Off)
        local fFill = math.Clamp((fVal - iMin) / math.max(iMax - iMin, 1), 0, 1)
        if fFill > 0 then
            draw.RoundedBox(th / 2, xRight - tw, ty, math.max(th, tw * fFill), th, C.Acc2)
        end
        xRight = xRight - tw - Sunset:RX(8)
        if bSel then
            Triangle(xRight - iArrow / 2, cy, iArrow, "l", C.Acc2)
            xRight = xRight - iArrow - Sunset:RX(6)
        end
        xRight = xRight - Sunset:RX(4)
    elseif sType == "choice" then
        local cur, sVal = t.fcGet(), "?"
        for _, c in ipairs(t.tChoices or {}) do
            if c[2] == cur then sVal = c[1] break end
        end
        local iArrow = Sunset:RY(9)
        local cArrow = bSel and C.Acc2 or C.Muted
        Triangle(xRight - iArrow / 2, cy, iArrow, "r", cArrow)
        xRight = xRight - iArrow - Sunset:RX(8)
        surface.SetFont(F("Bold", 15))
        local tw = surface.GetTextSize(sVal)
        draw.SimpleText(sVal, F("Bold", 15), xRight, cy, bSel and C.TxtSel or C.Txt, 2, 1)
        xRight = xRight - tw - Sunset:RX(8)
        Triangle(xRight - iArrow / 2, cy, iArrow, "l", cArrow)
        xRight = xRight - iArrow - Sunset:RX(10)
    elseif sType == "info" then
        local sVal = tostring(Resolve(t.fcValue, vRow) or "")
        surface.SetFont(F("Bold", 16))
        local tw = surface.GetTextSize(sVal)
        draw.SimpleText(sVal, F("Bold", 16), xRight, cy, bSel and C.TxtSel or (t.cValue or C.Txt), 2, 1)
        xRight = xRight - tw - Sunset:RX(12)
    elseif t.bChevron then
        Triangle(xRight - Sunset:RY(4), cy, Sunset:RY(9), "r", bSel and C.Acc2 or C.Muted)
        xRight = xRight - Sunset:RX(18)
    end

    -- Pastille
    local sPill = Resolve(t.sPill, vRow)
    if sPill and sPill ~= "" then
        local cBg = Resolve(t.cPill, vRow) or Color(255, 177, 85, 46)
        local cFg = Resolve(t.cPillTxt, vRow) or C.Acc1
        xRight = xRight - Pill(sPill, xRight, cy, cBg, cFg) - Sunset:RX(8)
    end

    -- Plusieurs pastilles : { { texte, fond, texte }, ... } de gauche à droite
    local tPills = t.fcPills and t.fcPills(vRow)
    if tPills then
        for i = #tPills, 1, -1 do
            local p = tPills[i]
            xRight = xRight - Pill(p[1], xRight, cy, p[2], p[3]) - Sunset:RX(6)
        end
        xRight = xRight - Sunset:RX(2)
    end

    -- Petit texte gris
    local sHint = Resolve(t.sHint, vRow)
    if sHint and sHint ~= "" then
        surface.SetFont(F("Medium", 14))
        local tw = surface.GetTextSize(sHint)
        draw.SimpleText(sHint, F("Medium", 14), xRight, cy, cMuted, 2, 1)
        xRight = xRight - tw - Sunset:RX(10)
    end

    -- Libellé (coupé proprement s'il déborde sur la droite)
    local sLabel = Resolve(t.sLabel, vRow) or ""
    local cLabel
    if bOff then
        cLabel = cMuted
    elseif bSel then
        cLabel = C.TxtSel
    else
        cLabel = Mix(f, Resolve(t.cColor, vRow) or C.Txt, C.TxtSel, self.cTmp)
    end

    local sSub = Resolve(t.sSub, vRow)
    local sFont = F("Medium", 18)
    surface.SetFont(sFont)
    local iMax = xRight - x
    if surface.GetTextSize(sLabel) > iMax then
        while sLabel ~= "" and surface.GetTextSize(sLabel .. "...") > iMax do
            sLabel = string.sub(sLabel, 1, LastCharStart(sLabel) - 1)
        end
        sLabel = sLabel .. "..."
    end

    if sSub and sSub ~= "" then
        draw.SimpleText(sLabel, sFont, x, cy - Sunset:RY(9), cLabel, 0, 1)
        draw.SimpleText(sSub, F("Medium", 14), x, cy + Sunset:RY(10), cMuted, 0, 1)
    else
        draw.SimpleText(sLabel, sFont, x, cy - Sunset:RY(1), cLabel, 0, 1)
    end

end

-- ---------------------------------------------------------------------------
-- Sélection
-- ---------------------------------------------------------------------------
local function Selectable(v)
    return IsValid(v) and not v.bIsCategory
end

function PANEL:MoveSelection(iDir)

    local n = #self.tContentsPanel
    if n == 0 then return end

    local i = self.iSelected
    for _ = 1, n do
        i = i + iDir
        if i > n then i = 1 elseif i < 1 then i = n end
        if Selectable(self.tContentsPanel[i]) then
            self.iSelected = i
            self:ScrollToSelected()
            return true
        end
    end

    return false

end

function PANEL:SetSelected(i)
    local n = #self.tContentsPanel
    if n == 0 then return end
    self.iSelected = math.Clamp(i or 1, 1, n)
    if not Selectable(self.tContentsPanel[self.iSelected]) then
        self:MoveSelection(1)
    end
    self:ScrollToSelected()
end

function PANEL:ScrollToSelected()
    timer.Simple(0, function()
        if not IsValid(self) or not IsValid(self.vScroll) then return end
        local v = self.tContentsPanel[self.iSelected]
        if IsValid(v) then self.vScroll:ScrollToChild(v) end
    end)
end

function PANEL:GetSelectedRow()
    return self.tContentsPanel[self.iSelected]
end

function PANEL:GetSelectedKey()
    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow then return v.tRow.key end
end

-- Choisit la ligne qui porte cette clé, sinon la ligne n° iFallback
function PANEL:SelectByKey(key, iFallback)
    if key ~= nil then
        for i, v in ipairs(self.tContentsPanel) do
            if IsValid(v) and v.tRow and v.tRow.key == key then
                return self:SetSelected(i)
            end
        end
    end
    self:SetSelected(iFallback or 1)
end

-- ---------------------------------------------------------------------------
-- Pages empilées
-- ---------------------------------------------------------------------------
function PANEL:OpenPage(sId, fcBuild, iSelect)

    if self.tCurPage then
        table.insert(self.tStack, { tPage = self.tCurPage, iSelected = self.iSelected, key = self:GetSelectedKey() })
    end

    self.tCurPage = { sId = sId, fcBuild = fcBuild }
    self:ClearContentPanel()
    fcBuild(self)
    self:SetSelected(iSelect or 1)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0

end

-- Remplace la page en cours (première page, ou rafraîchissement)
function PANEL:SetPage(sId, fcBuild, iSelect)
    self.tCurPage = { sId = sId, fcBuild = fcBuild }
    self:ClearContentPanel()
    fcBuild(self)
    self:SetSelected(iSelect or 1)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- Reconstruit la page en gardant la ligne choisie (ex. liste de joueurs) :
-- même clé si la ligne en a une, sinon même position
function PANEL:RefreshPage()
    if not self.tCurPage then return end
    local i, key = self.iSelected, self:GetSelectedKey()
    local tFlash = self.tFlash
    self:ClearContentPanel()
    self.tCurPage.fcBuild(self)
    self:SelectByKey(key, i)
    self.tFlash = tFlash
end

function PANEL:Back()
    local t = table.remove(self.tStack)
    if not t then return self:CustomRemove() end
    self.tCurPage = t.tPage
    self:ClearContentPanel()
    t.tPage.fcBuild(self)
    self:SelectByKey(t.key, t.iSelected)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- Page en cours, pages d'avant et ligne choisie (pour rouvrir au même endroit)
function PANEL:GetState()
    if not self.tCurPage then return end
    local tStack = {}
    for i, s in ipairs(self.tStack) do tStack[i] = s end
    return { tStack = tStack, tPage = self.tCurPage, iSelected = self.iSelected, key = self:GetSelectedKey() }
end

function PANEL:SetState(t)
    self.tStack = {}
    for i, s in ipairs(t.tStack or {}) do self.tStack[i] = s end
    self.tCurPage = t.tPage
    self:ClearContentPanel()
    t.tPage.fcBuild(self)
    self:SelectByKey(t.key, t.iSelected)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- ---------------------------------------------------------------------------
-- Dessin du cadre
-- ---------------------------------------------------------------------------
function PANEL:PaintHeader(w, h)

    draw.RoundedBox(0, 0, 0, w, h, C.Bar)

    local x = Sunset:RX(14)
    local cy = h / 2

    -- Logo du serveur, puis un petit trait avant le titre
    local iLogoW = DrawLogo(x, cy, Sunset:RY(24))
    if iLogoW then
        x = x + iLogoW + Sunset:RX(10)
        surface.SetDrawColor(C.Line)
        surface.DrawRect(x, cy - Sunset:RY(8), 1, Sunset:RY(16))
        x = x + Sunset:RX(10)
    else
        -- Logo pas encore chargé : le petit soleil Sunset (disque coupé par l'horizon)
        local r = Sunset:RY(8)
        local sx, sy = x + r, cy + Sunset:RY(1)
        draw.RoundedBox(r, sx - r, sy - r, r * 2, r * 2, C.Acc2)
        surface.SetDrawColor(C.Bar)
        surface.DrawRect(sx - r - 1, sy + r * 0.15, r * 2 + 2, math.max(1, r * 0.22))
        surface.DrawRect(sx - r - 1, sy + r * 0.55, r * 2 + 2, math.max(1, r * 0.25))
        surface.DrawRect(sx - r - 1, sy + r * 0.95, r * 2 + 2, r)
        x = x + r * 2 + Sunset:RX(10)
    end

    -- Partie droite : compteur puis pastille
    local xRight = w - Sunset:RX(14)
    local iSel, iTotal = 0, 0
    for i, v in ipairs(self.tContentsPanel) do
        if Selectable(v) then
            iTotal = iTotal + 1
            if i == self.iSelected then iSel = iTotal end
        end
    end
    local sCount = ("%i / %i"):format(iSel, iTotal)
    surface.SetFont(F("Bold", 14))
    local cw = surface.GetTextSize(sCount)
    draw.SimpleText(sCount, F("Bold", 14), xRight, cy, C.Muted, 2, 1)
    xRight = xRight - cw - Sunset:RX(10)

    if self.sChip then
        xRight = xRight - Pill(Upper(self.sChip), xRight, cy, self.cChip or C.Red, C.TxtSel, F("Bold", 13)) - Sunset:RX(10)
    end

    -- Chemin : « MENU › OPTIONS », la dernière partie en orange
    local tPath = self.tPath or { self.sPanelTitle or "" }
    local sFont = F("Bold", 15)
    surface.SetFont(sFont)
    local iSepW = Sunset:RX(16)
    local iFirst = 1
    local function width(i0)
        local tot = 0
        for i = i0, #tPath do
            tot = tot + surface.GetTextSize(Upper(tPath[i])) + (i > i0 and iSepW or 0)
        end
        return tot
    end
    while iFirst < #tPath and width(iFirst) > (xRight - x) do iFirst = iFirst + 1 end

    for i = iFirst, #tPath do
        local s = Upper(tPath[i])
        local bLast = (i == #tPath)
        local tw = surface.GetTextSize(s)
        draw.SimpleText(s, sFont, x, cy, bLast and C.Acc1 or C.Muted, 0, 1)
        x = x + tw
        if not bLast then
            Triangle(x + iSepW / 2, cy, Sunset:RY(7), "r", C.Muted)
            x = x + iSepW
        end
    end

    if isfunction(self.CustomHeaderPaint) then
        self:CustomHeaderPaint(w, h)
    end

end

function PANEL:GetDescription()

    local tFlash = self.tFlash
    if tFlash then
        if tFlash.fEnd > CurTime() then return tFlash.sText, tFlash.bOk end
        self.tFlash = nil
    end

    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow and v.tRow.sDesc then
        local s = Resolve(v.tRow.sDesc, v)
        if s and s ~= "" then return s, false end
    end

    if self.sDescription and self.sDescription ~= "" then
        return self.sDescription, false
    end

end

function PANEL:GetKeys()

    local t = { { "ud", "Naviguer" } }
    local v = self.tContentsPanel[self.iSelected]
    local tRow = IsValid(v) and v.tRow
    local bRight = tRow and tRow.fcRight and tRow.sType == "button"

    if IsValid(v) and v.fcLeftRight and not bRight then
        t[#t + 1] = { "lr", (tRow and tRow.sLRLabel) or ((tRow and tRow.sType == "slider") and "Régler" or "Changer") }
    end

    local bAction = IsValid(v) and (not tRow or tRow.fcAction or tRow.sType == "toggle" or tRow.sType == "choice")
    if bAction and not (tRow and tRow.fcDisabled and tRow.fcDisabled(v)) then
        t[#t + 1] = { "Entrée", (tRow and Resolve(tRow.sEnterLabel, v)) or "Valider" }
    end

    if bRight then
        t[#t + 1] = { "r", Resolve(tRow.sRightLabel, v) or "Plus" }
    end

    if self.iSelectedOnglet ~= 0 then
        t[#t + 1] = { "Effacer", "Retour" }
    end
    if self.sCloseKey then
        t[#t + 1] = { self.sCloseKey, "Fermer" }
    end

    return t

end

-- Mise en page : barre de titre, liste, phrase d'aide, touches
-- Panneau à droite : celui de la ligne choisie, sinon celui de la page
function PANEL:GetSidePainter()
    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow and v.tRow.fcSide then return v.tRow.fcSide, v end
    return self.fcSide
end

function PANEL:ThinkSide()

    local fcSide = self:GetSidePainter()
    local vSide = self.vSide

    if not fcSide then
        if IsValid(vSide) and vSide:IsVisible() then vSide:SetVisible(false) end
        return
    end

    if not IsValid(vSide) then
        vSide = vgui.Create("DPanel")
        vSide:SetMouseInputEnabled(false)
        vSide:SetKeyboardInputEnabled(false)
        vSide:SetTall(Sunset:RY(200))
        vSide.Paint = function(pnl, w, h)
            if not IsValid(self) then return end
            local fc, vRow = self:GetSidePainter()
            if not fc then return end
            draw.RoundedBox(0, 0, 0, w, h, C.Block)
            Sunset.vGTAPaintPanel = pnl
            pnl.iWant = fc(w, h, vRow, self)
            Sunset.vGTAPaintPanel = nil
        end
        self.vSide = vSide
    end

    if vSide.iWant and vSide.iWant > 0 and vSide:GetTall() ~= vSide.iWant then
        vSide:SetTall(vSide.iWant)
    end
    vSide:SetPos(self:GetX() + self:GetWide() + Sunset:RX(14), self:GetY() + Sunset:RY(40))
    if vSide:GetWide() ~= Sunset:RX(340) then vSide:SetWide(Sunset:RX(340)) end
    if vSide:GetAlpha() ~= self:GetAlpha() then vSide:SetAlpha(self:GetAlpha()) end
    if not vSide:IsVisible() then vSide:SetVisible(true) end

end

function PANEL:OnRemove()
    if IsValid(self.vSide) then self.vSide:Remove() end
    if isfunction(self.fcOnRemove) then self.fcOnRemove(self) end
end

function PANEL:Think()

    if self.fcPageThink then
        self.fcPageThink(self)
        if not IsValid(self) then return end
    end

    local v = self.tContentsPanel[self.iSelected]
    if #self.tContentsPanel > 0 and not Selectable(v) and not self.bNoSelectable then
        -- Aucune ligne choisissable : on ne recherche plus à chaque image
        self.bNoSelectable = not self:MoveSelection(1)
    end

    self:ThinkSide()

    local iHeader = Sunset:RY(40)
    local iGap = Sunset:RY(8)
    local iKeys = Sunset:RY(34)
    local w = self:GetWide()

    -- Hauteur de la liste : tout, ou ce qui tient à l'écran
    local iRows = 0
    for _, p in ipairs(self.tContentsPanel) do
        if IsValid(p) then iRows = iRows + p:GetTall() end
    end
    local iMaxList = math.max(Sunset:RY(152), math.min(Sunset:RY(570), ScrH() - self:GetY() - iHeader - Sunset:RY(190)))
    local iList = math.min(iRows, iMaxList)
    self.bMore = iRows > iList
    local iMore = self.bMore and Sunset:RY(24) or 0

    -- Phrase d'aide
    local sDesc, bOk = self:GetDescription()
    local iDesc = 0
    if sDesc then
        local tLines = Wrap(sDesc, F("Medium", 15), w - Sunset:RX(28))
        self.tDescLines = tLines
        iDesc = iGap + Sunset:RY(20) + #tLines * Sunset:RY(19)
    else
        self.tDescLines = nil
    end
    self.bDescOk = bOk

    self.vHeader:SetPos(0, 0)
    self.vHeader:SetSize(w, iHeader)

    if self.vScroll:GetTall() ~= iList or self.vScroll:GetWide() ~= w then
        self.vScroll:SetPos(0, iHeader)
        self.vScroll:SetSize(w, iList)
    end

    self.iListBottom = iHeader + iList
    self.iMoreH = iMore
    self.iDescH = iDesc

    local iTall = iHeader + iList + iMore + iDesc + iGap + iKeys
    if self:GetTall() ~= iTall then self:SetTall(iTall) end
    self.iTallPanel = iTall

end

function PANEL:Paint(w, h)

    -- Fond de la liste
    local iTop = Sunset:RY(40)
    local iBottom = self.iListBottom or iTop
    if iBottom > iTop then
        draw.RoundedBox(0, 0, iTop, w, iBottom - iTop, C.Row)
    end

    local y = iBottom

    -- « ▼ 4 de plus » quand la liste dépasse
    if self.bMore and (self.iMoreH or 0) > 0 then
        local iHidden = 0
        local iScroll = self.vScroll:GetVBar():GetScroll()
        local iVisibleBottom = iScroll + self.vScroll:GetTall()
        for _, p in ipairs(self.tContentsPanel) do
            if IsValid(p) and not p.bIsCategory and p:GetY() + p:GetTall() / 2 > iVisibleBottom then
                iHidden = iHidden + 1
            end
        end
        draw.RoundedBox(0, 0, y, w, self.iMoreH, C.Bar)
        local cy = y + self.iMoreH / 2
        if iHidden > 0 then
            local sText = iHidden .. " de plus"
            surface.SetFont(F("Medium", 14))
            local tw = surface.GetTextSize(sText)
            Triangle(w / 2 - tw / 2 - Sunset:RX(8), cy, Sunset:RY(7), "d", C.Muted)
            draw.SimpleText(sText, F("Medium", 14), w / 2 + Sunset:RX(4), cy, C.Muted, 1, 1)
        else
            Triangle(w / 2, cy, Sunset:RY(7), "u", C.Muted)
        end
        y = y + self.iMoreH
    end

    -- Phrase d'aide
    if self.tDescLines and (self.iDescH or 0) > 0 then
        y = y + Sunset:RY(8)
        local iH = self.iDescH - Sunset:RY(8)
        draw.RoundedBox(0, 0, y, w, iH, C.Bar)
        surface.SetDrawColor(self.bDescOk and C.Green or C.Acc2)
        surface.DrawRect(0, y, w, math.max(2, Sunset:RY(2)))
        local ly = y + Sunset:RY(11)
        for _, sLine in ipairs(self.tDescLines) do
            draw.SimpleText(sLine, F("Medium", 15), Sunset:RX(14), ly, self.bDescOk and Color(217, 251, 239) or Color(201, 205, 230), 0, 0)
            ly = ly + Sunset:RY(19)
        end
        y = y + iH
    end

    -- Rappel des touches
    y = y + Sunset:RY(8)
    local iKeys = h - y
    if iKeys > 0 then
        draw.RoundedBox(0, 0, y, w, iKeys, C.Row)
        local x = Sunset:RX(10)
        local cy = y + iKeys / 2
        for _, k in ipairs(self:GetKeys()) do
            local kw = KeyCap(x, cy, k[1])
            x = x + kw + Sunset:RX(6)
            surface.SetFont(F("Medium", 14))
            local tw = surface.GetTextSize(k[2])
            if x + tw > w - Sunset:RX(6) then break end
            draw.SimpleText(k[2], F("Medium", 14), x, cy, C.Txt, 0, 1)
            x = x + tw + Sunset:RX(12)
        end
    end

    if isfunction(self.CustomPaint) then
        self:CustomPaint(w, h)
    end

end

-- ---------------------------------------------------------------------------
-- Ouverture / fermeture
-- ---------------------------------------------------------------------------
function PANEL:CustomRemove()

    if not self.bAnimClose then
        return self:Remove()
    end

    if self.bClosing then return end
    self.bClosing = true
    self:AlphaTo(0, 0.25, 0, function() if IsValid(self) then self:Remove() end end)

end

PANEL.CustomClose = PANEL.CustomRemove

function PANEL:ActiveOpenAnim(bActive, iDuration)
    if bActive then
        self:SetAlpha(0)
        self:AlphaTo(255, iDuration or 0.3, 0)
    end
end

function PANEL:ActiveCloseAnim(bActive)
    self.bAnimClose = bActive
end

function PANEL:SetPreviousOnglet(fcAction)
    self.fcPreviousOnglet = fcAction
end

function PANEL:CustomPaint(w, h) end
function PANEL:CustomHeaderPaint(w, h) end

vgui.Register("Sunset:GTAMenu", PANEL, "EditablePanel")


-- ===========================================================================
-- Fenêtre de saisie au style des menus (12/12/2026), pour « Ouvrir un ticket ».
--   Sunset:GTAPrompt({
--       sTitle       = "Ouvrir un ticket",      -- barre de titre (avec le logo)
--       sQuestion    = "...",                   -- ligne blanche au-dessus de la case
--       sHelp        = "...",                   -- ligne grise sous la question
--       sPlaceholder = "...",                   -- texte gris dans la case vide
--       sInfo        = "...",                   -- cadre du bas (comme la description des menus)
--       sEmpty       = "...",                   -- message si on valide une case vide
--       iMaxLen      = 100,                     -- caractères au plus
--       fcDone       = function(sText) end,     -- Entrée : la fenêtre se ferme puis fcDone
--   })
-- On écrit directement (la case a le clavier), Entrée valide, Échap ferme.
-- Elle prend la place du menu F6 / F7 ouvert (même endroit à l'écran).
-- ===========================================================================
local function Utf8Len(s)
    local n = 0
    for i = 1, #s do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then n = n + 1 end
    end
    return n
end

-- Garde au plus iMax caractères (sans couper un caractère accentué)
local function Utf8Cut(s, iMax)
    local n, i = 0, 1
    while i <= #s do
        local b = string.byte(s, i)
        n = n + 1
        if n > iMax then return string.sub(s, 1, i - 1), true end
        i = i + ((b >= 0xF0 and 4) or (b >= 0xE0 and 3) or (b >= 0xC0 and 2) or 1)
    end
    return s, false
end

function Sunset:GTAPrompt(t)

    if IsValid(Sunset.vGTAPrompt) then Sunset.vGTAPrompt:Remove() end
    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end

    local iMax = t.iMaxLen or 100
    local W = Sunset:RX(460)
    local pad = Sunset:RX(16)
    local iHeadH = Sunset:RY(40)
    local iBodyH = Sunset:RY(142)
    local iGap = Sunset:RY(8)
    local iInfoH = Sunset:RY(60)
    local iKeysH = Sunset:RY(36)
    local iBoxY = iHeadH + Sunset:RY(58)
    local iBoxH = Sunset:RY(44)

    local v = vgui.Create("EditablePanel")
    v:SetSize(W, iHeadH + iBodyH + iGap + iInfoH + iGap + iKeysH)
    v:SetPos(Sunset:RX(50), Sunset:RY(50))
    v:MakePopup()
    v:SetAlpha(0)
    v:AlphaTo(255, 0.2, 0)
    Sunset.vGTAPrompt = v

    -- Échap : fermée par le kit SunsetUI (sinon, dès que le menu du jeu s'ouvre)
    function v:Close()
        if self.bClosing then return end
        self.bClosing = true
        self:AlphaTo(0, 0.2, 0, function() if IsValid(self) then self:Remove() end end)
    end
    if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(v) end
    function v:OnRemove()
        if SunsetUI and SunsetUI.PopMenu then SunsetUI.PopMenu(self) end
    end
    function v:Think()
        if gui.IsGameUIVisible() and not self.bClosing then self:Remove() end
    end

    local e = vgui.Create("DTextEntry", v)

    v.Paint = function(pnl, w, h)

        -- Barre de titre : logo, trait, titre
        draw.RoundedBox(0, 0, 0, w, iHeadH, C.Bar)
        local x = Sunset:RX(14)
        local cy = iHeadH / 2
        local iLogoW = DrawLogo(x, cy, Sunset:RY(24))
        if iLogoW then
            x = x + iLogoW + Sunset:RX(10)
            surface.SetDrawColor(C.Line)
            surface.DrawRect(x, cy - Sunset:RY(8), 1, Sunset:RY(16))
            x = x + Sunset:RX(10)
        end
        draw.SimpleText(Upper(t.sTitle or ""), F("Bold", 15), x, cy, C.Acc1, 0, 1)

        -- Question, aide, case de texte, compteur
        local y = iHeadH
        draw.RoundedBox(0, 0, y, w, iBodyH, C.Block)
        draw.SimpleText(t.sQuestion or "", F("Medium", 18), pad, y + Sunset:RY(20), C.Txt, 0, 1)
        draw.SimpleText(t.sHelp or "", F("Medium", 14), pad, y + Sunset:RY(42), C.Muted, 0, 1)

        local bFocus = IsValid(e) and e:HasFocus()
        draw.RoundedBox(4, pad, iBoxY, w - pad * 2, iBoxH, C.Row)
        surface.SetDrawColor(bFocus and C.Acc2 or C.Line)
        surface.DrawOutlinedRect(pad, iBoxY, w - pad * 2, iBoxH, 1)

        local n = IsValid(e) and Utf8Len(e:GetText() or "") or 0
        local cCount = (n >= iMax and C.Red) or (n >= iMax - 10 and C.Acc1) or C.Muted
        draw.SimpleText(("%i / %i"):format(n, iMax), F("Medium", 14), w - pad, iBoxY + iBoxH + Sunset:RY(14), cCount, 2, 1)

        -- Cadre d'info, en rouge après une erreur
        y = y + iBodyH + iGap
        local bErr = pnl.sErr ~= nil
        draw.RoundedBox(0, 0, y, w, iInfoH, C.Bar)
        surface.SetDrawColor(bErr and C.Red or C.Acc2)
        surface.DrawRect(0, y, w, math.max(2, Sunset:RY(2)))
        local ly = y + Sunset:RY(11)
        for i, sLine in ipairs(Wrap(pnl.sErr or t.sInfo or "", F("Medium", 15), w - Sunset:RX(28))) do
            if i > 2 then break end
            draw.SimpleText(sLine, F("Medium", 15), Sunset:RX(14), ly, bErr and Color(255, 190, 196) or Color(201, 205, 230), 0, 0)
            ly = ly + Sunset:RY(19)
        end

        -- Touches
        y = y + iInfoH + iGap
        draw.RoundedBox(0, 0, y, w, h - y, C.Row)
        local kx = Sunset:RX(10)
        local kcy = y + (h - y) / 2
        for _, k in ipairs({ { "Entrée", "Envoyer" }, { "Échap", "Annuler" } }) do
            kx = kx + KeyCap(kx, kcy, k[1]) + Sunset:RX(6)
            surface.SetFont(F("Medium", 14))
            draw.SimpleText(k[2], F("Medium", 14), kx, kcy, C.Txt, 0, 1)
            kx = kx + surface.GetTextSize(k[2]) + Sunset:RX(12)
        end

    end

    -- La case : on écrit directement dedans
    e:SetPos(pad + Sunset:RX(10), iBoxY + 2)
    e:SetSize(W - pad * 2 - Sunset:RX(20), iBoxH - 4)
    e:SetFont(F("Medium", 18))
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(pnl, w, h)
        pnl:DrawTextEntryText(C.Txt, C.Acc2, C.Txt)
        if pnl:GetText() == "" then
            draw.SimpleText(t.sPlaceholder or "", pnl:GetFont(), 3, h / 2, C.Muted, 0, 1)
        end
    end
    -- Plus de place : la touche est refusée (true = bloquée)
    e.AllowInput = function(pnl, sChar)
        return Utf8Len(pnl:GetText() or "") >= iMax
    end
    -- Un collage trop long est coupé
    e.OnValueChange = function(pnl, s)
        local sCut, bCut = Utf8Cut(s or "", iMax)
        if bCut then
            pnl:SetText(sCut)
            pnl:SetCaretPos(Utf8Len(sCut))
        end
        v.sErr = nil
    end
    e.OnEnter = function(pnl)
        if v.bClosing then return end
        local sText = string.Trim(pnl:GetText() or "")
        if sText == "" then
            v.sErr = t.sEmpty or "Écris d'abord ton message."
            surface.PlaySound("buttons/button10.wav")
            pnl:RequestFocus()
            return
        end
        surface.PlaySound("buttons/lightswitch2.wav")
        v:Close()
        if t.fcDone then t.fcDone(sText) end
    end
    e:RequestFocus()

    return v

end

