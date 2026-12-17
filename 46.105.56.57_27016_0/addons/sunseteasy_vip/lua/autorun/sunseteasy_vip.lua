-- oink.industries
-- lua source: addons/sunseteasy_vip/lua/autorun/sunseteasy_vip.lua
-- sunseteasy_vip : le VIP rangé à part du grade SAM. Voir lua/sunseteasy_vip/sh_vip.lua.
if SERVER then AddCSLuaFile("sunseteasy_vip/sh_vip.lua") end
include("sunseteasy_vip/sh_vip.lua")
if SERVER then include("sunseteasy_vip/sv_vip.lua") end

