-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/shortcuts/sh_shortcuts.lua
-- Une "voiture de police" = un véhicule équipé de gyrophares ELS.
-- Sur ces véhicules, le clic gauche pilote les gyrophares et le clic droit
-- la sirène (au lieu des clignotants).
local function isPoliceCar(veh)
	return veh.SV_Data and veh.SV_Data.FlashingLights and #veh.SV_Data.FlashingLights > 0
end

SVMOD.Shortcuts = {
	{
		Name = "svmod.shortcuts.honking",
		DefaultKey = KEY_R,
		Key = KEY_R,
		BypassTimer = true,
		PressedFunction = function(veh)
			SVMOD:SetHornState(true)
		end,
		ReleasedFunction = function(veh)
			SVMOD:SetHornState(false)
		end
	},
	{
		Name = "svmod.shortcuts.lock",
		DefaultKey = KEY_N,
		Key = KEY_N,
		ReleasedFunction = function(veh)
			if SVMOD.SV_PlayerKickedFromSeat then
				SVMOD.SV_PlayerKickedFromSeat = nil
			else
				SVMOD:SwitchLockState()
			end
		end
	},
	{
		Name = "svmod.shortcuts.left_blinkers",
		DefaultKey = MOUSE_LEFT,
		Key = MOUSE_LEFT,
		PressedFunction = function(veh)
			if isPoliceCar(veh) then
				-- Voiture de police : gyrophares (lumières)
				SVMOD:SetFlashingLightsState(not veh:SV_GetFlashingLightsState())
			elseif veh:SV_GetLeftBlinkerState() then
				SVMOD:SetLeftBlinkerState(false)
			else
				SVMOD:SetLeftBlinkerState(true)
			end
		end
	},
	{
		Name = "svmod.shortcuts.right_blinkers",
		DefaultKey = MOUSE_RIGHT,
		Key = MOUSE_RIGHT,
		PressedFunction = function(veh)
			if isPoliceCar(veh) then
				-- Voiture de police : sirène (son)
				SVMOD:SetSirenState(not veh:SV_GetSirenState())
			elseif veh:SV_GetRightBlinkerState() then
				SVMOD:SetRightBlinkerState(false)
			else
				SVMOD:SetRightBlinkerState(true)
			end
		end
	},
	{
		Name = "svmod.shortcuts.hazard",
		DefaultKey = KEY_COMMA,
		Key = KEY_COMMA,
		PressedFunction = function(veh)
			if veh:SV_GetHazardLightsState() then
				SVMOD:SetHazardLightsState(false)
			else
				SVMOD:SetHazardLightsState(true)
			end
		end
	}
}
