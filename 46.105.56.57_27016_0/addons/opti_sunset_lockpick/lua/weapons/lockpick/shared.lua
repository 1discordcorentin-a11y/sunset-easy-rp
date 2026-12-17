-- oink.industries
-- lua source: addons/opti_sunset_lockpick/lua/weapons/lockpick/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Crochet"
SWEP.Category = "Sunset"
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
SWEP.IsDarkRPLockpick = true

SWEP.ViewModel = "models/weapons/Custom/v_lockpick.mdl" 
SWEP.WorldModel = "models/weapons/Custom/w_lockpick.mdl"	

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

SWEP.Sound = Sound("physics/wood/wood_box_impact_hard3.wav")
SWEP.iCooldown = 0
SWEP.iCooldownSound = 0

-- Start to lockpick a door
function SWEP:PrimaryAttack()
    
	if CLIENT then return end
	if not IsValid(self.Owner) then return end

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 1

	local tTrace = self.Owner:GetEyeTrace()
	local eEntity = tTrace.Entity

	if not IsValid(eEntity) then return end
	--if not IsValid(eEntity) or not SLP.Config.EntitiesLockpicked[eEntity:GetClass()] then return end
    
	if not IsValid(eEntity) or eEntity.DarkRPCanLockpick == false then return end
    local canLockpick = hook.Call("canLockpick", nil, self.Owner, eEntity, tTrace)

	if canLockpick == false then return end
	if canLockpick ~= true and (
			tTrace.HitPos:DistToSqr(self.Owner:GetShootPos()) > 10000 or
			(not GAMEMODE.Config.canforcedooropen and eEntity:getKeysNonOwnable()) or
			(not eEntity:isDoor() and not eEntity:IsVehicle() and not string.find(string.lower(eEntity:GetClass()), "vehicle"))
		) then
		return
	end

	if eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > SLP.Config.DistanceHack then return end
	-- local bReturn, sReason = hook.Run("SLockpick:CanLockpick", self.Owner, eEntity)

	-- if not bReturn then if #sReason > 0 then DarkRP.notify(self.Owner, 1, 5, sReason) end return end

    -- Autoriser le lockpick sur n'importe quel joueur menotté (RHC, GMS, etc.)
if eEntity:IsPlayer() then
    local cuffed = false

    -- RHC (compat d'origine)
    cuffed = cuffed or eEntity:GetNWBool("rhc_cuffed", false)

    -- Méthode IsCuffed() si dispo
    if not cuffed and eEntity.IsCuffed then
        local ok,res = pcall(function() return eEntity:IsCuffed() end)
        if ok and res then cuffed = true end
    end

    -- Flags NWBool/NWInt courants (GMS/MKPolice/…)
    cuffed = cuffed or eEntity:GetNWBool("weapon_rpt_cuffed", false)
    cuffed = cuffed or eEntity:GetNWBool("GMSPolice_Cuffed", false)
    cuffed = cuffed or eEntity:GetNWBool("handcuffed", false)
    cuffed = cuffed or eEntity:GetNWBool("Cuffed", false)
    if eEntity.GetNWInt and eEntity:GetNWInt("weapon_rpt_cuffed", 0) == 1 then cuffed = true end

    if not cuffed then return end
end


	-- [ANTI-EXPLOIT] On ne pose l'état qu'ici, une fois TOUTES les vérifs passées.
	-- On mémorise la cible et l'heure de départ pour les revalider côté serveur à la fin.
	self.Owner.bIsLockpicking = true
	self.Owner.SLP_Target = eEntity
	self.Owner.SLP_StartTime = CurTime()

	net.Start("SLP:ActionsLockpick")
		net.WriteUInt(1, 8)
		net.WriteEntity(eEntity)
	net.Send(self.Owner)

	hook.Run("SLockpick:Start", self.Owner, eEntity)

end

-- Start the Sound
function SWEP:Think()

	if not IsValid(self.Owner) then return end
	if not self.Owner.bIsLockpicking then return end
	if self.iCooldownSound > CurTime() then return end
	
	self.iCooldownSound = CurTime() + 1

	local tSounds = {1,3,4}
    self.Owner:EmitSound("weapons/357/357_reload" .. tostring(tSounds[math.Round(util.SharedRandom("DarkRP_LockpickSnd" .. CurTime(), 1, #tSounds))]) .. ".wav", 50, 100)

end

-- Start to lockpick a door
function SWEP:SecondaryAttack()
	return self:PrimaryAttack()
end

function SWEP:Initialize()
	self:SetHoldType("pistol")
end
function SWEP:Deploy()
	return true
end
function SWEP:Holster()
	return true
end
