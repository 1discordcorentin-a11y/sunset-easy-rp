-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/autorun/neon_rifle_precashe.lua
sound.Add({
	name = 			"NEON_RIVET_FIRE",
	channel = 		CHAN_WEAPON,
	soundlevel =		SNDLVL_GUNFIRE,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/shoot_1.wav",
		"weapons/neon_rivet/shoot_2.wav",
		"weapons/neon_rivet/shoot_3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_EXPLODE",
	volume = 1.0, 
	level = 90, 
	pitch =	PITCH_NORM,
	sound = {
		"weapons/neon_rivet/explode1.wav",
		"weapons/neon_rivet/explode2.wav",
		"weapons/neon_rivet/explode3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_ALTFIRE_FLY",
	channel = CHAN_STATIC,
	volume = 1,
	level = SNDLV_85dB,
	sound = {
		"weapons/neon_rivet/shoot_alt_loop.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_LOW",
	channel = 		CHAN_STATIC,
	volume = 		0.6,
	sound = {
		"weapons/neon_rivet/ammo/low1.wav",
		"weapons/neon_rivet/ammo/low2.wav",
		"weapons/neon_rivet/ammo/low3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_LAST",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/ammo/empty1.wav",
		"weapons/neon_rivet/ammo/empty2.wav",
		"weapons/neon_rivet/ammo/empty3.wav",
		"weapons/neon_rivet/ammo/empty4.wav",
		"weapons/neon_rivet/ammo/empty5.wav",
		"weapons/neon_rivet/ammo/empty6.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_ADS_IN",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/handling/in1.wav",
		"weapons/neon_rivet/handling/in2.wav",
		"weapons/neon_rivet/handling/in3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_ADS_OUT",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/handling/out1.wav",
		"weapons/neon_rivet/handling/out2.wav",
		"weapons/neon_rivet/handling/out3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_CHARGE",
	channel = 		CHAN_STATIC,
	soundlevel =		SNDLVL_GUNFIRE,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/charge1.wav",
		"weapons/neon_rivet/charge2.wav",
		"weapons/neon_rivet/charge3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_RECHARGE",
	channel = 		CHAN_STATIC,
	soundlevel =		SNDLVL_GUNFIRE,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/shoot_alt_recharge.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_BACK",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/action_back1.wav",
		"weapons/neon_rivet/action_back2.wav",
		"weapons/neon_rivet/action_back3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_BACK_EMPTY",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/action_back_empty1.wav",
		"weapons/neon_rivet/action_back_empty2.wav",
		"weapons/neon_rivet/action_back_empty3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_FORWARD",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/action_forward1.wav",
		"weapons/neon_rivet/action_forward2.wav",
		"weapons/neon_rivet/action_forward3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_FIREMODE1",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/action_back_notech1.wav",
		"weapons/neon_rivet/action_back_notech2.wav",
		"weapons/neon_rivet/action_back_notech3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_FIREMODE2",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/action_firemode1.wav",
		"weapons/neon_rivet/action_firemode2.wav",
		"weapons/neon_rivet/action_firemode3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_ALTFIRE",
	channel = 		CHAN_WEAPON,
	soundlevel =		SNDLVL_GUNFIRE,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/shoot_alt.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_DEPLOY",
	channel = 		CHAN_STATIC,
	volume = 		0.75,
	sound = {
		"weapons/neon_rivet/handling/draw1.wav",
		"weapons/neon_rivet/handling/draw2.wav",
		"weapons/neon_rivet/handling/draw3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_MOVEMENT",
	channel = 		CHAN_STATIC,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/handling/movement1.wav",
		"weapons/neon_rivet/handling/movement2.wav",
		"weapons/neon_rivet/handling/movement3.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_INTRO_VO",
	channel = 		CHAN_VOICE2,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/vo/intro.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_FIREMODE_VO",
	channel = 		CHAN_VOICE2,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/vo/firemode1.wav",
		"weapons/neon_rivet/vo/firemode2.wav",
		"weapons/neon_rivet/vo/firemode3.wav",
		"weapons/neon_rivet/vo/firemode4.wav",
		"weapons/neon_rivet/vo/firemode5.wav",
		"weapons/neon_rivet/vo/firemode6.wav",
		"weapons/neon_rivet/vo/firemode7.wav",
		"weapons/neon_rivet/vo/firemode8.wav",
		"weapons/neon_rivet/vo/firemode9.wav",
		"weapons/neon_rivet/vo/firemode10.wav",
		"weapons/neon_rivet/vo/firemode11.wav",
		"weapons/neon_rivet/vo/firemode11.wav",
		"weapons/neon_rivet/vo/firemode12.wav",
		"weapons/neon_rivet/vo/firemode13.wav",
		"weapons/neon_rivet/vo/firemode14.wav",
		"weapons/neon_rivet/vo/firemode15.wav",
		"weapons/neon_rivet/vo/firemode16.wav",
		"weapons/neon_rivet/vo/firemode17.wav",
		"weapons/neon_rivet/vo/firemode18.wav",
		"weapons/neon_rivet/vo/firemode19.wav",
		"weapons/neon_rivet/vo/firemode20.wav",
		"weapons/neon_rivet/vo/firemode21.wav",
		"weapons/neon_rivet/vo/firemode22.wav",
		"weapons/neon_rivet/vo/firemode23.wav",
		"weapons/neon_rivet/vo/firemode24.wav",
		"weapons/neon_rivet/vo/firemode25.wav",
		"weapons/neon_rivet/vo/firemode26.wav",
		"weapons/neon_rivet/vo/firemode27.wav",
		"weapons/neon_rivet/vo/firemode28.wav",
		"weapons/neon_rivet/vo/firemode29.wav",
		"weapons/neon_rivet/vo/firemode30.wav",
		"weapons/neon_rivet/vo/firemode31.wav",
		"weapons/neon_rivet/vo/firemode32.wav",
		"weapons/neon_rivet/vo/firemode33.wav",
		"weapons/neon_rivet/vo/firemode34.wav",
		"weapons/neon_rivet/vo/firemode35.wav",
		"weapons/neon_rivet/vo/firemode36.wav",
		"weapons/neon_rivet/vo/firemode37.wav",
		"weapons/neon_rivet/vo/firemode38.wav",
		"weapons/neon_rivet/vo/firemode39.wav",
		"weapons/neon_rivet/vo/firemode40.wav",
		"weapons/neon_rivet/vo/firemode41.wav",
		"weapons/neon_rivet/vo/firemode42.wav",
		"weapons/neon_rivet/vo/firemode43.wav",
		"weapons/neon_rivet/vo/firemode44.wav",
		"weapons/neon_rivet/vo/firemode45.wav",
		"weapons/neon_rivet/vo/firemode46.wav",
		"weapons/neon_rivet/vo/firemode47.wav",
		"weapons/neon_rivet/vo/firemode48.wav",
		"weapons/neon_rivet/vo/firemode49.wav",
		"weapons/neon_rivet/vo/firemode50.wav"
 	},
})
sound.Add({
	name = 			"NEON_RIVET_INSPECT_VO",
	channel = 		CHAN_VOICE2,
	volume = 		1,
	sound = {
		"weapons/neon_rivet/vo/inspect1.wav",
		"weapons/neon_rivet/vo/inspect2.wav",
		"weapons/neon_rivet/vo/inspect3.wav",
		"weapons/neon_rivet/vo/inspect4.wav",
		"weapons/neon_rivet/vo/inspect5.wav",
		"weapons/neon_rivet/vo/inspect6.wav",
		"weapons/neon_rivet/vo/inspect7.wav",
		"weapons/neon_rivet/vo/inspect8.wav",
		"weapons/neon_rivet/vo/inspect9.wav",
		"weapons/neon_rivet/vo/inspect10.wav",
		"weapons/neon_rivet/vo/inspect11.wav",
		"weapons/neon_rivet/vo/inspect12.wav",
		"weapons/neon_rivet/vo/inspect13.wav",
		"weapons/neon_rivet/vo/inspect14.wav",
		"weapons/neon_rivet/vo/inspect15.wav",
		"weapons/neon_rivet/vo/inspect16.wav",
		"weapons/neon_rivet/vo/inspect17.wav",
		"weapons/neon_rivet/vo/inspect18.wav",
		"weapons/neon_rivet/vo/inspect19.wav",
		"weapons/neon_rivet/vo/inspect20.wav",
		"weapons/neon_rivet/vo/inspect21.wav",
		"weapons/neon_rivet/vo/inspect22.wav",
		"weapons/neon_rivet/vo/inspect23.wav",
		"weapons/neon_rivet/vo/inspect24.wav",
		"weapons/neon_rivet/vo/inspect25.wav",
		"weapons/neon_rivet/vo/inspect26.wav",
		"weapons/neon_rivet/vo/inspect27.wav",
		"weapons/neon_rivet/vo/inspect28.wav",
		"weapons/neon_rivet/vo/inspect29.wav",
		"weapons/neon_rivet/vo/inspect30.wav",
		"weapons/neon_rivet/vo/inspect31.wav",
		"weapons/neon_rivet/vo/inspect32.wav",
		"weapons/neon_rivet/vo/inspect33.wav",
		"weapons/neon_rivet/vo/inspect34.wav",
		"weapons/neon_rivet/vo/inspect35.wav",
		"weapons/neon_rivet/vo/inspect36.wav",
		"weapons/neon_rivet/vo/inspect37.wav",
		"weapons/neon_rivet/vo/inspect38.wav",
		"weapons/neon_rivet/vo/inspect39.wav",
		"weapons/neon_rivet/vo/inspect40.wav",
		"weapons/neon_rivet/vo/inspect41.wav",
		"weapons/neon_rivet/vo/inspect42.wav",
		"weapons/neon_rivet/vo/inspect43.wav",
		"weapons/neon_rivet/vo/inspect44.wav",
		"weapons/neon_rivet/vo/inspect45.wav",
		"weapons/neon_rivet/vo/inspect46.wav",
		"weapons/neon_rivet/vo/inspect47.wav",
		"weapons/neon_rivet/vo/inspect48.wav",
		"weapons/neon_rivet/vo/inspect49.wav",
		"weapons/neon_rivet/vo/inspect50.wav",
		"weapons/neon_rivet/vo/inspect51.wav",
		"weapons/neon_rivet/vo/inspect52.wav",
		"weapons/neon_rivet/vo/inspect53.wav",
		"weapons/neon_rivet/vo/inspect54.wav",
		"weapons/neon_rivet/vo/inspect55.wav",
		"weapons/neon_rivet/vo/inspect56.wav",
		"weapons/neon_rivet/vo/inspect57.wav",
		"weapons/neon_rivet/vo/inspect58.wav",
		"weapons/neon_rivet/vo/inspect59.wav",
		"weapons/neon_rivet/vo/inspect60.wav",
		"weapons/neon_rivet/vo/inspect61.wav",
		"weapons/neon_rivet/vo/inspect62.wav",
		"weapons/neon_rivet/vo/inspect63.wav",
		"weapons/neon_rivet/vo/inspect64.wav",
		"weapons/neon_rivet/vo/inspect65.wav",
		"weapons/neon_rivet/vo/inspect66.wav",
		"weapons/neon_rivet/vo/inspect68.wav",
		"weapons/neon_rivet/vo/inspect69.wav",
		"weapons/neon_rivet/vo/inspect70.wav",
		"weapons/neon_rivet/vo/inspect71.wav",
		"weapons/neon_rivet/vo/inspect72.wav",
		"weapons/neon_rivet/vo/inspect73.wav",
		"weapons/neon_rivet/vo/inspect74.wav",
		"weapons/neon_rivet/vo/inspect75.wav"
 	},
})
game.AddParticles( "particles/neon_rifle_tracer.pcf" )
game.AddParticles( "particles/neon_rifle_altfire.pcf" )
PrecacheParticleSystem( "neon_rifle_tracer" )
PrecacheParticleSystem( "neon_rifle_hit" )
PrecacheParticleSystem( "neon_rifle_muzzleflash" )
PrecacheParticleSystem( "neon_rifle_altfire_muzzleflash" )
game.AddDecal( "neon_rifle_decal",{"decals/blue_blaster_decal/shot1","decals/blue_blaster_decal/shot2","decals/blue_blaster_decal/shot3","decals/blue_blaster_decal/shot4","decals/blue_blaster_decal/shot5"})
game.AddDecal( "neon_rifle_big_decal",{"decals/blue_blaster_big_decal/shot1","decals/blue_blaster_big_decal/shot2","decals/blue_blaster_big_decal/shot3","decals/blue_blaster_big_decal/shot4","decals/blue_blaster_big_decal/shot5"})

