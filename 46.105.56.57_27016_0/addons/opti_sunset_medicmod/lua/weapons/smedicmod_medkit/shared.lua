-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/weapons/smedicmod_medkit/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Medic Kit"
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

SWEP.ViewModel 				= "models/medicmod/firstaidkit/v_firstaidkit.mdl"
SWEP.WorldModel 			= "models/medicmod/firstaidkit/w_firstaidkit.mdl"	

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

-- Healing a player you're looking at
function SWEP:PrimaryAttack()
    
	if CLIENT then return end
	if not IsValid(self.Owner) then return end

	if not SMedicMod.Config.MedicTeams[team.GetName(self.Owner:Team())] then
		DarkRP.notify(self.Owner, 1, 5, "Vous devez être un EMS afin d'utiliser cet objet.")
		return
	end

	local tTrace = self.Owner:GetEyeTrace()
	local eEntity = tTrace.Entity

	if not IsValid(eEntity) or not eEntity:IsPlayer() then
		DarkRP.notify(self.Owner, 1, 5, "Vous devez regarder un joueur pour le soigner.")
		return
	end

	if eEntity:Health() >= eEntity:GetMaxHealth() then
		DarkRP.notify(self.Owner, 1, 5, "Ce joueur est déjà en pleine santé.")
		return
	end

	eEntity:SetHealth(eEntity:Health() + 5)

end

function SWEP:Initialize()
	self:SetHoldType("normal")
end
function SWEP:Deploy()
	return true
end
function SWEP:Holster()
	return true
end
