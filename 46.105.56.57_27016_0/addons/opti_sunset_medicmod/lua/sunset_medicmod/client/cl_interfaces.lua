-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/client/cl_interfaces.lua
-- Open the first stage of saving a player
function SMedicMod:OpenStageOne(eDeadRagdoll)

    if IsValid(self.vStageOne) then self.vStageOne:Remove() end
    if not IsValid(eDeadRagdoll) then return end

    local iCount = 10
    local bClickHeart = false
    local iCooldown = 0

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #1")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Tape plusieurs fois pour relancer le coeur", Sunset:CreateFont("Bold", 26), w/2, h - RY(40), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageOne = vFrame

    local vHeart = vgui.Create("DButton", vFrame)
    vHeart:SetSize(RX(240), RY(240))
    vHeart:Center()
    vHeart:SetText("")
    function vHeart:Paint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/mAYVoZU.png", function(mIcon)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2, w - (bClickHeart and 0 or RX(40)), h - (bClickHeart and 0 or RY(40)), 0)

        end)

        draw.SimpleText(iCount, Sunset:CreateFont("Bold", 40), w/2, h/2, color_white, 1, 1)
        
    end
    function vHeart:DoClick()

        if iCooldown > CurTime() then return end
        iCooldown = CurTime() + 0.1

        bClickHeart = true
        iCount = iCount - 1

        timer.Simple(0.1, function()  bClickHeart = false end)

        if iCount <= 0 then

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteEntity(eDeadRagdoll)
                net.WriteUInt(1, 8)
            net.SendToServer()

        end

    end

end

-- Open the two stage of saving a player
function SMedicMod:OpenStageTwo(eDeadRagdoll)

    if IsValid(self.vStageOne) then self.vStageOne:Remove() end
    if not IsValid(eDeadRagdoll) then return end

    local iCount = 0
    local bLungsPressed = false

    local iLungsLerp = 80

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #2")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Restez appuyé pour lui administrer de l'oxygene", Sunset:CreateFont("Bold", 24), w/2, h - RY(40), color_white, 1, 1)
        iLungsLerp = Lerp(2 * FrameTime(), iLungsLerp, (bLungsPressed and 40 or 80))
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageOne = vFrame

    local vLungs = vgui.Create("DButton", vFrame)
    vLungs:SetSize(RX(240), RY(240))
    vLungs:Center()
    vLungs:SetText("")
    function vLungs:Paint(w, h)

        Sunset:DrawDisc(w/2, h/2 + RY(6), RX(106), (iCount / 300 * 360), Sunset:GetColor("green_bg1"))

        WasiedImgur:GetMaterial("https://i.imgur.com/w9BBnnu.png", function(mIcon)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2, w - RX(iLungsLerp), h - RY(iLungsLerp), 0)

        end)

        if input.IsMouseDown(MOUSE_LEFT) then
            bLungsPressed = true
            iCount = iCount + 1
        else
            iCount = 0
            bLungsPressed = false
        end

        if iCount == 300 then

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteEntity(eDeadRagdoll)
                net.WriteUInt(2, 8)
            net.SendToServer()

            return

        end

    end
    function vLungs:DoClick()
    end

end

-- Open the three stage of saving a player
function SMedicMod:OpenStageThree(eDeadRagdoll)

    if IsValid(self.vStageThree) then self.vStageThree:Remove() end

    if not IsValid(eDeadRagdoll) then return end
    local bDefrib = false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #3")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Clique pour choquer le coeur !", Sunset:CreateFont("Bold", 24), w/2, h - RY(40), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageThree = vFrame

    local vDefrib = vgui.Create("DButton", vFrame)
    vDefrib:SetSize(RX(240), RY(240))
    vDefrib:Center()
    vDefrib:SetText("")
    function vDefrib:Paint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/aE92ljt.png", function(mIcon)

            WasiedImgur:GetMaterial("https://i.imgur.com/aE92ljt.png", function(mFlashIcon)
                
                surface.SetDrawColor((bDefrib and Sunset:GetColor("yellow_bg1") or color_white))
                surface.SetMaterial((bDefrib and mFlashIcon or mIcon))
                surface.DrawTexturedRectRotated(w/2, h/2, w, h, 0)

            end)

        end)

    end
    function vDefrib:DoClick()

        if bDefrib then return end
        bDefrib = true 

        timer.Simple(1, function()

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(2, 8)
                net.WriteEntity(eDeadRagdoll)
            net.SendToServer()

        end)

    end

end

-- Open the ask menu
function SMedicMod:OpenAskMenu(pMedic)

    if IsValid(self.vAskMenu) then self.vAskMenu:Remove() end
    if not IsValid(pMedic) then return end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(280))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Faire un choix")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        draw.SimpleText(("Vous avez %i seconde(s) pour faire un choix"):format(LocalPlayer():GetWaitTime()), Sunset:CreateFont("Bold", 24), w/2, RY(90), color_white, 1, 1)
        draw.SimpleText("Vous préférez:", Sunset:CreateFont("Bold", 24), w/2, RY(115), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vAskMenu = vFrame

    local vSpawnHere = vgui.Create("DButton", vFrame)
    vSpawnHere:SetSize(RX(275), RY(45))
    vSpawnHere:SetPos(RX(20), RY(150))
    vSpawnHere:SetText("")
    function vSpawnHere:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText("Revivre ici", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vSpawnHere:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(1, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

    local vSpawnAtHospital = vgui.Create("DButton", vFrame)
    vSpawnAtHospital:SetSize(RX(275), RY(45))
    vSpawnAtHospital:SetPos(RX(305), RY(150))
    vSpawnAtHospital:SetText("")
    function vSpawnAtHospital:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText("Être transporter à l'hôpital", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vSpawnAtHospital:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(2, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

    local vDied = vgui.Create("DButton", vFrame)
    vDied:SetSize(RX(560), RY(45))
    vDied:SetPos(RX(20), RY(210))
    vDied:SetText("")
    function vDied:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("red_bg1"))
        draw.SimpleText("Rester mort (Respawn)", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vDied:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(3, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

end

-- Open the wait menu
function SMedicMod:OpenWaitMenu(pVictim)

    if IsValid(self.vWaitMenu) then self.vWaitMenu:Remove() end
    if not IsValid(pVictim) then return end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(160))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Attente d'une réponse")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)

        if not IsValid(pVictim) or pVictim:GetWaitTime() == 0 then self:CustomRemove() return end
        draw.SimpleText(("%s a %i seconde(s) pour faire un choix"):format(pVictim:Nick(), pVictim:GetWaitTime()), Sunset:CreateFont("Bold", 24), w/2, RY(90), color_white, 1, 1)
        
        local sPoints = ""
        local iPointsCount = math.floor(CurTime() % 3) + 1

        for i = 1, iPointsCount do sPoints = sPoints .. "." end
        draw.SimpleText("Vous devez patienter" .. sPoints, Sunset:CreateFont("Bold", 24), w/2, RY(115), color_white, 1, 1)

    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vWaitMenu = vFrame

end

-- Open the heal npc menu
function SMedicMod:OpenHealMenu()

    if IsValid(self.vHealMenu) then self.vHealMenu:Remove() end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(425), RY(425))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Médecin généraliste")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)
    function vFrame:CustomPaint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/9Kes9TR.png", function(mIcon)
                
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2 - RY(40), w/2 - RX(30), h/2 - RY(30), 0)

        end)

        draw.SimpleText("Se faire soigner", Sunset:CreateFont("Bold", 26), w/2, h - RY(110), color_white, 1, 1)
        

    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vHealMenu = vFrame

    local vBuyHeal = vgui.Create("DButton", vFrame)
    vBuyHeal:SetSize(RX(385), RY(40))
    vBuyHeal:SetPos(RX(20), vFrame:GetTall() - RY(60))
    vBuyHeal:SetText("")
    function vBuyHeal:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText(Sunset:FormatMoney(SMedicMod.Config.PriceFullHeal), Sunset:CreateFont("Medium", 22), w/2, h/2, color_white, 1, 1)

    end
    function vBuyHeal:DoClick()

        net.Start("SMedicMod:ActionsNPC")
            net.WriteUInt(3, 8)
        net.SendToServer()

    end

end
