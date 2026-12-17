-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/tfa_ins2_ak103.lua
local path = "/weapons/ak103/"
local pref = "TFA_INS2.AK103"

TFA.AddFireSound(pref .. ".Fire", {path .. "fire.wav"}, true, ")")
TFA.AddFireSound(pref .. ".Fire_Suppressed", {path .. "fire_suppressed.wav"})

TFA.AddWeaponSound(pref .. ".Empty", path .. "empty.wav")

TFA.AddWeaponSound(pref .. ".Magout", path .. "magout.wav")
TFA.AddWeaponSound(pref .. ".MagoutRattle", path .. "MagoutRattle.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "magrelease.wav")

TFA.AddWeaponSound(pref .. ".Magin", path .. "magin.wav")
TFA.AddWeaponSound(pref .. ".Rattle", path .. "Rattle.wav")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "boltrelease.wav")

TFA.AddWeaponSound(pref .. ".ROF", path .. "rof.wav")
