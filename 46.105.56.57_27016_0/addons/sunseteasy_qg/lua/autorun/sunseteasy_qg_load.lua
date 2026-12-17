-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/autorun/sunseteasy_qg_load.lua
--[[
    Sunset EasyRP - QG (intérieurs partagés)
    Un seul intérieur sur la map, plusieurs groupes dedans en même temps : chaque groupe a sa
    session, et les joueurs des autres sessions sont cachés, muets et traversables.
    Même système pour les villas : un propriétaire, et un accès public ou avec mot de passe.

    Réglages : lua/sunseteasy_qg/sh_config.lua
    Placer les QG en jeu (superadmin) : /qgadmin
    Côté joueur : E sur l'entrée, /qg (ou /mavilla) à l'intérieur pour inviter et gérer.
    Donner une villa (console du serveur) : sunset_villa_donner <steamid ou pseudo> [jours]
]]--

SunsetQG = SunsetQG or {}

local sDossier = "sunseteasy_qg/"

AddCSLuaFile(sDossier .. "sh_config.lua")
AddCSLuaFile(sDossier .. "cl_isolation.lua")
AddCSLuaFile(sDossier .. "cl_hud.lua")
AddCSLuaFile(sDossier .. "cl_menu.lua")
AddCSLuaFile(sDossier .. "cl_villa_page.lua")
AddCSLuaFile(sDossier .. "cl_villa.lua")
AddCSLuaFile(sDossier .. "cl_admin.lua")

include(sDossier .. "sh_config.lua")

if SERVER then
    include(sDossier .. "sv_lieux.lua")
    include(sDossier .. "sv_villas.lua")
    include(sDossier .. "sv_sessions.lua")
    include(sDossier .. "sv_isolation.lua")
    include(sDossier .. "sv_admin.lua")
else
    include(sDossier .. "cl_isolation.lua")
    include(sDossier .. "cl_hud.lua")
    include(sDossier .. "cl_menu.lua")
    include(sDossier .. "cl_villa_page.lua")
    include(sDossier .. "cl_villa.lua")
    include(sDossier .. "cl_admin.lua")
end

