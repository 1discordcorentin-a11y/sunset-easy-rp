-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/custom_ranger.lua
local path = "weapons/tfa_custom/ranger/"
local pref = "TFA_CUSTOM_RANGER"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", {path .. "12g-1.wav", path .. "12g-2.wav", path .. "12g-3.wav"}, true, ")")

TFA.AddWeaponSound(pref .. ".Draw", path .. "uni_weapon_draw_05.wav")
TFA.AddWeaponSound(pref .. ".Holster", path .. "uni_pistol_holster_04.wav")

TFA.AddWeaponSound(pref .. ".Open", path .. "700N-Open.wav")
TFA.AddWeaponSound(pref .. ".Eject", path .. "700N-Eject.wav")
TFA.AddWeaponSound(pref .. ".Shell1", path .. "700N-Shell1.wav")
TFA.AddWeaponSound(pref .. ".Shell2", path .. "700N-Shell2.wav")
TFA.AddWeaponSound(pref .. ".Close", path .. "700N-Close.wav")

TFA.AddWeaponSound(pref .. ".Inspect", path .. "uni_lean_out_04.wav")

TFA.AddWeaponSound(pref .. ".IronIn", path .. "uni_lean_in_01.wav")
TFA.AddWeaponSound(pref .. ".IronOut", path .. "uni_lean_out_04.wav")

--TFA.AddWeaponSound(pref .. ".", path .. ".wav")

if killicon and killicon.Add then
	killicon.Add("tfa_custom_ranger", "vgui/killicons/tfa_custom_ranger", hudcolor)
end

