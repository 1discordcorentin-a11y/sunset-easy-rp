-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/lights/flashinglights/cl_flashinglights.lua
-- @class SVMOD
-- @clientside

-- Sets the state of the flashing lights of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the flashing lights, false to disable
function SVMOD:SetFlashingLightsState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetFlashingLightsState")
	net.WriteBool(value)
	net.SendToServer()
end

-- Sets the state of the siren (sound only) of the vehicle
-- driven by the player.
-- @tparam boolean value True to enable the siren, false to disable
function SVMOD:SetSirenState(value)
	local veh = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

	net.Start("SV_SetSirenState")
	net.WriteBool(value and true or false)
	net.SendToServer()
end

local function startFlashingSound(veh)
	if veh.SV_Data.Sounds.Siren and #veh.SV_Data.Sounds.Siren > 0 then
		-- SUNSET 25/09/2026 : arreter l'ancienne sirene avant d'en creer une autre,
		-- sinon elle tourne pour toujours (plus aucune reference pour l'arreter)
		if veh.SV_FlashingLightSound then
			veh.SV_FlashingLightSound:Stop()
		end

		veh.SV_FlashingLightSound = CreateSound(veh, "svmod/siren/" .. veh.SV_Data.Sounds.Siren .. ".wav")
		veh.SV_FlashingLightSound:SetSoundLevel(75)
		veh.SV_FlashingLightSound:Play()
		veh.SV_FlashingLightSound:ChangePitch(100, 0)
		timer.Simple(0.1, function()
			if veh.SV_FlashingLightSound then
				veh.SV_FlashingLightSound:ChangeVolume(SVMOD.CFG.Sounds.Siren, 0)
			end
		end)
	end
end

local function stopFlashingSound(veh)
	if veh.SV_FlashingLightSound then
		veh.SV_FlashingLightSound:Stop()
	end
end

net.Receive("SV_TurnFlashingLights", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	local state = net.ReadBool()

	-- Gyrophares (lumières uniquement) : le son de la sirène est géré
	-- séparément via SV_TurnFlashingSound.
	if state then
		veh.SV_States.FlashingLights = true
		veh:EmitSound("svmod/headlight/switch_on.wav")
	else
		veh.SV_States.FlashingLights = false
		veh:EmitSound("svmod/headlight/switch_off.wav")
	end
end)

-- SUNSET PERF 29/10/2026 : corps du message SV_TurnFlashingSound mis dans une fonction, pour
-- que cl_vehicles.lua applique de la meme facon l'etat publie en NW2 ("SV_Sirene").
function SVMOD:SV_EtatSirene(veh, state)
	-- Mémorise l'état sirène sur le siège conducteur (pour le toggle clavier)
	local driver = veh:SV_GetDriverSeat()
	if driver and driver.SV_States then
		driver.SV_States.Siren = state
	end

	if state then
		startFlashingSound(veh)
	else
		stopFlashingSound(veh)
	end
end

net.Receive("SV_TurnFlashingSound", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end

	SVMOD:SV_EtatSirene(veh, net.ReadBool())
end)

hook.Add("SV_UnloadVehicle", "SV_TurnOffFlashingLightsOnRemove", function(veh)
	stopFlashingSound(veh)
end)
