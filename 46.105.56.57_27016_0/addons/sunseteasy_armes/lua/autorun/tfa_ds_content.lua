-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/autorun/tfa_ds_content.lua
--[[
	AAC Deep Space - conversion TFA
	Contenu partage : particules + sons.

	Tous les fichiers son references ici sont fournis par cet addon
	(dossier sound/), aucune dependance a la MW Base.
]]--

if SERVER then
	AddCSLuaFile()
end

--[[ Particules ]]--

if CLIENT then
	game.AddParticles("particles/matin_resonant.pcf")
end

PrecacheParticleSystem("matin_mw_muzzleflash_ar_resonant")
PrecacheParticleSystem("matin_mw_fas2_barrel_smokeb")

--[[ Tir ]]--

sound.Add({
	name = "TFA_DS.Fire",
	channel = CHAN_STATIC,
	level = 120,
	volume = 1,
	pitch = {95, 105},
	sound = "acc_ds_sounds/ds_fire_2.wav"
})

sound.Add({
	name = "TFA_DS.FireLayer",
	channel = CHAN_STATIC,
	level = 125,
	volume = 0.75,
	pitch = {95, 105},
	sound = "acc_ds_sounds/ds_fire_1.wav"
})

sound.Add({
	name = "TFA_DS.DryFire",
	channel = CHAN_WEAPON,
	level = 65,
	volume = 1,
	pitch = {100, 100},
	sound = "acc_ds_sounds/ds_trigger.wav"
})

--[[ Visee ]]--

sound.Add({
	name = "TFA_DS.IronIn",
	channel = CHAN_WEAPON,
	level = 65,
	volume = 0.9,
	pitch = {100, 100},
	sound = "acc_ds_sounds/viper_mike4/wfoly_ar_mike4_ads_up.ogg"
})

sound.Add({
	name = "TFA_DS.IronOut",
	channel = CHAN_WEAPON,
	level = 65,
	volume = 0.9,
	pitch = {100, 100},
	sound = "acc_ds_sounds/viper_mike4/wfoly_ar_mike4_ads_down.ogg"
})

--[[ Energie / chargement (specifique a la Deep Space) ]]--

sound.Add({
	name = "TFA_DS.Charge",
	channel = CHAN_WEAPON,
	level = 70,
	volume = 1,
	pitch = {100, 100},
	sound = "acc_ds_sounds/ds_charge.wav"
})

sound.Add({
	name = "TFA_DS.ChargeMag",
	channel = CHAN_WEAPON,
	level = 70,
	volume = 1,
	pitch = {100, 100},
	sound = "acc_ds_sounds/ds_charge_mag.wav"
})

--[[ Manipulation (foley) ]]--

local FOLEY = {
	["TFA_DS.Cloth"]        = "zeron/wz/bocw/t9standard/fly_ar_standard_cloth.wav",
	["TFA_DS.ClothEmpty"]   = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_cloth.wav",
	["TFA_DS.Lower"]        = "zeron/wz/bocw/t9standard/wfoly_t9_common_ar_lower.wav",
	["TFA_DS.Raise"]        = "zeron/wz/bocw/t9standard/wfoly_t9_common_ar_raise.wav",
	["TFA_DS.Shoulder"]     = "zeron/wz/bocw/t9standard/wfoly_t9_common_ar_shoulder_04.wav",
	["TFA_DS.MagOut"]       = "zeron/wz/bocw/t9standard/fly_ar_standard_tac_mag_out.wav",
	["TFA_DS.MagIn"]        = "zeron/wz/bocw/t9standard/fly_ar_standard_tac_mag_in.wav",
	["TFA_DS.MagOutEmpty"]  = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_out.wav",
	["TFA_DS.MagInEmpty"]   = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_in.wav",
	["TFA_DS.MagTap"]       = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_tap.wav",
	["TFA_DS.BoltBack"]     = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_bolt_back.wav",
	["TFA_DS.BoltRelease"]  = "zeron/wz/bocw/t9standard/fly_ar_standard_empty_bolt_release.wav",
	["TFA_DS.Draw"]         = "zeron/wz/bocw/t9standard/fly_ar_standard_pullout_01.wav",
	["TFA_DS.Holster"]      = "zeron/wz/bocw/t9standard/fly_ar_standard_putaway_01.wav",
	["TFA_DS.DrawFirst1"]   = "zeron/wz/bocw/t9standard/fly_ar_standard_first_grab_start.wav",
	["TFA_DS.DrawFirst2"]   = "zeron/wz/bocw/t9standard/fly_ar_standard_first_grab_end.wav",
	["TFA_DS.Inspect1"]     = "reloads/t9_ar_standard/fly_ar_standard_inspect_pt1.wav",
	["TFA_DS.Inspect2"]     = "reloads/t9_ar_standard/fly_ar_standard_inspect_pt2.wav",
	["TFA_DS.Inspect3"]     = "reloads/t9_ar_standard/fly_ar_standard_inspect_pt3.wav",
	["TFA_DS.Inspect4"]     = "reloads/t9_ar_standard/fly_ar_standard_inspect_pt4.wav",
	["TFA_DS.Inspect5"]     = "reloads/t9_ar_standard/fly_ar_standard_inspect_pt5.wav",
}

for name, path in pairs(FOLEY) do
	sound.Add({
		name = name,
		channel = CHAN_ITEM,
		level = 70,
		volume = 1,
		pitch = {100, 100},
		sound = path
	})
end

-- Chute du chargeur : joue au sol, donc portee un peu plus large et variantes
sound.Add({
	name = "TFA_DS.MagDrop",
	channel = CHAN_BODY,
	level = 75,
	volume = 1,
	pitch = {97, 103},
	sound = {
		"zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_drop_01.wav",
		"zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_drop_02.wav",
		"zeron/wz/bocw/t9standard/fly_ar_standard_empty_mag_drop_03.wav",
	}
})

