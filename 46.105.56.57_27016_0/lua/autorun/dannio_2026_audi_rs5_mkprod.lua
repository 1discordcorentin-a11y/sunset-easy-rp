-- oink.industries
-- lua source: lua/autorun/dannio_2026_audi_rs5_mkprod.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"2026 Audi RS 5 Sportback",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Made for my beloved MkProd",
				Model =	"models/dannio/rs526.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/rs526.txt"
					    }
}

list.Set( "Vehicles", "dannio_2026_audi_rs5", V )
