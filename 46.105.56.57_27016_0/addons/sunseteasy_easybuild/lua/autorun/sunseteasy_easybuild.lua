-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/autorun/sunseteasy_easybuild.lua
--[[
    Sunset EasyRP - EASY BUILD
    Tool de construction : plaques sur mesure (base models/hunter/plates/plate2x2.mdl).
    Reglages : lua/sunseteasy_easybuild/sh_config.lua
]]--

SunsetEB = SunsetEB or {}

local sDossier = "sunseteasy_easybuild/"

AddCSLuaFile(sDossier .. "sh_config.lua")
AddCSLuaFile(sDossier .. "sh_geometrie.lua")
AddCSLuaFile(sDossier .. "cl_easybuild.lua")

include(sDossier .. "sh_config.lua")
include(sDossier .. "sh_geometrie.lua")

if SERVER then
    include(sDossier .. "sv_easybuild.lua")
else
    include(sDossier .. "cl_easybuild.lua")
end

