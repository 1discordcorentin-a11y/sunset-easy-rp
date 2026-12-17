-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/horn/cl_horn.lua
-- @class SVMOD
-- @clientside

-- Sets the horn state of the vehicle driven by the player.
-- @tparam boolean result True for honking
function SVMOD:SetHornState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetHornState")
	net.WriteBool(value)
	net.SendToServer()
end

-- SUNSET PERF 29/10/2026 : corps du message SV_TurnHorn mis dans une fonction, pour que
-- cl_vehicles.lua applique de la meme facon l'etat publie en NW2 ("SV_Klaxon").
function SVMOD:SV_EtatKlaxon(Vehicle, State)
	if State then
		Vehicle.SV_States.Horn = true

		-- SUNSET 25/09/2026 : un 2e « klaxon on » (resynchro) ecrasait l'ancien son sans
		-- l'arreter -> klaxon bloque pour toujours
		if Vehicle.SV_HornSound then
			Vehicle.SV_HornSound:Stop()
		end

		Vehicle.SV_HornSound = CreateSound(Vehicle, "svmod/horn/" .. (Vehicle.SV_Data.Sounds.Horn or "normal") .. ".wav")
		Vehicle.SV_HornSound:SetSoundLevel(75)
		Vehicle.SV_HornSound:Play()
		Vehicle.SV_HornSound:ChangePitch(100, 0)
		timer.Simple(0.1, function()
			if Vehicle.SV_HornSound then
				Vehicle.SV_HornSound:ChangeVolume(SVMOD.CFG.Sounds.Horn * 2, 0)
			end
		end)

	else
		Vehicle.SV_States.Horn = false

		if Vehicle.SV_HornSound then
			Vehicle.SV_HornSound:Stop()
		end
	end
end

net.Receive("SV_TurnHorn", function()
	local Vehicle = net.ReadEntity()
	if not SVMOD:IsVehicle(Vehicle) then return end

	SVMOD:SV_EtatKlaxon(Vehicle, net.ReadBool())
end)

-- SUNSET 25/09/2026 : voiture supprimee en plein klaxon -> le son passait a l'entite
-- suivante qui reprend le meme numero (souvent l'arme d'un joueur)
hook.Add("SV_UnloadVehicle", "SV_StopHornOnRemove", function(veh)
	if veh.SV_HornSound then
		veh.SV_HornSound:Stop()
	end
	if veh.SV_TireBlowoutSound then
		veh.SV_TireBlowoutSound:Stop()
	end
end)
