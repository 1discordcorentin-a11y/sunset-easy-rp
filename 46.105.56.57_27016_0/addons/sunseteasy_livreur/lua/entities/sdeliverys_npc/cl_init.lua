-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/entities/sdeliverys_npc/cl_init.lua
include("shared.lua")

local iCooldown = 0
function ENT:Draw()

    -- SUNSET PERF 24/09/2026 : meme recette que sunseteasy_zonegf_npc (pose figee, jambes droites)
    if not self.bSansIK then
        self:SetIK(false)
        self.bSansIK = true
    end

    self:DrawModel()

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 78) or 78), LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 300 ^ 2 then return end

	local angPos = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(vecPos, angPos, 0.05)
        draw.SimpleText("Livraisons", SDeliverys:Font3D2D("Bold", 80), 0, 0, color_white, 1, 1)
	cam.End3D2D()

end
