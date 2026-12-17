-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/queue.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Panneau de droite

	"Prochaines vidéos" : compteur, bouton AJOUTER, liste de la file
	d'attente en cartes. Pour le staff, un onglet Historique s'ajoute.
------------------------------------------------------------------------------]]

local FormatSeconds = MediaPlayerUtils.FormatSeconds

--[[--------------------------------------------
	Panneau racine (droite)
----------------------------------------------]]

local BOARD = {}

BOARD.HeaderHeight = 64

function BOARD:Init()

	self:SetName( "MediaPlayerQueueBoard" )

	self._queueCount = 0

	local board = self

	-- En-tête : titre + compteur + bouton AJOUTER
	self.Header = vgui.Create( "Panel", self )
	self.Header:Dock( TOP )
	self.Header:SetTall( self.HeaderHeight )
	self.Header.Paint = function( pnl, w, h )
		draw.SimpleText( "PROCHAINES VIDÉOS", "MP.UI.Display", 16, 14,
			MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

		local count = board._queueCount
		local txt

		if count == 0 then
			txt = "Aucune vidéo en attente"
		elseif count == 1 then
			txt = "1 vidéo en attente"
		else
			txt = count .. " vidéos en attente"
		end

		draw.SimpleText( txt, "MP.UI.Small", 16, 38,
			MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

		surface.SetDrawColor( MP.Theme.Divider )
		surface.DrawRect( 12, h - 1, w - 24, 1 )
	end

	self.AddVidBtn = vgui.Create( "MP.AddVideoButton", self.Header )
	self.Header.AddVidBtn = self.AddVidBtn

	self.Header.PerformLayout = function( pnl, w, h )
		board.AddVidBtn:InvalidateLayout( true )
		board.AddVidBtn:CenterVertical()
		board.AddVidBtn:AlignRight( 14 )
	end

	-- Vues de contenu
	self.QueueView = vgui.Create( "MP.QueueList" )

	local staff = MediaPlayer.IsStaff and MediaPlayer.IsStaff( LocalPlayer() )

	-- Onglets segmentés : réservés au staff (Historique)
	if staff then
		self.HistoryView = vgui.Create( "MP.HistoryView" )

		self.Tabs = vgui.Create( "MP.SegmentTabs", self )
		self.Tabs:Dock( TOP )
		self.Tabs:DockMargin( 12, 10, 12, 2 )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )
	self.Content:DockMargin( 12, 8, 8, 12 )

	self.QueueView:SetParent( self.Content )
	self.QueueView:Dock( FILL )

	if staff then
		self.HistoryView:SetParent( self.Content )
		self.HistoryView:Dock( FILL )

		self.Tabs:AddTab( "File d'attente", self.QueueView )
		self.Tabs:AddTab( "Historique", self.HistoryView )
	end

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function BOARD:OnMediaPlayerChanged( mp )

	self.MediaPlayerId = mp:GetId()

	self.AddVidBtn:SetLocked( mp:GetQueueLocked() )

	self:OnQueueChanged( mp:GetMediaQueue() )

	if not self.QueueChangedHandle then
		self.QueueChangedHandle = function( ... )
			if ValidPanel( self ) then
				self:OnQueueChanged( ... )
			end
		end
		mp:on( MP.EVENTS.QUEUE_CHANGED, self.QueueChangedHandle )
	end

end

function BOARD:OnQueueChanged( queue )

	queue = queue or {}

	self._queueCount = table.Count( queue )
	self.QueueView:SetQueue( queue )

end

function BOARD:Paint( w, h )

	MP.Theme.DrawPanelBg( w, h )

end

function BOARD:OnRemove()

	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )

	local mp = MediaPlayer.GetById( self.MediaPlayerId )

	if mp and self.QueueChangedHandle then
		mp:removeListener( MP.EVENTS.QUEUE_CHANGED, self.QueueChangedHandle )
	end

end

derma.DefineControl( "MP.QueueBoard", "", BOARD, "EditablePanel" )


--[[--------------------------------------------
	Bouton AJOUTER
----------------------------------------------]]

local ADD_VIDEO_BTN = {}

function ADD_VIDEO_BTN:Init()

	-- NE PAS appeler self.BaseClass.Init ici : DIconLabeledButton:Init le fait
	-- déjà, et le rappeler provoquerait une récursion infinie.

	self.BtnLbl = vgui.Create( "DLabel", self )
	self.BtnLbl:SetFont( "MP.UI.Label" )
	self.BtnLbl:SetText( "AJOUTER" )
	self.BtnLbl:SetTextColor( color_white )

	self:SetTall( 32 )
	self:SetPadding( 12 )
	self:SetLabelSpacing( 6 )

	self:SetIcon( "mp-plus" )
	self:SetCursor( "hand" )

end

function ADD_VIDEO_BTN:SetLocked( locked )

	local restricted = ( locked and not hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) ) or false

	self._locked = restricted

	self:SetDisabled( restricted )
	self:SetIcon( restricted and "mp-lock" or "mp-plus" )
	self:SetTooltip( restricted and "File verrouillée par le staff" or nil )
	self:SetCursor( restricted and "arrow" or "hand" )

end

function ADD_VIDEO_BTN:Paint( w, h )

	local col

	if self._locked then
		col = MP.Theme.Disabled
	else
		local f = MP.Theme.HoverFrac( self, self:IsHovered() )
		col = MP.Theme.Mix( MP.Theme.Accent, MP.Theme.AccentHover, f )
	end

	draw.RoundedBox( 8, 0, 0, w, h, col )

end

function ADD_VIDEO_BTN:DoClick()
	hook.Run( MP.EVENTS.UI.OPEN_REQUEST_MENU )
end

derma.DefineControl( "MP.AddVideoButton", "", ADD_VIDEO_BTN, "DIconLabeledButton" )


--[[--------------------------------------------
	Liste de la file d'attente
----------------------------------------------]]

local QUEUE_LIST = {}

function QUEUE_LIST:Init()

	MP.Theme.StyleScrollBar( self:GetVBar() )

end

function QUEUE_LIST:SetQueue( queue )

	self:Clear()

	local i = 0

	for _, media in pairs( queue ) do
		i = i + 1

		local item = self:Add( "MP.MediaItem" )
		item:Dock( TOP )
		item:DockMargin( 0, 0, 6, 6 )
		item:SetIndex( i )
		item:SetMedia( media )

		-- légère apparition en cascade
		item:SetAlpha( 0 )
		item:AlphaTo( 255, 0.15, 0.025 * ( i - 1 ) )
	end

	self._count = i

end

function QUEUE_LIST:Paint( w, h )

	if ( self._count or 0 ) > 0 then return end

	draw.SimpleText( "File d'attente vide", "MP.UI.Title", w / 2, h / 2 - 14,
		MP.Theme.SubText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	draw.SimpleText( "Clique sur AJOUTER pour proposer une vidéo", "MP.UI.Small", w / 2, h / 2 + 10,
		MP.Theme.Faint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

end

derma.DefineControl( "MP.QueueList", "", QUEUE_LIST, "DScrollPanel" )


--[[--------------------------------------------
	Carte d'une vidéo en file
----------------------------------------------]]

local MEDIA_ITEM = {}

MEDIA_ITEM.Height = 60
MEDIA_ITEM.ChipSize = 26
MEDIA_ITEM.TextX = 50

AccessorFunc( MEDIA_ITEM, "m_Media", "Media" )

function MEDIA_ITEM:Init()

	self:SetTall( self.Height )

	self.BtnList = vgui.Create( "DHorizontalList", self )
	self.BtnList:SetSpacing( 4 )
	self.BtnList:SetAlpha( 0 )

end

function MEDIA_ITEM:SetIndex( index )
	self._index = index
end

function MEDIA_ITEM:SetMedia( media )

	self.m_Media = media

	self._title = media:Title() or ""
	self._duration = media:IsTimed() and FormatSeconds( media:Duration() or 0 ) or "Direct"
	self._ownerName = media:OwnerName() or "Inconnu"

	local sid = media:OwnerSteamID() or ""
	self:SetTooltip( self._title .. "  —  ajoutée par " .. self._ownerName ..
		( sid ~= "" and ( " (" .. sid .. ")" ) or "" ) )

	-- Point d'extension : permet d'ajouter des boutons à la carte
	hook.Run( MP.EVENTS.UI.SETUP_MEDIA_PANEL, self, media )

	local privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER )

	-- Bouton "Jouer maintenant" (staff/admin) : lance directement cette vidéo
	if privileged then
		self.PlayBtn = vgui.Create( "MP.PlayNowButton" )
		self:AddButton( self.PlayBtn )
	end

	if privileged or media:IsOwner( LocalPlayer() ) then
		self.RemoveBtn = vgui.Create( "MP.RemoveButton" )
		self:AddButton( self.RemoveBtn )
	end

	-- propage le média à tous les boutons
	for _, btn in pairs( self.BtnList:GetItems() ) do
		if ValidPanel( btn ) and isfunction( btn.SetMedia ) then
			btn:SetMedia( media )
		end
	end

end

function MEDIA_ITEM:AddButton( panel )
	self.BtnList:AddItem( panel )
end

function MEDIA_ITEM:Paint( w, h )

	local hovered = self:IsHovered() or self:IsChildHovered()
	local f = MP.Theme.HoverFrac( self, hovered )

	draw.RoundedBox( MP.Theme.CardRadius, 0, 0, w, h,
		MP.Theme.Mix( MP.Theme.Card, MP.Theme.CardHover, f ) )

	-- pastille d'ordre ("suivante" accentuée)
	local first = ( self._index == 1 )
	local chip = self.ChipSize
	local chipY = math.floor( ( h - chip ) / 2 )

	draw.RoundedBox( 6, 12, chipY, chip, chip,
		first and MP.Theme.AccentMuted or MP.Theme.Track )
	draw.SimpleText( self._index or "?", "MP.UI.Tiny", 12 + chip / 2, h / 2,
		first and MP.Theme.AccentHover or MP.Theme.SubText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	local textX = self.TextX
	local maxw = self._textMaxW or ( w - textX - 12 )

	draw.SimpleText( MP.Theme.Elide( self._title, "MP.UI.Body", maxw ),
		"MP.UI.Body", textX, 19, MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	draw.SimpleText(
		MP.Theme.Elide( self._duration .. "  ·  Ajoutée par " .. self._ownerName, "MP.UI.Small", maxw ),
		"MP.UI.Small", textX, 40, MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- les boutons d'action apparaissent au survol
	self.BtnList:SetAlpha( f * 255 )

end

function MEDIA_ITEM:PerformLayout()

	self:SetTall( self.Height )

	self.BtnList:InvalidateLayout( true )
	self.BtnList:AlignRight( 10 )
	self.BtnList:CenterVertical()

	self._textMaxW = self.BtnList:GetPos() - self.TextX - 10

end

derma.DefineControl( "MP.MediaItem", "", MEDIA_ITEM, "Panel" )

