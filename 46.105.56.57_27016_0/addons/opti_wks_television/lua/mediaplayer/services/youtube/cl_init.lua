-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/services/youtube/cl_init.lua
include "shared.lua"

local urllib = url

local htmlBaseUrl = MediaPlayer.GetConfigValue('html.base_url')

DEFINE_BASECLASS( "mp_service_browser" )

--[[----------------------------------------------------------------------------
	Anti-pub YouTube

	Méthode "classique" (ancienne) : on charge la page distante youtube.html
	qui utilise l'API IFrame de YouTube. Le lecteur est alors dans une iframe
	youtube.com : impossible de cliquer "Passer la pub" (sécurité cross-origin).

	Méthode "anti-pub" (par défaut) : on charge le lecteur YouTube DIRECTEMENT
	dans le panneau (même origine youtube.com), ce qui nous permet d'injecter un
	script qui passe les pubs (clic auto sur "Passer" + avance rapide des pubs
	non-skippables).

	Pour revenir à l'ancien comportement : mediaplayer_youtube_adskip 0
------------------------------------------------------------------------------]]
-- ⚠️ 0 par défaut : le lecteur direct (anti-pub) déclenche parfois l'erreur 153
-- de YouTube selon la version de GMod/CEF. Mets 1 pour tester l'anti-pub.
local AdSkipCvar = CreateClientConVar( "mediaplayer_youtube_adskip", "0", true, false,
	"Passe automatiquement les pubs YouTube (1 = activé, 0 = lecteur classique)." )

-- Ancienne page (API IFrame) — utilisée si l'anti-pub est désactivé
SERVICE.VideoUrlFormat = htmlBaseUrl .. "youtube.html"

-- Lecteur YouTube intégré chargé directement (pour l'anti-pub).
-- youtube-nocookie + widget_referrer aident à éviter l'erreur 153 selon les cas.
SERVICE.EmbedUrlFormat = "https://www.youtube-nocookie.com/embed/%s" ..
	"?autoplay=1&controls=0&rel=0&iv_load_policy=3&fs=0&disablekb=1&playsinline=1" ..
	"&widget_referrer=https://www.youtube.com&origin=https://www.youtube.com"

local JS_SetVolume = "if(window.MediaPlayer) MediaPlayer.setVolume(%s);"
local JS_Seek = "if(window.MediaPlayer) MediaPlayer.seek(%s);"
local JS_Play = "if(window.MediaPlayer) MediaPlayer.play();"
local JS_Pause = "if(window.MediaPlayer) MediaPlayer.pause();"

--
-- Script injecté DANS la page youtube.com :
--   1) (re)définit window.MediaPlayer à partir du lecteur interne #movie_player
--      (mêmes méthodes que l'API distante : setVolume/play/pause/seek), pour que
--      le code Lua existant continue de fonctionner tel quel ;
--   2) passe les pubs en boucle.
--
local JS_Bootstrap = [[
(function () {
	if (window.__mpReady) return;
	window.__mpReady = true;

	function player() {
		var p = document.getElementById('movie_player');
		return (p && typeof p.playVideo === 'function') ? p : null;
	}

	window.MediaPlayer = {
		isPlayerReady: function () { return player() !== null; },
		setVolume: function (v) {
			var p = player(); if (!p) return;
			if (p.unMute) p.unMute();
			p.setVolume(Math.max(0, Math.min(100, v)));
		},
		play: function () { var p = player(); if (p) p.playVideo(); },
		pause: function () { var p = player(); if (p) p.pauseVideo(); },
		seek: function (t) {
			var p = player(); if (!p || !p.getCurrentTime) return;
			if (Math.abs(p.getCurrentTime() - t) > 2.5) p.seekTo(t, true);
		}
	};

	// Anti-pub : on clique "Passer" dès que c'est possible, et on avance les
	// pubs non-skippables jusqu'à leur fin.
	setInterval(function () {
		try {
			var skip = document.querySelector(
				'.ytp-ad-skip-button, .ytp-ad-skip-button-modern, ' +
				'.ytp-skip-ad-button, .ytp-ad-skip-button-container button');
			if (skip) skip.click();

			var pl = document.querySelector('.html5-video-player');
			if (pl && pl.classList.contains('ad-showing')) {
				var vid = document.querySelector('video');
				if (vid && !isNaN(vid.duration) && vid.duration > 0) {
					vid.currentTime = vid.duration;
				}
			}

			var overlayClose = document.querySelector('.ytp-ad-overlay-close-button');
			if (overlayClose) overlayClose.click();
		} catch (e) {}
	}, 300);
}());
]]

-- Surveille les erreurs de lecture (vidéo cassée/indisponible) et le blocage
-- (temps qui n'avance plus). Signale à Lua via la console pour l'auto-skip.
local JS_ErrorWatch = [[
(function () {
	if (window.__mpErrWatch) return;
	window.__mpErrWatch = true;

	function P() {
		if (window.MediaPlayer && MediaPlayer.player && MediaPlayer.player.getCurrentTime) {
			return MediaPlayer.player;
		}
		var m = document.getElementById('movie_player');
		if (m && m.getCurrentTime) return m;
		return null;
	}

	function report() { try { console.log('MPYTERROR'); } catch (e) {} }

	// onError de l'API IFrame de YouTube
	var tries = 0;
	var hookInt = setInterval(function () {
		var p = P();
		if (p && p.addEventListener) {
			try { p.addEventListener('onError', function () { report(); }); } catch (e) {}
			clearInterval(hookInt);
		} else if (tries++ > 40) {
			clearInterval(hookInt);
		}
	}, 250);

	// Détection "bloqué" : la vidéo devrait jouer mais le temps n'avance plus
	var last = -1, stuck = 0;
	setInterval(function () {
		try {
			var p = P(); if (!p) return;
			var st = p.getPlayerState ? p.getPlayerState() : 1;
			var ct = p.getCurrentTime();
			if (st === 2 || st === 0) { stuck = 0; last = ct; return; } // pausé / terminé
			if (Math.abs(ct - last) < 0.25) {
				stuck++;
				if (stuck >= 15) { report(); stuck = 0; } // ~15s sans progresser
			} else {
				stuck = 0;
			}
			last = ct;
		} catch (e) {}
	}, 1000);
}());
]]

local function YTSetVolume( self )
	local js = JS_SetVolume:format( MediaPlayer.Volume() * 100 )
	if self.Browser then
		self.Browser:RunJavascript(js)
	end
end

---
-- Appelé (depuis la console du navigateur) quand la vidéo est en erreur/bloquée.
-- Signale au serveur, qui passera la vidéo si assez de spectateurs le signalent.
--
function SERVICE:OnPlaybackError()

	-- throttle : 1 signalement / 5s max
	if self._lastErrReport and self._lastErrReport > RealTime() - 5 then return end
	self._lastErrReport = RealTime()

	local ent = self.Entity
	if not IsValid(ent) then return end

	local mpId = ent:GetMediaPlayerID()
	if not mpId or mpId == "" then return end

	net.Start( "MEDIAPLAYER.MediaError" )
		net.WriteString( mpId )
		net.WriteString( self:UniqueID() )
	net.SendToServer()

end

local function YTSeek( self, seekTime )
	local js = JS_Seek:format( seekTime )
	if self.Browser then
		self.Browser:RunJavascript(js)
	end
end

function SERVICE:SetVolume( volume )
	local js = JS_SetVolume:format( MediaPlayer.Volume() * 100 )
	self.Browser:RunJavascript(js)
end

function SERVICE:OnBrowserReady( browser )

	BaseClass.OnBrowserReady( self, browser )

	-- Resume paused player
	if self._YTPaused then
		self.Browser:RunJavascript( JS_Play )
		self._YTPaused = nil
		return
	end

	-- Permet de router les erreurs JS (console) vers ce service
	browser._mpYouTube = self

	local videoId = self:GetYouTubeVideoId()
	local curTime = self:CurrentTime()

	if AdSkipCvar:GetBool() then

		-- Lecteur direct + anti-pub
		local url = self.EmbedUrlFormat:format( videoId )

		if self:IsTimed() and curTime > 3 then
			url = url .. "&start=" .. math.Round(curTime)
		end

		browser:OpenURL(url)

		-- Injecte le contrôle + l'anti-pub une fois la page chargée
		browser:QueueJavascript( JS_Bootstrap )

	else

		-- Ancien lecteur (API IFrame, page distante)
		local timedParam = self:IsTimed() and '1' or '0'
		local url = self.VideoUrlFormat .. '?v=' .. videoId .. '&timed=' .. timedParam

		if self:IsTimed() and curTime > 3 then
			url = url .. "&start=" .. math.Round(curTime)
		end

		browser:OpenURL(url)

	end

	-- Surveillance d'erreur / blocage (auto-skip des vidéos cassées)
	browser:QueueJavascript( JS_ErrorWatch )

end

function SERVICE:Pause()
	BaseClass.Pause( self )

	if ValidPanel(self.Browser) then
		self.Browser:RunJavascript(JS_Pause)
		self._YTPaused = true
	end
end

-- Stoppe le lecteur AVANT de libérer le navigateur, sinon l'audio de la vidéo
-- passée continue de jouer en arrière-plan (le navigateur est mis en pool, pas
-- détruit immédiatement).
function SERVICE:Stop()

	if ValidPanel(self.Browser) then
		self.Browser:RunJavascript( [[
			try {
				if (window.MediaPlayer && MediaPlayer.player && MediaPlayer.player.stopVideo) {
					MediaPlayer.player.stopVideo();
				}
				var m = document.getElementById('movie_player');
				if (m && m.stopVideo) m.stopVideo();
				var v = document.querySelector('video');
				if (v) { v.pause(); v.muted = true; v.src = ''; }
			} catch (e) {}
		]] )
	end

	BaseClass.Stop( self )

end

function SERVICE:Sync()
	local seekTime = self:CurrentTime()
	if self:IsPlaying() and self:IsTimed() and seekTime > 0 then
		YTSeek( self, seekTime )
	end
end

function SERVICE:IsMouseInputEnabled()
	return IsValid( self.Browser )
end

