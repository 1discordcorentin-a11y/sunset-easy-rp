-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/sidebar_tabs.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Onglets segmentés

	Contrôle à pilule animée utilisé dans le panneau de droite
	(File d'attente / Historique pour le staff).
------------------------------------------------------------------------------]]

local PANEL = {}

PANEL.Height = 36

function PANEL:Init()

	self.Tabs = {}
	self.ActiveIdx = 1

	self:SetTall( self.Height )

end

---
-- Ajoute un onglet : libellé + panneau de contenu (visibilité gérée ici).
--
function PANEL:AddTab( label, contentPanel )

	local idx = #self.Tabs + 1
	local tabs = self

	local btn = vgui.Create( "DButton", self )
	btn:SetText( "" )
	btn:SetCursor( "hand" )

	btn.DoClick = function()
		tabs:SetActive( idx )
	end

	btn.Paint = function( pnl, w, h )
		local active = ( tabs.ActiveIdx == idx )
		local col

		if active then
			col = color_white
		elseif pnl:IsHovered() then
			col = MP.Theme.Text
		else
			col = MP.Theme.SubText
		end

		draw.SimpleText( label, "MP.UI.Label", w / 2, h / 2, col,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	self.Tabs[ idx ] = { label = label, panel = contentPanel, btn = btn }

	contentPanel:SetVisible( idx == self.ActiveIdx )

	self:InvalidateLayout()

	return idx

end

function PANEL:SetActive( idx )

	if not self.Tabs[ idx ] then return end

	self.ActiveIdx = idx

	for i, tab in ipairs( self.Tabs ) do
		tab.panel:SetVisible( i == idx )
	end

	-- recalcule le dock du conteneur de contenu
	local parent = self.Tabs[ idx ].panel:GetParent()
	if ValidPanel( parent ) then
		parent:InvalidateLayout()
	end

end

function PANEL:PerformLayout()

	local n = #self.Tabs
	if n == 0 then return end

	local w = self:GetWide()
	local h = self:GetTall()
	local bw = ( w - 6 ) / n

	for i, tab in ipairs( self.Tabs ) do
		tab.btn:SetPos( 3 + ( i - 1 ) * bw, 3 )
		tab.btn:SetSize( bw, h - 6 )
	end

end

function PANEL:Paint( w, h )

	draw.RoundedBox( 8, 0, 0, w, h, MP.Theme.Surface )

	local active = self.Tabs[ self.ActiveIdx ]
	if not active then return end

	-- pilule animée sous l'onglet actif
	local bx = active.btn:GetX()
	local bw = active.btn:GetWide()

	if not self._pillX then
		self._pillX, self._pillW = bx, bw
	else
		local fr = math.Clamp( FrameTime() * 14, 0, 1 )
		self._pillX = self._pillX + ( bx - self._pillX ) * fr
		self._pillW = self._pillW + ( bw - self._pillW ) * fr
	end

	draw.RoundedBox( 6, self._pillX, 3, self._pillW, h - 6, MP.Theme.Accent )

end

derma.DefineControl( "MP.SegmentTabs", "", PANEL, "Panel" )

