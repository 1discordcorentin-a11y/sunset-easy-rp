-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/entities/smedicmod_healnpc/cl_init.lua
include('shared.lua')

function ENT:Draw()

	self:DrawModel()

	local vecPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 79.5) or 79.5)
	local angPos = Angle(0, math.sin(CurTime() * 2) * 5 + LocalPlayer():EyeAngles().y - 90, 90)

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 350 ^ 2 then return end

	cam.Start3D2D(vecPos, angPos, 0.05)

		draw.SimpleText("Michel", Sunset:Font3D2D("Bold", 100), 0, 0, color_white, 1, 1)
		draw.SimpleText("Besoin d'un petit coup de boost ?", Sunset:Font3D2D("Medium", 70), 0, 70, color_white, 1, 1)

	cam.End3D2D()

end
