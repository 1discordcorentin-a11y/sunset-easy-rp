-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_sons.lua
--[[
    SunsetEasyRP - Saisons
    Client : ambiance sonore

    - Corbeaux (HL2) de temps en temps, depuis un arbre proche, si on est dehors.
    Plus aucun son de vent (boucle et rafales retirees : trop presentes a la longue).
    Volume reglable par le joueur (saisons_sons, 0 a 1).
]]--

local C = SunsetSaisons.Config
local SN = C.Sons

local fProchainCorbeau = 0
local tProches = {}

local function VolumeJoueur()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1) * SN.Volume
end

timer.Create("SunsetSaisons:Sons", 1, 0, function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local t = CurTime()
    if fProchainCorbeau == 0 then
        fProchainCorbeau = t + math.Rand(SN.CorbeauDelai[1], SN.CorbeauDelai[2])
        return
    end
    local fJoueur = VolumeJoueur()
    if not SunsetSaisons.bAutomne or fJoueur <= 0 or t < fProchainCorbeau or not SunsetSaisons:Dehors() then return end
    local _, n = SunsetSaisons:ArbresProches(EyePos(), 1400, tProches)
    if n == 0 then return end
    fProchainCorbeau = t + math.Rand(SN.CorbeauDelai[1], SN.CorbeauDelai[2])
    local tA = SunsetSaisons:Arbres()[tProches[math.random(n)]]
    local tT = tA and SunsetSaisons:TypeArbre(tA.type)
    if tT then
        sound.Play(SN.Corbeaux[math.random(#SN.Corbeaux)], tA.pos + Vector(0, 0, tT.houppier[2] * 0.85),
            80, math.random(92, 106), 0.45 * fJoueur / SN.Volume)
    end
end)

