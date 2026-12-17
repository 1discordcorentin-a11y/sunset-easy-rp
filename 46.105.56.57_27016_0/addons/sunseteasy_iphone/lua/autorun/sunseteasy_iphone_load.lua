-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/autorun/sunseteasy_iphone_load.lua
--[[
    SunsetEasyRP - iPhone
    Loader

    Un telephone (SWEP + ecran DHTML en bas a droite) avec :
      - ecran de verrouillage, accueil, dock, notifications, Dynamic Island
      - Telephone (appels voix entre joueurs), Messages (SMS persistants), Contacts
      - Reglages (fond d'ecran, silencieux), Calculatrice, Notes
      - Services (branche sur l'addon 911), Marketplace (ouvre le menu)
      - autres apps en "Bientot disponible" (Apps, Camera, Photos, Messenger, Plans, Radio, Activite)

    Numeros, contacts et SMS sont persistes en SQLite (sv_phone.lua / sv_sms.lua).
    Le SWEP est charge automatiquement depuis lua/weapons/.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_iphone/sh_config.lua")
    AddCSLuaFile("sunseteasy_iphone/sh_apps.lua")
    AddCSLuaFile("sunseteasy_iphone/sh_services.lua")
    AddCSLuaFile("sunseteasy_iphone/cl_html_style.lua") -- l'interface est en trois morceaux (64 Ko max par fichier)
    AddCSLuaFile("sunseteasy_iphone/cl_html_core.lua")
    AddCSLuaFile("sunseteasy_iphone/cl_html_apps.lua")
    AddCSLuaFile("sunseteasy_iphone/cl_phone.lua")
    AddCSLuaFile("sunseteasy_iphone/cl_phone_lua.lua") -- telephone en Lua pur (clients 32 bits)
    AddCSLuaFile("sunseteasy_iphone/cl_phone_lua_social.lua") -- Photos, X, Snap, Annonces, Darknet
    AddCSLuaFile("sunseteasy_iphone/cl_phone_lua_apps.lua")   -- Store, Printers, Securite, Famille, Gouvernement, Police
    AddCSLuaFile("sunseteasy_iphone/cl_phone_lua_games.lua")  -- Jeux

    include("sunseteasy_iphone/sh_config.lua")
    include("sunseteasy_iphone/sh_apps.lua")
    include("sunseteasy_iphone/sv_db.lua") -- serveur-only : couche MySQL partagee
    include("sunseteasy_iphone/sv_phone.lua")
    include("sunseteasy_iphone/sv_sms.lua")
    include("sunseteasy_iphone/sv_calls.lua")
    include("sunseteasy_iphone/sv_photos.lua") -- serveur-only : contient le webhook Discord
    include("sunseteasy_iphone/sv_logs.lua")   -- serveur-only : journal Discord des echanges
    include("sunseteasy_iphone/sv_airdrop.lua")
    include("sunseteasy_iphone/sv_store.lua")
    include("sunseteasy_iphone/sv_x.lua")
    include("sunseteasy_iphone/sv_snap.lua")
    include("sunseteasy_iphone/sh_services.lua")
    include("sunseteasy_iphone/sv_printers.lua")
    include("sunseteasy_iphone/sv_extra.lua")
    include("sunseteasy_iphone/sv_gov.lua")
    include("sunseteasy_iphone/sv_police.lua")
    include("sunseteasy_iphone/sv_marley.lua")
    include("sunseteasy_iphone/sv_web.lua")       -- pont avec sunsetgames.fr/telephone
    include("sunseteasy_iphone/sv_resources.lua")
else
    include("sunseteasy_iphone/sh_config.lua")
    include("sunseteasy_iphone/sh_apps.lua")
    include("sunseteasy_iphone/sh_services.lua")
    include("sunseteasy_iphone/cl_html_style.lua")
    include("sunseteasy_iphone/cl_html_core.lua")
    include("sunseteasy_iphone/cl_html_apps.lua") -- recolle SunsetPhone.HTML, donc avant cl_phone
    include("sunseteasy_iphone/cl_phone.lua")
    include("sunseteasy_iphone/cl_phone_lua.lua") -- apres cl_phone : utilise SunsetPhone.Bridge
    include("sunseteasy_iphone/cl_phone_lua_social.lua") -- apres cl_phone_lua : utilise SunsetPhone.LuaKit
    include("sunseteasy_iphone/cl_phone_lua_apps.lua")   -- apres social (briques communes)
    include("sunseteasy_iphone/cl_phone_lua_games.lua")
end

