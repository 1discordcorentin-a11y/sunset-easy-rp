-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/autorun/mkfood_autorun.lua
MKFood = MKFood or {}

MKFood.Config = MKFood.Config or {}
MKFood.Constants = MKFood.Constants or {}
MKFood.tRegistedFonts = MKFood.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("mkfood/"..f) end
local function AddCS(f) return AddCSLuaFile("mkfood/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/mkfood/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkfood/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/mkfood/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load client library
    AddCS("libraries/cl_w3d_vgui.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

else
    
    -- Load client library
    Inclu("libraries/cl_w3d_vgui.lua")

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")

end
