-- oink.industries
-- lua source: addons/sunseteasy_megaphone/lua/autorun/sunseteasy_megaphone_load.lua
--[[
    SunsetEasyRP - Megaphone
    Loader

    Un megaphone (SWEP weapon_sunseteasy_megaphone, modele fait maison) :
      - clic gauche : allume / eteint ;
      - allume, la voix du porteur porte loin, traverse les murs (etouffee
        derriere un mur), avec un petit larsen au debut de chaque phrase et
        le souffle du haut-parleur ;
      - premiere personne : les mains du joueur tiennent le megaphone, qui
        vient a la bouche quand on parle ;
      - un anneau au sol montre au porteur jusqu'ou on l'entend.

    Le SWEP est charge automatiquement depuis lua/weapons/.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_megaphone/sh_config.lua")
    AddCSLuaFile("sunseteasy_megaphone/cl_megaphone.lua")

    include("sunseteasy_megaphone/sh_config.lua")
    include("sunseteasy_megaphone/sv_megaphone.lua")
    include("sunseteasy_megaphone/sv_resources.lua")
else
    include("sunseteasy_megaphone/sh_config.lua")
    include("sunseteasy_megaphone/cl_megaphone.lua")
end

