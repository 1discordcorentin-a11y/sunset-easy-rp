-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_eft_glock17_christmas.lua
SWEP.Base					= "tfa_gun_base"                 -- Weapon Base
SWEP.Category				= "MkProd"                 -- The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.PrintName				= "Glock 17 Noël"		                   -- Weapon name (Shown on HUD)
SWEP.Manufacturer 			= "Glock"                        -- Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Purpose				= ""
SWEP.Instructions			= ""              

SWEP.Author				    = "nightmatt"    
SWEP.Contact				= "https://steamcommunity.com/id/nightmattxd/" 

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true                             -- Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair			= true		                       -- Draw the crosshair?
SWEP.DrawCrosshairIS		= false                            -- Draw the crosshair in ironsights?

SWEP.Slot					= 1			                       -- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos				= 73			                   -- Position in the slot
SWEP.AutoSwitchTo			= true		                       -- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		                       -- Auto switch from if you pick up a better weapon
SWEP.Weight					= 30
SWEP.Ergonomics				= 10			                   -- This controls how "good" the weapon is for autopickup.
SWEP.Type                   = "Pistol"

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("TFA_EFT.GLOCK17.1") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound = Sound("TFA_EFT.GLOCK17.2") -- This is the sound of the weapon, when silenced.

SWEP.Primary.Damage                = 25                        -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled     = true                      -- true will handle damagetype in base
SWEP.Primary.DamageType            = nil                       -- See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.PenetrationMultiplier = 0.6                      -- Change the amount of something this gun can penetrate through
SWEP.Primary.Velocity              = 570                     -- m/s
SWEP.Primary.NumShots              = 1                         -- The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.

SWEP.Primary.Automatic             = false                      -- Automatic/Semi Auto
SWEP.Primary.RPM                   = 350                      -- This is in Rounds Per Minute / RPM

SWEP.Primary.Force                 = nil                       -- Force value, leave nil to autocalc
SWEP.Primary.Knockback             = nil                       -- Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize              = 0                         -- Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.IronSightTime = 0.25
SWEP.FiresUnderwater               = false

SWEP.SprintFOVOffset = 5

-- Miscelaneous Sounds

-- Selective Fire Stuff
SWEP.SelectiveFire                 = true                      -- Allow selecting your firemode?
SWEP.DisableBurstFire              = true                     -- Only auto/single?
SWEP.OnlyBurstFire                 = true                     -- No auto, only burst/single?
SWEP.FireModeName                  = nil                       -- Change to a text value to override it
SWEP.DefaultFireMode               = ""

-- Ammo Related
SWEP.Primary.ClipSize              = 17                        -- This is the size of a clip
SWEP.Primary.DefaultClip           = 180 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo                  = "pistol"                     -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption       = 1                         -- Ammo consumed per shot

-- Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.DisableChambering             = false                     -- Disable round-in-the-chamber

SWEP.Primary.KickUp = 1.2 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.9 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.4 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.7 -- Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.

-- Firing Cone Related
SWEP.Primary.Spread = .0175 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .01

SWEP.Primary.SpreadMultiplierMax = 4--How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 1.5 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 12 -- How much the spread recovers, per second. Example val: 3

-- Range Related
SWEP.Primary.Range               = -1 * (3280.84 * 16)        -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff        = 0.88                        -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.


-- Penetration Related
SWEP.MaxPenetrationCounter      = 3                            -- The maximum number of ricochets.  To prevent stack overflows.

-- Misc
SWEP.IronRecoilMultiplier       = 0.80                         -- Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier   = 0.65                         -- Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate

SWEP.RecoilDelay = 0.25

SWEP.CurrentSightState = 1
SWEP.CurrentZoomState = 1
 

-- Movespeed
SWEP.MoveSpeed                  = 0.95                         -- Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed        = 0.9                         -- Multiply the player's movespeed by this when sighting.

--[[EFFECTS]]--

-- Attachments
SWEP.MuzzleFlashEnabled         = true                         -- Enable muzzle flash
SWEP.MuzzleAttachmentRaw        = nil                          -- This will override whatever string you gave.  This is the raw attachment number.  This is overridden or created when a gun makes a muzzle event.
SWEP.MuzzleFlashEffect          = "tfa_muzzleflash_pistol"           

SWEP.MuzzleAttachment			= "muzzle" 		               -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "shell" 		               -- Should be "2" for CSS models or "shell" for hl2 models

SWEP.AutoDetectMuzzleAttachment = false                        -- For multi-barrel weapons, detect the proper attachment?
SWEP.SmokeParticle              = nil                          -- Smoke particle (ID within the PCF), defaults to something else based on holdtype; "" to disable
SWEP.EjectionSmokeEnabled       = false                        -- Disable automatic ejection smoke

-- Shell eject override
SWEP.LuaShellEject              = true                         -- Enable shell ejection through lua?
SWEP.LuaShellEjectDelay         = 0                            -- The delay to actually eject things
SWEP.LuaShellEffect             = "RifleShellEject"            -- The effect used for shell ejection; Defaults to that used for blowback
SWEP.LuaShellModel = "models/weapons/tfa_eft/shells/9x19/9x19.mdl" -- shell model

-- Tracer Stuff
SWEP.TracerName 		        = nil 	                       -- Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		        = 2 	                       -- 0 disables, otherwise, 1 in X chance

--[[VIEWMODEL]]--

SWEP.ViewModel	         = "models/weapons/v_glock2.mdl"
SWEP.VMPos               = Vector(0, 0, 0)                 -- The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng               = Vector(0, 0, 0)                -- The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
--SWEP.VMPos               = Vector(-2.35, 0, -1)                 -- The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
--SWEP.VMAng               = Vector(0, 0, -12.5)  
SWEP.VMPos_Additive      = false                               -- Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse

SWEP.ViewModelFOV	     = 75		                           -- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip	     = false		                       -- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands            = true                                -- Use gmod c_arms system.

SWEP.CenteredPos         = nil                                 -- The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng         = nil                                 -- The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V        = nil

--[[VIEWMODEL ANIMATION HANDLING]]--

SWEP.AllowViewAttachment      = true                            -- Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.

--[[ANIMATION]]--

SWEP.SequenceLengthOverride     = {}                           -- Changes both the status delay and the nextprimaryfire of a given animation
SWEP.SequenceRateOverrideScaled = {}                           -- Like above but scales animation length rather than being absolute

SWEP.ProceduralHoslterEnabled   = nil
SWEP.ProceduralHolsterTime      = 0.35

SWEP.ProceduralHolsterPos       = Vector(3, 0, -5)
SWEP.ProceduralHolsterAng       = Vector(-40, -30, 10)

--Safety position
SWEP.SafetyPos = Vector(2.522, -1.721, -3.036)
SWEP.SafetyAng = Vector(-14.344, 35.99, -33.807)
--SWEP.SafetyPos = Vector(0, -5, -5)
--SWEP.SafetyAng = Vector(45, 0, 0)
--SWEP.SafetyPos = Vector(0, 0, 3)
--SWEP.SafetyAng = Vector(-25, 0, 0)


SWEP.Sights_Mode   = TFA.Enum.LOCOMOTION_HYBRID              -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode   = TFA.Enum.LOCOMOTION_ANI                -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintBobMult = 0

SWEP.Idle_Mode     = TFA.Enum.IDLE_BOTH                        -- TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend    = 0.25                                      -- Start an idle this far early into the end of a transition
SWEP.Idle_Smooth   = 0.05                                     -- Start an idle this far early into the end of another animation

-- MDL Animations Below

SWEP.IronAnimation = {
    ["shoot"] = {
        ["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
        ["value"] = "ACT_VM_PRIMARYATTACK_1", --Number for act, String/Number for sequence
        ["value_empty"] =" ACT_VM_PRIMARYATTACK_EMPTY",
		["is_idle"] = true
    }
}

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,                     -- Sequence or act
		["value"] = "ACT_VM_SPRINT",                             -- Number for act, String/Number for sequence
	    ["value_empty"] = "ACT_VM_SPRINT_EMPTY",
		["is_idle"] = true
	}
}

--[[WORLDMODEL]]--

SWEP.WorldModel	  = "models/weapons/w_glock2.mdl" -- Weapon world model path 
SWEP.Bodygroups_W = nil 

SWEP.HoldType     = "pistol" 

-- This is how others view you carrying the weapon. Options include:  
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.Offset = {
	Pos = {
		Up = -1.5,
		Right = 0.9,
		Forward = 5
	},
	Ang = {
		Up = -90,
		Right = 0,
		Forward = 180
	},
	Scale = 1.3
} -- Procedural world model animation, defaulted for CS:S purposes.

SWEP.ThirdPersonReloadDisable = false                          -- Disable third person reload?  True disables.

--[[IRONSIGHTS]]--

SWEP.data = {}

SWEP.data.ironsights   = 1    -- Enable Ironsights
SWEP.Secondary.IronFOV = 80   -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.

SWEP.IronSightsPos     = Vector(-2.43, -1, 1.5)
SWEP.IronSightsAng     = Vector(0.2, 0, -1.5)

--[[SPRINTING]]--

SWEP.RunSightsPos = Vector(2.5, 0.2, 0.2)
SWEP.RunSightsAng = Vector(-23, 30, -30)

--[[INSPECTION]]--

SWEP.InspectPos = Vector(9.877, -8.705, 3.171)
SWEP.InspectAng = Vector(47.527, 50.993, 56.782)

----[[CROUCHING]]----
SWEP.CrouchPos = Vector(-2.35, 0, -1)
SWEP.CrouchAng = Vector(0, 0, -12.5)

--[[ATTACHMENTS]]--

SWEP.Attachments = {
	[1] = {atts = {"x400"}},
	[2] = {atts = {"tactical_shit"}},
	[40] = {atts = {"tb_1", "tb_2"}},
}

SWEP.AttachmentDependencies = { -- Нельзя поствить ххх1, пока не будет стоять ххх2
}

SWEP.AttachmentExclusions = { -- Нельзя поставить ххх1, пока стоит ххх2
	
}

SWEP.ViewModelBoneMods = {
	["A_Suppressor"] = { scale = Vector(1, 1, 1), pos = Vector(0, -0.5, 0), angle = Angle(0, 0, 0) },
	["A_Foregrip"] = { scale = Vector(0.3, 0.3, 0.3), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
    ["L Hand"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
    ["R Hand"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
    ["L ForeArm"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
    ["R ForeArm"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_LaserFlashlight"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, -2, 0), angle = Angle(0, 0, 0) }, -- pos = Vector(0, 1, -2), angle = Angle(0, 0, 180)
}

SWEP.WorldModelBoneMods = {
	["ATTACH_ModKit"] = { scale = Vector(1, 1, 1), pos = Vector(0.55, 0, -0.1), angle = Angle(0, 0, 0) },
	["ATTACH_Laser"] = { scale = Vector(1, 1, 1), pos = Vector(1, 0, 1), angle = Angle(0, 0, -90) },
--	["A_Suppressor"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
}

SWEP.VElements = {
	
	["laser"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_laser_band.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1 ,1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(0, 0.2, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_flashlight_band.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 180), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["tbl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/TBL/TBL.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-0, -3.85, 12), angle = Angle(90, -90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	
	["suppressor_rotor43"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/rotor/v_rotor.mdl", bone = "A_Suppressor", rel = "",  pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_srd9"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/srd/v_srd.mdl", bone = "A_Suppressor", rel = "",  pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_osprey9"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/osprey/v_osprey.mdl", bone = "A_Suppressor", rel = "",  pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
}


SWEP.RTAttachment_2XRDS           = 2
SWEP.ScopeDistanceRange_2XRDS     = 50
SWEP.ScopeDistanceMin_2XRDS       = 50

SWEP.RTAttachment_C79             = 2
SWEP.ScopeDistanceRange_C79       = 50
SWEP.ScopeDistanceMin_C79         = 50

SWEP.RTAttachment_PO4X            = 2
SWEP.ScopeDistanceRange_PO4X      = 50
SWEP.ScopeDistanceMin_PO4X        = 50

SWEP.MuzzleAttachmentSilenced     = 1

DEFINE_BASECLASS( SWEP.Base )

