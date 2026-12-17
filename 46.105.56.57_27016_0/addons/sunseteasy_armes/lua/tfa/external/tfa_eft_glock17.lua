-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/tfa_eft_glock17.lua
local path = "weapons/glock/"
local pref = "TFA_EFT.GLOCK17"

TFA.AddFireSound(pref .. ".1", path .. "glock17_close.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "glock17_close_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", "weapons/glock/ak74_trigger_hammer.wav")
TFA.AddWeaponSound(pref .. ".Boltback", "weapons/glock/fiveseven_slider_in_fast.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", "weapons/glock/fiveseven_slider_out_fast.wav")
TFA.AddWeaponSound(pref .. ".Magout", "weapons/glock/fiveseven_mag_out.wav")
TFA.AddWeaponSound(pref .. ".Magin", "weapons/glock/fiveseven_mag_in.wav")
TFA.AddWeaponSound(pref .. ".Maghit", "weapons/glock/fiveseven_mag_rattle.wav")
TFA.AddWeaponSound(pref .. ".Firemode", "weapons/glock/fiveseven_mag_releasebutton.wav")
