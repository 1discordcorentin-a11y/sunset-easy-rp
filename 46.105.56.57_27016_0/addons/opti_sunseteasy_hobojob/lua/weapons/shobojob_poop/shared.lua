-- oink.industries
-- lua source: addons/opti_sunseteasy_hobojob/lua/weapons/shobojob_poop/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Lance caca"
SWEP.Category = "SunsetEasy - Hobo Job"
SWEP.Author = "JoeyyFrench"
SWEP.Instructions = ""
SWEP.UseHands = false
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.ViewModel = Model("models/weapons/v_bugbait.mdl")
SWEP.WorldModel = Model("models/weapons/w_bugbait.mdl")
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
    
	if self.iCooldownAttack > CurTime() then return end
	self.iCooldownAttack = CurTime() + SHoboJob.Config.PoopCooldown

	if CLIENT then 
	
		self:SendWeaponAnim(ACT_VM_THROW)
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		timer.Simple(0.5, function()
			if IsValid(self) then
				self:SendWeaponAnim(ACT_VM_DRAW)
			end
		end)

	end
	
	if SERVER then

		self:SendWeaponAnim(ACT_VM_THROW)
		self.Owner:SetAnimation(PLAYER_ATTACK1)

		local ePoopEntity = ents.Create("shobojob_poopent")
		if (not IsValid(ePoopEntity)) then return end
		ePoopEntity:SetPos(self.Owner:EyePos() + (self.Owner:GetAimVector() * 25))
		ePoopEntity:SetAngles(self.Owner:EyeAngles())
		ePoopEntity:SetOwner(self.Owner)
		ePoopEntity:Spawn()

		local ePhysicsEntity = ePoopEntity:GetPhysicsObject()
	
		if (not IsValid(ePhysicsEntity)) then
			ePoopEntity:Remove()
	
			return
		end
	
		local velocity = self.Owner:GetAimVector()
		velocity = velocity * ePhysicsEntity:GetMass() * 2000
		velocity = velocity + (VectorRand() * 10) -- a random element
		ePhysicsEntity:ApplyForceCenter(velocity)
	
		cleanup.Add(self.Owner, "poop", ePoopEntity)
	
	
		timer.Simple(0.5, function()
			if IsValid(self) then
				self:SendWeaponAnim(ACT_VM_DRAW)
			end
		end)

	end
    
end

function SWEP:Initialize()
	self:SetHoldType("grenade")
end
function SWEP:Deploy()
end
function SWEP:Holster()
	return true
end
