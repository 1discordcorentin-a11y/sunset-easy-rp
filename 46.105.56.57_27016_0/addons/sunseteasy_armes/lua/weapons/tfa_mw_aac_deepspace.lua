-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_mw_aac_deepspace.lua
--[[--------------------------------------------------------------------------
	AAC Deep Space -- conversion MW Base (mg_base) -> TFA Base

	Le modele CoD (v_acc_deepspace.mdl) ne contient AUCUNE activite ACT_VM_* :
	toutes ses animations sont des sequences nommees (idle, draw, reload, fire...).
	La conversion utilise donc SWEP.Animations en mode TFA.Enum.ANIMATION_SEQ
	(support "full sequence-based weapons" de TFA Base 4.6+).

	La visee (ADS), le chargeur vide et le sprint sont pilotes par les
	pose parameters du modele (aim_offset / empty_offset / sprint_*), exactement
	comme le fait la MW Base : les sequences idle/fire possedent ces couches
	additives en autolayer.

	Reglages rapides en cas de besoin : voir le bloc CONFIG juste en dessous.
----------------------------------------------------------------------------]]

--[[ CONFIG ]]--

-- true  : ADS reproduit via le pose parameter "aim_offset" du modele (fidele MW, recommande)
-- false : ADS classique TFA par deplacement du viewmodel (utilise IronSightsPos/Ang plus bas)
local MW_ADS_POSEPARAM = true

-- true  : sprint reproduit via les pose parameters "sprint_offset"/"sprint_loop" du modele
-- false : sprint classique TFA (RunSightsPos/RunSightsAng)
local MW_SPRINT_POSEPARAM = true

--[[ IDENTITE ]]--

SWEP.Base            = "tfa_gun_base"
SWEP.Category        = "TFA Modern Warfare"
SWEP.SubCategory     = "Assault Rifles"
SWEP.PrintName       = "AAC Deep Space"
SWEP.Manufacturer    = "Nemesis"
SWEP.Author          = "Conversion TFA"
SWEP.Purpose         = "Energy assault rifle designed for close combat. Nemesis technology will help you tear apart every enemy."
SWEP.Instructions    = ""
SWEP.Contact         = ""

SWEP.Spawnable       = true
SWEP.AdminSpawnable  = true

SWEP.Slot            = 2
SWEP.SlotPos         = 4
SWEP.Weight          = 30
SWEP.AutoSwitchTo    = true
SWEP.AutoSwitchFrom  = true

SWEP.DrawCrosshair   = true
SWEP.DrawCrosshairIS = false

if CLIENT then
	killicon.Add("tfa_mw_aac_deepspace", "vgui/entities/tfa_mw_aac_deepspace", Color(120, 200, 255, 255))
	SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/tfa_mw_aac_deepspace")
end

--[[ TIR ]]--

-- Toutes les statistiques ci-dessous sont alignees sur weapon_neon_rifle
-- (Plasma-Rifle), a une exception demandee : chargeur de 45 au lieu de 40.
-- Les valeurs d'origine de la MW sont laissees en commentaire pour reference.

SWEP.Primary.Sound                 = Sound("TFA_DS.Fire")
SWEP.Primary.SilencedSound         = Sound("TFA_DS.Fire")
SWEP.Primary.Damage                = 29      -- Neon : 29   (MW : 26)
SWEP.Primary.Force                 = 1       -- Neon
SWEP.Primary.Knockback             = 0       -- Neon
SWEP.Primary.DamageType            = DMG_BULLET -- Neon : n'ouvre pas les portes
SWEP.DamageType                    = DMG_BULLET
SWEP.Primary.DamageTypeHandled     = nil     -- Neon : laisse TFA gerer avec DMG_BULLET
SWEP.Primary.HullSize              = 0.5     -- Neon : 0.5  (MW : 0)
SWEP.Primary.NumShots              = 1
SWEP.Primary.Automatic             = true
SWEP.Primary.RPM                   = 800     -- Neon : 800  (identique a la MW)
SWEP.Primary.RPM_Semi              = nil
SWEP.Primary.RPM_Burst             = 800     -- Neon
SWEP.Primary.BurstDelay            = 0.25    -- Neon
SWEP.Primary.DryFireDelay          = nil
SWEP.FiresUnderwater               = true    -- Neon

-- Penetration / ricochet / enrayage : desactives comme sur la Neon
SWEP.Primary.PenetrationMultiplier = 1
SWEP.MaxPenetrationCounter         = 0       -- Neon : 0    (MW : 3)
SWEP.Penetration                   = false
SWEP.PenetrationPower              = 0
SWEP.Ricochet                      = false
SWEP.RicochetChance                = 0
SWEP.CanJam                        = false
SWEP.JamChance                     = 0

-- Portee : la Neon n'en definit aucune, TFA l'autodetecte depuis degats/cadence.
-- Pour revenir a la portee fidele MW (180 m) : Range = 180 * 52.4934, RangeFalloff = 0.15
SWEP.Primary.Range = -1

--[[ MUNITIONS ]]--

SWEP.Primary.ClipSize          = 45          -- demande (Neon : 40)
SWEP.Primary.DefaultClip       = 45 * 3      -- Neon : ClipSize * 3
SWEP.Primary.Ammo              = "ar2"       -- Neon
SWEP.Primary.AmmoConsumption   = 1
SWEP.Primary.DisableChambering = true        -- Neon : pas de balle en chambre -> 45 pile
SWEP.DisableChambering         = true        -- alias pre-4.7

--[[ MODES DE TIR ]]--

-- Neon : rafale de 5 + automatique
SWEP.SelectiveFire     = true
SWEP.DisableBurstFire  = false
SWEP.OnlyBurstFire     = true
SWEP.DefaultFireMode   = "Auto"
SWEP.FireModes         = {"5burst", "Auto"}

--[[ RECUL / DISPERSION ]]--

SWEP.Primary.KickUp              = 0.33      -- Neon (MW : 0.42)
SWEP.Primary.KickDown            = 0.3       -- Neon (MW : 0.2)
SWEP.Primary.KickHorizontal      = 0.175     -- Neon (MW : 0.25)
SWEP.Primary.StaticRecoilFactor  = 0.5       -- Neon
SWEP.IronRecoilMultiplier        = 0.6       -- Neon (MW : 0.5)

SWEP.Primary.Spread              = 0.02      -- Neon (MW : 0.025)
SWEP.Primary.IronAccuracy        = 0.01      -- Neon (MW : 0.004)
SWEP.Primary.SpreadMultiplierMax = 1         -- Neon : dispersion figee
SWEP.Primary.SpreadIncrement     = 0         -- Neon
SWEP.Primary.SpreadRecovery      = 0         -- Neon
SWEP.CrouchAccuracyMultiplier    = 0.5       -- Neon

--[[ DEPLACEMENT ]]--

SWEP.MoveSpeed           = 1                 -- Neon : aucun ralentissement
SWEP.IronSightsMoveSpeed = 0.8               -- Neon : MoveSpeed * 0.8

--[[ VIEWMODEL ]]--

SWEP.ViewModel      = "models/v_acc_deepspace.mdl"
SWEP.ViewModelFOV   = 65
SWEP.ViewModelFlip  = false
-- Le viewmodel CoD ne contient PAS les bras (bodyparts : receiver, receiver_2,
-- tag_sight, tag_laser_hide, trigger, handle -- aucun groupe de mains ; la MW Base
-- les dessinait separement). En revanche il embarque tout le squelette ValveBiped
-- des bras, donc les c_hands de GMod peuvent s'y greffer par bonemerge.
SWEP.UseHands       = true

SWEP.VMPos          = Vector(0, 0.35, 0.15)  -- MW : ViewModelOffsets.Idle
SWEP.VMAng          = Vector(0, 0, 0)
SWEP.VMPos_Additive = true

SWEP.CenteredPos    = nil
SWEP.CenteredAng    = nil

--[[ WORLDMODEL ]]--

SWEP.WorldModel = "models/w_acc_deepspace.mdl"
SWEP.HoldType   = "ar2"

-- Position dans les mains.
--
-- IMPORTANT : ce world model contient un os "ValveBiped.Bip01_R_Hand" (verifie en
-- jeu : 44 os dont 1 ValveBiped). Du coup GMod lui applique EF_BONEMERGE et le colle
-- au squelette du joueur -- ce qui court-circuite completement SWEP.Offset : toutes
-- les valeurs donnaient exactement le meme rendu. Le bonemerge est donc retire
-- (voir SWEP:Initialize / SWEP:DrawWorldModel plus bas), ce qui redonne la main a TFA.
--
-- Une fois le bonemerge retire, ce sont les valeurs standard des world models TFA
-- (identiques a celles de l'ARX-160) qui conviennent.
SWEP.Offset = {
	Pos = {
		Up      = -4,
		Right   = 0.964,
		Forward = 12.796
	},
	Ang = {
		Up      = 90,
		Right   = -8,
		Forward = 180
	},
	Scale = 1
}

SWEP.ThirdPersonReloadDisable = false

--[[ VISEE ]]--

SWEP.data              = {}
SWEP.data.ironsights   = 1
SWEP.Secondary.IronFOV = 67                  -- MW : Zoom.FovMultiplier = 0.9
SWEP.IronSightTime     = 0.3                 -- Neon : 0.2 (MW : 0.275 s)
SWEP.IronSightsSensitivity = 0.75            -- Neon

-- Alignement de la visee, calibre en jeu (et non estime) :
--   x = 0 : mesure des attachements "align"/"reflex" du modele en espace-vue ->
--           ecart lateral nul, l'arme est exactement dans le plan de l'oeil.
--   z = 0 : deux captures (z = 1.05 et z = 1.50) placent le reticule 70 px puis
--           100 px au-dessus du centre ; l'interpolation des deux donne z = 0.
--   y = 1 : distance de visee, reglee en jeu pour retrouver le cadrage serre de la
--           MW d'origine (le viseur occupe une bonne part de l'ecran). C'est le
--           reglage du "zoom" ressenti : plus y est petit, plus l'arme est pres de
--           l'oeil. En dessous de 0 la camera finit dans le boitier.
--           Changer y ne derange pas l'alignement (mesure : le centrage lateral et
--           la hauteur du reticule sont inchanges de y = -2 a y = 8).
--   z = 0.12 : correction verticale. Attention, la sensibilite de ce reglage depend
--           de y : plus l'arme est pres de l'oeil, plus un ecart residuel se voit.
--           A y = 8 un ecart de 0.1 se traduit par 0.4 deg, a y = 1 par ~3 deg.
--           Si tu changes y, reverifie que le reticule tombe bien sur le centre.
-- Ces valeurs supposent MW_ADS_POSEPARAM = true (l'arme doit etre en pose de visee).
SWEP.IronSightsPos = Vector(0, 1, 0.12)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.IronInSound  = Sound("TFA_DS.IronIn")
SWEP.IronOutSound = Sound("TFA_DS.IronOut")

SWEP.BoltAction = false
SWEP.Scoped     = false

--[[ SPRINT / INSPECTION ]]--

-- Utilises uniquement si MW_SPRINT_POSEPARAM = false
SWEP.RunSightsPos = Vector(1, 0, -0.5)       -- MW : ViewModelOffsets.Sprint
SWEP.RunSightsAng = Vector(0, 0, 20)

SWEP.InspectPos = Vector(5, -5.6, -2.8)
SWEP.InspectAng = Vector(22, 34, 5)

--[[ MODES D'ANIMATION ]]--

SWEP.Idle_Mode    = TFA.Enum.IDLE_ANI        -- le modele a deja son idle "vivant" (a_idle_active)
SWEP.Idle_Blend   = 0.25
SWEP.Idle_Smooth  = 0.05

-- HYBRID : l'idle du modele continue de tourner (donc la couche additive aim_offset
-- s'applique) ET TFA applique l'offset lua IronSightsPos qui aligne tag_ads sur l'oeil.
SWEP.Sights_Mode  = MW_ADS_POSEPARAM and TFA.Enum.LOCOMOTION_HYBRID or TFA.Enum.LOCOMOTION_LUA
SWEP.Sprint_Mode  = TFA.Enum.LOCOMOTION_LUA
SWEP.Walk_Mode    = TFA.Enum.LOCOMOTION_LUA
SWEP.SprintBobMult = 0.5

if MW_SPRINT_POSEPARAM then
	-- le pose parameter fait tout le travail, on annule l'offset lua
	SWEP.RunSightsPos = Vector(0, 0, 0)
	SWEP.RunSightsAng = Vector(0, 0, 0)
end

--[[ ANIMATIONS (sequences du modele CoD) ]]--

SWEP.Animations = {
	["idle"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "idle",
		["enabled"] = true
	},
	["idle_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "idle",
		["enabled"] = true
	},
	["draw"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "draw",
		["enabled"] = true
	},
	["draw_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "draw",
		["enabled"] = true
	},
	["draw_first"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "draw_first",
		["enabled"] = true
	},
	["holster"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "holster",
		["enabled"] = true
	},
	["holster_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "holster",
		["enabled"] = true
	},
	["shoot1"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "fire",
		["value_last"] = "fire",
		["enabled"] = true
	},
	["reload"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "reload",
		["enabled"] = true
	},
	["reload_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "reload_empty",
		["enabled"] = true
	},
	["inspect"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "inspect",
		["enabled"] = true
	},

	-- Selecteur de tir : utilise depuis que l'arme a deux modes (rafale + auto),
	-- comme la Neon. Le modele possede les deux sequences.
	["rof"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "semi_on",
		["enabled"] = true
	},
	["inspect_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "inspect",
		["enabled"] = true
	},

	-- Melee CoD : disponible uniquement si tu passes SWEP.Base a "tfa_bash_base"
	["bash"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "melee_hit_01",
		["enabled"] = true
	},
	["bash_empty"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "melee_miss_01",
		["enabled"] = true
	}
}

-- Durees reelles des sequences (frames / 30 fps), pour que TFA cale ses timings
-- meme si l'auto-detection par activite ne peut pas fonctionner sur ce modele.
SWEP.StatusLengthOverride = {
	["reload"]       = 80 / 30,
	["reload_empty"] = 99 / 30
}

SWEP.SequenceLengthOverride = {}
SWEP.SequenceRateOverride   = {}

-- En Sights_Mode = ANI, la base joue IronAnimation.loop pendant la visee.
-- Sans cette entree elle rabat sur ChooseFlatAnim() qui fige l'idle (playback 0.000001) :
-- on garde donc l'idle du modele en lecture pour que la couche aim_offset reste vivante.
if MW_ADS_POSEPARAM then
	SWEP.IronAnimation = {
		["loop"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "idle",
			["is_idle"] = true,
			["enabled"] = true
		}
	}
end

--[[ BRUITAGES ]]--

-- TFA 4.7 cherche l'EventTable par activite PUIS par nom de sequence
-- (common/events.lua : EventTable[GetLastActivity()] or EventTable[GetSequenceName(...)]).
-- Ce modele n'ayant pas d'activites, on indexe directement par nom de sequence.
-- Les temps reprennent ceux des Events de la MW Base (animations.lua).
SWEP.EventTable = {
	["reload"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.Lower"},
		{["time"] = 0.70, ["type"] = "sound", ["value"] = "TFA_DS.MagOut"},
		{["time"] = 1.13, ["type"] = "sound", ["value"] = "TFA_DS.MagDrop"},
		{["time"] = 1.43, ["type"] = "sound", ["value"] = "TFA_DS.MagIn"},
		{["time"] = 1.76, ["type"] = "sound", ["value"] = "TFA_DS.ChargeMag"},
		{["time"] = 2.20, ["type"] = "sound", ["value"] = "TFA_DS.Shoulder"}
	},

	["reload_empty"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.ClothEmpty"},
		{["time"] = 0.26, ["type"] = "sound", ["value"] = "TFA_DS.MagOutEmpty"},
		{["time"] = 0.80, ["type"] = "sound", ["value"] = "TFA_DS.MagDrop"},
		{["time"] = 1.03, ["type"] = "sound", ["value"] = "TFA_DS.MagInEmpty"},
		{["time"] = 1.33, ["type"] = "sound", ["value"] = "TFA_DS.MagTap"},
		{["time"] = 1.76, ["type"] = "sound", ["value"] = "TFA_DS.BoltBack"},
		{["time"] = 2.13, ["type"] = "sound", ["value"] = "TFA_DS.BoltRelease"},
		{["time"] = 2.25, ["type"] = "sound", ["value"] = "TFA_DS.Charge"}
	},

	["draw"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.Draw"}
	},

	["draw_first"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.DrawFirst1"},
		{["time"] = 0.85, ["type"] = "sound", ["value"] = "TFA_DS.DrawFirst2"},
		{["time"] = 0.95, ["type"] = "sound", ["value"] = "TFA_DS.Charge"}
	},

	["holster"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.Holster"}
	},

	["semi_on"] = {
		{["time"] = 0.05, ["type"] = "sound", ["value"] = "TFA_DS.DryFire"}
	},

	["semi_off"] = {
		{["time"] = 0.05, ["type"] = "sound", ["value"] = "TFA_DS.DryFire"}
	},

	["inspect"] = {
		{["time"] = 0.00, ["type"] = "sound", ["value"] = "TFA_DS.Inspect1"},
		{["time"] = 1.30, ["type"] = "sound", ["value"] = "TFA_DS.Inspect2"},
		{["time"] = 2.36, ["type"] = "sound", ["value"] = "TFA_DS.Inspect3"},
		{["time"] = 3.60, ["type"] = "sound", ["value"] = "TFA_DS.Inspect4"},
		{["time"] = 4.26, ["type"] = "sound", ["value"] = "TFA_DS.Inspect5"}
	}
}

--[[ CHARGEUR ]]--

-- Le chargeur n'est pas dans le modele de l'arme : c'est un modele separe que la
-- MW Base attachait via son systeme d'attachements (att_magazine). Ses os
-- (tag_mag_attach, j_mag1, j_mag2) portent les memes noms que ceux du viewmodel
-- ET du worldmodel : un simple bonemerge le fait donc suivre toutes les animations
-- de rechargement (sortie, chute, insertion) sans aucun reglage de position.
local MAGAZINE = {
	type = "Model",
	model = "models/acc_ds_mag.mdl",
	bone = "",
	rel = "",
	pos = Vector(0, 0, 0),
	angle = Angle(0, 0, 0),
	size = Vector(1, 1, 1),
	color = Color(255, 255, 255, 255),
	surpresslightning = false,
	material = "",
	skin = 0,
	bodygroup = {},
	bonemerge = true,
	active = true
}

SWEP.VElements = {["mag"] = table.Copy(MAGAZINE)}
SWEP.WElements = {["mag"] = table.Copy(MAGAZINE)}

--[[ EFFETS ]]--

SWEP.MuzzleAttachment    = "muzzle"
SWEP.ShellAttachment     = "shell_eject"
SWEP.MuzzleFlashEnabled  = true
SWEP.MuzzleFlashEffect   = "tfa_ds_muzzleflash"
SWEP.CustomMuzzleFlash   = true              -- coupe le flash d'animation du modele
SWEP.SmokeParticle       = ""
SWEP.EjectionSmokeEnabled = false

SWEP.LuaShellEject      = true               -- MW : DoEjection("shell_eject")
SWEP.LuaShellEjectDelay = 0
SWEP.LuaShellEffect     = "RifleShellEject"

SWEP.TracerName  = nil                       -- MW : Bullet.Tracer = false
SWEP.TracerCount = 0

SWEP.BlowbackEnabled = false                 -- deja anime dans la sequence "fire"

--[[ MELEE (actif seulement avec tfa_bash_base) ]]--

SWEP.Secondary.CanBash    = true
SWEP.Secondary.BashDamage = 45               -- MW : Melee_Hit.Damage
SWEP.Secondary.BashLength = 40               -- MW : Melee.Range
SWEP.Secondary.BashDelay  = 0.25

--[[--------------------------------------------------------------------------
	Code
----------------------------------------------------------------------------]]

DEFINE_BASECLASS(SWEP.Base)

--[[
	Pose parameters du modele CoD.

	La MW Base pilote la visee, le chargeur vide et le sprint par pose parameters
	(couches additives presentes en autolayer sur les sequences idle / fire).
	La base TFA ne touche jamais aux pose parameters du viewmodel, on peut donc
	les conduire nous-memes ici sans rien casser.
]]--

function SWEP:MWUpdatePoseParams(vm)
	if not IsValid(vm) then return end

	local ft = FrameTime()

	-- Visee : couche additive "aim_offset"
	if MW_ADS_POSEPARAM then
		local ads = self.IronSightsProgress

		if not isnumber(ads) then
			ads = math.Approach(self.MWAdsProgress or 0, self:GetIronSights() and 1 or 0, ft / math.max(self.IronSightTime or 0.3, 0.01))
			self.MWAdsProgress = ads
		end

		vm:SetPoseParameter("aim_offset", ads)
	end

	-- Chargeur vide
	vm:SetPoseParameter("empty_offset", self:Clip1() <= 0 and 1 or 0)

	-- Sprint
	if MW_SPRINT_POSEPARAM then
		local owner = self:GetOwner()
		local vitesse = 0

		if IsValid(owner) and owner.GetVelocity then
			vitesse = owner:GetVelocity():Length2D()
		end

		-- On ne se fie pas au seul GetSprinting() : selon le gamemode et les addons de
		-- mouvement, cet etat peut rester bloque a "vrai" alors que le joueur est a
		-- l'arret, et l'arme reste alors coincee en animation de course. On exige donc
		-- aussi un deplacement reel et un appui sur la touche de sprint.
		local veutCourir = self:GetSprinting()

		if IsValid(owner) and owner.KeyDown then
			veutCourir = veutCourir and owner:KeyDown(IN_SPEED)
		end

		local sprinting = veutCourir and vitesse > 40 and IsValid(owner) and owner:OnGround()
		local spr = math.Approach(self.MWSprintProgress or 0, sprinting and 1 or 0, ft / 0.25)
		self.MWSprintProgress = spr

		if spr <= 0.001 then
			-- remise a zero explicite : sans elle, un residu laisse l'arme en pose de course
			self.MWSprintProgress = 0
			vm:SetPoseParameter("sprint_offset", 0)
			vm:SetPoseParameter("sprint_loop", 0)
		else
			vm:SetPoseParameter("sprint_offset", spr)

			local rate = math.Clamp(vitesse / 320, 0.5, 1.75)

			-- sprint_loop : 65 frames a 30 fps
			self.MWSprintCycle = ((self.MWSprintCycle or 0) + ft * rate / (65 / 30)) % 1

			vm:SetPoseParameter("sprint_loop", self.MWSprintCycle)
		end
	end
end

function SWEP:PreDrawViewModel(vm, wep, ply, flags)
	self:MWUpdatePoseParams(vm)

	return BaseClass.PreDrawViewModel(self, vm, wep, ply, flags)
end

--[[
	Garde-fou sur les durees d'animation (serveur dedie).

	Difference structurelle avec les armes TFA classiques (ex. ARX-160) : elles
	declarent leurs animations par ACTIVITE (ACT_VM_RELOAD...), que le serveur sait
	resoudre seul. Ici tout passe par des NOMS de sequences, que le serveur doit
	resoudre via vm:LookupSequence() sur son propre viewmodel. Si cette resolution
	echoue cote serveur, GetActivityLength renvoie 0 : le statut "rechargement" se
	termine en ~0.1 s et l'animation est coupee — alors qu'en solo tout marche.

	On annonce donc la duree attendue AVANT de jouer l'animation, deduite de l'etat
	de l'arme (jamais du viewmodel), et on la sert si la base mesure 0.
]]--

local DUREE_SEQ = {
	["reload"]       = 80 / 30,
	["reload_empty"] = 99 / 30,
	["draw"]         = 23 / 30,
	["draw_first"]   = 39 / 30,
	["holster"]      = 16 / 30,
	["inspect"]      = 156 / 30,
	["semi_on"]      = 19 / 30,
	["semi_off"]     = 23 / 30
}

function SWEP:MWAnnoncerDuree(nom)
	local duree = DUREE_SEQ[nom]
	if not duree then return end

	self.MWDureeAnim = duree
	self.MWDureeExpire = CurTime() + 0.3   -- ne vaut que pour l'appel en cours

	local fin = CurTime() + duree - 0.05

	if (self:GetNextIdleAnim() or 0) < fin then
		self:SetNextIdleAnim(fin)
	end
end

function SWEP:GetActivityLength(tanim, status, animType)
	local len = BaseClass.GetActivityLength(self, tanim, status, animType)

	if isnumber(len) and len > 0 then return len end

	if self.MWDureeAnim and CurTime() <= (self.MWDureeExpire or 0) then
		return self.MWDureeAnim
	end

	return len or 0
end

function SWEP:ChooseReloadAnim()
	-- reproduit le choix de la base (reload_empty quand le chargeur est vide)
	self:MWAnnoncerDuree(self:Clip1() <= 0 and "reload_empty" or "reload")

	return BaseClass.ChooseReloadAnim(self)
end

function SWEP:ChooseDrawAnim()
	self:MWAnnoncerDuree(self:GetIsFirstDeploy() and "draw_first" or "draw")

	return BaseClass.ChooseDrawAnim(self)
end

function SWEP:ChooseInspectAnim()
	self:MWAnnoncerDuree("inspect")

	return BaseClass.ChooseInspectAnim(self)
end

--[[
	Bonemerge du world model.

	Le modele w_acc_deepspace.mdl embarque un os "ValveBiped.Bip01_R_Hand" : GMod lui
	applique alors EF_BONEMERGE et le colle au squelette du joueur, en ignorant
	SWEP.Offset (la MW Base, elle, avait son propre systeme de placement).
	On retire donc l'effet pour que le positionnement TFA fonctionne normalement.
]]--

function SWEP:MWFixBonemerge()
	if self:IsEffectActive(EF_BONEMERGE) then
		self:RemoveEffects(EF_BONEMERGE)
	end
end

function SWEP:Initialize()
	BaseClass.Initialize(self)
	self:MWFixBonemerge()
end

function SWEP:Deploy()
	self:MWFixBonemerge()

	return BaseClass.Deploy(self)
end

function SWEP:Equip(owner)
	self:MWFixBonemerge()

	if BaseClass.Equip then
		return BaseClass.Equip(self, owner)
	end
end

if CLIENT then
	function SWEP:DrawWorldModel(flags)
		self:MWFixBonemerge()

		return BaseClass.DrawWorldModel(self, flags)
	end
end

-- SUNSET 10/12/2026 : recharge en 2,5 s (normale et chargeur vide), comme toutes les armes de son type.
-- Ici toutes les animations sont des sequences NOMMEES (sans activite). Pour ce chemin, TFA 4.7 :
--  * prend la duree de recharge telle quelle (sans la diviser par la vitesse) : la recharge dure
--    StatusLengthOverride (l'attente apres se calcule sur l'activite, absente ici : 0 s) ;
--  * applique deux fois SequenceRateOverride a l'animation (anims.lua, SendViewModelSeq),
--    d'ou la racine carree : vitesse reelle = duree du modele / 2,5 ;
--  * cale les sons de l'EventTable sans tenir compte de la vitesse : on les resserre a la main.
SWEP.SequenceRateOverride["reload"] = math.sqrt(2.6333 / 2.5)   -- animation de 2,6333 s
SWEP.SequenceLengthOverride["reload"] = 2.5
SWEP.StatusLengthOverride["reload"] = 2.5   -- balles chargees a la fin, comme avant
DUREE_SEQ["reload"] = 2.5
for _, e in ipairs(SWEP.EventTable["reload"] or {}) do e.time = e.time * 2.5 / 2.6333 end
SWEP.SequenceRateOverride["reload_empty"] = math.sqrt(3.2667 / 2.5)   -- animation de 3,2667 s
SWEP.SequenceLengthOverride["reload_empty"] = 2.5
SWEP.StatusLengthOverride["reload_empty"] = 2.5   -- balles chargees a la fin, comme avant
DUREE_SEQ["reload_empty"] = 2.5
for _, e in ipairs(SWEP.EventTable["reload_empty"] or {}) do e.time = e.time * 2.5 / 3.2667 end

