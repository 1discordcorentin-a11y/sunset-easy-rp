-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/sh_cvars.lua
MediaPlayer.Cvars = {}

MediaPlayer.Cvars.Debug = CreateConVar( "mediaplayer_debug", 0, FCVAR_DONTRECORD, "Enables media player debug mode; logs a bunch of actions into the console." )
MediaPlayer.DEBUG = MediaPlayer.Cvars.Debug:GetBool()
cvars.AddChangeCallback( "mediaplayer_debug", function(name, old, new)
	MediaPlayer.DEBUG = new == 1
end)

MediaPlayer.Cvars.AllowWebpages = CreateConVar( "mediaplayer_allow_webpages", 0, {
	FCVAR_ARCHIVE,
	FCVAR_NOTIFY,
	FCVAR_REPLICATED,
	FCVAR_SERVER_CAN_EXECUTE
}, "Allows any webpage to be requested." )

MediaPlayer.Cvars.QueueLimit = CreateConVar( "mediaplayer_queue_limit", 64, {
	FCVAR_REPLICATED,
	FCVAR_SERVER_CAN_EXECUTE
}, "Maximum size of a media player queue." )

if SERVER then

	-- Distance au-delà de laquelle la télé se coupe automatiquement pour le
	-- joueur (il est retiré des spectateurs : audio + lecteur stoppés). 0 = off.
	MediaPlayer.Cvars.ListenDistance = CreateConVar( "mediaplayer_listen_distance", 500,
		{ FCVAR_ARCHIVE, FCVAR_NOTIFY },
		"Distance (unités) au-delà de laquelle la télé se coupe automatiquement pour le joueur. 0 = désactivé." )

end

if CLIENT then

	MediaPlayer.Cvars.Resolution	= CreateClientConVar( "mediaplayer_resolution", 480, true, false )
	MediaPlayer.Cvars.Audio3D		= CreateClientConVar( "mediaplayer_3daudio", 1, true, false )
	MediaPlayer.Cvars.Volume		= CreateClientConVar( "mediaplayer_volume", 0.15, true, false )
	MediaPlayer.Cvars.MuteUnfocused	= CreateClientConVar( "mediaplayer_mute_unfocused", 1, true, false )
	MediaPlayer.Cvars.Fullscreen	= CreateClientConVar( "mediaplayer_fullscreen", 0, false, false )
	MediaPlayer.Cvars.DrawThumbnails = CreateClientConVar( "mediaplayer_draw_thumbnails", 0, true, false )

	-- Distance max d'affichage de l'écran de la TV (en unités). Au-delà, l'écran
	-- n'est plus dessiné (optimisation). 0 = illimité.
	MediaPlayer.Cvars.RenderDistance = CreateClientConVar( "mediaplayer_render_distance", 500, true, false,
		"Distance max d'affichage de l'écran de la TV (unités). 0 = illimité." )

	-- Distance max d'affichage du texte flottant au-dessus de la TV (unités).
	MediaPlayer.Cvars.HintDistance = CreateClientConVar( "mediaplayer_hint_distance", 300, true, false,
		"Distance max d'affichage du texte au-dessus de la TV (unités). 0 = illimité." )

end

