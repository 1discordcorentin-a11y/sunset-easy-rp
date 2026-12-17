-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/shared/sh_meta.lua
local PLAYER = FindMetaTable("Player")

-- Get the bleeding of a player
function PLAYER:IsBleeding()
    return self:GetNWBool("SMedicMod:IsBleeding", false)
end

-- Get the poisoned of a player
function PLAYER:IsPoisoned()
    return self:GetNWBool("SMedicMod:IsPoisoned", false)
end

-- Get the death time remaining of a player
function PLAYER:GetDeathTime()
    return self:GetNWInt("SMedicMod:DeathTime", 0)
end

-- Get the current position of the ragdoll
function PLAYER:GetCurrentRagdoll()
    return self:GetNWEntity("SMedicMod:Ragdoll", nil)
end

-- Get the current position of the ragdoll
function PLAYER:GetRagdollPos()
    return self:GetNWVector("SMedicMod:RagdollPos", nil)
end

-- Get if the player cant be revived
function PLAYER:IsCantBeRevived()
    return self:GetNWBool("SMedicMod:CantRespawn", false)
end

-- Get the wait time of a player
function PLAYER:GetWaitTime()
    return self:GetNWInt("SMedicMod:WaitTime", 0)
end

-- Get if the player want to respawn at the hospital
function PLAYER:WantRespawnAtHospital()
    return self:GetNWBool("SMedicMod:HospitalRespawn", false)
end

-- Get the damage of a player during the poisonned
function PLAYER:GetDamageMedic()

    if not IsValid(self) then return end
    local iDamage = 0

    if self:IsPoisoned() then
        iDamage = iDamage + SMedicMod.Config.DamagePerSecsDuringPoisoned * 4
    end
   
    return iDamage or 0
   
end

local ENTITY = FindMetaTable("Entity")

-- Get the player that owns this ragdoll
function ENTITY:GetRagdollOwner()
    return self:GetNWEntity("SMedicMod:Owner", nil)
end

-- Get the reanition time remaining of a player
function ENTITY:GetReanimationTime()
    return self:GetNWInt("SMedicMod:ReanimationTime", 0)
end
