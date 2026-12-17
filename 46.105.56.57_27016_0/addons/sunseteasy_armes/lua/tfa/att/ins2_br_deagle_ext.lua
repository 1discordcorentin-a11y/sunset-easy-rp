-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_br_deagle_ext.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Long Barrel"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_br_ext.png"
ATTACHMENT.ShortName = "LONG"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		["Barrel"] = 1
	},
	["Bodygroups_W"] = {
		["Barrel"] = 1
	},
	["Primary"] = {


	},
	["MuzzleAttachmentMod"] = function(wep, stat) return wep.MuzzleAttachmentExt or stat end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

