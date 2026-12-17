-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/neon_rifle_ammo_counter.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Magazine display"
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Displays plasma levels in the tank"  }
ATTACHMENT.Icon = "entities/neon_rifle_display.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "AMMO"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["reserve_ammo"] = {
			["active"] = false
		},
		["reserve_ammo_alt"] = {
			["active"] = true
		}
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

