-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/controls/dmediaplayerrequest.lua
--[[----------------------------------------------------------------------------
	Fenêtre simple de demande de vidéo

	Au lieu d'une page web avec des services, on affiche juste un champ pour
	coller un lien YouTube et l'envoyer.
------------------------------------------------------------------------------]]

-- Ce fichier est chargé avant shared.lua : on s'assure que la table existe.
MediaPlayer = MediaPlayer or {}

surface.CreateFont( "MP.Req.Title", { font = "Roboto", size = 22, weight = 700, antialias = true } )
surface.CreateFont( "MP.Req.Sub",   { font = "Roboto", size = 13, weight = 400, antialias = true } )
surface.CreateFont( "MP.Req.Btn",   { font = "Roboto", size = 15, weight = 600, antialias = true } )
surface.CreateFont( "MP.Req.Close", { font = "Roboto", size = 26, weight = 500, antialias = true } )

-- Récupère une couleur du thème avec valeur de repli
local function T( key, fallback )
	return ( MP and MP.Theme and MP.Theme[key] ) or fallback
end

-- Couleur "or" pour l'indication VIP
local GoldColor = Color( 255, 205, 40 )


--[[--------------------------------------------
	Pop-up "accès refusé" (réservé VIP)
----------------------------------------------]]

function MediaPlayer.ShowAccessDenied( msg )

	if IsValid( MediaPlayer._DeniedPopup ) then
		MediaPlayer._DeniedPopup:Remove()
	end

	local f = vgui.Create( "DFrame" )
	f:SetSize( 430, 196 )
	f:Center()
	f:SetTitle( "" )
	f:ShowCloseButton( false )
	f:MakePopup()
	MediaPlayer._DeniedPopup = f

	f.Paint = function( s, w, h )
		draw.RoundedBox( 10, 0, 0, w, h, T("Bg", Color(18,19,24,250)) )
		draw.RoundedBoxEx( 10, 0, 0, w, 4, T("Accent", Color(236,72,92)), true, true, false, false )

		draw.SimpleText( "Accès refusé", "MP.Req.Title", w/2, 42, T("Text", color_white),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		-- Indication VIP en or, au-dessus du message
		draw.SimpleText( "(Réservé au VIP)", "MP.Req.Btn", w/2, 76, GoldColor,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		draw.SimpleText( msg, "MP.Req.Sub", w/2, 104, T("SubText", Color(150,152,166)),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local ok = vgui.Create( "DButton", f )
	ok:SetText( "" )
	ok:SetSize( 130, 36 )
	ok:SetPos( (430 - 130) / 2, 142 )
	ok.DoClick = function() f:Remove() end
	ok.Paint = function( s, w, h )
		local c = s:IsHovered() and T("AccentHover", Color(248,98,116)) or T("Accent", Color(236,72,92))
		draw.RoundedBox( 6, 0, 0, w, h, c )
		draw.SimpleText( "OK", "MP.Req.Btn", w/2, h/2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

end


--[[--------------------------------------------
	Fenêtre de demande de vidéo
----------------------------------------------]]

local PANEL = {}

AccessorFunc( PANEL, "m_MediaPlayer", "MediaPlayer" )

function PANEL:Init()

	self:SetSize( 540, 210 )
	self:Center()
	self:SetTitle( "" )
	self:ShowCloseButton( false )
	self:SetDraggable( true )
	self:MakePopup()

	-- Bouton fermer (custom)
	self.CloseBtn = vgui.Create( "DButton", self )
	self.CloseBtn:SetText( "" )
	self.CloseBtn:SetSize( 28, 28 )
	self.CloseBtn.DoClick = function() self:Close() end
	self.CloseBtn.Paint = function( s, w, h )
		draw.SimpleText( "×", "MP.Req.Close", w/2, h/2 - 1,
			s:IsHovered() and T("Text", color_white) or T("SubText", Color(150,152,166)),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	-- Champ : coller le lien
	self.Entry = vgui.Create( "DTextEntry", self )
	self.Entry:SetFont( "MP.Req.Sub" )
	self.Entry:SetPlaceholderText( "Colle ton lien YouTube ici…" )
	self.Entry.OnEnter = function() self:Submit() end
	self.Entry.Paint = function( s, w, h )
		draw.RoundedBox( 6, 0, 0, w, h, T("Card", Color(36,38,48)) )
		s:DrawTextEntryText( T("Text", color_white), T("Accent", Color(236,72,92)), T("Text", color_white) )
	end

	-- Bouton envoyer
	self.SendBtn = vgui.Create( "DButton", self )
	self.SendBtn:SetText( "" )
	self.SendBtn.DoClick = function() self:Submit() end
	self.SendBtn.Paint = function( s, w, h )
		local c = s:IsHovered() and T("AccentHover", Color(248,98,116)) or T("Accent", Color(236,72,92))
		draw.RoundedBox( 6, 0, 0, w, h, c )
		draw.SimpleText( "Envoyer", "MP.Req.Btn", w/2, h/2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	-- Focus sur le champ
	self.Entry:RequestFocus()

end

function PANEL:PerformLayout( w, h )

	if not IsValid( self.Entry ) then return end

	self.CloseBtn:SetPos( w - 36, 8 )

	local pad = 24
	local btnW = 110

	self.Entry:SetPos( pad, 118 )
	self.Entry:SetSize( w - pad * 2 - btnW - 8, 40 )

	self.SendBtn:SetPos( w - pad - btnW, 118 )
	self.SendBtn:SetSize( btnW, 40 )

end

function PANEL:Paint( w, h )

	draw.RoundedBox( 10, 0, 0, w, h, T("Bg", Color(18,19,24,250)) )
	draw.RoundedBoxEx( 10, 0, 0, w, 4, T("Accent", Color(236,72,92)), true, true, false, false )

	draw.SimpleText( "Mettre une vidéo YouTube", "MP.Req.Title", 24, 42, T("Text", color_white),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( "Colle le lien d'une vidéo YouTube puis clique sur Envoyer.", "MP.Req.Sub",
		24, 76, T("SubText", Color(150,152,166)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

end

function PANEL:Submit()

	local url = string.Trim( self.Entry:GetValue() or "" )
	if url == "" then return end

	MediaPlayer.Request( self:GetMediaPlayer(), url )
	self:Close()

end

function PANEL:Close()
	self:OnClose()
	self:Remove()
end

function PANEL:OnClose()
end

vgui.Register( "MPRequestFrame", PANEL, "DFrame" )

