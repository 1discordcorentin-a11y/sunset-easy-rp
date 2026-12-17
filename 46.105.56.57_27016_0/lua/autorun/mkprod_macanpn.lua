-- oink.industries
-- lua source: lua/autorun/mkprod_macanpn.lua
-- Porsche Macan Police Nationale (GTA V, mini rampe Vega) - vehicule a la maniere des voitures de Dannio
-- Genere par _sources/sunseteasy_macanpn/build.py

local V = {
    Name = "Porsche Macan Police Nationale",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP Police",
    Author = "MkProd",
    Information = "Made for MkProd",
    Model = "models/dannio/mkprod/macanpn.mdl",
    KeyValues = {
        vehiclescript = "scripts/vehicles/dannio/mkprod/macanpn.txt",
    },
}
list.Set("Vehicles", "mkproddannio_macanpn", V)

