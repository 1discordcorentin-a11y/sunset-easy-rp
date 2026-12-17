-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/tfa_ins2_warface_amp_dsr1_nikke_d_sounds.lua
local hudcolor = Color(255, 80, 0, 191)
local path = "weapons/warface_amp_dsr1/"
local pref = "TFA_INS2.Warface_AMP_DSR1"


TFA.AddFireSound("TFA_INS2.nikke_d_fp.1", "weapons/warface_amp_dsr1/dsr1_d_fp2_l2.wav", true, ")" )


sound.Add( {
    name = "TFA_INS2.nikke_d_sp.1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = { 100 },
    sound = "weapons/warface_amp_dsr1/dsr1_d_suppressed_fp.wav"
} )

TFA.AddWeaponSound( pref .. ".BoltRelease", path .. "dsr1_boltforward.wav" )
TFA.AddWeaponSound( pref .. ".Boltback", path .. "dsr1_boltback.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "dsr1_boltup.wav" )
TFA.AddWeaponSound( pref .. ".BoltLatch", path .. "dsr1_boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Magrelease", path .. "dsr1_magrelease.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "dsr1_clipout.wav" )
TFA.AddWeaponSound( pref .. ".Magin", path .. "dsr1_clipin.wav" )

TFA.AddWeaponSound( pref .. ".Empty", path .. "dsr1_empty.wav" )


if killicon and killicon.Add then
	killicon.Add("tfa_ins2_warface_amp_dsr1_nikke_d", "vgui/killicons/tfa_ins2_warface_amp_dsr1", hudcolor)
end
