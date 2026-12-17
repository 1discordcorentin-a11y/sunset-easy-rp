-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/client/cl_interfaces.lua

-- Open the main menu
function SBuy:OpenMainMenu()

    if IsValid(self.vMainMenu) then
        self.vMainMenu:Remove()
    end

    local vBG = vgui.Create("DFrame")
    vBG:SetSize(Sunset.ScrW, Sunset.ScrH)
    vBG:Center()
    vBG:SetTitle("")
    vBG:MakePopup()
    vBG:SetDraggable(false)
    vBG:ShowCloseButton(false)
    vBG:SetAlpha(0)
    function vBG:Paint(w, h)
        Sunset:DrawBlur(self, 5)
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(color_black, 170))
    end

    local vFrame = vgui.Create("DPanel", vBG)
    vFrame:SetSize(Sunset:RX(1120), Sunset:RY(800))
    vFrame:Center()
    vFrame:SetText("")
    function vFrame:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(15, 20, 25))
    end
    function vFrame:OnRemove()
        vBG:Remove()
    end
    function vFrame:OnClose()
        vBG:Remove()
    end

    vBG:AlphaTo(255, 0.3, 0, nil)
    self.vMainMenu = vFrame

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(25), Sunset:RY(25))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(35), Sunset:RY(8))
    vClose:SetText("")
    function vClose:Paint(w, h)
        draw.SimpleText("✕", Sunset:CreateFont(22), w / 2, h / 2, color_white, 1, 1)
    end
    function vClose:DoClick()
        vBG:AlphaTo(0, 0.3, 0, function() vBG:Remove() end)
    end

end

-- Generate the panel for category
function SBuy:GeneratePanel()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    if IsValid(vFrame.vPanelMenu) then
        vFrame.vPanelMenu:Remove()
    end

    local vPanel = vgui.Create("DPanel", vFrame)
    vPanel:SetSize(vFrame:GetWide(), vFrame:GetTall() - Sunset:RY(20))
    vPanel:SetPos(0, Sunset:RY(20))
    vPanel:SetText("")
    vPanel.Paint = nil

    vFrame.vPanelMenu = vPanel

end

local function FindWeaponName(sClass)

    if not isstring(sClass) then return end

    for i, t in ipairs(weapons.GetList()) do

        if t.ClassName == sClass then
            return t
        end

    end

    return nil

end

-- Show the storemenu menu
function SBuy:ShowWeaponMenu(vPanel)

    SBuy:GeneratePanel()

    local vList = vgui.Create("DScrollPanel", vPanel)
    vList:Dock(FILL)
    vList:DockMargin(Sunset:RX(20), Sunset:RY(0), Sunset:RX(20), Sunset:RY(35))
    function vList:OnMousePressed(iMouse)

        if iMouse == MOUSE_LEFT then
            if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
        end

    end

    local vIcons = vgui.Create("DIconLayout", vList)
    vIcons:Dock(FILL)
    vIcons:SetSpaceX(Sunset:RX(25))
    vIcons:SetSpaceY(Sunset:RY(20))
    function vIcons:OnMousePressed(iMouse)

        if iMouse == MOUSE_LEFT then
            if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
        end

    end

    local vBar = vList:GetVBar()
    vBar:SetWide(0)

    for i, t in ipairs(SBuy.tWeaponsInventory) do

        local tWeapon = FindWeaponName(t.class) or {}

        local vPackage = vIcons:Add("DPanel")
        vPackage:SetSize(Sunset:RX(233), Sunset:RY(370))
        function vPackage:Paint(w, h)

            draw.RoundedBox(18, 0, 0, w, h, Color(56, 52, 39))
            draw.RoundedBox(16, RX(1), RY(1), w - RX(2), h - RY(2), Color(32, 29, 21))

            draw.RoundedBoxEx(16, RX(1), RY(1), w - RX(2), h - RY(110), Color(43, 39, 28), true, true, false, false)
            draw.RoundedBox(0, 0, h - RY(112), w, RY(2), Color(255, 0, 0))
            
            draw.SimpleText(tWeapon.PrintName or "Arme", Sunset:CreateFont(22, "SemiBold"), RX(20), h - Sunset:RY(85), color_white, 0, 1)

        end
        function vPackage:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local vModel = vgui.Create("SpawnIcon", vPackage)
        vModel:SetSize(vPackage:GetWide(), vPackage:GetTall() - Sunset:RY(110))
        vModel:SetPos(0, 0)
        vModel:SetModel(tWeapon.WorldModel or "models/weapons/w_rif_ak47.mdl")
        vModel.PaintOver = nil

        local vWeapon = vgui.Create("DButton", vPackage)
        vWeapon:SetSize(vPackage:GetWide() - Sunset:RX(40), Sunset:RY(40))
        vWeapon:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
        vWeapon:SetText("")
        function vWeapon:Paint(w, h)

            local bIsEquiped = SBuy.tEquipedWeapons[t.class]
            
            draw.RoundedBox(8, 0, 0, w, h, bIsEquiped and Color(233, 139, 25) or Color(65, 223, 3))
            draw.SimpleText(bIsEquiped and "Desequiper l'arme" or "Equiper l'arme", Sunset:CreateFont(20, "Bold"), w / 2, h / 2, color_black, 1, 1)

        end
        function vWeapon:DoClick()

            net.Start("SBuy:WeaponAction")
                net.WriteString(t.class)
            net.SendToServer()

        end

    end

end

-- Show the storemenu menu
function SBuy:ShowStoreMenu()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    local sSelected = "all"
    local vList, vIcons

    local function generateInv(sType)

        if IsValid(vList) then vList:Remove() end
        if IsValid(vIcons) then vIcons:Remove() end

        vList = vgui.Create("DScrollPanel", vFrame.vPanelMenu)
        vList:Dock(FILL)
        vList:DockMargin(Sunset:RX(30), Sunset:RY(65), Sunset:RX(30), Sunset:RY(35))
        vList:GetVBar():SetWide(0)
        function vList:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        vIcons = vgui.Create("DIconLayout", vList)
        vIcons:Dock(FILL)
        vIcons:SetSpaceX(Sunset:RX(20))
        vIcons:SetSpaceY(Sunset:RY(20))
        function vIcons:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local sbar = vList:GetVBar()
        function sbar:Paint(w, h) end
        function sbar.btnUp:Paint(w, h) end
        function sbar.btnDown:Paint(w, h) end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg3"))
        end
    
        for i, t in ipairs(SBuy.Config.ListPackages) do

            if t.sType ~= sType and sType ~= "all" then continue end
            if SBuy:IsOwnedPackage(i) then continue end
            if not t.bEnabled then continue end

            -- Fetch the Imgur material once at build time instead of allocating a closure every frame in Paint
            local mPackageIcon
            WasiedImgur:GetMaterial(t.sImgur, function(mIcon)
                mPackageIcon = mIcon
            end)

            local vPackage = vIcons:Add("DPanel")
            vPackage:SetSize(Sunset:RX(338), Sunset:RY(380))
            function vPackage:Paint(w, h)

                draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg1"))

                if mPackageIcon then

                    surface.SetDrawColor(color_white)
                    surface.SetMaterial(mPackageIcon)
                    surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165))

                end

                surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
                surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 3)

                draw.SimpleText(t.sName, Sunset:CreateFont(22), w / 2, Sunset:RY(210), color_white, 1, 1)

                if t.bDiscount or t.bDayPromo then

                    surface.SetDrawColor(ColorAlpha(Sunset:GetColor("red_bg6"), math.ceil(CurTime() * 2) % 2 == 0 and 255 or 0))
                    surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 4)

                    Sunset:DrawStencilMask(function()
                        draw.RoundedBox(0, w - Sunset:RX(95), Sunset:RY(20), Sunset:RX(75), Sunset:RY(75), color_white)
                    end, function()
                    
                        surface.SetDrawColor(color_white)
                        surface.SetMaterial(SBuy:GetMaterial("discount"))
                        surface.DrawTexturedRect(w - Sunset:RX(95), Sunset:RY(8), Sunset:RX(90), Sunset:RY(70))
                    
                    end)

                    surface.SetFont(Sunset:CreateFont(22, "Bold"))
                    local iTextW = surface.GetTextSize(t.iPrice)

                    Sunset:MultiColorText(Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), 1, 1, Sunset:GetColor("red_bg1"), math.Round(t.iPrice * t.iDiscountPrice), " ", ColorAlpha(Sunset:GetColor("gray_bg1"), 50), t.iPrice, color_white, " Suncoins")
                    draw.RoundedBox(0, w / 2 - iTextW / 2 - Sunset:RX(22), Sunset:RY(235), iTextW, Sunset:RY(2), ColorAlpha(Sunset:GetColor("gray_bg1"), 50))

                else
                    draw.SimpleText(("%s Suncoins"):format(t.iPrice), Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), color_white, 1, 1)
                end

            end
            function vPackage:OnMousePressed(iMouse)

                if iMouse == MOUSE_LEFT then
                    if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
                end
    
            end

            local vBuy = vgui.Create("DButton", vPackage)
            vBuy:SetSize(Sunset:RX(300), Sunset:RY(40))
            vBuy:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
            vBuy:SetText("")
            function vBuy:Paint(w, h)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(SBuy:GetMaterial("buy_button"))
                surface.DrawTexturedRect(0, 0, w, h)

                draw.SimpleText("Acheter ce package", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

            end
            function vBuy:DoClick()

                SBuy:OpenVerificationMenu("Êtes-vous sûr de vouloir acheter ce pack ?\nCette action sera irréversible", 185, function(vFrame)

                    vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
                
                    net.Start("SBuy:StoreActions")
                        net.WriteUInt(1, 8)
                        net.WriteUInt(i, 12)
                    net.SendToServer()

                end)

            end

            local vDetails = vgui.Create("DButton", vPackage)
            vDetails:SetSize(Sunset:RX(300), Sunset:RY(40))
            vDetails:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(110))
            vDetails:SetText("")
            function vDetails:Paint(w, h)

                draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("orange_bg2"))
                draw.SimpleText("Voir les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

                surface.SetDrawColor(Sunset:GetColor("orange_bg1"))
                surface.DrawOutlinedRect(0, 0, w, h, 2)

            end
            function vDetails:DoClick()
                SBuy:ShowDetailsMenu(i)
            end

        end

    end

    vFrame.sSelectedFrame = "store1"
    SBuy:GeneratePanel()

    generateInv("promo")
    sSelected = "promo"

    local vInventory = vgui.Create("DButton", vFrame.vPanelMenu)
    vInventory:SetSize(Sunset:RX(165), Sunset:RY(40))
    vInventory:SetPos(Sunset:RX(920), Sunset:RY(10))
    vInventory:SetText("")
    function vInventory:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        draw.SimpleText("Inventaire", Sunset:CreateFont(22, "Bold"), w / 2 + Sunset:RX(15), h / 2, (vFrame.sSelectedFrame == "store2" and color_white or Sunset:GetColor("gray_bg1")), 1, 1)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial((vFrame.sSelectedFrame == "store2" and "suitcase_on" or "suitcase_off")))
        surface.DrawTexturedRect(Sunset:RX(25), Sunset:RY(9), Sunset:RX(22), Sunset:RY(22))

    end
    function vInventory:DoClick()

        if vFrame.sSelectedFrame == "store2" then return end
        vFrame.sSelectedFrame = "store2"

        SBuy:ShowStoreInvMenu()

    end

    local vPromos = vgui.Create("DButton", vFrame.vPanelMenu)
    vPromos:SetSize(Sunset:RX(165), Sunset:RY(40))
    vPromos:SetPos(Sunset:RX(30), Sunset:RY(10))
    vPromos:SetText("")
    function vPromos:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "promo" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Promos du jour", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPromos:DoClick()

        if sSelected == "promo" then return end
        sSelected = "promo"

        generateInv("promo")

    end

    local vWeapons = vgui.Create("DButton", vFrame.vPanelMenu)
    vWeapons:SetSize(Sunset:RX(100), Sunset:RY(40))
    vWeapons:SetPos(Sunset:RX(205), Sunset:RY(10))
    vWeapons:SetText("")
    function vWeapons:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "weapon" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Armes", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vWeapons:DoClick()

        if sSelected == "weapon" then return end
        sSelected = "weapon"

        generateInv("weapon")

    end

    local vPacks = vgui.Create("DButton", vFrame.vPanelMenu)
    vPacks:SetSize(Sunset:RX(100), Sunset:RY(40))
    vPacks:SetPos(Sunset:RX(315), Sunset:RY(10))
    vPacks:SetText("")
    function vPacks:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "packs" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Packs", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPacks:DoClick()

        if sSelected == "packs" then return end
        sSelected = "packs"

        generateInv("packs")

    end

    local vBooster = vgui.Create("DButton", vFrame.vPanelMenu)
    vBooster:SetSize(Sunset:RX(110), Sunset:RY(40))
    vBooster:SetPos(Sunset:RX(425), Sunset:RY(10))
    vBooster:SetText("")
    function vBooster:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "booster" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Boosters", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vBooster:DoClick()

        if sSelected == "booster" then return end
        sSelected = "booster"

        generateInv("booster")

    end

    local vVehicules = vgui.Create("DButton", vFrame.vPanelMenu)
    vVehicules:SetSize(Sunset:RX(110), Sunset:RY(40))
    vVehicules:SetPos(Sunset:RX(545), Sunset:RY(10))
    vVehicules:SetText("")
    function vVehicules:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "vehicule" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Voitures", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vVehicules:DoClick()

        if sSelected == "vehicule" then return end
        sSelected = "vehicule"

        generateInv("vehicule")

    end

    local vAlls = vgui.Create("DButton", vFrame.vPanelMenu)
    vAlls:SetSize(Sunset:RX(100), Sunset:RY(40))
    vAlls:SetPos(Sunset:RX(665), Sunset:RY(10))
    vAlls:SetText("")
    function vAlls:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "all" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Tout", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vAlls:DoClick()

        if sSelected == "all" then return end
        sSelected = "all"

        generateInv("all")

    end

end

-- Show the storeinv menu
function SBuy:ShowStoreInvMenu()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    local sSelected = "all"
    local vList, vIcons

    local function generateInv(sType)

        if IsValid(vList) then vList:Remove() end
        if IsValid(vIcons) then vIcons:Remove() end

        vList = vgui.Create("DScrollPanel", vFrame.vPanelMenu)
        vList:Dock(FILL)
        vList:DockMargin(Sunset:RX(30), Sunset:RY(65), Sunset:RX(30), Sunset:RY(35))
        vList:GetVBar():SetWide(0)
        function vList:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end
    
        vIcons = vgui.Create("DIconLayout", vList)
        vIcons:Dock(FILL)
        vIcons:SetSpaceX(Sunset:RX(20))
        vIcons:SetSpaceY(Sunset:RY(20))
        function vIcons:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local sbar = vList:GetVBar()
        function sbar:Paint(w, h) end
        function sbar.btnUp:Paint(w, h) end
        function sbar.btnDown:Paint(w, h) end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg3"))
        end
    
        for i, t in ipairs(SBuy.tStoreInventory) do
            
            local tPackage = SBuy.Config.ListPackages[tonumber(t.packageid)]
            if not tPackage then continue end

            if tPackage.sType ~= sType and sType ~= "all" then continue end
            if not tPackage.bEnabled then continue end
			
			local mPackageIcon = Material(("../data/sbuy/%s"):format(tPackage.sImgur:gsub("https://i.imgur.com/", ""):gsub(".jpeg", ".jpg"):lower()))
            local vPackage = vIcons:Add("DPanel")

            vPackage:SetSize(Sunset:RX(338), Sunset:RY(340))
            function vPackage:Paint(w, h)

                draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg1"))

                surface.SetDrawColor(color_white) -- FUCK JOEYY
                surface.SetMaterial(mPackageIcon)
                surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165))

                surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
                surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 3)

                draw.SimpleText(tPackage.sName, Sunset:CreateFont(22), w / 2, Sunset:RY(210), color_white, 1, 1)

                if tPackage.bDiscount or tPackage.bDayPromo then

                    surface.SetDrawColor(ColorAlpha(Sunset:GetColor("red_bg6"), math.ceil(CurTime() * 2) % 2 == 0 and 255 or 0))
                    surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 4)

                    Sunset:DrawStencilMask(function()
                        draw.RoundedBox(0, w - Sunset:RX(95), Sunset:RY(20), Sunset:RX(75), Sunset:RY(75), color_white)
                    end, function()
                    
                        surface.SetDrawColor(color_white)
                        surface.SetMaterial(SBuy:GetMaterial("discount"))
                        surface.DrawTexturedRect(w - Sunset:RX(95), Sunset:RY(8), Sunset:RX(90), Sunset:RY(70))
                    
                    end)

                    surface.SetFont(Sunset:CreateFont(22, "Bold"))
                    local iTextW = surface.GetTextSize(tPackage.iPrice)

                    Sunset:MultiColorText(Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), 1, 1, Sunset:GetColor("red_bg1"), math.Round(tPackage.iPrice * tPackage.iDiscountPrice), " ", ColorAlpha(Sunset:GetColor("gray_bg1"), 50), tPackage.iPrice, color_white, " Suncoins")
                    draw.RoundedBox(0, w / 2 - iTextW / 2 - Sunset:RX(22), Sunset:RY(235), iTextW, Sunset:RY(2), ColorAlpha(Sunset:GetColor("gray_bg1"), 50))

                else
                    draw.SimpleText(("%s Suncoins"):format(tPackage.iPrice), Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), color_white, 1, 1)
                end

            end
            function vPackage:OnMousePressed(iMouse)

                if iMouse == MOUSE_LEFT then
                    if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
                end
    
            end

            local vDetails = vgui.Create("DButton", vPackage)
            vDetails:SetSize(Sunset:RX(300), Sunset:RY(40))
            vDetails:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
            vDetails:SetText("")
            function vDetails:Paint(w, h)

                draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("orange_bg2"))
                draw.SimpleText("Voir les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

                surface.SetDrawColor(Sunset:GetColor("orange_bg1"))
                surface.DrawOutlinedRect(0, 0, w, h, 2)

            end
            function vDetails:DoClick()
                SBuy:ShowDetailsMenu(tonumber(t.packageid), true)
            end

        end

    end

    vFrame.sSelectedFrame = "store2"
    SBuy:GeneratePanel()

    generateInv("all")

    local vStore = vgui.Create("DButton", vFrame.vPanelMenu)
    vStore:SetSize(Sunset:RX(165), Sunset:RY(40))
    vStore:SetPos(Sunset:RX(920), Sunset:RY(10))
    vStore:SetText("")
    function vStore:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        draw.SimpleText("Magasin", Sunset:CreateFont(22, "Bold"), w / 2 + Sunset:RX(10), h / 2, (vFrame.sSelectedFrame == "store1" and color_white or Sunset:GetColor("gray_bg1")), 1, 1)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial((vFrame.sSelectedFrame == "store1" and "box_on" or "box_off")))
        surface.DrawTexturedRect(Sunset:RX(30), Sunset:RY(9), Sunset:RX(22), Sunset:RY(22))

    end
    function vStore:DoClick()

        if vFrame.sSelectedFrame == "store1" then return end

        vFrame.sSelectedFrame = "store1"
        SBuy:ShowStoreMenu()

    end

    local vPromos = vgui.Create("DButton", vFrame.vPanelMenu)
    vPromos:SetSize(Sunset:RX(165), Sunset:RY(40))
    vPromos:SetPos(Sunset:RX(30), Sunset:RY(10))
    vPromos:SetText("")
    function vPromos:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "promo" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Promos du jour", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPromos:DoClick()

        if sSelected == "promo" then return end
        sSelected = "promo"

        generateInv("promo")

    end

    local vWeapons = vgui.Create("DButton", vFrame.vPanelMenu)
    vWeapons:SetSize(Sunset:RX(100), Sunset:RY(40))
    vWeapons:SetPos(Sunset:RX(205), Sunset:RY(10))
    vWeapons:SetText("")
    function vWeapons:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "weapon" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Armes", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vWeapons:DoClick()

        if sSelected == "weapon" then return end
        sSelected = "weapon"

        generateInv("weapon")

    end

    local vPacks = vgui.Create("DButton", vFrame.vPanelMenu)
    vPacks:SetSize(Sunset:RX(100), Sunset:RY(40))
    vPacks:SetPos(Sunset:RX(315), Sunset:RY(10))
    vPacks:SetText("")
    function vPacks:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "packs" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Packs", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPacks:DoClick()

        if sSelected == "packs" then return end
        sSelected = "packs"

        generateInv("packs")

    end

    local vBooster = vgui.Create("DButton", vFrame.vPanelMenu)
    vBooster:SetSize(Sunset:RX(110), Sunset:RY(40))
    vBooster:SetPos(Sunset:RX(425), Sunset:RY(10))
    vBooster:SetText("")
    function vBooster:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "booster" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Boosters", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vBooster:DoClick()

        if sSelected == "booster" then return end
        sSelected = "booster"

        generateInv("booster")

    end

    local vVehicules = vgui.Create("DButton", vFrame.vPanelMenu)
    vVehicules:SetSize(Sunset:RX(110), Sunset:RY(40))
    vVehicules:SetPos(Sunset:RX(545), Sunset:RY(10))
    vVehicules:SetText("")
    function vVehicules:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "vehicule" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Voitures", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vVehicules:DoClick()

        if sSelected == "vehicule" then return end
        sSelected = "vehicule"

        generateInv("vehicule")

    end

    local vAlls = vgui.Create("DButton", vFrame.vPanelMenu)
    vAlls:SetSize(Sunset:RX(100), Sunset:RY(40))
    vAlls:SetPos(Sunset:RX(665), Sunset:RY(10))
    vAlls:SetText("")
    function vAlls:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "all" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Tout", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vAlls:DoClick()

        if sSelected == "all" then return end
        sSelected = "all"

        generateInv("all")

    end

end

-- Show the details menu
function SBuy:ShowDetailsMenu(iPackageId, bNoBuyButton)

    bNoBuyButton = bNoBuyButton or false

    if not isnumber(iPackageId) or not SBuy.Config.ListPackages[iPackageId] then return end
    if not IsValid(self.vMainMenu) then return end

    local tPackage = SBuy.Config.ListPackages[iPackageId]

    local vFrame = self.vMainMenu
    if IsValid(self.vDetailsMenu) then self.vDetailsMenu:Remove() end

    local vPanel = vgui.Create("DPanel", vFrame)
    vPanel:SetSize(Sunset:RX(300), vFrame:GetTall() - Sunset:RY(85))
    vPanel:SetPos(vFrame:GetWide(), Sunset:RY(85))
    function vPanel:Paint(w, h)

        if vFrame.sSelectedFrame == "store1" or vFrame.sSelectedFrame == "store2" then
        else
            return self:Remove()
        end

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("black_bg1"))

        -- Title
        draw.SimpleText("Détails du package", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(210), color_white, 1, 1)
        draw.SimpleText(tPackage.sName, Sunset:CreateFont(22, "Medium"), w / 2, Sunset:RY(230), color_white, 1, 1)

        -- Price
        draw.SimpleText("Prix du package", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(265), color_white, 1, 1)
        draw.SimpleText(("%i Suncoins"):format((tPackage.bDiscount and math.Round(tPackage.iPrice * tPackage.iDiscountPrice) or tPackage.iPrice)), Sunset:CreateFont(22, "Medium"), w / 2, Sunset:RY(285), color_white, 1, 1)

        -- Image
        -- surface.SetDrawColor(color_white)
        -- surface.SetMaterial(JFImgur:GetImgurImage(("f1menu_%s"):format(sName))) -- WTF JOEYY? THIS IS NOT DEFINED
        -- surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(260), Sunset:RY(155))

        surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
        surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(260), Sunset:RY(155), 3)

        -- Description
        draw.SimpleText("Description", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(320), color_white, 1, 1)

    end

    vPanel:MoveTo(vFrame:GetWide() - Sunset:RX(300), Sunset:RY(85), 0.3, 0, -1)
    self.vDetailsMenu = vPanel

    local vDesc = vgui.Create("RichText", vPanel)
    vDesc:SetSize(vPanel:GetWide() - Sunset:RX(40), vPanel:GetTall() - Sunset:RY(470))
    vDesc:SetPos(Sunset:RX(20), Sunset:RY(340))
    vDesc:InsertColorChange(255, 255, 255, 255)
    vDesc:AppendText(tPackage.sDesc)
    function vDesc:PerformLayout()
        self:SetFontInternal(Sunset:CreateFont(20))
    end

    if not bNoBuyButton then

        local vBuy = vgui.Create("DButton", vPanel)
        vBuy:SetSize(Sunset:RX(260), Sunset:RY(45))
        vBuy:SetPos(Sunset:RX(20), vPanel:GetTall() - Sunset:RY(120))
        vBuy:SetText("")
        function vBuy:Paint(w, h)
    
            surface.SetDrawColor(color_white)
            surface.SetMaterial(SBuy:GetMaterial("buy_button"))
            surface.DrawTexturedRect(0, 0, w, h)
    
            draw.SimpleText("Acheter ce package", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    
        end
        function vBuy:DoClick()
    
            SBuy:OpenVerificationMenu("Êtes-vous sûr de vouloir acheter ce pack ?\nCette action sera irréversible", 185, function(vFrame)
    
                vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
                
                net.Start("SBuy:StoreActions")
                    net.WriteUInt(1, 8)
                    net.WriteUInt(iPackageId, 12)
                net.SendToServer()
    
            end)
    
        end

    end

    local vClose = vgui.Create("DButton", vPanel)
    vClose:SetSize(vPanel:GetWide() - Sunset:RX(40), Sunset:RY(45))
    vClose:SetPos(Sunset:RX(20), vPanel:GetTall() - Sunset:RY(65))
    vClose:SetText("")
    function vClose:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("red_bg6"))
        
        surface.SetDrawColor(Sunset:GetColor("red_bg5"))
        surface.DrawOutlinedRect(0, 0, w, h, 3)

        draw.SimpleText("Fermer les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

    end
    function vClose:DoClick()
        vPanel:MoveTo(vFrame:GetWide(), Sunset:RY(85), 0.3, 0, -1, function() vPanel:Remove() end)
    end

end


-- Show the winning menu
function SBuy:OpenVerificationMenu(sTitle, iTall, fcYes)

    if IsValid(self.vVerify) then
        self.vVerify:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(450), Sunset:RY(iTall))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)
    vFrame:SetAlpha(0)
    function vFrame:Paint(w, h)

        draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg1"))

        draw.SimpleText("Menu de validation", Sunset:CreateFont(32, "Bold"), w / 2, Sunset:RY(40), Sunset:GetColor("green_bg2"), 1, 1)
        draw.DrawText(sTitle, Sunset:CreateFont(22), w / 2, Sunset:RY(65), color_white, 1, 1)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vVerify = vFrame

    local vYes = vgui.Create("DButton", vFrame)
    vYes:SetSize(Sunset:RX(210), Sunset:RY(40))
    vYes:SetPos(Sunset:RX(10), vFrame:GetTall() - Sunset:RY(50))
    vYes:SetText("")
    function vYes:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("green_bg1"))
        draw.SimpleText("Oui", Sunset:CreateFont(22, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    end
    function vYes:DoClick()

        if not isfunction(fcYes) then return end
        fcYes(vFrame)

    end

    local vNo = vgui.Create("DButton", vFrame)
    vNo:SetSize(Sunset:RX(210), Sunset:RY(40))
    vNo:SetPos(Sunset:RX(230), vFrame:GetTall() - Sunset:RY(50))
    vNo:SetText("")
    function vNo:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("red_bg1"))
        draw.SimpleText("Non", Sunset:CreateFont(22, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    end
    function vNo:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(25), Sunset:RY(25))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(35), Sunset:RY(10))
    vClose:SetText("")
    function vClose:Paint(w, h)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial("closebut"))
        surface.DrawTexturedRect(0, 0, w, h)

    end
    function vClose:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

end


