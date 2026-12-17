-- oink.industries
-- lua source: addons/sunseteasy_crash/lua/autorun/client/cl_sunseteasy_crash.lua
-- =====================================================================
--  Sunset EasyRP — Crash / Reconnexion auto (sunseteasy_crash) — CLIENT
--  Fichier CLIENT (auto-téléchargé depuis lua/autorun/client).
--
--  Deux scénarios, MÊME interface DHTML (HTML/CSS embarqué, aucune
--  ressource réseau) :
--
--   • CRASH / TIMEOUT (détecté par perte des battements serveur) — DÉSACTIVÉ
--       par défaut (C.Enabled = false) : bannière "gros lag" -> menu verrouillé
--       + timer -> retry. (Code conservé, réactivable.)
--
--   • REDÉMARRAGE PROGRAMMÉ (commande serveur sunsetreboot) :
--       bannière "reboot dans MM:SS" (décompte). À la fin, le SERVEUR kicke les
--       joueurs avec un message clair puis redémarre — reconnexion manuelle.
--
--  Les durées utilisent SysTime() (horloge réelle), jamais CurTime() qui se
--  fige quand le serveur ne répond plus.
-- =====================================================================

SunsetCrash = SunsetCrash or {}

-- Config résolue PARESSEUSEMENT avec valeurs de repli (indépendant de
-- l'ordre de chargement sh_ / cl_).
local CFG = {}
local cfgResolved = false
local function resolveCFG()
	if cfgResolved then return end
	cfgResolved = true
	local C = SunsetCrash.Config or {}
	CFG.Enabled        = C.Enabled ~= false
	CFG.Threshold      = C.TimeoutThreshold or 4
	CFG.MenuAfter      = C.MenuAfter or 15
	CFG.RebootTime     = C.RebootTime or 180
	CFG.RetryInterval  = C.RetryInterval or 8
	CFG.Command        = C.ReconnectCommand or "retry"
	CFG.ServerName     = C.ServerName or "Sunset EasyRP"
	CFG.BannerText     = C.BannerText or "Gros lag sur le serveur, patientez..."
	CFG.MenuTitle      = C.MenuTitle or "REDÉMARRAGE DU SERVEUR"
	CFG.MenuDesc       = C.MenuDesc or "Vous serez reconnecté automatiquement."
	CFG.RebootBanner   = C.RebootBannerText or "Un redémarrage du serveur aura lieu dans"
	CFG.Accent         = C.Accent or Color(231, 121, 7)
	CFG.Accent2        = C.Accent2 or Color(246, 184, 46)

	-- Allonge le timeout moteur pour survivre à TOUT le flux (bannière +
	-- crash visuel + décompte). Plancher à 5 min dans tous les cas.
	if C.SetClientTimeout ~= false then
		local want = math.max(300, CFG.MenuAfter + CFG.RebootTime + 60)
		RunConsoleCommand("cl_timeout", tostring(want))
	end
end

-- ---------------------------------------------------------------------
--  État
-- ---------------------------------------------------------------------
SunsetCrash.Started      = SunsetCrash.Started or false   -- a-t-on déjà reçu un battement ?
SunsetCrash.LastBeat     = SunsetCrash.LastBeat or 0      -- SysTime du dernier battement
SunsetCrash.LostAt       = nil                            -- crash : SysTime de la perte
SunsetCrash.LastTry      = nil                            -- SysTime de la dernière tentative
SunsetCrash.Reconnecting = false
SunsetCrash.Preview      = false                          -- démo visuelle (pas de reconnexion)
SunsetCrash.Simulate     = SunsetCrash.Simulate or false  -- test crash réel
SunsetCrash.Reboot       = nil                            -- reboot programmé : { warnEnd, reason }

-- ---------------------------------------------------------------------
--  Helpers
-- ---------------------------------------------------------------------
local function htmlEscape(s)
	s = tostring(s or "")
	s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
	return (s:gsub("\n", "<br>"))
end

local function cssColor(c) return ("rgb(%d,%d,%d)"):format(c.r, c.g, c.b) end

local function tmpl(s, vars)
	return (s:gsub("{{(%w+)}}", function(k)
		local v = vars[k]
		if v == nil then return "" end
		return (tostring(v):gsub("%%", "%%%%"))
	end))
end

-- Taille de base (1rem) adaptée à la fenêtre (hauteur ET largeur), bornée.
local function baseRem()
	return math.Clamp(math.Round(math.min(ScrH() * 0.0155, ScrW() * 0.011)), 10, 22)
end

-- ---------------------------------------------------------------------
--  Bannière haut d'écran (commune ; le contenu varie)
-- ---------------------------------------------------------------------
local BANNER_HTML = [=[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
	html { font-size: {{REM}}px; }
	* { margin: 0; padding: 0; box-sizing: border-box; }
	body { background: transparent; overflow: hidden;
		font-family: 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;
		-webkit-font-smoothing: antialiased; }
	.wrap { display: flex; justify-content: center; padding-top: 2.2rem; }
	.card {
		position: relative; display: flex; align-items: center; gap: 1.1rem;
		max-width: 82%; padding: 1.05rem 1.7rem 1.05rem 1.45rem;
		background: linear-gradient(160deg, rgba(20,22,30,.94), rgba(10,11,16,.96));
		border: 1px solid rgba(255,255,255,.09); border-radius: 1rem;
		box-shadow: 0 18px 50px rgba(0,0,0,.55), 0 0 0 1px rgba(0,0,0,.35);
		animation: slidein .55s cubic-bezier(.2,.9,.25,1.2) both; overflow: hidden;
	}
	.card::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: .28rem;
		background: linear-gradient(180deg, {{ACCENT2}}, {{ACCENT}});
		box-shadow: 0 0 18px {{ACCENT}}; animation: pulse 1.6s ease-in-out infinite; }
	@keyframes slidein { from { transform: translateY(-130%); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
	@keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: .45; } }
	.spin { width: 2.1rem; height: 2.1rem; flex: none; border-radius: 50%;
		border: .22rem solid rgba(255,255,255,.10); border-top-color: {{ACCENT}};
		animation: rot 0.9s linear infinite; }
	@keyframes rot { to { transform: rotate(360deg); } }
	.txt { line-height: 1.5; }
	.brand { font-size: .78rem; font-weight: 800; letter-spacing: .35em; text-transform: uppercase;
		background: linear-gradient(90deg, {{ACCENT2}}, {{ACCENT}});
		-webkit-background-clip: text; -webkit-text-fill-color: transparent; margin-bottom: .25rem; }
	.msg { font-size: 1.02rem; font-weight: 600; color: #eef1f5; }
	.msg b { color: {{ACCENT2}}; font-variant-numeric: tabular-nums; }
	.reason { font-size: .82rem; color: rgba(255,255,255,.5); margin-top: .28rem; }
</style></head><body>
	<div class="wrap"><div class="card">
		<div class="spin"></div>
		<div class="txt">
			<div class="brand">{{BRAND}}</div>
			<div class="msg">{{MSG}}{{COUNT}}</div>
			<div class="reason" id="reason">{{REASON}}</div>
		</div>
	</div></div>
	<script>
		var rs = document.getElementById('reason');
		if (rs && !rs.textContent.trim()) rs.style.display = 'none';
		var cd = document.getElementById('cd');
		if (cd) {
			var DEADLN = Date.now() + {{REMAIN}} * 1000;
			function pad(n){ return (n<10?'0':'')+n; }
			function t(){ var r=Math.max(0,(DEADLN-Date.now())/1000); var s=Math.ceil(r);
				cd.textContent = Math.floor(s/60)+':'+pad(s%60); }
			t(); setInterval(t, 200);
		}
	</script>
</body></html>
]=]

-- ---------------------------------------------------------------------
--  Version Lua (clients 32 bits, SunsetUI) : mêmes écrans sans DHTML.
--  Quand le serveur lag, TOUS les clients ouvriraient un navigateur en
--  même temps : en 32 bits c'est un crash mémoire assuré.
-- ---------------------------------------------------------------------
local function UseLua()
	return SunsetUI and SunsetUI.UseLua()
end

local cCardTop  = Color(20, 22, 30, 240)
local cCardBot  = Color(10, 11, 16, 245)
local cCardLine = Color(255, 255, 255, 23)
local cMenuBg   = Color(5, 6, 10, 235)
local cTrack    = Color(255, 255, 255, 18)
local cDesc     = Color(238, 241, 245, 158)
local cStatus   = Color(255, 255, 255, 115)

-- Petit spinner : 8 points qui tournent (aucune géométrie recalculée)
local function drawSpinner(cx, cy, iRadius, cColor, fSpeed)
	local SUI = SunsetUI
	local iDot = math.max(2, math.Round(iRadius * 0.22))
	local fBase = (SysTime() * (fSpeed or 1.1)) % 1
	for i = 0, 7 do
		local fA = (i / 8 + fBase) * math.pi * 2
		local iAlpha = 40 + 215 * (i / 7)
		SUI.Disc(cx + math.cos(fA) * iRadius, cy + math.sin(fA) * iRadius, iDot, SUI.Alpha(cColor, iAlpha))
	end
end

local function fmtClock(fRemain)
	local s = math.max(0, math.ceil(fRemain))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- Bannière Lua. fDeadline (SysTime) = décompte affiché, nil = texte fixe.
local function openBannerLua(sMsg, fDeadline, sReason, heightFrac)
	local SUI = SunsetUI
	local C = SUI.Col
	local b = vgui.Create("DPanel")
	b:SetSize(ScrW(), math.floor(ScrH() * (heightFrac or 0.30)))
	b:SetPos(0, 0)
	b:SetMouseInputEnabled(false)
	b:SetKeyboardInputEnabled(false)
	b.fOpen = SysTime()

	local sBrand = SUI.Upper(CFG.ServerName)
	local cA, cA2 = CFG.Accent, CFG.Accent2
	sReason = (sReason and sReason ~= "") and ("Raison : " .. sReason) or nil

	function b:Paint(w, h)
		local fT = math.Clamp((SysTime() - self.fOpen) / 0.55, 0, 1)
		local fEase = 1 - (1 - fT) ^ 3

		local fBrand, fMsg = SUI.Font("Bold", 0.78), SUI.Font("SemiBold", 1.02)
		local fCount, fReason = SUI.Font("Bold", 1.02), SUI.Font("Medium", 0.82)
		local sCount = fDeadline and (" " .. fmtClock(fDeadline - SysTime())) or nil

		local wMsg = SUI.TextSize(sMsg, fMsg) + (sCount and SUI.TextSize(sCount, fCount) or 0)
		local wText = math.max(wMsg, SUI.TextSize(sBrand, fBrand), sReason and SUI.TextSize(sReason, fReason) or 0)
		local iSpin = SUI.R(2.1)
		local iPadL, iPadR, iPadV = SUI.R(1.45), SUI.R(1.7), SUI.R(1.05)
		local cw = math.min(iPadL + iSpin + SUI.R(1.1) + wText + iPadR, w * 0.82)
		local iTextH = draw.GetFontHeight(fBrand) + SUI.R(0.25) + draw.GetFontHeight(fMsg) + (sReason and (SUI.R(0.28) + draw.GetFontHeight(fReason)) or 0)
		local ch = iPadV * 2 + math.max(iSpin, iTextH)
		local x = math.Round((w - cw) / 2)
		local y = math.Round(SUI.R(2.2) - (1 - fEase) * (ch + SUI.R(2.2)))
		local r = SUI.R(1)

		SUI.Shadow(r, x, y, cw, ch, SUI.R(0.6))
		draw.RoundedBox(r, x, y, cw, ch, cCardLine)
		SUI.GradientV(r - 1, x + 1, y + 1, cw - 2, ch - 2, cCardTop, cCardBot)

		-- Barre d'accent à gauche (pulsation)
		local fPulse = 0.725 + 0.275 * math.cos(SysTime() * math.pi * 2 / 1.6)
		draw.RoundedBoxEx(r, x, y, SUI.R(0.28), ch, SUI.Alpha(cA, 255 * fPulse), true, false, true, false)

		drawSpinner(x + iPadL + iSpin / 2, y + ch / 2, iSpin * 0.42, cA)

		local tx = x + iPadL + iSpin + SUI.R(1.1)
		local ty = y + (ch - iTextH) / 2
		draw.SimpleText(sBrand, fBrand, tx, ty, cA2)
		ty = ty + draw.GetFontHeight(fBrand) + SUI.R(0.25)
		local mw = draw.SimpleText(sMsg, fMsg, tx, ty, C.Txt)
		if sCount then draw.SimpleText(sCount, fCount, tx + mw, ty, cA2) end
		if sReason then
			ty = ty + draw.GetFontHeight(fMsg) + SUI.R(0.28)
			draw.SimpleText(SUI.Ellipsis(sReason, fReason, cw - (tx - x) - iPadR), fReason, tx, ty, cStatus)
		end
	end

	SunsetCrash.Banner = b
end

-- Menu verrouillé Lua (anneau de décompte, reconnexion)
local function buildMenuLua(pnl, opts)
	local SUI = SunsetUI
	local C = SUI.Col
	local cA, cA2 = CFG.Accent, CFG.Accent2
	local fTotal = math.max(1, opts.total or 1)
	local fDeadline = SysTime() + math.max(0, opts.remain or 0)
	local sBrand = SUI.Upper(CFG.ServerName)
	local sTitle = SUI.Upper(opts.title or CFG.MenuTitle)
	local sDesc = opts.desc or CFG.MenuDesc
	pnl.bLuaUI = true
	pnl.bReconnecting = false

	function pnl:Paint(w, h)
		Derma_DrawBackgroundBlur(self, self.OpenedAt)
		surface.SetDrawColor(cMenuBg)
		surface.DrawRect(0, 0, w, h)

		local fRemain = math.max(0, fDeadline - SysTime())
		if fRemain <= 0 then self.bReconnecting = true end

		local fBrand, fTitle, fDesc = SUI.Font("Bold", 1.05), SUI.Font("Bold", 1.9), SUI.Font("Medium", 1.04)
		local fClock, fUnit, fStatus = SUI.Font("Bold", 2.9), SUI.Font("Bold", 0.6), SUI.Font("Bold", 0.86)

		local iRing = SUI.R(13)
		local tDesc = SUI.Wrap(sDesc, fDesc, math.min(w * 0.7, SUI.R(40)))
		local iDescH = #tDesc * math.Round(draw.GetFontHeight(fDesc) * 1.3)
		local iTotalH = draw.GetFontHeight(fBrand) + SUI.R(3.1) + iRing + SUI.R(2.2) + draw.GetFontHeight(fTitle) + SUI.R(0.9) + iDescH + SUI.R(2.4) + draw.GetFontHeight(fStatus)
		local cx = w / 2
		local y = math.Round((h - iTotalH) / 2)

		draw.SimpleText(sBrand, fBrand, cx, y, cA2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		y = y + draw.GetFontHeight(fBrand) + SUI.R(1.1)
		SUI.Gradient(1, cx - SUI.R(1.7), y, SUI.R(3.4), 2, cA, SUI.Alpha(cA, 0), SUI.Alpha(cA, 0))
		y = y + SUI.R(2)

		-- Anneau
		local cy = y + iRing / 2
		local iR = iRing / 2 - SUI.R(0.35)
		local iThick = SUI.R(0.35)
		Sunset:DrawArc(cx, cy, iR, iThick, 360, cTrack)
		if self.bReconnecting then
			drawSpinner(cx, cy, iR * 0.55, cA2, 0.8)
			local fBlink = 0.65 + 0.35 * math.cos(SysTime() * math.pi * 2 / 1.2)
			draw.SimpleText("RECONNEXION...", SUI.Font("Bold", 1), cx, cy + iR * 0.75, SUI.Alpha(cA2, 255 * fBlink), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			local iProg = math.floor(360 * math.Clamp(fRemain / fTotal, 0, 1))
			if iProg > 0 then Sunset:DrawArc(cx, cy, iR, iThick, iProg, cA, 180) end
			draw.SimpleText(fmtClock(fRemain), fClock, cx, cy - SUI.R(0.3), C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("AVANT RECONNEXION", fUnit, cx, cy + SUI.R(1.7), cStatus, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		y = y + iRing + SUI.R(2.2)

		draw.SimpleText(sTitle, fTitle, cx, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		y = y + draw.GetFontHeight(fTitle) + SUI.R(0.9)
		for _, sLine in ipairs(tDesc) do
			draw.SimpleText(sLine, fDesc, cx, y, cDesc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			y = y + math.Round(draw.GetFontHeight(fDesc) * 1.3)
		end
		y = y + SUI.R(2.4)

		local sStatus = self.bReconnecting and "CONNEXION AU SERVEUR EN COURS" or "RECONNEXION AUTOMATIQUE À LA FIN DU DÉCOMPTE"
		local sw = SUI.TextSize(sStatus, fStatus)
		local iDot = SUI.R(0.25)
		local fBlink = 0.65 + 0.35 * math.cos(SysTime() * math.pi * 2 / 1.2)
		SUI.Disc(cx - sw / 2 - SUI.R(0.55) - iDot, y + draw.GetFontHeight(fStatus) / 2, iDot, SUI.Alpha(cA, 255 * fBlink))
		draw.SimpleText(sStatus, fStatus, cx + iDot, y, cStatus, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

-- Ouvre une bannière (mode "crash" = texte fixe, mode "reboot" = décompte).
local function openBanner(vars, heightFrac)
	if IsValid(SunsetCrash.Banner) then return end
	resolveCFG()
	local b = vgui.Create("DHTML")
	b:SetSize(ScrW(), math.floor(ScrH() * (heightFrac or 0.30)))
	b:SetPos(0, 0)
	b:SetMouseInputEnabled(false)    -- clics traversants : le joueur garde la main
	b:SetKeyboardInputEnabled(false)
	b:SetHTML(tmpl(BANNER_HTML, vars))
	SunsetCrash.Banner = b
end

function SunsetCrash:OpenBanner() -- crash
	if UseLua() then
		if IsValid(SunsetCrash.Banner) then return end
		resolveCFG()
		return openBannerLua(CFG.BannerText, nil, nil, 0.30)
	end
	openBanner({
		REM = baseRem(), ACCENT = cssColor(CFG.Accent), ACCENT2 = cssColor(CFG.Accent2),
		BRAND = htmlEscape(CFG.ServerName), MSG = htmlEscape(CFG.BannerText),
		COUNT = "", REASON = "", REMAIN = 0,
	}, 0.30)
end

function SunsetCrash:OpenRebootBanner(R) -- reboot programmé
	if UseLua() then
		if IsValid(SunsetCrash.Banner) then return end
		resolveCFG()
		return openBannerLua(CFG.RebootBanner, R.warnEnd, R.reason, 0.32)
	end
	local remain = math.max(0, R.warnEnd - SysTime())
	openBanner({
		REM = baseRem(), ACCENT = cssColor(CFG.Accent), ACCENT2 = cssColor(CFG.Accent2),
		BRAND = htmlEscape(CFG.ServerName), MSG = htmlEscape(CFG.RebootBanner) .. " ",
		COUNT = '<b id="cd">--:--</b>',
		REASON = (R.reason and R.reason ~= "") and ("Raison : " .. htmlEscape(R.reason)) or "",
		REMAIN = string.format("%.1f", remain),
	}, 0.32)
end

function SunsetCrash:CloseBanner()
	if IsValid(self.Banner) then self.Banner:Remove() end
	self.Banner = nil
end

-- ---------------------------------------------------------------------
--  Menu plein écran VERROUILLÉ (commun crash + reboot)
-- ---------------------------------------------------------------------
local MENU_HTML = [=[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
	html { font-size: {{REM}}px; }
	* { margin: 0; padding: 0; box-sizing: border-box; }
	body { width: 100vw; height: 100vh; overflow: hidden;
		font-family: 'Segoe UI', 'Helvetica Neue', Arial, sans-serif; -webkit-font-smoothing: antialiased;
		background: radial-gradient(120% 90% at 50% 38%, rgba(13,15,22,.90) 0%, rgba(5,6,10,.97) 70%);
		display: flex; align-items: center; justify-content: center; }
	.blob { position: absolute; width: 46vw; height: 46vw; border-radius: 50%; filter: blur(90px); opacity: .10; pointer-events: none; }
	.b1 { background: {{ACCENT}};  top: -18vw; left: -10vw; animation: drift1 14s ease-in-out infinite alternate; }
	.b2 { background: {{ACCENT2}}; bottom: -20vw; right: -12vw; animation: drift2 17s ease-in-out infinite alternate; }
	@keyframes drift1 { to { transform: translate(7vw, 5vh); } }
	@keyframes drift2 { to { transform: translate(-6vw, -6vh); } }
	.col { position: relative; text-align: center; animation: appear .6s cubic-bezier(.2,.9,.3,1.1) both; }
	@keyframes appear { from { transform: scale(.94) translateY(2vh); opacity: 0; } to { transform: none; opacity: 1; } }
	.brand { font-size: 1.05rem; font-weight: 800; letter-spacing: .5em; text-transform: uppercase;
		background: linear-gradient(90deg, {{ACCENT2}}, {{ACCENT}}); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
	.sep { width: 3.4rem; height: 2px; margin: 1.1rem auto 2rem; background: linear-gradient(90deg, transparent, {{ACCENT}}, transparent); }
	.ringbox { position: relative; width: 13rem; height: 13rem; margin: 0 auto 2.2rem; }
	.ringbox svg { transform: rotate(-90deg); }
	.track { fill: none; stroke: rgba(255,255,255,.07); stroke-width: 7; }
	.prog  { fill: none; stroke: url(#grad); stroke-width: 7; stroke-linecap: round; transition: stroke-dashoffset .25s linear; }
	.orbit { position: absolute; top: -1.1rem; left: -1.1rem; right: -1.1rem; bottom: -1.1rem; border-radius: 50%;
		border: 1px dashed rgba(255,255,255,.10); animation: rot 24s linear infinite; }
	@keyframes rot { to { transform: rotate(360deg); } }
	.center { position: absolute; top: 0; left: 0; width: 100%; height: 100%; display: flex; flex-direction: column;
		align-items: center; justify-content: center; gap: .15rem; }
	#clock { font-size: 2.9rem; font-weight: 800; color: #f2f5f9; font-variant-numeric: tabular-nums; letter-spacing: .04em; }
	.unit  { font-size: .56rem; font-weight: 700; letter-spacing: .16em; text-transform: uppercase; color: rgba(255,255,255,.40); max-width: 9rem; }
	.reconnect .ringbox svg { animation: rot 1.1s linear infinite; }
	.reconnect .prog { stroke-dashoffset: {{DASH75}} !important; transition: none; }
	.reconnect #clock, .reconnect .unit { display: none; }
	.center .recon { display: none; font-size: 1rem; font-weight: 700; color: {{ACCENT2}}; }
	.reconnect .center .recon { display: block; animation: blink 1.2s ease-in-out infinite; }
	@keyframes blink { 0%,100% { opacity: 1; } 50% { opacity: .35; } }
	h1 { font-size: 1.9rem; font-weight: 800; letter-spacing: .18em; color: #f2f5f9; text-transform: uppercase; margin-bottom: .9rem; }
	.desc { font-size: 1.04rem; line-height: 1.65; color: rgba(238,241,245,.62); margin-bottom: 2.4rem; }
	.status { display: inline-flex; align-items: center; gap: .55rem; font-size: .86rem; font-weight: 700; letter-spacing: .14em;
		text-transform: uppercase; color: rgba(255,255,255,.45); }
	.dotpulse { width: .5rem; height: .5rem; border-radius: 50%; background: {{ACCENT}}; box-shadow: 0 0 10px {{ACCENT}}; animation: blink 1.2s ease-in-out infinite; }
</style></head><body>
	<div class="blob b1"></div><div class="blob b2"></div>
	<div id="fit"><div class="col" id="root">
		<div class="brand">{{BRAND}}</div>
		<div class="sep"></div>
		<div class="ringbox">
			<div class="orbit"></div>
			<svg width="100%" height="100%" viewBox="0 0 200 200">
				<defs><linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="100%">
					<stop offset="0%" stop-color="{{ACCENT2}}"/><stop offset="100%" stop-color="{{ACCENT}}"/>
				</linearGradient></defs>
				<circle class="track" cx="100" cy="100" r="88"/>
				<circle class="prog" id="prog" cx="100" cy="100" r="88"/>
			</svg>
			<div class="center">
				<div id="clock">--:--</div>
				<div class="unit">avant reconnexion</div>
				<div class="recon">RECONNEXION...</div>
			</div>
		</div>
		<h1>{{TITLE}}</h1>
		<div class="desc">{{DESC}}</div>
		<div class="status"><div class="dotpulse"></div><span id="statustxt">Reconnexion automatique à la fin du décompte</span></div>
	</div></div>
	<script>
		var TOTAL  = {{TOTAL}};
		var DEADLN = Date.now() + {{REMAIN}} * 1000;
		var C      = 2 * Math.PI * 88;
		var prog = document.getElementById('prog'), clock = document.getElementById('clock');
		var root = document.getElementById('root'), stat = document.getElementById('statustxt');
		prog.style.strokeDasharray = C;
		function pad(n){ return (n<10?'0':'')+n; }
		var loop = null;
		function tick() {
			var remain = Math.max(0, (DEADLN - Date.now()) / 1000);
			var frac = TOTAL > 0 ? remain / TOTAL : 0;
			prog.style.strokeDashoffset = C * (1 - frac);
			var s = Math.ceil(remain);
			clock.textContent = Math.floor(s/60) + ':' + pad(s%60);
			if (remain <= 0) setReconnecting();
		}
		function setReconnecting() {
			if (loop) { clearInterval(loop); loop = null; }
			root.className = 'col reconnect';
			stat.textContent = 'Connexion au serveur en cours';
		}
		tick(); loop = setInterval(tick, 100);
		var fitBox = document.getElementById('fit');
		function fit() {
			fitBox.style.transform = '';
			var sc = Math.min(1, (window.innerHeight*0.92)/fitBox.offsetHeight, (window.innerWidth*0.92)/fitBox.offsetWidth);
			if (sc < 1) fitBox.style.transform = 'scale(' + sc.toFixed(3) + ')';
		}
		fit(); window.addEventListener('resize', fit);
	</script>
</body></html>
]=]

-- Ouvre le menu plein écran. opts = { title, desc, total (s), remain (s) }
function SunsetCrash:OpenMenu(opts)
	if IsValid(self.UI) then return end
	resolveCFG()
	self:CloseBanner()

	local pnl = vgui.Create("DPanel")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:MakePopup()
	pnl:SetKeyboardInputEnabled(false)
	pnl.OpenedAt = SysTime()
	pnl.Paint = function(_, w, h) Derma_DrawBackgroundBlur(pnl, pnl.OpenedAt) end

	if UseLua() then
		buildMenuLua(pnl, opts)
		pnl.Think = function(me) me:MoveToFront() end -- reste au premier plan
		self.UI = pnl
		return
	end

	local html = vgui.Create("DHTML", pnl)
	html:Dock(FILL)
	html:SetKeyboardInputEnabled(false)
	html:SetHTML(tmpl(MENU_HTML, {
		REM     = baseRem(),
		ACCENT  = cssColor(CFG.Accent),
		ACCENT2 = cssColor(CFG.Accent2),
		BRAND   = htmlEscape(CFG.ServerName),
		TITLE   = htmlEscape(opts.title or CFG.MenuTitle),
		DESC    = htmlEscape(opts.desc or CFG.MenuDesc),
		TOTAL   = math.floor(opts.total or 1),
		REMAIN  = string.format("%.1f", math.max(0, opts.remain or 0)),
		DASH75  = string.format("%.1f", 2 * math.pi * 88 * 0.75),
	}))
	pnl.HTML = html
	pnl.Think = function(me) me:MoveToFront() end -- reste au premier plan
	self.UI = pnl
end

-- Bascule visuellement le menu en mode "reconnexion".
function SunsetCrash:UIReconnecting()
	if IsValid(self.UI) and self.UI.bLuaUI then
		self.UI.bReconnecting = true
		return
	end
	if IsValid(self.UI) and IsValid(self.UI.HTML) then
		self.UI.HTML:QueueJavascript("setReconnecting()")
	end
end

function SunsetCrash:Close()
	self:CloseBanner()
	if IsValid(self.UI) then self.UI:Remove() end
	self.UI           = nil
	self.LostAt       = nil
	self.LastTry      = nil
	self.Reconnecting = false
	self.Preview      = false
end

function SunsetCrash:CancelReboot()
	SunsetCrash.Reboot = nil
	self:Close()
end

-- ---------------------------------------------------------------------
--  Verrou total (Échap, spawnmenu, contexte, scores, chat, console...)
-- ---------------------------------------------------------------------
local function locked()
	return IsValid(SunsetCrash.UI) and not SunsetCrash.Preview
end
hook.Add("OnPauseMenuShow", "SunsetCrash_LockEscape", function() if locked() then return false end end)
hook.Add("PlayerBindPress", "SunsetCrash_LockBinds", function() if locked() then return true end end)
hook.Add("SpawnMenuOpen",   "SunsetCrash_LockSpawn",  function() if locked() then return false end end)
hook.Add("ScoreboardShow",  "SunsetCrash_LockScore",  function() if locked() then return false end end)

-- ---------------------------------------------------------------------
--  Reconnexion
-- ---------------------------------------------------------------------
function SunsetCrash:DoReconnect()
	if self.Preview then return end
	local now = SysTime()
	if self.LastTry and (now - self.LastTry) < CFG.RetryInterval then return end
	self.LastTry      = now
	self.Reconnecting = true
	MsgC(CFG.Accent, "[SunsetCrash] ", color_white, "Reconnexion -> " .. tostring(CFG.Command) .. "\n")
	self:UIReconnecting()
	RunConsoleCommand(CFG.Command)
	timer.Simple(CFG.RetryInterval, function() SunsetCrash.Reconnecting = false end)
end

-- ---------------------------------------------------------------------
--  Battements serveur
-- ---------------------------------------------------------------------
net.Receive("sunsetcrash_beat", function()
	if SunsetCrash.Simulate then return end -- test : on ignore volontairement
	SunsetCrash.Started  = true
	SunsetCrash.LastBeat = SysTime()
	-- Connexion revenue d'elle-même (uniquement pour le flux crash).
	if SunsetCrash.LostAt and not SunsetCrash.Preview and not SunsetCrash.Reboot then
		SunsetCrash:Close()
	end
end)

-- ---------------------------------------------------------------------
--  Flux CRASH — surveillance des battements
-- ---------------------------------------------------------------------
local lastTick = 0
hook.Add("Think", "SunsetCrash_Watch", function()
	resolveCFG()
	if not CFG.Enabled then return end
	if SunsetCrash.Reboot then return end             -- un reboot programmé a la priorité
	if not SunsetCrash.Started then return end
	if SunsetCrash.Preview then return end
	if game.SinglePlayer() then return end

	local now = SysTime()
	if now - lastTick < 0.15 then return end
	lastTick = now

	local since = now - SunsetCrash.LastBeat
	if since < CFG.Threshold then
		if SunsetCrash.LostAt then SunsetCrash:Close() end -- connexion revenue
		return
	end

	if not SunsetCrash.LostAt then SunsetCrash.LostAt = now end
	local dur = now - SunsetCrash.LostAt

	if dur < CFG.MenuAfter then
		SunsetCrash:OpenBanner()
	elseif not IsValid(SunsetCrash.UI) then
		SunsetCrash:OpenMenu({
			title  = CFG.MenuTitle, desc = CFG.MenuDesc,
			total  = CFG.RebootTime,
			remain = CFG.RebootTime - (dur - CFG.MenuAfter),
		})
	end

	if dur >= CFG.MenuAfter + CFG.RebootTime then
		SunsetCrash:DoReconnect()
	end
end)

-- ---------------------------------------------------------------------
--  Flux REDÉMARRAGE PROGRAMMÉ
-- ---------------------------------------------------------------------
net.Receive("sunsetcrash_reboot", function()
	local on = net.ReadBool()
	if not on then SunsetCrash:CancelReboot() return end

	local warnRemain = net.ReadFloat()
	local reason     = net.ReadString()

	-- On nettoie d'éventuels visuels de crash avant de prendre la main.
	if IsValid(SunsetCrash.UI) then SunsetCrash.UI:Remove() SunsetCrash.UI = nil end
	SunsetCrash:CloseBanner()

	SunsetCrash.Reboot = { warnEnd = SysTime() + warnRemain, reason = reason }
end)

local lastRTick = 0
hook.Add("Think", "SunsetCrash_RebootWatch", function()
	local R = SunsetCrash.Reboot
	if not R then return end
	resolveCFG()
	local now = SysTime()
	if now - lastRTick < 0.2 then return end
	lastRTick = now

	if now < R.warnEnd then
		-- Avertissement : bannière à décompte ; le joueur garde le contrôle.
		if not IsValid(SunsetCrash.Banner) then SunsetCrash:OpenRebootBanner(R) end
	else
		-- Fin du décompte : le SERVEUR kicke tout le monde avec un message clair
		-- puis redémarre. Rien à faire ici : on retire juste la bannière.
		SunsetCrash:CloseBanner()
		SunsetCrash.Reboot = nil
	end
end)


