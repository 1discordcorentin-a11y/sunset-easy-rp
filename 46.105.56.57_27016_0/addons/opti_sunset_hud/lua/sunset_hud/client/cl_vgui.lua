-- oink.industries
-- lua source: addons/opti_sunset_hud/lua/sunset_hud/client/cl_vgui.lua
local PANEL = {}

-- Initialize our panel
function PANEL:Init()
    
    self:SetSize(Sunset:RX(1000), Sunset:RY(1000))

    self.iMapRatioX, self.iMapRatioY = SHUD:GetRatio(self:GetSize())
    self.iPosX, self.iPosY = 0, 0
    self.bDrawLocal = false
    self.bDrawBlips = true
    self.cMapColor = color_white
    self.iHeightLevel = 0
    self.mMapImage = Material("icon16/world.png")

    WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_top"], function(mIcon)
        self.mMapImage = mIcon
    end)

end

-- Override the map image we should use
function PANEL:SetMapImage(mMaterial)
    self.mMapImage = mMaterial
end

-- Get the height level of the map
function PANEL:GetLevelHeight()
    return self.iHeightLevel or 0
end

-- Set the height level of the map
function PANEL:SetLevelHeight(iHeight)

    if self:GetLevelHeight() ~= iHeight then

        self.iHeightLevel = math.Clamp(iHeight, 0, 1)

        if self.iHeightLevel == 0 then
            WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_top"], function(mIcon)
                self:SetMapImage(mIcon)
            end)
        else
            WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_bottom"], function(mIcon)
                self:SetMapImage(mIcon)
            end)
        end

    end

end

-- Recalculate ratio when the panel size changes
function PANEL:OnSizeChanged(w, h)
    self.iMapRatioX, self.iMapRatioY = SHUD:GetRatio(self:GetSize())
end

-- Should we draw the local player
function PANEL:SetDrawLocal(b)
    self.bDrawLocal = b
end

-- Should we draw the blips
function PANEL:SetDrawBlips(b)
    self.bDrawBlips = b
end

-- Set the map alpha
function PANEL:SetMapAlpha(iAlpha)
    self.cMapColor = ColorAlpha(color_white, iAlpha)
end

-- Calculate the height level depending on the local player position
function PANEL:CalculateHeightLevel()

    if not IsValid(LocalPlayer()) then return end

    if (self.iHeightCalculateTime or 0) > CurTime() then return end
    self.iHeightCalculateTime = CurTime() + 1

    local vecPos = LocalPlayer():GetPos()

    if vecPos.z <= SHUD.Config.BreakPosZ then
        self:SetLevelHeight(0)
    else
        self:SetLevelHeight(1)
    end

end

-- Paint the panel
function PANEL:Paint(w, h)

    local ply = LocalPlayer()
    local vec2DPos = SHUD:Convert3DTo2D(self.iMapRatioX, self.iMapRatioY, ply:GetPos())
    local x, y = w / 2 + vec2DPos.x, h / 2 - vec2DPos.y
    local angPlayer = Angle(0, ply:EyeAngles().y - 45)

    self:CalculateHeightLevel()

	if ply:InVehicle() then

		local eVeh = ply:GetVehicle()
		if IsValid(eVeh) then
			angPlayer = Angle(0, eVeh:GetAngles().y + 45)
		end

	end

    self.iPosX = vec2DPos.x
    self.iPosY = vec2DPos.y

    surface.SetDrawColor(self.cMapColor)
    surface.SetMaterial(self.mMapImage)
    surface.DrawTexturedRect(0, 0, w, h)


    if self.bDrawBlips then
        
        for i, t in ipairs(SHUD.Config.BlipsMap) do
            
            local vec2DPos = SHUD:Convert3DTo2D(self.iMapRatioX, self.iMapRatioY, t.vecPos)
            local x, y = w / 2 + vec2DPos.x, h / 2 - vec2DPos.y
            
            if t.iLevelMap == self:GetLevelHeight() then

                local mIcon = SHUD:GetMaterial(t.mIcon)
                if mIcon then
                    surface.SetDrawColor(t.cColor or color_white)
                    surface.SetMaterial(mIcon)
                    surface.DrawTexturedRectRotated(x, y, Sunset:RX(t.iSize), Sunset:RY(t.iSize), (IsValid(SHUD.vMenu) and 0 or angPlayer.y - 45))
                end

            end
    
        end

    end 

    if self.bDrawLocal then

        local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_cursor"])
        if mIcon then
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x, y, Sunset:RX(24), Sunset:RY(24), angPlayer.y)
        end

    end

end

derma.DefineControl("MinimapPanel", "Minimap Panel", PANEL, "DPanel")
