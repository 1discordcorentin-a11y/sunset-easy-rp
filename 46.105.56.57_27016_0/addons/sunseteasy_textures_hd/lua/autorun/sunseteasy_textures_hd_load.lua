-- oink.industries
-- lua source: addons/sunseteasy_textures_hd/lua/autorun/sunseteasy_textures_hd_load.lua
--[[
    SunsetEasyRP - Textures HD
    Loader

    Routes et trottoirs de la carte plus nets : la carte n'est pas modifiee, le client remplace en
    memoire la texture de quelques materiaux (meme principe que les textures de saison).
    Tout est cote client. Un joueur qui n'a pas les textures garde la carte d'origine.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_textures_hd/cartes/rp_rockford_v2b.lua")
    AddCSLuaFile("sunseteasy_textures_hd/cl_textures_hd.lua")
    return
end

include("sunseteasy_textures_hd/cartes/rp_rockford_v2b.lua")
include("sunseteasy_textures_hd/cl_textures_hd.lua")

