-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/autorun/sdeliverys_autorun.lua
SDeliverys = SDeliverys or {}

SDeliverys.Config = SDeliverys.Config or {}
SDeliverys.Constants = SDeliverys.Constants or {}
SDeliverys.tRegistedFonts = SDeliverys.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("sdeliverys/"..f) end
local function AddCS(f) return AddCSLuaFile("sdeliverys/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/sdeliverys/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/sdeliverys/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/sdeliverys/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

-- Load libraries shared
IncAdd("libraries/localnwvars.lua")

-- Load meta files
IncAdd("shared/sh_meta.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_functions.lua")
	Inclu("server/sv_hooks.lua")
	Inclu("server/sv_network.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")
	AddCS("client/cl_interfaces.lua")
	AddCS("client/cl_network.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

else
	
    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")
	Inclu("client/cl_interfaces.lua")
	Inclu("client/cl_network.lua")

end
