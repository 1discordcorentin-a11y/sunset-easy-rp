-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/ins2_eftm4a1.lua
local path = "weapons/tfa_ins2/eftm4a1/"
local pref = "TFA_INS2.EFTM4A1"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "m4a1_fp.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "m4a1_suppressed_fp.wav", false, ")")

TFA.AddFireSound(pref .. ".LOOP.1", path .. "m4_fire_outdoor_loop.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.2", path .. "m4_fire_silenced_loop.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.TAIL.1", path .. "m4_fire_outdoor_loop_tail.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.TAIL.2", path .. "m4_fire_silenced_loop_tail.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "m4a1_empty.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "m4a1_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "m4a1_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "m4a1_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "m4a1_magout.wav")
TFA.AddWeaponSound(pref .. ".Magouttac", path .. "m4a1_magouttac.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "m4a1_magin.wav")
TFA.AddWeaponSound(pref .. ".Magintac", path .. "m4a1_magintac.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "m4a1_hit.wav")
