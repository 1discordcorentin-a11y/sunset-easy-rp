-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/entities/tfa_exp_base/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:IsTranslucent()
	return true
end
