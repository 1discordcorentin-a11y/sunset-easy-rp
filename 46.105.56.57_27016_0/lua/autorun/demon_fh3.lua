-- oink.industries
-- lua source: lua/autorun/demon_fh3.lua
local Category = "SGM Cars"

local V = {
				// Required information
				Name =	"2017 Dodge Demon",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "SentryGunMan",
				Information = "vroom vroom",
				Model =	"models/sentry/demon_fh3.mdl",
 
                                           

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/sentry/demon_fh3.txt"
					    }
}

list.Set( "Vehicles", "demon_fh3_sgm", V )


