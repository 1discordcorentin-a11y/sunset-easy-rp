-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/r6s_h_barrel.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Heavy Barrel"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_br_heavy.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "HBRRL"

ATTACHMENT.WeaponTable = {
	["VElements"] = {	
		["Heavy Barrel"] = {
			["active"] = true
		}
	},
	["Primary"] = {
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

