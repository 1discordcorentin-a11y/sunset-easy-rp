-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_sunset_vitrines.lua
-- SUNSET CUSTOM 24/09/2026 : reglage de la « vitrine » de chaque arme (position,
-- taille, rotation dans le menu de personnalisation), fait en jeu par les
-- superadmins depuis le menu (bouton cle), sauvegarde cote serveur dans
-- data/tfa_sunset/vitrines.json et envoye a tous les joueurs.
-- Format d'une arme : { c = { x, y, z } centre local du modele, l = longueur
-- cadree a 58 % de l'ecran, a = { tangage, lacet, roulis } en degres }

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.Vitrines = S.Vitrines or {}

local function Num(v, a, b, d)
	v = tonumber(v)
	if not v or v ~= v then return d end

	return math.Clamp(v, a, b)
end

-- valide et borne une config recue (reseau ou fichier)
function S.NettoyerVitrine(cfg)
	if not istable(cfg) then return end

	local c = istable(cfg.c) and cfg.c or {}
	local a = istable(cfg.a) and cfg.a or {}

	return {
		c = { Num(c[1], -60, 150, 20), Num(c[2], -60, 60, 0), Num(c[3], -80, 60, -5) },
		l = Num(cfg.l, 3, 250, 30),
		a = { Num(a[1], -90, 90, 0), Num(a[2], -180, 180, 0), Num(a[3], -180, 180, 0) }
	}
end

local function Ecrire(tbl)
	local json = util.TableToJSON(tbl)
	local data = util.Compress(json)
	net.WriteUInt(#data, 32)
	net.WriteData(data, #data)
end

local function Lire()
	local len = net.ReadUInt(32)
	if len <= 0 or len > 1048576 then return end

	local json = util.Decompress(net.ReadData(len))

	return json and util.JSONToTable(json)
end

if SERVER then
	local FICHIER = "tfa_sunset/vitrines.json"

	-- Reglages faits en jeu le 24/09/2026 (65 armes), integres a l'addon pour
	-- survivre a un nettoyage de data/. Le fichier du serveur passe par-dessus :
	-- une arme reglee ensuite en jeu y est enregistree, une arme remise en
	-- « AUTO » y est notee false (le defaut ci-dessous est alors ignore).
	local DEFAUTS = {
		["rust_bow"] = { c = { 24.5, -12.02, -29.75 }, l = 84, a = { -27, -16, -72 } },
		["tfa_1887winchester"] = { c = { 16.5, -0.92, -6 }, l = 24.5, a = { 0, 0, 0 } },
		["tfa_acr"] = { c = { 9, -0.22, -7.25 }, l = 25, a = { 0, 0, 0 } },
		["tfa_ak47"] = { c = { 16.5, 3.36, -7.3 }, l = 26, a = { 0, 0, 0 } },
		["tfa_auga3"] = { c = { 10.5, 2.83, -6 }, l = 28.48, a = { 0, 0, 0 } },
		["tfa_bat"] = { c = { 12.77, -0.09, -4.57 }, l = 36.74, a = { 0, 85, 0 } },
		["tfa_cane"] = { c = { 21, -0.07, -4.46 }, l = 37.06, a = { -6, -13, -87 } },
		["tfa_cod_accuracy_international_l115a3"] = { c = { 20, -3.77, -4.5 }, l = 41, a = { 0, 0, 0 } },
		["tfa_colt1911"] = { c = { 11.5, -2.02, -5 }, l = 19.5, a = { 0, 0, 0 } },
		["tfa_custom_ranger"] = { c = { 16, -1.79, -5.25 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_deagle"] = { c = { 11, -1.55, -3.5 }, l = 16, a = { 0, 0, 0 } },
		["tfa_famas"] = { c = { 11, 0.08, -7.25 }, l = 29.5, a = { 0, 0, 0 } },
		["tfa_g36"] = { c = { 11, 3.02, -6.5 }, l = 26, a = { 0, 0, 0 } },
		["tfa_g3a3"] = { c = { 13, 4, -6 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_glock"] = { c = { 12, 0.09, -6 }, l = 16, a = { 0, 0, 0 } },
		["tfa_hk45"] = { c = { 14.5, -1.33, -4.5 }, l = 16.5, a = { 0, 0, 0 } },
		["tfa_honeybadger"] = { c = { 12.05, -3.3, -4.28 }, l = 29, a = { 0, 0, 0 } },
		["tfa_ins2_akvalentin"] = { c = { 13, -2.65, -5.75 }, l = 40, a = { 0, 0, 0 } },
		["tfa_ins2_arx160"] = { c = { 13.5, -4.22, -7.5 }, l = 29, a = { 0, 0, 0 } },
		["tfa_ins2_deagle"] = { c = { 18, -3.26, -3.75 }, l = 18.5, a = { 0, 0, 0 } },
		["tfa_ins2_famas"] = { c = { 16.5, -2.17, -6.61 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_l85a2"] = { c = { 14.5, -2.48, -5.75 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_mk18"] = { c = { 13, -2.31, -6.75 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_remington_m24_sws"] = { c = { 16, -3.47, -5 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_remington_m870"] = { c = { 10.5, -0.51, -4.5 }, l = 26, a = { 0, 0, 0 } },
		["tfa_ins2_spas12"] = { c = { 16.5, -5.62, -5.21 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_warface_amp_dsr1_nikke_d"] = { c = { 13.5, -1.8, -4.25 }, l = 31, a = { 0, 0, 0 } },
		["tfa_ins2_warface_cheytac_m200"] = { c = { 20.5, -1.21, -5.75 }, l = 31, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_ak74izh"] = { c = { 14.44, -2.05, -5.48 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_hkmp5kpdw"] = { c = { 11.5, -2.41, -5 }, l = 18.5, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_steyrmp40"] = { c = { 11.5, -2.32, -4.88 }, l = 27, a = { 0, 0, 0 } },
		["tfa_ithacam37"] = { c = { 10.42, 2.22, -4.7 }, l = 24, a = { 0, 0, 0 } },
		["tfa_knif_pool_m"] = { c = { 25.5, 0.52, -1 }, l = 29, a = { 0, 0, 0 } },
		["tfa_l85"] = { c = { 9.5, -1.68, -4.25 }, l = 18, a = { 0, 0, 0 } },
		["tfa_luger"] = { c = { 10, 0.24, -5.75 }, l = 14.5, a = { 0, 0, 0 } },
		["tfa_m16a4_acog"] = { c = { 10, -5.94, -6.5 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_m249lmg"] = { c = { 13.5, -0.55, -7.5 }, l = 26.5, a = { 0, 0, 0 } },
		["tfa_m29satan"] = { c = { 13, -2.98, -3.5 }, l = 18, a = { 0, 0, 0 } },
		["tfa_m416"] = { c = { 8.5, 0.59, -5.75 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_m4a1"] = { c = { 10.46, -5.89, -5.05 }, l = 15.5, a = { 0, 0, 0 } },
		["tfa_m92beretta"] = { c = { 13.5, 0.58, -4.25 }, l = 16, a = { 0, 0, 0 } },
		["tfa_minigun"] = { c = { 18.51, -1.79, -9.5 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_mossberg590"] = { c = { 12.5, 3.89, -4.25 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_mp40"] = { c = { 12.5, 3.43, -6.5 }, l = 27, a = { 0, 0, 0 } },
		["tfa_mp5sd"] = { c = { 9.77, 1.44, -5.87 }, l = 22, a = { 0, 0, 0 } },
		["tfa_mp9"] = { c = { 11.5, 3.68, -5.75 }, l = 20.01, a = { 0, 0, 0 } },
		["tfa_mw_aac_deepspace"] = { c = { 11.41, -0.9, -6 }, l = 25, a = { 0, 0, 0 } },
		["tfa_paddle"] = { c = { 9, 0.49, 1 }, l = 62.5, a = { 8, 106, -3 } },
		["tfa_paddle2"] = { c = { 22, 0.51, 0.25 }, l = 47.5, a = { 6, -109, -8 } },
		["tfa_pkm"] = { c = { 12.5, -3.62, -3.5 }, l = 26.5, a = { 0, 0, 0 } },
		["tfa_pump"] = { c = { 31, 0.48, -2.54 }, l = 39, a = { 0, 0, 0 } },
		["tfa_rose"] = { c = { 26, 0.44, -3.75 }, l = 43.5, a = { 0, 0, 0 } },
		["tfa_scar"] = { c = { 9.78, -2.82, -4.5 }, l = 22.5, a = { 0, 0, 0 } },
		["tfa_smgp90"] = { c = { 10.5, -0.16, -6.5 }, l = 15.5, a = { 0, 0, 0 } },
		["tfa_spas12"] = { c = { 8, -0.66, -4.9 }, l = 20, a = { 0, 0, 0 } },
		["tfa_tar21"] = { c = { 7, 0.9, -4.25 }, l = 16.5, a = { 0, 0, 0 } },
		["tfa_thompson"] = { c = { 13, -1.99, -6.5 }, l = 20, a = { 0, 0, 0 } },
		["tfa_ump45"] = { c = { 9, 1.28, -8 }, l = 27, a = { 0, 0, 0 } },
		["tfa_usp"] = { c = { 10.5, -2.02, -3.34 }, l = 14.5, a = { 0, 0, 0 } },
		["tfa_uzi"] = { c = { 12.5, 1.33, -5.75 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_vector"] = { c = { 11, 0.42, -6.75 }, l = 23, a = { 0, 0, 0 } },
		["tfa_watergun"] = { c = { 13, -1.74, -5 }, l = 23, a = { 0, 0, 0 } },
		["tfa_whip"] = { c = { 24.5, 0.42, -2.84 }, l = 33, a = { 0, 0, 0 } },
		["tfa_whip2"] = { c = { 19, -0.02, -4.46 }, l = 37.02, a = { -2, 0, -53 } },
		["tfa_wine"] = { c = { 37, 0.47, 1 }, l = 20.5, a = { 0, 130, -180 } },
	}

	for class, cfg in pairs(DEFAUTS) do
		S.Vitrines[class] = S.NettoyerVitrine(cfg)
	end

	-- ce qui est dans le fichier : reglages (table) ou retours en auto (false)
	local Fichier = {}

	util.AddNetworkString("TFASunset_Vitrines")
	util.AddNetworkString("TFASunset_VitrineMaj")
	util.AddNetworkString("TFASunset_VitrineSauver")

	do
		local raw = file.Read(FICHIER, "DATA")
		local t = raw and util.JSONToTable(raw)

		if istable(t) then
			for class, cfg in pairs(t) do
				if cfg == false then
					Fichier[class] = false
					S.Vitrines[class] = nil
				else
					local ok = S.NettoyerVitrine(cfg)

					if ok then
						Fichier[class] = ok
						S.Vitrines[class] = ok
					end
				end
			end
		end
	end

	local function Sauver()
		file.CreateDir("tfa_sunset")
		file.Write(FICHIER, util.TableToJSON(Fichier, true))
	end

	local derniere = {}

	-- le client demande toutes les vitrines a son arrivee
	net.Receive("TFASunset_Vitrines", function(_, ply)
		if not IsValid(ply) then return end

		local id = ply:SteamID64() or ""
		if derniere[id] and derniere[id] > CurTime() then return end
		derniere[id] = CurTime() + 10

		net.Start("TFASunset_Vitrines")
		Ecrire(S.Vitrines)
		net.Send(ply)
	end)

	net.Receive("TFASunset_VitrineSauver", function(_, ply)
		if not IsValid(ply) or not ply:IsSuperAdmin() then return end

		local class = net.ReadString()
		local has = net.ReadBool()
		local cfg

		if has then
			cfg = S.NettoyerVitrine(Lire())
			if not cfg then return end
		end

		if #class == 0 or #class > 80 or not weapons.GetStored(class) then return end

		S.Vitrines[class] = cfg
		-- remise en auto d'une arme reglee par defaut : on le note, sinon le defaut reviendrait au redemarrage
		if cfg then
			Fichier[class] = cfg
		elseif DEFAUTS[class] then
			Fichier[class] = false
		else
			Fichier[class] = nil
		end
		Sauver()

		net.Start("TFASunset_VitrineMaj")
		net.WriteString(class)
		net.WriteBool(cfg ~= nil)
		if cfg then Ecrire(cfg) end
		net.Broadcast()

		print(string.format("[TFA Sunset] vitrine %s %s par %s (%s)", class, cfg and "reglee" or "remise en auto", ply:Nick(), ply:SteamID()))
	end)
else
	net.Receive("TFASunset_Vitrines", function()
		local t = Lire()
		if not istable(t) then return end

		S.Vitrines = {}

		for class, cfg in pairs(t) do
			S.Vitrines[class] = S.NettoyerVitrine(cfg)
		end
	end)

	net.Receive("TFASunset_VitrineMaj", function()
		local class = net.ReadString()
		local has = net.ReadBool()
		S.Vitrines[class] = has and S.NettoyerVitrine(Lire()) or nil
	end)

	local function Demander()
		net.Start("TFASunset_Vitrines")
		net.SendToServer()
	end

	hook.Add("InitPostEntity", "TFASunset_Vitrines", Demander)

	-- rechargement du fichier en cours de partie
	if IsValid(LocalPlayer()) then
		Demander()
	end

	function S.SauverVitrine(class, cfg)
		net.Start("TFASunset_VitrineSauver")
		net.WriteString(class)
		net.WriteBool(cfg ~= nil)
		if cfg then Ecrire(cfg) end
		net.SendToServer()
	end
end

