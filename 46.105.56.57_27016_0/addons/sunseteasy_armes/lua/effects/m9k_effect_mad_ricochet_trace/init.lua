-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/m9k_effect_mad_ricochet_trace/init.lua
-- M9K Ricochet Trace Effect - ULTRA OPTIMIZED
-- Minimal beam only, no particles, no dynamic light

EFFECT.Mat = Material("effects/spark")

function EFFECT:Init(data)
    self.StartPos = data:GetStart()
    self.EndPos = data:GetOrigin()
    self.Entity:SetRenderBoundsWS(self.StartPos, self.EndPos)
    
    self.TracerTime = 0.15
    self.DieTime = CurTime() + self.TracerTime
    
    -- NO particles
    -- NO dynamic light
end

function EFFECT:Think()
    return CurTime() < self.DieTime
end

function EFFECT:Render()
    local fDelta = (self.DieTime - CurTime()) / self.TracerTime
    if fDelta <= 0 then return end
    
    fDelta = math.Clamp(fDelta, 0, 1)
    render.SetMaterial(self.Mat)
    render.DrawBeam(self.StartPos, self.EndPos, 2 * fDelta, 0.5, 0.5, Color(255, 200, 100, 200 * fDelta))
end

