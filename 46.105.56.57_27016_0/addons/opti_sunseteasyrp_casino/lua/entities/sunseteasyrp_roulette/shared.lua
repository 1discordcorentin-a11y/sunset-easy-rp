-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_roulette/shared.lua
--[[
    SunsetEasyRP Casino - Roulette
    Entity Shared File
]]--

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Roulette Casino"
ENT.Author = "SunsetEasyRP"
ENT.Category = "SunsetEasyRP Casino"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.RenderGroup = RENDERGROUP_BOTH

-- Etats du jeu
ROULETTE_STATE_BETTING = 0    -- Phase de paris
ROULETTE_STATE_SPINNING = 1   -- Roue qui tourne
ROULETTE_STATE_RESULT = 2     -- Affichage du résultat

-- Numéros rouges de la roulette européenne
ROULETTE_RED_NUMBERS = {1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36}

-- Fonction pour savoir si un numéro est rouge
function IsRouletteRed(num)
    for _, v in ipairs(ROULETTE_RED_NUMBERS) do
        if v == num then return true end
    end
    return false
end

-- Fonction pour obtenir la couleur d'un numéro
function GetRouletteColor(num)
    if num == 0 then
        return "green"
    elseif IsRouletteRed(num) then
        return "red"
    else
        return "black"
    end
end

-- Types de paris
ROULETTE_BET_NUMBER = 1      -- Numéro direct (x35)
ROULETTE_BET_RED = 2         -- Rouge (x2)
ROULETTE_BET_BLACK = 3       -- Noir (x2)
ROULETTE_BET_ODD = 4         -- Impair (x2)
ROULETTE_BET_EVEN = 5        -- Pair (x2)
ROULETTE_BET_LOW = 6         -- 1-18 (x2)
ROULETTE_BET_HIGH = 7        -- 19-36 (x2)
ROULETTE_BET_FIRST12 = 8     -- 1-12 (x3)
ROULETTE_BET_SECOND12 = 9    -- 13-24 (x3)
ROULETTE_BET_THIRD12 = 10    -- 25-36 (x3)
ROULETTE_BET_COL1 = 11       -- Colonne 1 (x3)
ROULETTE_BET_COL2 = 12       -- Colonne 2 (x3)
ROULETTE_BET_COL3 = 13       -- Colonne 3 (x3)

-- Multiplicateurs des paris
ROULETTE_PAYOUTS = {
    [ROULETTE_BET_NUMBER] = 35,
    [ROULETTE_BET_RED] = 2,
    [ROULETTE_BET_BLACK] = 2,
    [ROULETTE_BET_ODD] = 2,
    [ROULETTE_BET_EVEN] = 2,
    [ROULETTE_BET_LOW] = 2,
    [ROULETTE_BET_HIGH] = 2,
    [ROULETTE_BET_FIRST12] = 3,
    [ROULETTE_BET_SECOND12] = 3,
    [ROULETTE_BET_THIRD12] = 3,
    [ROULETTE_BET_COL1] = 3,
    [ROULETTE_BET_COL2] = 3,
    [ROULETTE_BET_COL3] = 3,
}

function ENT:SetupDataTables()
    -- Etat actuel du jeu
    self:NetworkVar("Int", 0, "GameState")
    -- Numéro gagnant
    self:NetworkVar("Int", 1, "WinningNumber")
    -- Temps restant avant spin / fin
    self:NetworkVar("Float", 0, "StateEndTime")
    -- Angle actuel de la roue (pour animation)
    self:NetworkVar("Float", 1, "WheelAngle")
end

