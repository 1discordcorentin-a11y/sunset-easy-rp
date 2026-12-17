-- oink.industries
-- lua source: lua/autorun/mkprod_touranraid.lua
-- Volkswagen Touran du RAID (GTA V, rampe Whelen Patriot) - vehicule a la maniere des voitures de Dannio
-- Genere par _sources/sunseteasy_touranraid/build.py

local V = {
    Name = "Volkswagen Touran RAID",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP Police",
    Author = "MkProd",
    Information = "Made for MkProd",
    Model = "models/dannio/mkprod/touranraid.mdl",
    KeyValues = {
        vehiclescript = "scripts/vehicles/dannio/mkprod/touranraid.txt",
    },
}
list.Set("Vehicles", "mkproddannio_touranraid", V)

