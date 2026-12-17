-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/weapons/smedicmod_defrib/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Défribillateur"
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

    if not SMedicMod.Config.MedicTeams[team.GetName(self.Owner:Team())] then return end
    --if self.Owner.bIsSaving then return end

    local tTrace = self.Owner:GetEyeTrace()
    local eEntity = tTrace.Entity

    if not IsValid(eEntity) then return end

    if eEntity.bIsRagdoll then 
        self:RespawnRagdoll(eEntity)
    elseif eEntity:GetClass() == "smedicmod_bed" then

        if IsValid(eEntity.eRagdoll) then
            local pOwner = eEntity.eRagdoll:GetRagdollOwner()
            self:RespawnRagdoll(pOwner)
        end

    elseif eEntity:GetClass() == "smedicmod_hosbed" then

        if IsValid(eEntity.eRagdoll) then
            local pOwner = eEntity.eRagdoll:GetRagdollOwner()
            self:RespawnRagdoll(pOwner)
        end

    end

    self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )

end

function SWEP:RespawnRagdoll(eEntity)

    if not eEntity:IsPlayer() and not IsValid(eEntity:GetRagdollOwner()) then return end
    local pOwner = (eEntity:IsPlayer() and eEntity or eEntity:GetRagdollOwner())

    if eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > 300 ^ 2 then return end

    timer.Simple(0.7, function()

        if not IsValid(self) or not IsValid(self.Owner) or not IsValid(pOwner) then return end

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.Send(self.Owner)

        pOwner:SetNWBool("SMedicMod:CantRespawn", true)
        self.Owner.bIsSaving = true

    end)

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
