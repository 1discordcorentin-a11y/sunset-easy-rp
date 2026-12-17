-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/asval_noel.lua
-- AS VAL "Noel" : sons (repris de la ARX-160) et icone de frag
local path = "weapons/asval_noel/"
local pref = "TFA_NOEL_ASVAL"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "weap_arx_fire.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "weap_arx_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "weap_dryfire_rifle.wav")
TFA.AddWeaponSound(pref .. ".Draw", path .. "wpfoly_arx_draw.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "wpfoly_arx_reload_chamber.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "wpfoly_arx_reload_clipout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "wpfoly_arx_reload_clipin.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "wpfoly_arx_reload_end.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "wpfoly_arx_reload_lift.wav")

