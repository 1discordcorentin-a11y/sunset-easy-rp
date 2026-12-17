-- oink.industries
-- lua source: addons/sunseteasy_cartepolice/lua/autorun/sunseteasy_cartepolice_load.lua
--[[
    SunsetEasyRP - Carte de police
    Loader

    Tout joueur d'un metier de police (sh_config.lua : Policier, Chef de Police)
    recoit la carte "Carte de police" (weapon_sunseteasy_carte_police), comme la
    carte du permis de port d'arme : photo Steam, nom RP, grade et echelon
    (opti_gms_police_rank), unite (d'apres le skin de la penderie police), matricule.
    Elle est retiree des qu'il quitte la police. Impossible a jeter.

    Le grade s'affiche sur la carte meme en skin BAC : sortir sa carte, c'est
    justement se faire reconnaitre.

    L'arme est chargee automatiquement depuis lua/weapons/.
]]--

SunsetCartePolice = SunsetCartePolice or {}

if SERVER then
    AddCSLuaFile("sunseteasy_cartepolice/sh_config.lua")
    AddCSLuaFile("sunseteasy_cartepolice/cl_carte.lua")

    include("sunseteasy_cartepolice/sh_config.lua")
    include("sunseteasy_cartepolice/sv_carte.lua")
else
    include("sunseteasy_cartepolice/sh_config.lua")
    include("sunseteasy_cartepolice/cl_carte.lua")
end

