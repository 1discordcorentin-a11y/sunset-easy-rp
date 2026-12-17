-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/custom_ranger_slug.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Slug Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["-"], "Shoot a single projectile",
	TFA.AttachmentColors["+"], "Increased range and accuracy",
	TFA.AttachmentColors["+"], "4x projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_slug.png"
ATTACHMENT.ShortName = "SLUG"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["NumShots"] = function( wep, stat ) return 1, true end,
		["Damage"] = function(wep,stat) return stat * 4 end,
		["Spread"] = function(wep,stat) return stat * 0.5 end,
		["IronAccuracy"] = function(wep,stat) return stat * 0.3 end,
		["Range"] = function( wep, stat ) return stat * 1.5 end
	}
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
