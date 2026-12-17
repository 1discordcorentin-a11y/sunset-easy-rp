-- oink.industries
-- lua source: lua/autorun/creator_gta_jacksheepe_mower.lua
AddCSLuaFile()

local V = {
	Name = "GTA Jacksheepe Lawn Mower",
	Class = "prop_vehicle_jeep",
	Category = "creator_2013",
	Author = "creator_2013",
	Model = "models/creator_2013/vehicles/creator_gta_jacksheepe_mower.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/creator_2013/gtajacksheepe.txt" },
}
list.Set( "Vehicles", "creator_gta_jacksheepe_mower", V )
