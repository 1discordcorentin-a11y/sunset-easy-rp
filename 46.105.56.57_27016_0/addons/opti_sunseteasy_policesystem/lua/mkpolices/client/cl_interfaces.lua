-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/client/cl_interfaces.lua
-- Open the weapons menu
-- Anciens menus (Sunset:Frame jaune) : gardés en secours si le kit SunsetUI
-- n'est pas chargé. Les menus normaux sont plus bas (OpenPoliceShop).
function MKPoliceS:OpenWeaponMenuOld(tPlayerData, bNoAnim, iConfigId)

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Armurerie de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tWeaponsConfig = MKPoliceS.Config.WeaponsConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sClassSelected = ""
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), MKPoliceS:GetColor("yellow_bg1"))
        draw.SimpleText("LÉTAL", MKPoliceS:Font("Bold", 26), RX(270), RY(34), color_black, 1, 1)
        
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateWeaponInfos(sClassName, tConfig, iConfigId)

        if not isstring(sClassName) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vWeaponPanel) then vContentPanel.vWeaponPanel:Remove() end

        local tWeaponInfos = MKPoliceS:GetWeaponInfos(sClassName) or {PrintName = "Not found"}
        local vWeaponPanel = vgui.Create("DPanel", vContentPanel)
        vWeaponPanel:SetSize(RX(335), RY(510))
        vWeaponPanel:SetPos(RX(540), RY(10))
        function vWeaponPanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tWeaponInfos.PrintName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vWeaponPanel = vWeaponPanel

        local vWeaponModel = vgui.Create("SpawnIcon", vWeaponPanel)
        vWeaponModel:SetSize(RX(335), RY(200))
        vWeaponModel:SetPos(0, 0)
        vWeaponModel:SetModel(tWeaponInfos.WorldModel or "models/weapons/w_pist_deagle.mdl")
        vWeaponModel:SetTooltip(false)
        vWeaponModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vWeaponPanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((LocalPlayer():HasWeapon(tConfig.sClassName) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if LocalPlayer():HasWeapon(tConfig.sClassName) then
                return notification.AddLegacy("Vous avez déjà cette arme sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 1 or 2) or 1), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tWeaponConfig = tWeaponsConfig[iConfigId]
    vContentPanel.sClassSelected = tWeaponConfig.sClassName
    CreateWeaponInfos(tWeaponConfig.sClassName, tWeaponConfig, iConfigId)

    for i, t in ipairs(tWeaponsConfig) do
        
        local tWeaponInfos = MKPoliceS:GetWeaponInfos(t.sClassName) or {PrintName = "Not found"}
        local vWeapon = vScrollPanel:Add("DButton")
        vWeapon:Dock(TOP)
        vWeapon:SetTall(RY(50))
        vWeapon:DockMargin(0, 0, 0, 0)
        vWeapon:SetText("")
        function vWeapon:Paint(w, h)
            
            local bSelected = (vContentPanel.sClassSelected == t.sClassName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tWeaponsConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(tWeaponInfos.PrintName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vWeapon:DoClick()

            vContentPanel.sClassSelected = t.sClassName
            CreateWeaponInfos(t.sClassName, t, i)

        end

    end

end

-- Open the clothes/equipments menu
function MKPoliceS:OpenClothesMenuOld(tPlayerData, bNoAnim, iConfigId)

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false
    iConfigId = iConfigId or 1

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Vestiaire de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tClothesConfig = MKPoliceS.Config.ClothesConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sModelConfig = ""
    vContentPanel.sCategorySelected = "clothes"
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), color_black)

    end

    local vClothesButton = vgui.Create("DButton", vContentPanel)
    vClothesButton:SetSize(RX(258), RY(50))
    vClothesButton:SetPos(RX(10), RY(10))
    vClothesButton:SetText("")
    function vClothesButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "clothes")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("UNIFORMES", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vClothesButton:DoClick()
        vContentPanel.sCategorySelected = "clothes"
        MKPoliceS:OpenClothesMenuOld(tPlayerData, true)
    end

    local vEquipmentButton = vgui.Create("DButton", vContentPanel)
    vEquipmentButton:SetSize(RX(258), RY(50))
    vEquipmentButton:SetPos(RX(272), RY(10))
    vEquipmentButton:SetText("")
    function vEquipmentButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "equipments")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("ÉQUIPEMENT", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vEquipmentButton:DoClick()
        vContentPanel.sCategorySelected = "equipments"
        MKPoliceS:OpenEquipsMenuOld(tPlayerData, true)
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateClotheInfos(sModelPlayer, tConfig, iConfigId)

        if not isstring(sModelPlayer) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vClothePanel) then vContentPanel.vClothePanel:Remove() end

        local vClothePanel = vgui.Create("DPanel", vContentPanel)
        vClothePanel:SetSize(RX(335), RY(510))
        vClothePanel:SetPos(RX(540), RY(10))
        function vClothePanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tConfig.sModelName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vClothePanel = vClothePanel

        local vClotheModel = vgui.Create("DModelPanel", vClothePanel)
        vClotheModel:SetSize(RX(335), RY(200))
        vClotheModel:SetPos(0, 0)
        vClotheModel:SetCamPos( Vector( 300, 0, 45 ) )
        vClotheModel:SetLookAt( Vector( 0, 0, 34 ) )
        vClotheModel:SetModel(tConfig.sModelPlayer)
        vClotheModel:SetFOV(26)
        vClotheModel.Entity:SetSequence(vClotheModel.Entity:LookupSequence("pose_standing_02"))
        function vClotheModel:LayoutEntity(eEnt) return end

        local sPlayerModel
        local vTakeButton = vgui.Create("DButton", vClothePanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            sPlayerModel = LocalPlayer():GetModel()
            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)

            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText(((sPlayerModel == tConfig.sModelPlayer:lower()) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if (sPlayerModel == tConfig.sModelPlayer:lower()) then
                return notification.AddLegacy("Vous avez déjà cette tenue sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 3 or 4) or 3), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tClothConfig = tClothesConfig[iConfigId]
    vContentPanel.sModelConfig = tClothConfig.sModelPlayer
    CreateClotheInfos(tClothConfig.sModelPlayer, tClothConfig, iConfigId)

    for i, t in ipairs(tClothesConfig) do
        
        local vClothe = vScrollPanel:Add("DButton")
        vClothe:Dock(TOP)
        vClothe:SetTall(RY(50))
        vClothe:DockMargin(0, 0, 0, 0)
        vClothe:SetText("")
        function vClothe:Paint(w, h)
            
            local bSelected = (vContentPanel.sModelConfig == t.sModelPlayer)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tClothesConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(t.sModelName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vClothe:DoClick()

            vContentPanel.sModelConfig = t.sModelPlayer
            CreateClotheInfos(t.sModelPlayer, t, i)

        end

    end

end

-- Open the clothes/equipments menu
function MKPoliceS:OpenEquipsMenuOld(tPlayerData, bNoAnim, iConfigId)

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false
    iConfigId = iConfigId or 1

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Vestiaire de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tEquipsConfig = MKPoliceS.Config.EquipsConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sModelConfig = ""
    vContentPanel.sCategorySelected = "equipments"
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), color_black)

    end

    local vClothesButton = vgui.Create("DButton", vContentPanel)
    vClothesButton:SetSize(RX(258), RY(50))
    vClothesButton:SetPos(RX(10), RY(10))
    vClothesButton:SetText("")
    function vClothesButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "clothes")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("UNIFORMES", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vClothesButton:DoClick()
        vContentPanel.sCategorySelected = "clothes"
        MKPoliceS:OpenClothesMenuOld(tPlayerData, true)
    end

    local vEquipmentButton = vgui.Create("DButton", vContentPanel)
    vEquipmentButton:SetSize(RX(258), RY(50))
    vEquipmentButton:SetPos(RX(272), RY(10))
    vEquipmentButton:SetText("")
    function vEquipmentButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "equipments")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("ÉQUIPEMENT", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vEquipmentButton:DoClick()
        vContentPanel.sCategorySelected = "equipments"
        MKPoliceS:OpenEquipsMenuOld(tPlayerData, true)
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateEquipFrame(sModelPlayer, tConfig, iConfigId)

        if not isstring(sModelPlayer) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vEquipPanel) then vContentPanel.vEquipPanel:Remove() end

        local vEquipPanel = vgui.Create("DPanel", vContentPanel)
        vEquipPanel:SetSize(RX(335), RY(510))
        vEquipPanel:SetPos(RX(540), RY(10))
        function vEquipPanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tConfig.sEntityName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vEquipPanel = vEquipPanel

        local vEquipModel = vgui.Create("SpawnIcon", vEquipPanel)
        vEquipModel:SetSize(RX(335), RY(200))
        vEquipModel:SetPos(0, 0)
        vEquipModel:SetModel(tConfig.sEntityModel)
        vEquipModel:SetTooltip(false)
        vEquipModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vEquipPanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((tConfig.fcCheckAction(LocalPlayer()) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if tConfig.fcCheckAction(LocalPlayer()) then
                return notification.AddLegacy("Vous avez déjà cette objet sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 5 or 6) or 5), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tEquipConfig = tEquipsConfig[iConfigId]
    vContentPanel.sModelConfig = tEquipConfig.sEntityModel
    CreateEquipFrame(tEquipConfig.sEntityModel, tEquipConfig, iConfigId)

    for i, t in ipairs(tEquipsConfig) do
        
        local vEquip = vScrollPanel:Add("DButton")
        vEquip:Dock(TOP)
        vEquip:SetTall(RY(50))
        vEquip:DockMargin(0, 0, 0, 0)
        vEquip:SetText("")
        function vEquip:Paint(w, h)
            
            local bSelected = (vContentPanel.sEntityName == t.sEntityName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tEquipsConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(t.sEntityName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vEquip:DoClick()

            vContentPanel.sEntityName = t.sEntityName
            CreateEquipFrame(t.sEntityModel, t, i)

        end

    end

end

-- Ancien garage (Sunset:Frame jaune) : gardé en secours si le kit SunsetUI
-- n'est pas chargé. Le garage normal est MKPoliceS:OpenVehiclesMenu, plus bas.
function MKPoliceS:OpenVehiclesMenuOld(tPlayerData, bNoAnim, iConfigId)

    if IsValid(self.vVehicleMenu) then
        self.vVehicleMenu:Remove()
    end

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Garage de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vVehicleMenu = vFrame
    local tVehiclesConfig = MKPoliceS.Config.VehiclesConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sClassSelected = ""
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), MKPoliceS:GetColor("yellow_bg1"))
        draw.SimpleText("GARAGE", MKPoliceS:Font("Bold", 26), RX(270), RY(34), color_black, 1, 1)
        
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateVehiclePanel(sClassName, tConfig, iConfigId)

        if not isstring(sClassName) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vVehicleContent) then vContentPanel.vVehicleContent:Remove() end
        local tVehicleInfos = MKPoliceS:GetVehicleInfos(sClassName) or {Name = "Not found"}

        local vVehicleContent = vgui.Create("DPanel", vContentPanel)
        vVehicleContent:SetSize(RX(335), RY(510))
        vVehicleContent:SetPos(RX(540), RY(10))
        function vVehicleContent:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tVehicleInfos["Name"], MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vVehicleContent = vVehicleContent

        local vVehicleModel = vgui.Create("SpawnIcon", vVehicleContent)
        vVehicleModel:SetSize(RX(335), RY(200))
        vVehicleModel:SetPos(0, 0)
        vVehicleModel:SetModel(tVehicleInfos.Model or "models/weapons/w_pist_deagle.mdl")
        vVehicleModel:SetTooltip(false)
        vVehicleModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vVehicleContent)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)
            
            self.sSpawnedVehicle = LocalPlayer():GetNWString("MKPoliceS:SpawnedVehicle", "")
            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((self.sSpawnedVehicle == tConfig.sClassName and "Ranger" or (self.sSpawnedVehicle ~= "" and "Véhicule déjà sorti" or (tConfig.bBuyable and (self.bHavePackage and "Sortir" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Sortir"))), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and (self.sSpawnedVehicle == tConfig.sClassName and 9 or 7) or 8) or (self.sSpawnedVehicle == tConfig.sClassName and 9 or 7)), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tVehicleConfig = tVehiclesConfig[iConfigId]
    vContentPanel.sClassSelected = tVehicleConfig.sClassName
    CreateVehiclePanel(tVehicleConfig.sClassName, tVehicleConfig, iConfigId)

    for i, t in ipairs(tVehiclesConfig) do
        
        local tVehicleInfos = MKPoliceS:GetVehicleInfos(t.sClassName) or {PrintName = "Not found"}
        local vVehicle = vScrollPanel:Add("DButton")
        vVehicle:Dock(TOP)
        vVehicle:SetTall(RY(50))
        vVehicle:DockMargin(0, 0, 0, 0)
        vVehicle:SetText("")
        function vVehicle:Paint(w, h)
            
            local bSelected = (vContentPanel.sClassSelected == t.sClassName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tVehiclesConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(tVehicleInfos.Name, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vVehicle:DoClick()

            vContentPanel.sClassSelected = t.sClassName
            CreateVehiclePanel(t.sClassName, t, i)

        end

    end

end

--------------------------------------------------------------------------
-- Garage de police : menu en Lua pur, style boutique F1 (kit SunsetUI)
-- (09/12/2026, maquette validée par l'utilisateur)
--
--   - prix en SunCoins visible dès la liste (pastille orange + cadenas)
--   - solde affiché en haut, et le solde après achat avant de payer
--   - confirmation avant de dépenser (avant : un clic = achat direct)
--   - pas assez de SunCoins : bouton grisé, ce qu'il manque, « Recharger »
--   - un état clair par véhicule : Gratuit / À débloquer / Débloqué / En service
--
-- Pas de HTML : marche aussi en 32 bits. Le serveur ne change pas :
--   action 7 = sortir, 8 = acheter, 9 = ranger (sv_network.lua). Après un
--   achat, le serveur renvoie l'action 4 : le menu ouvert est mis à jour sur
--   place (GarageRefresh) au lieu d'être recréé.
-- SunsetUI est chargé après cet addon (ordre alphabétique des autoruns) :
-- on ne le lit qu'à l'ouverture du menu.
--------------------------------------------------------------------------

-- Couleurs pré-mélangées sur le fond de la fenêtre (comme SunsetUI.Col)
local tGarageCol = {
    SelBg     = Color(44, 34, 52),    -- ligne choisie : corail 10 %
    SelLine   = Color(220, 107, 69),  -- corail 85 %
    OrBg      = Color(53, 45, 55),    -- pastille prix : orange 14 %
    OrLine    = Color(126, 93, 69),   -- orange 45 %
    CoinLine  = Color(79, 62, 59),    -- carte solde : orange 25 %
    BoxMid    = Color(44, 36, 55),    -- encadré d'achat (dégradé orange -> rose)
    BoxA      = Color(48, 42, 54),
    BoxB      = Color(39, 28, 55),
    BoxLine   = Color(102, 78, 62),   -- orange 35 %
    SumBg     = Color(34, 28, 42),    -- bandeau du solde dans l'encadré
    GrBg      = Color(23, 49, 64),    -- pastille verte
    GrLine    = Color(29, 96, 91),
    BlBg      = Color(33, 44, 79),    -- pastille « En service »
    BlLine    = Color(56, 82, 132),
    BlTxt     = Color(143, 188, 255),
    Soft      = Color(195, 200, 228), -- texte secondaire clair
    Red       = Color(255, 125, 137),
    CoinRim   = Color(255, 217, 122),
    CoinIn    = Color(255, 177, 85),
    CoinTxt   = Color(122, 53, 16),
    PrevTop   = Color(28, 33, 64),    -- fond sombre de l'aperçu 3D
    PrevBot   = Color(14, 17, 36),
    PrevGlow  = Color(255, 122, 72, 20), -- lueur orange en bas de l'aperçu
    ThumbBg   = Color(16, 19, 40),    -- vignettes de la liste
    GrdBox    = Color(24, 31, 60),    -- encadré « réservé au grade »
    MBox      = Color(31, 35, 66),    -- récap dans la confirmation
    MLine     = Color(44, 49, 80),
    Ring      = Color(21, 26, 51),
}

local sGarageStore = "https://sunsetgames.fr/boutique-easyrp/"

-- 1250 -> "1 250"
local function GarageCoins(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    s = s:gsub("^ ", "")
    return (n < 0 and "-" or "") .. s
end

-- Lignes d'un menu depuis sa config : nom propre, catégorie tirée de la
-- description (« [Véhicule d'intervention] ... »), unité, prix, grade.
-- fnInfo(t) renvoie sName, sModel, iGrade (grade imposé, facultatif).
local function ShopEntries(tConfig, fnInfo)
    local tOut = {}
    for i, t in ipairs(tConfig or {}) do
        local sName, sModel, iGradeForce = fnInfo(t)
        sName = tostring(sName or "?")
        local bNew = sName:find("^%s*%[NOUVEAU%]") ~= nil
        sName = string.Trim((sName:gsub("^%s*%b[]%s*", "")))
        local sDesc = tostring(t.sDescription or "")
        local sCat = sDesc:match("^%s*%[(.-)%]")
        local sShort
        if sCat then
            sDesc = string.Trim((sDesc:gsub("^%s*%b[]%s*", "")))
            sShort = sCat:gsub("^[Vv]éhicule%s+", ""):gsub("^[dD]'", "")
            sShort = sShort:sub(1, 1):upper() .. sShort:sub(2)
        elseif bNew then
            sCat, sShort = "Nouveau", "Nouveau"
        end
        local iGrade = tonumber(iGradeForce) or tonumber(t.iGradeMin)
        local e = {
            iId = i,
            t = t,
            sName = sName,
            sModel = sModel,
            sUnit = tostring(t.sRankName or ""),
            sCat = sCat,
            sShort = sShort,
            sDesc = sDesc,
            iPrice = math.max(0, tonumber(t.iCoinsPrice) or 0),
            bBuyable = t.bBuyable == true,
            -- grade minimum (objets de service gratuits), nil = aucun
            iGrade = (t.bBuyable ~= true and iGrade and iGrade > 1) and iGrade or nil,
            sGrade = isstring(t.sGradeName) and t.sGradeName or nil,
            -- modèle introuvable (pack pas installé) : on ne l'affiche pas
            bMissing = not (isstring(sModel) and sModel ~= ""),
        }
        if e.iGrade and not e.sGrade then
            local iTbl = (JobRanksConfig and JobRanksConfig.JobsRankTables and TEAM_POLICE and JobRanksConfig.JobsRankTables[TEAM_POLICE]) or 1
            local tTbl = JobRanks and JobRanks[iTbl]
            e.sGrade = (tTbl and tTbl.NameRanks and tTbl.NameRanks[e.iGrade]) or ("grade " .. e.iGrade)
        end
        tOut[i] = e
    end
    return tOut
end

-- Grade du joueur dans le métier Policier (opti_gms_police_rank)
local function GaragePoliceTable()
    local iTbl = (JobRanksConfig and JobRanksConfig.JobsRankTables and TEAM_POLICE and JobRanksConfig.JobsRankTables[TEAM_POLICE]) or 1
    return JobRanks and JobRanks[iTbl], iTbl
end

-- Renvoie bChef, iRang, sNomDuGrade
local function GarageMyGrade()
    local p = LocalPlayer()
    if not IsValid(p) then return false, 1 end
    if TEAM_CHIEF and p:Team() == TEAM_CHIEF then return true end
    local iRank = isfunction(p.GetJobRank) and tonumber(p:GetJobRank()) or 1
    local tTbl = GaragePoliceTable()
    return false, iRank, tTbl and tTbl.NameRanks and tTbl.NameRanks[iRank]
end

-- Menu commun (garage, armurerie, vestiaire, équipements). S = description du
-- menu (textes, actions réseau, état « sur toi / sorti ») : voir les tShop* plus bas.
local function OpenPoliceShop(self, S, tPlayerData, bNoAnim, iConfigId)

    local SUI = SunsetUI
    if not (SUI and SUI.CreateMenu and SUI.Modal and SUI.Font) then
        return S.fnOld(self, tPlayerData, bNoAnim, iConfigId)
    end

    tPlayerData = istable(tPlayerData) and tPlayerData or {}
    local R = SUI.R
    local tEntries = S.fnEntries()

    -- Deux groupes : service (gratuits, triés par grade) puis premium (par prix)
    local tFree, tPaid = {}, {}
    for _, e in ipairs(tEntries) do
        if not e.bMissing then table.insert(e.bBuyable and tPaid or tFree, e) end
    end
    table.sort(tFree, function(a, b)
        if (a.iGrade or 0) ~= (b.iGrade or 0) then return (a.iGrade or 0) < (b.iGrade or 0) end
        return a.iId < b.iId
    end)
    table.sort(tPaid, function(a, b)
        if a.iPrice ~= b.iPrice then return a.iPrice < b.iPrice end
        return a.iId < b.iId
    end)
    local tFirst = tFree[1] or tPaid[1]
    if not tFirst then return end

    -- Déjà ouvert (le serveur renvoie le menu après un achat) : mise à jour sur place
    local vOld = self[S.sField]
    if IsValid(vOld) and not vOld.bClosing and vOld.ShopRefresh and vOld.sShop == S.sId then
        vOld:ShopRefresh(tPlayerData, iConfigId)
        return
    end
    if not isnumber(iConfigId) or not tEntries[iConfigId] or tEntries[iConfigId].bMissing then iConfigId = tFirst.iId end
    if IsValid(vOld) then vOld:Remove() end

    local C, K = SUI.Col, tGarageCol

    -- Taille de la fenêtre (en rem) : liste sur 2 colonnes si l'écran est assez
    -- large, hauteur calculée pour tout voir sans défiler (défilement en secours
    -- seulement sur les petits écrans)
    local bTwoCols = ScrW() >= R(76)
    local function Lines(n) return bTwoCols and math.ceil(n / 2) or n end
    local nLines = Lines(#tFree) + Lines(#tPaid)
    local fListRem = 1.5 + nLines * 4.4 + ((#tFree > 0 and #tPaid > 0) and 2.1 or 0) + (S.iAll and 0.7 or 0)
    local fInfoRem = bTwoCols and 4.4 or 8.6
    local fWRem = bTwoCols and 73.2 or 52
    local fHRem = math.max(32, 4.35 + fListRem + 0.8 + fInfoRem + 1.15 + 1.2)
    local vMenu, vWin = SUI.CreateMenu({ w = fWRem, h = fHRem, bNotice = false })
    vMenu.tPlayerData = tPlayerData
    vMenu.iSel = iConfigId
    self[S.sField] = vMenu
    vMenu.sShop = S.sId
    function vMenu:CustomRemove() self:Close() end -- action 5 (véhicule sorti)

    ----------------------------------------------------------------------
    -- État du joueur (lu en direct : solde, véhicule sorti, packs achetés)
    ----------------------------------------------------------------------
    local function Coins()
        local p = LocalPlayer()
        if not IsValid(p) or not isfunction(p.GetSunCoins) then return 0 end
        return tonumber(p:GetSunCoins()) or 0
    end

    local function SpawnedClass()
        local p = LocalPlayer()
        return IsValid(p) and p:GetNWString("MKPoliceS:SpawnedVehicle", "") or ""
    end

    local function IsOwned(e)
        if not e.bBuyable then return true end
        if not isnumber(e.t.iUniqueId) then return false end
        return MKPoliceS:HavePackageClient(e.t.iUniqueId, vMenu.tPlayerData) == true
    end

    local function HasGrade(e)
        if not e.iGrade then return true end
        local bChef, iRank = GarageMyGrade()
        return bChef or (iRank or 1) >= e.iGrade
    end

    -- "out" (sorti) | "free" | "grade" (grade trop bas) | "owned" | "locked"
    local function StateOf(e, sSpawned)
        if S.fnActive(e) then return "out" end
        if not e.bBuyable then return HasGrade(e) and "free" or "grade" end
        return IsOwned(e) and "owned" or "locked"
    end

    local function OpenStore()
        local sUrl = (ashop and ashop.Config and isstring(ashop.Config.StoreLink)) and ashop.Config.StoreLink or sGarageStore
        gui.OpenURL(sUrl)
    end

    ----------------------------------------------------------------------
    -- Petits dessins
    ----------------------------------------------------------------------
    local function DrawCoin(cx, cy, r)
        SUI.Disc(cx, cy, r, K.CoinRim)
        SUI.Disc(cx, cy, r - math.max(1, math.Round(r * 0.12)), K.CoinIn)
        draw.SimpleText("S", SUI.Font("Bold", math.Round(r * 1.25) / R(1)), cx, cy, K.CoinTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Pastille alignée à droite sur xr, centrée sur cy ; renvoie sa largeur
    local function DrawPill(xr, cy, sText, cBg, cLine, cTxt, sIcon, cIco, bCoin)
        local sFont = SUI.Font("Bold", bCoin and 0.72 or 0.6)
        local tw = SUI.TextSize(sText, sFont)
        local h = R(1.6)
        local iIco = bCoin and R(0.95) or (sIcon and R(0.7) or 0)
        local iGap = iIco > 0 and R(0.3) or 0
        local iPadL = bCoin and R(0.35) or R(0.55)
        local w = iPadL + iIco + iGap + tw + R(0.55)
        local x, y = xr - w, math.Round(cy - h / 2)
        SUI.BoxStroke(R(0.45), x, y, w, h, cBg, cLine)
        local ix = x + iPadL
        if bCoin then
            DrawCoin(ix + iIco / 2, cy, iIco / 2)
        elseif sIcon == "dot" then
            SUI.Disc(ix + iIco / 2, cy, R(0.18), cIco)
        elseif sIcon then
            SUI.DrawIconC(sIcon, ix + iIco / 2, cy, iIco, cIco)
        end
        draw.SimpleText(sText, sFont, ix + iIco + iGap, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return w
    end

    -- Puce grise (unité, catégorie) alignée à gauche ; renvoie sa largeur
    local function DrawChip(x, cy, sText)
        local sFont = SUI.Font("Bold", 0.55)
        local tw = SUI.TextSize(sText, sFont)
        local w, h = tw + R(0.75), R(1.1)
        draw.RoundedBox(R(0.35), x, math.Round(cy - h / 2), w, h, C.Card2O)
        draw.SimpleText(sText, sFont, x + w / 2, cy, K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return w
    end

    ----------------------------------------------------------------------
    -- Mise en page (rem du kit : 1 rem ~ 21 px en 1080p)
    ----------------------------------------------------------------------
    local W, H = vWin:GetSize()
    local P = R(1.15)
    local iHeadH = R(2.3)
    local iTop = P + iHeadH + R(0.9)
    local iBodyH = H - iTop - P
    local iColGap = R(0.6)
    local iListW = bTwoCols and (R(20.5) * 2 + iColGap) or R(20.5)
    local iDetX = P + iListW + R(1)
    local iDetW = W - iDetX - P

    -- En-tête : pictogramme, titre, solde, fermer
    local vHead = vWin:Add("DPanel")
    vHead:SetPos(P, P)
    vHead:SetSize(W - P * 2, iHeadH)
    function vHead:Paint(w, h)
        SUI.Accent(R(0.65), 0, 0, h, h)
        SUI.DrawIconC("shieldok", h / 2, h / 2, math.Round(h * 0.5), C.White)
        local x = h + R(0.7)
        draw.SimpleText(S.sTitle, SUI.Font("Bold", 1.05), x, h / 2 + R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(S.sSub, SUI.Font("Medium", 0.62), x, h / 2 + R(0.2), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel("")
    vClose:SetSize(iHeadH, iHeadH)
    vClose:SetPos(vHead:GetWide() - iHeadH, 0)
    function vClose:DoClick() vMenu:Close() end

    local iCoinW = R(11.5)
    local vCoin = vHead:Add("DPanel")
    vCoin:SetSize(iCoinW, iHeadH)
    vCoin:SetPos(vHead:GetWide() - iHeadH - R(0.6) - iCoinW, 0)
    function vCoin:Paint(w, h)
        local r = R(0.7)
        draw.RoundedBox(r, 0, 0, w, h, K.CoinLine)
        SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, K.BoxMid, K.BoxA, K.BoxB)
        local iC = R(0.68)
        DrawCoin(R(0.6) + iC, h / 2, iC)
        local x = R(0.6) + iC * 2 + R(0.5)
        draw.SimpleText("TON SOLDE", SUI.Font("Bold", 0.48), x, h / 2 - R(0.02), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        local yB = h / 2 + R(0.95)
        local tw = draw.SimpleText(GarageCoins(Coins()), SUI.Font("Bold", 0.8), x, yB, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("SunCoins", SUI.Font("Bold", 0.52), x + tw + R(0.25), yB - R(0.08), C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    local iPlus = iHeadH - R(0.7)
    local vPlus = vCoin:Add("DButton")
    vPlus:SetText("")
    vPlus:SetCursor("hand")
    vPlus:SetSize(iPlus, iPlus)
    vPlus:SetPos(iCoinW - iPlus - R(0.35), R(0.35))
    vPlus:SetTooltip("Acheter des SunCoins")
    function vPlus:Paint(w, h)
        local bH = self:IsHovered()
        if bH then
            SUI.Accent(R(0.45), 0, 0, w, h)
        else
            SUI.BoxStroke(R(0.45), 0, 0, w, h, K.OrBg, K.OrLine)
        end
        SUI.DrawIconC("plus", w / 2, h / 2, math.Round(h * 0.5), bH and C.White or C.Acc1)
        return true
    end
    function vPlus:DoClick()
        SUI.Sound("click")
        OpenStore()
    end

    if istable(S.tTabs) then
        local iTabW, iTabH = R(7.2), iHeadH - R(0.5)
        local xTab = (vHead:GetWide() - iHeadH - R(0.6) - iCoinW) - R(0.8) - #S.tTabs * iTabW - (#S.tTabs - 1) * R(0.4)
        for k, tTab in ipairs(S.tTabs) do
            local bOn = tTab.sId == S.sId
            local vTab = vHead:Add("DButton")
            vTab:SetText("")
            vTab:SetCursor(bOn and "arrow" or "hand")
            vTab:SetSize(iTabW, iTabH)
            vTab:SetPos(xTab + (k - 1) * (iTabW + R(0.4)), R(0.25))
            function vTab:Paint(w, h)
                if bOn then
                    SUI.Accent(R(0.5), 0, 0, w, h)
                else
                    SUI.BoxStroke(R(0.5), 0, 0, w, h, self:IsHovered() and C.HoverO or C.CardO, C.StrokeO)
                end
                draw.SimpleText(tTab.sLabel, SUI.Font("Bold", 0.66), w / 2, h / 2, bOn and C.White or K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return true
            end
            function vTab:DoClick()
                if bOn then return end
                SUI.Sound("click")
                tTab.fn(vMenu.tPlayerData)
            end
        end
    end

    ----------------------------------------------------------------------
    -- Colonne de gauche : liste des véhicules + encadré « premium »
    ----------------------------------------------------------------------
    -- Encadré du bas : comment on débloque (grade / SunCoins)
    local sInfoT, sInfoB = SUI.Font("Bold", 0.6), SUI.Font("Medium", 0.58)
    local iInfoPad, iInfoIco = R(0.75), R(0.95)
    local iInfoColW = bTwoCols and math.floor((iListW - iInfoPad * 2 - R(1.2)) / 2) or (iListW - iInfoPad * 2)
    local iInfoTxtW = iInfoColW - iInfoIco - R(0.55)
    surface.SetFont(sInfoB)
    local _, iAgH = surface.GetTextSize("Ag")
    local iInfoLineH = math.Round(iAgH * 1.25)
    local iInfoTH = draw.GetFontHeight(sInfoT)
    local tInfo = {}
    if #tFree > 0 then
        table.insert(tInfo, { sIcon = "grade", sTitle = S.sFreeTitle,
            tLines = SUI.Wrap(S.sFreeInfo, sInfoB, iInfoTxtW) })
    end
    if #tPaid > 0 then
        table.insert(tInfo, { sIcon = "coin", sTitle = S.sPaidTitle,
            tLines = SUI.Wrap(S.sPaidInfo, sInfoB, iInfoTxtW) })
    end
    local iInfoGap = R(0.6)
    local iInfoH = iInfoPad * 2
    local iInfoMax = 0
    for k, t in ipairs(tInfo) do
        t.iH = iInfoTH + R(0.2) + #t.tLines * iInfoLineH
        iInfoMax = math.max(iInfoMax, t.iH)
        if not bTwoCols then iInfoH = iInfoH + t.iH + (k > 1 and iInfoGap or 0) end
    end
    if bTwoCols then iInfoH = iInfoH + iInfoMax end

    local bGroups = #tFree > 0 and #tPaid > 0
    local sTopLabel = (#tFree > 0) and (S.sFreeLabel .. " · %d"):format(#tFree) or (S.sPaidLabel .. " · %d"):format(#tPaid)

    -- (plus haut quand il y a le bouton « Tout équiper » à droite du titre)
    local iLabelH = S.iAll and R(1.9) or R(1.2)
    local vLeft = vWin:Add("DPanel")
    vLeft:SetPos(P, iTop)
    vLeft:SetSize(iListW, iBodyH)
    function vLeft:Paint(w, h)
        draw.SimpleText(sTopLabel, SUI.Font("Bold", 0.55), 0, iLabelH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if #tInfo == 0 then return end
        local y = h - iInfoH
        SUI.BoxStroke(R(0.65), 0, y, w, iInfoH, C.CardO, C.StrokeO)
        y = y + iInfoPad
        local y0 = y
        for k, t in ipairs(tInfo) do
            local x0 = iInfoPad
            if bTwoCols then
                x0 = iInfoPad + (k - 1) * (iInfoColW + R(1.2))
                y = y0
                if k > 1 then
                    surface.SetDrawColor(C.StrokeO)
                    surface.DrawRect(x0 - R(0.6), y0, 1, iInfoMax)
                end
            elseif k > 1 then
                surface.SetDrawColor(C.StrokeO)
                surface.DrawRect(iInfoPad, y + iInfoGap / 2, w - iInfoPad * 2, 1)
                y = y + iInfoGap
            end
            local x = x0 + iInfoIco + R(0.55)
            local icx, icy = x0 + iInfoIco / 2, y + iInfoTH / 2
            if t.sIcon == "coin" then
                DrawCoin(icx, icy, iInfoIco / 2)
            else
                SUI.Disc(icx, icy, iInfoIco / 2, K.BlLine)
                SUI.DrawIconC("shieldok", icx, icy, math.Round(iInfoIco * 0.62), C.White)
            end
            draw.SimpleText(t.sTitle, sInfoT, x, y, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            SUI.DrawLines(t.tLines, sInfoB, x, y + iInfoTH + R(0.2), K.Soft, TEXT_ALIGN_LEFT, 1.25)
            y = y + t.iH
        end
    end

    local vScroll = vLeft:Add("SUI.Scroll")
    vScroll:SetPos(0, iLabelH + R(0.3))
    vScroll:SetSize(iListW, iBodyH - iLabelH - R(0.3) - iInfoH - R(0.8))

    local SelectVehicle -- défini plus bas (aperçu 3D)

    local iRowH, iThW, iThH, iThX = R(3.9), R(3.8), R(2.6), R(0.6)
    local function AddRow(i, e, vLine)
        local vRow = vLine:Add("DButton")
        vRow:SetTall(iRowH)
        vRow:SetText("")
        vRow:SetCursor("hand")
        vRow.fHover = 0
        vRow.cTmp = Color(0, 0, 0)

        -- Vignette : icône du modèle (image en cache, pas de 3D)
        if isstring(e.sModel) and e.sModel ~= "" then
            local vIcon = vRow:Add("ModelImage")
            vIcon:SetSize(iThH, iThH)
            vIcon:SetPos(iThX + math.Round((iThW - iThH) / 2), math.Round((iRowH - iThH) / 2))
            vIcon:SetModel(e.sModel)
            vIcon:SetMouseInputEnabled(false)
        end

        function vRow:Paint(w, h)
            local bSel = vMenu.iSel == i
            self.fHover = SUI.Approach(self.fHover, (self:IsHovered() and not bSel) and 1 or 0, 14)
            local r = R(0.7)
            if bSel then
                SUI.BoxStroke(r, 0, 0, w, h, K.SelBg, K.SelLine)
            else
                SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(self.fHover, C.CardO, C.HoverO, self.cTmp), C.StrokeO)
            end
            SUI.BoxStroke(R(0.5), iThX, math.Round((h - iThH) / 2), iThW, iThH, K.ThumbBg, C.StrokeO)

            -- Pastille d'état, à droite
            local st = StateOf(e, SpawnedClass())
            local xr, cy = w - R(0.6), h / 2
            local iPw
            if st == "out" then
                iPw = DrawPill(xr, cy, S.sOutPill, K.BlBg, K.BlLine, K.BlTxt, "dot", K.BlTxt)
            elseif st == "free" then
                iPw = DrawPill(xr, cy, "Gratuit", K.GrBg, K.GrLine, C.Green)
            elseif st == "owned" then
                iPw = DrawPill(xr, cy, "Débloqué", C.Card2O, C.Stroke2O, C.Txt, "check", C.Green)
            elseif st == "grade" then
                iPw = DrawPill(xr, cy, "Grade", K.BlBg, K.BlLine, K.BlTxt, "lock", K.BlTxt)
            else
                iPw = DrawPill(xr, cy, GarageCoins(e.iPrice), K.OrBg, K.OrLine, C.Gold, nil, nil, true)
            end

            -- Nom + puces (unité, catégorie) ; grade trop bas : une puce bleue « Dès <grade> »
            local x = iThX + iThW + R(0.7)
            local sF = SUI.Font("Bold", 0.7)
            draw.SimpleText(SUI.Ellipsis(e.sName, sF, xr - iPw - R(0.6) - x), sF, x, cy - R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            local cx = x
            if st == "grade" then
                local sFC = SUI.Font("Bold", 0.55)
                local iMax = xr - R(0.4) - cx
                local sT = SUI.Ellipsis("Dès " .. tostring(e.sGrade), sFC, iMax - R(0.75))
                local cw, ch = SUI.TextSize(sT, sFC) + R(0.75), R(1.1)
                local cyC = cy + R(0.65)
                SUI.BoxStroke(R(0.35), cx, math.Round(cyC - ch / 2), cw, ch, K.BlBg, K.BlLine)
                draw.SimpleText(sT, sFC, cx + cw / 2, cyC, K.BlTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return true
            end
            if e.sUnit ~= "" then cx = cx + DrawChip(cx, cy + R(0.65), e.sUnit) + R(0.3) end
            if e.sShort then DrawChip(cx, cy + R(0.65), e.sShort) end
            return true
        end

        -- Cadenas sur la vignette (par-dessus l'icône du modèle) : orange = SunCoins, bleu = grade
        function vRow:PaintOver(w, h)
            local st = StateOf(e, SpawnedClass())
            if st ~= "locked" and st ~= "grade" then return end
            local cx, cy, rr = iThX + iThW - R(0.15), math.Round((h - iThH) / 2) + R(0.15), R(0.55)
            SUI.Disc(cx, cy, rr + R(0.12), K.Ring)
            SUI.Disc(cx, cy, rr, st == "grade" and K.BlLine or C.Acc2)
            SUI.DrawIconC("lock", cx, cy, R(0.6), C.White)
        end

        function vRow:DoClick()
            if vMenu.iSel == i then return end
            SUI.Sound("click")
            SelectVehicle(i)
        end
    end

    -- Une ligne = 1 véhicule (petit écran) ou 2 côte à côte
    local function AddGroup(tGroup)
        local iPer = bTwoCols and 2 or 1
        for k = 1, #tGroup, iPer do
            local vLine = vScroll:Add("DPanel")
            vLine:Dock(TOP)
            vLine:SetTall(iRowH)
            vLine:DockMargin(0, 0, 0, R(0.5))
            vLine:SetPaintBackground(false)
            vLine.Paint = nil
            for j = k, math.min(k + iPer - 1, #tGroup) do AddRow(tGroup[j].iId, tGroup[j], vLine) end
            function vLine:PerformLayout(w, h)
                local tKids = self:GetChildren()
                local iW = math.floor((w - iColGap * (iPer - 1)) / iPer)
                for n, v in ipairs(tKids) do
                    v:SetPos((n - 1) * (iW + iColGap), 0)
                    v:SetSize(iW, h)
                end
            end
        end
    end

    AddGroup(tFree)

    -- Ligne de séparation : pièce + « VÉHICULES PREMIUM · n » + trait orange
    if bGroups then
        local vSep = vScroll:Add("DPanel")
        vSep:Dock(TOP)
        vSep:SetTall(R(1.4))
        vSep:DockMargin(0, R(0.25), 0, R(0.45))
        vSep:SetMouseInputEnabled(false)
        local sSep = (S.sPaidLabel .. " · %d"):format(#tPaid)
        function vSep:Paint(w, h)
            local cy = math.Round(h / 2)
            local iC = R(0.42)
            DrawCoin(iC, cy, iC)
            local x = iC * 2 + R(0.4)
            x = x + draw.SimpleText(sSep, SUI.Font("Bold", 0.55), x, cy, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + R(0.6)
            if x < w then
                surface.SetDrawColor(K.OrLine)
                surface.DrawRect(x, cy, w - x, 1)
            end
        end
    end

    AddGroup(tPaid)

    ----------------------------------------------------------------------
    -- Colonne de droite : aperçu 3D, infos, bloc d'action
    ----------------------------------------------------------------------
    local iPrevH = math.max(R(10.2), math.min(iBodyH - R(0.7) - R(6.3) - R(0.8) - R(8.75), math.Round(iDetW * 0.6)))
    local vPrev = vWin:Add("DPanel")
    vPrev:SetPos(iDetX, iTop)
    vPrev:SetSize(iDetW, iPrevH)
    -- Fond sombre (dégradé bleu nuit) + lueur orange en bas, comme un sol éclairé
    function vPrev:Paint(w, h)
        local r = R(0.8)
        draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
        SUI.GradientV(r - 1, 1, 1, w - 2, h - 2, K.PrevTop, K.PrevBot)
        SUI.ClipBegin(r - 1, 1, 1, w - 2, h - 2)
        surface.SetMaterial(SUI.Mat.GradD)
        surface.SetDrawColor(K.PrevGlow)
        surface.DrawTexturedRect(1, math.Round(h * 0.45), w - 2, h - math.Round(h * 0.45) - 1)
        SUI.ClipEnd()
    end
    function vPrev:PaintOver(w, h)
        local e = tEntries[vMenu.iSel]
        if not e then return end
        local st = StateOf(e, SpawnedClass())
        if st ~= "locked" and st ~= "grade" then return end
        local sF = SUI.Font("Bold", 0.6)
        local s = (st == "grade") and ("Réservé au grade %s"):format(tostring(e.sGrade)) or ("Premium · %s SunCoins"):format(GarageCoins(e.iPrice))
        local cT = (st == "grade") and K.BlTxt or C.Gold
        local tw = SUI.TextSize(s, sF)
        local iIco = R(0.65)
        local bw, bh = R(0.55) * 2 + iIco + R(0.3) + tw, R(1.5)
        local x, y = R(0.6), R(0.6)
        draw.RoundedBox(R(0.45), x, y, bw, bh, C.WinTop)
        SUI.DrawIconC("lock", x + R(0.55) + iIco / 2, y + bh / 2, iIco, cT)
        draw.SimpleText(s, sF, x + R(0.55) + iIco + R(0.3), y + bh / 2, cT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vModel = vPrev:Add("DModelPanel")
    vModel:Dock(FILL)
    vModel:SetMouseInputEnabled(false)
    vModel:SetAmbientLight(Color(110, 112, 125))
    vModel:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
    vModel:SetDirectionalLight(BOX_FRONT, Color(200, 200, 210))
    -- La voiture tourne sur elle-même autour du centre de ses bounds (pas de
    -- son origine, souvent sur un essieu) : elle reste au milieu de l'aperçu
    vModel.aSpin = Angle(0, 0, 0)
    vModel.vSpin = Vector(0, 0, 0)
    function vModel:LayoutEntity(eEnt)
        local ang = self.aSpin
        ang.y = (RealTime() * 22) % 360
        eEnt:SetAngles(ang)
        local vC = self.vCenter
        if vC then
            local v = self.vSpin
            v.x, v.y, v.z = vC.x, vC.y, 0
            v:Rotate(ang)
            v.x, v.y = -v.x, -v.y
            eEnt:SetPos(v)
        end
    end

    -- Cadrage. Le FOV des panels 3D GMod est HORIZONTAL : dans un aperçu
    -- très large, l'angle vertical est bien plus petit. On recule donc
    -- jusqu'à ce que la voiture tienne en largeur (diagonale au sol, elle
    -- tourne) ET en hauteur (vue un peu plongeante), avec une marge.
    local fHFov, fElev = 40, math.rad(13)
    local function FitModel()
        local eEnt = vModel:GetEntity()
        if not IsValid(eEnt) then return end
        local vMin, vMax = eEnt:GetRenderBounds()
        vModel.vCenter = (vMin + vMax) * 0.5
        local fL, fW, fH = vMax.x - vMin.x, vMax.y - vMin.y, vMax.z - vMin.z
        local fFoot = math.max(math.sqrt(fL * fL + fW * fW), 1)
        local fTanH = math.tan(math.rad(fHFov / 2))
        local fTanV = fTanH * iPrevH / math.max(iDetW, 1)
        local fHalfH = (fH * math.cos(fElev) + fFoot * math.sin(fElev)) / 2
        local fDist = math.max((fFoot / 2) / fTanH, fHalfH / fTanV) * 1.18
        local vLook = Vector(0, 0, (vMin.z + vMax.z) * 0.5)
        vModel:SetFOV(fHFov)
        vModel:SetLookAt(vLook)
        vModel:SetCamPos(vLook + Vector(math.cos(fElev), 0, math.sin(fElev)) * fDist)
    end

    local iInfoY = iTop + iPrevH + R(0.7)
    local vInfo = vWin:Add("DPanel")
    vInfo:SetPos(iDetX, iInfoY)
    vInfo:SetSize(iDetW, R(6.3))
    vInfo:SetMouseInputEnabled(false)
    function vInfo:Paint(w, h)
        local e = tEntries[vMenu.iSel]
        if not e then return end
        local sFN = SUI.Font("Bold", 1.05)
        draw.SimpleText(SUI.Ellipsis(e.sName, sFN, w), sFN, 0, 0, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local y = draw.GetFontHeight(sFN) + R(0.35)
        local cx = 0
        if e.sUnit ~= "" then cx = cx + DrawChip(cx, y + R(0.55), e.sUnit) + R(0.3) end
        if e.sCat then DrawChip(cx, y + R(0.55), e.sCat) end
        y = y + R(1.1) + R(0.45)
        local sFD = SUI.Font("Medium", 0.64)
        SUI.DrawLines(SUI.Wrap(e.sDesc, sFD, w, 3), sFD, 0, y, K.Soft, TEXT_ALIGN_LEFT, 1.3)
    end

    -- Bloc d'action (en bas) : encadré d'achat ou ligne d'état + boutons
    local iActPad, iBtnH = R(0.8), R(2.4)
    local vAct = vWin:Add("DPanel")

    local vMain = vAct:Add("SUI.Button")      -- Débloquer / Sortir (dégradé)
    vMain:SetStyle("accent")
    vMain:SetFontSize(0.78)

    local vSec = vAct:Add("SUI.Button")       -- Ranger
    vSec:SetStyle("ghost")
    vSec:SetFontSize(0.74)

    local vOff = vAct:Add("SUI.Button")       -- bouton grisé (impossible pour l'instant)
    vOff:SetStyle("ghost")
    vOff:SetFontSize(0.74)
    vOff:SetEnabled(false)

    local vRecharge = vAct:Add("SUI.Button")  -- ouvre la boutique (SunCoins)
    vRecharge:SetStyle("ghost")
    vRecharge:SetFontSize(0.74)
    vRecharge:SetIcon("plus")
    vRecharge:SetLabel("Recharger")
    vRecharge.cTextOverride = C.Acc1
    function vRecharge:DoClick() OpenStore() end

    local function ComputeAction()
        local e = tEntries[vMenu.iSel]
        local sSp = SpawnedClass()
        local st = StateOf(e, sSp)
        local sMode, sOut
        if st == "grade" then
            sMode = "grade"
        elseif st == "locked" then
            sMode = (Coins() >= e.iPrice) and "buy" or "poor"
        elseif st == "out" then
            sMode = S.bExclusive and "ranger" or "taken"
        elseif S.bExclusive and sSp ~= "" then
            sMode = "blocked"
            for _, o in ipairs(tEntries) do
                if o.t.sClassName == sSp then sOut = o.sName break end
            end
        else
            sMode = "sortir"
        end
        return e, st, sMode, sOut
    end

    local function RefreshAction(bForce)
        local e, st, sMode, sOut = ComputeAction()
        local sKey = vMenu.iSel .. "|" .. st .. "|" .. sMode .. "|" .. tostring(vMenu.bPending) .. "|" .. tostring(vMenu.iBought)
        if not bForce and sKey == vAct.sKey then return end
        vAct.sKey, vAct.e, vAct.st, vAct.sMode, vAct.sOut = sKey, e, st, sMode, sOut

        local bBox = sMode == "buy" or sMode == "poor" or sMode == "grade"
        local iH = bBox and R(8.75) or R(5.7)
        vAct:SetSize(iDetW, iH)
        vAct:SetPos(iDetX, iTop + iBodyH - iH)

        local w = iDetW - iActPad * 2
        local yB = iH - iActPad - iBtnH
        vMain:SetVisible(false)
        vSec:SetVisible(false)
        vOff:SetVisible(false)
        vRecharge:SetVisible(false)

        if sMode == "buy" then
            vMain:SetVisible(true)
            vMain:SetIcon("lock")
            vMain:SetLabel(vMenu.bPending and "Achat en cours..." or ("Débloquer pour %s SunCoins"):format(GarageCoins(e.iPrice)))
            vMain:SetEnabled(not vMenu.bPending)
            vMain:SetPos(iActPad, yB)
            vMain:SetSize(w, iBtnH)
        elseif sMode == "poor" then
            local iRW = vRecharge:GetContentWide()
            vRecharge:SetVisible(true)
            vRecharge:SetPos(iActPad + w - iRW, yB)
            vRecharge:SetSize(iRW, iBtnH)
            vOff:SetVisible(true)
            vOff:SetIcon("lock")
            vOff:SetLabel("Pas assez de SunCoins")
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w - iRW - R(0.5), iBtnH)
        elseif sMode == "grade" then
            vOff:SetVisible(true)
            vOff:SetIcon("lock")
            vOff:SetLabel(("Grade %s requis"):format(tostring(e.sGrade)))
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w, iBtnH)
        elseif sMode == "sortir" then
            vMain:SetVisible(true)
            vMain:SetIcon(nil)
            vMain:SetLabel(S.sTakeBtn)
            vMain:SetEnabled(true)
            vMain:SetPos(iActPad, yB)
            vMain:SetSize(w, iBtnH)
        elseif sMode == "ranger" then
            vSec:SetVisible(true)
            vSec:SetLabel("Ranger le véhicule")
            vSec:SetPos(iActPad, yB)
            vSec:SetSize(w, iBtnH)
        else
            vOff:SetVisible(true)
            vOff:SetIcon(nil)
            vOff:SetLabel(sMode == "taken" and S.sTakenBtn or "Range d'abord ton autre véhicule")
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w, iBtnH)
        end
    end

    -- Solde, véhicule sorti, achat : tout peut changer menu ouvert
    function vAct:Think() RefreshAction(false) end

    function vAct:Paint(w, h)
        local e, sMode = self.e, self.sMode
        if not e then return end
        local r = R(0.8)

        -- Véhicule de service réservé à un grade plus haut
        if sMode == "grade" then
            SUI.BoxStroke(r, 0, 0, w, h, K.GrdBox, K.BlLine)
            local x, y, s = iActPad, iActPad, R(2)
            draw.RoundedBox(R(0.55), x, y, s, s, K.BlLine)
            SUI.DrawIconC("shieldok", x + s / 2, y + s / 2, R(1.05), C.White)
            draw.SimpleText("Gratuit", SUI.Font("Bold", 1.1), w - iActPad, y + s / 2, C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local tx = x + s + R(0.6)
            local iTW = w - iActPad - R(4.5) - tx
            local sFT = SUI.Font("Bold", 0.75)
            draw.SimpleText(SUI.Ellipsis(("Réservé au grade %s"):format(tostring(e.sGrade)), sFT, iTW), sFT, tx, y + s / 2 + R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            local sFS0 = SUI.Font("SemiBold", 0.6)
            draw.SimpleText(SUI.Ellipsis("Tu l'auras gratuitement en atteignant ce grade.", sFS0, iTW), sFS0, tx, y + s / 2 + R(0.15), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- Bandeau : ton grade / temps de jeu restant
            local yS, iSH = y + s + R(0.6), R(1.55)
            draw.RoundedBox(R(0.45), iActPad, yS, w - iActPad * 2, iSH, K.SumBg)
            local sFS, sFSB = SUI.Font("SemiBold", 0.6), SUI.Font("Bold", 0.6)
            local cy = yS + iSH / 2
            local _, iRank, sRank = GarageMyGrade()
            local rx = w - iActPad - R(0.6)
            -- Pas de temps restant affiché (choix de l'utilisateur : ça peut démotiver)
            rx = rx - draw.SimpleText("Monte en grade en jouant policier", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local lx = iActPad + R(0.6)
            lx = lx + draw.SimpleText("Ton grade : ", sFS, lx, cy, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(SUI.Ellipsis(tostring(sRank or ("grade " .. tostring(iRank or 1))), sFSB, rx - R(0.5) - lx), sFSB, lx, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end

        if sMode == "buy" or sMode == "poor" then
            draw.RoundedBox(r, 0, 0, w, h, K.BoxLine)
            SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, K.BoxMid, K.BoxA, K.BoxB)

            -- Cadenas, titre, prix
            local x, y, s = iActPad, iActPad, R(2)
            SUI.Accent(R(0.55), x, y, s, s)
            SUI.DrawIconC("lock", x + s / 2, y + s / 2, R(0.9), C.White)
            local sFP = SUI.Font("Bold", 1.3)
            local sPrice = GarageCoins(e.iPrice)
            local pw = SUI.TextSize(sPrice, sFP)
            draw.SimpleText(sPrice, sFP, w - iActPad, y + s / 2, C.Gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local iC = R(0.65)
            DrawCoin(w - iActPad - pw - R(0.35) - iC, y + s / 2, iC)
            local tx = x + s + R(0.6)
            draw.SimpleText(S.sPremiumTitle, SUI.Font("Bold", 0.75), tx, y + s / 2 + R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(S.sPremiumSub, SUI.Font("SemiBold", 0.6), tx, y + s / 2 + R(0.15), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- Bandeau : solde actuel / après l'achat (ou ce qu'il manque)
            local yS, iSH = y + s + R(0.6), R(1.55)
            draw.RoundedBox(R(0.45), iActPad, yS, w - iActPad * 2, iSH, K.SumBg)
            local sFS, sFSB = SUI.Font("SemiBold", 0.6), SUI.Font("Bold", 0.6)
            local iCoins = Coins()
            local cy = yS + iSH / 2
            local lx = iActPad + R(0.6)
            lx = lx + draw.SimpleText("Ton solde : ", sFS, lx, cy, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(GarageCoins(iCoins), sFSB, lx, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local rx = w - iActPad - R(0.6)
            if sMode == "buy" then
                rx = rx - draw.SimpleText(GarageCoins(iCoins - e.iPrice), sFSB, rx, cy, C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Après l'achat : ", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                rx = rx - draw.SimpleText(GarageCoins(e.iPrice - iCoins) .. " SunCoins", sFSB, rx, cy, K.Red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Il te manque : ", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            return
        end

        SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        local sLine, cLine, sIcon = S.sFreeLine, C.Green, "check"
        if sMode == "ranger" or sMode == "taken" then
            sLine, cLine, sIcon = S.sOutLine, K.BlTxt, "info"
        elseif sMode == "blocked" then
            sLine, cLine, sIcon = ("Ton %s est déjà sorti."):format(self.sOut or "véhicule"), C.Gold, "alert"
        elseif e.bBuyable then
            sLine = (vMenu.iBought == e.iId) and S.sBoughtLine or S.sOwnedLine
        elseif e.iGrade then
            sLine = GarageMyGrade() and S.sChefLine
                or ("Débloqué par ton grade (dès %s), gratuit."):format(tostring(e.sGrade))
        end
        local iI = R(1.05)
        local cy = iActPad + iI / 2
        SUI.DrawIconC(sIcon, iActPad + iI / 2, cy, iI, cLine)
        local sF = SUI.Font("Bold", 0.66)
        draw.SimpleText(SUI.Ellipsis(sLine, sF, w - iActPad * 2 - iI - R(0.5)), sF, iActPad + iI + R(0.5), cy, cLine, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local function SendAction(iAction, iId)
        net.Start("MKPoliceS:ActionsMenu")
            net.WriteUInt(iAction, 8)
            net.WriteUInt(iId, 16)
        net.SendToServer()
    end

    -- Bouton « Tout équiper » (vestiaire, onglet équipement) à droite du titre
    -- de la liste : le serveur donne tout l'équipement de service d'un coup.
    if S.iAll then
        local iAllH = R(1.55)
        local vAll = vLeft:Add("SUI.Button")
        vAll:SetStyle("success")
        vAll:SetIcon("check")
        vAll:SetLabel(S.sAllBtn or "Tout équiper")
        vAll:SetFontSize(0.6)
        vAll:SetRadius(R(0.45))
        vAll:SizeToLabel()
        vAll:SetTall(iAllH)
        vAll:SetPos(iListW - vAll:GetWide(), math.Round((iLabelH - iAllH) / 2))
        vAll:SetTooltip(S.sAllTip)
        function vAll:DoClick()
            if (self.fNext or 0) > CurTime() then return end
            self.fNext = CurTime() + 1
            SendAction(S.iAll, 0)
        end
    end

    ----------------------------------------------------------------------
    -- Confirmation d'achat
    ----------------------------------------------------------------------
    local function OpenConfirm()
        local e = tEntries[vMenu.iSel]
        if not e or StateOf(e, SpawnedClass()) ~= "locked" or vMenu.bPending then return end
        if IsValid(vMenu.vConfirm) then vMenu.vConfirm:Remove() end

        local vCard, vOv = SUI.Modal(vWin, R(21), R(19))
        vMenu.vConfirm = vOv

        local fnBase = vCard.Paint
        function vCard:Paint(w, h)
            fnBase(self, w, h)
            local iCoins = Coins()
            local cx = w / 2
            DrawCoin(cx, R(2.5), R(1.35))
            draw.SimpleText(S.sConfirmTitle, SUI.Font("Bold", 0.95), cx, R(4.3), C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local sFN = SUI.Font("SemiBold", 0.65)
            draw.SimpleText(SUI.Ellipsis(e.sName, sFN, w - R(2.4)), sFN, cx, R(5.7), K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            -- Récap : prix, solde, après l'achat
            local bx, by, bw, bh = R(1.2), R(7.1), w - R(2.4), R(5)
            SUI.BoxStroke(R(0.6), bx, by, bw, bh, K.MBox, K.MLine)
            local sFL, sFV = SUI.Font("SemiBold", 0.64), SUI.Font("Bold", 0.64)
            local lx, rx = bx + R(0.75), bx + bw - R(0.75)
            local function Row(yc, sLabel, sValue, cValue)
                draw.SimpleText(sLabel, sFL, lx, yc, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(sValue, sFV, rx, yc, cValue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            Row(by + R(1.0), "Prix", GarageCoins(e.iPrice) .. " SunCoins", C.Gold)
            Row(by + R(2.2), "Ton solde", GarageCoins(iCoins), C.Txt)
            surface.SetDrawColor(K.MLine)
            surface.DrawRect(lx, by + R(3.1), rx - lx, 1)
            Row(by + R(4.0), "Après l'achat", GarageCoins(iCoins - e.iPrice), iCoins >= e.iPrice and C.Txt or K.Red)

            local sFT = SUI.Font("Medium", 0.58)
            local tLines = SUI.Wrap(S.sConfirmNote, sFT, w - R(3), 2)
            SUI.DrawLines(tLines, sFT, cx, by + bh + R(0.7), C.Muted, TEXT_ALIGN_CENTER, 1.3)
        end

        local iBH = R(2.3)
        local iBY = vCard:GetTall() - R(1.2) - iBH
        local iBW = math.floor((vCard:GetWide() - R(2.4) - R(0.6)) / 2)

        local vNo = vCard:Add("SUI.Button")
        vNo:SetStyle("ghost")
        vNo:SetLabel("Annuler")
        vNo:SetPos(R(1.2), iBY)
        vNo:SetSize(iBW, iBH)
        function vNo:DoClick() vOv:Close() end

        local vYes = vCard:Add("SUI.Button")
        vYes:SetStyle("accent")
        vYes:SetLabel(("Confirmer · %s"):format(GarageCoins(e.iPrice)))
        vYes:SetPos(vCard:GetWide() - R(1.2) - iBW, iBY)
        vYes:SetSize(iBW, iBH)
        function vYes:DoClick()
            if vMenu.bPending then return end
            if Coins() < e.iPrice then
                vOv:Close()
                SUI.Toast(vWin, "Pas assez de SunCoins", 2, C.Red)
                return
            end
            vMenu.bPending = true
            MKPoliceS.tGarageBought = { iId = e.iId, sShop = S.sId, fTime = CurTime() }
            SendAction(S.iBuy, e.iId)
            vOv:Close()
            -- Sans réponse (refus du serveur, déjà notifié par DarkRP) : on débloque le bouton
            timer.Simple(4, function()
                if IsValid(vMenu) then vMenu.bPending = nil end
            end)
        end
    end

    function vMain:DoClick()
        local sMode = vAct.sMode
        if sMode == "buy" then
            OpenConfirm()
        elseif sMode == "sortir" then
            SendAction(S.iTake, vMenu.iSel)
        end
    end

    function vSec:DoClick()
        if vAct.sMode == "ranger" and S.iStore then SendAction(S.iStore, vMenu.iSel) end
    end

    ----------------------------------------------------------------------
    -- Sélection, retour du serveur après un achat
    ----------------------------------------------------------------------
    SelectVehicle = function(i)
        local e = tEntries[i]
        if not e then return end
        vMenu.iSel = i
        if vMenu.iBought ~= i then vMenu.iBought = nil end
        if IsValid(vMenu.vConfirm) then vMenu.vConfirm:Remove() end
        if isstring(e.sModel) and e.sModel ~= "" then
            vModel:SetModel(e.sModel)
            if S.fnPrepare and IsValid(vModel:GetEntity()) then S.fnPrepare(vModel:GetEntity()) end
            FitModel()
        end
        RefreshAction(true)
    end

    function vMenu:ShopRefresh(tData, iId)
        if istable(tData) then self.tPlayerData = tData end
        self.bPending = nil
        if not tEntries[iId] or tEntries[iId].bMissing then iId = self.iSel end
        local tB = MKPoliceS.tGarageBought
        if tB and tB.sShop == S.sId and tB.iId == iId and CurTime() - tB.fTime < 20 and IsOwned(tEntries[iId]) then
            MKPoliceS.tGarageBought = nil
            self.iBought = iId
            SUI.Toast(vWin, S.sToastBought, 2, C.Green)
        end
        SelectVehicle(iId)
    end

    SelectVehicle(iConfigId)

end

----------------------------------------------------------------------
-- Les quatre menus : textes, actions réseau (voir server/sv_network.lua)
-- et état « en service / sur toi ».
----------------------------------------------------------------------
local function ShopLocal() local p = LocalPlayer() return IsValid(p) and p or nil end

local tShopVehicles = {
    sId = "vehicles", sField = "vVehicleMenu",
    fnOld = function(self, ...) return self:OpenVehiclesMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.VehiclesConfig, function(t)
            local tI = (isstring(t.sClassName) and MKPoliceS:GetVehicleInfos(t.sClassName)) or {}
            return tI.Name or t.sClassName, tI.Model
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        local s = p and p:GetNWString("MKPoliceS:SpawnedVehicle", "") or ""
        return s ~= "" and s == e.t.sClassName
    end,
    bExclusive = true, iTake = 7, iBuy = 8, iStore = 9,
    sTitle = "Garage de Police", sSub = "Véhicules de fonction · Police Nationale",
    sFreeLabel = "VÉHICULES DE SERVICE", sPaidLabel = "VÉHICULES PREMIUM",
    sFreeTitle = "Véhicules de service", sPaidTitle = "Véhicules premium",
    sFreeInfo = "Gratuits : ils se débloquent en montant en grade dans la police. Le Chef de Police les a tous.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu les sors gratuitement, autant de fois que tu veux.",
    sOutPill = "En service",
    sTakeBtn = "Sortir le véhicule", sTakenBtn = "Ranger le véhicule",
    sFreeLine = "Véhicule de service, gratuit pour tous les policiers.",
    sOutLine = "En service : range-le ici quand tu as fini.",
    sOwnedLine = "Débloqué : il est à toi, sors-le quand tu veux.",
    sBoughtLine = "Débloqué ! Il est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : véhicule de service gratuit.",
    sPremiumTitle = "Véhicule premium à débloquer", sPremiumSub = "Un seul achat, il reste à toi ensuite.",
    sConfirmTitle = "Débloquer ce véhicule ?",
    sConfirmNote = "Le véhicule reste débloqué sur ton compte : tu pourras le sortir quand tu veux.",
    sToastBought = "Véhicule débloqué !",
}

local tShopWeapons = {
    sId = "weapons", sField = "vWeaponMenu",
    fnOld = function(self, ...) return self:OpenWeaponMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.WeaponsConfig, function(t)
            local tI = (isstring(t.sClassName) and MKPoliceS:GetWeaponInfos(t.sClassName)) or {}
            -- le serveur refuse les armes « Policier » au Stagiaire (grade 1)
            return tI.PrintName or t.sClassName, tI.WorldModel, (t.sRankName == "Policier") and 2 or nil
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isstring(e.t.sClassName) and p:HasWeapon(e.t.sClassName)
    end,
    iTake = 1, iBuy = 2,
    sTitle = "Armurerie de Police", sSub = "Armes de service · Police Nationale",
    sFreeLabel = "ARMES DE SERVICE", sPaidLabel = "ARMES PREMIUM",
    sFreeTitle = "Armes de service", sPaidTitle = "Armes premium",
    sFreeInfo = "Gratuites pour les policiers, dès le grade de Gardien de la Paix. Le Chef de Police les a toutes.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu la prends gratuitement à chaque service.",
    sOutPill = "Sur toi",
    sTakeBtn = "Prendre l'arme", sTakenBtn = "Déjà sur toi",
    sFreeLine = "Arme de service, gratuite pour tous les policiers.",
    sOutLine = "Tu as déjà cette arme sur toi.",
    sOwnedLine = "Débloquée : elle est à toi, prends-la quand tu veux.",
    sBoughtLine = "Débloquée ! Elle est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : arme de service gratuite.",
    sPremiumTitle = "Arme premium à débloquer", sPremiumSub = "Un seul achat, elle reste à toi ensuite.",
    sConfirmTitle = "Débloquer cette arme ?",
    sConfirmNote = "L'arme reste débloquée sur ton compte : tu pourras la prendre à chaque service.",
    sToastBought = "Arme débloquée !",
}

-- Vestiaire : deux onglets (uniformes / équipement) dans la même fenêtre
local tVestiaireTabs = {
    { sId = "clothes", sLabel = "Uniformes", fn = function(tData) MKPoliceS:OpenClothesMenu(tData, true) end },
    { sId = "equips", sLabel = "Équipement", fn = function(tData) MKPoliceS:OpenEquipsMenu(tData, true) end },
}

local tShopClothes = {
    sId = "clothes", sField = "vWeaponMenu", tTabs = tVestiaireTabs,
    fnOld = function(self, ...) return self:OpenClothesMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.ClothesConfig, function(t)
            return t.sModelName, t.sModelPlayer
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isstring(e.t.sModelPlayer) and string.lower(p:GetModel() or "") == string.lower(e.t.sModelPlayer)
    end,
    -- pose debout pour l'aperçu (comme l'ancien vestiaire)
    fnPrepare = function(eEnt)
        local iSeq = eEnt:LookupSequence("pose_standing_02")
        if not iSeq or iSeq < 0 then iSeq = eEnt:LookupSequence("idle_all_01") end
        if iSeq and iSeq >= 0 then eEnt:SetSequence(iSeq) end
    end,
    iTake = 3, iBuy = 4,
    sTitle = "Vestiaire de Police", sSub = "Uniformes · Police Nationale",
    sFreeLabel = "UNIFORMES DE SERVICE", sPaidLabel = "UNIFORMES PREMIUM",
    sFreeTitle = "Uniformes de service", sPaidTitle = "Uniformes premium",
    sFreeInfo = "Gratuits pour tous les policiers, change de tenue quand tu veux.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu la mets gratuitement à chaque service.",
    sOutPill = "Portée",
    sTakeBtn = "Mettre la tenue", sTakenBtn = "Tu la portes déjà",
    sFreeLine = "Uniforme de service, gratuit pour tous les policiers.",
    sOutLine = "Tu portes déjà cette tenue.",
    sOwnedLine = "Débloquée : elle est à toi, mets-la quand tu veux.",
    sBoughtLine = "Débloquée ! Elle est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : uniforme de service gratuit.",
    sPremiumTitle = "Tenue premium à débloquer", sPremiumSub = "Un seul achat, elle reste à toi ensuite.",
    sConfirmTitle = "Débloquer cette tenue ?",
    sConfirmNote = "La tenue reste débloquée sur ton compte : tu pourras la mettre à chaque service.",
    sToastBought = "Tenue débloquée !",
}

local tShopEquips = {
    sId = "equips", sField = "vWeaponMenu", tTabs = tVestiaireTabs,
    fnOld = function(self, ...) return self:OpenEquipsMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.EquipsConfig, function(t)
            -- le serveur refuse le tazer au Stagiaire (grade 1)
            return t.sEntityName, t.sEntityModel, (t.sEntityName == "Tazer") and 2 or nil
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isfunction(e.t.fcCheckAction) and e.t.fcCheckAction(p) == true
    end,
    iTake = 5, iBuy = 6, iAll = 10,
    sAllBtn = "Tout équiper",
    sAllTip = "Radio, menottes, carnet d'amendes, spray au poivre, tazer (selon ton grade) et ton meilleur kevlar",
    sTitle = "Vestiaire de Police", sSub = "Équipement · Police Nationale",
    sFreeLabel = "ÉQUIPEMENT DE SERVICE", sPaidLabel = "ÉQUIPEMENT PREMIUM",
    sFreeTitle = "Équipement de service", sPaidTitle = "Équipement premium",
    sFreeInfo = "Gratuit pour tous les policiers. Le tazer s'obtient dès le grade de Gardien de la Paix.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu le prends gratuitement à chaque service.",
    sOutPill = "Sur toi",
    sTakeBtn = "Prendre", sTakenBtn = "Déjà sur toi",
    sFreeLine = "Équipement de service, gratuit pour tous les policiers.",
    sOutLine = "Tu l'as déjà sur toi.",
    sOwnedLine = "Débloqué : il est à toi, prends-le quand tu veux.",
    sBoughtLine = "Débloqué ! Il est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : équipement de service gratuit.",
    sPremiumTitle = "Équipement premium à débloquer", sPremiumSub = "Un seul achat, il reste à toi ensuite.",
    sConfirmTitle = "Débloquer cet équipement ?",
    sConfirmNote = "L'équipement reste débloqué sur ton compte : tu pourras le prendre à chaque service.",
    sToastBought = "Équipement débloqué !",
}

function MKPoliceS:OpenVehiclesMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopVehicles, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenWeaponMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopWeapons, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenClothesMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopClothes, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenEquipsMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopEquips, tPlayerData, bNoAnim, iConfigId)
end

