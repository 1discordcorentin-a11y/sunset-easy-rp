-- oink.industries
-- lua source: lua/autorun/metrohd_merc_cla45.lua
local V = {
	-- Required information
	Name = "Mercedes-Benz CLA45 AMG Shooting Brake",
	Model = "models/metrohd/merc_cla45.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/merc_cla45.txt"
	}
}
list.Set( "Vehicles", "metrohd_merc_cla45", V )
