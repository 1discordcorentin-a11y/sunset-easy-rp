-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/weapons/smedicmod_syrpoison/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Seringue - Poison"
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

SWEP.ViewModel 				= "models/medicmod/syringe/v_syringe.mdl"
SWEP.WorldModel 			= "models/medicmod/syringe/w_syringe.mdl"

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

-- Save a player from poison
function SWEP:PrimaryAttack()
    
	if CLIENT then return end
	if not IsValid(self.Owner) then return end

    local tTrace = self.Owner:GetEyeTrace()
    local eEntity = tTrace.Entity

    if not IsValid(eEntity) or eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > 200 ^ 2 then return end

    self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    self.Owner:SetAnimation( PLAYER_ATTACK1 )

    timer.Simple(1, function()
        if IsValid(eEntity) and eEntity:IsPlayer() and not eEntity:IsPoisoned() then eEntity:SetPoisoned(true) end
        if IsValid(self) and IsValid(self.Owner) then self.Owner:StripWeapon(self:GetClass()) end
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
