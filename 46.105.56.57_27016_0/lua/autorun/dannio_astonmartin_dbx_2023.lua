-- oink.industries
-- lua source: lua/autorun/dannio_astonmartin_dbx_2023.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Aston Martin DBX 2023",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Made for MkProd",
				Model =	"models/dannio/dbx23.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/dbx23.txt"
					    }
}

list.Set( "Vehicles", "dannio_2023_dbx_aston_marting", V )
