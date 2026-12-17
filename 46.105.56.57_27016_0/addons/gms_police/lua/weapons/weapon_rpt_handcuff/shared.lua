-- oink.industries
-- lua source: addons/gms_police/lua/weapons/weapon_rpt_handcuff/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/


AddCSLuaFile()

SWEP.PrintName = "Menotte de Police"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""

SWEP.Slot = 3
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.Category = "Realistic Police"

SWEP.ViewModel = Model("models/realistic_police/handcuffs/c_handcuffs.mdl")
SWEP.WorldModel = Model("models/realistic_police/handcuffs/w_handcuffs.mdl")
SWEP.ViewModelFOV = 80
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

SWEP.HitDistance = 125

function SWEP:PrimaryAttack()
	local Owner = self:GetOwner()
	if not IsValid(Owner) then return end

	local ply = Owner:GetEyeTrace().Entity
	if not IsValid(ply) then return end

	Owner.AntiSpam = Owner.AntiSpam or CurTime()
	if Owner.AntiSpam > CurTime() then return end 
	Owner.AntiSpam = CurTime() + 1 

	if DarkRP and ply:IsPlayer() then
        if ply.isArrested && ply:isArrested() then return end
    end

	-- Check if the Police Man Can Cuff the player
	if not Realistic_Police.CanCuff[team.GetName(Owner:Team())] then 
		if SERVER then 
			Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("noGoodJobToArrestuser")) 
		end
		return 
	end 

	-- Check if the player can be cuff or not 
	if IsValid(ply) && ply:IsPlayer() then 
		if Realistic_Police.CantBeCuff[team.GetName(ply:Team())] then 
			if SERVER then 
				Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("cantArrestPlayer")) 
			end 
			return
		end 
	else 
		return 
	end 

	if Owner:GetPos():DistToSqr(ply:GetPos()) > 20000 then return end 

	if SERVER then 
	
		if ply.WeaponRPT["Cuff"] == nil or not ply.WeaponRPT["Cuff"] then 
			
			-- Freeze the Player and The police man
			ply:Freeze(true)
			Owner:Freeze(true)
			ply.WeaponRPT["processCuff"] = true

			-- Remove the Unfreeze timer of the player 
			if timer.Exists("rpt_stungun_unfreeze"..ply:EntIndex()) then 
				timer.Remove("rpt_stungun_unfreeze"..ply:EntIndex()) 
			end 

			timer.Simple(self:SequenceDuration(), function()
				if IsValid(ply) && IsValid(Owner) then 
					Realistic_Police.Cuff(ply, Owner)

					if IsValid(ply)	then ply:Freeze(false) end 
					if IsValid(Owner) then Owner:Freeze(false) end 
				end 
			end) 

			-- Send the Weapon Animation and the weapon sound 
			self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
			self:SetNextPrimaryFire( CurTime() + 4 )

			-- Play the idle animation next the primary attack
			timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
				if IsValid(self) && IsValid(Owner) then 		
					if Owner:GetActiveWeapon() == self then
						self:SendWeaponAnim( ACT_VM_IDLE )
					end 
				end 
			end ) 

		elseif ply.WeaponRPT["Cuff"] then 
			
			-- Freeze the Player and The police man
			ply:Freeze(true)
			Owner:Freeze(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

			-- Remove the Unfreeze timer of the player 
			if timer.Exists("rpt_stungun_unfreeze"..ply:EntIndex()) then 
				timer.Remove("rpt_stungun_unfreeze"..ply:EntIndex()) 
			end 

			timer.Simple(self:SequenceDuration(), function()
				if IsValid(ply) && IsValid(Owner) then 
					Realistic_Police.UnCuff(ply, Owner)

					if IsValid(ply)	then ply:Freeze(false) end 
					if IsValid(Owner) then Owner:Freeze(false) end 
				end 
			end ) 

			-- Send the Weapon Animation and the weapon sound 
			self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
			self:SetNextSecondaryFire( CurTime() + 4 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			-- Play the idle animation next the primary attack
			timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
				if IsValid(self) && IsValid(Owner) then 		
					if Owner:GetActiveWeapon() == self then
						self:SendWeaponAnim( ACT_VM_IDLE )
					end 
				end 
			end ) 
		end 
	end 

	self.Weapon:EmitSound("rpthandcuffleftclick.mp3") 
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function SWEP:SecondaryAttack() 
	local Owner = self:GetOwner()
	local ply = Owner:GetEyeTrace().Entity 

	Owner.AntiSpam = Owner.AntiSpam or CurTime()
	if Owner.AntiSpam > CurTime() then return end 
	Owner.AntiSpam = CurTime() + 1 

	if SERVER then
		-- Check if the Player is Near the Police Man 
		if IsValid(ply) && IsValid(Owner) && not ply:IsVehicle() then 

			if istable(ply.WeaponRPT) then 
				if ply.WeaponRPT["Cuff"] then 
					Realistic_Police.Drag(ply, Owner)
				end 
			end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807

		elseif ply:IsVehicle() then 
			if IsValid(Owner.WeaponRPT["Drag"]) then 
				Owner.WeaponRPT["Drag"].WeaponRPT["EnterExit"] = false
				if SVMOD && SVMOD:GetAddonState() then
					for i, seat in ipairs(ply.SV_Data.Seats) do
						if not seat.Entity and i ~= 1 then
							
							local seat = ply:SV_CreateSeat(i)
							Owner.WeaponRPT["Drag"]:EnterVehicle(seat)
						end
					end
				elseif VC then
					Owner.WeaponRPT["Drag"]:EnterVehicle(Realistic_Police.PlaceVehicle(Owner, ply))
				else
					local tr = util.TraceLine( {
						start = Owner:EyePos(),
						endpos = Owner:EyePos() + Owner:EyeAngles():Forward() * 100,
					})

					for k, v in pairs(ents.FindInSphere(tr.HitPos, 75)) do
						if not IsValid(v) or not v:IsVehicle() then continue end
						
						Owner.WeaponRPT["Drag"]:EnterVehicle(v)
					end
				end
				Owner.WeaponRPT["Drag"].WeaponRPT["EnterExit"] = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
				
				-- Reset Drag Player 
				Owner.WeaponRPT["Drag"].WeaponRPT["DragedBy"] = nil 
				Owner.WeaponRPT["Drag"] = nil 
			else 
				if SVMOD && SVMOD:GetAddonState() then
					local playerInVehicle = ply:SV_GetAllPlayers()

					if istable(playerInVehicle) then 
						for k,v in pairs(playerInVehicle) do 
							if v.WeaponRPT["Cuff"] then 
								v.WeaponRPT["EnterExit"] = false 
								v:ExitVehicle()
								v.WeaponRPT["EnterExit"] = true 
							end 
						end  
					end 
				elseif VC then
					local playerInVehicle = ply:VC_getPlayers()

					if istable(playerInVehicle) then 
						for k,v in pairs(playerInVehicle) do 
							if v.WeaponRPT["Cuff"] then 
								v.WeaponRPT["EnterExit"] = false 
								v:ExitVehicle()
								v.WeaponRPT["EnterExit"] = true
							end 
						end  
					end
				else
					local tr = util.TraceLine( {
						start = Owner:EyePos(),
						endpos = Owner:EyePos() + Owner:EyeAngles():Forward() * 100,
					})

					for k, v in pairs(ents.FindInSphere(tr.HitPos, 75)) do
						if not IsValid(v) or not v:IsPlayer() then continue end
						if v.WeaponRPT["Cuff"] then 
							v.WeaponRPT["EnterExit"] = false 
							v:ExitVehicle()
							v.WeaponRPT["EnterExit"] = true
						end  
					end
				end
			end 
		end 
	end 
end 

function SWEP:Reload()
	local Owner = self:GetOwner()
	local ply = Owner:GetEyeTrace().Entity

	Owner.AntiSpam = Owner.AntiSpam or CurTime()
	if Owner.AntiSpam > CurTime() then return end 
	Owner.AntiSpam = CurTime() + 1 

	if SERVER then 
		if IsValid(ply) && ply:IsPlayer() && ply.WeaponRPT && ply.WeaponRPT["Cuff"] then 
			-- Open the inspect menu for confiscate weapons 
			net.Start("RealisticPolice:HandCuff")
				net.WriteString("Inspect")
				net.WriteEntity(ply)
			net.Send(Owner)
		end 
	end 
end 

function SWEP:Deploy()
	local Owner = self:GetOwner()
	self:SendWeaponAnim( ACT_VM_DRAW )
	self.Weapon:EmitSound("rpthandcuffdeploy.mp3")
	-- Play the idle animation next the primary attack
	timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
		if IsValid(self) && IsValid(Owner) then 		
			if Owner:GetActiveWeapon() == self then
				self:SendWeaponAnim( ACT_VM_IDLE )
			end 
		end 
	end ) 
end 

