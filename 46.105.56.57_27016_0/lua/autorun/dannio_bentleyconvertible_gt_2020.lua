-- oink.industries
-- lua source: lua/autorun/dannio_bentleyconvertible_gt_2020.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Bentley Continental GT Convertible 2020",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Made for MkProd",
				Model =	"models/dannio/bentleycabrio.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/bentleycabrio.txt"
					    }
}

list.Set( "Vehicles", "dannio_2020_bentleycabrio_mkprod", V )
