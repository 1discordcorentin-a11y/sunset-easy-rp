-- oink.industries
-- lua source: addons/opti_gms_printers/lua/autorun/sh_elegant_printers.lua
elegant_printers = elegant_printers or {}
local function Inclu(f) return include("elegant_printers/"..f) end
local function AddCS(f) return AddCSLuaFile("elegant_printers/"..f) end
local function IncAdd(f) return Inclu(f), AddCS(f) end

IncAdd("sh_config.lua")
IncAdd("sh_upgrades.lua")
IncAdd("sh_main.lua")
IncAdd("sh_addtof4.lua")

if SERVER then
    
	include("elegant_printers/sv_main.lua")
    AddCSLuaFile("elegant_printers/cl_main.lua")

else

    include("elegant_printers/cl_main.lua")
    
end
