-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/autorun/sunseteasy_pompier_load.lua
--[[
    SunsetEasyRP - Pompiers
    Loader

    Base du metier de pompier :
      - des foyers geres par le serveur (sans entites), qui grandissent, se
        propagent selon la surface et brulent les joueurs selon la distance ;
      - une lance a incendie (modele fait maison, LDV a poignee pistolet) qui
        eteint en jet diffuse, et ne s'ouvre que pres d'un feu ;
      - des departs de feu automatiques (imprimante ou vehicule qui explose),
        un cocktail Molotov, et un allume-feu de test reserve au staff ;
      - le cocktail du metier Pyromane : un lancer toutes les 10 min, delai garde
        par SteamID (mort, changement de metier ou reconnexion n'y changent rien) ;
      - l'alerte des pompiers avec un repere GPS a l'ecran ;
      - quand des pompiers sont en service : departs de feu aleatoires et
        mega-feux sur des points / zones poses a l'outil, primes d'intervention,
        rondes de prevention (!ronde) ;
      - un modele de joueur "Sapeur-pompier" (tenue de feu, casque F1, ARI) et ses mains.

    Les SWEPs et l'entite du Molotov sont charges automatiquement depuis
    lua/weapons/ et lua/entities/.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_pompier/sh_config.lua")
    AddCSLuaFile("sunseteasy_pompier/sh_feu.lua")
    AddCSLuaFile("sunseteasy_pompier/sh_tenue.lua")
    AddCSLuaFile("sunseteasy_pompier/sh_pyromane.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_feu.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_eau.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_alertes.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_rondes.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_points.lua")
    AddCSLuaFile("sunseteasy_pompier/cl_hud.lua")

    include("sunseteasy_pompier/sh_config.lua")
    include("sunseteasy_pompier/sh_feu.lua")
    include("sunseteasy_pompier/sh_tenue.lua")
    include("sunseteasy_pompier/sh_pyromane.lua")
    include("sunseteasy_pompier/sv_feu.lua")
    include("sunseteasy_pompier/sv_alertes.lua")
    include("sunseteasy_pompier/sv_declencheurs.lua")
    include("sunseteasy_pompier/sv_points.lua")
    include("sunseteasy_pompier/sv_aleatoire.lua")
    include("sunseteasy_pompier/sv_primes.lua")
    include("sunseteasy_pompier/sv_rondes.lua")
    include("sunseteasy_pompier/sv_camion.lua")
    include("sunseteasy_pompier/sv_resources.lua")
else
    include("sunseteasy_pompier/sh_config.lua")
    include("sunseteasy_pompier/sh_feu.lua")
    include("sunseteasy_pompier/sh_tenue.lua")
    include("sunseteasy_pompier/sh_pyromane.lua")
    include("sunseteasy_pompier/cl_feu.lua")   -- cree la convar pompier_qualite, donc avant cl_eau
    include("sunseteasy_pompier/cl_eau.lua")
    include("sunseteasy_pompier/cl_alertes.lua")   -- avant cl_rondes / cl_points (polices, DrawMarker)
    include("sunseteasy_pompier/cl_rondes.lua")
    include("sunseteasy_pompier/cl_points.lua")
    include("sunseteasy_pompier/cl_hud.lua")
end

