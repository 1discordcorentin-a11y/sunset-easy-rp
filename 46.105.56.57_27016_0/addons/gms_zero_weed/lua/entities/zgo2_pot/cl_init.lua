-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_pot/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ENT:Initialize()
    zgo2.Pot.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function ENT:Draw()
	zgo2.Pot.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Think()
    zgo2.Pot.Think(self)

	-- SUNSET PERF 29/10/2026 : capture du 28/10 : 12 appels par image. Une fois le pot dans zgo2.Pot.List, ce Think
	-- n'a plus rien a faire : zgo2.Pot.PreDraw suit le PotID a chaque image et relance ce Think quand il retire
	-- le pot de la liste. Une fois par seconde par securite (comme zgo2_plant).
	if zgo2.Pot.List[self] then
		self:SetNextClientThink(CurTime() + 1)
		return true
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

