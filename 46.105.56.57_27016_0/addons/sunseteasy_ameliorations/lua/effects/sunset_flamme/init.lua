-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/effects/sunset_flamme/init.lua
--[[
    Caisses mystère : flamme colorée au bout du canon.
    Mise à la place de la flamme TFA de l'arme (crochet TFA_GetStat « MuzzleFlashEffect ») quand le
    tireur porte une couleur de flamme. Même dessin que les flammes TFA (tfa/muzzleflash_base.lua),
    avec leurs sprites blancs teintés, et la taille de la flamme d'origine de l'arme.
]]--

include("tfa/muzzleflash_base.lua")

EFFECT.ColorSprites = true

local baseInit = EFFECT.Init
local TAILLES = { "Life", "XFlashSize", "FlashSize", "SmokeSize", "SparkSize", "HeatSize" }
local cacheTailles = {}

-- Tailles de la flamme d'origine (pistolet, fusil, fusil à pompe...)
local function Tailles(nom)
    if not isstring(nom) or nom == "" then return nil end
    local t = cacheTailles[nom]
    if t ~= nil then return t or nil end

    t = false
    if effects and isfunction(effects.Create) then
        local ok, def = pcall(effects.Create, nom)
        if ok and istable(def) then
            t = {}
            for _, k in ipairs(TAILLES) do
                if isnumber(def[k]) then t[k] = def[k] end
            end
        end
    end
    cacheTailles[nom] = t
    return t or nil
end

local function Confettis(pos, dir, taille)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for _ = 1, 14 do
        local p = emitter:Add("particles/balloon_bit", pos)
        if p then
            local c = HSVToColor(math.random(0, 359), 0.85, 1)
            p:SetVelocity((dir * math.Rand(90, 170) + VectorRand() * 45) * taille)
            p:SetDieTime(math.Rand(0.6, 1.1))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(0.6, 1.2))
            p:SetEndSize(0.4)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-8, 8))
            p:SetGravity(Vector(0, 0, -220))
            p:SetAirResistance(60)
            p:SetColor(c.r, c.g, c.b)
        end
    end

    emitter:Finish()
end

function EFFECT:Init(data)
    local wep = data:GetEntity()
    local A = SunsetAmelio

    if IsValid(wep) then
        -- chez les autres joueurs, seul le serveur a noté la flamme d'origine : on prend celle de l'arme
        local orig = wep.SA_FlammeOrigine
        if not isstring(orig) or orig == "sunset_flamme" then orig = wep.MuzzleFlashEffect end
        local t = Tailles(orig)
        if t then for k, v in pairs(t) do self[k] = v end end
    end

    local ow = IsValid(wep) and wep:GetOwner()
    local id = (IsValid(ow) and ow.GetNW2String) and ow:GetNW2String(A and A.NW_FLAMME or "SA_Fl", "") or ""
    local def = A and A.CouleurParId and A.CouleurParId[id]

    if def then
        self.Color = A.CouleurEffet(def, math.random(0, 359))
    end

    baseInit(self, data)

    if def and def.effet == "confettis" and self.vOffset and self.Forward then
        Confettis(self.vOffset, self.Forward, self.FlashSize or 1)
    end
end

