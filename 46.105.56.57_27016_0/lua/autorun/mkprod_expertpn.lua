-- oink.industries
-- lua source: lua/autorun/mkprod_expertpn.lua
-- Peugeot Expert Police Nationale (GTA V, expertmo) - vehicule a la maniere des voitures de Dannio
-- Genere par _sources/sunseteasy_expertpn/build.py

local V = {
    Name = "Peugeot Expert Police Nationale",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP Police",
    Author = "MkProd",
    Information = "Made for MkProd",
    Model = "models/dannio/mkprod/expertpn.mdl",
    KeyValues = {
        vehiclescript = "scripts/vehicles/dannio/mkprod/expertpn.txt",
    },
}
list.Set("Vehicles", "mkproddannio_expertpn", V)

