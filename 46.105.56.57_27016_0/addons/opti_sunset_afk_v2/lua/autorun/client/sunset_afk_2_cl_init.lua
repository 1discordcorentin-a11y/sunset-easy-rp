-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/autorun/client/sunset_afk_2_cl_init.lua
-- ============================================================
-- AUTORUN CLIENT - sunset_afk_v2
-- ============================================================
sunsetAFK = {}
sunsetAFK.ui = {}
sunsetAFK.variables = {}

include("main/sh_config.lua")
include("main/clientside/network.lua")
include("main/clientside/hooks.lua")
include("main/clientside/ui/currencyFrame.lua")  -- GenerateConfirmMenu (utilisé par network.lua)
include("main/clientside/ui/currencyFrame_lua.lua")  -- version Lua pure (clients 32 bits) + bouton SunsetAFK.Button
include("main/clientside/ui/body.lua")
include("main/clientside/ui/body_lua.lua")  -- écran AFK en Lua pur (clients 32 bits)

