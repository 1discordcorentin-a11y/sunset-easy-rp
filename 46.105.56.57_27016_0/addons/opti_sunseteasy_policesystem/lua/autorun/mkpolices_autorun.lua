-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/autorun/mkpolices_autorun.lua
MKPoliceS = MKPoliceS or {}

MKPoliceS.Config = MKPoliceS.Config or {}
MKPoliceS.Constants = MKPoliceS.Constants or {}
MKPoliceS.tRegistedFonts = MKPoliceS.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("mkpolices/"..f) end
local function AddCS(f) return AddCSLuaFile("mkpolices/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/mkpolices/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkpolices/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/mkpolices/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_functions.lua")
	Inclu("server/sv_network.lua")
	Inclu("server/sv_hooks.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")
	AddCS("client/cl_network.lua")
	AddCS("client/cl_interfaces.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

else

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")
	Inclu("client/cl_network.lua")
	Inclu("client/cl_interfaces.lua")

end
