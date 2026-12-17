-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/client/cl_register_lua.lua
--[[
    MKGunS - Caisse enregistreuse en Lua pur (clients 32 bits)

    Même faux site "années 2000 dans Internet Explorer" que la version DHTML
    (cl_register.lua), dessiné en VGUI : biseaux Windows 98 en rectangles,
    marquee = texte qui défile, rayures du bandeau = polygones précalculés.
    Choisi par MKGunS:OpenRegisterMenu quand SunsetUI.UseLua() (client
    32 bits, ou "sunset_ui_lua 1" pour tester). Pas de palette Sunset ici,
    seules les polices passent par SunsetUI.Font.

    Panier : logique du JS reprise telle quelle (max par article it.max ou
    maxPerItem, quota maxTotalUnits vérifié à la commande, munitions cnt = 0
    hors quota). Commande envoyée comme le pont gmod.Order :
    net MKGunS:Register:Order (Entity, UInt8 nombre <= 32, String id + UInt8 qté).

    /!\ Ce fichier est chargé AVANT la librairie Sunset (ordre des autorun) :
    SunsetUI n'est jamais lu au chargement, seulement à l'ouverture.
]]--

MKGunS = MKGunS or {}

local SUI   -- kit SunsetUI (résolu à l'ouverture)
local fK = 1 -- rem de la page (min(vh/56, vw/96)) / rem du kit

local sClickSound = "garrysmod/ui_click.wav"

-- Couleurs du faux site (créées une fois)
local cSilver  = Color(212, 208, 200)   -- #d4d0c8
local cLight   = Color(255, 255, 255)
local cLight2  = Color(223, 223, 223)   -- #dfdfdf
local cDark    = Color(128, 128, 128)   -- #808080
local cDarker  = Color(64, 64, 64)      -- #404040
local cNavy    = Color(0, 0, 128)       -- #000080
local cBlue2   = Color(16, 132, 208)    -- #1084d0
local cBlack   = Color(0, 0, 0)
local cWhite   = Color(255, 255, 255)
local cLink    = Color(0, 0, 238)       -- #0000EE
local cRed     = Color(204, 0, 0)       -- #CC0000
local cNavBg   = Color(239, 239, 239)   -- #efefef
local cTh      = Color(192, 192, 192)   -- #c0c0c0
local cTdLine  = Color(160, 160, 160)   -- #a0a0a0
local cAlt     = Color(242, 242, 242)   -- #f2f2f2
local cCart    = Color(255, 255, 204)   -- #ffffcc
local cDotted  = Color(176, 176, 176)   -- trait des lignes du panier (pointillés simplifiés)
local cGold    = Color(255, 215, 0)     -- #ffd700
local cFoot    = Color(85, 85, 85)      -- #555
local cCounter = Color(0, 255, 0)
local cDim     = Color(0, 0, 0, 115)    -- rgba(0,0,0,.45)
local cShadow  = Color(0, 0, 0, 89)     -- rgba(0,0,0,.35)

-- Polices (tailles en rem de la page, converties par fK)
local tFontDefs = {
    title  = { "Bold", 2.1 },     -- nom du site
    bar    = { "Bold", 0.85 },    -- barre de titre, en-têtes, liens actifs, marquee, bandeau
    ui     = { "Medium", 0.8 },   -- menus, adresse, boutons, liens
    body   = { "Medium", 0.92 },  -- cellules, slogan
    bodyb  = { "Bold", 0.92 },    -- prix, quantités, TOTAL
    big    = { "Bold", 0.95 },    -- gros bouton, total
    small  = { "Medium", 0.72 },  -- pied de page
    smallb = { "Bold", 0.72 },    -- compteur, boutons de fenêtre
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SUI.Font(t[1], t[2] * fK)
    tFontCache[sKey] = sFont
    return sFont
end

local function E(n) return SUI.R(n * fK) end
local function FH(sKey) return draw.GetFontHeight(F(sKey)) end

local function Snd() surface.PlaySound(sClickSound) end

-- Prix : préfixe + virgules de milliers (fmt du JS)
local function Fmt(sPrefix, n)
    local s = tostring(n)
    local sSign, sInt, sRest = s:match("^(%-?)(%d+)(.*)$")
    if not sInt then return sPrefix .. s end
    sInt = sInt:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if sInt:sub(1, 1) == "," then sInt = sInt:sub(2) end
    return sPrefix .. sSign .. sInt .. sRest
end

-- Biseau Windows 98 (2 px) : relief (outset) ou creux (inset)
local function Bevel(x, y, w, h, bInset)
    local cA, cB, cC, cD = cLight, cBlack, cLight2, cDark
    if bInset then cA, cB, cC, cD = cDark, cLight, cDarker, cLight2 end
    surface.SetDrawColor(cA)
    surface.DrawRect(x, y, w - 1, 1)
    surface.DrawRect(x, y, 1, h - 1)
    surface.SetDrawColor(cB)
    surface.DrawRect(x, y + h - 1, w, 1)
    surface.DrawRect(x + w - 1, y, 1, h)
    surface.SetDrawColor(cC)
    surface.DrawRect(x + 1, y + 1, w - 3, 1)
    surface.DrawRect(x + 1, y + 1, 1, h - 3)
    surface.SetDrawColor(cD)
    surface.DrawRect(x + 1, y + h - 2, w - 2, 1)
    surface.DrawRect(x + w - 2, y + 1, 1, h - 2)
end

-- Bouton gris biseauté (creux quand on appuie)
local function W98Button(vParent, sLabel, sFont, sIcon)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.sLabel, v.sFont, v.sIcon = sLabel, sFont or "ui", sIcon
    local iIco = sIcon and math.Round(FH(v.sFont) * 0.9) or 0
    local iGap = sIcon and E(0.3) or 0
    v:SetSize(SUI.TextSize(sLabel, F(v.sFont)) + iIco + iGap + E(0.6) * 2 + 4, FH(v.sFont) + E(0.15) * 2 + 4)
    function v:Paint(w, h)
        local bDown = self:IsDown()
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, bDown)
        local o = bDown and 1 or 0
        local sF = F(self.sFont)
        local tw = SUI.TextSize(self.sLabel, sF)
        local x = math.floor((w - tw - iIco - iGap) / 2) + o
        if self.sIcon then
            SUI.DrawIcon(self.sIcon, x, math.floor((h - iIco) / 2) + o, iIco, cBlack)
            x = x + iIco + iGap
        end
        draw.SimpleText(self.sLabel, sF, x, h / 2 + o, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    return v
end

-- Lien texte cliquable ([-] [+] [X])
local function TextLink(vParent, sText, cColor, fnClick)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v:SetSize(SUI.TextSize(sText, F("bodyb")), FH("bodyb"))
    function v:Paint(w, h)
        draw.SimpleText(sText, F("bodyb"), 0, h / 2, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    v.DoClick = fnClick
    return v
end

-- Pile verticale : enfants (tRows, dans l'ordre) empilés à la largeur du
-- panel ; la hauteur d'une ligne vient de :GetRowH(w) ou de sa taille.
local function Stack(vParent)
    local v = vParent:Add("DPanel")
    v.tRows = {}
    function v:AddRow(vRow) self.tRows[#self.tRows + 1] = vRow return vRow end
    function v:Reset()
        for _, vRow in ipairs(self.tRows) do if IsValid(vRow) then vRow:Remove() end end
        self.tRows = {}
    end
    function v:PerformLayout(w)
        local y = 0
        for _, vRow in ipairs(self.tRows) do
            if IsValid(vRow) and vRow:IsVisible() then
                local h = vRow.GetRowH and vRow:GetRowH(w) or vRow:GetTall()
                vRow:SetPos(0, y)
                vRow:SetSize(w, h)
                y = y + h
            end
        end
        if self:GetTall() ~= y then self:SetTall(y) end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Envoi de la commande : identique au pont gmod.Order de cl_register.lua
-- ---------------------------------------------------------------------------
local function SendOrder(tLines)
    local eRegister = MKGunS.tRegisterUI.eEntity
    if not IsValid(eRegister) then return end

    local iCount = math.min(#tLines, 32)

    net.Start("MKGunS:Register:Order")
        net.WriteEntity(eRegister)
        net.WriteUInt(iCount, 8)
        for i = 1, iCount do
            local t = tLines[i]
            net.WriteString(tostring(t.id or ""))
            net.WriteUInt(math.Clamp(math.floor(tonumber(t.qty) or 0), 0, 255), 8)
        end
    net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
function MKGunS:OpenRegisterMenuLua(eEntity, sPayload)

    SUI = SunsetUI
    if not SUI then return end

    local DATA = util.JSONToTable(tostring(sPayload or ""))
    if not istable(DATA) then return end
    DATA.cats = istable(DATA.cats) and DATA.cats or {}
    DATA.items = istable(DATA.items) and DATA.items or {}
    local sPrefix = tostring(DATA.moneyPrefix or "")

    local tUI = self.tRegisterUI
    tUI.eEntity = eEntity

    fK = math.min(ScrH() / 56, ScrW() / 96) / math.min(ScrH() / 52, ScrW() / 82)
    tFontCache = {}

    -- Catalogue (itemById du JS : premier article de cet id)
    local tById = {}
    for _, it in ipairs(DATA.items) do
        if istable(it) then
            it.id = tostring(it.id or "")
            it.sName = tostring(it.name or "")
            it.sPrice = Fmt(sPrefix, it.price)
            if tById[it.id] == nil then tById[it.id] = it end
        end
    end

    local tCart, tOrder = {}, {}  -- id -> quantité ; ordre d'insertion (objet JS)
    local sCur = "ALL"
    local ctx = {}

    -- ----- Fenêtre -----
    local vMenu = SUI.CreateMenu({ bNoWindow = true, bCloseOnDim = false, cDim = cDim })
    vMenu.bSUI = true
    tUI.vFrame = vMenu
    tUI.vHTML = nil

    local vWin = vMenu:Add("DPanel")
    vWin:SetSize(math.min(E(66), ScrW() - SUI.R(1)), math.min(E(48), ScrH() - SUI.R(1)))
    vWin:Center()
    vWin:DockPadding(2, 2, 2, 2)
    function vWin:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, false)
    end
    function vWin:OnMousePressed() end -- le clic dans la fenêtre ne remonte pas au fond

    local iShadow = E(0.4)
    function vMenu:Paint(w, h)
        surface.SetDrawColor(self.cDim)
        surface.DrawRect(0, 0, w, h)
        local x, y = vWin:GetPos()
        surface.SetDrawColor(cShadow)
        surface.DrawRect(x + iShadow, y + iShadow, vWin:GetWide(), vWin:GetTall())
    end

    local function Close()
        Snd()
        MKGunS:CloseRegisterMenu()
    end

    -- Ferme si la caisse disparaît ou si on s'éloigne trop ; fin du message d'erreur
    function vMenu:OnThink()
        if self.bClosing then return end
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) or LocalPlayer():GetPos():DistToSqr(eRegister:GetPos()) > MKGunS.Config.Distance3D2D then
            MKGunS:CloseRegisterMenu()
            return
        end
        if ctx.sErr and RealTime() > ctx.fErrUntil then
            ctx.sErr = nil
            ctx.Relayout()
        end
    end
    function vMenu:OnClose()
        if tUI.vFrame == self then
            tUI.vFrame = nil
            tUI.vHTML = nil
            tUI.eEntity = nil
        end
    end
    function vMenu:OnRemoved()
        if tUI.vFrame == self then
            tUI.vFrame = nil
            tUI.vHTML = nil
            tUI.eEntity = nil
        end
    end

    -- Barre de titre
    local vTitle = vWin:Add("DPanel")
    vTitle:Dock(TOP)
    vTitle:SetTall(E(1.7))
    vTitle:DockPadding(E(0.45), math.floor((E(1.7) - E(1.3)) / 2), E(0.25), math.floor((E(1.7) - E(1.3)) / 2))
    local sWinTitle = "Commande fournisseur - Microsoft Internet Explorer"
    function vTitle:Paint(w, h)
        surface.SetDrawColor(cBlue2)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(SUI.Mat.GradL) -- opaque à gauche : bleu marine -> bleu clair
        surface.SetDrawColor(cNavy)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(SUI.Ellipsis(sWinTitle, F("bar"), w - E(4)), F("bar"), E(0.45), h / 2, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for _, s in ipairs({ "X", "_" }) do
        local vBtn = W98Button(vTitle, s, "smallb")
        vBtn:Dock(RIGHT)
        vBtn:SetWide(E(1.3))
        vBtn:DockMargin(E(0.4), 0, 0, 0)
        vBtn.DoClick = Close
    end

    -- Barre de menus
    local tMenus = { "Fichier", "Edition", "Affichage", "Favoris", "Outils", "?" }
    local vMenuBar = vWin:Add("DPanel")
    vMenuBar:Dock(TOP)
    vMenuBar:SetTall(E(1.5))
    function vMenuBar:Paint(w, h)
        local x = E(0.6)
        for _, s in ipairs(tMenus) do
            x = x + draw.SimpleText(s, F("ui"), x, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + E(1)
        end
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Barre d'adresse (OK ferme, comme le HTML)
    local sURL = tostring(DATA.siteURL or "")
    local vAddr = vWin:Add("DPanel")
    vAddr:Dock(TOP)
    vAddr:SetTall(E(1.9))
    local vOK = W98Button(vAddr, "OK", "ui")
    vOK.DoClick = Close
    local iAddrLbl = SUI.TextSize("Adresse", F("ui"))
    function vAddr:PerformLayout(w, h)
        vOK:SetPos(w - E(0.5) - vOK:GetWide(), math.floor((h - 2 - vOK:GetTall()) / 2))
    end
    function vAddr:Paint(w, h)
        local cy = (h - 2) / 2
        draw.SimpleText("Adresse", F("ui"), E(0.5), cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x0 = E(0.5) + iAddrLbl + E(0.5)
        local x1 = vOK:GetX() - E(0.5)
        local bh = FH("ui") + E(0.15) * 2 + 4
        local by = math.floor(cy - bh / 2)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(x0, by, x1 - x0, bh)
        Bevel(x0, by, x1 - x0, bh, true)
        draw.SimpleText(SUI.Ellipsis(sURL, F("ui"), x1 - x0 - E(0.8)), F("ui"), x0 + E(0.4), cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- liseré "groove"
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, h - 2, w, 1)
        surface.SetDrawColor(cLight)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- ----- La page (défilement, barre grise biseautée) -----
    local vPage = vWin:Add("DScrollPanel")
    vPage:Dock(FILL)
    function vPage:Paint(w, h)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(0, 0, w, h)
    end
    local vBar = vPage:GetVBar()
    vBar:SetWide(E(1))
    vBar:SetHideButtons(true)
    function vBar:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
    end
    function vBar.btnGrip:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, false)
    end

    local vBody = vPage:Add("DPanel")
    vBody:Dock(TOP)
    vBody:DockPadding(E(1), E(0.8), E(1), E(1.4))
    function vBody:Paint() end
    function vBody:PerformLayout()
        local iOld = self:GetTall()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        local iH = self:GetTall() + iB
        self:SetTall(iH)
        if iH ~= iOld then self:InvalidateParent() end
    end

    local function TextPanel(sText, sFont, cColor, iTopMargin)
        local v = vBody:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(FH(sFont))
        v:DockMargin(0, iTopMargin or 0, 0, 0)
        v:SetMouseInputEnabled(false)
        function v:Paint(w, h)
            draw.SimpleText(SUI.Ellipsis(sText, F(sFont), w), F(sFont), w / 2, 0, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        return v
    end

    local sSite = tostring(DATA.siteName or "")
    TextPanel(sSite, "title", cNavy)
    TextPanel(tostring(DATA.siteSlogan or ""), "body", cBlack, E(0.1))

    -- Marquee : le texte entre par la droite et sort par la gauche
    local sMarquee = "*** Bienvenue " .. tostring(DATA.player or "") .. " !!! Promotions toute l'année sur les fusils d'assaut !!! Livraison immédiate en caisse sécurisée !!! ***"
    local fMqStart = RealTime()
    local vMarquee = vBody:Add("DPanel")
    vMarquee:Dock(TOP)
    vMarquee:SetTall(FH("bar"))
    vMarquee:DockMargin(0, E(0.4), 0, E(0.4))
    vMarquee:SetMouseInputEnabled(false)
    function vMarquee:Paint(w, h)
        local tw = SUI.TextSize(sMarquee, F("bar"))
        local x = w - ((RealTime() - fMqStart) * 59) % (w + tw)
        draw.SimpleText(sMarquee, F("bar"), x, 0, cRed, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vHr = vBody:Add("DPanel")
    vHr:Dock(TOP)
    vHr:SetTall(1)
    vHr:DockMargin(0, E(0.1), 0, E(0.5))
    function vHr:Paint(w, h)
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, 0, w, h)
    end

    -- Catégories : "[ Tout ] | [ Cat ] ..." centrées, retour à la ligne si besoin
    local vNav = vBody:Add("DPanel")
    vNav:Dock(TOP)
    vNav:DockMargin(0, E(0.3), 0, E(0.7))
    vNav.tGroups = {}
    local function BuildNav()
        local tGroups = {}
        local tKeys = { "ALL" }
        local tLabels = { "Tout" }
        for _, c in ipairs(DATA.cats) do
            tKeys[#tKeys + 1] = c
            tLabels[#tLabels + 1] = tostring(c)
        end
        for i, sKey in ipairs(tKeys) do
            local bOn = sCur == sKey
            local sLinkFont = bOn and F("bar") or F("ui")
            local sPre = (i > 1 and "| " or "") .. "[ "
            local iPre = SUI.TextSize(sPre, F("ui"))
            local iLink = SUI.TextSize(tLabels[i], sLinkFont)
            local iPost = SUI.TextSize(" ]", F("ui"))
            tGroups[i] = { sKey = sKey, sPre = sPre, sLink = tLabels[i], sLinkFont = sLinkFont, bOn = bOn,
                iPre = iPre, iLink = iLink, iW = iPre + iLink + iPost }
        end
        vNav.tGroups = tGroups
        vNav:InvalidateLayout()
    end
    function vNav:PerformLayout(w)
        local iPad = E(0.4)
        local iLineH = FH("ui") + E(0.2)
        local iSpace = SUI.TextSize(" ", F("ui"))
        local tLines, tLine, x = {}, {}, 0
        for _, g in ipairs(self.tGroups) do
            local iAdd = (#tLine > 0 and iSpace or 0) + g.iW
            if #tLine > 0 and x + iAdd > w - iPad * 2 then
                tLines[#tLines + 1] = { tLine, x }
                tLine, x, iAdd = {}, 0, g.iW
            end
            g.iOff = x + (#tLine > 0 and iSpace or 0)
            tLine[#tLine + 1] = g
            x = x + iAdd
        end
        if #tLine > 0 then tLines[#tLines + 1] = { tLine, x } end
        for i, t in ipairs(tLines) do
            local x0 = math.floor((w - t[2]) / 2)
            for _, g in ipairs(t[1]) do
                g.x = x0 + g.iOff
                g.y = E(0.35) + (i - 1) * iLineH
                g.h = iLineH
            end
        end
        local iH = E(0.35) * 2 + #tLines * iLineH
        if self:GetTall() ~= iH then
            self:SetTall(iH)
            self:InvalidateParent()
        end
    end
    function vNav:Paint(w, h)
        surface.SetDrawColor(cNavBg)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(0, 0, w, h)
        for _, g in ipairs(self.tGroups) do
            if g.x then
                local cy = g.y + g.h / 2
                draw.SimpleText(g.sPre, F("ui"), g.x, cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local lx = g.x + g.iPre
                draw.SimpleText(g.sLink, g.sLinkFont, lx, cy, g.bOn and cRed or cLink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if not g.bOn then
                    surface.SetDrawColor(cLink)
                    surface.DrawRect(lx, math.floor(cy + FH("ui") / 2) - 1, g.iLink, 1)
                end
                draw.SimpleText(" ]", F("ui"), lx + g.iLink, cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
    local function NavHit(mx, my)
        for _, g in ipairs(vNav.tGroups) do
            if g.x and mx >= g.x + g.iPre and mx <= g.x + g.iPre + g.iLink and my >= g.y and my <= g.y + g.h then return g end
        end
    end
    function vNav:Think()
        local g
        if self:IsHovered() then g = NavHit(self:CursorPos()) end
        local sCursor = g and "hand" or "arrow"
        if self.sCursor ~= sCursor then
            self.sCursor = sCursor
            self:SetCursor(sCursor)
        end
    end

    -- Articles (gauche) + panier (droite, 34 %)
    local vMain = vBody:Add("DPanel")
    vMain:Dock(TOP)
    function vMain:Paint() end
    local vItems = Stack(vMain)
    local vCart = Stack(vMain)
    function vItems:PaintOver(w, h)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(0, 0, w, h)
    end
    function vCart:Paint(w, h)
        surface.SetDrawColor(cCart)
        surface.DrawRect(0, 0, w, h)
    end
    function vCart:PaintOver(w, h)
        surface.SetDrawColor(cNavy)
        surface.DrawOutlinedRect(0, 0, w, h)
        surface.DrawOutlinedRect(1, 1, w - 2, h - 2)
    end
    function vMain:PerformLayout(w)
        local iCartW = math.floor(w * 0.34)
        local iItemsW = w - iCartW - E(0.8)
        vItems:SetPos(0, 0)
        vItems:SetWide(iItemsW)
        vItems:InvalidateLayout(true)
        vCart:SetPos(w - iCartW, 0)
        vCart:SetWide(iCartW)
        vCart:InvalidateLayout(true)
        local iH = math.max(vItems:GetTall(), vCart:GetTall())
        if self:GetTall() ~= iH then
            self:SetTall(iH)
            self:InvalidateParent()
        end
    end

    function ctx.Relayout()
        vMain:InvalidateLayout()
        vBody:InvalidateLayout()
        vPage:InvalidateLayout()
    end

    -- Bandeau "en construction" : rayures à 45° (polygones calculés à la mise en page)
    local sConstr = "Merci de respecter les lois en vigueur pour toute vente d'arme à feu"
    local vConstr = vBody:Add("DPanel")
    vConstr:Dock(TOP)
    vConstr:DockMargin(0, E(0.6), 0, 0)
    vConstr:SetTall(FH("bar") + E(0.15) * 2)
    vConstr:SetMouseInputEnabled(false)
    function vConstr:PerformLayout(w, h)
        local tPolys = {}
        local iBand = math.max(2, math.Round(E(0.6) * 1.4142))
        local x = -h - iBand
        while x < w do
            tPolys[#tPolys + 1] = {
                { x = x, y = 0 }, { x = x + iBand, y = 0 },
                { x = x + iBand + h, y = h }, { x = x + h, y = h },
            }
            x = x + iBand * 2
        end
        self.tPolys = tPolys
    end
    function vConstr:Paint(w, h)
        surface.SetDrawColor(cGold)
        surface.DrawRect(0, 0, w, h)
        if self.tPolys then
            draw.NoTexture()
            surface.SetDrawColor(cBlack)
            for _, t in ipairs(self.tPolys) do surface.DrawPoly(t) end
        end
        local sF = F("bar")
        local iI = FH("bar")
        local tw = SUI.TextSize(sConstr, sF)
        local iBoxW = tw + (iI + E(0.3)) * 2 + E(0.5) * 2
        local bx = math.floor((w - iBoxW) / 2)
        local by = E(0.15)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(bx, by, iBoxW, h - by * 2)
        local x = bx + E(0.5)
        SUI.DrawIcon("alert", x, by, iI, cBlack)
        x = x + iI + E(0.3)
        draw.SimpleText(sConstr, sF, x, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        SUI.DrawIcon("alert", x + tw + E(0.3), by, iI, cBlack)
    end

    -- Pied de page + compteur de visites (6 chiffres espacés)
    local sFoot1 = "© 1997-2026 " .. sSite .. " - Meilleur affichage en 800x600 avec Internet Explorer 5.0"
    local sFoot2a, sFoot2b = "Vous êtes le visiteur n° ", " - webmaster@armurerie-easyrp.fr"
    local tDigits = {}
    for c in tostring(math.floor(100000 + math.random() * 899999)):gmatch("%d") do tDigits[#tDigits + 1] = c end
    local vFooter = vBody:Add("DPanel")
    vFooter:Dock(TOP)
    vFooter:DockMargin(0, E(0.8), 0, 0)
    local iFootLine = math.max(FH("small"), FH("smallb") + E(0.2)) + 2
    vFooter:SetTall(iFootLine * 2)
    vFooter:SetMouseInputEnabled(false)
    function vFooter:Paint(w, h)
        draw.SimpleText(sFoot1, F("small"), w / 2, iFootLine / 2, cFoot, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local sF, sFB = F("small"), F("smallb")
        local iDigit = SUI.TextSize("0", sFB)
        local iSpacing = E(0.72 * 0.15)
        local iCntW = #tDigits * (iDigit + iSpacing) + E(0.4) * 2
        local wa, wb = SUI.TextSize(sFoot2a, sF), SUI.TextSize(sFoot2b, sF)
        local x = math.floor((w - wa - iCntW - wb) / 2)
        local cy = iFootLine * 1.5
        draw.SimpleText(sFoot2a, sF, x, cy, cFoot, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + wa
        local bh = FH("smallb") + E(0.2)
        surface.SetDrawColor(cBlack)
        surface.DrawRect(x, cy - bh / 2, iCntW, bh)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(x, cy - bh / 2, iCntW, bh)
        local dx = x + E(0.4)
        for _, c in ipairs(tDigits) do
            draw.SimpleText(c, sFB, dx, cy, cCounter, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            dx = dx + iDigit + iSpacing
        end
        draw.SimpleText(sFoot2b, sF, x + iCntW, cy, cFoot, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- -----------------------------------------------------------------------
    -- Panier (logique du JS)
    -- -----------------------------------------------------------------------
    local function ItemMax(it)
        -- (it && it.max) ? it.max : DATA.maxPerItem  (0 = valeur par défaut)
        local iMax = it and tonumber(it.max)
        if iMax and iMax ~= 0 then return iMax end
        return tonumber(DATA.maxPerItem)
    end

    local function SetQty(sId, q)
        if q <= 0 then
            if tCart[sId] then
                tCart[sId] = nil
                for i = #tOrder, 1, -1 do if tOrder[i] == sId then table.remove(tOrder, i) end end
            end
        else
            if not tCart[sId] then tOrder[#tOrder + 1] = sId end
            tCart[sId] = q
        end
    end

    -- units = articles comptés dans le quota (cnt 0 = munitions, hors quota)
    -- pieces = tout ce qui est dans le panier
    local function CartTotals()
        local iUnits, iPieces, iPrice = 0, 0, 0
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then
                local q = tCart[sId]
                if it.cnt ~= 0 then iUnits = iUnits + q end
                iPieces = iPieces + q
                iPrice = iPrice + q * (tonumber(it.price) or 0)
            end
        end
        return iUnits, iPieces, iPrice
    end

    local function ShowErr(sMsg)
        ctx.sErr = sMsg
        ctx.fErrStart = RealTime()
        ctx.fErrUntil = RealTime() + 3
        ctx.Relayout()
    end

    local RenderCart

    local function ModCart(sId, d)
        Snd()
        local iMax = ItemMax(tById[sId])
        local q = (tCart[sId] or 0) + d
        local bOver = iMax ~= nil and q > iMax
        if bOver then q = iMax end
        SetQty(sId, q)
        RenderCart()
        if bOver then ShowErr("Maximum " .. tostring(iMax) .. " par article !") end
    end

    local function DelCart(sId)
        Snd()
        SetQty(sId, 0)
        RenderCart()
    end

    local function ClearCart()
        Snd()
        tCart, tOrder = {}, {}
        RenderCart()
    end

    local function SubmitOrder()
        Snd()
        local iUnits, iPieces = CartTotals()
        if iPieces <= 0 then return ShowErr("Votre panier est vide !") end
        local iMaxTotal = tonumber(DATA.maxTotalUnits)
        if iMaxTotal and iUnits > iMaxTotal then
            return ShowErr("Maximum " .. tostring(DATA.maxTotalUnits) .. " articles par commande (munitions non comptées) !")
        end
        local tLines = {}
        for _, sId in ipairs(tOrder) do tLines[#tLines + 1] = { id = sId, qty = tCart[sId] } end
        SendOrder(tLines)
    end

    -- Tableau des articles ----------------------------------------------------
    local iCellPad = E(0.5)
    local function ItemCols(w)
        return w - vItems.iBtnColW - vItems.iPriceW, w - vItems.iBtnColW
    end

    local function RenderItems()
        vItems:Reset()
        local iBtnW = W98Button(vItems, "Ajouter au panier >>", "ui")
        local iAddW, iAddH = iBtnW:GetWide(), iBtnW:GetTall()
        iBtnW:Remove()
        local iPriceW = SUI.TextSize("Prix unitaire", F("bar"))
        for _, it in ipairs(DATA.items) do
            if istable(it) then iPriceW = math.max(iPriceW, SUI.TextSize(it.sPrice, F("bodyb"))) end
        end
        vItems.iPriceW = iPriceW + iCellPad * 2
        vItems.iBtnColW = iAddW + iCellPad * 2

        -- En-tête
        local vHead = vItems:AddRow(vItems:Add("DPanel"))
        vHead:SetTall(FH("bar") + E(0.3) * 2 + 1)
        function vHead:Paint(w, h)
            surface.SetDrawColor(cTh)
            surface.DrawRect(0, 0, w, h)
            local x1, x2 = ItemCols(w)
            draw.SimpleText("Article", F("bar"), iCellPad, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Prix unitaire", F("bar"), x2 - iCellPad, h / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            surface.SetDrawColor(cDark)
            surface.DrawRect(0, h - 1, w, 1)
            surface.DrawRect(x1, 0, 1, h)
            surface.DrawRect(x2, 0, 1, h)
        end

        local iRowH = math.max(FH("body"), iAddH) + E(0.28) * 2 + 1
        local function ItemRow(it, bAlt)
            local v = vItems:AddRow(vItems:Add("DPanel"))
            v:SetTall(iRowH)
            local vAdd = W98Button(v, "Ajouter au panier >>", "ui")
            function vAdd:DoClick() ModCart(it.id, 1) end -- addCart du JS
            function v:PerformLayout(w, h)
                local _, x2 = ItemCols(w)
                vAdd:SetPos(x2 + math.floor((w - x2 - vAdd:GetWide()) / 2), math.floor((h - 1 - vAdd:GetTall()) / 2))
            end
            function v:Paint(w, h)
                if bAlt then
                    surface.SetDrawColor(cAlt)
                    surface.DrawRect(0, 0, w, h)
                end
                local x1, x2 = ItemCols(w)
                draw.SimpleText(SUI.Ellipsis(it.sName, F("body"), x1 - iCellPad * 2), F("body"), iCellPad, (h - 1) / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(it.sPrice, F("bodyb"), x2 - iCellPad, (h - 1) / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(cTdLine)
                surface.DrawRect(0, h - 1, w, 1)
                surface.DrawRect(x1, 0, 1, h)
                surface.DrawRect(x2, 0, 1, h)
            end
        end

        local function CatRow(sCat)
            local v = vItems:AddRow(vItems:Add("DPanel"))
            v:SetTall(FH("bar") + E(0.28) * 2 + 1)
            local sText = "» " .. sCat
            function v:Paint(w, h)
                surface.SetDrawColor(cNavy)
                surface.DrawRect(0, 0, w, h)
                draw.SimpleText(sText, F("bar"), iCellPad, h / 2, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        if sCur == "ALL" then
            -- Un seul en-tête par catégorie, même si les articles arrivent dans le désordre
            for _, sCat in ipairs(DATA.cats) do
                local bAlt, bHead = false, false
                for _, it in ipairs(DATA.items) do
                    if istable(it) and it.cat == sCat then
                        if not bHead then CatRow(tostring(sCat)) bHead = true end
                        ItemRow(it, bAlt)
                        bAlt = not bAlt
                    end
                end
            end
        else
            local bAlt = false
            for _, it in ipairs(DATA.items) do
                if istable(it) and it.cat == sCur then
                    ItemRow(it, bAlt)
                    bAlt = not bAlt
                end
            end
        end
        ctx.Relayout()
    end

    -- Panier ------------------------------------------------------------------
    local iCartPad = E(0.45)
    RenderCart = function()
        vCart:Reset()
        ctx.sErr = nil -- renderCart du JS recrée le message d'erreur caché

        local iUnits, _, iPrice = CartTotals()
        local sHead = "VOTRE PANIER (" .. iUnits .. "/" .. tostring(DATA.maxTotalUnits) .. ")"
        local sTotal = Fmt(sPrefix, iPrice)

        local vHead = vCart:AddRow(vCart:Add("DPanel"))
        vHead:SetTall(FH("bar") + E(0.35) * 2 + 2)
        function vHead:Paint(w, h)
            surface.SetDrawColor(cNavy)
            surface.DrawRect(0, 0, w, h)
            draw.SimpleText(SUI.Ellipsis(sHead, F("bar"), w - E(1)), F("bar"), E(0.5), h / 2 + 1, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- Colonnes : nom | [-] q [+] | prix | [X]
        local iMinus, iPlus, iX = SUI.TextSize("[-]", F("bodyb")), SUI.TextSize("[+]", F("bodyb")), SUI.TextSize("[X]", F("bodyb"))
        local iQtyW = iMinus + iPlus + SUI.TextSize(" 99 ", F("bodyb")) + iCartPad * 2
        local iXW = iX + iCartPad * 2
        local iPriceW = 0
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then iPriceW = math.max(iPriceW, SUI.TextSize(Fmt(sPrefix, (tonumber(it.price) or 0) * tCart[sId]), F("bodyb"))) end
        end
        iPriceW = iPriceW + iCartPad * 2
        local iLineH = FH("body")

        local bAny = false
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then
                bAny = true
                local sQty = tostring(tCart[sId])
                local sLinePrice = Fmt(sPrefix, (tonumber(it.price) or 0) * tCart[sId])
                local v = vCart:AddRow(vCart:Add("DPanel"))
                local vMinus = TextLink(v, "[-]", cLink, function() ModCart(sId, -1) end)
                local vPlus = TextLink(v, "[+]", cLink, function() ModCart(sId, 1) end)
                local vDel = TextLink(v, "[X]", cRed, function() DelCart(sId) end)
                function v:GetRowH(w)
                    self.tName = SUI.Wrap(it.sName, F("body"), math.max(E(2), w - iQtyW - iPriceW - iXW - iCartPad * 2), 3)
                    return math.max(#self.tName * iLineH, FH("bodyb")) + iCartPad * 2 + 1
                end
                function v:PerformLayout(w, h)
                    local cy = math.floor((h - 1 - vMinus:GetTall()) / 2)
                    local xQ = w - iXW - iPriceW - iQtyW
                    local iQw = SUI.TextSize(" " .. sQty .. " ", F("bodyb"))
                    local x = xQ + math.floor((iQtyW - iMinus - iQw - iPlus) / 2)
                    vMinus:SetPos(x, cy)
                    vPlus:SetPos(x + iMinus + iQw, cy)
                    vDel:SetPos(w - iXW + iCartPad, cy)
                    self.iQtyX = x + iMinus + math.floor(iQw / 2)
                end
                function v:Paint(w, h)
                    if not self.tName then return end
                    local y = math.floor((h - 1 - #self.tName * iLineH) / 2)
                    for i, s in ipairs(self.tName) do
                        draw.SimpleText(s, F("body"), iCartPad, y + (i - 1) * iLineH, cBlack)
                    end
                    if self.iQtyX then
                        draw.SimpleText(sQty, F("bodyb"), self.iQtyX, (h - 1) / 2, cBlack, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    draw.SimpleText(sLinePrice, F("bodyb"), w - iXW - iCartPad, (h - 1) / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    surface.SetDrawColor(cDotted)
                    surface.DrawRect(2, h - 1, w - 4, 1)
                end
            end
        end

        if not bAny then
            local v = vCart:AddRow(vCart:Add("DPanel"))
            v:SetTall(iLineH + E(0.8) * 2)
            function v:Paint(w, h)
                draw.SimpleText("(votre panier est vide)", F("body"), w / 2, h / 2, cBlack, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- TOTAL
        local vTot = vCart:AddRow(vCart:Add("DPanel"))
        vTot:SetTall(math.max(FH("bodyb"), FH("big")) + iCartPad * 2)
        function vTot:Paint(w, h)
            draw.SimpleText("TOTAL :", F("bodyb"), iCartPad + 2, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sTotal, F("big"), w - iCartPad - 2, h / 2, cRed, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- Message d'erreur clignotant + boutons
        local vAct = vCart:AddRow(vCart:Add("DPanel"))
        local vOrder = W98Button(vAct, "PASSER LA COMMANDE", "big", "check")
        vOrder.DoClick = SubmitOrder
        local vClear = W98Button(vAct, "Vider le panier", "ui")
        vClear.DoClick = ClearCart
        local iErrH = FH("bar") + E(0.3) * 2
        local function ErrH() return ctx.sErr and iErrH or 0 end
        function vAct:GetRowH()
            return iCartPad + ErrH() + vOrder:GetTall() + iLineH * 2 + vClear:GetTall() + iCartPad + 2
        end
        function vAct:PerformLayout(w)
            local y = iCartPad + ErrH()
            vOrder:SetPos(iCartPad + 2, y)
            vOrder:SetWide(w - iCartPad * 2 - 4)
            y = y + vOrder:GetTall() + iLineH * 2
            vClear:SetPos(iCartPad + 2, y)
            vClear:SetWide(w - iCartPad * 2 - 4)
        end
        function vAct:Paint(w, h)
            if ctx.sErr and (RealTime() - ctx.fErrStart) % 1 >= 0.5 then
                draw.SimpleText(SUI.Ellipsis(ctx.sErr, F("bar"), w - iCartPad * 2), F("bar"), w / 2, iCartPad + iErrH / 2, cRed, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        ctx.Relayout()
    end

    -- Le message d'erreur change la hauteur du panier
    local fBaseRelayout = ctx.Relayout
    function ctx.Relayout()
        vCart:InvalidateLayout()
        for _, v in ipairs(vCart.tRows) do if IsValid(v) then v:InvalidateLayout() end end
        fBaseRelayout()
    end

    function vNav:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        local g = NavHit(self:CursorPos())
        if not g then return end
        -- setCat du JS
        sCur = g.sKey
        Snd()
        BuildNav()
        RenderItems()
    end

    BuildNav()
    RenderItems()
    RenderCart()

end

