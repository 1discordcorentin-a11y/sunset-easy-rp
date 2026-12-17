-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/tfa_effect_mad_penetration_trace/init.lua
-- TFA Penetration Trace Effect - ULTRA OPTIMIZED
-- Minimal beam only

EFFECT.Mat = Material("effects/spark")

function EFFECT:Init(data)
    self.StartPos = data:GetStart()
    self.EndPos = data:GetOrigin()
    self.Entity:SetRenderBoundsWS(self.StartPos, self.EndPos)
    
    self.TracerTime = 0.1
    self.DieTime = CurTime() + self.TracerTime
end

function EFFECT:Think()
    return CurTime() < self.DieTime
end

function EFFECT:Render()
    local fDelta = (self.DieTime - CurTime()) / self.TracerTime
    if fDelta <= 0 then return end
    
    fDelta = math.Clamp(fDelta, 0, 1)
    render.SetMaterial(self.Mat)
    render.DrawBeam(self.StartPos, self.EndPos, 2 * fDelta, 1, 0, Color(255, 255, 255, 150 * fDelta))
end

