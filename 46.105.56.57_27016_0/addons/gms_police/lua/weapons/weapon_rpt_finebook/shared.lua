-- oink.industries
-- lua source: addons/gms_police/lua/weapons/weapon_rpt_finebook/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

AddCSLuaFile()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

SWEP.PrintName = "Carnet d'amendes"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

SWEP.Slot = 3
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.Category = "Realistic Police"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

SWEP.ViewModel = Model( "models/realistic_police/finebook/c_notebook.mdl" )
SWEP.WorldModel = Model("models/realistic_police/finebook/w_notebook.mdl")
SWEP.ViewModelFOV = 75
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

SWEP.HitDistance = 125

function SWEP:Deploy()
	local Owner = self:GetOwner()

	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextPrimaryFire( CurTime() + self:SequenceDuration() )
	-- Play the idle animation next the primary attack
	timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
		if IsValid(self) && IsValid(Owner) then 		
			if Owner:GetActiveWeapon() == self then
				self:SendWeaponAnim( ACT_VM_IDLE )
			end 
		end 
	end ) 
end 

function SWEP:PrimaryAttack()
	local Owner = self:GetOwner()

	Owner.AntiSpam = Owner.AntiSpam or CurTime()
	if Owner.AntiSpam > CurTime() then return end 
	Owner.AntiSpam = CurTime() + 1 

	if SERVER then 
		Owner.WeaponRPT["Fine"] = Owner:GetEyeTrace().Entity
		if IsValid(Owner.WeaponRPT["Fine"]) then 

			-- Check if the entity is a vehicle or a player 
			if Owner.WeaponRPT["Fine"]:IsPlayer() or Owner.WeaponRPT["Fine"]:IsVehicle() then 

				-- Check if the Police Man is near the entity 
				if Owner:GetPos():DistToSqr(Owner.WeaponRPT["Fine"]:GetPos()) < 140^2 then 

					-- Check if the player can add a fine 
					local bCanFine, iRankNeeded = Realistic_Police.CanAddFine(Owner)
					if not bCanFine then
						if iRankNeeded then
							Realistic_Police.SendNotify(Owner, "Le carnet d'amendes se débloque au grade Sous-Brigadier de Police.")
						else
							Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("noGoodJob"))
						end
						return
					end

					-- Check if the Player can have a fine 
					if Owner.WeaponRPT["Fine"]:IsPlayer() then 
						if Realistic_Police.JobCantHaveFine[team.GetName(Owner.WeaponRPT["Fine"]:Team())] then 
							Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("userCantReceiveFine"))
							return 
						end 
					end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

					-- Check if this type of vehicle can have a fine 
					if Owner.WeaponRPT["Fine"]:IsVehicle() then 
						if Realistic_Police.VehicleCantHaveFine[Owner.WeaponRPT["Fine"]:GetVehicleClass()] then 
							Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("vehicleCantHaveFine"))
							return 
						end 
					end

					-- Send information about the type of the entity if it's a player or a vehicle 	
					local RPTCheck = nil 
					if Owner.WeaponRPT["Fine"]:IsPlayer() then 
						Owner.WeaponRPT["Fine"]:Freeze(true)
						RPTCheck = false 
					else 
						RPTCheck = true 
					end 

					-- Remove the Unfreeze timer of the player 
					if timer.Exists("rpt_stungun_unfreeze"..Owner.WeaponRPT["Fine"]:EntIndex()) then 
						timer.Remove("rpt_stungun_unfreeze"..Owner.WeaponRPT["Fine"]:EntIndex()) 
					end 

					net.Start("RealisticPolice:Open") 
						net.WriteString("OpenFiningMenu")
						net.WriteBool(RPTCheck)
					net.Send(Owner)
				end 
			end 
		end 
	end 
end 

function SWEP:SecondaryAttack() end 

