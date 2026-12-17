-- oink.industries
-- lua source: lua/autorun/belair1957.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "WizWagons"

local V = {
    -- required info
    Name = "Chevrolet Bel Air 1957",
    Model = "models/wizwagons/chevrolet/belair1957.mdl",
    Class = PrVeh,
    Category = Cat,

    -- optional info
    Author = "wizerd",
    Information = "",

    KeyValues = {
            vehiclescript = "scripts/vehicles/wizwagons/belair1957.txt"
    }
} 
list.Set( "Vehicles", "belair1957", V )
