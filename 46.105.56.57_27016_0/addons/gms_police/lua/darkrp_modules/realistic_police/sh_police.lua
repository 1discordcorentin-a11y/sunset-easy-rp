-- oink.industries
-- lua source: addons/gms_police/lua/darkrp_modules/realistic_police/sh_police.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

if Realistic_Police.DefaultJob then 
	TEAM_CAMERAREPAIRER = DarkRP.createJob("Réparateur de caméra", {
		color =  Color(252, 133, 0),
		model = {"models/player/odessa.mdl"},
		description = [[Réparez les caméras de surveillance de la police.
Une caméra casse quand on lui tire dessus, et des pannes surviennent aussi au hasard.
Les caméras cassées apparaissent sur votre écran : rejoignez-les et faites clic gauche dessus avec l'outil de réparation.
Vous restez immobile 10 secondes, puis touchez 200€ par caméra.
Changer d'arme annule la réparation.]],
		weapons = {"weapon_rpt_wrench"},
		command = "camerarepairer",
		max = 2,
		salary = 45,
		admin = 0,
		vote = false,
		hasLicense = false
	})
end 
