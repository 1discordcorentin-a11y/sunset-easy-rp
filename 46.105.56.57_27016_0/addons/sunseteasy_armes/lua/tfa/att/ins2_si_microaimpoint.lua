-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_si_microaimpoint.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Micro Aimpoint"

ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/microaimpoint.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "Micro"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["sight_microaimpoint"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "idle",
			["ins2_sightanim_iron"] = "zoom",
		},
		["sights_folded"] = {
			["active"] = false
		},
		["sight_microaimpoint_lens"] = {
			["active"] = true
		}
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_MAIM or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_MAIM or val end,
	["Secondary"] = {
	},
	["INS2_SightVElement"] = "sight_microaimpoint",
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

