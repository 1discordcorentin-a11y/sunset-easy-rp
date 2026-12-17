-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/entities/mkfishs_npc/cl_init.lua
include('shared.lua')

function ENT:Draw()
	-- SUNSET PERF 24/09/2026 : jambes droites (pose figee), pas d'IK des pieds
	if not self.bSansIK then
		self:SetIK(false)
		self.bSansIK = true
	end

    self:DrawModel()

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 80) or 80), LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 400 ^ 2 then return end

	local angPos = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(vecPos, angPos, 0.05)
	
        draw.SimpleText("Revendeur de poissons", MKFishs:Font3D2D("Bold", 80), 0, 0, color_white, 1, 1)

	cam.End3D2D()

end
