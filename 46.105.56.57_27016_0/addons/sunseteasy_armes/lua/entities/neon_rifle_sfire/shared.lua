-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/entities/neon_rifle_sfire/shared.lua
ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.PrintName		= "Goop Rocket"
ENT.Spawnable		= false
ENT.RenderGroup		= RENDERGROUP_BOTH

function ENT:Draw()
	self:DrawModel()
	self:Light()
end
function ENT:Light()
	local dynlight = DynamicLight(self:EntIndex())
		dynlight.Pos = self:GetPos()
		dynlight.Size = 150
		dynlight.Decay = 300
		dynlight.R = 0
		dynlight.G = 200
		dynlight.B = 255
		dynlight.Brightness = 5
		dynlight.DieTime = CurTime() + 15
end

