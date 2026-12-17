-- oink.industries
-- lua source: lua/autorun/dannio_astonmartin_vantage_2023.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Aston Martin Vantage V12 2023",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Made for MkProd",
				Model =	"models/dannio/vantage23.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/vantage23.txt"
					    }
}

list.Set( "Vehicles", "dannio_2023_vantage_aston_martin", V )
