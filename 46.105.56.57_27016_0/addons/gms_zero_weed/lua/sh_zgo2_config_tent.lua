-- oink.industries
-- lua source: addons/gms_zero_weed/lua/sh_zgo2_config_tent.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Tents = {}
zgo2.config.Tents_ListID = zgo2.config.Tents_ListID or {}

local function AddTent(data)
	local PlantID = table.insert(zgo2.config.Tents,data)
	zgo2.config.Tents_ListID[data.uniqueid] = PlantID
	return PlantID
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

AddTent({
	uniqueid = "4624vcsvfhfgv",
	class = "zgo2_tent",
	name = zgo2.language[ "Tent - Small" ],
	mdl = "models/zerochain/props_growop2/zgo2_tent01.mdl",
	price = 1000,
	lamps = {
		{Vector(0,0,69),Angle(0,0,0)}
	},

	pots = {
		{Vector(0,0,1),Angle(0,-90,0)}
	},
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	battery_bg = {
		[1] = 0
	}
})

AddTent({
	uniqueid = "4621zhfhss",
	class = "zgo2_tent",
	name = zgo2.language[ "Tent - Big" ],
	mdl = "models/zerochain/props_growop2/zgo2_tent02.mdl",
	price = 2500,

	lamps = {
		{Vector(30,0,69),Angle(0,0,0)},
		{Vector(-29,0,69),Angle(0,0,0)},
	},
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	pots = {
		{Vector(30,0,1),Angle(0,-90,0)},
		{Vector(-30,0,1),Angle(0,-90,0)},
	},

	battery_bg = {
		[1] = 1,
		[2] = 0,
	}
})

