-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/remington_870_nostock.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "No Stock"
ATTACHMENT.ShortName   = "Stock"

ATTACHMENT.Icon        = "entities/remington_870_nostock.png" 

ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[3] = 1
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
