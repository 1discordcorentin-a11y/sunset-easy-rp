-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_br_deagle_comp.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Muzzle Brake"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_br_comp.png"
ATTACHMENT.ShortName = "COMP"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		["Barrel_Ext"] = 1
	},
	["Bodygroups_W"] = {
		["Barrel_Ext"] = 1
	},
	["Primary"] = {

	},
	["MuzzleFlashEffect"] = "tfa_muzzleflash_revolver",
	["MuzzleAttachmentMod"] = function(wep, stat) return wep.MuzzleAttachmentComp or stat end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

