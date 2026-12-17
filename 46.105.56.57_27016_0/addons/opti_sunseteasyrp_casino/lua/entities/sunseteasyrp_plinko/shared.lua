-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_plinko/shared.lua
--[[
    SunsetEasyRP Casino - Plinko
    Shared Entity File
]]--

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Casino Plinko"
ENT.Author = "SunsetEasyRP"
ENT.Category = "SunsetEasyRP Casino"
ENT.Spawnable = true
ENT.AdminOnly = true

-- États du jeu
PLINKO_STATE_IDLE = 0
PLINKO_STATE_DROPPING = 1

-- Multiplicateurs pour 16 rangées (style Stake Medium)
-- Ces valeurs sont utilisées par défaut si la config n'est pas chargée
PLINKO_MULTIPLIERS = {
    41, 22, 5, 3, 2, 1.5, 1, 0.5, 0.3, 0.5, 1, 1.5, 2, 3, 5, 22, 41
}

-- Couleurs des multiplicateurs (du rouge au jaune au centre)
PLINKO_MULT_COLORS = {
    Color(220, 40, 60),    -- 110x rouge vif
    Color(230, 60, 70),    -- 41x rouge
    Color(240, 80, 50),    -- 10x rouge-orange
    Color(250, 110, 40),   -- 5x orange
    Color(255, 140, 30),   -- 3x orange clair
    Color(255, 170, 30),   -- 1.5x jaune-orange
    Color(255, 200, 40),   -- 1x jaune
    Color(255, 220, 50),   -- 0.5x jaune clair
    Color(255, 230, 60),   -- 0.3x jaune très clair (centre)
    Color(255, 220, 50),   -- 0.5x
    Color(255, 200, 40),   -- 1x
    Color(255, 170, 30),   -- 1.5x
    Color(255, 140, 30),   -- 3x
    Color(250, 110, 40),   -- 5x
    Color(240, 80, 50),    -- 10x
    Color(230, 60, 70),    -- 41x
    Color(220, 40, 60),    -- 110x
}

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "GameState")
end

-- Fonction pour obtenir le multiplicateur à un index
function GetPlinkoMultiplier(index)
    -- Utilise la config si disponible
    if SunsetCasino and SunsetCasino.Config and SunsetCasino.Config.PlinkoMultipliers then
        return SunsetCasino.Config.PlinkoMultipliers[index] or 0.3
    end
    -- Sinon utilise les valeurs par défaut
    return PLINKO_MULTIPLIERS[index] or 0.3
end

-- Fonction pour obtenir la couleur du multiplicateur
function GetPlinkoMultColor(index)
    return PLINKO_MULT_COLORS[index] or Color(255, 230, 60)
end

