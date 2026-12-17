-- oink.industries
-- lua source: addons/opti_sunseteasy_panelstaff/lua/autorun/sh_panelstaff_loader.lua
--[[
    Sunset Easy Panel Staff
    
    Script de monitoring pour panel de gestion de staff
    Compatible avec sunset_adminsys
    
    Version: 1.0.0
    Auteur: Claude pour SunsetEasyRP
]]

if SERVER then
    -- Configuration serveur (contient les secrets MySQL / clé Steam :
    -- ne JAMAIS envoyer au client, donc pas d'AddCSLua et include côté serveur uniquement)
    include("sunset_easy_panelstaff/sv_config.lua")

    -- Fichiers serveur
    include("sunset_easy_panelstaff/server/sv_database.lua")
    include("sunset_easy_panelstaff/server/sv_tracking.lua")
    include("sunset_easy_panelstaff/server/sv_api.lua")
    
    print("[SPanel] Sunset Easy Panel Staff v" .. SPanel.Version .. " chargé")
end

