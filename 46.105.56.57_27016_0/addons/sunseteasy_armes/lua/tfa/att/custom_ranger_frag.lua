-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/custom_ranger_frag.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Explosive Slug Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["-"], "Shoot a single projectile",
	TFA.AttachmentColors["+"], "Explosive damage",
	TFA.AttachmentColors["+"], "2x projectile damage",
	TFA.AttachmentColors["-"], "Reduced effective range",
}
ATTACHMENT.Icon = "entities/custom_ranger_frag.png"
ATTACHMENT.ShortName = "FRAG"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["DamageType"] = function(wep,stat) return bit.bor( stat or 0, DMG_BLAST ) end,
		["Damage"] = function(wep,stat) return stat * 2 end,
		["NumShots"] = function( wep, stat ) return 1, true end,
		["Force"] = function(wep,stat) return 50 end,
		["Spread"] = function(wep,stat) return stat * 0.7 end,
		["IronAccuracy"] = function(wep,stat) return stat * 0.4 end,
		["Range"] = function( wep, stat ) return stat * 0.5 end
	},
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
