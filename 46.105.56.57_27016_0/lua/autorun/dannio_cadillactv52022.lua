-- oink.industries
-- lua source: lua/autorun/dannio_cadillactv52022.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Cadillac CT5-V Blackwing 2022",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "COMMISSIONED BY MKPROD",
				Model =	"models/dannio/CT5V.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/CT5V.txt"
					    }
}

list.Set( "Vehicles", "dannio_CT5Vmkprod2022", V )
