-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_dryline/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zgo2.Dryline.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:Draw()
	self:DrawModel()
end

function ENT:Think()
	zgo2.Dryline.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:OnRemove()
	zgo2.Dryline.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

