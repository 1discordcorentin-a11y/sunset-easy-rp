-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/entities/mkpolices_carentity/cl_init.lua
include("shared.lua")

-- Cache des polices 3D2D (évite un appel/format de police à chaque frame)
local tFonts = {}
local function F3D2D(iSize)
	if not tFonts[iSize] then tFonts[iSize] = MKPoliceS:Font3D2D("Bold", iSize) end
	return tFonts[iSize]
end

hook.Add("OnScreenSizeChanged", "MKPoliceS:CarEntity:FontReset", function()
	tFonts = {}
end)

function ENT:DrawTranslucent()

    self:DrawModel()

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * 84 + self:GetForward() * 2, LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 200 ^ 2 then return end

	local angPos = self:GetAngles()
	angPos:RotateAroundAxis(angPos:Up(), 90)
	angPos:RotateAroundAxis(angPos:Forward(), 90)

	cam.Start3D2D(vecPos, angPos, 0.05)
	
		draw.RoundedBox(0, -50, -50, 100, 100, color_white)
        draw.SimpleText("E", F3D2D(100), 0, 0, color_black, 1, 1)

        draw.SimpleText("SPAWNER UN VEHICULE", F3D2D(50), 0, 100, color_white, 1, 1)

	cam.End3D2D()

end

ENT.Draw = ENT.DrawTranslucent
