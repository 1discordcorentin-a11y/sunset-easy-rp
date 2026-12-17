-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/tfa_rg_muzzle_rifle/init.lua
-- TFA Muzzle Rifle Effect - ULTRA OPTIMIZED for 100 players
-- REMOVED: Dynamic lights, smoke, multiple particles
-- KEPT: Single minimal muzzleflash

function EFFECT:Init(data)
    if not IsValid(data:GetEntity()) then return end
    if not IsValid(data:GetEntity():GetOwner()) then return end
    
    self.WeaponEnt = data:GetEntity()
    self.Attachment = data:GetAttachment()
    
    local owner = self.WeaponEnt:GetOwner()
    if not owner or not owner:GetVelocity() then return end
    
    self.Position = self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
    self.Forward = data:GetNormal()
    
    local emitter = ParticleEmitter(self.Position)
    if emitter then
        -- SINGLE muzzleflash particle only
        local muzzle = emitter:Add("effects/muzzleflash" .. math.random(1, 4), self.Position)
        if muzzle then
            muzzle:SetVelocity(self.Forward * 100)
            muzzle:SetDieTime(0.03)
            muzzle:SetStartAlpha(200)
            muzzle:SetEndAlpha(0)
            muzzle:SetStartSize(3)
            muzzle:SetEndSize(1)
            muzzle:SetRoll(math.Rand(0, 360))
            muzzle:SetColor(255, 255, 255)
        end
        emitter:Finish()
    end
    
    -- NO dynamic light
    -- NO smoke particles
    -- NO heatwave
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

