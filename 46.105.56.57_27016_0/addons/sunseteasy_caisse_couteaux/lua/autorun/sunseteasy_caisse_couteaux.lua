-- oink.industries
-- lua source: addons/sunseteasy_caisse_couteaux/lua/autorun/sunseteasy_caisse_couteaux.lua
--[[
    Caisse Couteaux CS (12/12/2026) : une caisse de la boutique F1 qui donne un couteau CS:GO
    (addon opti_wks_csgo_couteaux) pour toujours, rangé dans les armes perm. de SBuy (table sbuy_weaponsinv).
    Jamais de doublon : le tirage se fait seulement parmi les couteaux que le joueur n'a pas encore.

    sh_config.lua           nom, prix, raretés, liste des 36 couteaux (envoyé aux joueurs)
    sv_config.lua           les chances par rareté (JAMAIS envoyé aux joueurs)
    sv_caisse_couteaux.lua  paiement, tirage, couteau donné, journal, annonce
    cl_caisse_couteaux.lua  branchement à la page de la boutique v2 (gms_ashop, wasied/cl_menu.lua)
]]--

SunsetCouteaux = SunsetCouteaux or {}

local DOSSIER = "sunseteasy_caisse_couteaux/"

if SERVER then
    AddCSLuaFile(DOSSIER .. "sh_config.lua")
    AddCSLuaFile(DOSSIER .. "cl_caisse_couteaux.lua")

    include(DOSSIER .. "sh_config.lua")
    include(DOSSIER .. "sv_config.lua")
    include(DOSSIER .. "sv_caisse_couteaux.lua")
else
    include(DOSSIER .. "sh_config.lua")
    include(DOSSIER .. "cl_caisse_couteaux.lua")
end

