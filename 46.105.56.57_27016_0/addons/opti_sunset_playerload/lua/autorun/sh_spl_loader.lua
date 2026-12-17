-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/autorun/sh_spl_loader.lua
--[[
    Sunset PlayerLoad - Autorun
    Version optimisée et standalone
    
    Écran de chargement personnalisé pour Garry's Mod
]]

SPL = SPL or {}
SPL.Version = "2.0.0"

local sPath = "sunset_playerload/"

-- ============================================
-- CHARGEMENT DES FICHIERS
-- ============================================

-- Configuration (partagée)
AddCSLuaFile(sPath .. "sh_config.lua")
include(sPath .. "sh_config.lua")

-- Fonctions partagées
AddCSLuaFile(sPath .. "shared/sh_functions.lua")
include(sPath .. "shared/sh_functions.lua")

-- Fichiers client
if CLIENT then
    include(sPath .. "client/cl_functions.lua")
    include(sPath .. "client/cl_interfaces.lua")
    include(sPath .. "client/cl_interfaces_lua.lua") -- version Lua (clients 32 bits)
    include(sPath .. "client/cl_network.lua")
end

-- Fichiers serveur
if SERVER then
    AddCSLuaFile(sPath .. "client/cl_functions.lua")
    AddCSLuaFile(sPath .. "client/cl_interfaces.lua")
    AddCSLuaFile(sPath .. "client/cl_interfaces_lua.lua")
    AddCSLuaFile(sPath .. "client/cl_network.lua")
    
    include(sPath .. "server/sv_hooks.lua")
    include(sPath .. "server/sv_network.lua")
end

-- ============================================
-- MESSAGE DE CHARGEMENT
-- ============================================

print("=============================================")
print("[SPL] Sunset PlayerLoad v" .. SPL.Version .. " chargé!")
print("[SPL] Standalone et optimisé")
print("=============================================")

