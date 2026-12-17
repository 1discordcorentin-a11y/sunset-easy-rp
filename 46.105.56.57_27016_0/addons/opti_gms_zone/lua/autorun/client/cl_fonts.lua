-- oink.industries
-- lua source: addons/opti_gms_zone/lua/autorun/client/cl_fonts.lua
// Multiple Customizable Zone Areas
// The Commander

surface.CreateFont( "MenuLarge", {
    font = "Verdana",
    size = 20, // 15
    weight = 600,
    antialias = true
})

surface.CreateFont("Menu1", {
	font = "Tahoma", 
	size = 18, 
	weight = 800, 
	blursize = 0, 
	scanlines = 0, 
	antialias = true, 
	shadow = true, 
})

surface.CreateFont("Menu2", {
	font = "Tahoma", 
	size = 26, 
	weight = 800, 
	blursize = 0, 
	scanlines = 0, 
	antialias = true, 
	shadow = true, 
})

surface.CreateFont("Menu3", {
	font = "Tahoma", 
	size = 14, 
	weight = 800, 
	blursize = 0, 
	scanlines = 0, 
	antialias = true, 
	shadow = true, 
})

surface.CreateFont("Menu4", {
	font = "Tahoma", 
	size = 12, 
	weight = 800, 
	blursize = 0, 
	scanlines = 0, 
	antialias = true, 
	shadow = true, 
})

surface.CreateFont( "ZoneWallText", {
	font = "Tahoma", -- Use the font-name which is shown to you by your operating system Font Viewer, not the file name
	size = 72,
	weight = 600,
})

surface.CreateFont( "ZoneFont" ,{ 
	font = "Impact",
	size = ScreenScale( 40 ),
	weight = 500,
	antialias = true,
})
 
surface.CreateFont( "ZoneFont2" , {
	font = "Impact",
	size = ScreenScale( 12 ),
	weight = 500,
	antialias = true,
	shadow = true,
})

surface.CreateFont( "CZ_SafeZone", {
	font = "Tahoma",
	size = 22,
	weight = 800,
	antialias = true,
})

-- Badge "SAFEZONE" modernise : titre + sous-titre.
surface.CreateFont( "CZ_SafeZoneTitle", {
	font = "Tahoma",
	size = 21,
	weight = 700,
	antialias = true,
})

surface.CreateFont( "CZ_SafeZoneSub", {
	font = "Tahoma",
	size = 13,
	weight = 500,
	antialias = true,
})
