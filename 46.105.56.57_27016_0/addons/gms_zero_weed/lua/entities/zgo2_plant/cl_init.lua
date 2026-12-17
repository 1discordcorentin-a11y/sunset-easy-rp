-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_plant/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zgo2.Plant.Initialize(self)
end

function ENT:Draw()
	zgo2.Plant.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ENT:Think()
	zgo2.Plant.OnThink(self)
	self:SetNextClientThink(CurTime() + 1)
    return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:OnRemove()
	zgo2.Plant.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

