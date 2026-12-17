-- oink.industries
-- lua source: lua/autorun/crsk_smz_s-3d.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk — Russian Vehicles"


local V = {
	-- Required information
	Name = "SMZ S-3D",
	Model = "models/crsk_autos/smz/s-3d.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_smz_s-3d.txt"
	}
}
list.Set( "Vehicles", "crsk_smz_s-3d", V )

local V = {
	-- Required information
	Name = "SMZ S-3D Low",
	Model = "models/crsk_autos/smz/s-3d.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_smz_s-3d_low.txt"
	}
}
list.Set( "Vehicles", "crsk_smz_s-3d_low", V )



