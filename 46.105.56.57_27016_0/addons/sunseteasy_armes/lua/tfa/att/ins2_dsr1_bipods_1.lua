-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_dsr1_bipods_1.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Bipods"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_ub_bipods.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "BIPODS1"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["bipods1"] = {
			["active"] = true
		},
	},
	["WElements"] = {
		["bipods1"] = {
			["active"] = true
		},
	},
	["Primary"] = {
		--["IronRecoilMultiplier"] = function(wep,stat) return stat * 0.1 end,
	},
	--["IronRecoilMultiplier"] = function(wep,stat) return stat * 0.4 end,
	--["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.2 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

