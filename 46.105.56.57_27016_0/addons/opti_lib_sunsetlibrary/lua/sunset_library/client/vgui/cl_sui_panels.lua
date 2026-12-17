-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/vgui/cl_sui_panels.lua
--[[---------------------------------------------------------------------------
    Sunset UI - panneaux VGUI du kit (cf. client/cl_sui.lua)

    Construction type d'un menu :

        local vMenu, vWin = SunsetUI.CreateMenu({ w = 72, h = 46, iToggleKey = KEY_F4 })
        local vBtn = vWin:Add("SUI.Button")
        vBtn:SetLabel("Valider") vBtn:SetIcon("check") vBtn:SetStyle("accent")
        function vBtn:DoClick() ... end

    Panneaux :
        SUI.Menu      popup plein écran assombri (Échap / clic dehors / touche = fermer)
        SUI.Window    fenêtre arrondie dégradée (opaque)
        SUI.Button    styles : accent | ghost | danger | success | flat | icon | close
        SUI.SideTab   onglet de barre latérale (icône, texte, compteur, état actif)
        SUI.Chip      pastille de filtre (texte + compteur)
        SUI.Entry     champ de texte (placeholder, icône, longueur max, multi-ligne)
        SUI.Scroll    DScrollPanel avec barre fine
        SUI.Grid      grille à colonnes fixes (hauteur auto)
        SUI.Section   bloc repliable (en-tête cliquable + contenu : :GetBody())
        SUI.Card      carte avec en-tête optionnel (icône, titre, pastille)
        SUI.Image     image distante / Material, mode contain ou cover
    Fonctions :
        SunsetUI.CreateMenu(t)                 -> vMenu, vWindow
        SunsetUI.Modal(vParent, w, h, t)       -> vCard, vOverlay   (popup interne)
        SunsetUI.Toast(vParent, sText, fDur)
        SunsetUI.Avatar(vParent, iSize, sID64, sName)
        SunsetUI.DrawEmpty(x, y, w, h, sIcon, sTitle, sSub, bOk)
        SunsetUI.EmptyPanel(vParent, sIcon, sTitle, sSub, bOk)
        SunsetUI.Label(vParent, sText, sWeight, fRem, cColor, bWrap)
        SunsetUI.Container(vParent)            panel vide sans fond
---------------------------------------------------------------------------]]

local SUI = SunsetUI
local C = SUI.Col

-- Couleurs dérivées (pré-mélangées sur la fenêtre)
local cDangerBg   = Color(59, 32, 54)
local cDangerBgH  = Color(82, 38, 60)
local cDangerLine = Color(124, 52, 72)
local cGreenBg    = Color(22, 62, 64)
local cGreenBgH   = Color(26, 84, 78)
local cGreenLine  = Color(34, 120, 104)
local cToastBg    = Color(18, 22, 46, 248)

-- Champ de saisie actif ? (une touche de fermeture ne doit pas couper la frappe)
local function IsTyping()
    local v = vgui.GetKeyboardFocus()
    return IsValid(v) and v:GetClassName() == "TextEntry"
end
SUI.IsTyping = IsTyping

-- =========================================================================
-- SUI.Menu
-- =========================================================================
local MENU = {}

function MENU:Init()
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self.bCloseOnDim = true
    self.bCloseOnEscape = true
    self.cDim = C.Dim
    self:SetAlpha(0)
    self:AlphaTo(255, 0.15)
    SUI.PushMenu(self)
end

function MENU:Paint(w, h)
    surface.SetDrawColor(self.cDim)
    surface.DrawRect(0, 0, w, h)
end

function MENU:OnMousePressed(iCode)
    if iCode == MOUSE_LEFT and self.bCloseOnDim then self:Close() end
end

-- Touche qui referme le menu (ex : KEY_F4). État brut du clavier : marche
-- quel que soit le panel qui a le focus. On attend d'abord que la touche qui
-- a ouvert le menu soit relâchée.
function MENU:SetToggleKey(iKey)
    self.iToggleKey = iKey
    self.bKeyArmed = false
end

function MENU:Think()
    if self.iToggleKey and not self.bClosing then
        if input.IsKeyDown(self.iToggleKey) then
            if self.bKeyArmed and not IsTyping() then
                self.bKeyArmed = false
                self:Close()
            end
        else
            self.bKeyArmed = true
        end
    end
    if self.OnThink then self:OnThink() end
end

function MENU:Close()
    if self.bClosing then return end
    if self.CanClose and self:CanClose() == false then return end
    self.bClosing = true
    SUI.PopMenu(self)
    if self.OnClose then self:OnClose() end
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self:AlphaTo(0, 0.12, 0, function()
        if IsValid(self) then self:Remove() end
    end)
end

function MENU:OnRemove()
    SUI.PopMenu(self)
    if self.OnRemoved then self:OnRemoved() end
end

vgui.Register("SUI.Menu", MENU, "EditablePanel")

-- =========================================================================
-- SUI.Window
-- =========================================================================
local WINDOW = {}

function WINDOW:Init()
    self.iRadius = SUI.R(1.2)
end

function WINDOW:Paint(w, h)
    SUI.DrawWindow(self.iRadius, 0, 0, w, h)
end

vgui.Register("SUI.Window", WINDOW, "EditablePanel")

--[[
    t = {
        w, h          taille de la fenêtre en rem (défaut 72 x 46)
        iToggleKey    touche qui referme (ex: KEY_F4)
        bKeyboard     false = pas de clavier (le joueur garde ses touches)
        bCloseOnDim   false = clic sur le fond ne ferme pas
        bCloseOnEscape false = Échap ne ferme pas (menu verrouillé)
        cDim          couleur du fond assombri
        bNoWindow     true = pas de fenêtre centrée (vWindow = nil)
    }
]]
function SUI.CreateMenu(t)
    t = t or {}
    local vMenu = vgui.Create("SUI.Menu")
    vMenu:MakePopup()
    vMenu:SetKeyboardInputEnabled(t.bKeyboard ~= false)
    if t.bCloseOnDim == false then vMenu.bCloseOnDim = false end
    if t.bCloseOnEscape == false then vMenu.bCloseOnEscape = false end
    if t.cDim then vMenu.cDim = t.cDim end
    if t.iToggleKey then vMenu:SetToggleKey(t.iToggleKey) end

    if t.bNoWindow then
        if t.bNotice ~= false then SUI.Notice32(vMenu) end
        return vMenu
    end

    local vWin = vMenu:Add("SUI.Window")
    vWin:SetSize(math.min(SUI.R(t.w or 72), ScrW() - SUI.R(1)), math.min(SUI.R(t.h or 46), ScrH() - SUI.R(1)))
    vWin:Center()
    vMenu.vWindow = vWin
    if t.bNotice ~= false then SUI.Notice32(vWin) end
    return vMenu, vWin
end

-- =========================================================================
-- Avertissement "menu 32 bits" : petit bandeau collé sous le panel cible
-- (ou en bas de l'écran si le panel prend tout l'écran). Ne prend ni souris
-- ni clavier, suit la position et le fondu du menu, disparaît avec lui.
--   SunsetUI.Notice32(vAnchor)   à appeler une fois après la création
-- =========================================================================
local cNoticeBg   = Color(36, 27, 14, 235)
local cNoticeLine = Color(120, 86, 34)
local cNoticeTxt  = Color(255, 214, 150)
local sNoticeA    = "Menu simplifié : ton jeu est lancé en 32 bits."
local sNoticeB    = "Lance Garry's Mod en 64 bits pour avoir le menu officiel."

-- Opacité réelle (le fondu se fait souvent sur un parent)
local function ChainAlpha(v)
    local a = 255
    while IsValid(v) do
        a = a * v:GetAlpha() / 255
        v = v:GetParent()
    end
    return a
end

-- Visible seulement si toute la chaîne de parents l'est
local function ChainVisible(v)
    while IsValid(v) do
        if not v:IsVisible() then return false end
        v = v:GetParent()
    end
    return true
end

function SUI.Notice32(vAnchor)
    if not IsValid(vAnchor) or IsValid(vAnchor.vSUINotice) then return end

    local v = vgui.Create("DPanel")
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v:SetDrawOnTop(true)
    vAnchor.vSUINotice = v

    function v:Think()
        if not IsValid(vAnchor) then self:Remove() return end
        local bShow = ChainVisible(vAnchor)
        if self:IsVisible() ~= bShow then self:SetVisible(bShow) end
        if not bShow then return end

        local sFA, sFB = SUI.Font("Bold", 0.72), SUI.Font("Medium", 0.72)
        local wa = SUI.TextSize(sNoticeA, sFA)
        local wb = SUI.TextSize(sNoticeB, sFB)
        local iIco = SUI.R(1)
        local w = SUI.R(0.9) + iIco + SUI.R(0.55) + wa + SUI.R(0.4) + wb + SUI.R(0.9)
        local h = draw.GetFontHeight(sFA) + SUI.R(0.75)
        local iGap = SUI.R(0.6)

        local ax, ay = vAnchor:LocalToScreen(0, 0)
        local aw, ah = vAnchor:GetSize()
        local x = math.Round(ax + (aw - w) / 2)
        local y
        if ay + ah + iGap + h <= ScrH() - SUI.R(0.3) then
            y = ay + ah + iGap                          -- sous la fenêtre
        elseif ay - iGap - h >= SUI.R(0.3) then
            y = ay - iGap - h                           -- au-dessus
        else
            y = ScrH() - h - SUI.R(1.2)                 -- plein écran : en bas
        end
        x = math.Clamp(x, SUI.R(0.3), ScrW() - w - SUI.R(0.3))
        if self.x ~= x or self.y ~= y or self:GetWide() ~= w or self:GetTall() ~= h then
            self:SetPos(x, y)
            self:SetSize(w, h)
        end
        self:SetAlpha(ChainAlpha(vAnchor))
    end

    function v:Paint(w, h)
        SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, cNoticeBg, cNoticeLine)
        local sFA, sFB = SUI.Font("Bold", 0.72), SUI.Font("Medium", 0.72)
        local iIco = SUI.R(1)
        local x = SUI.R(0.9)
        SUI.DrawIcon("alert", x, (h - iIco) / 2, iIco, SUI.Col.Gold)
        x = x + iIco + SUI.R(0.55)
        x = x + draw.SimpleText(sNoticeA, sFA, x, h / 2, cNoticeTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + SUI.R(0.4)
        draw.SimpleText(sNoticeB, sFB, x, h / 2, SUI.Col.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    v:Think()
    return v
end

-- =========================================================================
-- SUI.Button
-- =========================================================================
local BUTTON = {}

function BUTTON:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.sStyle = "accent"
    self.sWeight = "Bold"
    self.fRem = 0.9
    self.fHover = 0
    self.iAlign = TEXT_ALIGN_CENTER
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
end

function BUTTON:SetLabel(s) self.sLabel = tostring(s or "") end
function BUTTON:GetLabel() return self.sLabel end
function BUTTON:SetIcon(s) self.sIcon = s end
function BUTTON:SetStyle(s) self.sStyle = s end
function BUTTON:SetFontSize(fRem) self.fRem = fRem end
function BUTTON:SetWeight(s) self.sWeight = s end
function BUTTON:SetRadius(i) self.iRadius = i end
function BUTTON:SetAlign(i) self.iAlign = i end          -- TEXT_ALIGN_LEFT / CENTER
function BUTTON:SetHoverSound(b) self.bHoverSound = b end
function BUTTON:SetClickSound(b) self.bNoClickSound = (b == false) end

-- Largeur idéale (texte + icône + marges)
function BUTTON:GetContentWide()
    local sFont = SUI.Font(self.sWeight, self.fRem)
    local tw, th = SUI.TextSize(self.sLabel, sFont)
    local iw = self.sIcon and math.Round(th * 1.05) or 0
    local gap = (self.sIcon and self.sLabel ~= "") and SUI.R(0.5) or 0
    return tw + iw + gap + SUI.R(1.1) * 2
end

function BUTTON:SizeToLabel()
    self:SetWide(self:GetContentWide())
end

function BUTTON:OnCursorEntered()
    if self.bHoverSound and self:IsEnabled() then SUI.Sound("hover") end
end

function BUTTON:OnDepressed()
    if self:IsEnabled() and not self.bNoClickSound then SUI.Sound("click") end
end

function BUTTON:Paint(w, h)
    local bOn = self:IsEnabled()
    self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
    local f = self.fHover
    local r = self.iRadius or SUI.R(0.7)
    local s = self.sStyle
    local cTxt = C.White

    if s == "accent" then
        SUI.Accent(r, 0, 0, w, h, nil, bOn and 255 or 110)
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 30 * f)) end
        cTxt = bOn and C.White or SUI.Alpha(C.White, 150)
    elseif s == "ghost" or s == "icon" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.Card2O, C.HoverO, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine))
        cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
    elseif s == "close" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.Card2O, cDangerBg, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, cDangerLine, self.cTmpLine))
        cTxt = SUI.LerpColor(f, C.Muted, C.Red, self.cTmpTxt)
    elseif s == "danger" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cDangerBg, cDangerBgH, self.cTmpBg), cDangerLine)
        cTxt = C.Red
    elseif s == "success" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cGreenBg, cGreenBgH, self.cTmpBg), cGreenLine)
        cTxt = C.Green
    elseif s == "flat" then
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f)) end
        cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
    end

    if not bOn and s ~= "accent" then cTxt = SUI.Alpha(cTxt, 110) end
    if self.cTextOverride then cTxt = self.cTextOverride end

    -- Contenu : icône + texte
    local sFont = SUI.Font(self.sWeight, self.fRem)
    local tw, th = 0, draw.GetFontHeight(sFont)
    if self.sLabel ~= "" then tw = SUI.TextSize(self.sLabel, sFont) end
    local iIco = self.sIcon and math.Round(th * 1.05) or 0
    if (s == "icon" or s == "close") and self.sLabel == "" then iIco = math.Round(math.min(w, h) * 0.45) end
    local gap = (self.sIcon and self.sLabel ~= "") and SUI.R(0.5) or 0
    local iTotal = iIco + gap + tw

    local x = (self.iAlign == TEXT_ALIGN_LEFT) and SUI.R(1) or math.Round((w - iTotal) / 2)
    if self.sIcon then
        SUI.DrawIcon(self.sIcon, x, math.Round((h - iIco) / 2), iIco, cTxt)
        x = x + iIco + gap
    end
    if self.sLabel ~= "" then
        local iMax = w - x - SUI.R(0.6)
        draw.SimpleText(SUI.Ellipsis(self.sLabel, sFont, iMax), sFont, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    return true
end

vgui.Register("SUI.Button", BUTTON, "DButton")

-- =========================================================================
-- SUI.SideTab : onglet de barre latérale
-- =========================================================================
local SIDETAB = {}

function SIDETAB:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.fHover = 0
    self.bActive = false
    self.fRem = 0.92
    self.cTmp = Color(0, 0, 0)
end

function SIDETAB:SetLabel(s) self.sLabel = tostring(s or "") end
function SIDETAB:SetIcon(s) self.sIcon = s end
-- Icônes distantes (imgur de la config) : off = repos, on = survol/actif
function SIDETAB:SetIconURLs(sOff, sOn)
    if isstring(sOff) and sOff ~= "" then
        SUI.WebMaterial(sOff, function(m) if IsValid(self) then self.mOff = m end end)
        SUI.WebMaterial(sOn or sOff, function(m) if IsValid(self) then self.mOn = m end end)
    end
end
function SIDETAB:SetActive(b) self.bActive = b == true end
function SIDETAB:SetCount(n) self.iCount = (tonumber(n) or 0) > 0 and tonumber(n) or nil end
function SIDETAB:SetFontSize(f) self.fRem = f end
function SIDETAB:SetTrailingIcon(s) self.sTrail = s end

function SIDETAB:OnDepressed()
    if not self.bActive then SUI.Sound("click") end
end

function SIDETAB:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local r = SUI.R(0.7)
    local bOn = self.bActive

    if bOn then
        SUI.Accent(r, 0, 0, w, h)
    elseif self.fHover > 0 then
        draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * self.fHover))
    end

    local cTxt = bOn and C.White or SUI.LerpColor(self.fHover, C.Muted, C.Txt, self.cTmp)
    local sFont = SUI.Font("Bold", self.fRem)
    local iIco = SUI.R(1.15)
    local x = SUI.R(0.9)

    local m = (bOn or self.fHover > 0.5) and (self.mOn or self.mOff) or self.mOff
    if m then
        SUI.DrawMaterialContain(m, x, (h - iIco) / 2, iIco, iIco)
    elseif self.sIcon then
        SUI.DrawIcon(self.sIcon, x, (h - iIco) / 2, iIco, cTxt)
    end
    x = x + iIco + SUI.R(0.8)

    local iRight = w - SUI.R(0.9)
    if self.iCount then
        local sCnt = tostring(self.iCount)
        local sF = SUI.Font("Bold", 0.65)
        local cw, ch = SUI.TextSize(sCnt, sF)
        local bw, bh = cw + SUI.R(0.9), ch + SUI.R(0.24)
        draw.RoundedBox(SUI.R(0.5), iRight - bw, (h - bh) / 2, bw, bh, bOn and SUI.Alpha(C.Black, 64) or C.Red)
        draw.SimpleText(sCnt, sF, iRight - bw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        iRight = iRight - bw - SUI.R(0.5)
    elseif self.sTrail then
        local iT = SUI.R(0.8)
        SUI.DrawIcon(self.sTrail, iRight - iT, (h - iT) / 2, iT, SUI.Alpha(cTxt, 90))
        iRight = iRight - iT - SUI.R(0.5)
    end

    draw.SimpleText(SUI.Ellipsis(self.sLabel, sFont, iRight - x), sFont, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return true
end

vgui.Register("SUI.SideTab", SIDETAB, "DButton")

-- =========================================================================
-- SUI.Chip : pastille de filtre
-- =========================================================================
local CHIP = {}

function CHIP:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.fHover = 0
    self.bActive = false
    self.cTmp = Color(0, 0, 0)
    self.cTmp2 = Color(0, 0, 0)
end

function CHIP:SetData(sLabel, iCount)
    self.sLabel = tostring(sLabel or "")
    self.sCount = iCount and tostring(iCount) or nil
    self:SetSize(self:GetContentWide(), SUI.R(1.9))
end
function CHIP:SetActive(b) self.bActive = b == true end
function CHIP:SetIcon(s) self.sIcon = s self:SetWide(self:GetContentWide()) end

function CHIP:GetContentWide()
    local tw = SUI.TextSize(self.sLabel, SUI.Font("Bold", 0.8))
    local cw = self.sCount and (SUI.TextSize(self.sCount, SUI.Font("Bold", 0.68)) + SUI.R(0.4)) or 0
    local iw = self.sIcon and SUI.R(1.3) or 0
    return tw + cw + iw + SUI.R(0.95) * 2
end

function CHIP:OnDepressed()
    SUI.Sound("click")
end

function CHIP:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local r = math.floor(h / 2)
    local cTxt
    if self.bActive then
        SUI.Accent(r, 0, 0, w, h)
        cTxt = C.White
    else
        SUI.BoxStroke(r, 0, 0, w, h, C.CardO, SUI.LerpColor(self.fHover, C.StrokeO, C.Stroke2O, self.cTmp))
        cTxt = SUI.LerpColor(self.fHover, C.Muted, C.Txt, self.cTmp2)
    end

    local x = SUI.R(0.95)
    if self.sIcon then
        local iI = SUI.R(0.9)
        SUI.DrawIcon(self.sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + SUI.R(1.3)
    end
    local sF = SUI.Font("Bold", 0.8)
    local tw = draw.SimpleText(self.sLabel, sF, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if self.sCount then
        draw.SimpleText(self.sCount, SUI.Font("Bold", 0.68), x + tw + SUI.R(0.4), h / 2, SUI.Alpha(cTxt, 165), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return true
end

vgui.Register("SUI.Chip", CHIP, "DButton")

-- =========================================================================
-- SUI.Entry : champ de texte
-- =========================================================================
local ENTRY = {}

function ENTRY:Init()
    self.fRem = 0.85
    self.iPadX = SUI.R(0.8)
    self:DockPadding(self.iPadX, 0, self.iPadX, 0)

    local e = self:Add("DTextEntry")
    e:Dock(FILL)
    e:SetDrawLanguageID(false)
    e:SetPaintBackground(false)
    e:SetFont(SUI.Font("SemiBold", self.fRem))
    e:SetTextColor(C.Txt)
    e:SetCursorColor(C.Acc1)
    e:SetHighlightColor(SUI.Alpha(C.Acc2, 110))
    e:SetUpdateOnType(true)
    self.vEntry = e

    local vSelf = self
    function e:Paint(w, h)
        if self:GetText() == "" and vSelf.sPlaceholder then
            -- même astuce que le skin Derma : texte d'exemple dessiné à la place
            self:SetText(vSelf.sPlaceholder)
            self:DrawTextEntryText(C.Muted2, C.Muted2, C.Acc1)
            self:SetText("")
        else
            self:DrawTextEntryText(C.Txt, SUI.Alpha(C.Acc2, 110), C.Acc1)
        end
    end

    -- true = caractère refusé
    function e:AllowInput(sChar)
        if vSelf.iMaxLen and (utf8.len(self:GetText() or "") or 0) >= vSelf.iMaxLen then
            -- texte sélectionné : la frappe le remplace, on laisse passer
            local iStart, iEnd = self:GetSelectedTextRange()
            if not iStart or iStart == iEnd then return true end
        end
        if vSelf.fnFilter and not vSelf.fnFilter(sChar) then return true end
        return false
    end

    function e:OnValueChange(sValue)
        -- collage trop long : on coupe à la longueur max
        if vSelf.iMaxLen and (utf8.len(sValue) or 0) > vSelf.iMaxLen then
            local iByte = utf8.offset(sValue, vSelf.iMaxLen + 1)
            if iByte then
                sValue = sValue:sub(1, iByte - 1)
                self:SetText(sValue)
                self:SetCaretPos(utf8.len(sValue) or 0)
            end
        end
        if vSelf.OnChange then vSelf:OnChange(sValue) end
    end

    function e:OnEnter(sValue)
        if vSelf.OnEnter then vSelf:OnEnter(sValue) end
    end
end

function ENTRY:SetPlaceholder(s) self.sPlaceholder = s end
function ENTRY:SetIcon(s)
    self.sIcon = s
    self:DockPadding(self.iPadX + (s and SUI.R(1.5) or 0), 0, self.iPadX, 0)
end
function ENTRY:SetMaxLength(i) self.iMaxLen = i end
-- fnFilter(sChar) -> false pour refuser le caractère (ex: chiffres seulement)
function ENTRY:SetFilter(fn) self.fnFilter = fn end
function ENTRY:SetFontSize(f) self.fRem = f self.vEntry:SetFont(SUI.Font("SemiBold", f)) end
function ENTRY:SetValue(s) self.vEntry:SetText(tostring(s or "")) end
function ENTRY:GetValue() return self.vEntry:GetValue() or "" end
function ENTRY:RequestFocus() self.vEntry:RequestFocus() end
function ENTRY:HasFocus() return self.vEntry:HasFocus() end
function ENTRY:SetNumeric(b) self.vEntry:SetNumeric(b) end

function ENTRY:SetMultiline(b)
    self.vEntry:SetMultiline(b)
    self:DockPadding(self.iPadX, SUI.R(0.55), self.iPadX, SUI.R(0.55))
end

-- Clic sur le cadre = focus du champ
function ENTRY:OnMousePressed()
    self.vEntry:RequestFocus()
end

function ENTRY:Paint(w, h)
    local bFocus = self.vEntry:HasFocus()
    local cLine = self.cError or (bFocus and C.Acc2 or C.StrokeO)
    SUI.BoxStroke(SUI.R(0.65), 0, 0, w, h, C.CardO, cLine)
    if self.sIcon then
        local iI = SUI.R(0.95)
        SUI.DrawIcon(self.sIcon, self.iPadX, (h - iI) / 2, iI, C.Muted)
    end
end

-- Liseré rouge (validation) ; nil pour enlever
function ENTRY:SetError(b) self.cError = b and C.Red or nil end

vgui.Register("SUI.Entry", ENTRY, "DPanel")

-- =========================================================================
-- SUI.Scroll : défilement avec barre fine
-- =========================================================================
local SCROLL = {}

function SCROLL:Init()
    local vBar = self:GetVBar()
    vBar:SetWide(SUI.R(0.45))
    vBar:SetHideButtons(true)
    vBar:DockMargin(SUI.R(0.3), 0, 0, 0)
    function vBar:Paint() end
    function vBar.btnGrip:Paint(w, h)
        draw.RoundedBox(math.floor(w / 2), 0, 0, w, h, (self:IsHovered() or self.Depressed) and C.ScrollH or C.Scroll)
    end
end

-- Ajoute un enfant docké en haut (avec marge basse optionnelle, en px)
function SCROLL:AddRow(sClass, iTall, iMarginBottom)
    local v = self:Add(sClass or "DPanel")
    v:Dock(TOP)
    if iTall then v:SetTall(iTall) end
    if iMarginBottom then v:DockMargin(0, 0, 0, iMarginBottom) end
    return v
end

vgui.Register("SUI.Scroll", SCROLL, "DScrollPanel")

-- =========================================================================
-- SUI.Grid : grille à colonnes fixes, la hauteur suit le contenu
-- =========================================================================
local GRID = {}

function GRID:Init()
    self.iCols = 2
    self.iGap = SUI.R(0.7)
    self.iItemH = SUI.R(4)
    self.bSquare = false
    self:SetPaintBackground(false)
end

function GRID:SetColumns(i) self.iCols = math.max(1, i) self:InvalidateLayout() end
function GRID:SetGap(i) self.iGap = i self:InvalidateLayout() end
function GRID:SetItemHeight(i) self.iItemH = i self.bSquare = false self:InvalidateLayout() end
function GRID:SetSquare(b) self.bSquare = b self:InvalidateLayout() end
function GRID:Paint() end

function GRID:PerformLayout(w, h)
    local iCols, iGap = self.iCols, self.iGap
    local iW = math.floor((w - iGap * (iCols - 1)) / iCols)
    local iH = self.bSquare and iW or self.iItemH
    local tChildren = self:GetChildren()
    local n = 0
    for _, v in ipairs(tChildren) do
        if v:IsVisible() then
            local iCol, iRow = n % iCols, math.floor(n / iCols)
            v:SetPos(iCol * (iW + iGap), iRow * (iH + iGap))
            v:SetSize(iW, iH)
            n = n + 1
        end
    end
    local iRows = math.ceil(n / iCols)
    local iWant = iRows > 0 and (iRows * iH + (iRows - 1) * iGap) or 0
    if h ~= iWant then self:SetTall(iWant) end
end

vgui.Register("SUI.Grid", GRID, "DPanel")

-- =========================================================================
-- SUI.Section : bloc repliable (en-tête + contenu)
-- =========================================================================
local SECTION = {}

function SECTION:Init()
    self.bOpen = true
    self.fChev = 0
    self.iPad = SUI.R(0.9)
    self:SetPaintBackground(false)

    local vHead = self:Add("DButton")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3))
    vHead:SetText("")
    vHead:SetCursor("hand")
    vHead.fHover = 0
    local vSelf = self
    function vHead:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
        if self.fHover > 0 then
            draw.RoundedBoxEx(SUI.R(1), 0, 0, w, h, SUI.Alpha(C.White, 6 * self.fHover), true, true, not vSelf.bOpen, not vSelf.bOpen)
        end
        local x = SUI.R(1.1)
        if vSelf.sCount then
            local sF = SUI.Font("Bold", 0.72)
            local cw, ch = SUI.TextSize(vSelf.sCount, sF)
            local bw, bh = cw + SUI.R(1.1), ch + SUI.R(0.36)
            draw.RoundedBox(SUI.R(0.45), x, (h - bh) / 2, bw, bh, C.Card2O)
            draw.SimpleText(vSelf.sCount, sF, x + bw / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + bw + SUI.R(0.7)
        end
        if vSelf.sIcon then
            local iI = SUI.R(1)
            SUI.DrawIcon(vSelf.sIcon, x, (h - iI) / 2, iI, C.Acc2)
            x = x + iI + SUI.R(0.6)
        end
        draw.SimpleText(vSelf.sTitle or "", SUI.Font("Bold", 0.95), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local iC = SUI.R(1)
        SUI.DrawIcon(vSelf.bOpen and "chev" or "chevr", w - SUI.R(1.1) - iC, (h - iC) / 2, iC, C.Muted)
        return true
    end
    function vHead:DoClick()
        SUI.Sound("click")
        vSelf:SetOpen(not vSelf.bOpen)
    end
    self.vHead = vHead

    local vBody = self:Add("DPanel")
    vBody:Dock(TOP)
    vBody:DockPadding(self.iPad, SUI.R(0.2), self.iPad, self.iPad)
    vBody:SetPaintBackground(false)
    function vBody:Paint() end
    function vBody:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end
    self.vBody = vBody
end

function SECTION:SetTitle(s, sCount, sIcon)
    self.sTitle = s
    self.sCount = sCount and tostring(sCount) or nil
    self.sIcon = sIcon
end

function SECTION:GetBody() return self.vBody end

function SECTION:SetOpen(b)
    self.bOpen = b
    self.vBody:SetVisible(b)
    self:InvalidateLayout(true)
    if IsValid(self:GetParent()) then self:GetParent():InvalidateLayout() end
end

function SECTION:PerformLayout()
    local iH = self.vHead:GetTall()
    if self.bOpen then iH = iH + self.vBody:GetTall() end
    if self:GetTall() ~= iH then self:SetTall(iH) end
end

function SECTION:Paint(w, h)
    SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
end

vgui.Register("SUI.Section", SECTION, "DPanel")

-- =========================================================================
-- SUI.Card : carte avec en-tête optionnel
-- =========================================================================
local CARD = {}

function CARD:Init()
    self:SetPaintBackground(false)
    self.iRadius = SUI.R(1)
end

-- En-tête (icône, titre, pastille à droite). Le contenu commence dessous.
function CARD:SetHeader(sIcon, sTitle, sChip)
    self.sIcon, self.sTitle, self.sChip = sIcon, sTitle, sChip and tostring(sChip) or nil
    self.iHeadH = SUI.R(2.9)
    local l, _, r, b = self:GetDockPadding()
    self:DockPadding(l, self.iHeadH + SUI.R(0.6), r, b)
end

function CARD:Paint(w, h)
    SUI.BoxStroke(self.iRadius, 0, 0, w, h, self.cBg or C.CardO, self.cLine or C.StrokeO)
    if not self.iHeadH then return end

    local iH = self.iHeadH
    surface.SetDrawColor(C.StrokeO)
    surface.DrawRect(1, iH, w - 2, 1)

    local x = SUI.R(1)
    if self.sIcon then
        local iI = SUI.R(1)
        SUI.DrawIcon(self.sIcon, x, (iH - iI) / 2, iI, C.Acc2)
        x = x + iI + SUI.R(0.6)
    end
    draw.SimpleText(self.sTitle or "", SUI.Font("Bold", 0.92), x, iH / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if self.sChip then
        local sF = SUI.Font("Bold", 0.68)
        local cw, ch = SUI.TextSize(self.sChip, sF)
        local bw, bh = cw + SUI.R(1.1), ch + SUI.R(0.36)
        draw.RoundedBox(SUI.R(0.5), w - SUI.R(1) - bw, (iH - bh) / 2, bw, bh, C.Card2O)
        draw.SimpleText(self.sChip, sF, w - SUI.R(1) - bw / 2, iH / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("SUI.Card", CARD, "DPanel")

-- =========================================================================
-- SUI.Image : image distante (http, asset://) ou Material
-- =========================================================================
local IMAGE = {}

function IMAGE:Init()
    self:SetMouseInputEnabled(false)
    self.sMode = "contain"
end

function IMAGE:SetURL(sUrl, sMode)
    self.sMode = sMode or self.sMode
    self.mMat = nil
    self.mMat = SUI.WebMaterial(sUrl, function(m)
        if IsValid(self) then self.mMat = m end
    end)
end

function IMAGE:SetMaterial(m, sMode)
    self.sMode = sMode or self.sMode
    self.mMat = m
end

function IMAGE:HasImage() return self.mMat ~= nil end

function IMAGE:Paint(w, h)
    if self.mMat then
        if self.sMode == "cover" then
            SUI.DrawMaterialCover(self.mMat, 0, 0, w, h, self.cTint)
        else
            SUI.DrawMaterialContain(self.mMat, 0, 0, w, h, self.cTint)
        end
    elseif self.PaintFallback then
        self:PaintFallback(w, h)
    end
    return true
end

vgui.Register("SUI.Image", IMAGE, "DPanel")

-- =========================================================================
-- Popup interne (au-dessus de la fenêtre, fond assombri, carte centrée)
--   t.bLocked = true : le clic à côté ne ferme pas
--   vOverlay:Close() pour fermer ; vOverlay.OnClose(self) appelé à la fermeture
-- =========================================================================
function SUI.Modal(vParent, iW, iH, t)
    t = t or {}
    local vOv = vParent:Add("DPanel")
    vOv:SetPos(0, 0)
    vOv:SetSize(vParent:GetWide(), vParent:GetTall())
    vOv:SetAlpha(0)
    vOv:AlphaTo(255, 0.15)
    vOv:MoveToFront()

    local iR = vParent.iRadius or SUI.R(1.2)
    function vOv:Paint(w, h)
        draw.RoundedBox(iR, 0, 0, w, h, C.ModalDim)
    end
    function vOv:OnMousePressed(iCode)
        if iCode == MOUSE_LEFT and not t.bLocked then
            SUI.Sound("click")
            self:Close()
        end
    end
    function vOv:Close()
        if self.bClosing then return end
        self.bClosing = true
        if self.OnClose then self:OnClose() end
        self:SetMouseInputEnabled(false)
        self:AlphaTo(0, 0.12, 0, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    local vCard = vOv:Add("DPanel")
    vCard:SetSize(math.min(iW, vOv:GetWide() - SUI.R(1)), math.min(iH, vOv:GetTall() - SUI.R(1)))
    vCard:Center()
    vCard.iRadius = SUI.R(1.1)
    function vCard:Paint(w, h)
        draw.RoundedBox(self.iRadius, 0, 0, w, h, C.Stroke2O)
        SUI.GradientV(self.iRadius - 1, 1, 1, w - 2, h - 2, C.Modal, C.ModalB)
    end
    function vCard:OnMousePressed() end -- le clic sur la carte ne ferme pas

    vOv.vCard = vCard
    return vCard, vOv
end

-- =========================================================================
-- Toast (message bref en bas du panel parent)
-- =========================================================================
function SUI.Toast(vParent, sText, fDuration, cAccent)
    if not IsValid(vParent) then return end
    if IsValid(vParent.vSUIToast) then vParent.vSUIToast:Remove() end

    local sFont = SUI.Font("Bold", 0.85)
    local tw, th = SUI.TextSize(sText, sFont)
    local v = vParent:Add("DPanel")
    v:SetSize(tw + SUI.R(1.3) * 2, th + SUI.R(1.4))
    v:SetPos((vParent:GetWide() - v:GetWide()) / 2, vParent:GetTall() - v:GetTall() - SUI.R(1.2))
    v:SetMouseInputEnabled(false)
    v:SetAlpha(0)
    v:AlphaTo(255, 0.15)
    v:AlphaTo(0, 0.2, fDuration or 1.6, function()
        if IsValid(v) then v:Remove() end
    end)
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, cToastBg, cAccent or C.Stroke2O)
        draw.SimpleText(sText, sFont, w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    v:MoveToFront()
    vParent.vSUIToast = v
    return v
end

-- =========================================================================
-- Avatar rond : Steam si SteamID64 connu, sinon initiales sur couleur
-- =========================================================================
function SUI.Avatar(vParent, iSize, sID64, sName)
    local v = vParent:Add("DPanel")
    v:SetSize(iSize, iSize)
    v:SetMouseInputEnabled(false)

    local cBg = SUI.HashColor(sName)
    local sIni = SUI.Initials(sName)
    function v:Paint(w, h)
        SUI.Disc(w / 2, h / 2, w / 2, cBg)
        draw.SimpleText(sIni, SUI.Font("Bold", 0.78), w / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if isstring(sID64) and #sID64 == 17 and tonumber(sID64) then
        local vImg = v:Add("Sunset:CercleAvatar")
        vImg:Dock(FILL)
        vImg:SetMouseInputEnabled(false)
        vImg:SetSteamID(sID64, iSize > 64 and 184 or 64)
    elseif IsEntity(sID64) and IsValid(sID64) and sID64:IsPlayer() then
        local vImg = v:Add("Sunset:CercleAvatar")
        vImg:Dock(FILL)
        vImg:SetMouseInputEnabled(false)
        vImg:SetPlayer(sID64, iSize > 64 and 184 or 64)
    end

    return v
end

-- =========================================================================
-- État vide : pastille ronde + icône, titre, sous-titre (centrés)
-- =========================================================================
function SUI.DrawEmpty(x, y, w, h, sIcon, sTitle, sSub, bOk)
    local iD = SUI.R(4.5)
    local sFT, sFS = SUI.Font("Bold", 1.05), SUI.Font("Medium", 0.84)
    local iTotal = iD + SUI.R(1) + draw.GetFontHeight(sFT) + SUI.R(0.3) + draw.GetFontHeight(sFS)
    local cy = y + (h - iTotal) / 2

    SUI.Disc(x + w / 2, cy + iD / 2, iD / 2, C.Card2O)
    local iI = SUI.R(2)
    SUI.DrawIcon(sIcon or "search", x + (w - iI) / 2, cy + (iD - iI) / 2, iI, bOk and C.Green or C.Acc2)
    cy = cy + iD + SUI.R(1)
    draw.SimpleText(sTitle or "", sFT, x + w / 2, cy, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    cy = cy + draw.GetFontHeight(sFT) + SUI.R(0.3)
    draw.SimpleText(sSub or "", sFS, x + w / 2, cy, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Panel d'état vide prêt à docker
function SUI.EmptyPanel(vParent, sIcon, sTitle, sSub, bOk)
    local v = vParent:Add("DPanel")
    v:SetMouseInputEnabled(false)
    function v:Paint(w, h)
        SUI.DrawEmpty(0, 0, w, h, sIcon, sTitle, sSub, bOk)
    end
    return v
end

-- =========================================================================
-- Petits helpers de mise en page
-- =========================================================================

-- DLabel stylé
function SUI.Label(vParent, sText, sWeight, fRem, cColor, bWrap)
    local v = vParent:Add("DLabel")
    v:SetFont(SUI.Font(sWeight or "Medium", fRem or 0.85))
    v:SetTextColor(cColor or C.Txt)
    v:SetText(sText or "")
    v:SetMouseInputEnabled(false)
    if bWrap then
        v:SetWrap(true)
        v:SetAutoStretchVertical(true)
    else
        v:SizeToContents()
    end
    return v
end

-- Panel vide sans fond (conteneur)
function SUI.Container(vParent)
    local v = vParent:Add("DPanel")
    v:SetPaintBackground(false)
    function v:Paint() end
    return v
end

