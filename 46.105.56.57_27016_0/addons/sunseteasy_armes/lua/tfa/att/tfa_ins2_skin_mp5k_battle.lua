-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/tfa_ins2_skin_mp5k_battle.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Battle Hardened"
ATTACHMENT.Description = {
	Color(255, 255, 255), "- We're 100% BATTLE HARDENED.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "HARD"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwbattle/weapon_mp5k_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
