-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/autorun/mkguns_autorun.lua
MKGunS = MKGunS or {}

MKGunS.Config = MKGunS.Config or {}
MKGunS.Constants = MKGunS.Constants or {}
MKGunS.tRegistedFonts = MKGunS.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("mkguns/"..f) end
local function AddCS(f) return AddCSLuaFile("mkguns/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/mkguns/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkguns/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/mkguns/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")
IncAdd("shared/sh_register.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_register.lua")

    -- Load client library
    AddCS("libraries/cl_w3d_vgui.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")
	AddCS("client/cl_register.lua")
	AddCS("client/cl_register_lua.lua")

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
	Inclu("client/cl_register.lua")
	Inclu("client/cl_register_lua.lua")

end
