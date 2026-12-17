-- oink.industries
-- lua source: lua/autorun/perryn_2015_mercedes_nhs_ambulance.lua
local Category = "Axel Skin"

local V = {
				// Required information
				Name =	"Samu de Marseille",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "AxelZemirli",
				Information = "Drive Carefully",
				Model =	"models/perrynsvehicles/2015_mercedes_nhs_ambulance/2015_mercedes_nhs_ambulance.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/perryn/2015_mercedes_nhs_ambulance.txt"
					    }
}

list.Set( "Vehicles", "perryn_2015_mercedes_nhs_ambulance", V )
