-- oink.industries
-- lua source: addons/sunseteasy_visuel/lua/autorun/sunseteasy_visuel.lua
--[[
    Sunset EasyRP - VISUEL
    Chargeur de l'addon (shared).

    But de l'addon : appliquer sur l'ecran du joueur les post-process NATIFS de
    Garry's Mod (color modify, bloom, sharpen, motion blur, sunbeams) + une
    vignette maison, pour une image plus saturee / plus jolie, sans shader
    externe et sans contenu a telecharger.

    Tout est CLIENTSIDE : aucun impact serveur, aucune donnee reseau
    (sauf l'ouverture du menu par commande chat).
]]--

AddCSLuaFile("sunseteasy_visuel/sh_config.lua")
AddCSLuaFile("sunseteasy_visuel/cl_core.lua")
AddCSLuaFile("sunseteasy_visuel/cl_menu.lua")
AddCSLuaFile("sunseteasy_visuel/cl_options.lua")

include("sunseteasy_visuel/sh_config.lua")

if SERVER then
    include("sunseteasy_visuel/sv_chat.lua")
else
    include("sunseteasy_visuel/cl_core.lua")
    include("sunseteasy_visuel/cl_menu.lua")
    include("sunseteasy_visuel/cl_options.lua")
end

