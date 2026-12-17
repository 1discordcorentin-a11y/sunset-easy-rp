-- oink.industries
-- lua source: lua/autorun/mkprod_cliobana.lua
-- Renault Clio Banalisée Police (GTA V, VModding & Victor) - vehicule a la maniere des voitures de Dannio
-- Genere par _sources/sunseteasy_cliobana/build.py

local V = {
    Name = "Renault Clio Banalisée Police",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP Police",
    Author = "MkProd",
    Information = "Made for MkProd",
    Model = "models/dannio/mkprod/cliobana.mdl",
    KeyValues = {
        vehiclescript = "scripts/vehicles/dannio/mkprod/cliobana.txt",
    },
}
list.Set("Vehicles", "mkproddannio_cliobana", V)

