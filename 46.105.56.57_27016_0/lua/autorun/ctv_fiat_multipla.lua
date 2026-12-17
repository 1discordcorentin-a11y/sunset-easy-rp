-- oink.industries
-- lua source: lua/autorun/ctv_fiat_multipla.lua
local V = {
	-- Required information
	Name = "Fiat Multipla",
	Model = "models/ctvehicles/fiat/multipla.mdl",
	Class = "prop_vehicle_jeep",
	Category = "CTVehicles",

	-- Optional information
	Author = "CTV",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/ctvehicles/ctv_fiat_multipla.txt"
	}
}
list.Set( "Vehicles", "ctv_fiat_multipla", V )
