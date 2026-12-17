-- oink.industries
-- lua source: addons/opti_sunset_lockpick/lua/sunset_lockpick/client/cl_interfaces.lua
-- Open the main menu
function SLP:OpenLockpickMenu(eEntity)

    if not IsValid(eEntity) or not SLP.Config.EntitiesLockpicked[eEntity:GetClass()] then return end

    if IsValid(self.vLockpickMenu) then
        self.vLockpickMenu:Remove()
    end

    local iLockProgress = CurTime() + SLP.Config.LockTime
    local vFrame = vgui.Create("EditablePanel")
    vFrame:SetSize(Sunset:RX(280), Sunset:RY(280))
    vFrame:Center()
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    vFrame.cColor = color_white
    vFrame.iAngle = 0
    vFrame.bPressed = false
    vFrame.iRadius = 105
    function vFrame:Paint(w, h)

        local iProgress = math.Clamp((iLockProgress - CurTime()) / SLP.Config.LockTime, 0, 1)
        Sunset:DrawDisc(w/2, h/2, w / 2, 360, ColorAlpha(Sunset:GetColor("black_bg1"), 210))

        self.iRadius = Lerp(FrameTime() * 5, self.iRadius, (self.bPressed and 114 or 105))

        Sunset:DrawArc(w / 2, h/2, Sunset:RX(self.iRadius), Sunset:RX(14), 320, ColorAlpha(color_white, 30), -199)
        Sunset:DrawArc(w / 2, h/2, Sunset:RX(105), Sunset:RX(14), 34, ColorAlpha(self.cColor, 150), -162)

        surface.SetDrawColor(ColorAlpha(color_white, 150))
        surface.SetMaterial(Sunset:GetMaterial("lockpick"))
        surface.DrawTexturedRect(Sunset:RX(40), h/2 - Sunset:RY(100), Sunset:RX(200), Sunset:RY(200))

        Sunset:DrawStencilMask(function()
        
            surface.SetDrawColor(ColorAlpha(Sunset:GetColor("black_bg1"), 240))
            surface.SetMaterial(Sunset:GetMaterial("lockpick"))
            surface.DrawTexturedRect(Sunset:RX(40), h/2 - Sunset:RY(100), Sunset:RX(200), Sunset:RY(200))
            
        end, function()
            draw.RoundedBox(0, w / 2 - Sunset:RX(100), h/2 - Sunset:RY(90), Sunset:RX(200), Sunset:RY(iProgress * 180), ColorAlpha(Sunset:GetColor("black_bg1"), 240))
        end)

        if not self.bPressed then self.iAngle = self.iAngle + FrameTime() * SLP.Config.SpeedLock end
        if self.iAngle >= 360 then self.iAngle = 0 end

        Sunset:DrawArc(w / 2, h/2, Sunset:RX((self.bPressed and (vFrame:PassInArc() and 105 or self.iRadius) or 105)), Sunset:RX(14), 4, self.cColor, -self.iAngle)
        if iProgress == 0 then return self:Success() end

    end
    function vFrame:PassInArc()

        local iStart = 160
        local iEnd = iStart + 40
    
        local iAngle = self.iAngle % 360
    
        if iEnd > iStart then
            return iAngle >= iStart and iAngle <= iEnd
        else
            return iAngle >= iStart or iAngle <= iEnd
        end

    end    
    function vFrame:Success()

        self:AlphaTo(0, 0.3, 0, function()

            net.Start("SLP:ActionsLockpick")
                net.WriteEntity(eEntity)
                net.WriteBool(true)
            net.SendToServer()

            self:Remove()

        end)

    end
    function vFrame:Fail()
            
        self:AlphaTo(0, 0.3, 0, function()

            self:Remove()
            notification.AddLegacy("Vous avez arrêté de crocheter la serrure.", 1, 5)

            net.Start("SLP:ActionsLockpick")
                net.WriteEntity(eEntity)
                net.WriteBool(false)
            net.SendToServer()

        end)

    end
    function vFrame:CheckPosition()

        if vFrame:PassInArc() then
            iLockProgress = iLockProgress - SLP.Config.TimeLoose
        end

        self.cColor = (vFrame:PassInArc() and Sunset:GetColor("green_bg2") or Sunset:GetColor("red_bg2"))
        self.bPressed = true
        self.iAngle = self.iAngle

        timer.Simple(0.4, function() 

            if IsValid(self) then 

                self.cColor = color_white
                self.iAngle = self.iAngle + FrameTime() * 150
                self.bPressed = false

            end 

        end)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vLockpickMenu = vFrame

end
