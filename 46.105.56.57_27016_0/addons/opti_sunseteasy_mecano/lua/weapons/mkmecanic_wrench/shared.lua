-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/weapons/mkmecanic_wrench/shared.lua
AddCSLuaFile("shared.lua")

SWEP.Category 		= "MKMecanic"
SWEP.PrintName		= "Clé de réparation"
SWEP.Author			= "freemmaann & JoeyyFrench"
SWEP.Instructions	= "Visez un véhicule et cliquez pour le réparer directement."

SWEP.ViewModel		= "models/weapons/v_wrench.mdl"
SWEP.WorldModel		= "models/weapons/w_wrench.mdl"
SWEP.ViewModelFOV	= 50
SWEP.HoldType 		= "normal"

SWEP.Spawnable		= true
SWEP.AdminSpawnable	= true
SWEP.Slot 			= 2
SWEP.UseHands 		= true
SWEP.iCooldown 		= 0

SWEP.DrawAmmo		= false

SWEP.Primary = {
	ClipSize = -1,
	DefaultClip = -1,
	Automatic = true,
	Ammo = "none"
}

SWEP.Secondary = {
	ClipSize = -1,
	DefaultClip = -1,
	Automatic = false,
	Ammo = "none"
}

-- Répare directement le véhicule visé (système SVMod).
function SWEP:PrimaryAttack()

	if not SERVER then return end
	if not IsFirstTimePredicted() then return end

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 1

	local pMecanic = self.Owner
	if not IsValid(pMecanic) then return end

	-- Réservé aux jobs mécano
	if not MKMecanic.Config.MechanicsJobs[team.GetName(pMecanic:Team())] then
		return DarkRP.notify(pMecanic, 1, 5, "Vous n'avez pas les permissions de faire cette action")
	end

	local eEntity = pMecanic:GetEyeTrace().Entity
	if not IsValid(eEntity) or not (SVMOD and SVMOD:IsVehicle(eEntity)) then return end

	if eEntity:GetPos():DistToSqr(pMecanic:GetPos()) > MKMecanic.Config.DistanceRepair then
		return DarkRP.notify(pMecanic, 1, 5, "Vous êtes trop loin du véhicule que vous voulez réparer")
	end

	if IsValid(eEntity:GetDriver()) then
		return DarkRP.notify(pMecanic, 1, 5, "Le véhicule est occupé")
	end

	-- Réparation directe
	if MKMecanic:RepairVehicle(pMecanic, eEntity) then
		DarkRP.notify(pMecanic, 0, 5, "Le véhicule a été réparé")
	end

	return false

end

SWEP.SecondaryAttack = SWEP.PrimaryAttack

