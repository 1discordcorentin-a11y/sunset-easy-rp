-- oink.industries
-- lua source: lua/autorun/dannio_7182022.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Porsche 718 Cayman GT4 2022",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "COMMISSIONED BY MKPROD",
				Model =	"models/dannio/718.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/718.txt"
					    }
}

list.Set( "Vehicles", "dannio_718mkprod2022", V )
