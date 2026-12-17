-- oink.industries
-- lua source: lua/autorun/crsk_peugeot_205_t16_1984.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk Autos"


local V = {
	-- Required information
	Name = "Peugeot 205 Turbo 16 1984",
	Model = "models/crsk_autos/peugeot/205_t16_1984.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_peugeot_205_t16_1984.txt"
	}
}
list.Set( "Vehicles", "crsk_peugeot_205_t16_1984", V )


