-- oink.industries
-- lua source: lua/autorun/911_21.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Porsche 911 Turbo S 2021",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Pedro Nieto",
				Model =	"models/dannio/911_21.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/911_21.txt"
					    }
}

list.Set( "Vehicles", "dannio_2021_porsche_911_turbos", V )
