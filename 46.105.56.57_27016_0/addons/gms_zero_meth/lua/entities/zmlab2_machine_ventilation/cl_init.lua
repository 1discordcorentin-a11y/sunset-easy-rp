-- oink.industries
-- lua source: addons/gms_zero_meth/lua/entities/zmlab2_machine_ventilation/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Initialize()
	zmlab2.Ventilation.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zmlab2.Ventilation.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function ENT:Think()
	zmlab2.Ventilation.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:OnRemove()
	zmlab2.Ventilation.OnRemove(self)
end

