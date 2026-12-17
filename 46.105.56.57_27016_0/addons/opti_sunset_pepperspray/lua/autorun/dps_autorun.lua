-- oink.industries
-- lua source: addons/opti_sunset_pepperspray/lua/autorun/dps_autorun.lua
DPS = DPS or {}
DPS.Config = DPS.Config or {}
DPS.Constants = DPS.Constants or {}

-- Make loading functions
local function Inclu(f) return include("dps/"..f) end
local function AddCS(f) return AddCSLuaFile("dps/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/dps/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/dps/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/dps/"..f) end

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
	Inclu("server/sv_network.lua")

    -- Load client content
	AddCS("client/cl_functions.lua")
	AddCS("client/cl_hooks.lua")
	AddCS("client/cl_network.lua")

	-- Load fonts --
	AddRes("Montserrat-Bold.ttf")
	AddRes("Montserrat-Light.ttf")
	AddRes("Montserrat-Medium.ttf")

else

    -- Load client content
	Inclu("client/cl_functions.lua")
	Inclu("client/cl_hooks.lua")
	Inclu("client/cl_network.lua")

end
