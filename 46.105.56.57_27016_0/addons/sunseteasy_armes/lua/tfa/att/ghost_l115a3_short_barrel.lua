-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ghost_l115a3_short_barrel.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name      = "Short Barrel"
ATTACHMENT.ShortName = "Short"

ATTACHMENT.Icon      = "entities/ghost_l115a3_short_barrel.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "+10% Fire Rate", "+5% Move Speed", "+5% Aim Move Speed", "Decreases Aim Time", "Increases Spread Recovery",  
TFA.AttachmentColors["-"], "-10% Damage", "-10% Range", "+10% Spread", "+5% Aim Spread", "Increases Recoil" 
}

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[5] = 1
	},
	
	["Bodygroups_W"] = {
		[1] = 1
	},
	
	["ViewModelBoneMods"] = {
		["A_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(-10, -0.0245, 0), angle = Angle(0, 180, 0) },
		["A_Suppressor"] = { scale = Vector(1.07, 1.07, 1.07), pos = Vector(-10, -0.0245, 0), angle = Angle(180, 0, 180) },
    },
	
    ["WorldModelBoneMods"] = {
		["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 10, 0), angle = Angle(0, 0, 0) },
	},
	
	["Primary"] = {
		["IronAccuracy"] = function(wep,stat) return stat * 1.05 end,
		["Spread"] = function(wep,stat) return stat * 1.1 end,
		["SpreadRecovery"] = function(wep,stat) return stat * 1.15 end,
		["RPM"] = function(wep,stat) return stat + 5 end,
		
		["Damage"] = function(wep,stat) return stat * 0.9 end,
		["Range"] = function(wep,stat) return stat * 0.9 end,
		["KickUp"] = function(wep,stat) return stat * 1.1 end,
		["KickDown"] = function(wep,stat) return stat * 1.05 end,
		["KickHorizontal"] = function(wep,stat) return stat * 1.05 end,
	},
	
	["MoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightTime"] = function(wep, val) return val * 0.9 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
