-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/warface_cheytac_m200_railed.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Railed handguard"
ATTACHMENT.ShortName   = "Railed"

ATTACHMENT.Icon        = "entities/warface_cheytac_m200_railed.png" 

ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Permet d'ajouter un laser", TFA.AttachmentColors["="], "Ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[2] = 1
	},
	
	["Bodygroups_W"] = {
		[2] = 1
	},
	
	["Primary"] = {
	},
	
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
