-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/x400.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "X400 tactical flashlight"
ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "50% lower base spread"
}
ATTACHMENT.Icon = "entities/eft_x400.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "X400"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
        [2] =  1
    },
	["Primary"] = {
		["Spread"] = function(wep,stat) return math.max( stat * 0.5, stat - 0.01 ) end
	},
	["LaserSightAttachment"] = function(wep,stat) return wep.LaserSightModAttachment end,
	["LaserSightAttachmentWorld"] = function(wep,stat) return wep.LaserSightModAttachmentWorld or wep.LaserSightModAttachment end,
	["FlashlightAttachment"] = 1,
	["FlashlightDistance"] = 12 * 140,
	["FlashlightBrightness"] = 9.5,
	["FlashlightFOV"] = 55,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
