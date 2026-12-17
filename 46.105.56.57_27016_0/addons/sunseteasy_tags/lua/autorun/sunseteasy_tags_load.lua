-- oink.industries
-- lua source: addons/sunseteasy_tags/lua/autorun/sunseteasy_tags_load.lua
--[[
    SunsetEasyRP - Tags (graffitis sur la map, facon CS)
    Loader

    Touche J (sh_config.lua, Touche), pour tout le monde :
      - appui bref : tague le dernier tag choisi sur le mur / le sol vise ;
      - maintenue  : ouvre la grille, relacher sur un tag debloque le tague ;
        relacher sur un tag verrouille laisse la grille ouverte pour l'acheter ;
      - pas encore de tag choisi : la grille s'ouvre (clic pour taguer / acheter).
    Touche en plus, au choix du joueur : bind <touche> +sunset_tag
    Grille sans touche : sunset_tag_menu

    Regles (sh_config.lua) : chaque tag s'achete 300 Suncoins et reste
    debloque pour toujours (MySQL), utilisations illimitees ; 1 tag pose a la
    fois par joueur, efface au bout de 10 min, 1 min entre deux poses.

    Textures : les stickers d'armes (TFA.Sunset.StickerList,
    materials/sunset_stickers2/, addon sunseteasy_arme_tfa).

    Superadmin : sunset_tag_effacer (tag vise), sunset_tag_vider (tous les tags).
]]--

SunsetTags = SunsetTags or {}

if SERVER then
    AddCSLuaFile("sunseteasy_tags/sh_config.lua")
    AddCSLuaFile("sunseteasy_tags/sh_tags.lua")
    AddCSLuaFile("sunseteasy_tags/cl_tags.lua")
end

include("sunseteasy_tags/sh_config.lua")
include("sunseteasy_tags/sh_tags.lua")

if SERVER then
    include("sunseteasy_tags/sv_tags.lua")
else
    include("sunseteasy_tags/cl_tags.lua")
end

