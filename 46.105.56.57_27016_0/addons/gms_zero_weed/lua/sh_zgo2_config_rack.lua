-- oink.industries
-- lua source: addons/gms_zero_weed/lua/sh_zgo2_config_rack.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Racks = {}
zgo2.config.Racks_ListID = zgo2.config.Racks_ListID or {}

local function AddRack(data)
	local PlantID = table.insert(zgo2.config.Racks,data)
	zgo2.config.Racks_ListID[data.uniqueid] = PlantID
	return PlantID
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

AddRack({
	uniqueid = "fasdgalkj343",
	class = "zgo2_rack",
	name = zgo2.language[ "Rack" ],
	mdl = "models/zerochain/props_growop2/zgo2_rack01.mdl",
	price = 1000,
	jobs = zgo2.config.Jobs.Pro,
	PotPositions = {
		[ 1 ] = { Vector(30, 0, 12), Angle(0, -90, 0) },
		[ 2 ] = { Vector(-30, 0, 12), Angle(0, -90, 0) }
	}
})

AddRack({
	uniqueid = "fsk48ffsf588",
	class = "zgo2_rack",
	name = zgo2.language[ "Rack" ],
	mdl = "models/zerochain/props_growop2/zgo2_rack.mdl",
	price = 2000,
	jobs = zgo2.config.Jobs.Pro,
	PotPositions = {
		[ 1 ] = { Vector(30, 30, 12), Angle(0, -90, 0) },
		[ 2 ] = { Vector(-30, 30, 12), Angle(0, -90, 0) },
		[ 3 ] = { Vector(30, 0, 41), Angle(0, -90, 0) },
		[ 4 ] = { Vector(-30, 0, 41), Angle(0, -90, 0) },
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

