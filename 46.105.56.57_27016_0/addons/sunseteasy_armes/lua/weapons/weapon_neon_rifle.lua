-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/weapon_neon_rifle.lua
AddCSLuaFile()

-- NEON RIFLE - OPTIMIZED FOR 100 PLAYERS
-- Changes: Removed expensive draw_func with 25+ rectangles per frame
-- Now uses simple cached text display instead of multiple surface.DrawRect calls

SWEP.Base				= "tfa_gun_base"
SWEP.Category				= "Other"
SWEP.Manufacturer = "Scarlet-I Laboratories"
SWEP.Author				= "Cbast / mtbNTB / Hedron / DesignatedKitty 03-052"
SWEP.Contact				= ""
SWEP.Purpose				= "Using advanced plasma rivet technology with 3 fire modes, The AR3-S² offers improved target elimination in the vacuum of xen space."
SWEP.Instructions				= "Hold the reload button for helpfull advice."
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.DrawCrosshair			= true
SWEP.DrawCrosshairIS = false
SWEP.PrintName				= "Plasma-Rifle"
SWEP.Type = "Overwatch Standard Issue Plasma Rifle"
SWEP.Slot				= 2
SWEP.SlotPos				= 4
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.Weight				= 30
SWEP.IronSightTime = 0.3

SWEP.Primary.Sound = Sound("NEON_RIVET_FIRE")
SWEP.LowAmmoSound = Sound("NEON_RIVET_LOW")
SWEP.LastAmmoSound = Sound("NEON_RIVET_LAST")
SWEP.LowAmmoSoundThreshold = 0.75

SWEP.Primary.Damage = 29
SWEP.Primary.Force = 1
SWEP.Primary.Knockback = 0
SWEP.Primary.HullSize = 0.5
SWEP.Primary.NumShots = 1
SWEP.Primary.Automatic = true
SWEP.Primary.RPM = 800
SWEP.Primary.RPM_Burst = 800
SWEP.Primary.BurstDelay = 0.25

SWEP.SelectiveFire		= true
SWEP.DisableBurstFire	= false
SWEP.OnlyBurstFire		= true
SWEP.DefaultFireMode 	= "Auto"
SWEP.FireModes = { "5burst", "Auto" }
SWEP.FiresUnderwater = true

SWEP.Secondary.ClipSize			= -1
SWEP.Secondary.DefaultClip			= 0
SWEP.Secondary.Automatic			= true
SWEP.Secondary.RPM = 35
SWEP.Secondary.Velocity = 3000
SWEP.Secondary.Recoil = 10

SWEP.IronInSound = Sound("NEON_RIVET_ADS_IN")
SWEP.IronOutSound = Sound("NEON_RIVET_ADS_OUT")

SWEP.CanBeSilenced = false
SWEP.Silenced = false

SWEP.Primary.ClipSize = 40
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 3
SWEP.Primary.Ammo = "ar2"
SWEP.Primary.AmmoConsumption = 1
SWEP.DisableChambering = true

SWEP.Primary.KickUp = 0.33
SWEP.Primary.KickDown = 0.3
SWEP.Primary.KickHorizontal = 0.175
SWEP.Primary.StaticRecoilFactor = 0.5

SWEP.IronRecoilMultiplier = 0.6
SWEP.CrouchAccuracyMultiplier = 0.5

SWEP.Primary.Spread = .02
SWEP.Primary.IronAccuracy = .01
SWEP.Primary.SpreadMultiplierMax = 1  -- DISABLED for performance
SWEP.Primary.SpreadIncrement = 0      -- DISABLED for performance
SWEP.Primary.SpreadRecovery = 0       -- DISABLED for performance

SWEP.MaxPenetrationCounter = 0  -- DISABLED for performance
SWEP.Penetration = false
SWEP.PenetrationPower = 0
SWEP.Ricochet = false           -- DISABLED for performance
SWEP.RicochetChance = 0
SWEP.CanJam = false             -- DISABLED for performance
SWEP.JamChance = 0

SWEP.MoveSpeed = 1
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed * 0.8

SWEP.ViewModel			= "models/weapons/neon/c_plaz_rifle.mdl"
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.UseHands = true

SWEP.VMPos = Vector(1.32, -2.211, 1.12)
SWEP.VMAng = Vector(1.406, 1.406, 0)

SWEP.SequenceLengthOverride = {
	[ACT_VM_FIREMODE] = 0.99,
	[ACT_VM_RELOAD] = 0.99,
	[ACT_VM_RELOAD_EMPTY] = 0.99,
}

SWEP.EventTable = {
	[ACT_VM_FIDGET] = {
		{time = 0, type = "sound", value = Sound("NEON_RIVET_INSPECT_VO")},
		{time = 35 / 30, type = "sound", value = Sound("NEON_RIVET_MOVEMENT")},
	},
	[ACT_VM_DRAW] = {
		{time = 0, type = "sound", value = Sound("NEON_RIVET_MOVEMENT")},
		{time = 0.1, type = "sound", value = Sound("NEON_RIVET_DEPLOY")},
	},	
	[ACT_VM_DRAW_DEPLOYED] = {
		{time = 0, type = "sound", value = Sound("NEON_RIVET_MOVEMENT")},
		{time = 0.1, type = "sound", value = Sound("NEON_RIVET_DEPLOY")},
		{time = 0, type = "sound", value = Sound("NEON_RIVET_INTRO_VO")},
	},
	[ACT_VM_HOLSTER] = {
		{time = 0, type = "sound", value = Sound("NEON_RIVET_MOVEMENT")}
	},
	[ACT_VM_RELOAD] = {
		{time = 2 / 30, type = "sound", value = Sound("NEON_RIVET_BACK")},
		{time = 17 / 30, type = "sound", value = Sound("NEON_RIVET_FORWARD")},
	},
	[ACT_VM_RELOAD_EMPTY] = {
		{time = 2 / 30, type = "sound", value = Sound("NEON_RIVET_BACK_EMPTY")},
		{time = 17 / 30, type = "sound", value = Sound("NEON_RIVET_FORWARD")},
	},
	[ACT_VM_FIREMODE] = {
		{time = 0, type = "sound", value = Sound("NEON_RIVET_FIREMODE_VO")},
		{time = 2 / 30, type = "sound", value = Sound("NEON_RIVET_FIREMODE1")},
		{time = 17 / 30, type = "sound", value = Sound("NEON_RIVET_FIREMODE2")},
	}
}

SWEP.CrouchPos = Vector(-1, -2.211, -1)
SWEP.CrouchAng = Vector(0, 0, -18.292)

SWEP.VMPos_Additive = false
SWEP.CenteredPos = nil
SWEP.CenteredAng = nil
SWEP.Bodygroups_V = nil

SWEP.WorldModel			= "models/weapons/neon/w_plaz_rifle.mdl"
SWEP.Bodygroups_W = nil
SWEP.HoldType = "ar2"

SWEP.Offset = {
	Pos = { Up = 7, Right = 1.2, Forward = -9.2 },
	Ang = { Up = 0, Right = -15, Forward = 180 },
	Scale = 1.5
}

SWEP.ThirdPersonReloadDisable = true
SWEP.IronSightsSensitivity = 0.75
SWEP.BoltAction = false
SWEP.Scoped = false
SWEP.ScopeOverlayThreshold = 0.875
SWEP.BoltTimerOffset = 0.25
SWEP.ScopeScale = 0.5
SWEP.ReticleScale = 0.7

SWEP.Secondary.UseACOG = false
SWEP.Secondary.UseMilDot = false
SWEP.Secondary.UseSVD = false
SWEP.Secondary.UseParabolic = false
SWEP.Secondary.UseElcan = false
SWEP.Secondary.UseGreenDuplex = false
if surface then
	SWEP.Secondary.ScopeTable = nil
end

SWEP.Shotgun = false

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-10, 0, 0)

SWEP.data = {}
SWEP.data.ironsights = 1
SWEP.Secondary.IronFOV = 50

SWEP.SightsPos = Vector(-5.83, -2, 1.289)
SWEP.SightsAng = Vector(0, 0, 0)

SWEP.InspectPos = Vector(5, -8, 1)
SWEP.InspectAng = Vector(15.366, 21.507, 10.622)

SWEP.AllowViewAttachment = true
SWEP.BlowbackEnabled = false
SWEP.BlowbackVector = Vector(0,-0.5,0)
SWEP.BlowbackCurrentRoot = 0
SWEP.BlowbackCurrent = 0
SWEP.BlowbackBoneMods = nil
SWEP.Blowback_Only_Iron = true
SWEP.Blowback_PistolMode = false
SWEP.Blowback_Shell_Enabled = false
SWEP.Blowback_Shell_Effect = "ShellEject"
SWEP.DoProceduralReload = false
SWEP.ProceduralReloadTime = 1
SWEP.IronSightHoldTypeOverride = ""
SWEP.SprintHoldTypeOverride = ""

SWEP.ProceduralHoslterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3
SWEP.ProceduralHolsterPos = Vector(3, 0, -5)
SWEP.ProceduralHolsterAng = Vector(-40, -30, 10)

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_HYBRID
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH
SWEP.Idle_Blend = 0.25
SWEP.Idle_Smooth = 0.05

SWEP.SprintAnimation = {
	["in"] = { ["type"] = TFA.Enum.ANIMATION_SEQ, ["value"] = "idletolow", ["is_idle"] = false },
	["loop"] = { ["type"] = TFA.Enum.ANIMATION_SEQ, ["value"] = "ACT_VM_SPRINT", ["is_idle"] = false },
	["out"] = { ["type"] = TFA.Enum.ANIMATION_SEQ, ["value"] = "lowtoidle", ["is_idle"] = false }
}

SWEP.MuzzleAttachment			= "muzzle"
SWEP.ShellAttachment			= "shell"
SWEP.MuzzleFlashEnabled = true
SWEP.MuzzleAttachmentRaw = nil
SWEP.AutoDetectMuzzleAttachment = false
SWEP.MuzzleFlashEffect = "neon_rifle_muzzleflash"
SWEP.MuzzleFlashEffect2 = "neon_rifle_altfire_muzzleflash"
SWEP.FlashlightAttachment = 1
SWEP.SmokeParticle = ""  -- DISABLED for performance
SWEP.EjectionSmokeEnabled = false
SWEP.LuaShellEject = false
SWEP.LuaShellEjectDelay = 0
SWEP.LuaShellEffect = "ShellEject"
SWEP.LuaShellModel = "nil"
SWEP.LuaShellScale = 0.4

SWEP.TracerName = "neon_rifle_tracer"
SWEP.ImpactDecal = "neon_rifle_decal"
SWEP.TracerCount = 5  -- Reduced for performance (1 in 5 shots)

-- PERFORMANCE: Damage type that doesn't open doors
SWEP.DamageType = DMG_BULLET
SWEP.Primary.DamageType = DMG_BULLET

-- OPTIMIZED: Impact effect with throttling
-- Limits to max 10 impacts per second to prevent particle spam
local lastImpactTime = 0
local IMPACT_COOLDOWN = 0.1  -- 100ms between impacts

function SWEP:ImpactEffectFunc(pos, normal, mattype)
	if CLIENT then
		local now = CurTime()
		if now - lastImpactTime < IMPACT_COOLDOWN then return end
		lastImpactTime = now
		
		local fx = EffectData()
		fx:SetOrigin(pos)
		fx:SetNormal(normal)
		util.Effect("neon_rifle_impact", fx)
	end
end

SWEP.RTMaterialOverride = nil
SWEP.RTOpaque = false
SWEP.RTCode = nil
SWEP.Akimbo = false
SWEP.AnimCycle = 0

SWEP.Attachments = {
	[1] = {atts = {"neon_rifle_ammo_counter"}, order = 1},
}

-- Helper function to safely get weapon values
-- OPTIMIZED: Check method existence instead of pcall
local function SafeGetClip(wep)
	if not IsValid(wep) then return 0 end
	if not wep.Clip1 then return 0 end
	return wep:Clip1() or 0
end

local function SafeGetAmmo(wep)
	if not IsValid(wep) then return 0 end
	if not wep.Ammo1 then return 0 end
	return wep:Ammo1() or 0
end

-- =====================================================
-- PERFORMANCE: Create font ONCE at file load
-- =====================================================
if CLIENT then
	surface.CreateFont("PlazrifleAmmoFont", {
		font = "Sci Fied 2002",
		size = 150,
		weight = 100,
		antialias = true,
	})
end

-- =====================================================
-- PERFORMANCE: Cache system for draw_funcs
-- Only update display when values change
-- =====================================================
local displayCache = {
	clip = -1,
	ammo = -1,
	lastUpdate = 0,
	updateInterval = 0.05,  -- Update max 20 times/sec
	clipStr = "00",
	clipColor = Color(200, 255, 255),
	ammoRatio = 1,
	ammoColor = Color(200, 255, 255),
}

-- Cached references (updated once per frame max)
local cachedPly = nil
local cachedWep = nil
local lastCacheUpdate = 0

local function UpdateDisplayCache()
	local now = CurTime()
	if now - lastCacheUpdate < 0.016 then return end  -- Max 60fps
	lastCacheUpdate = now
	
	cachedPly = LocalPlayer()
	if not IsValid(cachedPly) then return end
	cachedWep = cachedPly:GetActiveWeapon()
	if not IsValid(cachedWep) then return end
	
	-- Only update values at interval
	if now - displayCache.lastUpdate < displayCache.updateInterval then return end
	displayCache.lastUpdate = now
	
	-- Update clip display
	local newClip = SafeGetClip(cachedWep)
	if newClip ~= displayCache.clip then
		displayCache.clip = newClip
		displayCache.clipStr = string.format("%02d", newClip)
		
		if newClip < 10 then
			displayCache.clipColor = Color(255, 0, 0)
		elseif newClip < 26 then
			displayCache.clipColor = Color(255, 255, 0)
		else
			displayCache.clipColor = Color(200, 255, 255)
		end
	end
	
	-- Update ammo display
	local newAmmo = SafeGetAmmo(cachedWep)
	if newAmmo ~= displayCache.ammo then
		displayCache.ammo = newAmmo
		local ratio = math.Clamp(newAmmo / 300, 0, 1)
		displayCache.ammoRatio = ratio
		
		if ratio < 0.25 then
			displayCache.ammoColor = Color(255, 0, 0)
		elseif ratio < 0.5 then
			displayCache.ammoColor = Color(255, 150, 0)
		elseif ratio < 0.75 then
			displayCache.ammoColor = Color(255, 255, 0)
		else
			displayCache.ammoColor = Color(200, 255, 255)
		end
	end
end

SWEP.VElements = {
	["display_fins1"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Vent", rel = "", pos = Vector(0.518, 3.635, -0.519), angle = Angle(-90, 90, 0), size = Vector(3, 3, 3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display2", skin = 0, bodygroup = {} },
	["display_fins2"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Vent", rel = "", pos = Vector(0.518, 3.635, 3.635), angle = Angle(-90, 90, 0), size = Vector(3, 3, 3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display2", skin = 0, bodygroup = {} },
	["display_fins3"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Vent", rel = "", pos = Vector(0.518, 3.635, 1.557), angle = Angle(-90, 90, 0), size = Vector(3, 3, 3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display2", skin = 0, bodygroup = {} },
	["display1"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Base", rel = "", pos = Vector(0.699, -1.601, 7.699), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display1", skin = 0, bodygroup = {} },
	["gun"] = { type = "Model", model = "models/weapons/neon/plaz_rifle.mdl", bone = "Base", rel = "", pos = Vector(0, 8.399, -8.832), angle = Angle(90, 90, 0), size = Vector(1.5, -1.5, -1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["display2_L"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Bolt1", rel = "", pos = Vector(0.7, -0.3, -5.5), angle = Angle(0, 0, -90), size = Vector(1, 0.75, 2.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display4", skin = 0, bodygroup = {} },
	["display2_R"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Bolt1", rel = "", pos = Vector(-0.5, -0.6, -5.5), angle = Angle(0, 0, -90), size = Vector(1, 0.75, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "rg_neon/holo_display3", skin = 0, bodygroup = {} },
	
	-- OPTIMIZED: Simple ammo counter using cache
	["ammo"] = { type = "Quad", bone = "Base", rel = "", pos = Vector(0, -1.8, 6), angle = Angle(180, 0, -48), size = 0.004, active = true, 
		draw_func = function()
			UpdateDisplayCache()
			draw.SimpleText(displayCache.clipStr, "PlazrifleAmmoFont", 0, -70, displayCache.clipColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	},
	
	-- OPTIMIZED: Simple reserve ammo bar using cache
	["reserve_ammo"] = { type = "Quad", bone = "Base", rel = "", pos = Vector(0.579, -0.51, 6.25), angle = Angle(-90, 0, 0), size = 0.0035, active = true,
		draw_func = function()
			surface.SetDrawColor(displayCache.ammoColor)
			local barWidth = 1200 * displayCache.ammoRatio
			surface.DrawRect(-600, -50, barWidth, 150)
		end
	},
	
	-- Reload prompt using cache
	["reload_prompt"] = { type = "Quad", bone = "Base", rel = "", pos = Vector(0.582, -0.47, 6), angle = Angle(-90, 0, 0), size = 0.0045, active = true,
		draw_func = function()
			if displayCache.clip <= 0 then
				draw.SimpleText("REFILL TANK", "PlazrifleAmmoFont", 0, -70, Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end
		end
	},
}

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_L_UpperArm"] = { scale = Vector(1, 1, 1), pos = Vector(-0.926, 0.555, 6.111), angle = Angle(0, 0, 0) }
}

SWEP.AttachmentDependencies = {}
SWEP.AttachmentExclusions = {}
SWEP.MuzzleAttachmentSilenced = muzzle
SWEP.LaserSightModAttachment = 1
SWEP.LaserSightModAttachmentWorld = 4
SWEP.LaserDotISMovement = true

SWEP.RTAttachment_2XRDS = 7
SWEP.ScopeOverlayTransforms_2XRDS = { 0, -0.455 }
SWEP.ScopeDistanceRange_2XRDS = 8
SWEP.ScopeDistanceMin_2XRDS = 6

SWEP.RTAttachment_C79 = 7
SWEP.ScopeOverlayTransforms_C79 = { 0, -0.453 }
SWEP.ScopeDistanceRange_C79 = 8
SWEP.ScopeDistanceMin_C79 = 7

SWEP.RTAttachment_PO4X = 7
SWEP.ScopeOverlayTransforms_PO4X = { -0.01, -0.324 }
SWEP.ScopeDistanceRange_PO4X = 9
SWEP.ScopeDistanceMin_PO4X = 7

DEFINE_BASECLASS(SWEP.Base)

function SWEP:ChooseChargeAnim(ifp)
	if not self:OwnerIsValid() then return end

	local tanim = ACT_VM_THROW
	local success = true

	self:SendWeaponAnim(ACT_VM_THROW)
	self:EmitSound("NEON_RIVET_CHARGE")

	if game.SinglePlayer() then
		self:CallOnClient("AnimForce", tanim)
	end

	self.lastact = tanim
	return success, tanim
end

-- SUNSET 10/12/2026 : recharge en 2,5 s (normale et chargeur vide), comme toutes les armes de son type.
-- Recharge de base (animations par activite) : SequenceTimeOverride cale l'animation ET la duree
-- sur 2,5 s ; les balles arrivent au meme moment de l'animation qu'avant.
SWEP.SequenceTimeOverride = SWEP.SequenceTimeOverride or {}
SWEP.SequenceTimeOverride[ACT_VM_RELOAD] = 2.5
SWEP.SequenceTimeOverride[ACT_VM_RELOAD_EMPTY] = 2.5
-- 0,99 s etait plus court que l'animation (1,60 s) : sans ce retrait elle serait jouee au ralenti
SWEP.SequenceLengthOverride[ACT_VM_RELOAD] = nil
SWEP.SequenceLengthOverride[ACT_VM_RELOAD_EMPTY] = nil

