-- oink.industries
-- lua source: addons/opti_sunseteasy_calltoaction/lua/autorun/sh_cta_loader.lua
--[[
    SunsetEasy Call To Action
    Système d'incitation visuelle boutique en jeu
    
    Style Roblox : Point au sol + Flair + Produit en lévitation
]]

SCTA = SCTA or {}
SCTA.Version = "1.0.0"

local sPath = "sunseteasy_cta/"

-- ============================================
-- CHARGEMENT DES FICHIERS
-- ============================================

-- Configuration (partagée)
AddCSLuaFile(sPath .. "sh_config.lua")
include(sPath .. "sh_config.lua")

-- Fichiers client
if CLIENT then
    include(sPath .. "client/cl_render.lua")
    include(sPath .. "client/cl_effects.lua")
end

-- Fichiers serveur
if SERVER then
    AddCSLuaFile(sPath .. "client/cl_render.lua")
    AddCSLuaFile(sPath .. "client/cl_effects.lua")
    
    include(sPath .. "server/sv_interactions.lua")
end

-- ============================================
-- MESSAGE DE CHARGEMENT
-- ============================================

print("=============================================")
print("[SCTA] SunsetEasy Call To Action v" .. SCTA.Version .. " chargé!")
print("[SCTA] Système d'incitation boutique")
print("=============================================")

