-- oink.industries
-- lua source: addons/opti_sunset_hud/lua/sunset_hud/client/cl_interfaces.lua
-- Open the minimap menu
function SHUD:OpenMinimapMenu()
    
    if IsValid(self.vMenu) then
        self.vMenu:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(1225), Sunset:RY(850))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:ShowCloseButton(false)
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    function vFrame:Paint(w, h)

        draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("blue_bg1"))
        draw.RoundedBoxEx(8, 0, 0, w, Sunset:RY(45), Sunset:GetColor("blue_bg2"), true, true, false, false)

        draw.SimpleText("Sunset - Map de la ville", Sunset:CreateFont("Medium", 22), Sunset:RX(15), Sunset:RY(22), color_white, 0, 1)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vMenu = vFrame

    local vMap = vgui.Create("MinimapPanel", vFrame)
    vMap:SetSize(Sunset:RX(985), Sunset:RY(785))
    vMap:SetPos(Sunset:RX(10), Sunset:RY(55))
    vMap:SetDrawLocal(true)
    function vMap:PaintOver(w, h)

        surface.SetDrawColor(color_black)
        surface.DrawOutlinedRect(0, 0, w, h)

    end

    local vList = vgui.Create("DScrollPanel", vFrame)
    vList:Dock(FILL)
    vList:DockMargin(Sunset:RX(1000), Sunset:RY(25), Sunset:RX(5), 0)
    vList:GetVBar():SetWide(0)

    for i, t in ipairs(SHUD.Config.BlipsMap) do

        local vBlip = vgui.Create("DButton", vList)
        vBlip:Dock(TOP)
        vBlip:DockMargin(0, 0, 0, Sunset:RY(10))
        vBlip:SetTall(Sunset:RY(45))
        vBlip:SetText("")
        function vBlip:Paint(w, h)

            local mIcon = SHUD:GetMaterial(t.mIcon)
            if mIcon then
                surface.SetDrawColor(t.cColor or color_white)
                surface.SetMaterial(mIcon)
                surface.DrawTexturedRect(Sunset:RX(10), Sunset:RY(12), Sunset:RX(25), Sunset:RY(25))
            end

            draw.SimpleText(t.sName, Sunset:CreateFont("Medium", 22), Sunset:RX(45), Sunset:RY(22), (self:IsHovered() and color_white or Sunset:GetColor("gray_bg1")), 0, 1)

        end
        function vBlip:DoClick()

            if SHUD.bGPS and SHUD.sGPSName == t.sName then
                SHUD.bGPS = false
                return notification.AddLegacy("Vous avez arrêté le GPS", NOTIFY_GENERIC, 5)
            end

            if SHUD.bGPS then
                SHUD.sGPSName = t.sName
                SHUD.vecPosGPS = t.vecPos
                return notification.AddLegacy("Vous avez changé de destination", NOTIFY_GENERIC, 5)
            end

            SHUD.bGPS = true
            SHUD.sGPSName = t.sName
            SHUD.vecPosGPS = t.vecPos

            notification.AddLegacy(("Vous avez lancé le GPS pour le point %s"):format(t.sName), NOTIFY_GENERIC, 5)

        end

    end

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(45), Sunset:RY(45))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(50), 0)
    vClose:SetText("")
    function vClose:Paint(w, h)
        draw.SimpleText("✕", Sunset:CreateFont("Medium", 28), w / 2, h / 2, color_white, 1, 1)
    end
    function vClose:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

end
