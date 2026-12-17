-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/entities/mkbseller_npc/cl_init.lua
include("shared.lua")

-- Cached constants to avoid recomputing them every frame in Draw()
local DRAW_DIST_SQR = 300 * 300
local s3D2DFont

function ENT:Draw()
	-- SUNSET PERF 24/09/2026 : jambes droites (pose figee), pas d'IK des pieds
	if not self.bSansIK then
		self:SetIK(false)
		self.bSansIK = true
	end

    self:DrawModel()

    local pLocalPlayer = LocalPlayer()
    local vecPos = self:GetPos() + self:GetUp() * 78
    if pLocalPlayer:GetPos():DistToSqr(vecPos) > DRAW_DIST_SQR then return end

    s3D2DFont = s3D2DFont or MKBSeller:Font3D2D("Bold", 80)

    local angPos = Angle(0, pLocalPlayer:EyeAngles().y - 90, 90)
    cam.Start3D2D(vecPos, angPos, 0.05)
        draw.SimpleText("Marchand noir", s3D2DFont, 0, 0, color_white, 1, 1)
    cam.End3D2D()

end

