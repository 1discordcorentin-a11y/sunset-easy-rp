-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_dsr1_flashhider_2.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Flash Hider"
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Cache la flamme du tir", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/r6s_flashhider.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "DFLHIDER"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["dflashhider"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["dflashhider"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["MuzzleAttachmentMod"] = 1,--Muzzle flash attachment
	["MuzzleFlashEffect"] = "tfa_muzzleflash_silenced",
		["Primary"] = {
    },
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
