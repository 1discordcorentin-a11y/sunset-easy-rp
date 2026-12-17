-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/autorun/sunset_zonegf_load.lua
--[[
    SunsetEasyRP - Zone GF
    Loader

    Zone PvP instanciee + menu DHTML (lobby global + classement).
    Isolation : SetNoDraw + EntityEmitSound (cf. cl_zonegf.lua) car
    SetPreventTransmit n'est pas fiable sur les joueurs.

    /!\ sv_sql.lua n'est JAMAIS AddCSLuaFile (identifiants MySQL server-only).
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_zonegf/sh_config.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_zonegf.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_menu.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_menu_lua.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_hud.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_marker.lua")
    AddCSLuaFile("sunseteasy_zonegf/cl_killcam.lua")

    include("sunseteasy_zonegf/sh_config.lua")
    include("sunseteasy_zonegf/sv_sql.lua")
    include("sunseteasy_zonegf/sv_zonegf.lua")
    include("sunseteasy_zonegf/sv_points.lua")
    include("sunseteasy_zonegf/sv_restrict.lua")
    include("sunseteasy_zonegf/sv_network.lua")
else
    include("sunseteasy_zonegf/sh_config.lua")
    include("sunseteasy_zonegf/cl_zonegf.lua")
    include("sunseteasy_zonegf/cl_menu.lua")
    include("sunseteasy_zonegf/cl_menu_lua.lua")
    include("sunseteasy_zonegf/cl_hud.lua")
    include("sunseteasy_zonegf/cl_marker.lua")
    include("sunseteasy_zonegf/cl_killcam.lua")
end

