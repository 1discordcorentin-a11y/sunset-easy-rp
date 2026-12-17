-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/custom_ranger_fire.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dragon's Breath Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Fire damage",
	TFA.AttachmentColors["-"], "-60% projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_fire.png"
ATTACHMENT.ShortName = "FIRE"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["DamageType"] = function(wep,stat) return bit.bor( stat or 0, DMG_BURN ) end,
		["Damage"] = function(wep,stat) return stat * 0.4 end,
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
