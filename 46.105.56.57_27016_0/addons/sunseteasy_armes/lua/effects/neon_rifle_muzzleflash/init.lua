-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/neon_rifle_muzzleflash/init.lua
-- Neon Rifle Muzzleflash - ULTRA OPTIMIZED
-- Simple particle attach only, no dynamic light

function EFFECT:Init(data)
    self.WeaponEnt = data:GetEntity()
    if not IsValid(self.WeaponEnt) then return end
    
    -- Just attach the particle effect, nothing else
    ParticleEffectAttach("neon_rifle_muzzleflash", PATTACH_POINT_FOLLOW, self.WeaponEnt, data:GetAttachment())
    
    -- NO DynamicLight
    -- NO complex calculations
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

