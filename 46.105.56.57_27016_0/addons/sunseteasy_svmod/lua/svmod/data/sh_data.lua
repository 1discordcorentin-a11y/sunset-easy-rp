-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/data/sh_data.lua
-- @class SVMOD
-- @shared

local function getDataPath(model)
	return "svmod/" .. string.Replace(model, "/", "_") .. ".txt"
end

-- Gets the data of a vehicle.
-- @tparam string model Vehicle model
-- @treturn table Data of a vehicle
-- @internal
function SVMOD:GetData(model)
	if self.Data then
		return self.Data[string.lower(model)]
	end
	return nil
end

-- Updates vehicle data. SVMod will contact the web server
-- to get the latest releases.
-- @tparam function callback Function callback
-- @internal
function SVMOD:Data_Update(fun)
	self.Data = {}

	if not file.IsDir("svmod", "DATA") then
		file.CreateDir("svmod")
	end

	local vehicles = {}
	for _, veh in ipairs(SVMOD:GetVehicleList()) do
		local filePath = getDataPath(veh.Model)

		local CRC = ""
		if file.Exists(filePath, "DATA") then
			CRC = util.CRC(file.Read(filePath, "DATA"))
		end
		table.insert(vehicles, {
			model = veh.Model,
			crc = CRC
		})
	end

	HTTP({
		url = "https://api.svmod.com/get_vehicles_new.php",
		method = "POST",
		body = util.TableToJSON({
			version = SVMOD.FCFG.DataVersion,
			enterpriseID = SVMOD.CFG.Contributor.EnterpriseID,
			vehicles = vehicles
		}),
		success = function(code, body)
			if code == 200 then
				local createdCount = 0
				local updatedCount = 0

				local JSON = util.JSONToTable(body)

				for _, veh in pairs(JSON) do
					local filePath = getDataPath(string.lower(veh["model"]))

					if file.Exists(filePath, "DATA") then
						updatedCount = updatedCount + 1
					else
						createdCount = createdCount + 1
					end

					file.Write(filePath, veh["json"])
				end

				SVMOD.VehicleDataUpdateTime = os.time()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Updater: " .. createdCount .. " added vehicle" .. self:AddPlurial(createdCount) .. ", " .. updatedCount .. " updated vehicle" .. self:AddPlurial(updatedCount) .. ".")
			else
				SVMOD:PrintConsole(SVMOD.LOG.Alert, "Updater: server responding with code " .. code .. ".")
			end

			self:Data_Load(fun)
		end,
		failed = function()
			SVMOD:PrintConsole(SVMOD.LOG.Alert, "Updater: server not responding.")

			self:Data_Load(fun)
		end
	})
end

local function temp_angleToAngles(x)
	for k, v in pairs(x) do
		if istable(v) then
			temp_angleToAngles(v)
		elseif k == "Angle" then
			x["Angles"] = v
			x[k] = nil
		end
	end
end
--
--local function temp_fuelpump(data)
--	if data.Fuel.GasTank.Angles then
--		local pos = data.Fuel.GasTank.Position
--		local ang = data.Fuel.GasTank.Angles
--
--		if data.Fuel.GasolinePistol then
--			data.Fuel.GasTank = {
--				{
--					GasHole = {
--						Position = pos,
--						Angles = ang
--					},
--					GasolinePistol = {
--						Position = data.Fuel.GasolinePistol.Position,
--						Angles = data.Fuel.GasolinePistol.Angles
--					}
--				}
--			}
--		else
--			data.Fuel.GasTank = {
--				{
--					GasHole = {
--						Position = pos,
--						Angles = ang
--					}
--				}
--			}
--		end
--	end
--end

local function temp_partType(data)
	for _, part in ipairs(data.Parts) do
		if not part.Type then
			part.Type = "engine"
		end
	end
end

-- Loads vehicle data.
-- @tparam function callback Function callback
-- @internal
function SVMOD:Data_Load(fun)
	for _, veh in ipairs(SVMOD:GetVehicleList()) do
		local model = string.lower(veh.Model)
		if file.Exists(getDataPath(model), "DATA") then
			local JSON = util.JSONToTable(file.Read(getDataPath(model), "DATA"))

			temp_angleToAngles(JSON)
			--temp_fuelpump(JSON)
			temp_partType(JSON)

			local checkResult = SVMOD:Data_Check(JSON)
			if checkResult == nil then
				self.Data[model] = JSON
			else
				SVMOD:PrintConsole(SVMOD.LOG.Alert, veh.Model .. " cannot be loaded, syntax error on " .. checkResult)
			end
		end
	end

	local importedCount = table.Count(self.Data)
	local incompatibleCount = table.Count(SVMOD:GetVehicleList()) - importedCount

	SVMOD:PrintConsole(SVMOD.LOG.Info, "Loader: " .. importedCount .. " loaded vehicle" .. self:AddPlurial(importedCount) .. ", " .. incompatibleCount .. " incompatible vehicle" .. self:AddPlurial(incompatibleCount) .. ".")

	-- Sunset : demande au serveur les configs qui manquent au joueur (voir la fin du fichier)
	if CLIENT and self.Sync_Demander then
		self:Sync_Demander()
	end

	if fun then
		fun()
	end
end

-- =====================================================================
-- Sunset (10/12/2026) : envoi des configs du serveur aux joueurs.
-- SVMod ne charge que les configs du data/svmod de chaque PC et celles
-- du site api.svmod.com (véhicules envoyés avec l'éditeur en jeu). Une
-- config posée à la main dans le data/svmod du serveur (véhicules de
-- police portés de GTA) n'arrivait donc jamais chez les joueurs : ni
-- gyrophares ni places passager pour eux.
-- Le serveur envoie la liste de ses configs avec leur CRC ; le joueur
-- demande celles qui lui manquent ou qui diffèrent, les écrit dans son
-- data/svmod et les charge tout de suite, sans reconnexion.
-- =====================================================================

local SYNC_MAX_OCTETS = 60000 -- une config compressée par message net
local SYNC_DELAI = 5 -- secondes minimum entre deux demandes d'un joueur

if SERVER then
	util.AddNetworkString("SV_Sunset_SyncListe")
	util.AddNetworkString("SV_Sunset_SyncDemande")
	util.AddNetworkString("SV_Sunset_SyncFichier")

	local cache, cacheDate = {}, -math.huge

	-- Sunset (10/12/2026) : une config posée dans le data/svmod du serveur
	-- après le démarrage (ex. Lamborghini Sterrato, qui n'en avait pas et
	-- était donc invincible) est chargée ici, sans redémarrage. Les voitures
	-- de ce modèle déjà sorties la prennent tout de suite.
	local function chargerNouvellesConfigs()
		if not SVMOD.Data then return end

		for _, v in ipairs(SVMOD:GetVehicleList()) do
			local model = string.lower(v.Model or "")
			if model ~= "" and not SVMOD.Data[model] and file.Exists(getDataPath(model), "DATA") then
				local JSON = util.JSONToTable(file.Read(getDataPath(model), "DATA") or "")
				if JSON then
					temp_angleToAngles(JSON)
					temp_partType(JSON)

					if SVMOD:Data_Check(JSON) == nil then
						SVMOD.Data[model] = JSON
						SVMOD:PrintConsole(SVMOD.LOG.Info, "Nouvelle config chargée : " .. model)

						for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
							if IsValid(veh) and not veh.SV_Data and string.lower(veh:GetModel()) == model then
								SVMOD:LoadVehicle(veh)
							end
						end
					end
				end
			end
		end
	end

	-- Sunset (15/12/2026) : model -> { crc, data } déjà compressé (data = false : trop gros pour un
	-- message). Recompresser les 72 configs à chaque arrivée d'un joueur bloquait le serveur ~34 ms ;
	-- une config n'est plus compressée que si son contenu a changé.
	local compresse = {}

	-- model -> { crc, data compressée }, relu au plus une fois par minute
	local function configsServeur()
		if SysTime() - cacheDate < 60 then
			return cache
		end

		chargerNouvellesConfigs()

		cache = {}
		for model, _ in pairs(SVMOD.Data or {}) do
			local contenu = file.Read(getDataPath(model), "DATA")
			if contenu then
				local crc = util.CRC(contenu)
				local c = compresse[model]
				if not c or c.crc ~= crc then
					local data = util.Compress(contenu)
					c = { crc = crc, data = data and #data <= SYNC_MAX_OCTETS and data or false }
					compresse[model] = c
				end
				if c.data then
					cache[model] = c
				end
			end
		end
		cacheDate = SysTime()

		return cache
	end

	local function tropTot(ply, cle)
		local maintenant = SysTime()
		if ply[cle] and maintenant - ply[cle] < SYNC_DELAI then
			return true
		end
		ply[cle] = maintenant
		return false
	end

	net.Receive("SV_Sunset_SyncListe", function(_, ply)
		if tropTot(ply, "SV_SunsetSyncListe") then return end

		local configs = configsServeur()

		net.Start("SV_Sunset_SyncListe")
		net.WriteUInt(table.Count(configs), 16)
		for model, c in pairs(configs) do
			net.WriteString(model)
			net.WriteString(c.crc)
		end
		net.Send(ply)
	end)

	net.Receive("SV_Sunset_SyncDemande", function(_, ply)
		if tropTot(ply, "SV_SunsetSyncDemande") then return end

		local configs = configsServeur()
		local n = math.min(net.ReadUInt(16), 1000)

		local envoi = 0
		for _ = 1, n do
			local model = net.ReadString()
			local c = configs[model]
			if c then
				envoi = envoi + 1
				-- un fichier toutes les 0,05 s pour ne pas saturer le joueur
				timer.Simple(envoi * 0.05, function()
					if not IsValid(ply) then return end

					net.Start("SV_Sunset_SyncFichier")
					net.WriteString(model)
					net.WriteUInt(#c.data, 16)
					net.WriteData(c.data, #c.data)
					net.Send(ply)
				end)
			end
		end
	end)
else -- CLIENT
	function SVMOD:Sync_Demander()
		net.Start("SV_Sunset_SyncListe")
		net.SendToServer()
	end

	net.Receive("SV_Sunset_SyncListe", function()
		local manquants = {}

		for _ = 1, net.ReadUInt(16) do
			local model = net.ReadString()
			local crc = net.ReadString()

			local chemin = getDataPath(model)
			local crcLocal = ""
			if file.Exists(chemin, "DATA") then
				crcLocal = util.CRC(file.Read(chemin, "DATA") or "")
			end

			if crcLocal ~= crc then
				table.insert(manquants, model)
			end
		end

		if #manquants == 0 then return end

		net.Start("SV_Sunset_SyncDemande")
		net.WriteUInt(#manquants, 16)
		for _, model in ipairs(manquants) do
			net.WriteString(model)
		end
		net.SendToServer()
	end)

	net.Receive("SV_Sunset_SyncFichier", function()
		local model = string.lower(net.ReadString())
		local taille = net.ReadUInt(16)
		local contenu = util.Decompress(net.ReadData(taille))

		if not contenu or not SVMOD.Data then return end

		local JSON = util.JSONToTable(contenu)
		if not JSON then return end

		temp_angleToAngles(JSON)
		temp_partType(JSON)

		if SVMOD:Data_Check(JSON) ~= nil then
			SVMOD:PrintConsole(SVMOD.LOG.Alert, model .. " reçu du serveur mais invalide.")
			return
		end

		if not file.IsDir("svmod", "DATA") then
			file.CreateDir("svmod")
		end
		file.Write(getDataPath(model), contenu)

		SVMOD.Data[model] = JSON

		-- Les véhicules déjà sortis prennent la config tout de suite
		for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
			if IsValid(veh) and not veh.SV_Data and string.lower(veh:GetModel()) == model then
				SVMOD:LoadVehicle(veh)
			end
		end
	end)

	-- Lors d'un refresh Lua, les joueurs déjà connectés se synchronisent
	-- (délai au hasard pour ne pas tous demander en même temps)
	if SVMOD.Data then
		timer.Simple(math.Rand(2, 20), function()
			if SVMOD.Data then
				SVMOD:Sync_Demander()
			end
		end)
	end
end
