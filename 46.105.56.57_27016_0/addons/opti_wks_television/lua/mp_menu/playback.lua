-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/playback.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Deck de lecture (haut de l'écran, centré)

	Affiche la vidéo en cours : lecture/pause, titre, "Ajoutée par",
	barre de progression avec temps, skip (staff) et volume.
------------------------------------------------------------------------------]]

local ceil = math.ceil
local clamp = math.Clamp

local FormatSeconds = MediaPlayerUtils.FormatSeconds

local PANEL = {}

PANEL.Height = 116
PANEL.Padding = 16
PANEL.SeekMargin = 70   -- réserve latérale pour les libellés de temps
PANEL.VolumeWidth = 150

function PANEL:Init()

	self:SetName( "MediaPlayerDeck" )

	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	self.PlayPauseBtn = vgui.Create( "MP.PlayPauseButton", self )

	self.BtnList = vgui.Create( "DHorizontalList", self )
	self.BtnList:SetSpacing( 6 )

	-- Point d'extension : permet d'ajouter des boutons au deck
	hook.Run( MP.EVENTS.UI.SETUP_PLAYBACK_PANEL, self )

	if self._privileged then
		self.SkipBtn = vgui.Create( "MP.SkipButton" )
		self:AddButton( self.SkipBtn )
	end

	self.Volume = vgui.Create( "MP.VolumeControl", self )

	self.Seekbar = vgui.Create( "MP.Seekbar", self )
	self.Seekbar:Hide()

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function PANEL:AddButton( panel )
	self.BtnList:AddItem( panel )
end

function PANEL:OnMediaPlayerChanged( mp )

	self.MediaPlayerId = mp:GetId()

	self:OnMediaChanged( mp:GetMedia() )
	self:OnPlayerStateChanged( mp:GetPlayerState() )

	if not self.MediaChangedHandle then
		self.MediaChangedHandle = function( ... )
			if ValidPanel( self ) then
				self:OnMediaChanged( ... )
			end
		end
		mp:on( MP.EVENTS.MEDIA_CHANGED, self.MediaChangedHandle )
	end

	if not self.PlayerStateChangeHandle then
		self.PlayerStateChangeHandle = function( ... )
			if ValidPanel( self ) then
				self:OnPlayerStateChanged( ... )
			end
		end
		mp:on( MP.EVENTS.PLAYER_STATE_CHANGED, self.PlayerStateChangeHandle )
	end

end

function PANEL:OnMediaChanged( media )

	self._Media = media

	if media then
		self._title = media:Title() or ""
		self._ownerName = media:OwnerName() or "Inconnu"
		self._timed = media:IsTimed()

		local sid = media:OwnerSteamID() or ""
		self:SetTooltip( self._title .. "  —  ajoutée par " .. self._ownerName ..
			( sid ~= "" and ( " (" .. sid .. ")" ) or "" ) )

		self.BtnList:Show()
	else
		self._title = nil
		self._timed = false
		self:SetTooltip( nil )

		self.BtnList:Hide()
	end

	if media and self._timed then
		self.Seekbar:SetMedia( media )
		self.Seekbar:Show()
	else
		self.Seekbar:SetMedia( nil )
		self.Seekbar:Hide()
	end

	-- propage le média à tous les boutons
	for _, btn in pairs( self.BtnList:GetItems() ) do
		if ValidPanel( btn ) and isfunction( btn.SetMedia ) then
			btn:SetMedia( media )
		end
	end

	self.PlayPauseBtn:SetMedia( media )

	self:InvalidateLayout()

end

function PANEL:OnPlayerStateChanged( playerState )

	self.PlayPauseBtn:SetPlayerState( playerState )

end

function PANEL:Paint( w, h )

	MP.Theme.DrawPanelBg( w, h )

	local pad = self.Padding
	local textX = pad + 48 + 14
	local media = self._Media

	if not media then
		draw.SimpleText( "Aucune vidéo en cours", "MP.UI.Title", textX, 28,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Ajoute une vidéo depuis le panneau de droite", "MP.UI.Small", textX, 50,
			MP.Theme.Faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		return
	end

	local maxw = self._titleMaxW or ( w - textX - pad )

	-- Titre
	draw.SimpleText( MP.Theme.Elide( self._title, "MP.UI.Title", maxw ),
		"MP.UI.Title", textX, 27, MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- Ajoutée par
	surface.SetFont( "MP.UI.Small" )
	local prefix = "Ajoutée par "
	local pw = surface.GetTextSize( prefix )

	draw.SimpleText( prefix, "MP.UI.Small", textX, 49,
		MP.Theme.Faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( MP.Theme.Elide( self._ownerName, "MP.UI.Small", maxw - pw ),
		"MP.UI.Small", textX + pw, 49, MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- Séparateur entre les boutons d'action et le volume
	if #self.BtnList:GetItems() > 0 then
		surface.SetDrawColor( MP.Theme.Divider )
		surface.DrawRect( w - pad - self.VolumeWidth - 14, 26, 1, 24 )
	end

	-- Rangée du bas : temps + seekbar, ou badge direct
	local rowY = h - 26

	if self._timed then
		local duration = media:Duration() or 0
		local curTime

		if self.Seekbar._privileged and self.Seekbar:IsEditing() then
			curTime = ( self.Seekbar.m_fSlideX or 0 ) * duration
		else
			curTime = media:CurrentTime()
		end

		curTime = clamp( curTime or 0, 0, duration )

		draw.SimpleText( FormatSeconds( curTime ), "MP.UI.Time", self.SeekMargin - 10, rowY,
			MP.Theme.SubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		draw.SimpleText( FormatSeconds( duration ), "MP.UI.Time", w - self.SeekMargin + 10, rowY,
			MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	else
		-- média non minuté (stream, page web…)
		draw.RoundedBox( 3, pad, rowY - 3, 6, 6, MP.Theme.Danger )
		draw.SimpleText( "EN DIRECT", "MP.UI.Label", pad + 12, rowY,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

end

function PANEL:PerformLayout()

	local w, h = self:GetSize()
	local pad = self.Padding

	self:SetTall( self.Height )

	self.PlayPauseBtn:SetPos( pad, 14 )

	-- Volume à droite (rangée du haut)
	self.Volume:SetSize( self.VolumeWidth, 28 )
	self.Volume:SetPos( w - pad - self.VolumeWidth, 24 )

	-- Boutons d'action à gauche du volume
	self.BtnList:InvalidateLayout( true )
	local bx = w - pad - self.VolumeWidth - 28 - self.BtnList:GetWide()
	self.BtnList:SetPos( bx, 38 - ceil( self.BtnList:GetTall() / 2 ) )

	-- Largeur max du titre
	local textX = pad + 48 + 14
	local rightLimit

	if self.BtnList:IsVisible() and #self.BtnList:GetItems() > 0 then
		rightLimit = bx
	else
		rightLimit = w - pad - self.VolumeWidth - 14
	end

	self._titleMaxW = rightLimit - textX - 8

	-- Seekbar (rangée du bas)
	self.Seekbar:SetSize( w - self.SeekMargin * 2, 18 )
	self.Seekbar:SetPos( self.SeekMargin, h - 35 )

end

function PANEL:OnRemove()

	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )

	local mp = MediaPlayer.GetById( self.MediaPlayerId )

	if mp then
		if self.MediaChangedHandle then
			mp:removeListener( MP.EVENTS.MEDIA_CHANGED, self.MediaChangedHandle )
		end
		if self.PlayerStateChangeHandle then
			mp:removeListener( MP.EVENTS.PLAYER_STATE_CHANGED, self.PlayerStateChangeHandle )
		end
	end

end

derma.DefineControl( "MP.Playback", "", PANEL, "EditablePanel" )


--[[--------------------------------------------
	Bouton lecture/pause (rond, accentué)
----------------------------------------------]]

local PLAYPAUSE_BTN = {
	StateIcons = {
		[1] = nil,        -- MP_STATE_ENDED
		[2] = "mp-pause", -- MP_STATE_PLAYING
		[3] = "mp-play"   -- MP_STATE_PAUSED
	}
}

function PLAYPAUSE_BTN:Init()
	self.BaseClass.Init( self )

	self:SetSize( 48, 48 )
	self:SetHighlighted( true )
end

function PLAYPAUSE_BTN:SetPlayerState( playerState )

	self.PlayerState = playerState

	local icon = self.StateIcons[ ( playerState or 0 ) + 1 ]

	self._idle = ( icon == nil )
	self:SetIcon( icon or "mp-play" )

	-- curseur main uniquement pour les joueurs autorisés
	if hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) then
		self:SetCursor( "hand" )
	else
		self:SetCursor( "arrow" )
	end

	self:InvalidateLayout()

end

function PLAYPAUSE_BTN:PerformLayout()

	self.m_Icon:SizeToContents()
	self.m_Icon:Center()

	-- le triangle "play" paraît décentré : on le décale légèrement
	if self:GetIcon() == "mp-play" then
		local x, y = self.m_Icon:GetPos()
		self.m_Icon:SetPos( x + 2, y )
	end

end

function PLAYPAUSE_BTN:Paint( w, h )

	local col

	if self._idle then
		col = MP.Theme.Disabled
	else
		local f = MP.Theme.HoverFrac( self, self:IsHovered() )
		col = MP.Theme.Mix( MP.Theme.Accent, MP.Theme.AccentHover, f )
	end

	draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, col )

end

function PLAYPAUSE_BTN:DoClick()

	hook.Run( MP.EVENTS.UI.TOGGLE_PAUSE )

end

derma.DefineControl( "MP.PlayPauseButton", "", PLAYPAUSE_BTN, "MP.SidebarButton" )


--[[--------------------------------------------
	Barre de progression / seek
----------------------------------------------]]

local SEEKBAR = {}

SEEKBAR.BarHeight = 4
SEEKBAR.KnobSize = 12

AccessorFunc( SEEKBAR, "m_Media", "Media" )

function SEEKBAR:Init()

	self.BaseClass.Init( self )

	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	local seekbar = self

	self.Knob:SetSize( self.KnobSize, self.KnobSize )
	self.Knob.Paint = function( knob, w, h )
		local visible = seekbar._privileged and
			( seekbar:IsEditing() or seekbar:IsHovered() or knob:IsHovered() or knob.Depressed )
		local f = MP.Theme.HoverFrac( knob, visible, 14 )

		if f <= 0.01 then return end

		draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, Color( 255, 255, 255, 255 * f ) )
	end

	self.Knob.OnMousePressed = function( panel, mousecode )
		if not seekbar._privileged then return end
		seekbar:OnStartEditing()
		DButton.OnMousePressed( panel, mousecode )
	end
	self.Knob.OnMouseReleased = function( panel, mousecode )
		seekbar:OnStopEditing()
		DButton.OnMouseReleased( panel, mousecode )
	end

	self:SetCursor( self._privileged and "hand" or "arrow" )

	-- Supprime un enfant caché hérité du DSlider
	for _, child in pairs( self:GetChildren() ) do
		if child ~= self.Knob then
			child:Remove()
		end
	end

end

function SEEKBAR:OnStartEditing()

	-- seuls les admins/propriétaires peuvent naviguer
	if not self._privileged then return end

	hook.Run( MP.EVENTS.UI.START_SEEKING, self )

end

function SEEKBAR:OnStopEditing()

	if not self._privileged then return end

	hook.Run( MP.EVENTS.UI.STOP_SEEKING, self )

	if self.m_Media then
		local seekTime = ceil( ( self.m_fSlideX or 0 ) * self.m_Media:Duration() )
		hook.Run( MP.EVENTS.UI.SEEK, seekTime )
	end

end

function SEEKBAR:OnMousePressed( mcode )
	if not self._privileged then return end
	self:OnStartEditing()
	self.BaseClass.OnMousePressed( self, mcode )
end

function SEEKBAR:OnMouseReleased( mcode )
	self:OnStopEditing()
	self.BaseClass.OnMouseReleased( self, mcode )
end

function SEEKBAR:Think()

	local media = self.m_Media

	if media and not self:IsEditing() then
		local duration = math.max( media:Duration() or 0, 0.001 )
		local progress = ( media:CurrentTime() or 0 ) / duration

		self:SetSlideX( clamp( progress, 0, 1 ) )
		self:InvalidateLayout()
	end

end

function SEEKBAR:Paint( w, h )

	local bh = self.BarHeight
	local y = ceil( h / 2 - bh / 2 )
	local progress = clamp( self.m_fSlideX or 0, 0, 1 )

	draw.RoundedBox( bh / 2, 0, y, w, bh, MP.Theme.Track )

	local pw = ceil( w * progress )
	if pw > 0 then
		draw.RoundedBox( bh / 2, 0, y, math.max( pw, bh ), bh, MP.Theme.Accent )
	end

end

derma.DefineControl( "MP.Seekbar", "", SEEKBAR, "DSlider" )

