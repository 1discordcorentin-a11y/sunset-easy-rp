-- oink.industries
-- lua source: addons/opti_sunseteasy_hobojob/lua/weapons/shobojob_actionwep/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Rots & Pets"
SWEP.Category = "SunsetEasy - Hobo Job"
SWEP.Author = "JoeyyFrench"
SWEP.Instructions = ""
SWEP.UseHands = false
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.WorldModel = ""
SWEP.ViewModel = ""
SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.ViewModelFOV = 74

SWEP.Primary.Damage = 0
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.iCooldownAttack = 0
function SWEP:PrimaryAttack()
    
	if CLIENT then return end
	if not IsValid(self.Owner) then return end
    
	if self.iCooldownAttack > CurTime() then return end
	self.iCooldownAttack = CurTime() + SHoboJob.Config.FartCooldown

	local vecOwnerPos = self.Owner:GetPos()
	local tPlayers = {}
	for _, p in player.Iterator() do

		if p:GetPos():DistToSqr(vecOwnerPos) <= SHoboJob.Config.MaxDistanceSound then
			tPlayers[#tPlayers + 1] = p
		end

	end

	net.Start("SHoboJob:ActionsSWEP")
		net.WriteUInt(1, 4)
		net.WritePlayer(self.Owner)
	net.Send(tPlayers)

end

SWEP.iCooldownSecondaryAttack = 0
function SWEP:SecondaryAttack()
	
	if CLIENT then return end
	if not IsValid(self.Owner) then return end
	
	if self.iCooldownSecondaryAttack > CurTime() then return end
	self.iCooldownSecondaryAttack = CurTime() + SHoboJob.Config.RotCooldown

	local vecOwnerPos = self.Owner:GetPos()
	local tPlayers = {}
	for _, p in player.Iterator() do

		if p:GetPos():DistToSqr(vecOwnerPos) <= SHoboJob.Config.MaxDistanceSound then
			tPlayers[#tPlayers + 1] = p
		end

	end

	net.Start("SHoboJob:ActionsSWEP")
		net.WriteUInt(2, 4)
		net.WritePlayer(self.Owner)
	net.Send(tPlayers)

end

function SWEP:Initialize()
	self:SetHoldType("normal")
end
function SWEP:Deploy()

    if not SERVER then return end
    
    self.Owner:DrawViewModel(false)
	self.Owner:DrawWorldModel(false)

end
function SWEP:Holster()
	return true
end
