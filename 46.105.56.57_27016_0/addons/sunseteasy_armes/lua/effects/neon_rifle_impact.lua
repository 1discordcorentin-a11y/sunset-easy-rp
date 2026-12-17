-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/neon_rifle_impact.lua
-- Neon Rifle Impact Effect - ULTRA OPTIMIZED
-- Minimal visual feedback only

function EFFECT:Init(data)
    self.Position = data:GetOrigin()
    self.Normal = data:GetNormal()
    self.DieTime = CurTime() + 0.05
    
    -- Single tiny spark only
    local emitter = ParticleEmitter(self.Position)
    if emitter then
        local spark = emitter:Add("effects/spark", self.Position)
        if spark then
            spark:SetVelocity(self.Normal * 50 + VectorRand() * 20)
            spark:SetDieTime(0.1)
            spark:SetStartAlpha(200)
            spark:SetEndAlpha(0)
            spark:SetStartSize(2)
            spark:SetEndSize(0)
            spark:SetGravity(Vector(0, 0, -200))
            spark:SetColor(100, 200, 255)
        end
        emitter:Finish()
    end
    
    -- NO particle effect attachment (was causing issues)
    -- NO dynamic light
end

function EFFECT:Think()
    return CurTime() < self.DieTime
end

function EFFECT:Render()
end

