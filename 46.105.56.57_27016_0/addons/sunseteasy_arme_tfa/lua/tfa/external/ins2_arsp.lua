-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/external/ins2_arsp.lua
local path = "weapons/m16a4/"
local pref = "TFA_INS2.DDM4V5"

TFA.AddFireSound(pref .. ".1", path .. "m4a1_fp.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "m4a1_suppressed_fp.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "m4a1_empty.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "m16_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "m16_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "m16_magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "m16_magin.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "m4a1_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Maghitrelease", path .. "m16_maghitrelease.wav")              
TFA.AddWeaponSound(pref .. ".ROF", path .. "m4a1_fireselect.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "m16_hit.wav")

