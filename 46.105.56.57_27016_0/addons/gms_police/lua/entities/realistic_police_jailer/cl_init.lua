-- oink.industries
-- lua source: addons/gms_police/lua/entities/realistic_police_jailer/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Draw()
	self:DrawModel()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 0)
	ang:RotateAroundAxis(ang:Forward(), 85)	
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) < 200 ^ 2 then
		cam.Start3D2D(pos + ang:Up()*0, Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.025)
			draw.SimpleTextOutlined(Realistic_Police.JailerName, "rpt_font_22", -50, -3000, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0, Realistic_Police.Colors["white"] );		
		cam.End3D2D()
	end 
end 

