-- oink.industries
-- lua source: addons/opti_sunseteasy_hobojob/lua/autorun/shobojob_autorun.lua
SHoboJob = SHoboJob or {}
SHoboJob.Config = SHoboJob.Config or {}
SHoboJob.Constants = SHoboJob.Constants or {}

print("[SHoboJob] Loading the addon...")

-- Make loading functions
local function Inclu(f) return include("shobojob/"..f) end
local function AddCS(f) return AddCSLuaFile("shobojob/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/shobojob/"..f) end
local function AddSound(f) return resource.AddSingleFile("sound/shobojob/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/shobojob/"..f) end

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
    Inclu("server/sv_network.lua")

    -- Load client content
    AddCS("client/cl_network.lua")

    AddSound("fart.wav")
    AddSound("rot.wav")

else

    -- Load client content
    Inclu("client/cl_network.lua")

end

print("[SHoboJob] Addon successfully loaded !")
