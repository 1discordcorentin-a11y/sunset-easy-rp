-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/usp_noel.lua
-- USP "Noel" : sons de l'USP Match ([TFA][AT] USP Match), copies dans sound/weapons/usp_noel/
local path = "weapons/usp_noel/"
local pref = "TFA_NOEL_USP"

-- tirs
local function AjouterTir(nom, fichier, niveau)
	sound.Add({name = pref .. "." .. nom, channel = CHAN_WEAPON, level = niveau, pitch = 100, sound = ")" .. path .. fichier})
end
AjouterTir("Pew", "m45_fp.wav", 140)
AjouterTir("Pew_Silenced", "m45_suppressed_fp.wav", 120)

-- manipulation : noms appeles par les animations du modele (c_usp_noel.mdl), enregistres ici
-- seulement si l'addon USP d'origine (ou une autre arme FML) ne les a pas deja definis
local manip = {
	["Weapon_MP9_FML.Out"] = "tmp_out.wav",
	["Weapon_MP9_FML.Out2"] = "tmp_out2.wav",
	["Weapon_MP9_FML.In"] = "tmp_clipin1.wav",
	["Weapon_MP9_FML.In1"] = "tmp_clipin1.wav",
	["Weapon_MP9_FML.In2"] = "tmp_clipin2.wav",
	["Weapon_MP9_FML.Lift"] = "tmp_cliplift.wav",
	["Weapon_MP9_FML.Bolt1"] = "tmp_bolt1.wav",
	["Weapon_MP9_FML.Bolt2"] = "tmp_bolt2.wav",
	["Weapon_MP9_FML.Draw"] = "tmp_deploy.wav",
	["M4A1.Draw"] = "tmp_deploy.wav",
	["Weapon_G36C_FML.Handle"] = "tmp_cliplift.wav"
}
for nom, fichier in pairs(manip) do
	if not sound.GetProperties(nom) then TFA.AddWeaponSound(nom, path .. fichier) end
end

