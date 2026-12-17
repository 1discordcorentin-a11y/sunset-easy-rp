-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/autorun/sunseteasy_pub.lua
--[[
    Sunset EasyRP - PUBLICITES
    Loader

    Panneaux de pub dans la ville (mat au sol, support mural, panneau sur
    toit), tous au format 16:9 : les memes liens imgur s'affichent sur
    toutes les pubs. 1 lien = image fixe, plusieurs = defilement.
    Les liens se mettent dans sunseteasy_pub/sh_config.lua.

    Tool "Publicite" (Q > Outils > Sunset), superadmin : pose / supprime /
    tourne. Physgun pour deplacer (sauvegarde au lacher).
    Persistance : data/sunseteasy_pub/<map>.json cote serveur. La premiere
    fois sur une map, les emplacements de sv_emplacements.lua sont poses.

    /!\ sv_*.lua ne sont JAMAIS AddCSLuaFile.
]]--

SunsetPub = SunsetPub or {}

if SERVER then
    AddCSLuaFile("sunseteasy_pub/sh_config.lua")
    AddCSLuaFile("sunseteasy_pub/sh_supports.lua")
    AddCSLuaFile("sunseteasy_pub/cl_images.lua")
    AddCSLuaFile("sunseteasy_pub/cl_rendu.lua")

    include("sunseteasy_pub/sh_config.lua")
    include("sunseteasy_pub/sh_supports.lua")
    include("sunseteasy_pub/sv_emplacements.lua")
    include("sunseteasy_pub/sv_pub.lua")
else
    include("sunseteasy_pub/sh_config.lua")
    include("sunseteasy_pub/sh_supports.lua")
    include("sunseteasy_pub/cl_images.lua")
    include("sunseteasy_pub/cl_rendu.lua")
end

