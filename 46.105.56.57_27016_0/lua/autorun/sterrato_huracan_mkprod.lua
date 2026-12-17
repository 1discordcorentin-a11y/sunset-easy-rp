-- oink.industries
-- lua source: lua/autorun/sterrato_huracan_mkprod.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Lamborghini Huracan Sterrato 2024",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "MADE FOR MKPROD AS A COMMISSION",
				Model =	"models/dannio/sterrato24.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/sterrato24.txt"
					    }
}

list.Set( "Vehicles", "dannio_2024sterrato24", V )
