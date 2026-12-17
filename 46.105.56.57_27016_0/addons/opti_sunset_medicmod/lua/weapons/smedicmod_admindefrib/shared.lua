-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/weapons/smedicmod_admindefrib/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Défribillateur - Admin"
SWEP.Category = "Sunset - MedicMod"
SWEP.Author = "JoeyyFrench"
SWEP.Instructions = ""
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.WorldModel = ""
SWEP.ViewModel = ""
SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.ViewModelFlip = false
SWEP.ViewModelFOV = 65

SWEP.ViewModel 				= "models/medicmod/defib/v_defib.mdl"
SWEP.WorldModel 			= "models/medicmod/defib/w_defib.mdl"

SWEP.HoldType = "normal"
SWEP.UseHands = true

SWEP.Primary.Damage = 0
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.iCooldown = 0

-- Revive a player you're looking at
function SWEP:PrimaryAttack()
    
	if CLIENT then return end
	if not IsValid(self.Owner) then return end

    if self.iCooldown > CurTime() then return end
    self.iCooldown = CurTime() + 2

    local tTrace = self.Owner:GetEyeTrace()
    local eEntity = tTrace.Entity

    if not SMedicMod.Config.AdminRanks[self.Owner:GetUserGroup()] then return end
    if not IsValid(eEntity) then return end

    if eEntity:GetClass() == "prop_ragdoll" then 

        if not IsValid(eEntity:GetRagdollOwner()) then return end

        if eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > 300 ^ 2 then return end
        self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    
        timer.Simple(0.7, function()
            if not IsValid(eEntity) or not IsValid(eEntity:GetRagdollOwner()) then return end
            SMedicMod:RevivePlayer(eEntity:GetRagdollOwner(), true)
        end)

    -- elseif eEntity:IsPlayer() then

    --     if eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > 300 ^ 2 then return end
    --     self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    
    --     timer.Simple(0.7, function()
    --         SMedicMod:SavePlayerInfos(eEntity)
    --         SMedicMod:RevivePlayer(eEntity, true)
    --     end)

    end

end

function SWEP:Deploy()
    return true
 end

 function SWEP:Initialize()
     self:SetHoldType("")
 end
 
 function SWEP:Holster()
     return true
 end
