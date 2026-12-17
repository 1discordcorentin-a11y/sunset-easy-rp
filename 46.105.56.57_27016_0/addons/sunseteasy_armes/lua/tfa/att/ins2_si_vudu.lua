-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_si_vudu.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Vudu Scope"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x8,7", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_si_vudu.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "VUDU"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_vudu"] = {
			["active"] = true,
			["ins2_sightanim_idle"] = "scope_idle",
			["ins2_sightanim_iron"] = "scope_zoom",
		}
	},
	["WElements"] = {
		["scope_vudu"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function(wep, val) return 8.7 end
	},
	["INS2_SightVElement"] = "scope_vudu",
	["INS2_SightSuffix"] = "VUDU"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
