-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/gui/settings/cl_settings.lua
-- @class SVMOD
-- @clientside
-- =====================================================================
--  Menu de configuration (concommand "vcmod") — refonte DHTML.
--  Joueur : page unique (Général/Performance, Raccourcis, Options).
--  Superadmin uniquement : menu complet (onglets admin).
--  Style global Sunset (navy + dégradé orange->corail, Plus Jakarta Sans).
--
--  Le protocole réseau d'origine est CONSERVÉ :
--    - le serveur (sv_settings.lua) envoie SV_Settings (bloc lu ci-dessous
--      dans le MÊME ordre) ;
--    - chaque changement renvoie SV_Settings (catégorie/nom/type/valeur),
--      exactement comme l'ancien menu VGUI.
--  Seule l'UI change : un payload JSON décrit tout le menu, un rendu JS
--  générique l'affiche, et un bridge gmod.* renvoie les actions au Lua.
-- =====================================================================

local function L(k) return language.GetPhrase(k) end

-- input.GetKeyName renvoie souvent nil pour les boutons souris : table de secours.
local MOUSE_NAMES = {
	[MOUSE_LEFT] = "MOUSE1", [MOUSE_RIGHT] = "MOUSE2", [MOUSE_MIDDLE] = "MOUSE3",
	[MOUSE_4] = "MOUSE4", [MOUSE_5] = "MOUSE5",
}
local function keyName(k)
	local n = MOUSE_NAMES[k] or input.GetKeyName(k)
	return n and string.upper(n) or "NONE"
end

-- Libellés FR des raccourcis (garantis, indépendants de la langue du client).
local SHORTCUT_FR = {
	["svmod.shortcuts.honking"] = "Klaxon",
	["svmod.shortcuts.lock"] = "Verrouillage",
	["svmod.shortcuts.left_blinkers"] = "Clignotant gauche / Gyrophares",
	["svmod.shortcuts.right_blinkers"] = "Clignotant droit / Sirène",
	["svmod.shortcuts.hazard"] = "Warnings",
}
local function shortcutLabel(name) return SHORTCUT_FR[name] or name end

-- ---------------------------------------------------------------------
--  Constructeurs d'items du payload
-- ---------------------------------------------------------------------
local function svToggle(label, value, category, name)
	return { kind = "toggle", label = label, value = value and true or false,
		set = { scope = "server", category = category, name = name } }
end

local function svSlider(label, value, min, max, unit, category, name, scale)
	return { kind = "slider", label = label, value = value, min = min or 0, max = max,
		unit = unit or "", set = { scope = "server", category = category, name = name, scale = scale or 1 } }
end

local function clToggle(label, value, path)
	return { kind = "toggle", label = label, value = value and true or false,
		set = { scope = "client", path = path } }
end

local function clSlider(label, value, min, max, unit, path, scale)
	return { kind = "slider", label = label, value = value, min = min or 0, max = max,
		unit = unit or "", set = { scope = "client", path = path, scale = scale or 1 } }
end

-- ---------------------------------------------------------------------
--  Construction du payload complet à partir des données réseau
-- ---------------------------------------------------------------------
local function buildPayload(data)
	local isSuper = data.HasAccess and true or false
	local SEC = L("svmod.seconds")

	local perfMode = 0
	if SVMOD.CFG.Lights.DrawProjectedLights then
		perfMode = SVMOD.CFG.Lights.DrawShadows and 2 or 1
	end

	-- Sections client (français) — communes joueur + superadmin
	local perfItem = { kind = "segment", label = "Performance", value = perfMode,
		options = { { label = "Élevée", value = 2 }, { label = "Normale", value = 1 }, { label = "Basse", value = 0 } },
		action = "perf" }

	local kbItems = {}
	for i, s in ipairs(SVMOD.Shortcuts) do
		kbItems[#kbItems + 1] = { kind = "keybind", label = shortcutLabel(s.Name), key = keyName(s.Key), index = i }
	end

	local optSections = {
		{ title = "Performance", items = {
			clToggle("Lumières projetées", SVMOD.CFG.Lights.DrawProjectedLights, "Lights.DrawProjectedLights"),
			clToggle("Ombres", SVMOD.CFG.Lights.DrawShadows, "Lights.DrawShadows"),
			clToggle("Fumée", SVMOD.CFG.Damage.DrawSmoke, "Damage.DrawSmoke"),
		} },
		{ title = "Gameplay", items = {
			clToggle("Couper les clignotants au virage", SVMOD.CFG.Lights.DisableBlinkersOnTurn, "Lights.DisableBlinkersOnTurn"),
		} },
		{ title = "Sons", items = {
			clSlider("Klaxon", SVMOD.CFG.Sounds.Horn * 100, 0, 100, "%", "Sounds.Horn", 0.01),
			clSlider("Sirène", SVMOD.CFG.Sounds.Siren * 100, 0, 100, "%", "Sounds.Siren", 0.01),
		} },
	}

	-- ============= MENU JOUEUR : page unique, en français =============
	if not isSuper then
		return {
			version = SVMOD.FCFG.Version,
			hasAccess = false,
			singlePage = true,
			tabs = { { id = "main", label = "Réglages", sections = {
				{ title = "Général", items = { perfItem } },
				{ title = "Raccourcis", items = kbItems },
				optSections[1], optSections[2], optSections[3],
			} } },
		}
	end

	-- ============= MENU SUPERADMIN : complet (onglets) =============
	local tabs = {}
	local function tab(id, label, sections) tabs[#tabs + 1] = { id = id, label = label, sections = sections } end
	local function sep() tabs[#tabs + 1] = { sep = true } end

	local statuses = {}
	local function status(ok, text) statuses[#statuses + 1] = { kind = "status", ok = ok and true or false, text = text } end
	status(data.Status, data.Status and "Activé" or "Désactivé")
	local noConf = #data.ConflictList == 0
	status(noConf, noConf and "Aucun conflit détecté" or ("Conflit détecté : " .. data.ConflictList))
	local loaded = SVMOD.Data and table.Count(SVMOD.Data) or 0
	local incompat = table.Count(SVMOD:GetVehicleList()) - loaded
	status(incompat == 0, loaded .. " véhicule(s) chargé(s), " .. incompat .. " incompatible(s)")

	tab("home", "Accueil", {
		{ title = "STATUT", items = statuses },
		{ title = "GÉNÉRAL", items = {
			{ kind = "segment", label = "État de l'addon", value = data.Status and 1 or 0,
				options = { { label = "Activé", value = 1 }, { label = "Désactivé", value = 0 } }, action = "addonstate" },
			perfItem,
		} },
		{ title = "", items = { { kind = "buttons", buttons = {
			{ label = "Réinitialiser", action = "hardreset", style = "danger", confirm = "Confirmer ?" },
		} } } },
	})

	tab("shortcuts", "Raccourcis", { { title = "Raccourcis", items = kbItems } })
	tab("options", "Options", optSections)

	do
		sep()

		-- SIÈGES
		tab("seats", L("svmod.seats.seats"), {
			{ title = L("svmod.seats.seats"), items = {
				svToggle(L("svmod.seats.move"), data.IsSwitchEnabled, "Seats", "IsSwitchEnabled"),
				svToggle(L("svmod.seats.kick"), data.IsKickEnabled, "Seats", "IsKickEnabled"),
				svToggle(L("svmod.seats.lock"), data.IsLockEnabled, "Seats", "IsLockEnabled"),
				svToggle(L("svmod.seats.allow_weapons_in_vehicle"), data.AllowWeaponsInVehicle, "Seats", "AllowWeaponsInVehicle"),
			} },
		})

		-- LUMIÈRES (phares retirés)
		tab("lights", L("svmod.lights.lights"), {
			{ title = L("svmod.lights.blinkers"), items = {
				svToggle(L("svmod.lights.enable_blinkers"), data.AreHazardLightsEnabled, "Lights", "AreHazardLightsEnabled"),
				svToggle(L("svmod.lights.disable_blinkers"), data.TurnOffHazardOnExit, "Lights", "TurnOffHazardOnExit"),
				svSlider(L("svmod.lights.time_blinkers"), data.TimeTurnOffHazard, 0, 300, SEC, "Lights", "TimeTurnOffHazard", 1),
			} },
			{ title = L("svmod.lights.reverse"), items = {
				svToggle(L("svmod.lights.enable_reverse"), data.AreReverseLightsEnabled, "Lights", "AreReverseLightsEnabled"),
			} },
		})

		-- ELS
		tab("els", L("svmod.els.els"), {
			{ title = L("svmod.els.flashing"), items = {
				svToggle(L("svmod.els.enable_flashing"), data.AreFlashingLightsEnabled, "ELS", "AreFlashingLightsEnabled"),
				svToggle(L("svmod.els.disable_flashing"), data.TurnOffFlashingLightsOnExit, "ELS", "TurnOffFlashingLightsOnExit"),
				svSlider(L("svmod.els.time_flashing"), data.TimeTurnOffFlashingLights, 0, 300, SEC, "ELS", "TimeTurnOffFlashingLights", 1),
				svSlider(L("svmod.els.time_sound"), data.TimeTurnOffSound, 0, 300, SEC, "ELS", "TimeTurnOffSound", 1),
			} },
		})

		-- SONS
		tab("sounds", L("svmod.sounds.sounds"), {
			{ title = L("svmod.sounds.horn"), items = {
				svToggle(L("svmod.sounds.enable_horn"), data.HornIsEnabled, "Horn", "IsEnabled"),
			} },
		})

		-- DÉGÂTS
		tab("damage", L("svmod.damage.damage"), {
			{ title = L("svmod.damage.vehicle_damage"), items = {
				svSlider(L("svmod.damage.physics_multiplier"), data.PhysicsMultiplier * 100, 0, 200, "%", "Damage", "PhysicsMultiplier", 0.01),
				svSlider(L("svmod.damage.physics_damage"), data.BulletMultiplier * 100, 0, 200, "%", "Damage", "BulletMultiplier", 0.01),
				svSlider(L("svmod.damage.chance_carbonise"), data.CarbonisedChance * 100, 0, 100, "%", "Damage", "CarbonisedChance", 0.01),
				svSlider(L("svmod.damage.percent_life"), data.SmokePercent * 100, 0, 100, "%", "Damage", "SmokePercent", 0.01),
			} },
		})

		-- CARBURANT
		tab("fuel", L("svmod.fuel.fuel"), {
			{ title = L("svmod.fuel.fuel"), items = {
				svToggle(L("svmod.fuel.enable_fuel"), data.FuelIsEnabled, "Fuel", "IsEnabled"),
				svSlider(L("svmod.fuel.consumption_multiplier"), data.FuelMultiplier * 100, 0, 200, "%", "Fuel", "Multiplier", 0.01),
			} },
			{ title = L("svmod.fuel.gas_pump"), items = {
				{ kind = "pumps", columns = { "ID", L("svmod.fuel.model"), "MapCreationID", L("svmod.fuel.position"), L("svmod.fuel.price") },
					empty = "..." },
				{ kind = "buttons", buttons = { { label = L("svmod.fuel.get_pistol"), action = "getpistol", style = "grad" } } },
			} },
		})

		-- AUTRES (réglages HUD retirés : HUD remplacé par le speedometer)
		tab("others", L("svmod.others.others"), {
			{ title = L("svmod.others.wheels"), items = {
				svSlider(L("svmod.others.custom_suspension"), data.CustomSuspension, -10, 10, "", "Others", "CustomSuspension", 1),
			} },
		})

		-- VÉHICULES : liste + accès à l'éditeur.
		-- L'éditeur est refusé par le serveur quand il est dédié (voir sv_editor.lua),
		-- il ne sert qu'en partie locale ; sur le serveur de prod on n'utilise que
		-- « Mettre à jour » pour récupérer les configs publiées.
		local isLocalGame = game.SinglePlayer() or LocalPlayer():IsListenServerHost()
		local canEdit = isLocalGame and SVMOD.CFG.Contributor.IsEnabled and true or false

		local hint
		if not isLocalGame then
			hint = "L'éditeur de véhicules ne fonctionne qu'en partie locale : le serveur dédié refuse de faire apparaître le véhicule d'édition. Configurez le véhicule en solo (avec la clé contributeur), envoyez-le, puis revenez ici cliquer sur « Mettre à jour »."
		elseif not SVMOD.CFG.Contributor.IsEnabled then
			hint = "Renseignez votre clé contributeur ci-dessous pour débloquer l'édition. Elle n'est jamais sauvegardée : à ressaisir à chaque session."
		else
			hint = "Cliquez sur un véhicule pour l'ouvrir dans l'éditeur. Les lignes marquées en rouge ne sont pas encore configurées."
		end

		local vehRows = {}
		for _, v in ipairs(SVMOD:GetVehicleList()) do
			local d = SVMOD:GetData(v.Model)
			vehRows[#vehRows + 1] = {
				model = v.Model,
				name = tostring(v.Name or "?"),
				category = tostring(v.Category or "-"),
				author = d and d.Author and tostring(d.Author.Name or "-") or "-",
				date = (d and d.Timestamp) and os.date("%d/%m/%Y - %H:%M", d.Timestamp) or "-",
				ok = d and true or false,
			}
		end
		-- Les véhicules non configurés d'abord : c'est ce qu'on vient chercher ici.
		table.sort(vehRows, function(a, b)
			if a.ok ~= b.ok then return b.ok end
			return a.name < b.name
		end)

		local vehSections = {
			{ title = "VÉHICULES", items = {
				{ kind = "vehicles", rows = vehRows, canEdit = canEdit, hint = hint,
					columns = { "Nom", "Catégorie", "Auteur", "Dernière édition" },
					search = "Rechercher un véhicule...", empty = "Aucun véhicule." },
			} },
			{ title = "", items = { { kind = "buttons", buttons = {
				{ label = "Mettre à jour", action = "updatevehicles", style = "grad" },
			} } } },
		}

		-- La clé contributeur n'est volontairement jamais sauvegardée (sh_config.lua),
		-- il faut donc pouvoir la ressaisir. Inutile de l'afficher sur un dédié.
		if isLocalGame then
			vehSections[#vehSections + 1] = { title = "CONTRIBUTEUR", items = {
				{ kind = "textnum", label = "Clé contributeur", wide = true,
					value = SVMOD.CFG.Contributor.Key or "", action = "contribkey" },
				{ kind = "textnum", label = "Enterprise ID",
					value = tostring(data.EnterpriseID or 0), action = "enterprise" },
			} }
		end

		tab("vehicles", "Véhicules", vehSections)
	end

	return {
		version = SVMOD.FCFG.Version,
		hasAccess = data.HasAccess and true or false,
		tabs = tabs,
	}
end

-- ---------------------------------------------------------------------
--  Gabarit HTML/CSS/JS (style global Sunset)
-- ---------------------------------------------------------------------
local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--bg0:#0a0d1c;--bg1:#0f1326;--card:#151a33;
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.035);--surf2:rgba(255,255,255,.07);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--green:#2ee6a8;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.72);
	display:flex;align-items:center;justify-content:center;opacity:0;transition:opacity .18s ease;}
#app{width:960px;height:620px;max-width:96%;max-height:94%;display:flex;
	background:radial-gradient(130% 110% at 0% 0%,#141b39 0%,#0a0d1c 62%);
	border:1px solid var(--line2);border-radius:18px;overflow:hidden;
	box-shadow:0 16px 32px rgba(0,0,0,.5);opacity:0;transform:scale(.98);
	transition:opacity .18s ease,transform .18s ease;}
body.show #dim{opacity:1;}
body.show #app{opacity:1;transform:scale(1);}

/* ---- Sidebar ---- */
#side{width:216px;flex:0 0 216px;background:rgba(9,12,26,.55);
	border-right:1px solid var(--line);display:flex;flex-direction:column;padding:16px 12px;}
#brand{padding:6px 12px 4px;}
#brand b{font-size:17px;font-weight:800;letter-spacing:.5px;color:var(--g1);}
#brand span{display:block;font-size:9px;color:var(--tx3);margin-top:3px;letter-spacing:3px;}
.navsep{height:1px;background:var(--line);margin:12px 8px;}
#nav{overflow-y:auto;flex:1;}
.nav{display:flex;align-items:center;gap:10px;padding:10px 12px;border-radius:10px;
	color:var(--tx2);font-size:13px;font-weight:600;cursor:pointer;user-select:none;
	transition:background .12s,color .12s;margin-bottom:2px;}
.nav:hover{background:var(--surf);color:var(--tx);}
.nav.act{color:#fff;background:linear-gradient(90deg,rgba(255,122,72,.22),rgba(255,77,109,.10));
	box-shadow:inset 0 0 0 1px rgba(255,255,255,.06);}
.nav .dot{width:6px;height:6px;border-radius:50%;flex:0 0 auto;
	background:linear-gradient(180deg,var(--g1),var(--g3));opacity:0;transition:opacity .12s;}
.nav.act .dot{opacity:1;}

/* ---- Main ---- */
#main{flex:1;display:flex;flex-direction:column;min-width:0;}
#head{display:flex;align-items:center;justify-content:space-between;
	padding:18px 24px;border-bottom:1px solid var(--line);}
#head h1{font-size:19px;font-weight:800;}
#head .sub{font-size:11px;color:var(--tx3);margin-top:3px;letter-spacing:.5px;}
#close{width:34px;height:34px;border-radius:9px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:15px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}
#content{flex:1;overflow-y:auto;padding:20px 24px;}
#content::-webkit-scrollbar,#nav::-webkit-scrollbar{width:8px;}
#content::-webkit-scrollbar-thumb,#nav::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:4px;}

/* ---- Sections & rows ---- */
.sect{margin-bottom:26px;}
.secttl{font-size:11px;font-weight:700;letter-spacing:1.6px;text-transform:uppercase;
	color:var(--g2);margin:2px 2px 12px;}
.row{display:flex;align-items:center;justify-content:space-between;gap:18px;
	background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:13px 16px;margin-bottom:9px;}
.row .lab{font-size:13.5px;font-weight:600;color:var(--tx);}

/* ---- Toggle switch ---- */
.sw{width:46px;height:26px;border-radius:14px;background:rgba(255,255,255,.13);
	position:relative;cursor:pointer;flex:0 0 auto;transition:background .15s;}
.sw.on{background:linear-gradient(90deg,var(--g2),var(--g3));}
.sw .kn{position:absolute;top:3px;left:3px;width:20px;height:20px;border-radius:50%;
	background:#fff;transition:left .15s;box-shadow:0 1px 3px rgba(0,0,0,.4);}
.sw.on .kn{left:23px;}

/* ---- Slider ---- */
.sld{display:flex;align-items:center;gap:12px;flex:0 0 auto;width:260px;}
.sld input[type=range]{-webkit-appearance:none;flex:1;height:5px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;}
.sld input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:15px;height:15px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.55);}
.sld .val{min-width:58px;text-align:right;font-size:13px;font-weight:700;color:var(--g1);}

/* ---- Segment ---- */
.seg{display:flex;gap:6px;background:rgba(0,0,0,.25);border-radius:10px;padding:4px;flex:0 0 auto;}
.seg .opt{padding:7px 16px;border-radius:7px;font-size:12.5px;font-weight:600;color:var(--tx2);
	cursor:pointer;transition:.12s;}
.seg .opt:hover{color:var(--tx);}
.seg .opt.on{color:#fff;background:linear-gradient(90deg,var(--g2),var(--g3));
	box-shadow:0 2px 8px rgba(255,77,109,.25);}

/* ---- Status ---- */
.st{display:flex;align-items:center;gap:11px;padding:7px 2px;font-size:13px;}
.st .ic{width:20px;height:20px;border-radius:50%;flex:0 0 auto;display:flex;align-items:center;
	justify-content:center;font-size:12px;font-weight:800;}
.st.ok .ic{background:rgba(46,230,168,.15);color:var(--green);}
.st.no .ic{background:rgba(255,93,108,.15);color:var(--red);}
.st.ok{color:#c7f4e2;}.st.no{color:#f6c7cd;}

/* ---- Buttons ---- */
.btnrow{display:flex;gap:10px;flex-wrap:wrap;}
.btn{padding:11px 20px;border-radius:10px;font-size:13px;font-weight:700;cursor:pointer;
	border:1px solid var(--line2);color:var(--tx);background:var(--surf);transition:.12s;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.danger:hover{background:var(--red);border-color:var(--red);color:#fff;}

/* ---- Keybind ---- */
.kb{min-width:118px;text-align:center;padding:9px 14px;border-radius:9px;flex:0 0 auto;
	border:1px dashed var(--line2);color:var(--tx);font-size:12.5px;font-weight:700;
	cursor:pointer;background:rgba(0,0,0,.22);text-transform:uppercase;letter-spacing:1px;transition:.12s;}
.kb:hover{border-color:var(--g2);color:var(--g1);}
.kb.listen{border-style:solid;border-color:var(--g2);color:var(--g1);animation:pulse 1s infinite;}
@keyframes pulse{50%{opacity:.45;}}

/* ---- Table ---- */
.tblwrap{border:1px solid var(--line);border-radius:12px;overflow:hidden;margin-bottom:10px;}
.tbl{width:100%;border-collapse:collapse;font-size:12.5px;}
.tbl th{text-align:left;color:var(--tx3);font-weight:700;font-size:10px;letter-spacing:1px;
	text-transform:uppercase;padding:9px 12px;background:rgba(0,0,0,.2);}
.tbl td{padding:9px 12px;border-top:1px solid rgba(255,255,255,.05);color:var(--tx);white-space:nowrap;
	overflow:hidden;text-overflow:ellipsis;max-width:180px;}
.tbl tr:hover td{background:var(--surf);}
.tbl .go{cursor:pointer;color:var(--g1);}
.empty{color:var(--tx3);font-size:12.5px;padding:16px 4px;text-align:center;}

/* ---- Color ---- */
.col{display:flex;align-items:center;gap:12px;flex:0 0 auto;}
.col .sw2{width:36px;height:28px;border-radius:8px;border:1px solid var(--line2);flex:0 0 auto;}
.col .rgb{display:flex;flex-direction:column;gap:5px;width:170px;}
.col .rgb input{-webkit-appearance:none;height:4px;border-radius:2px;background:rgba(255,255,255,.14);outline:none;}
.col .rgb input::-webkit-slider-thumb{-webkit-appearance:none;width:12px;height:12px;border-radius:50%;background:#fff;}

/* ---- Search ---- */
.srch{margin-bottom:10px;}
.srch input{width:100%;background:rgba(0,0,0,.3);border:1px solid var(--line2);border-radius:10px;
	color:var(--tx);padding:10px 13px;font-size:13px;outline:none;}
.srch input::placeholder{color:var(--tx3);}
.srch input::-webkit-input-placeholder{color:var(--tx3);}
.srch input:focus{border-color:var(--g2);}
.tbl tr.todo td{color:var(--tx2);}
.tbl tr.todo td:first-child{box-shadow:inset 3px 0 0 var(--red);}
.tbl tr.edit{cursor:pointer;}

/* ---- Text input ---- */
.txt{display:flex;gap:8px;flex:0 0 auto;}
.txt input{width:130px;background:rgba(0,0,0,.3);border:1px solid var(--line2);border-radius:8px;
	color:var(--tx);padding:9px 11px;font-size:13px;outline:none;}
.txt input.w{width:300px;}
.txt input:focus{border-color:var(--g2);}

/* ---- Credit ---- */
.cr{display:flex;align-items:center;justify-content:space-between;padding:11px 16px;
	background:var(--surf);border:1px solid var(--line);border-radius:12px;margin-bottom:8px;}
.cr .who{font-size:13.5px;font-weight:700;}
.cr .who a{color:var(--g1);text-decoration:none;cursor:pointer;}
.cr .role{font-size:12px;color:var(--tx3);}
.note{font-size:12px;color:var(--tx3);padding:6px 2px;line-height:1.5;}
</style></head>
<body>
<div id="dim">
	<div id="app">
		<div id="side">
			<div id="brand"><b>VCMOD</b><span>VEHICLE CONTROL MOD</span></div>
			<div class="navsep"></div>
			<div id="nav"></div>
		</div>
		<div id="main">
			<div id="head">
				<div><h1 id="ttl">—</h1><div class="sub" id="sub"></div></div>
				<div id="close">✕</div>
			</div>
			<div id="content"></div>
		</div>
	</div>
</div>
<script>
var P = __PAYLOAD__;
var TABS = P.tabs.filter(function(t){return !t.sep;});
var active = TABS.length ? TABS[0].id : null;
var pumpRows = null;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

/* -------- Sidebar -------- */
function buildNav(){
	var nav=document.getElementById('nav');nav.innerHTML='';
	P.tabs.forEach(function(t){
		if(t.sep){nav.appendChild(el('div','navsep'));return;}
		var n=el('div','nav'+(t.id===active?' act':''));
		n.innerHTML='<span class="dot"></span><span>'+esc(t.label)+'</span>';
		n.onclick=function(){active=t.id;buildNav();render();};
		nav.appendChild(n);
	});
}

/* -------- Controls -------- */
function apply(kind,set,extra){
	var o={kind:kind,set:set};
	if(extra)for(var k in extra)o[k]=extra[k];
	gmod.apply(JSON.stringify(o));
}

function makeToggle(it){
	var sw=el('div','sw'+(it.value?' on':''));
	sw.innerHTML='<div class="kn"></div>';
	sw.onclick=function(){it.value=!it.value;sw.className='sw'+(it.value?' on':'');
		apply('toggle',it.set,{value:it.value});};
	return sw;
}

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}
function makeSlider(it){
	var wrap=el('div','sld');
	var inp=document.createElement('input');inp.type='range';
	inp.min=it.min;inp.max=it.max;inp.step=(it.max-it.min>50)?1:0.1;inp.value=it.value;
	var val=el('div','val',Math.round(it.value)+(it.unit||''));
	inp.oninput=function(){val.textContent=Math.round(inp.value)+(it.unit||'');fillTrack(inp);};
	inp.onchange=function(){apply('slider',it.set,{value:parseFloat(inp.value)});};
	wrap.appendChild(inp);wrap.appendChild(val);fillTrack(inp);
	return wrap;
}

function makeSegment(it){
	var seg=el('div','seg');
	it.options.forEach(function(op){
		var o=el('div','opt'+(op.value===it.value?' on':''),esc(op.label));
		o.onclick=function(){it.value=op.value;
			[].forEach.call(seg.children,function(c,i){c.className='opt'+(it.options[i].value===it.value?' on':'');});
			gmod.action(it.action,String(op.value));};
		seg.appendChild(o);
	});
	return seg;
}

function makeColor(it){
	var wrap=el('div','col');
	var sw=el('div','sw2');
	var box=el('div','rgb');
	var cur={r:it.r,g:it.g,b:it.b};
	function paint(){sw.style.background='rgb('+cur.r+','+cur.g+','+cur.b+')';}
	['r','g','b'].forEach(function(ch){
		var inp=document.createElement('input');inp.type='range';inp.min=0;inp.max=255;inp.value=cur[ch];
		inp.oninput=function(){cur[ch]=parseInt(inp.value);paint();};
		inp.onchange=function(){apply('color',it.set,{r:cur.r,g:cur.g,b:cur.b});};
		box.appendChild(inp);
	});
	paint();wrap.appendChild(box);wrap.appendChild(sw);
	return wrap;
}

function makeKeybind(it){
	var kb=el('div','kb',esc(it.key||'NONE'));
	kb.onclick=function(){if(kb.classList.contains('listen'))return;
		kb.classList.add('listen');kb.textContent='...';gmod.rebind(it.index);};
	kb.setAttribute('data-kb',it.index);
	return kb;
}

function makeButtons(it){
	var row=el('div','btnrow');
	it.buttons.forEach(function(b){
		var btn=el('div','btn'+(b.style?' '+b.style:''),esc(b.label));
		btn.onclick=function(){
			if(b.confirm && btn.textContent!==b.confirm){btn.textContent=b.confirm;return;}
			gmod.action(b.action,b.arg||'');
		};
		row.appendChild(btn);
	});
	return row;
}

function makeTable(cols,rows,empty,goCol){
	var wrap=el('div','tblwrap');
	if(!rows||!rows.length){wrap.appendChild(el('div','empty',esc(empty||'...')));return wrap;}
	var t=el('table','tbl');
	var thead='<tr>';cols.forEach(function(c){thead+='<th>'+esc(c)+'</th>';});thead+='</tr>';
	var body='';
	rows.forEach(function(r,ri){
		body+='<tr>';
		r.forEach(function(c){body+='<td>'+esc(c)+'</td>';});
		body+='</tr>';
	});
	t.innerHTML=thead+body;
	wrap.appendChild(t);
	if(goCol!==undefined){
		[].forEach.call(t.querySelectorAll('tr'),function(tr,i){
			if(i===0)return;
			tr.style.cursor='pointer';
			tr.onclick=function(){gmod.action('gotopump',String(rows[i-1][0]));};
		});
	}
	return wrap;
}

function makeVehicles(it){
	var wrap=el('div');
	if(it.hint)wrap.appendChild(el('div','note',esc(it.hint)));
	var sb=el('div','srch');
	var inp=document.createElement('input');inp.placeholder=it.search||'';
	sb.appendChild(inp);wrap.appendChild(sb);
	var host=el('div');wrap.appendChild(host);
	var all=(it.rows&&it.rows.length)?it.rows:[];
	function draw(){
		var q=inp.value.toLowerCase();
		var rows=all.filter(function(r){
			return !q||r.name.toLowerCase().indexOf(q)>=0||r.category.toLowerCase().indexOf(q)>=0;
		});
		host.innerHTML='';
		if(!rows.length){host.appendChild(el('div','empty',esc(it.empty||'...')));return;}
		var w=el('div','tblwrap'),t=el('table','tbl');
		var h='<tr>';it.columns.forEach(function(c){h+='<th>'+esc(c)+'</th>';});h+='</tr>';
		var b='';
		rows.forEach(function(r){
			var cls=(r.ok?'':'todo')+(it.canEdit?' edit':'');
			b+='<tr class="'+cls+'"><td>'+esc(r.name)+'</td><td>'+esc(r.category)+'</td><td>'+esc(r.author)+'</td><td>'+esc(r.date)+'</td></tr>';
		});
		t.innerHTML=h+b;w.appendChild(t);host.appendChild(w);
		if(it.canEdit){
			[].forEach.call(t.querySelectorAll('tr'),function(tr,i){
				if(i===0)return;
				tr.onclick=function(){gmod.action('editvehicle',rows[i-1].model);};
			});
		}
	}
	inp.oninput=draw;draw();
	return wrap;
}

function makeCredit(it){
	var cr=el('div','cr');
	var names=it.names.map(function(n){
		return n.steamid?'<a onclick="gmod.action(\'openurl\',\'http://steamcommunity.com/profiles/'+n.steamid+'\')">'+esc(n.name)+'</a>':esc(n.name);
	}).join(', ');
	cr.innerHTML='<div class="who">'+names+'</div><div class="role">'+esc(it.role)+'</div>';
	return cr;
}

function makeText(it){
	var wrap=el('div','txt');
	var inp=document.createElement('input');inp.value=it.value;
	if(it.wide)inp.className='w';
	var btn=el('div','btn grad','OK');
	btn.onclick=function(){gmod.action(it.action,inp.value);};
	wrap.appendChild(inp);wrap.appendChild(btn);
	return wrap;
}

function makeRow(it){
	if(it.kind==='status'){
		var s=el('div','st '+(it.ok?'ok':'no'));
		s.innerHTML='<div class="ic">'+(it.ok?'✓':'✕')+'</div><div>'+esc(it.text)+'</div>';
		return s;
	}
	if(it.kind==='buttons')return makeButtons(it);
	if(it.kind==='credit')return makeCredit(it);
	if(it.kind==='note')return el('div','note',esc(it.text));
	if(it.kind==='list')return makeTable(it.columns,it.rows,it.empty);
	if(it.kind==='pumps')return makeTable(it.columns,pumpRows,pumpRows?it.empty:'...',0);
	if(it.kind==='vehicles')return makeVehicles(it);

	var row=el('div','row');
	row.appendChild(el('div','lab',esc(it.label)));
	var ctrl;
	if(it.kind==='toggle')ctrl=makeToggle(it);
	else if(it.kind==='slider')ctrl=makeSlider(it);
	else if(it.kind==='segment')ctrl=makeSegment(it);
	else if(it.kind==='color')ctrl=makeColor(it);
	else if(it.kind==='keybind')ctrl=makeKeybind(it);
	else if(it.kind==='textnum')ctrl=makeText(it);
	if(ctrl)row.appendChild(ctrl);
	return row;
}

/* -------- Render active tab -------- */
function render(){
	var tab=null;for(var i=0;i<TABS.length;i++)if(TABS[i].id===active)tab=TABS[i];
	if(!tab)return;
	document.getElementById('ttl').textContent=tab.label;
	document.getElementById('sub').textContent='VCMod '+P.version;
	var c=document.getElementById('content');c.innerHTML='';c.scrollTop=0;
	tab.sections.forEach(function(sec){
		var box=el('div','sect');
		if(sec.title)box.appendChild(el('div','secttl',esc(sec.title)));
		sec.items.forEach(function(it){box.appendChild(makeRow(it));});
		c.appendChild(box);
	});
}

/* -------- Bridge callbacks (Lua -> JS) -------- */
window.setPumps=function(rows){pumpRows=rows;if(active==='fuel')render();};
window.setKeybind=function(index,key){
	var kb=document.querySelector('.kb[data-kb="'+index+'"]');
	if(kb){kb.classList.remove('listen');kb.textContent=key;}
	// met aussi à jour le payload en mémoire
	TABS.forEach(function(t){t.sections&&t.sections.forEach(function(s){s.items.forEach(function(it){
		if(it.kind==='keybind'&&it.index===index)it.key=key;});});});
};
window.closeUI=function(){document.body.classList.remove('show');};

document.getElementById('close').onclick=function(){gmod.action('close','');};
document.getElementById('dim').onclick=function(e){if(e.target===this)gmod.action('close','');};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('close','');});

// Mode page unique (menu joueur) : on masque la barre latérale d'onglets.
if(P.singlePage){
	document.getElementById('side').style.display='none';
}else{
	buildNav();
}
render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- ---------------------------------------------------------------------
--  Ouverture du menu
-- ---------------------------------------------------------------------
local function setClientCFG(path, value)
	local a, b = string.match(path, "^(%w+)%.(%w+)$")
	if a and b and istable(SVMOD.CFG[a]) then
		SVMOD.CFG[a][b] = value
		SVMOD:Save()
	end
end

-- ---------------------------------------------------------------------
--  Client 32 bits (SunsetUI) : menu VGUI d'origine de SVMod (pages
--  SVMOD:GUI_* toujours présentes), sans DHTML (mémoire -> crash).
--  Joueur : Raccourcis + Options. Superadmin : toutes les pages.
-- ---------------------------------------------------------------------
local function openMenuOld(data)
	local frame = SVMOD:CreateFrame("SVMod")
	local center = frame:GetCenterPanel()
	SVMOD._SettingsPanel = frame

	local function page(sLabel, fn)
		frame:CreateMenuButton(sLabel, TOP, function()
			if IsValid(center) then fn(center) end
		end)
	end

	if data.HasAccess then
		page("Accueil", function(p) SVMOD:GUI_Home(p, data) end)
	end
	page("Raccourcis", function(p) SVMOD:GUI_Shortcuts(p) end)
	page("Options", function(p) SVMOD:GUI_Options(p, data) end)
	if data.HasAccess then
		page("Sièges", function(p) SVMOD:GUI_Seats(p, data) end)
		page("Lumières", function(p) SVMOD:GUI_Lights(p, data) end)
		page("ELS", function(p) SVMOD:GUI_ELS(p, data) end)
		page("Sons", function(p) SVMOD:GUI_Sounds(p, data) end)
		page("Dégâts", function(p) SVMOD:GUI_Damage(p, data) end)
		page("Carburant", function(p) SVMOD:GUI_Fuel(p, data) end)
		page("Autres", function(p) SVMOD:GUI_Others(p, data) end)
		page("Véhicules", function(p) SVMOD:GUI_Vehicles(p, data) end)
	end
	frame:CreateMenuButton("Fermer", BOTTOM, function() frame:Remove() end)

	if data.HasAccess then
		SVMOD:GUI_Home(center, data)
	else
		SVMOD:GUI_Options(center, data)
	end

	frame:MakePopup()
	-- Avertissement "menu 32 bits" (kit SunsetUI)
	if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(frame) end
end

local function openMenu(data)
	if IsValid(SVMOD._SettingsPanel) then SVMOD._SettingsPanel:Remove() end

	if SunsetUI and SunsetUI.UseLua() then
		return openMenuOld(data)
	end

	local payload = buildPayload(data)
	local json = util.TableToJSON(payload)
	json = string.gsub(json, "</", "<\\/")

	local pnl = vgui.Create("DHTML")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
	pnl:MakePopup()
	SVMOD._SettingsPanel = pnl

	local function closeMenu()
		if not IsValid(pnl) then return end
		pnl:QueueJavascript("if(window.closeUI)closeUI()")
		timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
	end

	-- Changement d'un réglage (toggle / slider / color)
	pnl:AddFunction("gmod", "apply", function(js)
		local a = util.JSONToTable(js)
		if not a or not a.set then return end
		local set = a.set

		if a.kind == "color" then
			net.Start("SV_Settings")
			net.WriteString(set.category)
			net.WriteString(set.name)
			net.WriteUInt(3, 2)
			net.WriteColor(Color(math.Clamp(a.r or 0, 0, 255), math.Clamp(a.g or 0, 0, 255), math.Clamp(a.b or 0, 0, 255)))
			net.SendToServer()
			return
		end

		if a.kind == "toggle" then
			local value = a.value and true or false
			if set.scope == "server" then
				net.Start("SV_Settings")
				net.WriteString(set.category)
				net.WriteString(set.name)
				net.WriteUInt(0, 2)
				net.WriteBool(value)
				net.SendToServer()
			else
				setClientCFG(set.path, value)
			end
		elseif a.kind == "slider" then
			local actual = (tonumber(a.value) or 0) * (set.scale or 1)
			if set.scope == "server" then
				net.Start("SV_Settings")
				net.WriteString(set.category)
				net.WriteString(set.name)
				net.WriteUInt(1, 2)
				net.WriteFloat(actual)
				net.SendToServer()
			else
				setClientCFG(set.path, actual)
			end
		end
	end)

	-- Actions diverses
	pnl:AddFunction("gmod", "action", function(name, arg)
		if name == "close" then
			closeMenu()
		elseif name == "openurl" then
			if isstring(arg) and #arg > 0 then gui.OpenURL(arg) end
		elseif name == "addonstate" then
			SVMOD:SetAddonState(tonumber(arg) == 1)
			closeMenu()
		elseif name == "perf" then
			local m = tonumber(arg) or 0
			SVMOD.CFG.Lights.DrawProjectedLights = (m >= 1)
			SVMOD.CFG.Lights.DrawShadows = (m >= 2)
			SVMOD.CFG.Damage.DrawSmoke = (m >= 1)
			SVMOD:Save()
		elseif name == "hardreset" then
			net.Start("SV_Settings_HardReset")
			net.WriteBool(true) -- anti netscan
			net.SendToServer()
			closeMenu()
		elseif name == "enterprise" then
			net.Start("SV_Settings")
			net.WriteString("Contributor")
			net.WriteString("EnterpriseID")
			net.WriteUInt(1, 2)
			net.WriteFloat(math.Clamp(tonumber(arg) or 0, 0, 65535))
			net.SendToServer()
			SVMOD:SetAddonState(false)
			SVMOD:SetAddonState(true)
			closeMenu()
		elseif name == "gotopump" then
			net.Start("SV_Settings_GoToFuelPump")
			net.WriteUInt(tonumber(arg) or 0, 5)
			net.SendToServer()
			closeMenu()
		elseif name == "getpistol" then
			net.Start("SV_Settings_GetFuelPumpCreatorPistol")
			net.SendToServer()
			closeMenu()
		elseif name == "updatevehicles" then
			SVMOD:Data_Update()
			closeMenu()
		elseif name == "editvehicle" then
			if isstring(arg) and #arg > 0 then
				net.Start("SV_Editor_Open")
				net.WriteString(arg)
				net.SendToServer()
				closeMenu()
			end
		elseif name == "contribkey" then
			local key = string.Trim(isstring(arg) and arg or "")
			SVMOD.CFG.Contributor.Key = key

			http.Fetch("https://api.svmod.com/check_serial.php?serial=" .. key, function(_, _, _, code)
				if code == 200 then
					SVMOD.CFG.Contributor.IsEnabled = true
					SVMOD:Save()
					notification.AddLegacy("Clé contributeur validée.", NOTIFY_GENERIC, 5)
					-- Le payload est construit à l'ouverture du menu : il faut le
					-- rouvrir pour que les lignes deviennent cliquables.
					closeMenu()
				else
					notification.AddLegacy("Clé contributeur invalide.", NOTIFY_ERROR, 5)
				end
			end, function()
				notification.AddLegacy("Le serveur svmod.com ne répond pas.", NOTIFY_ERROR, 5)
			end)
		end
	end)

	-- Réassignation d'un raccourci clavier (capture Lua : clavier + souris)
	pnl:AddFunction("gmod", "rebind", function(index)
		index = tonumber(index)
		local sc = SVMOD.Shortcuts[index]
		if not sc then return end

		hook.Remove("Think", "SV_SettingsRebind")

		-- petit délai pour ignorer le clic qui a lancé la capture
		timer.Simple(0.25, function()
			if not IsValid(pnl) then return end

			hook.Add("Think", "SV_SettingsRebind", function()
				if not IsValid(pnl) then
					hook.Remove("Think", "SV_SettingsRebind")
					return
				end

				local function finish(key)
					sc.Key = key
					SVMOD:Save()
					hook.Remove("Think", "SV_SettingsRebind")
					if IsValid(pnl) then
						pnl:QueueJavascript(string.format("if(window.setKeybind)setKeybind(%d,%q)",
							index, keyName(key)))
					end
				end

				-- ESC annule (garde la touche actuelle)
				if input.IsKeyDown(KEY_ESCAPE) then finish(sc.Key) return end

				for k = KEY_FIRST, KEY_LAST do
					if k ~= KEY_ESCAPE and input.IsKeyDown(k) then finish(k) return end
				end
				for m = MOUSE_FIRST, MOUSE_LAST do
					if input.IsMouseDown(m) then finish(m) return end
				end
			end)
		end)
	end)

	pnl.OnRemove = function()
		hook.Remove("Think", "SV_SettingsRebind")
		if SVMOD._SettingsPanel == pnl then SVMOD._SettingsPanel = nil end
	end

	-- Demande la liste des pompes (rempli l'onglet Carburant en async)
	if data.HasAccess then
		net.Start("SV_Settings_GetFuelPump")
		net.SendToServer()
	end
end

-- ---------------------------------------------------------------------
--  Réception de la configuration (protocole d'origine, ordre INCHANGÉ)
-- ---------------------------------------------------------------------
net.Receive("SV_Settings", function()
	local data = {}

	data.HasAccess = net.ReadBool()

	data.Status = net.ReadBool()
	data.LastVehicleUpdate = net.ReadString()
	data.ConflictList = net.ReadString()

	if data.HasAccess then
		data.IsSwitchEnabled = net.ReadBool()
		data.IsKickEnabled = net.ReadBool()
		data.IsLockEnabled = net.ReadBool()
		data.AllowWeaponsInVehicle = net.ReadBool()

		data.AreHeadlightsEnabled = net.ReadBool()
		data.TurnOffHeadlightsOnExit = net.ReadBool()
		data.TimeTurnOffHeadlights = net.ReadFloat()
		data.AreHazardLightsEnabled = net.ReadBool()
		data.TurnOffHazardOnExit = net.ReadBool()
		data.TimeTurnOffHazard = net.ReadFloat()
		data.AreReverseLightsEnabled = net.ReadBool()

		data.AreFlashingLightsEnabled = net.ReadBool()
		data.TurnOffFlashingLightsOnExit = net.ReadBool()
		data.TimeTurnOffFlashingLights = net.ReadFloat()
		data.TimeTurnOffSound = net.ReadFloat()

		data.HornIsEnabled = net.ReadBool()

		data.PhysicsMultiplier = math.Round(net.ReadFloat(), 2)
		data.BulletMultiplier = math.Round(net.ReadFloat(), 2)
		data.CarbonisedChance = math.Round(net.ReadFloat(), 2)
		data.SmokePercent = math.Round(net.ReadFloat(), 2)
		data.WheelShotMultiplier = math.Round(net.ReadFloat(), 2)
		data.WheelCollisionMultiplier = math.Round(net.ReadFloat(), 2)
		data.TimeBeforeWheelIsPunctured = math.Round(net.ReadFloat(), 2)
		data.DriverMultiplier = math.Round(net.ReadFloat(), 2)
		data.PassengerMultiplier = math.Round(net.ReadFloat(), 2)
		data.PlayerExitMultiplier = math.Round(net.ReadFloat(), 2)

		data.FuelIsEnabled = net.ReadBool()
		data.FuelMultiplier = math.Round(net.ReadFloat(), 2)

		data.IsHUDEnabled = net.ReadBool()
		data.HUDPositionX = net.ReadFloat()
		data.HUDPositionY = net.ReadFloat()
		data.HUDSize = net.ReadUInt(9) -- max: 511
		data.HUDColor = net.ReadColor()
		data.CustomSuspension = math.Round(net.ReadFloat(), 2)
		data.TimeDeploySpikeStrips = math.Round(net.ReadFloat(), 2)

		data.EnterpriseID = net.ReadFloat()
	end

	openMenu(data)
end)

-- ---------------------------------------------------------------------
--  Liste des pompes à essence (async) -> poussée vers le menu DHTML
-- ---------------------------------------------------------------------
net.Receive("SV_Settings_GetFuelPump", function()
	local count = net.ReadUInt(5) -- max: 31
	local rows = {}
	for i = 1, count do
		local model = net.ReadString()
		local isCompiled = net.ReadBool()
		local mapCreationID = net.ReadUInt(16) -- max: 65535
		local position = net.ReadVector()
		local angle = net.ReadAngle()
		local price = net.ReadUInt(16) -- max: 65535

		if not isCompiled then mapCreationID = -1 end

		rows[#rows + 1] = {
			i,
			model,
			mapCreationID,
			math.Round(position.x) .. ", " .. math.Round(position.y) .. ", " .. math.Round(position.z),
			price,
		}
	end

	local pnl = SVMOD._SettingsPanel
	if IsValid(pnl) then
		local js = string.gsub(util.TableToJSON(rows), "</", "<\\/")
		pnl:QueueJavascript("if(window.setPumps)setPumps(" .. js .. ")")
	end
end)

