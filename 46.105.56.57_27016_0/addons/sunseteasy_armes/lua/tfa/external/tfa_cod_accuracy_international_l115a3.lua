-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/tfa_cod_accuracy_international_l115a3.lua
local path = "weapons/l115a3/"
local pref = "TFA_CUSTOMS.L115A3"

TFA.AddFireSound(pref .. ".Fire", path .. "fire.wav", true, ")")
TFA.AddFireSound( pref .. ".Fire_Suppressed", { path .. "fire_suppressed.wav" })

TFA.AddWeaponSound( pref .. ".Draw", path .. "deploy.wav")

TFA.AddWeaponSound( pref .. ".Boltback", path .. "boltpull.wav" )
TFA.AddWeaponSound( pref .. ".Boltrelease", path .. "boltpush.wav" )
TFA.AddWeaponSound( pref .. ".Boltup", path .. "boltup.wav" )
TFA.AddWeaponSound( pref .. ".Boltdown", path .. "boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Cloth", path .. "cloth.wav" )

--TFA.AddWeaponSound( pref .. ".Magrelease", path .. "magout.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "magout_2.wav" )
TFA.AddWeaponSound( pref .. ".Magin1", path .. "magin_5.wav" )
--TFA.AddWeaponSound( pref .. ".Magin2", path .. "magin_.wav" )
