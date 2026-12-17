-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_crash/shared.lua
--[[
    SunsetEasyRP Casino - Crash Game
    Entity Shared File
]]--

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Crash Game Panel"
ENT.Author = "SunsetEasyRP"
ENT.Category = "SunsetEasyRP Casino"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.RenderGroup = RENDERGROUP_BOTH

-- Etats du jeu
CRASH_STATE_WAITING = 0
CRASH_STATE_PLAYING = 1
CRASH_STATE_CRASHED = 2

function ENT:SetupDataTables()
    -- Etat actuel du jeu
    self:NetworkVar("Int", 0, "GameState")
    -- Multiplicateur actuel (x100 pour précision)
    self:NetworkVar("Int", 1, "CurrentMultiplier")
    -- NOTE: le point de crash N'EST PLUS networké (anti-triche). Il est stocké
    -- côté serveur uniquement (self.CrashPoint). Sans ça, un client pouvait lire
    -- le multiplicateur de crash à l'avance et retirer juste avant = gain garanti.
    -- Temps restant avant prochain round
    self:NetworkVar("Float", 0, "NextRoundTime")
    -- Temps de début du round
    self:NetworkVar("Float", 1, "RoundStartTime")
end

