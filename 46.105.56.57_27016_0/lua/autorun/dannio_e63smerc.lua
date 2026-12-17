-- oink.industries
-- lua source: lua/autorun/dannio_e63smerc.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Mercedes-AMG E63s 2021",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "COMMISSIONED BY MKPROD",
				Model =	"models/dannio/e63s.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/e63s.txt"
					    }
}

list.Set( "Vehicles", "dannio_e63mkprod", V )
