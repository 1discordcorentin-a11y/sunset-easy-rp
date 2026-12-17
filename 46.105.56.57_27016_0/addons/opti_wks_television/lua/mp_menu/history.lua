-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/history.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Vue Historique (client, staff uniquement)

	Affiche qui a ajouté / passé / supprimé quelle vidéo. Les données sont
	demandées au serveur (MEDIAPLAYER.HistoryRequest) et renvoyées via
	MEDIAPLAYER.HistoryData.
------------------------------------------------------------------------------]]

local historyRows = {}     -- dernières lignes reçues
local openPanels  = {}     -- panneaux à rafraîchir quand de nouvelles données arrivent

---
-- Demande l'historique au serveur.
--
function MediaPlayer.RequestHistory()
	net.Start( "MEDIAPLAYER.HistoryRequest" )
	net.SendToServer()
end

net.Receive( "MEDIAPLAYER.HistoryData", function()
	local rows = {}
	local count = net.ReadUInt( 8 )

	for i = 1, count do
		rows[i] = {
			action    = net.ReadString(),
			actorName = net.ReadString(),
			actorRank = net.ReadString(),
			title     = net.ReadString(),
			ownerName = net.ReadString(),
			time      = net.ReadUInt( 32 ),
		}
	end

	historyRows = rows

	for pnl in pairs( openPanels ) do
		if ValidPanel( pnl ) then
			pnl:SetRows( rows )
		else
			openPanels[pnl] = nil
		end
	end
end )


local ActionInfo = {
	REQUEST = { label = "AJOUT",  color = MP.Theme.Success },
	SKIP    = { label = "PASSÉE", color = MP.Theme.Warning },
	REMOVE  = { label = "SUPPR.", color = MP.Theme.Danger },
}

local function fmtTime( t )
	if not t or t == 0 then return "" end
	return os.date( "%d/%m %H:%M", t )
end


--[[--------------------------------------------
	Une ligne d'historique
----------------------------------------------]]

local ROW = {}

ROW.Height = 52

function ROW:Init()
	self:SetTall( self.Height )
end

function ROW:SetData( data )
	self.Data = data
end

function ROW:Paint( w, h )

	local d = self.Data
	if not d then return end

	local f = MP.Theme.HoverFrac( self, self:IsHovered() )

	draw.RoundedBox( MP.Theme.CardRadius, 0, 0, w, h,
		MP.Theme.Mix( MP.Theme.Card, MP.Theme.CardHover, f ) )

	local info = ActionInfo[ d.action ] or { label = d.action, color = MP.Theme.SubText }

	-- badge d'action
	surface.SetFont( "MP.UI.Tiny" )
	local tw = surface.GetTextSize( info.label )
	local tagW = tw + 14

	draw.RoundedBox( 4, 10, 9, tagW, 17,
		Color( info.color.r, info.color.g, info.color.b, 38 ) )
	draw.SimpleText( info.label, "MP.UI.Tiny", 10 + tagW / 2, 17, info.color,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	local textX = 10 + tagW + 8

	-- heure (à droite)
	draw.SimpleText( fmtTime( d.time ), "MP.UI.Small", w - 10, 17,
		MP.Theme.Faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

	-- titre de la vidéo
	draw.SimpleText( MP.Theme.Elide( d.title, "MP.UI.Body", w - textX - 80 ),
		"MP.UI.Body", textX, 17, MP.Theme.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	-- sous-ligne : auteur de l'action (+ propriétaire si modération)
	local sub

	if d.action == "REQUEST" then
		sub = string.format( "%s (%s)", d.actorName, d.actorRank )
	else
		sub = string.format( "%s (%s)  —  vidéo de %s", d.actorName, d.actorRank, d.ownerName )
	end

	draw.SimpleText( MP.Theme.Elide( sub, "MP.UI.Small", w - 20 ),
		"MP.UI.Small", 10, 38, MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

end

derma.DefineControl( "MP.HistoryRow", "", ROW, "Panel" )


--[[--------------------------------------------
	Vue de l'onglet Historique
----------------------------------------------]]

local PANEL = {}

function PANEL:Init()

	self.Toolbar = vgui.Create( "Panel", self )
	self.Toolbar:Dock( TOP )
	self.Toolbar:SetTall( 36 )
	self.Toolbar.Paint = function( pnl, w, h )
		draw.SimpleText( "Dernières actions", "MP.UI.Label", 2, ( h - 8 ) / 2,
			MP.Theme.SubText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	self.RefreshBtn = vgui.Create( "DButton", self.Toolbar )
	self.RefreshBtn:Dock( RIGHT )
	self.RefreshBtn:DockMargin( 0, 2, 0, 8 )
	self.RefreshBtn:SetWide( 96 )
	self.RefreshBtn:SetText( "" )
	self.RefreshBtn:SetCursor( "hand" )
	self.RefreshBtn.DoClick = function()
		MediaPlayer.RequestHistory()
	end
	self.RefreshBtn.Paint = function( pnl, w, h )
		local f = MP.Theme.HoverFrac( pnl, pnl:IsHovered() )
		draw.RoundedBox( 6, 0, 0, w, h,
			MP.Theme.Mix( MP.Theme.Accent, MP.Theme.AccentHover, f ) )
		draw.SimpleText( "ACTUALISER", "MP.UI.Tiny", w / 2, h / 2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	self.Scroll = vgui.Create( "DScrollPanel", self )
	self.Scroll:Dock( FILL )

	MP.Theme.StyleScrollBar( self.Scroll:GetVBar() )

	openPanels[self] = true

	-- Affiche ce qu'on a déjà, puis demande une mise à jour
	self:SetRows( historyRows )
	MediaPlayer.RequestHistory()

end

function PANEL:SetRows( rows )

	if not ValidPanel( self.Scroll ) then return end

	self.Scroll:Clear()

	if not rows or #rows == 0 then
		local empty = self.Scroll:Add( "DLabel" )
		empty:Dock( TOP )
		empty:DockMargin( 4, 12, 0, 0 )
		empty:SetFont( "MP.UI.Small" )
		empty:SetTextColor( MP.Theme.Faint )
		empty:SetText( "Aucun évènement pour le moment." )
		return
	end

	for i, data in ipairs( rows ) do
		local row = self.Scroll:Add( "MP.HistoryRow" )
		row:Dock( TOP )
		row:DockMargin( 0, 0, 6, 6 )
		row:SetData( data )
	end

end

function PANEL:OnRemove()
	openPanels[self] = nil
end

derma.DefineControl( "MP.HistoryView", "", PANEL, "Panel" )

