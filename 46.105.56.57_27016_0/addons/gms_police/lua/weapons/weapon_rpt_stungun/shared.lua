-- oink.industries
-- lua source: addons/gms_police/lua/weapons/weapon_rpt_stungun/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

AddCSLuaFile()

SWEP.PrintName = "Tazer"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""

SWEP.Slot = 3
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.Category = "Realistic Police"

SWEP.ViewModel = Model("models/realistic_police/taser/c_taser.mdl")
SWEP.WorldModel = Model("models/realistic_police/taser/w_taser.mdl")
SWEP.ViewModelFOV = 60
SWEP.UseHands = true

SWEP.Base = "weapon_base"

local ShootSound = Sound("Weapon_Pistol.Single")
SWEP.Primary.Damage = 1
SWEP.Primary.TakeAmmo = 1 
SWEP.Primary.ClipSize = 1 
SWEP.Primary.Ammo = "Pistol"

SWEP.Primary.DefaultClip = 1
SWEP.Primary.Spread = 0.1
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Recoil = .2
SWEP.Primary.Delay = 0.1
SWEP.Primary.Force = 100

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = true

SWEP.HitDistance = 125

function SWEP:Deploy()
	local Owner = self:GetOwner()
	self:SendWeaponAnim( ACT_VM_DRAW )
	-- Play the idle animation next the primary attack
	timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
		if IsValid(self) && IsValid(Owner) then 		
			if Owner:GetActiveWeapon() == self then
				self:SendWeaponAnim( ACT_VM_IDLE )
			end 
		end 
	end ) 
end 

function SWEP:Trace()
	local mins = Vector( -30, 0, 0 )
	local maxs = Vector( 30, 0, 0 )

	local startpos = self.Owner:GetPos() + self.Owner:GetForward() * 40 + self.Owner:GetUp() * 60
	local dir = self.Owner:GetAngles():Forward()
	local len = 500
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

	local tr = util.TraceHull( {
		start = startpos,
		endpos = startpos + dir * len,
		maxs = maxs,
		mins = mins,
		filter = self.Owner,
	})

	return tr
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function SWEP:PrimaryAttack()
	local Owner = self:GetOwner()
	if ( !self:CanPrimaryAttack() ) then return end
	
	local tr = self:Trace()
	local ply = tr.Entity

	self:SetNextPrimaryFire( CurTime() + self.Primary.Delay ) 
	if not IsValid(ply) then return end
	-- SUNSET 28/10/2026 : un prop, une porte ou un vehicule n'a pas d'arme en main :
	-- l'appel plantait (erreur Lua a chaque tir sur autre chose qu'un joueur ou PNJ,
	-- 44 joueurs touches) et le tir s'arretait la. Meme resultat, sans l'erreur.
	if not ply.GetActiveWeapon then return end

	local eActiveWeapon = ply:GetActiveWeapon()
	if not IsValid(eActiveWeapon) then return end

	if Realistic_Police.TazerWhitelist and Realistic_Police.TazerWhitelistWeapons[eActiveWeapon:GetClass()] then
		if SERVER then
			return DarkRP.notify(Owner, 1, 4, "Vous ne pouvez pas tazer un joueur qui a une arme en main !")
		end
	end

	local bullet = {} 
	bullet.Num = self.Primary.NumberofShots 
	bullet.Src = self.Owner:GetShootPos() 
	bullet.Dir = self.Owner:GetAimVector() 
	bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
	bullet.Tracer = 1
	bullet.Force = self.Primary.Force 
	bullet.Damage = self.Primary.Damage 
	bullet.AmmoType = self.Primary.Ammo 
	
	local rnda = self.Primary.Recoil * -1 
	local rndb = self.Primary.Recoil * math.random(-1, 1) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
	
	self:ShootEffects()

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

	local tracepos = util.TraceLine(util.GetPlayerTrace( self.Owner ))
	local effect = EffectData()
	effect:SetOrigin( tracepos.HitPos )
	effect:SetStart( self.Owner:GetShootPos() )
	effect:SetAttachment( 1 )
	effect:SetEntity( self )
	util.Effect( "ToolTracer", effect )
	
	-- Take a bullet of primary ammo 
	self.Weapon:EmitSound("rptstungunshot2.mp3")

	if IsValid(ply) && ply:IsPlayer() then 
		-- Check if the player is near the player 
		if Owner:GetPos():DistToSqr(ply:GetPos()) < 600^2 then
			if SERVER then 
				if not Realistic_Police.CantBeStun[team.GetName(ply:Team())] then 
					ply:EmitSound( "ambient/voices/m_scream1.wav" )
					Realistic_Police.Tazz(ply)	
					Realistic_Police.ResetBonePosition(Realistic_Police.ManipulateBoneCuffed, ply)
					Realistic_Police.ResetBonePosition(Realistic_Police.ManipulateBoneSurrender, ply)	
					ply:EmitSound("rptstungunmain.mp3")
					
					hook.Run("RealisticPolice:Tazz", ply, self:GetOwner() )
				end 
			end
		end 
	end 
	self:TakePrimaryAmmo(self.Primary.TakeAmmo) 
end 

function SWEP:Reload()
	local wep = self:GetOwner():GetActiveWeapon()
	if ( !IsValid( wep ) ) then return -1 end
	local ammo = self:GetOwner():GetAmmoCount( wep:GetPrimaryAmmoType() ) 

	if self:Clip1() == 0 && ammo != 0 then 
		self.Weapon:EmitSound("rptstungunreload.mp3")
		self.Weapon:DefaultReload( ACT_VM_RELOAD );
	end 
end

function SWEP:SecondaryAttack() end 

