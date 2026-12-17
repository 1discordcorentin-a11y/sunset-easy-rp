-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/autorun/sunset_f5menu_init.lua
-- Entry point for the Sunset F5 menu.
-- GMod only auto-runs files in lua/autorun, so this loader is what pulls in
-- everything under lua/sunset_f5menu/. Without it, none of the addon code runs
-- and the menu never opens when the key is pressed.

if SERVER then

    -- Ship the shared + client files to clients
    AddCSLuaFile("sunset_f5menu/sh_config.lua")
    AddCSLuaFile("sunset_f5menu/client/cl_network.lua")
    AddCSLuaFile("sunset_f5menu/client/cl_settings.lua")
    AddCSLuaFile("sunset_f5menu/client/cl_interfaces.lua")
    AddCSLuaFile("sunset_f5menu/client/cl_hooks.lua")

    -- Shared config (defines SF5Menu / SF5Menu.Config used by both realms)
    include("sunset_f5menu/sh_config.lua")

    -- Server realm
    include("sunset_f5menu/server/sv_network.lua")
    include("sunset_f5menu/server/sv_hooks.lua")

end

if CLIENT then

    -- Shared config must load before the client files that read it
    include("sunset_f5menu/sh_config.lua")

    include("sunset_f5menu/client/cl_network.lua")
    include("sunset_f5menu/client/cl_settings.lua")
    include("sunset_f5menu/client/cl_interfaces.lua")
    include("sunset_f5menu/client/cl_hooks.lua")

end

