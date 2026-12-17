-- oink.industries
-- lua source: lua/autorun/sm_audirs6avant.lua
local V = {
	-- Required information
	Name = "2020 Audi RS6 Avant",
	Model = "models/smcars/2020_audi_rs6_avant.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Super's Cars",

	-- Optional information
	Author = "Super Mighty",
	Information = "Driveable car that wont get stolen before its released.",

	KeyValues = {

		vehiclescript = "scripts/vehicles/superscars/20_rs6.txt"
	}
}
list.Set( "Vehicles", "sm2020rs6", V )

