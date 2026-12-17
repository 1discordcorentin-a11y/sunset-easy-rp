-- oink.industries
-- lua source: lua/autorun/v60_dannio.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Volvo V60 2018",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "Seguimos con los versos perversos demuestro a todos que ejerzo De chico raro, con descaro, hijo de Amparo y de un tuerto Mi tío es Berto, no Romero, no Tomillo Ver todos los días al primo pillo, que pillaba frío y no se abriga Le suena la barriga, ¿diga?",
				Model =	"models/dannio/v60.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/v60.txt"
					    }
}

list.Set( "Vehicles", "dannio_2018_volvo_v60", V )
