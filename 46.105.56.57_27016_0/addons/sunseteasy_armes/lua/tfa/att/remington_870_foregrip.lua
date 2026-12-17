-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/remington_870_foregrip.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Foregrip"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_grp.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "GRIP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["Animations"] = {
		["draw"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw"
		},
		["draw_first"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_ready"
		},
		["draw_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw_empty"
		},
		["shoot1"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire"
		},
		["shoot1_last"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire_last"
		},
		["shoot1_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_dryfire"
		},
		["reload"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_reload"
		},
		["reload_empty"] = function(wep, val)
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = "foregrip_reload_empty"

			if wep:CheckVMSequence("foregrip_reloadempty") then
				val.value = "foregrip_reloadempty"
			end

			return val, true
		end,
		["reload_shotgun_start"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_start"
		},
		["reload_shotgun_finish"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_end"
		},
		["idle"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_idle"
		},
		["idle_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_empty_idle"
		},
		["holster"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster"
		},
		["holster_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster_empty"
		},
		["rof"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fireselect"
		},
		["rof_is"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_iron_fireselect"
		}
	},
	["Primary"] = {
	},
	["HoldType"] = function(wep,stat)
		return "smg", true
	end,
	["SprintAnimation"] = {
		["in"] = function(wep,val)
			if not wep.SprintAnimation["in"] then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["in"] then
				val["type"] = wep.SprintAnimation_Grip["in"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["in"].value or "sprint_in_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["in"].value_empty or "sprint_in_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_in_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_in_grip_empty"
				end
			end
			return val, true, false
		end,
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["loop"] then
				val["type"] = wep.SprintAnimation_Grip["loop"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["loop"].value or "sprint_loop_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["loop"].value_empty or "sprint_loop_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_loop_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_loop_grip_empty"
				end
			end
			return val, true, false
		end,
		["out"] = function(wep,val)
			if not wep.SprintAnimation.out then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["out"] then
				val["type"] = wep.SprintAnimation_Grip["out"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["out"].value or "sprint_out_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["out"].value_empty or "sprint_out_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_out_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_out_grip_empty"
				end
			end
			return val, true, false
		end
	},
	["IronAnimation"] = {
		["shoot"] = function(wep,val)
			if not wep.IronAnimation.shoot then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
			if val.value then
				val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_1
			end
			if val.value_last then
				val["value_last"] = ACT_VM_PRIMARYATTACK_DEPLOYED_2
			end
			if val.value_empty then
				val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_3
			end
			return val, true, false
		end
	},
	["PumpAction"] = function(wep,val)
		val = table.Copy(val) or {}
		val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
		if val.value then
			val["value"] = ACT_VM_PULLBACK_LOW
		end
		if val.value_is then
			val["value_is"] = ACT_VM_PULLBACK_HIGH
		end
		return val, true, false
	end
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
