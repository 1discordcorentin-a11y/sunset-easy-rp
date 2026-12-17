-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/volume_control.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Contrôle de volume

	Cluster compact (icône mute + slider) intégré au deck de lecture.
------------------------------------------------------------------------------]]

local ceil = math.ceil
local clamp = math.Clamp

local PANEL = {}

PANEL.ButtonSpacing = 10

function PANEL:Init()

	self:SetPaintBackground( false )

	self.VolumeButton = vgui.Create( "MP.VolumeButton", self )
	self.VolumeSlider = vgui.Create( "MP.VolumeSlider", self )

	self:OnVolumeChanged( MediaPlayer.Volume() )

	hook.Add( MP.EVENTS.VOLUME_CHANGED, self, self.OnVolumeChanged )

end

function PANEL:OnVolumeChanged( volume )

	self.VolumeSlider:SetSlideX( volume )

	self:InvalidateChildren()

end

function PANEL:PerformLayout( w, h )

	self.VolumeButton:CenterVertical()
	self.VolumeButton:AlignLeft( 0 )

	local sx = self.VolumeButton:GetWide() + self.ButtonSpacing

	self.VolumeSlider:SetSize( w - sx, h )
	self.VolumeSlider:SetPos( sx, 0 )

end

function PANEL:OnRemove()

	hook.Remove( MP.EVENTS.VOLUME_CHANGED, self )

end

derma.DefineControl( "MP.VolumeControl", "", PANEL, "DPanel" )


--[[--------------------------------------------
	Bouton mute
----------------------------------------------]]

local VOLUME_BUTTON = {}

function VOLUME_BUTTON:Init()

	self.BaseClass.Init( self )

	self:SetIcon( "mp-volume" )
	self:SetSize( 18, 17 )
	self:SetTooltip( "Couper le son" )

end

function VOLUME_BUTTON:Think()

	self.BaseClass.Think( self )

	local muted = ( MediaPlayer.Volume() or 0 ) <= 0

	if muted ~= self._muted then
		self._muted = muted
		self:SetIcon( muted and "mp-volume-mute" or "mp-volume" )
		self:SetTooltip( muted and "Rétablir le son" or "Couper le son" )
	end

end

function VOLUME_BUTTON:DoClick()

	MediaPlayer.ToggleMute()

end

derma.DefineControl( "MP.VolumeButton", "", VOLUME_BUTTON, "MP.SidebarButton" )


--[[--------------------------------------------
	Slider de volume
----------------------------------------------]]

local VOLUME_SLIDER = {}

VOLUME_SLIDER.BarHeight = 4
VOLUME_SLIDER.KnobSize = 10

VOLUME_SLIDER.ScrollIncrement = 0.1 -- sur 1

function VOLUME_SLIDER:Init()

	self.BaseClass.Init( self )

	local slider = self

	self.Knob:SetSize( self.KnobSize, self.KnobSize )
	self.Knob.Paint = function( knob, w, h )
		local visible = slider:IsEditing() or slider:IsHovered()
			or knob:IsHovered() or knob.Depressed
		local f = MP.Theme.HoverFrac( knob, visible, 14 )

		if f <= 0.01 then return end

		draw.RoundedBox( ceil( w / 2 ), 0, 0, w, h, Color( 255, 255, 255, 255 * f ) )
	end

	self:SetCursor( "hand" )

	-- Supprime un enfant caché hérité du DSlider
	for _, child in pairs( self:GetChildren() ) do
		if child ~= self.Knob then
			child:Remove()
		end
	end

end

function VOLUME_SLIDER:Paint( w, h )

	local bh = self.BarHeight
	local y = ceil( h / 2 - bh / 2 )
	local progress = clamp( self.m_fSlideX or 0, 0, 1 )

	draw.RoundedBox( bh / 2, 0, y, w, bh, MP.Theme.Track )

	local pw = ceil( w * progress )
	if pw > 0 then
		draw.RoundedBox( bh / 2, 0, y, math.max( pw, bh ), bh, color_white )
	end

end

function VOLUME_SLIDER:SetSlideX( value )

	if self._lockVolume then return end

	value = clamp( value, 0, 1 )

	self.m_fSlideX = value
	self:InvalidateLayout()

	self._lockVolume = true
	MediaPlayer.Volume( value )
	self._lockVolume = nil

end

function VOLUME_SLIDER:OnMouseWheeled( delta )

	local change = self.ScrollIncrement * delta
	local value = clamp( ( self.m_fSlideX or 0 ) + change, 0, 1 )

	self:SetSlideX( value )

	return true

end

derma.DefineControl( "MP.VolumeSlider", "", VOLUME_SLIDER, "DSlider" )


--[[--------------------------------------------
	Boutons à bascule (compatibilité / extensions)
----------------------------------------------]]

local REPEAT_BTN = {}

function REPEAT_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-repeat" )
	self:SetTooltip( "Répéter" )
end

function REPEAT_BTN:DoClick()
	self.BaseClass.DoClick( self )
	hook.Run( MP.EVENTS.UI.TOGGLE_REPEAT )
end

derma.DefineControl( "MP.RepeatButton", "", REPEAT_BTN, "MP.SidebarToggleButton" )


local SHUFFLE_BTN = {}

function SHUFFLE_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-shuffle" )
	self:SetTooltip( "Aléatoire" )
end

function SHUFFLE_BTN:DoClick()
	self.BaseClass.DoClick( self )
	hook.Run( MP.EVENTS.UI.TOGGLE_SHUFFLE )
end

derma.DefineControl( "MP.ShuffleButton", "", SHUFFLE_BTN, "MP.SidebarToggleButton" )


local LOCK_BTN = {}

function LOCK_BTN:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-lock-open" )
	self:SetTooltip( "Verrouiller la file" )
end

function LOCK_BTN:DoClick()
	self.BaseClass.DoClick( self )

	hook.Run( MP.EVENTS.UI.TOGGLE_LOCK )
	self:UpdateIcon()
end

function LOCK_BTN:SetEnabled( bEnabled )
	self.BaseClass.SetEnabled( self, bEnabled )
	self:UpdateIcon()
end

function LOCK_BTN:UpdateIcon()
	local icon = self:GetEnabled() and "mp-lock" or "mp-lock-open"
	self:SetIcon( icon )
end

derma.DefineControl( "MP.LockButton", "", LOCK_BTN, "MP.SidebarToggleButton" )

