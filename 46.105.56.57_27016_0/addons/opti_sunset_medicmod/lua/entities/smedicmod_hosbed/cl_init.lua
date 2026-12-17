-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/entities/smedicmod_hosbed/cl_init.lua
include("shared.lua")

function ENT:Draw()
    
    self:DrawModel()

    local iReanimationTimeLeft = self:GetReanimationTime()
    local iPercentage = math.floor(((SMedicMod.Config.TimeToReanimate - iReanimationTimeLeft) / SMedicMod.Config.TimeToReanimate) * 100)

    if iReanimationTimeLeft <= 0 then return end

    local vecPos = self:GetPos() + self:GetUp() * 50.5
	local angPos = Angle(0, math.sin(CurTime() * 2) * 5 + LocalPlayer():EyeAngles().y - 90, 90)

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 500 ^ 2 then return end

	cam.Start3D2D(vecPos, angPos, 0.05)

        draw.SimpleText(("%i%%"):format(iPercentage), Sunset:CreateFont("Bold", 100), 0, 0, color_white, 1, 1)
		draw.SimpleText("Réanimation en cours...", Sunset:CreateFont("Medium", 70), 0, 70, color_white, 1, 1)

	cam.End3D2D()

end
