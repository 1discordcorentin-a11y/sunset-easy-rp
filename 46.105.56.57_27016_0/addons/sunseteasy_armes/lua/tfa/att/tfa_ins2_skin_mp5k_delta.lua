-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/tfa_ins2_skin_mp5k_delta.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Delta"
ATTACHMENT.Description = {
	Color(255, 255, 255), "- We're 100% CHROME.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "CHROME"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/a_modkit_02_dm"
		},
		["suppressor"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_silencer_dm"
		}
	},
	["WElements"] = {
		["suppressor"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_w_sil_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_mp5k_dm"
	},
	["MaterialTable_W"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_w_mp5_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
