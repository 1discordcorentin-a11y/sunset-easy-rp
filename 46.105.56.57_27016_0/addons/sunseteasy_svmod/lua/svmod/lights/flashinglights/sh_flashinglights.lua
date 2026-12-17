-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/lights/flashinglights/sh_flashinglights.lua
-- @class SV_Vehicle
-- @shared

-- Gets the state of the vehicle's flashing lights.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetFlashingLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.FlashingLights
	end
	return self.SV_States.FlashingLights
end

-- Gets the state of the vehicle's siren (sound only).
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetSirenState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.Siren
	end
	return self.SV_States.Siren
end
