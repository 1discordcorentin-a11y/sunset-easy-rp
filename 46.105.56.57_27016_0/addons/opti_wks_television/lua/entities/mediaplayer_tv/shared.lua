-- oink.industries
-- lua source: addons/opti_wks_television/lua/entities/mediaplayer_tv/shared.lua
AddCSLuaFile()

if SERVER then
	resource.AddFile( "models/gmod_tower/suitetv_large.mdl" )
	resource.AddFile( "materials/models/gmod_tower/suitetv_large.vmt" )
	resource.AddSingleFile( "materials/entities/mediaplayer_tv.png" )
end

DEFINE_BASECLASS( "mediaplayer_base" )

ENT.PrintName 		= "Télévision grand écran"
ENT.Author 			= "Samuel Maddock"
ENT.Instructions 	= "Clic droit sur la TV pour voir les options. Ou appuie sur E pour l'allumer."
ENT.Category 		= "Télévision"

ENT.Type = "anim"
ENT.Base = "mediaplayer_base"

ENT.Spawnable = true

ENT.Model = Model( "models/gmod_tower/suitetv_large.mdl" )

list.Set( "MediaPlayerModelConfigs", ENT.Model, {
	angle = Angle(-90, 90, 0),
	offset = Vector(6, 59.49, 103.65),
	width = 119,
	height = 69
} )

function ENT:SetupDataTables()
	BaseClass.SetupDataTables( self )

	self:NetworkVar( "String", 1, "MediaThumbnail" )
end

if SERVER then

	function ENT:SetupMediaPlayer( mp )
		mp:on("mediaChanged", function(media) self:OnMediaChanged(media) end)
	end

	function ENT:OnMediaChanged( media )
		self:SetMediaThumbnail( media and media:Thumbnail() or "" )
	end

else -- CLIENT

	local draw = draw
	local surface = surface
	local Start3D2D = cam.Start3D2D
	local End3D2D = cam.End3D2D
	local DrawHTMLMaterial = DrawHTMLMaterial

	local TEXT_ALIGN_CENTER = TEXT_ALIGN_CENTER
	local color_white = color_white
	local EyePos = EyePos
	local RenderDistCvar = MediaPlayer.Cvars.RenderDistance
	local HintDistCvar = MediaPlayer.Cvars.HintDistance

	local StaticMaterial = Material( "theater/STATIC" )
	local TextScale = 700

	-- Texte flottant au-dessus de la TV
	surface.CreateFont( "MP.TVHint", {
		font = "Roboto",
		size = 64,
		weight = 800,
		antialias = true
	} )

	surface.CreateFont( "MP.TVHintVIP", {
		font = "Roboto",
		size = 48,
		weight = 800,
		antialias = true
	} )

	local HintText = 'Appuyer sur "C" pour contrôler le volume et passer les PUB'
	local HintVIP = "(Réservé au VIP)"
	local HintWhite = Color( 255, 255, 255 )
	local HintGold = Color( 255, 205, 40 )
	local HintBlack = Color( 0, 0, 0 )
	local HintOffsets = { {3,0},{-3,0},{0,3},{0,-3},{3,3},{-3,-3},{3,-3},{-3,3} }

	-- Dessine une ligne de texte avec contour noir (centrée, alignée en bas)
	local function DrawHintLine( text, font, x, y, col )
		for i = 1, #HintOffsets do
			local o = HintOffsets[i]
			draw.SimpleText( text, font, x + o[1], y + o[2], HintBlack,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
		end
		draw.SimpleText( text, font, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
	end

	function ENT:Draw()
		self:DrawModel()

		local distSqr = self:GetPos():DistToSqr( EyePos() )

		-- Texte flottant : distance plus courte (par défaut 300 unités)
		local hintDist = HintDistCvar:GetFloat()
		if hintDist <= 0 or distSqr <= hintDist * hintDist then
			self:DrawFloatingHint()
		end

		-- Écran : au-delà de la distance configurée (par défaut 500), on ne le
		-- dessine plus. Le modèle de la TV reste visible.
		local maxDist = RenderDistCvar:GetFloat()
		if maxDist > 0 and distSqr > maxDist * maxDist then
			return
		end

		local mp = self:GetMediaPlayer()

		if not mp then
			self:DrawMediaPlayerOff()
		end
	end

	local HTMLMAT_STYLE_ARTWORK_BLUR = 'htmlmat.style.artwork_blur'
	AddHTMLMaterialStyle( HTMLMAT_STYLE_ARTWORK_BLUR, {
		width = 720,
		height = 480
	}, HTMLMAT_STYLE_BLUR )

	local DrawThumbnailsCvar = MediaPlayer.Cvars.DrawThumbnails

	function ENT:DrawMediaPlayerOff()
		local w, h, pos, ang = self:GetMediaPlayerPosition()
		local thumbnail = self:GetMediaThumbnail()

		Start3D2D( pos, ang, 1 )
			if DrawThumbnailsCvar:GetBool() and thumbnail != "" then
				DrawHTMLMaterial( thumbnail, HTMLMAT_STYLE_ARTWORK_BLUR, w, h )
			else
				surface.SetDrawColor( color_white )
				surface.SetMaterial( StaticMaterial )
				surface.DrawTexturedRect( 0, 0, w, h )
			end
		End3D2D()


		local scale = w / TextScale
		Start3D2D( pos, ang, scale )
			local tw, th = w / scale, h / scale
			draw.SimpleText( "Appuie sur E pour regarder", "MediaTitle",
				tw/2, th/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		End3D2D()
	end

	-- Texte d'aide affiché en continu au-dessus de l'écran
	function ENT:DrawFloatingHint()
		local w, h, pos, ang = self:GetMediaPlayerPosition()
		if not pos then return end

		surface.SetFont( "MP.TVHint" )
		local tw, th = surface.GetTextSize( HintText )
		if tw <= 0 then return end

		-- Le texte fait ~95% de la largeur de l'écran, juste au-dessus du bord haut
		local scale = ( w * 0.95 ) / tw
		local x = ( w / scale ) * 0.5

		Start3D2D( pos, ang, scale )
			-- Indication VIP en or, au-dessus du message
			DrawHintLine( HintVIP, "MP.TVHintVIP", x, -th * 1.55, HintGold )
			-- Message principal en blanc
			DrawHintLine( HintText, "MP.TVHint", x, -th * 0.4, HintWhite )
		End3D2D()
	end

end

