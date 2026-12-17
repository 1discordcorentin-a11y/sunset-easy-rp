-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/vehicles/cl_vehicles.lua
game.AddParticles("particles/fire_01.pcf")
PrecacheParticleSystem("smoke_small_01")

hook.Add("InitPostEntity", "SV_InitializeCS", function()
	SVMOD.ShortcutTime = CurTime()
end)

net.Receive("SV_PlayerEnteredVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerEnteredVehicle", LocalPlayer(), veh)
end)

net.Receive("SV_PlayerLeaveVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerLeaveVehicle", LocalPlayer(), veh)
end)

-- SUNSET PERF 29/10/2026 : capture du 28/10 (85 joueurs) : SV_GetVehicleStates recu 49 fois/s
-- (0,065 ms/tick et 47 Ko/s de dechets cote serveur, 2 messages renvoyes a chaque fois), presque
-- tout venant de NotifyShouldTransmit plus bas. Le serveur publie maintenant klaxon et sirene
-- en NW2 sur la voiture ("SV_Klaxon", "SV_Sirene") : on les lit ici, sans aller-retour.
-- Ancien serveur (pas de drapeau SV_KlaxonNW2 / SV_SireneNW2) ou cl_horn / cl_flashinglights
-- pas encore recharges : on redemande au serveur comme avant.
local function sonsParNW2()
	return SVMOD.SV_EtatKlaxon and SVMOD.SV_EtatSirene and GetGlobal2Bool("SV_KlaxonNW2") and GetGlobal2Bool("SV_SireneNW2")
end

-- Un changement de NW2 qui arrive apres le retour de la voiture dans la vue : on l'applique
-- s'il differe de ce qu'on a (en temps normal le message SV_TurnHorn / SV_TurnFlashingSound
-- est arrive avant et il n'y a rien a faire). Voiture hors de vue : rien, NotifyShouldTransmit
-- lira la valeur a son retour.
local function proxyKlaxon(veh, _, _, new)
	if veh:IsDormant() or not sonsParNW2() or not SVMOD:IsVehicle(veh) then return end

	new = new and true or false
	if (veh.SV_States.Horn and true or false) ~= new then
		SVMOD:SV_EtatKlaxon(veh, new)
	end
end

local function proxySirene(veh, _, _, new)
	if veh:IsDormant() or not sonsParNW2() or not SVMOD:IsVehicle(veh) then return end

	new = new and true or false
	if (veh.SV_States.Siren and true or false) ~= new then
		SVMOD:SV_EtatSirene(veh, new)
	end
end

local function suivreSons(veh)
	veh:SetNW2VarProxy("SV_Klaxon", proxyKlaxon)
	veh:SetNW2VarProxy("SV_Sirene", proxySirene)
end

hook.Add("SV_LoadVehicle", "SV_GetVehicleStates", function(veh)
	suivreSons(veh)

	net.Start("SV_GetVehicleStates")
	net.WriteEntity(veh)
	net.WriteBool(false)
	net.SendToServer()
end)

-- Lua refresh : voitures deja chargees
for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
	if SVMOD:IsVehicle(veh) and veh.SV_Data then
		suivreSons(veh)
	end
end

-- SUNSET 25/09/2026 : klaxon / sirene bloques. Leurs ordres on/off partent en SendPVS :
-- une voiture qui sort de notre vue en klaxonnant ne nous envoie jamais le « off », et le
-- son restait en boucle la ou on l'avait vue pour la derniere fois. On coupe donc ces sons
-- quand la voiture sort de notre vue, et on redemande leur etat quand elle revient.
hook.Add("NotifyShouldTransmit", "SV_SonsHorsDeVue", function(veh, visible)
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

	if not visible then
		if veh.SV_HornSound then veh.SV_HornSound:Stop() end
		if veh.SV_FlashingLightSound then veh.SV_FlashingLightSound:Stop() end
		return
	end

	-- SUNSET PERF 29/10/2026 : meme effet que la reponse du serveur (klaxon et sirene, allumes
	-- ou eteints), sans attendre l'aller-retour
	if sonsParNW2() then
		SVMOD:SV_EtatKlaxon(veh, veh:GetNW2Bool("SV_Klaxon"))
		SVMOD:SV_EtatSirene(veh, veh:GetNW2Bool("SV_Sirene"))
		return
	end

	net.Start("SV_GetVehicleStates")
	net.WriteEntity(veh)
	net.WriteBool(true) -- sons seulement (klaxon + sirene, etat on OU off)
	net.SendToServer()
end)
