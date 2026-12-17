-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/weapon_squid_knife.lua
AddCSLuaFile()

SWEP.HoldType 						= "knife"

if CLIENT then
	SWEP.PrintName 					= "Squid Games Knife"
	
	SWEP.Icon 						= "j"
	
	killicon.AddFont("weapon_knife", "KillIcons", SWEP.Icon, Color(255, 80, 0))
end

SWEP.Base 							= "weapon_mgbase"

SWEP.Slot 							= 2
SWEP.UseHands						= true
SWEP.ViewModel  					= "models/squid_knife/v_squid_knife.mdl"
SWEP.WorldModel 					= "models/squid_knife/squid_knife.mdl"
SWEP.Spawnable						= true
SWEP.Category						= "Squid Game"

SWEP.Primary.Automatic				= true
SWEP.Primary.ClipSize				= -1
SWEP.Primary.DefaultClip			= -1
SWEP.Primary.Ammo					= "none"
SWEP.Primary.Delay					= 0.5
SWEP.Primary.MaxDistance			= 80
SWEP.Primary.Miss					= ACT_VM_PRIMARYATTACK
SWEP.Primary.Hit					= ACT_VM_PRIMARYATTACK
SWEP.Primary.Damage					= 25
SWEP.Primary.BackDamage				= 50
SWEP.Primary.SlashSound				= Sound("Weapon_Knife.Hit")
SWEP.Primary.MissSound				= Sound("Weapon_Knife.Slash")
SWEP.Primary.HitWallSound			= Sound("Weapon_Knife.HitWall")
SWEP.Primary.HoldType				= "knife"

SWEP.Secondary.Automatic			= true
SWEP.Secondary.Delay				= 1
SWEP.Secondary.MaxDistance			= 120
SWEP.Secondary.Miss					= ACT_VM_SECONDARYATTACK
SWEP.Secondary.Hit					= ACT_VM_SECONDARYATTACK
SWEP.Secondary.Damage				= 50
SWEP.Secondary.BackDamage			= 150
SWEP.Secondary.BackSound			= Sound("Weapon_Knife.Stab")
SWEP.Secondary.SlashSound			= Sound("Weapon_Knife.Hit")
SWEP.Secondary.MissSound			= Sound("Weapon_Knife.Slash")
SWEP.Secondary.HitWallSound			= Sound("Weapon_Knife.HitWall")
SWEP.Secondary.HoldType				= "melee"

SWEP.ViewModelFOV					= 80

function SWEP:Slash(tbl)	
	self.Weapon:SetNextPrimaryFire(CurTime() + tbl.Delay)
	self.Weapon:SetNextSecondaryFire(CurTime() + tbl.Delay)
	
	self.Owner:LagCompensation(true)
	
	local spos = self.Owner:GetShootPos()
	local sdest = spos + self.Owner:GetAimVector() * tbl.MaxDistance
	
	local tr = util.TraceLine({
		start = spos,
		endpos = sdest,
		filter = self.Owner,
		mask = MASK_SHOT_HULL
	})
	
	if tr.Fraction == 1 then
		tr = util.TraceHull{
			start = spos,
			endpos = sdest,
			mins = Vector(-10, -10, -10),
			maxs = Vector(10, 10, 10),
			mask = MASK_SHOT_HULL,
			filter = self.Owner
		}
	end
	
	if tbl.HoldType == "melee" then
		self:SetHoldType(tbl.HoldType)
		timer.Simple(0, function()
			if not IsValid(self) or not IsValid(self.Owner) then return end
			self.Owner:SetAnimation(PLAYER_ATTACK1)
		end)
		timer.Simple(0.2, function()
			if not IsValid(self) then return end
			self:SetHoldType("knife")
		end)
	else
		self.Owner:SetAnimation(PLAYER_ATTACK1)
	end
	
	self.LastHoldType = tbl.HoldType
	
	local ent = tr.Entity
	
	if !IsValid(ent) and !ent:IsWorld() then
		self.Weapon:SendWeaponAnim(tbl.Miss)
		
		if CLIENT then
			self:EmitSound(tbl.MissSound)
		end
		
		self.Owner:LagCompensation(false)
		
		return
	end
	
	local dif = math.AngleDifference(self.Owner:GetAngles().y, ent:GetAngles().y)
	local IsBack = (ent:IsPlayer() or ent:IsNPC()) and dif >= -45 and dif <= 45
	
	if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:GetClass() == "prop_ragdoll") then		
		self.Weapon:SendWeaponAnim(tbl.Hit)
		
		local edata = EffectData()
		
		edata:SetStart(spos)
		edata:SetOrigin(tr.HitPos)
		edata:SetNormal(tr.Normal)
		edata:SetEntity(ent)
		
		if SERVER then
			util.Effect("BloodImpact", edata)
			
			self.Owner:EmitSound(IsBack and tbl.BackSound or tbl.SlashSound)
		end
	else
		self.Weapon:SendWeaponAnim(tbl.Hit)
		
		if CLIENT then
			util.Decal("ManhackCut", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)
			
			self:EmitSound(tbl.HitWallSound)
		end
		
		if SERVER and IsValid(ent) then
			local phys = ent:GetPhysicsObject()
			
			if IsValid(phys) then
				local vel = self.Owner:GetAimVector()
				local ang = self.Owner:GetAngles()
				
				phys:SetVelocity((vel + ang:Up() * 0.2) * GetConVar("phys_pushscale"):GetInt() * 150 / phys:GetMass())
			end
		end
	end
	
	if SERVER and tr.Hit and tr.HitNonWorld then
		local dmg = DamageInfo()
		
		dmg:SetDamage(IsBack and tbl.BackDamage or tbl.Damage)
		dmg:SetAttacker(self.Owner)
		dmg:SetInflictor(self.Weapon or self)
		dmg:SetDamageForce(self.Owner:GetAimVector() * 5)
		dmg:SetDamagePosition(self.Owner:GetPos())
		dmg:SetDamageType(DMG_SLASH)
		
		ent:DispatchTraceAttack(dmg, spos + self.Owner:GetAimVector() * 3, sdest)
	end

   self.Owner:LagCompensation(false)
end

function SWEP:PrimaryAttack()
	self:Slash(self.Primary)
end

function SWEP:SecondaryAttack()
	self:Slash(self.Secondary)
end

function SWEP:Deploy()
	self:EmitSound("Weapon_Knife.Deploy")
	
	self.BaseClass.Deploy(self)
	self.Weapon:SendWeaponAnim(ACT_VM_DEPLOY)
end

function SWEP:Equip() end

function SWEP:Reload() end
