-- oink.industries
-- lua source: lua/autorun/crsk_audi_s5_2017.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk Autos"


local V = {
	-- Required information
	Name = "Audi S5 2017",
	Model = "models/crsk_autos/audi/s5_2017.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_audi_s5_2017.txt"
	}
}
list.Set( "Vehicles", "crsk_audi_s5_2017", V )


