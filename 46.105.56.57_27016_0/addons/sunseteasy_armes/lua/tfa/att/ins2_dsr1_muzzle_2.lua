-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_dsr1_muzzle_2.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Muzzle Brake"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/r6s_muzzlebreak.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "DMUBREAK"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["dmuzzlebrake"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["dmuzzlebrake"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["Primary"] = {
    },
}
	
if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
