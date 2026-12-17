-- oink.industries
-- lua source: addons/opti_wks_television/lua/autorun/menubar/mp_options.lua
hook.Add( "PopulateMenuBar", "MediaPlayerOptions_MenuBar", function( menubar )

	local m = menubar:AddOrGetMenu( "▶  Télévision" )

	m:AddCVar( "Plein écran", "mediaplayer_fullscreen", "1", "0" )

	m:AddSpacer()

	m:AddOption( "Tout éteindre", function()
		for _, mp in ipairs(MediaPlayer.GetAll()) do
			MediaPlayer.RequestListen( mp )
		end

		MediaPlayer.HideSidebar()
	end )

end )

