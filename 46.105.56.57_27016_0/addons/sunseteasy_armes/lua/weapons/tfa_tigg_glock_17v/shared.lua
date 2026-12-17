-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_tigg_glock_17v/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("tfa_tigg_glock_17v") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Sunset Easy RP - Arme custom"
SWEP.Author				= "The Master MLG"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "( TFA )Tigg Glock 17"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 1				-- Slot in the weapon selection menu
SWEP.SlotPos				= 18			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 4			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "pistol"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_tigg_glock17v.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_pist_p228.mdl"	-- Weapon world model
SWEP.Base				= "tfa_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.ShowWorldModel = false

SWEP.Primary.Sound			= Sound("weapons/tigg_glock/Fire.wav")		-- Script that calls the primary fire sound
SWEP.Primary.RPM			= 523			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 18		-- Size of a clip
SWEP.Primary.DefaultClip		= 48		-- Bullets you start with
SWEP.Primary.KickUp				= 0.5		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.09		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "pistol"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1		-- How many bullets to shoot per trigger pull
SWEP.Primary.Damage		= 23.9 	-- Base damage per bullet
SWEP.Primary.Spread		= .011	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .009 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-1.88, -1.755, 0.8)
SWEP.IronSightsAng = Vector(-1.191, -0.486, 0)
SWEP.RunSightsPos = Vector(3.049, -3.523, -1.03)
SWEP.RunSightsAng = Vector(-2.191, 24.205, -13.257)
SWEP.InspectPos = Vector(3.365, -5.218, 0.354)
SWEP.InspectAng = Vector(0.944, 35.025, 0)

SWEP.WElements = {
	["world_model"] = { type = "Model", model = "models/weapons/w_tigg_glock17v.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-0.02, 0.955, -0.104), angle = Angle(-180, -180, 0), size = Vector(0.92, 0.92, 0.92), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

