-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/ins2_arx160.lua
local path = "weapons/tfa_ins2/arx160/"
local pref = "TFA_INS2.ARX160"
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

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_arx160", "vgui/killicons/tfa_ins2_arx160", hudcolor)
end
