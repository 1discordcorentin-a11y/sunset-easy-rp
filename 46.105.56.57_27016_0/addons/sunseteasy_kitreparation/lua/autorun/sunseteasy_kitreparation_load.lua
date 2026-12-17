-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/autorun/sunseteasy_kitreparation_load.lua
--[[
    SunsetEasyRP - Kit de reparation
    Loader

    Un PNJ (sunseteasy_kitreparation_npc, a poser au garage via le spawnmenu,
    categorie SunsetEasyRP, puis a sauvegarder en permaprop) vend une caisse a
    outils (C.Prix). Elle donne l'arme weapon_sunseteasy_kitreparation : on vise
    SON vehicule, on maintient clic gauche C.DureeReparation secondes et il est
    entierement repare (SVMod), sans mecanicien. Le kit est consomme apres
    C.Utilisations reparation(s).

    Modele : models/sunseteasy_kitreparation/caisse_outils.mdl (sources et
    apercus dans base serveur/_sources/sunseteasy_kitreparation).
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_kitreparation/sh_config.lua")
    AddCSLuaFile("sunseteasy_kitreparation/sh_kitreparation.lua")
    AddCSLuaFile("sunseteasy_kitreparation/cl_menu.lua")

    include("sunseteasy_kitreparation/sh_config.lua")
    include("sunseteasy_kitreparation/sh_kitreparation.lua")
    include("sunseteasy_kitreparation/sv_kitreparation.lua")
    include("sunseteasy_kitreparation/sv_resources.lua")
else
    include("sunseteasy_kitreparation/sh_config.lua")
    include("sunseteasy_kitreparation/sh_kitreparation.lua")
    include("sunseteasy_kitreparation/cl_menu.lua")
end

