-- oink.industries
-- lua source: addons/sunseteasy_taxi/lua/autorun/sunseteasy_taxi_load.lua
--[[
    SunsetEasyRP - Taxi
    Loader

    Courses automatiques pour le metier Conducteur de Taxi :
      - un client (PNJ) attend sur un trottoir de la carte (points de Config.Points,
        places a partir de la BSP de rp_rockford_v2b) ;
      - le chauffeur suit le repere et s'arrete a cote de lui : le client marche
        jusqu'a la portiere et s'assoit sur une place passager libre (SVMod), ou
        disparait dans la voiture s'il n'y a pas de place ;
      - arrive a destination, il descend, fait quelques pas et disparait :
        Config.Paie pour le chauffeur, puis un nouveau client quelques secondes plus tard ;
      - !annulercourse annule la course en cours.

    Les appels de l'application Services du telephone ("Taxi") ne changent pas.
    L'entite du client est chargee automatiquement depuis lua/entities/.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_taxi/sh_config.lua")
    AddCSLuaFile("sunseteasy_taxi/cl_taxi.lua")

    include("sunseteasy_taxi/sh_config.lua")
    include("sunseteasy_taxi/sv_taxi.lua")
else
    include("sunseteasy_taxi/sh_config.lua")
    include("sunseteasy_taxi/cl_taxi.lua")
end

