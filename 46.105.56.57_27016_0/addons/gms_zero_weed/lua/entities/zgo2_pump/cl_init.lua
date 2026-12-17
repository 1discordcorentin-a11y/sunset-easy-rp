-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_pump/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Initialize()
	zgo2.Pump.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function ENT:Draw()
	self:DrawModel()
	zgo2.Pump.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Think()
	zgo2.Pump.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

