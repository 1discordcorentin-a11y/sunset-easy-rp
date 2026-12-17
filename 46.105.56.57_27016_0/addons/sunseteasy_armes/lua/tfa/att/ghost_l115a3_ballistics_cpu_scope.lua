-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ghost_l115a3_ballistics_cpu_scope.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Base      = "ins2_scope_base"

ATTACHMENT.Name      = "Ballistics CPU Scope"
ATTACHMENT.ShortName = "CPU Scope"

ATTACHMENT.Icon      = "entities/ghost_l115a3_ballistics_cpu_scope.png" -- Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"

ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x12", TFA.AttachmentColors["="], "Ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["VElements"] = {
		["scope_ballistics_cpu"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "scope_idle",
			["ins2_sightanim_iron"] = "scope_zoom",
		}
	},
	
	["WElements"] = {
		["scope_ballistics_cpu"] = {
			["active"] = true
		}
	},
	
	["Secondary"] = {
		["ScopeZoom"] = function(wep, val) return 12 end
	},
	
	["INS2_SightVElement"] = "scope_ballistics_cpu",
	["INS2_SightSuffix"] = "CPU"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
