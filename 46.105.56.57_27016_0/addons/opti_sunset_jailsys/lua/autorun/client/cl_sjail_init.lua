-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/autorun/client/cl_sjail_init.lua
--[[
    SunsetEasyRP - Jail System V2
    Client Init
]]--

SJail = SJail or {}

-- Include shared
include("sunset_jail/sh_config.lua")
include("sunset_jail/shared/sh_meta.lua")
include("sunset_jail/shared/sh_functions.lua")

-- Include client
include("sunset_jail/client/cl_hooks.lua")
include("sunset_jail/client/cl_scoreboard.lua")

print("[SunsetJail] Jail System V2 charge (client)")

