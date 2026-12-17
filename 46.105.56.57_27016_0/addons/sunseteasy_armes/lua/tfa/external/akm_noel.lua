-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/akm_noel.lua
-- AKM "Noel" : sons de l'AKM INS2 ([TF][AT] AKM), copies dans sound/weapons/akm_noel/
local path = "weapons/akm_noel/"
local pref = "TFA_NOEL_AKM"

-- tirs (memes reglages que l'AKM d'origine)
local function AjouterTir(nom, fichier, niveau)
	sound.Add({name = pref .. "." .. nom, channel = CHAN_WEAPON, level = niveau, pitch = 100, sound = ")" .. path .. fichier})
end

AjouterTir("FireLoop", "ak12_loop5.wav", 140)
AjouterTir("FireLoop_Tail", "ak12_tail2.wav", 140)
AjouterTir("Semi", "ak12_semi.wav", 140)

AjouterTir("FireLoop_Silenced", "ak12_silenced.wav", 120)
AjouterTir("FireLoop_Silenced_Tail", "ak12_silenced_loop.wav", 120)
AjouterTir("Semi_Silenced", "ak12_silenced_semi.wav", 120)

-- manipulation : les animations du modele (c_akm_noel.mdl) appellent les noms TFA_INS2.AKM.*,
-- enregistres ici seulement si l'AKM d'origine ne les a pas deja definis
local manip = {
	Boltback = "handling/ak74_boltback.wav",
	Boltrelease = "handling/ak74_boltrelease.wav",
	Empty = "handling/ak74_empty.wav",
	MagRelease = "handling/ak74_magrelease.wav",
	Magin = "handling/ak74_magin.wav",
	Magout = "handling/ak74_magout.wav",
	MagoutRattle = "handling/ak74_magout_rattle.wav",
	ROF = {"handling/ak74_fireselect_1.wav", "handling/ak74_fireselect_2.wav"},
	Rattle = "handling/ak74_rattle.wav",
}

for nom, fichier in pairs(manip) do
	local snd

	if istable(fichier) then
		snd = {}

		for i = 1, #fichier do
			snd[i] = path .. fichier[i]
		end
	else
		snd = path .. fichier
	end

	TFA.AddWeaponSound(pref .. "." .. nom, snd)

	if not sound.GetProperties("TFA_INS2.AKM." .. nom) then
		TFA.AddWeaponSound("TFA_INS2.AKM." .. nom, snd)
	end
end

