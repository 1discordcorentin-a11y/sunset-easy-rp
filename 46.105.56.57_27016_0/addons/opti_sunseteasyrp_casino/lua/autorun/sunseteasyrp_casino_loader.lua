-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/autorun/sunseteasyrp_casino_loader.lua
--[[
    SunsetEasyRP Casino - Crash Game
    Autorun Loader
    
    Ce fichier charge tous les modules nécessaires
]]--

SunsetCasino = SunsetCasino or {}

-- Charge la configuration
if SERVER then
    AddCSLuaFile("sunseteasyrp_casino/config.lua")
end
include("sunseteasyrp_casino/config.lua")

-- Message de chargement
local function PrintLoad(msg)
    local prefix = "[SunsetCasino]"
    if SERVER then
        print(prefix .. " [SERVER] " .. msg)
    else
        print(prefix .. " [CLIENT] " .. msg)
    end
end

PrintLoad("Crash Game charge avec succes!")
PrintLoad("Version: 1.0.0")
PrintLoad("Auteur: SunsetEasyRP")

