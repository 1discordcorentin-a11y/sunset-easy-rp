-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/theme.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Thème moderne du menu (hold C)

	Palette, polices et helpers de dessin partagés par tous les panneaux :
	- deck de lecture (haut, centré)
	- panneau file d'attente / historique (droite)
------------------------------------------------------------------------------]]

MP = MP or {}

MP.Theme = {

	-- Fonds
	Bg          = Color( 13, 14, 19, 247 ),   -- panneaux principaux
	Surface     = Color( 24, 26, 34 ),        -- zones surélevées (track des onglets…)
	Card        = Color( 28, 31, 41 ),        -- cartes (vidéos en file)
	CardHover   = Color( 40, 44, 58 ),        -- carte survolée

	-- Accent (rouge-rose, identité "vidéo")
	Accent      = Color( 236, 72, 92 ),
	AccentHover = Color( 248, 98, 116 ),
	AccentMuted = Color( 236, 72, 92, 45 ),

	-- Texte
	Text        = Color( 240, 241, 247 ),
	SubText     = Color( 152, 155, 170 ),
	Faint       = Color( 108, 111, 126 ),

	-- États
	Success     = Color( 80, 200, 120 ),
	Warning     = Color( 230, 180, 60 ),
	Danger      = Color( 226, 84, 84 ),
	Disabled    = Color( 70, 73, 86 ),

	-- Divers
	Divider     = Color( 255, 255, 255, 14 ),
	Track       = Color( 255, 255, 255, 26 ),
	Border      = Color( 255, 255, 255, 24 ),

	Radius      = 12,
	CardRadius  = 8,
}

--[[--------------------------------------------
	Polices
----------------------------------------------]]

surface.CreateFont( "MP.UI.Display", { font = "Roboto", size = 20, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Header",  { font = "Roboto", size = 24, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Title",   { font = "Roboto", size = 17, weight = 600, antialias = true } )
surface.CreateFont( "MP.UI.Body",    { font = "Roboto", size = 15, weight = 500, antialias = true } )
surface.CreateFont( "MP.UI.Label",   { font = "Roboto", size = 13, weight = 600, antialias = true } )
surface.CreateFont( "MP.UI.Small",   { font = "Roboto", size = 12, weight = 400, antialias = true } )
surface.CreateFont( "MP.UI.Tiny",    { font = "Roboto", size = 11, weight = 700, antialias = true } )
surface.CreateFont( "MP.UI.Time",    { font = "Roboto", size = 13, weight = 500, antialias = true } )

--[[--------------------------------------------
	Helpers de dessin
----------------------------------------------]]

---
-- Mélange deux couleurs (f = 0 → a, f = 1 → b).
--
function MP.Theme.Mix( a, b, f )
	return Color(
		a.r + ( b.r - a.r ) * f,
		a.g + ( b.g - a.g ) * f,
		a.b + ( b.b - a.b ) * f,
		a.a + ( b.a - a.a ) * f
	)
end

---
-- Fraction de survol animée (0..1), stockée sur le panneau.
-- À appeler depuis Paint/Think pour des transitions douces.
--
function MP.Theme.HoverFrac( pnl, hovered, speed )
	local target = hovered and 1 or 0
	local f = pnl.__mpHover or 0

	f = f + ( target - f ) * math.Clamp( FrameTime() * ( speed or 10 ), 0, 1 )

	if math.abs( target - f ) < 0.005 then
		f = target
	end

	pnl.__mpHover = f
	return f
end

---
-- Fond de panneau standard : bord fin + fond arrondi.
--
function MP.Theme.DrawPanelBg( w, h, radius, bgCol )
	radius = radius or MP.Theme.Radius
	bgCol = bgCol or MP.Theme.Bg

	draw.RoundedBox( radius, 0, 0, w, h, MP.Theme.Border )
	draw.RoundedBox( radius - 1, 1, 1, w - 2, h - 2, bgCol )
end

---
-- Tronque un texte avec une ellipse pour tenir dans maxw pixels.
--
local function utf8Cut( text, numChars )
	local byteEnd = utf8.offset( text, numChars + 1 )
	return byteEnd and string.sub( text, 1, byteEnd - 1 ) or text
end

function MP.Theme.Elide( text, font, maxw )
	if not text or maxw <= 0 then return "" end

	surface.SetFont( font )

	local tw = surface.GetTextSize( text )
	if tw <= maxw then return text end

	local suffix = "…"
	local len = utf8.len( text )

	if not len then
		-- texte utf8 invalide : repli octet par octet
		while #text > 1 and select( 1, surface.GetTextSize( text .. suffix ) ) > maxw do
			text = string.sub( text, 1, #text - 1 )
		end
		return text .. suffix
	end

	-- point de départ proportionnel, puis affinage
	local n = math.min( len, math.floor( len * maxw / tw ) + 2 )

	while n > 0 do
		local cut = utf8Cut( text, n )
		if select( 1, surface.GetTextSize( cut .. suffix ) ) <= maxw then
			return cut .. suffix
		end
		n = n - 1
	end

	return suffix
end

---
-- Habille la scrollbar d'un DScrollPanel (fine, discrète).
--
function MP.Theme.StyleScrollBar( vbar )

	vbar:SetWide( 4 )
	vbar:SetHideButtons( true )

	vbar.Paint = function() end

	vbar.btnGrip.Paint = function( grip, w, h )
		local f = MP.Theme.HoverFrac( grip, grip:IsHovered() or grip.Depressed, 12 )
		draw.RoundedBox( 2, 0, 0, w, h,
			MP.Theme.Mix( MP.Theme.Track, Color( 255, 255, 255, 90 ), f ) )
	end

end

