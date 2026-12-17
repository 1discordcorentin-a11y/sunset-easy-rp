-- oink.industries
-- lua source: addons/opti_sunseteasy_salaryranks/lua/autorun/jfsr_autorun.lua
JFSR = JFSR or {}
JFSR.Config = JFSR.Config or {}
JFSR.Constants = JFSR.Constants or {}

-- Make loading functions
local function Inclu(f) return include("jfsr/"..f) end
local function AddCS(f) return AddCSLuaFile("jfsr/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

local function AddMat(f) return resource.AddSingleFile("materials/jfsr/"..f) end
local function AddRes(f) return resource.AddSingleFile("resource/fonts/"..f) end

-- Load addon files
IncAdd("sh_config.lua")

if SERVER then

    -- Load server content
    Inclu("server/sv_hooks.lua")

end
