-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ghost_l115a3_extented_magazine.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name      = "Extended Magazines"
ATTACHMENT.ShortName = "Ext Mag"

ATTACHMENT.Icon      = "entities/ghost_l115a3_extented_magazine.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "Extended Magazine To 10 Bullets", "Looks Cool",    
TFA.AttachmentColors["-"], "More Weight",   
}

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[6] = 1
	},
	
	["Bodygroups_W"] = {
		[2] = 1
	},
	
	["Primary"] = {
		["ClipSize"] = function(wep,stat) return stat + 5 end,
	    ["MoveSpeed"] = function(wep,stat) return stat * 0.98 end,
	    ["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.98 end,
	},
	
	["Animations"] = {
		["reload"] = {
		    ["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		    ["value"] = "ext_reload"
	    },
		
		["reload_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "ext_reload_empty"
		}
	},
}
	
function ATTACHMENT:Attach(wep)
	if not wep.IsFirstDeploy then
		wep:Unload()
	end
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
