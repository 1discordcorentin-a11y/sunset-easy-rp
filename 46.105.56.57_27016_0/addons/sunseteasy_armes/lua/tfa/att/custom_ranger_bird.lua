-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/custom_ranger_bird.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Birdshot Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Shoot 3x as many projectiles",
	TFA.AttachmentColors["-"], "-95% projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_bird.png"
ATTACHMENT.ShortName = "BIRD"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["NumShots"] = function(wep,stat) return stat * 3, true end,
		["Damage"] = function(wep,stat) return stat * 0.05 end,
		["Force"] = function(wep,stat) return 0 end,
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
