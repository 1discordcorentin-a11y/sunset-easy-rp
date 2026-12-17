-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_usp_noel.lua
-- USP "Noel" : HK USP-45 ([TFA][AT] USP Match, Fleshy Mammal) retexturee laque rouge + or,
-- neige, glacons et decor 3D en bonemerge (models/weapons/usp_noel/, materials/models/weapons/usp_noel/)
-- 30 degats ; munitions speciales (AP / HP) et bouches de canon R6S retirees : seulement le silencieux et les viseurs INS2
SWEP.Base				= "tfa_gun_base"
SWEP.Category				= "MkProd"
SWEP.Manufacturer			= "Atelier du Père Noël"
SWEP.Author				= "ODESZA"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.AdminOnly				= false
SWEP.PrintName				= "USP Noël"
SWEP.Slot				= 1
SWEP.SlotPos				= 74
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.Weight				= 30
SWEP.DrawAmmo				= true
SWEP.DrawCrosshair			= true
SWEP.Type				= "Pistol"
SWEP.FiresUnderwater			= true
SWEP.IronInSound			= Sound("TFA_INS2.IronIn")
SWEP.IronOutSound			= Sound("TFA_INS2.IronOut")

-- modeles
SWEP.HoldType				= "pistol"
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.UseHands				= true
SWEP.ViewModel				= "models/weapons/usp_noel/c_usp_noel.mdl"
SWEP.WorldModel				= "models/weapons/w_pistol.mdl"
SWEP.ShowViewModel			= true
SWEP.ShowWorldModel			= false
SWEP.CSMuzzleFlashes			= true
SWEP.MuzzleAttachment			= 1
SWEP.ShellAttachment			= 2
SWEP.LuaShellEject			= true
SWEP.LuaShellEjectDelay			= 0
SWEP.FlashlightAttachment		= 1
SWEP.LaserSightModAttachment		= 1
SWEP.RTOpaque				= true
SWEP.SequenceRateOverride		= { [ACT_VM_RELOAD] = 1 }

-- culasse (comme l'original)
SWEP.BlowbackEnabled			= false
SWEP.BlowbackVector			= Vector(0, -2.5, 0)
SWEP.BlowbackBoneMods			= { ["Weapon_Bolt"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, -3), angle = Angle(0, 0, 0) } }
SWEP.BlowbackCurrentRoot		= 0
SWEP.BlowbackCurrent			= 0
SWEP.Blowback_Only_Iron			= true
SWEP.Blowback_PistolMode		= true
SWEP.Blowback_Shell_Enabled		= true
SWEP.Blowback_Shell_Effect		= "RifleShellEject"

-- tir : caracteristiques de l'USP d'origine, degats passes de 37 a 30
SWEP.Primary.Sound			= Sound("TFA_NOEL_USP.Pew")
SWEP.Primary.SilencedSound		= Sound("TFA_NOEL_USP.Pew_Silenced")
SWEP.Primary.Damage			= 30
SWEP.Primary.TakeAmmo			= 1
SWEP.Primary.ClipSize			= 18
SWEP.Primary.Ammo			= "pistol"
SWEP.Primary.DefaultClip		= 17 + 16 * 4
SWEP.Primary.Automatic			= false
SWEP.Primary.Recoil			= 1
SWEP.Primary.RPM			= 550
SWEP.Primary.Force			= 1
SWEP.Primary.PenetrationMultiplier	= 5
SWEP.Primary.KickUp			= 0.175
SWEP.Primary.KickHorizontal		= 0.095
SWEP.Primary.StaticRecoilFactor		= 0.5
SWEP.Primary.Spread			= 0.011
SWEP.Primary.IronAccuracy		= 0.005236
SWEP.Primary.SpreadMultiplierMax	= 4
SWEP.Primary.SpreadIncrement		= 0.5
SWEP.Primary.SpreadRecovery		= 3
SWEP.Primary.Range			= 980 * 16
SWEP.Primary.RangeFalloff		= 0.8
SWEP.CrouchAccuracyMultiplier		= 0.5
SWEP.MoveSpeed				= 0.85
SWEP.IronSightsMoveSpeed		= 0.75
SWEP.IronSightTime			= 0.3
SWEP.VMPos_Additive			= false

SWEP.Secondary.ClipSize			= 0
SWEP.Secondary.DefaultClip		= 0
SWEP.Secondary.Automatic		= false
SWEP.Secondary.Ammo			= "none"
SWEP.Secondary.IronFOV			= 90
SWEP.Secondary.CanBash			= false
SWEP.Secondary.BashDamage		= 100
SWEP.Secondary.BashLength		= 75

-- visee
SWEP.IronSightsPos			= Vector(-2.28, -3.5, 0.961)
SWEP.IronSightsAng			= Vector(0, 0, 0)
SWEP.IronSightsPos_EOTech		= Vector(-2.27, -5, -0.341)
SWEP.IronSightsAng_EOTech		= Vector(0, 0, 0)
SWEP.IronSightsPos_Kobra		= Vector(-2.27, -5, -0.341)
SWEP.IronSightsAng_Kobra		= Vector(0, 0, 0)
SWEP.IronSightsPos_RDS			= Vector(-2.27, -5, -0.341)
SWEP.IronSightsAng_RDS			= Vector(0, 0, 0)
SWEP.IronSightsPos_2XRDS		= Vector(-2.27, -5, -0.341)
SWEP.IronSightsAng_2XRDS		= Vector(0, 0, 0)
SWEP.Secondary.IronFOV_2XRDS		= 50
SWEP.InspectPos				= Vector(7.32, 0.335, -0.84)
SWEP.InspectAng				= Vector(13.536, 20.951, 13.949)
SWEP.RunSightsPos			= Vector(1.789, -8.58, -4.801)
SWEP.RunSightsAng			= Vector(55.279, 0.748, -1.76)

SWEP.ViewModelBoneMods = {
	["Weapon_Shell"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 135, 0) },
	["Weapon_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-90, 0, 0) },
	["A_Optic"] = { scale = Vector(1, 1, 1), pos = Vector(0, -0.25, 0), angle = Angle(0, 180, 0) }
}

-- decor : deco_usp_noel = neige, glacons et rubans (reste toujours) ; deco_usp_noel_haut = ce qui depasse
-- au-dessus de la culasse (cache des qu'un viseur est monte, voir plus bas)
SWEP.VElements = {
	["deco_usp_noel"] = { type = "Model", model = "models/weapons/usp_noel/deco_usp_noel.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["deco_usp_noel_haut"] = { type = "Model", model = "models/weapons/usp_noel/deco_usp_noel_haut.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["Flash"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_flashlight_m9.mdl", bone = "Weapon_Main_Real", rel = "", pos = Vector(0, -0.5, 7), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["suppressor"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_suppressor_pistol.mdl", bone = "Weapon_Main_Real", rel = "", pos = Vector(-0.02, -2.5, 6.31), angle = Angle(90, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["sight_kobra"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_kobra_l.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_eotech.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_2xrds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA and TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_eotech_lens"] = (TFA and TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_rds_lens"] = (TFA and TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil
}

-- vue a la 3e personne : le pistolet "E" dans la main, le decor colle dessus en bonemerge (rel = "E")
SWEP.WElements = {
	["E"] = { type = "Model", model = "models/weapons/usp_noel/c_usp_noel.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-7, 3.5, -3.948), angle = Angle(-10, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["deco_usp_noel"] = { type = "Model", model = "models/weapons/usp_noel/deco_usp_noel.mdl", bone = "", rel = "E", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["deco_usp_noel_haut"] = { type = "Model", model = "models/weapons/usp_noel/deco_usp_noel_haut.mdl", bone = "", rel = "E", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	-- accessoires visibles en vue 3e personne : memes modeles qu'en 1re personne, places sur les os du pistolet monde
	-- (pas de bonemerge : les viseurs reprennent a la main le decalage de A_Optic fait par ViewModelBoneMods)
	["suppressor"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_suppressor_pistol.mdl", bone = "Weapon_Main_Real", rel = "E", pos = Vector(-0.02, -2.5, 6.31), angle = Angle(90, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["sight_kobra"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_kobra_l.mdl", bone = "A_Optic", rel = "E", pos = Vector(0, 0.25, 0), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["sight_eotech"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_eotech.mdl", bone = "A_Optic", rel = "E", pos = Vector(0, 0.25, 0), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["sight_rds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "E", pos = Vector(0, 0.25, 0), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["scope_2xrds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "E", pos = Vector(0, 0.25, 0), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false }
}

SWEP.Attachments = {
	[1] = { offset = { 0, 0 }, atts = { "ins2_br_supp" }, order = 1 },
	[7] = { offset = { 0, 0 }, atts = { "ins2_si_kobra", "ins2_si_eotech", "ins2_si_rds", "ins2_si_2xrds" }, order = 2 }
}

-- viseur monte : ce qui depasse au-dessus de la culasse disparait pour ne pas gener la visee
do
	local decor_cache = { ["deco_usp_noel_haut"] = { ["active"] = false } }
	SWEP.AttachmentTableOverride = {}
	for _, att in ipairs({"ins2_si_kobra", "ins2_si_eotech", "ins2_si_rds", "ins2_si_2xrds"}) do
		SWEP.AttachmentTableOverride[att] = { ["VElements"] = table.Copy(decor_cache), ["WElements"] = table.Copy(decor_cache) }
	end
end

-- SUNSET 10/12/2026 : recharge en 2,5 s (normale et chargeur vide), comme toutes les armes de son type.
-- Recharge de base (animations par activite) : SequenceTimeOverride cale l'animation ET la duree
-- sur 2,5 s ; les balles arrivent au meme moment de l'animation qu'avant.
SWEP.SequenceTimeOverride = SWEP.SequenceTimeOverride or {}
SWEP.SequenceTimeOverride[ACT_VM_RELOAD] = 2.5
SWEP.SequenceTimeOverride[ACT_VM_RELOAD_EMPTY] = 2.5
-- ces vitesses de recharge passeraient avant SequenceTimeOverride : retirees
SWEP.SequenceRateOverride = SWEP.SequenceRateOverride or {}
SWEP.SequenceRateOverride[ACT_VM_RELOAD] = nil

