-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/autorun/sunseteasy_jobperso_load.lua
--[[
    Sunset EasyRP - Job perso
    Des métiers sur mesure, un par joueur, SANS toucher à darkrp_customthings/jobs.lua.

    Au démarrage, l'addon réserve des places de métier vides (Config.Places), cachées de tous. Créer un
    job perso remplit une place : nom, skin, armes, salaire... tout de suite, pour tout le monde, sans
    lua refresh et sans redémarrage. Seul un nouveau skin du Workshop attend le reboot.

    En jeu (superadmin) : /jobperso
    Réglages : lua/sunseteasy_jobperso/sh_config.lua
    Les jobs sont dans data/sunseteasy_jobperso/jobs.json (un fichier par serveur).
    Console du serveur : sunset_jobperso_liste
                         sunset_jobperso_prolonger <steamid64> <jours>
                         sunset_jobperso_retirer <steamid64>
]]--

SunsetJobPerso = SunsetJobPerso or {}

local sDossier = "sunseteasy_jobperso/"

AddCSLuaFile(sDossier .. "sh_config.lua")
AddCSLuaFile(sDossier .. "sh_places.lua")
AddCSLuaFile(sDossier .. "cl_jobs.lua")
AddCSLuaFile(sDossier .. "cl_admin.lua")
AddCSLuaFile(sDossier .. "cl_carte.lua")

include(sDossier .. "sh_config.lua")
include(sDossier .. "sh_places.lua")

if SERVER then
    include(sDossier .. "sv_jobs.lua")
    include(sDossier .. "sv_effets.lua")
    include(sDossier .. "sv_admin.lua")
else
    include(sDossier .. "cl_jobs.lua")
    include(sDossier .. "cl_admin.lua")
    include(sDossier .. "cl_carte.lua")
end

