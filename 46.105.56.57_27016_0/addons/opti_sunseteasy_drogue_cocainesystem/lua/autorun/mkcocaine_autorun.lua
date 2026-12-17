-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/autorun/mkcocaine_autorun.lua
MKCocaine = MKCocaine or {}

MKCocaine.Config = MKCocaine.Config or {}
MKCocaine.Constants = MKCocaine.Constants or {}
MKCocaine.tRegistedFonts = MKCocaine.tRegistedFonts or {}

-- Make loading functions
local function Inclu(f) return include("mkcocaine/"..f) end
local function AddCS(f) return AddCSLuaFile("mkcocaine/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/mkcocaine/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkcocaine/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/mkcocaine/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_functions.lua")
	Inclu("server/sv_hooks.lua")
	Inclu("server/sv_network.lua")

    -- Load client library
    AddCS("libraries/cl_w3d_vgui.lua")
	AddCS("libraries/cl_wasiedimgur.lua")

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
    
    -- Load client library
    Inclu("libraries/cl_w3d_vgui.lua")
	Inclu("libraries/cl_wasiedimgur.lua")

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")
	Inclu("client/cl_interfaces.lua")
	Inclu("client/cl_network.lua")

end
