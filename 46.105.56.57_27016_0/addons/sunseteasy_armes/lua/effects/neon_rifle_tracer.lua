-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/neon_rifle_tracer.lua
-- Neon Rifle Tracer - ULTRA OPTIMIZED

function EFFECT:Init(data)
    self.WeaponEnt = data:GetEntity()
    if not IsValid(self.WeaponEnt) then return end
    
    self.Attachment = data:GetAttachment()
    self.Position = self:GetTracerShootPos(data:GetStart(), self.WeaponEnt, self.Attachment)
    self.EndPos = data:GetOrigin()
    
    -- Get viewmodel if needed
    if IsValid(self.WeaponEnt.Owner) then
        if self.WeaponEnt.Owner == LocalPlayer() and not self.WeaponEnt.Owner:ShouldDrawLocalPlayer() then
            self.WeaponEnt = self.WeaponEnt.Owner:GetViewModel()
        end
    end
    
    local pcf = CreateParticleSystem(self.WeaponEnt, "neon_rifle_tracer", PATTACH_POINT, self.Attachment)
    if IsValid(pcf) then
        pcf:SetControlPoint(0, self.Position)
        pcf:SetControlPoint(1, self.EndPos)
        pcf:StartEmission()
        
        -- Quick cleanup (was 3s, now 1s)
        timer.Simple(1, function()
            if IsValid(pcf) then
                pcf:StopEmissionAndDestroyImmediately()
            end
        end)
    end
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

