-- oink.industries
-- lua source: addons/sunseteasy_speedometer/lua/autorun/client/cl_sunseteasy_speedometer.lua
-- =====================================================================
--  Sunset EasyRP — Compteur de vitesse (sunseteasy_speedometer) — CLIENT
--  Fichier CLIENT (auto-téléchargé depuis lua/autorun/client).
--
--  Compteur style A45 AMG rendu en DHTML (HTML/CSS embarqué, AUCUNE
--  ressource réseau) :
--    - Vitesse en gros chiffres blancs, en bas à droite de l'écran
--      (au-dessus du badge SAFEZONE).
--    - De chaque côté, une rangée de barres qui s'étend HORIZONTALEMENT
--      vers l'extérieur avec les tours/minute (hautes près du chiffre,
--      dégressives vers l'extérieur, barres éteintes invisibles) :
--      jaune → orange → rouge près du rupteur, pulsation au rupteur.
--
--  Régime moteur :
--    - RÉEL quand c'est possible : le serveur lit Vehicle:GetRPM()
--      (simulation moteur Source, serveur uniquement — vérifié sur le
--      wiki Facepunch) et l'envoie au conducteur 10x/s
--      (cf. sv_sunseteasy_speedometer.lua).
--    - Sinon, repli : boîte de vitesses SIMULÉE côté client à partir de
--      la vitesse (marche avec tout, passagers inclus).
--
--  Vitesse : VC_getSpeedKmH() de VCMod si dispo (même valeur que le
--  compteur VCMod), sinon vélocité * UnitsToKmh (0.09144 = convention
--  VCMod, 1 unité Source = 1 pouce).
--
--  Le Lua pousse les valeurs ~20x/s ; le JavaScript interpole à 60 fps
--  (montée rapide, descente plus douce) pour l'effet gonfle/dégonfle.
--
--  Convar client : sunseteasy_speedo 0/1 -> masquer/afficher le compteur.
-- =====================================================================

SunsetSpeedo = SunsetSpeedo or {}

-- ---------------------------------------------------------------------
--  Config
-- ---------------------------------------------------------------------
SunsetSpeedo.Config = {
	Unit         = "km/h",                      -- "km/h" ou "mph" (affichage uniquement)
	UnitsToKmh   = 0.09144,                     -- unités Source/s -> km/h (convention VCMod)
	UseRealRPM   = true,                        -- régime réel envoyé par le serveur si dispo
	Width        = 0.2023,                      -- largeur du compteur (fraction de l'écran) -- réduit de 30% puis de 15%
	-- Position : en BAS A DROITE (le bas centre est pris par le HUD de metier /
	-- grade). La marge du bas laisse la place au badge SAFEZONE de opti_gms_zone
	-- (ancre X 0.88 / Y 0.96) qui s'affiche juste en dessous.
	RightMargin  = 0.012,                       -- marge a droite du compteur (fraction de l'écran)
	BottomMargin = 0.085,                       -- marge sous le compteur (fraction de l'écran)
	ShowGear     = true,                        -- petit indicateur de rapport (N/R/1..6)
	Segments     = 16,                          -- nombre de barres par rangée
	-- Bornes BASSES de chaque rapport (km/h). Le dernier va jusqu'à TopSpeed.
	--   1: 0-80  2: 80-120  3: 120-150  4: 150-170  5: 170-200  6: 200-250
	Gears        = { 0, 80, 120, 150, 170, 200 },
	TopSpeed     = 250,                         -- km/h : rupteur en dernier rapport (repli simulé)
	UpdateRate   = 0.05,                        -- cadence d'envoi Lua -> JS (s)
}

local CFG = SunsetSpeedo.Config

local cv_enabled = CreateClientConVar("sunseteasy_speedo", "1", true, false,
	"Affiche le compteur de vitesse en véhicule (0 = masqué)")

-- Nettoyage en cas de rechargement Lua
if IsValid(SunsetSpeedo.Panel) then SunsetSpeedo.Panel:Remove() end
SunsetSpeedo.Panel = nil

-- Régime réel poussé par le serveur (sv_sunseteasy_speedometer.lua)
net.Receive("sunseteasy_speedo_rpm", function()
	SunsetSpeedo.NetRPM     = math.Clamp(net.ReadFloat(), 0, 1)
	SunsetSpeedo.NetRPMTime = SysTime()
end)

-- ---------------------------------------------------------------------
--  Gabarit HTML (jetons {{X}}, même principe que sunseteasy_crash)
-- ---------------------------------------------------------------------
local function tmpl(html, vars)
	return (html:gsub("{{(%w+)}}", function(k) return vars[k] or "" end))
end

-- Les tailles sont en vw (relatives à la LARGEUR DU PANEL, pas de
-- l'écran) donc le rendu suit la résolution sans rien recalculer.
local SPEEDO_HTML = [==[
<!DOCTYPE html>
<html><head><meta charset="utf-8"><style>
	* { margin:0; padding:0; border:0; }
	html, body { width:100%; height:100%; background:transparent; overflow:hidden; }
	body { font-family:'Bahnschrift','Segoe UI',Arial,sans-serif; -webkit-font-smoothing:antialiased; }

	/* Rangées horizontales de barres (régime) : hautes près de la vitesse,
	   de plus en plus courtes vers l'extérieur. Les barres éteintes sont
	   INVISIBLES (opacité 0) : pas de rail gris. */
	.bars { position:absolute; bottom:20%; height:48%; width:34vw; }
	#barsL { left:1vw;  transform-origin:100% 100%; }
	#barsR { right:1vw; transform-origin:0% 100%; }
	.bar { position:absolute; bottom:0; border-radius:.3vw; opacity:0; }

	#center { position:absolute; left:0; bottom:0; width:100%; text-align:center;
		display:flex; flex-direction:column; align-items:center; }
	#speed {
		font-size:16.5vw; font-weight:800; color:#ffffff; line-height:.95;
		font-stretch:expanded; letter-spacing:.1vw;
		text-shadow:0 0 1vw rgba(0,0,0,.85), 0 0 2.4vw rgba(0,0,0,.6);
	}
	#gear {
		font-size:4.4vw; font-weight:700; color:#ffce4f; letter-spacing:.2vw;
		margin:.3vw 0 .3vw 0;
		text-shadow:0 0 .8vw rgba(0,0,0,.9);
	}

	/* Essence + état (texte sous la vitesse, alimentés par SVMod si présent) */
	#stats {
		display:flex; justify-content:center; align-items:baseline; gap:3.6vw;
		margin-top:.4vw; margin-bottom:1vw;
	}
	.stat { display:flex; align-items:baseline; gap:.8vw; }
	.statlab {
		font-size:4vw; font-weight:600; color:#d8dcf0;
		text-shadow:0 0 .9vw rgba(0,0,0,.9), 0 0 2vw rgba(0,0,0,.6);
	}
	.statval {
		font-size:4.4vw; font-weight:800; color:#fff;
		text-shadow:0 0 .9vw rgba(0,0,0,.9), 0 0 2vw rgba(0,0,0,.6);
	}

	/* Rupteur : pulsation rouge */
	body.lim #speed { text-shadow:0 0 1vw rgba(0,0,0,.85), 0 0 2.4vw rgba(255,46,46,.85); }
	body.lim .bars { animation:limp .28s linear infinite alternate; }
	@keyframes limp { from { opacity:.55; } to { opacity:1; } }
</style></head>
<body>
	<div id="barsL" class="bars"></div>
	<div id="barsR" class="bars"></div>
	<div id="center">
		<div id="speed">0</div>
		<div id="gear" style="display:{{GEARDISPLAY}}">N</div>
		<div id="stats">
			<div class="stat" id="fuelStat" style="display:none">
				<span class="statlab">Essence :</span>
				<span class="statval" id="fuelVal">--</span>
			</div>
			<div class="stat" id="healthStat" style="display:none">
				<span class="statlab">État :</span>
				<span class="statval" id="healthVal">--</span>
			</div>
		</div>
	</div>
<script>
	var speedEl = document.getElementById('speed');
	var gearEl  = document.getElementById('gear');
	var barsLEl = document.getElementById('barsL');
	var barsREl = document.getElementById('barsR');

	var N = {{SEGMENTS}};

	// Dégradé jaune -> orange -> rouge (bas -> haut des colonnes)
	var STOPS = [[0,255,198,58],[0.4,255,138,30],[0.72,255,70,18],[1,255,10,40]];
	function colAt(t) {
		t = Math.max(0, Math.min(t, 1));
		for (var i = 1; i < STOPS.length; i++) {
			if (t <= STOPS[i][0]) {
				var a = STOPS[i-1], b = STOPS[i];
				var f = (t - a[0]) / (b[0] - a[0]);
				return [Math.round(a[1]+(b[1]-a[1])*f), Math.round(a[2]+(b[2]-a[2])*f), Math.round(a[3]+(b[3]-a[3])*f)];
			}
		}
		return [255,10,40];
	}

	// i=0 = barre intérieure (près de la vitesse), la plus haute ; le
	// remplissage part du centre et s'étend vers l'extérieur avec le régime.
	function mkRow(host, mirrored) {
		var arr = [];
		var cell = 100 / N;
		for (var i = 0; i < N; i++) {
			var d = document.createElement('div');
			d.className = 'bar';
			var slot = mirrored ? (N - 1 - i) : i;
			d.style.left = (slot * cell) + '%';
			d.style.width = (cell * 0.64) + '%';
			d.style.height = (100 - (i / (N - 1)) * 72) + '%';
			var c = colAt(i / (N - 1)).join(',');
			d.style.background = 'rgba(' + c + ',.95)';
			d.style.boxShadow = '0 0 1.2vw rgba(' + c + ',.65)';
			d._q = 0;
			host.appendChild(d);
			arr.push(d);
		}
		return arr;
	}
	var BL = mkRow(barsLEl, true), BR = mkRow(barsREl, false);

	function paint(r) {
		var lvl = r * N;
		for (var i = 0; i < N; i++) {
			var a = Math.max(0, Math.min(lvl - i, 1));
			var q = Math.round(a * 20);
			if (BL[i]._q !== q) {
				BL[i]._q = q;
				var o = (q === 0) ? 0 : a;
				BL[i].style.opacity = o;
				BR[i].style.opacity = o;
			}
		}
		// Les rangées "gonflent" légèrement avec le régime
		var sc = 'scale(' + (1 + r * 0.05).toFixed(3) + ')';
		// SUNSET PERF 24/09/2026 : on n'ecrit le style que s'il change (sinon
		// repeinture de la page a chaque image)
		if (sc !== lastSc) {
			lastSc = sc;
			barsLEl.style.transform = sc;
			barsREl.style.transform = sc;
		}
	}
	var lastSc = '';

	// Cibles poussées par le Lua / valeurs courantes interpolées
	var tSpeed = 0, tRpm = 0, tGear = 'N';
	var cSpeed = 0, cRpm = 0;

	// SUNSET PERF 24/09/2026 : la boucle d'animation s'arrete une fois
	// l'affichage stable ; toute nouvelle valeur (update / sweep) la relance.
	var running = false;
	function kick() {
		if (running) return;
		running = true;
		requestAnimationFrame(frame);
	}

	function update(s, r, g) { tSpeed = s; tRpm = r; tGear = g; kick(); }

	// Essence + état poussés par le Lua (valeur < 0 => masqué).
	var fuelStat   = document.getElementById('fuelStat');
	var healthStat = document.getElementById('healthStat');
	var fuelVal    = document.getElementById('fuelVal');
	var healthVal  = document.getElementById('healthVal');

	function updateExtra(fuel, health) {
		if (fuel < 0) {
			fuelStat.style.display = 'none';
		} else {
			if (fuel > 100) fuel = 100;
			fuelStat.style.display = 'flex';
			fuelVal.textContent = Math.round(fuel) + '%';
			fuelVal.style.color = (fuel <= 15) ? '#ff6b6b' : '#ffce4f';
		}
		if (health < 0) {
			healthStat.style.display = 'none';
		} else {
			if (health > 100) health = 100;
			healthStat.style.display = 'flex';
			healthVal.textContent = Math.round(health) + '%';
			// Vert (100%) -> rouge (0%)
			var h = health / 100;
			var r = Math.round(231 + (46  - 231) * h);
			var g = Math.round(76  + (204 - 76)  * h);
			var b = Math.round(60  + (113 - 60)  * h);
			healthVal.style.color = 'rgb(' + r + ',' + g + ',' + b + ')';
		}
	}
	window.updateExtra = updateExtra;

	// Balayage de démarrage (0 -> rupteur -> 0), comme un vrai combiné.
	// Rejoué par le Lua à chaque entrée en véhicule via sweep().
	var sweepEnd = performance.now() + 1400;
	function sweep() { sweepEnd = performance.now() + 1400; cSpeed = 0; tSpeed = 0; tRpm = 0; kick(); }

	// SUNSET PERF 24/09/2026 : derniers textes / classe ecrits (on ne touche
	// au DOM que lorsqu'une valeur affichee change)
	var lastSpeed = null, lastGear = null, lastCls = null;

	function frame(now) {
		var r;
		var sweeping = now < sweepEnd;
		if (sweeping) {
			var p = 1 - (sweepEnd - now) / 1400;
			r = Math.sin(p * Math.PI);
			cRpm = 0;
		} else {
			// Montée rapide, redescente plus douce : effet gonfle/dégonfle
			cRpm += (tRpm - cRpm) * (tRpm > cRpm ? 0.20 : 0.10);
			// SUNSET PERF 24/09/2026 : cale sur la cible une fois l'ecart invisible
			if (Math.abs(tRpm - cRpm) < 0.001) cRpm = tRpm;
			r = cRpm;
		}
		cSpeed += (tSpeed - cSpeed) * 0.35;
		if (Math.abs(tSpeed - cSpeed) < 0.01) cSpeed = tSpeed; // SUNSET PERF 24/09/2026

		var sp = Math.round(cSpeed);
		if (sp !== lastSpeed) { lastSpeed = sp; speedEl.textContent = sp; }
		if (tGear !== lastGear) { lastGear = tGear; gearEl.textContent = tGear; }
		paint(r);

		var cls = (r > 0.9) ? 'lim' : '';
		if (cls !== lastCls) { lastCls = cls; document.body.className = cls; }

		// SUNSET PERF 24/09/2026 : affichage stable -> la boucle s'arrete
		if (!sweeping && cRpm === tRpm && cSpeed === tSpeed) { running = false; return; }
		requestAnimationFrame(frame);
	}
	kick();
</script>
</body></html>
]==]

-- ---------------------------------------------------------------------
--  Panel DHTML
-- ---------------------------------------------------------------------
-- SUNSET PERF 24/09/2026 : derniers appels JS envoyes a la page (on ne
-- renvoie pas un appel identique) ; remis a zero a chaque nouveau panel.
local sLastUpdate, sLastExtra

local function createPanel()
	if IsValid(SunsetSpeedo.Panel) then SunsetSpeedo.Panel:Remove() end
	sLastUpdate, sLastExtra = nil, nil -- SUNSET PERF 24/09/2026

	local w = math.Clamp(math.floor(ScrW() * CFG.Width), 286, 595)
	local h = math.floor(w * 0.40)

	local pnl = vgui.Create("DHTML")
	pnl:SetSize(w, h)
	pnl:SetPos(ScrW() - w - math.floor(ScrW() * CFG.RightMargin), ScrH() - h - math.floor(ScrH() * CFG.BottomMargin))
	pnl:SetMouseInputEnabled(false)
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetHTML(tmpl(SPEEDO_HTML, {
		GEARDISPLAY = CFG.ShowGear and "block" or "none",
		SEGMENTS    = tostring(CFG.Segments or 14),
	}))
	pnl:SetVisible(false)

	SunsetSpeedo.Panel = pnl
	return pnl
end

-- Reconstruit le panel si la résolution change
hook.Add("OnScreenSizeChanged", "SunsetSpeedo.Rebuild", function()
	if IsValid(SunsetSpeedo.Panel) then createPanel() end
end)

-- ---------------------------------------------------------------------
--  Calcul du régime simulé (repli quand le régime réel n'arrive pas)
-- ---------------------------------------------------------------------
local rev = 0 -- montée de régime à l'arrêt (accélérateur enfoncé, véhicule immobile)

local function computeState(kmh, reversing, throttle, dt)
	local rpm, gearLabel

	if kmh < 2 then
		-- Ralenti, avec coup d'accélérateur possible à l'arrêt
		if throttle then
			rev = math.min(rev + dt * 1.6, 1)
		else
			rev = math.max(rev - dt * 2.2, 0)
		end
		rpm = 0.09 + math.sin(SysTime() * 3) * 0.012 + rev * 0.55
		gearLabel = "N"
	elseif reversing then
		rev = 0
		rpm = math.min(0.25 + (kmh / 50) * 0.6, 0.95)
		gearLabel = "R"
	else
		rev = 0
		local gears = CFG.Gears
		local g = #gears
		for i = 1, #gears - 1 do
			if kmh < gears[i + 1] then g = i break end
		end
		local lo = gears[g]
		local hi = (g < #gears) and gears[g + 1] or math.max(CFG.TopSpeed, lo + 1)
		local frac = math.Clamp((kmh - lo) / (hi - lo), 0, 1)
		-- Retombe à 0.25 juste après le passage, remonte vers le rupteur
		rpm = 0.25 + frac * ((g < #gears) and 0.72 or 0.75)
		if throttle then rpm = math.min(rpm + 0.03, 1) end
		gearLabel = tostring(g)
	end

	return math.Clamp(rpm, 0, 1), gearLabel
end

-- ---------------------------------------------------------------------
--  Détection d'une VRAIE voiture conduisible
--  (sinon "Sit Anywhere"/sièges posés afficheraient le compteur : leur
--  siège est un prop_vehicle_prisoner_pod parenté à un prop quelconque,
--  pas à une voiture).
-- ---------------------------------------------------------------------
local DRIVEABLE = {
	prop_vehicle_jeep    = true,  -- voitures Source (TDM/LW/scriptées + VCMod)
	prop_vehicle_airboat = true,
}

local function isRealCar(ent)
	if not IsValid(ent) then return false end
	-- Un prisoner_pod n'est JAMAIS une voiture en soi : c'est soit un siège
	-- passager (parenté à une voiture -> résolu via le parent), soit un siège
	-- "Sit Anywhere". /!\ VCMod colle VC_getSpeedKmH sur TOUS les
	-- prop_vehicle_*, pods inclus : on ne peut donc PAS s'y fier ici.
	if ent:GetClass() == "prop_vehicle_prisoner_pod" then return false end
	if DRIVEABLE[ent:GetClass()] then return true end
	-- VCMod attache ses méthodes à la vraie voiture
	if isfunction(ent.VC_getSpeedKmH) then return true end
	-- Frameworks scriptés (simfphys, LVS, sCars)
	if ent.IsSimfphyscar or ent.LVS or ent.IsScar then return true end
	return false
end

-- Renvoie la voiture pilotée/occupée par le joueur, ou nil si ce n'en est
-- pas une (Sit Anywhere, chaise, etc.).
local function resolveCar(ply)
	local veh = ply:GetVehicle()
	if not IsValid(veh) then return nil end
	if isRealCar(veh) then return veh end                 -- conducteur d'une voiture Source
	if veh:GetClass() == "prop_vehicle_prisoner_pod" then -- passager : remonter au parent
		local parent = veh:GetParent()
		if isRealCar(parent) then return parent end
	end
	return nil
end

-- ---------------------------------------------------------------------
--  Boucle principale
-- ---------------------------------------------------------------------
local nextPush = 0

-- SUNSET PERF 24/09/2026 : hors voiture (ou compteur desactive), le panel
-- DHTML n'est plus garde en vie indefiniment : masque, puis detruit au bout
-- de 5 s (le process Chromium arrete de tourner pour rien). Il est recree
-- automatiquement a la montee suivante (createPanel + balayage).
local DESTROY_DELAY = 5
local fNoCarSince

local function hidePanel(pnl, bNoCar, now)
	if not IsValid(pnl) then fNoCarSince = nil return end
	pnl:SetVisible(false)
	if not bNoCar then fNoCarSince = nil return end
	fNoCarSince = fNoCarSince or now
	if now - fNoCarSince >= DESTROY_DELAY then
		pnl:Remove()
		SunsetSpeedo.Panel = nil
		fNoCarSince = nil
	end
end

hook.Add("Think", "SunsetSpeedo.Think", function()
	local now = SysTime()
	if now < nextPush then return end
	local dt = CFG.UpdateRate
	nextPush = now + dt

	local pnl = SunsetSpeedo.Panel

	local ply = LocalPlayer()
	if not IsValid(ply) or not cv_enabled:GetBool() then
		hidePanel(pnl, true, now) -- SUNSET PERF 24/09/2026
		SunsetSpeedo.Showing = false
		SunsetSpeedo.tLua = nil
		return
	end

	-- Client 32 bits (SunsetUI) : pas de DHTML (mémoire -> crash), le même
	-- compteur est dessiné en HUDPaint à partir de SunsetSpeedo.tLua.
	local bLua = SunsetUI and SunsetUI.UseLua()
	if bLua and IsValid(pnl) then
		pnl:Remove()
		SunsetSpeedo.Panel = nil
		pnl = nil
	end

	local kmh, reversing, throttle = 0, false, false
	local show = false

	-- Uniquement sur une VRAIE voiture (pas Sit Anywhere / chaises)
	local car = resolveCar(ply)
	if car then
		local vel = car:GetVelocity()
		kmh = vel:Length() * CFG.UnitsToKmh
		-- VCMod dispo ? on prend SA vitesse pour matcher son compteur
		if isfunction(car.VC_getSpeedKmH) then
			local ok, v = pcall(car.VC_getSpeedKmH, car)
			if ok and isnumber(v) then kmh = math.abs(v) end
		end
		reversing = kmh > 3 and vel:GetNormalized():Dot(car:GetForward()) < -0.5
		local isDriver = isfunction(car.GetDriver) and car:GetDriver() == ply
		throttle = isDriver and ply:KeyDown(IN_FORWARD)
		show = true
	end

	-- HUD masqué (cl_drawhud 0) ou menu Échap ouvert -> on cache
	if show and (gui.IsGameUIVisible() or not GetConVar("cl_drawhud"):GetBool()) then
		show = false
	end

	SunsetSpeedo.Showing = show

	if not show then
		if bLua then
			-- Lua : balayage rejoué à la prochaine entrée (pas en sortie d'Échap)
			if car == nil then SunsetSpeedo.tLua = nil end
			if SunsetSpeedo.tLua then SunsetSpeedo.tLua.bHidden = true end
			return
		end
		-- SUNSET PERF 24/09/2026 : destruction differee seulement hors voiture
		-- (menu Echap / cl_drawhud 0 en voiture : simplement masque, comme avant)
		hidePanel(pnl, car == nil, now)
		return
	end
	fNoCarSince = nil -- SUNSET PERF 24/09/2026

	local tLua
	if bLua then
		tLua = SunsetSpeedo.tLua
		if not tLua then
			-- Entrée en véhicule : balayage de démarrage (0 -> rupteur -> 0)
			tLua = { fSweepEnd = RealTime() + 1.4, cSpeed = 0, cRpm = 0, tSpeed = 0, tRpm = 0, sGear = "N", fFuel = -1, fHealth = -1 }
			SunsetSpeedo.tLua = tLua
		end
		tLua.bHidden = false
	else
		if not IsValid(pnl) then pnl = createPanel() end
		if not pnl:IsVisible() then
			pnl:SetVisible(true)
			-- Rejoue le balayage de démarrage à chaque entrée en véhicule
			pnl:QueueJavascript("if(window.sweep)sweep()")
			sLastUpdate = nil -- SUNSET PERF 24/09/2026 : sweep() remet les cibles JS a 0 -> on renvoie
		end
	end

	local rpm, gearLabel = computeState(kmh, reversing, throttle, dt)

	-- Régime RÉEL du moteur Source si le serveur nous l'envoie (conducteur
	-- uniquement, < 0.4 s d'ancienneté), sinon on garde la simulation.
	if CFG.UseRealRPM
		and SunsetSpeedo.NetRPMTime and SysTime() - SunsetSpeedo.NetRPMTime < 0.4 then
		rpm = SunsetSpeedo.NetRPM
	end

	local shown = CFG.Unit == "mph" and (kmh / 1.60934) or kmh
	if tLua then
		tLua.tSpeed, tLua.tRpm, tLua.sGear = math.floor(shown + 0.5), rpm, gearLabel
	else
		-- SUNSET PERF 24/09/2026 : appel JS envoye seulement si une valeur change
		local sUpdate = string.format("if(window.update)update(%d,%.3f,%q)",
			math.floor(shown + 0.5), rpm, gearLabel)
		if sUpdate ~= sLastUpdate then
			sLastUpdate = sUpdate
			pnl:QueueJavascript(sUpdate)
		end
	end

	-- Jauges essence + santé fournies par SVMod (sunseteasy_svmod).
	-- Lues directement sur l'entité (aucune dépendance dure : si SVMod est
	-- absent, les champs sont nil / NW2 = 0 -> jauges masquées côté JS).
	--   Essence : champs SV_Fuel / SV_MaxFuel (réseautés aux occupants)
	--   Santé   : NW2Int SV_Health / SV_MaxHealth
	local fuelPct, healthPct = -1, -1

	local maxFuel = car.SV_MaxFuel
	if isnumber(maxFuel) and maxFuel > 0 and isnumber(car.SV_Fuel) then
		fuelPct = math.Clamp(car.SV_Fuel / maxFuel * 100, 0, 100)
	end

	local maxHP = car:GetNW2Int("SV_MaxHealth", 0)
	if maxHP > 0 then
		healthPct = math.Clamp(car:GetNW2Int("SV_Health", 0) / maxHP * 100, 0, 100)
	end

	if tLua then
		tLua.fFuel, tLua.fHealth = fuelPct, healthPct
		return
	end

	-- SUNSET PERF 24/09/2026 : idem, seulement si essence / etat changent
	local sExtra = string.format("if(window.updateExtra)updateExtra(%.1f,%.1f)",
		fuelPct, healthPct)
	if sExtra ~= sLastExtra then
		sLastExtra = sExtra
		pnl:QueueJavascript(sExtra)
	end
end)

-- ---------------------------------------------------------------------
--  Version Lua du compteur (clients 32 bits) : mêmes proportions que la
--  page HTML (unités en % de la largeur du compteur), dessinée en HUDPaint.
-- ---------------------------------------------------------------------
local tStops = { { 0, 255, 198, 58 }, { 0.4, 255, 138, 30 }, { 0.72, 255, 70, 18 }, { 1, 255, 10, 40 } }
local tBarCols, iBarColsN = {}, 0
local cGear     = Color(255, 206, 79)
local cStatLab  = Color(216, 220, 240)
local cFuelLow  = Color(255, 107, 107)
local cShadow   = Color(0, 0, 0, 170)
local cHealth   = Color(0, 0, 0)
local cBarTmp   = Color(0, 0, 0)

-- Dégradé jaune -> orange -> rouge, précalculé par barre
local function BarColors(n)
	if iBarColsN == n then return tBarCols end
	tBarCols, iBarColsN = {}, n
	for i = 0, n - 1 do
		local t = (n > 1) and i / (n - 1) or 0
		local c = Color(255, 10, 40)
		for k = 2, #tStops do
			if t <= tStops[k][1] then
				local a, b = tStops[k - 1], tStops[k]
				local f = (t - a[1]) / (b[1] - a[1])
				c = Color(a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f)
				break
			end
		end
		tBarCols[i + 1] = c
	end
	return tBarCols
end

local function ShadowText(s, sFont, x, y, c, ax, ay)
	draw.SimpleText(s, sFont, x + 1, y + 2, cShadow, ax, ay)
	draw.SimpleText(s, sFont, x, y, c, ax, ay)
end

hook.Add("HUDPaint", "SunsetSpeedo.Lua", function()
	local t = SunsetSpeedo.tLua
	if not t or t.bHidden or not SunsetUI then return end
	local SUI = SunsetUI

	local w = math.Clamp(math.floor(ScrW() * CFG.Width), 286, 595)
	local h = math.floor(w * 0.40)
	local x0 = ScrW() - w - math.floor(ScrW() * CFG.RightMargin)
	local y0 = ScrH() - h - math.floor(ScrH() * CFG.BottomMargin)
	local vw = w / 100
	local fRem = SUI.R(1)

	-- Interpolation : même dynamique que la boucle JS (réglée pour 60 i/s)
	local now = RealTime()
	local f60 = math.min(FrameTime() * 60, 4)
	local r
	if now < t.fSweepEnd then
		r = math.sin((1 - (t.fSweepEnd - now) / 1.4) * math.pi)
		t.cRpm = 0
	else
		local k = (t.tRpm > t.cRpm) and 0.20 or 0.10
		t.cRpm = t.cRpm + (t.tRpm - t.cRpm) * (1 - (1 - k) ^ f60)
		r = t.cRpm
	end
	t.cSpeed = t.cSpeed + (t.tSpeed - t.cSpeed) * (1 - 0.65 ^ f60)

	-- Deux rangées de barres (régime), hautes près du centre
	local N = CFG.Segments or 16
	local tCols = BarColors(N)
	local fLim = (r > 0.9) and (0.55 + 0.45 * math.abs(math.sin(now * math.pi / 0.28))) or 1
	local fScale = 1 + r * 0.05
	local rowW, rowH = 34 * vw * fScale, 0.48 * h * fScale
	local yBase = y0 + h * 0.80
	local cell = rowW / N
	local bw = cell * 0.64
	local iRad = math.max(1, math.Round(0.3 * vw))
	local xRight = x0 + w - vw - 34 * vw   -- rangée droite : grandit vers la droite
	local xLeftEnd = x0 + vw + 34 * vw     -- rangée gauche : grandit vers la gauche
	local lvl = r * N
	for i = 0, N - 1 do
		local a = math.Clamp(lvl - i, 0, 1)
		if a > 0.025 then
			local bh = rowH * (1 - (N > 1 and i / (N - 1) or 0) * 0.72)
			local c = tCols[i + 1]
			cBarTmp.r, cBarTmp.g, cBarTmp.b, cBarTmp.a = c.r, c.g, c.b, 242 * a * fLim
			draw.RoundedBox(iRad, xRight + i * cell, yBase - bh, bw, bh, cBarTmp)
			draw.RoundedBox(iRad, xLeftEnd - rowW + (N - 1 - i) * cell, yBase - bh, bw, bh, cBarTmp)
		end
	end

	-- Colonne centrale (du bas vers le haut) : essence / état, rapport, vitesse
	local cx = x0 + w / 2
	local fStat = SUI.Font("SemiBold", 4 * vw / fRem)
	local fVal = SUI.Font("Bold", 4.4 * vw / fRem)
	local y = y0 + h - vw

	if t.fFuel >= 0 or t.fHealth >= 0 then
		local tParts = {}
		if t.fFuel >= 0 then
			tParts[#tParts + 1] = { "Essence :", math.Round(math.min(t.fFuel, 100)) .. "%", t.fFuel <= 15 and cFuelLow or cGear }
		end
		if t.fHealth >= 0 then
			local fH = math.min(t.fHealth, 100) / 100
			cHealth.r, cHealth.g, cHealth.b = 231 + (46 - 231) * fH, 76 + (204 - 76) * fH, 60 + (113 - 60) * fH
			tParts[#tParts + 1] = { "État :", math.Round(t.fHealth) .. "%", cHealth }
		end
		local iGap, iInner = 3.6 * vw, 0.8 * vw
		local iTotal = 0
		for k, p in ipairs(tParts) do
			p.wl, p.wv = SUI.TextSize(p[1], fStat), SUI.TextSize(p[2], fVal)
			iTotal = iTotal + p.wl + iInner + p.wv + (k > 1 and iGap or 0)
		end
		local x = cx - iTotal / 2
		for _, p in ipairs(tParts) do
			ShadowText(p[1], fStat, x, y, cStatLab, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			ShadowText(p[2], fVal, x + p.wl + iInner, y, p[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			x = x + p.wl + iInner + p.wv + iGap
		end
		y = y - draw.GetFontHeight(fVal) - 0.4 * vw
	end

	if CFG.ShowGear then
		local fGear = SUI.Font("Bold", 4.4 * vw / fRem)
		ShadowText(t.sGear or "N", fGear, cx, y - 0.3 * vw, cGear, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		y = y - draw.GetFontHeight(fGear) - 0.6 * vw
	end

	local fSpeed = SUI.Font("Bold", 16.5 * vw / fRem)
	ShadowText(tostring(math.Round(t.cSpeed)), fSpeed, cx, y + draw.GetFontHeight(fSpeed) * 0.08, SUI.Col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)


