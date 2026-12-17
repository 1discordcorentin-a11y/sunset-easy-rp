-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/autorun/mkmecanic_autorun.lua
MKMecanic = MKMecanic or {}

MKMecanic.Config = MKMecanic.Config or {}
MKMecanic.Constants = MKMecanic.Constants or {}
MKMecanic.tRegistedFonts = MKMecanic.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("mkmecanic/"..f) end
local function AddCS(f) return AddCSLuaFile("mkmecanic/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/mkmecanic/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkmecanic/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/mkmecanic/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_functions.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

else

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")

end
