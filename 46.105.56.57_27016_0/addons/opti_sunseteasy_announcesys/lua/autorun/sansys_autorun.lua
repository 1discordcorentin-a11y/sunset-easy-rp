-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/autorun/sansys_autorun.lua
SAnSys = SAnSys or {}
SAnSys.Config = SAnSys.Config or {}
SAnSys.Constants = SAnSys.Constants or {}

SAnSys.SQL = SAnSys.SQL or {}

SAnSys.Override = SAnSys.Override or {}
SAnSys.Fonts = SAnSys.Fonts or {}

print("[SAnSys] Loading the addon...")

-- Make loading functions
local function Inclu(f) return include("sansys/"..f) end
local function AddCS(f) return AddCSLuaFile("sansys/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/sansys/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/mkprod/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/sansys/"..f) end

-- Load shared files
IncAdd("sh_constants.lua")
IncAdd("shared/sh_functions.lua")

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
    Inclu("server/sv_hooks.lua")
    Inclu("server/sv_functions.lua")
    Inclu("server/sv_concommands.lua")
    Inclu("server/sv_network.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")
    AddCS("client/cl_network.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

    AddSound("announcement.wav")

else

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")
    Inclu("client/cl_network.lua")

end

print("[SAnSys] Addon successfully loaded !")
