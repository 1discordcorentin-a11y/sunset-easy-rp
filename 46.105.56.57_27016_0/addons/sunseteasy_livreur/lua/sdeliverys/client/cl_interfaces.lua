-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/client/cl_interfaces.lua
-- Open the tool config menu
function SDeliverys:OpenToolMenu(vecPos)

    if not isvector(vecPos) then return end
	if not SDeliverys.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if IsValid(self.vToolMenu) then
        self.vToolMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(400), RY(180))
    vFrame:Center()
    vFrame:SetTitle("SunsetEasy - Configuration")
    vFrame:MakePopup()

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vToolMenu = vFrame

    local vTextEntry = vgui.Create("DTextEntry", vFrame)
    vTextEntry:Dock(TOP)
    vTextEntry:DockMargin(RX(15), RY(15), RX(15), RY(5))
    vTextEntry:SetTall(RY(40))
    vTextEntry:SetText("")
    vTextEntry:SetPlaceholderText("Nom du point")
    vTextEntry:SetPlaceholderColor(color_white)
    vTextEntry:SetFont(SDeliverys:Font("Medium", 18))
    vTextEntry:SetTextColor(color_white)
    vTextEntry:SetDrawLanguageID(false)
    function vTextEntry:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        draw.SimpleText((#self:GetText() >= 1 and "" or self:GetPlaceholderText()), self:GetFont(), RX(10), h / 2 - RY(1), (#self:GetText() >= 1 and self:GetTextColor() or self:GetPlaceholderColor()), 0, 1)

    end

    local vValidate = vgui.Create("DButton", vFrame)
    vValidate:Dock(BOTTOM)
    vValidate:DockMargin(RX(15), RY(5), RX(15), RY(15))
    vValidate:SetTall(RY(40))
    vValidate:SetText("")
    function vValidate:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText("Valider", SDeliverys:Font("Medium", 18), w / 2, h / 2, color_white, 1, 1)

    end
    function vValidate:DoClick()

        local sPointName = vTextEntry:GetText()
        if not isstring(sPointName) or #sPointName < 1 then return end

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(1, 8)
            net.WriteString(sPointName)
            net.WriteVector(vecPos)
        net.SendToServer()

    end

end

-- Open the main menu
function SDeliverys:OpenMainMenu(bNoAnim)

    bNoAnim = bNoAnim or false
	if not SDeliverys.Config.DeliveryJobs[team.GetName(LocalPlayer():Team())] then return end

    if IsValid(self.vMainMenu) then
        self.vMainMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(400), RY(400))
    vFrame:Center()
    vFrame:SetTitle("SunsetEasy - Livraisons")
    vFrame:MakePopup()
    vFrame.tPanels = {}
    function vFrame:CustomPaint(w, h)

        draw.SimpleText(("Bonjour à vous %s"):format(LocalPlayer():Nick()), SDeliverys:Font("Bold", 22), w / 2, RY(80), color_white, 1, 1)

        draw.DrawText("Nous vous souhaitons la bienvenue dans notre\nentreprise de livraison.", SDeliverys:Font("Medium", 20), w / 2, RY(105), color_white, 1, 1)
        draw.DrawText("Nous proposons des misssions de livraison simple\navec une bonne prime à la clé.", SDeliverys:Font("Medium", 20), w / 2, RY(150), color_white, 1, 1)
        draw.DrawText("A vous de faire du bon boulot", SDeliverys:Font("Bold", 22), w / 2, RY(205), color_white, 1, 1)

    end
    function vFrame:Clear()

        for i, v in ipairs(self.tPanels) do
            if IsValid(v) then
                v:Remove()
            end
        end

    end

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local iAmountPrime = (LocalPlayer():GetMissionWinning() or 0)
    if LocalPlayer():CanReceiveMoney() and iAmountPrime ~= 0 then
        
        local vMoneyButton = vgui.Create("DButton", vFrame)
        vMoneyButton:Dock(BOTTOM)
        vMoneyButton:DockMargin(RX(15), RY(5), RX(15), RY(15))
        vMoneyButton:SetTall(RY(40))
        vMoneyButton:SetText("")
        function vMoneyButton:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("green_bg2"))
            draw.SimpleText(("Recupèrer ma prime (%s)"):format(DarkRP.formatMoney(iAmountPrime)), SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  
    
        end
        function vMoneyButton:DoClick()
    
            net.Start("SDeliverys:ActionsMenu")
                net.WriteUInt(3, 8)
            net.SendToServer()
    
        end

        vFrame.tPanels[#vFrame.tPanels + 1] = vMoneyButton

    end 

    local vTakeMission = vgui.Create("DButton", vFrame)
    vTakeMission:Dock(BOTTOM)
    vTakeMission:DockMargin(RX(15), RY(5), RX(15), RY((iAmountPrime ~= 0 and 5 or 20)))
    vTakeMission:SetTall(RY(40))
    vTakeMission:SetText("")
    function vTakeMission:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText("Prendre une mission", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vTakeMission:DoClick()

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(2, 8)
        net.SendToServer()

    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vTakeMission

    local vStoreButton = vgui.Create("DButton", vFrame)
    vStoreButton:Dock(BOTTOM)
    vStoreButton:DockMargin(RX(15), RY(5), RX(15), RY(5))
    vStoreButton:SetTall(RY(40))
    vStoreButton:SetText("")
    function vStoreButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("yellow_bg1"))
        draw.SimpleText("Boutique", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vStoreButton:DoClick()
        SDeliverys:ShowStoreMenu(vFrame)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vStoreButton

end

-- Open the store menu
function SDeliverys:ShowStoreMenu(vFrame)

    if not IsValid(vFrame) then return end

    vFrame:Clear()
    vFrame.CustomPaint = nil

    local vScrollList = vgui.Create("DScrollPanel", vFrame)
    vScrollList:Dock(FILL)
    vScrollList:DockMargin(RX(15), RY(15), RX(15), RY(15))
    vScrollList:GetVBar():SetWide(0)

    vFrame.tPanels[#vFrame.tPanels + 1] = vScrollList

    for sBoostId, t in pairs(SDeliverys.Config.ShopConfig) do
        
        local vBoostButton = vgui.Create("DButton", vScrollList)
        vBoostButton:Dock(TOP)
        vBoostButton:DockMargin(0, 0, 0, RY(5))
        vBoostButton:SetTall(RY(40))
        vBoostButton:SetText("")
        function vBoostButton:Paint(w, h)

            draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("black_bg5"))
            draw.SimpleText(t.sName, SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 18), w / 2, h / 2, color_white, 1, 1)  

        end
        function vBoostButton:DoClick()
            SDeliverys:ShowBoostMenu(sBoostId, vFrame)
        end

    end

    local vStoreButton = vgui.Create("DButton", vFrame)
    vStoreButton:Dock(BOTTOM)
    vStoreButton:DockMargin(RX(15), RY(5), RX(15), RY(20))
    vStoreButton:SetTall(RY(40))
    vStoreButton:SetText("")
    function vStoreButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("red_bg1"))
        draw.SimpleText("Retourner au menu", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vStoreButton:DoClick()
        SDeliverys:OpenMainMenu(true)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vStoreButton

end

-- Show the boost menu
function SDeliverys:ShowBoostMenu(sBoostId, vFrame)

    if not IsValid(vFrame) then return end
    sBoostId = sBoostId or ""

    vFrame:Clear()
    function vFrame:CustomPaint(w, h)
    local tConfig = SDeliverys.Config.ShopConfig[sBoostId]
    local iBarW = w / tConfig.iMaxLevel - RX(22)

    local iBoostLevel = tonumber(SDeliverys.tLocalData[sBoostId])
    draw.RoundedBox(0, RX(15), RY(70), w - RX(30), RY(50), SDeliverys:GetColor("black_bg6"))

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, RX(25) + (i - 1) * (iBarW + 10), RY(80), iBarW, RY(30), SDeliverys:GetColor((iBoostLevel >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), SDeliverys:Font("Bold", 20), RX(25) + (i - 1) * (iBarW + 10) + iBarW / 2, RY(95), color_black, 1, 1)
    end

    draw.RoundedBox(0, RX(15), RY(135), w - RX(30), RY(140), SDeliverys:GetColor("black_bg6"))
    
    local sDescription = SDeliverys:AutoWrapText(tConfig.sDesc, w - RX(120), SDeliverys:Font("Bold", 20), 5)
    draw.DrawText(sDescription, SDeliverys:Font("Bold", 20), RX(30), RY(150), color_white, 0, 1)

    end

    local tBoost = SDeliverys.Config.ShopConfig[sBoostId]
    if not tBoost then return end

    local vBuyButton = vgui.Create("DButton", vFrame)
    vBuyButton:Dock(BOTTOM)
    vBuyButton:DockMargin(RX(15), RY(5), RX(15), RY(20))
    vBuyButton:SetTall(RY(40))
    vBuyButton:SetText("")
    function vBuyButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText(("Acheter - %s sunCoins"):format(tBoost.iCoinsPrice), SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vBuyButton:DoClick()

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(4, 8)
            net.WriteString(sBoostId)
        net.SendToServer()

    end
    
    vFrame.tPanels[#vFrame.tPanels + 1] = vBuyButton    

    local vReturnButton = vgui.Create("DButton", vFrame)
    vReturnButton:Dock(BOTTOM)
    vReturnButton:DockMargin(RX(15), RY(5), RX(15), RY(5))
    vReturnButton:SetTall(RY(40))
    vReturnButton:SetText("")
    function vReturnButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("red_bg1"))
        draw.SimpleText("Retourner au menu", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vReturnButton:DoClick()
        SDeliverys:ShowStoreMenu(vFrame)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vReturnButton

end
