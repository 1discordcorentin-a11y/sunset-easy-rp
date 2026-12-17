-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/sunset_npcrobbery/client/cl_interfaces.lua
SNR.tRobberys = SNR.tRobberys or {}
SNR.tRobberysZones = SNR.tRobberysZones or {}

-- Set the name of this entity
function SNR:OpenCreationMenu(vecPos, angPos, tBox)

    if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if IsValid(self.vCreation) then
        self.vCreation:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(400), Sunset:RY(240))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    function vFrame:Paint(w, h)

        -- draw.RoundedBox(8, 0, 0, w, h, Sunset:GetConst()) -- wtf joey??? getconst with no arg?
        draw.RoundedBoxEx(8, 0, 0, w, Sunset:RY(50), Sunset:GetColor("black_bg2"), true, true, false, false)

        draw.SimpleText(("%s - Menu de création"):format(SNR.Config.ServerName), Sunset:CreateFont(22, "Medium"), Sunset:RX(15), Sunset:RY(25) / 2, color_white)

    end

    self.vCreation = vFrame

    local vTitle = vgui.Create("DTextEntry", vFrame)
    vTitle:SetSize(Sunset:RX(380), Sunset:RY(50))
    vTitle:SetPos(Sunset:RX(10), Sunset:RY(60))
    vTitle:SetFont(Sunset:CreateFont(20, "Medium"))
    vTitle:SetPlaceholderText("Nom du NPC (ex: Epicier du coin)")
    vTitle:SetDrawLanguageID(false)
    function vTitle:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        if #self:GetValue() == 0 then
            draw.SimpleText(self:GetPlaceholderText(), Sunset:CreateFont(20, "Medium"), Sunset:RX(10), h / 2,color_white, 0, 1)
        end

    end

    local vModel = vgui.Create("DTextEntry", vFrame)
    vModel:SetSize(Sunset:RX(380), Sunset:RY(50))
    vModel:SetPos(Sunset:RX(10), Sunset:RY(120))
    vModel:SetFont(Sunset:CreateFont(20, "Medium"))
    vModel:SetPlaceholderText("Model du NPC (facultatif)")
    vModel:SetDrawLanguageID(false)
    function vModel:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        if #self:GetValue() == 0 then
            draw.SimpleText(self:GetPlaceholderText(), Sunset:CreateFont(20, "Medium"), Sunset:RX(10), h / 2,color_white, 0, 1)
        end

    end

    local vValid = vgui.Create("DButton", vFrame)
    vValid:SetSize(Sunset:RX(380), Sunset:RY(50))
    vValid:SetPos(Sunset:RX(10), Sunset:RY(180))
    vValid:SetText("")
    function vValid:Paint(w, h)
        
        local cColor = (#vTitle:GetValue() > 4 and "green_bg1" or "red_bg1")

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor(cColor))
        draw.SimpleText("Valider la création", Sunset:CreateFont(20, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
            
    end
    function vValid:DoClick()

        if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

        if #vTitle:GetValue() < 4 then
            notification.AddLegacy("Le nom du NPC doit faire plus de 4 caractères", NOTIFY_ERROR, 4)
            return 
        end

        net.Start("SNR:ActionsNPCs", true)
            net.WriteUInt(1, 6)
            net.WriteString(vTitle:GetValue())
            net.WriteString((#vModel:GetValue() > 3 and vModel:GetValue() or "models/Humans/Group01/male_02.mdl"))
            net.WriteVector(vecPos)
            net.WriteAngle(angPos)
            Sunset:SendTableCompressed(tBox)
        net.SendToServer()

        vFrame:Remove()
            
    end

end
