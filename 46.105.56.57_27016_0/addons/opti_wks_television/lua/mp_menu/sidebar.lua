-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/sidebar.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Menu contextuel (hold C)

	Assemble les deux panneaux du menu :
	- deck de lecture en haut, centré
	- file d'attente / historique à droite
------------------------------------------------------------------------------]]

include "theme.lua"
include "icons.lua"
include "common.lua"
include "horizontal_list.lua"
include "sidebar_tabs.lua"
include "volume_control.lua"
include "playback.lua"
include "queue.lua"
include "voteskip.lua"
include "history.lua"


--[[--------------------------------------------
	Présenteur du menu
----------------------------------------------]]

local SidebarPresenter = {
	hooks = {}
}

AccessorFunc( SidebarPresenter, "m_Media", "Media" )

function SidebarPresenter:RegisterHook( hookname, callback )

	table.insert( self.hooks, hookname )

	hook.Add( hookname, "MP.SidebarPresenter", function(...)
		if MediaPlayer.DEBUG then
			print("MP.EVENTS.UI", hookname)
			PrintTable({...})
		end

		return callback(...)
	end )

end

function SidebarPresenter:SetupEvents()

	local mp = self:GetMedia()

	self:RegisterHook( MP.EVENTS.UI.OPEN_REQUEST_MENU, function()
		self:HideSidebar()
		MediaPlayer.OpenRequestMenu( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.FAVORITE_MEDIA, function( media )
		-- TODO
	end )

	self:RegisterHook( MP.EVENTS.UI.REMOVE_MEDIA, function( media )
		if not media then return end
		MediaPlayer.RequestRemove( mp, media:UniqueID() )
	end )

	self:RegisterHook( MP.EVENTS.UI.PLAY_MEDIA, function( media )
		if not media then return end
		MediaPlayer.RequestPlay( mp, media:UniqueID() )
	end )

	self:RegisterHook( MP.EVENTS.UI.SKIP_MEDIA, function()
		MediaPlayer.Skip( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.VOTESKIP, function()
		MediaPlayer.RequestVoteskip( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_LOCK, function()
		MediaPlayer.RequestLock( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_PAUSE, function()
		MediaPlayer.Pause( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_REPEAT, function()
		MediaPlayer.RequestRepeat( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.TOGGLE_SHUFFLE, function()
		MediaPlayer.RequestShuffle( mp )
	end )

	self:RegisterHook( MP.EVENTS.UI.SEEK, function( seekTime )
		MediaPlayer.Seek( mp, seekTime )
	end )

	self:RegisterHook( MP.EVENTS.UI.PRIVILEGED_PLAYER, function()
		local ply = LocalPlayer()
		return mp:IsPlayerPrivileged(ply)
	end )

end

function SidebarPresenter:ClearEvents()

	for _, hookname in ipairs(self.hooks) do
		hook.Remove( hookname, "MP.SidebarPresenter" )
	end

end

function SidebarPresenter:ShowSidebar( mp )

	self:SetMedia( mp )

	if self.Menu then
		self:HideSidebar()
	end

	self:SetupEvents()

	-- Peut être utilisé pour étendre les fonctionnalités du menu
	hook.Run( MP.EVENTS.UI.SETUP_SIDEBAR, self, mp )

	local scrw, scrh = ScrW(), ScrH()

	--
	-- Conteneur unique, plein écran et transparent.
	--
	-- IMPORTANT : pendant le menu contextuel de GMod, seul le dernier popup
	-- ayant pris le focus reçoit les clics. On regroupe donc le deck et le
	-- panneau de droite dans UN seul popup ; leurs clics passent tous par lui.
	--
	local screen = vgui.Create( "EditablePanel" )
	screen:SetName( "MediaPlayerMenu" )
	screen:SetSize( scrw, scrh )
	screen:SetPos( 0, 0 )
	screen:MakePopup()
	screen:SetMouseInputEnabled( true )
	-- NB: ne PAS désactiver la saisie clavier ici : cela casse la réception
	-- des clics des popups pendant le menu contextuel (idem code d'origine).

	screen.Paint = function() end

	--
	-- Réémission des clics "dans le vide" vers l'écran de la TV.
	--
	-- Le popup plein écran intercepte tous les clics, ce qui empêche le hook
	-- GUIMouseReleased (mediaplayer/cl_screen.lua) de réagir — on ne pouvait
	-- donc plus cliquer l'écran pour passer la pub. Les clics qui touchent un
	-- panneau du menu sont consommés par celui-ci ; ceux qui tombent dans le
	-- vide arrivent ici, et on les transfère à la TV visée par le curseur
	-- (même chemin que le clic d'origine : DispatchScreenTrace -> OnMousePressed).
	--
	local function forwardScreenInput( handler )
		local mx, my = gui.MousePos()
		local aim = gui.ScreenToVector( mx, my )
		MediaPlayer.DispatchScreenTrace( handler, aim )
	end

	screen.OnMousePressed = function() end -- capture, pour recevoir le release
	screen.OnMouseReleased = function( pnl, mcode )
		if mcode == MOUSE_LEFT then
			forwardScreenInput( function( mp, x, y )
				mp:OnMousePressed( x, y )
			end )
		end
	end

	screen.OnMouseWheeled = function( pnl, delta )
		forwardScreenInput( function( mp )
			mp:OnMouseWheeled( delta )
		end )
		return true
	end

	--
	-- Deck de lecture : en haut, centré
	--
	local deck = vgui.Create( "MP.Playback", screen )

	local deckW = math.Clamp( math.floor( scrw * 0.40 ), 520, 680 )
	local deckX = math.floor( ( scrw - deckW ) / 2 )
	local deckY = 28

	deck:SetSize( deckW, deck.Height )
	deck:SetPos( deckX, -deck.Height - 8 )

	deck:SetAlpha( 0 )
	deck:AlphaTo( 255, 0.2, 0 )
	deck:MoveTo( deckX, deckY, 0.28, 0, 0.6 )

	--
	-- File d'attente / historique : à droite
	--
	local board = vgui.Create( "MP.QueueBoard", screen )

	local boardW = 400
	local boardH = math.Clamp( math.floor( scrh * 0.64 ), 420, 720 )
	local boardX = scrw - boardW - 28
	local boardY = math.max(
		math.floor( ( scrh - boardH ) / 2 ),
		deckY + deck.Height + 16
	)

	board:SetSize( boardW, boardH )
	board:SetPos( scrw + 8, boardY )

	board:SetAlpha( 0 )
	board:AlphaTo( 255, 0.2, 0 )
	board:MoveTo( boardX, boardY, 0.28, 0, 0.6 )

	--
	-- Bouton "Passer la vidéo" (voteskip) : en bas, centré
	--
	local voteskip = vgui.Create( "MP.VoteskipBar", screen )

	local vsW, vsH = voteskip.Width, voteskip.Height
	local vsX = math.floor( ( scrw - vsW ) / 2 )
	local vsY = scrh - vsH - 90 -- au-dessus de la barre d'inventaire du bas

	voteskip:SetSize( vsW, vsH )
	voteskip:SetPos( vsX, scrh + 8 )

	voteskip:SetAlpha( 0 )
	voteskip:AlphaTo( 255, 0.2, 0.05 )
	voteskip:MoveTo( vsX, vsY, 0.28, 0.05, 0.6 )

	-- Notifie les panneaux du media player actif
	hook.Run( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, mp )

	self.Menu = screen

end

function SidebarPresenter:HideSidebar()

	if not self.Menu then return end

	self:ClearEvents()

	if ValidPanel( self.Menu ) then
		self.Menu:Remove() -- retire aussi le deck et le panneau (enfants)
	end

	self.Menu = nil

end


--[[--------------------------------------------
	Helpers de la librairie MediaPlayer
----------------------------------------------]]

function MediaPlayer.ShowSidebar( mp )

	--
	-- Cherche un media player valide pour le menu
	--

	-- D'abord, celui que le joueur regarde
	if not mp then
		local ent = LocalPlayer():GetEyeTrace().Entity
		if IsValid(ent) then
			mp = MediaPlayer.GetByObject( ent )
		end
	end

	-- Sinon, le gamemode le fournit peut-être autrement (système de zones, etc.)
	if not mp then
		mp = hook.Run( "GetMediaPlayer" )
	end

	-- Toujours rien : on abandonne
	if not IsValid(mp) then return end

	SidebarPresenter:ShowSidebar( mp )

end

function MediaPlayer.HideSidebar()

	SidebarPresenter:HideSidebar()

end

hook.Add( "OnContextMenuOpen", "MP.ShowSidebar", function()
	MediaPlayer.ShowSidebar()
end )
hook.Add( "OnContextMenuClose", "MP.HideSidebar", function()
	MediaPlayer.HideSidebar()
end )

