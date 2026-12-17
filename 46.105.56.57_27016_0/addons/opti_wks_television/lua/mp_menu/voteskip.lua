-- oink.industries
-- lua source: addons/opti_wks_television/lua/mp_menu/voteskip.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Bouton "Passer la vidéo" (voteskip)

	Bouton orange affiché en bas de l'écran pendant que le menu est ouvert.
	- Staff / privilégié : "Skip la vidéo" (passe directement).
	- Spectateur / VIP : "Passer la vidéo" + nombre de votes (X / Y nécessaires).

	Le nombre de votes requis dépend du nombre de spectateurs (côté serveur),
	il est envoyé au client. Ce panneau ne fait qu'afficher l'état et émettre
	la demande au clic.
------------------------------------------------------------------------------]]

local PANEL = {}

PANEL.Width = 264
PANEL.Height = 54

function PANEL:Init()

	-- "privilégié" = staff ou propriétaire de la TV : skip direct
	self._privileged = hook.Run( MP.EVENTS.UI.PRIVILEGED_PLAYER ) or false

	self.votes = 0
	self.required = 0
	self.voted = false
	self.active = false
	self.owner = false

	self.NextPoll = 0

	self:SetMouseInputEnabled( true )

	hook.Add( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self, self.OnMediaPlayerChanged )

end

function PANEL:OnMediaPlayerChanged( mp )
	self.MediaPlayerId = mp:GetId()
	self:Poll()
end

---
-- Relit l'état courant depuis l'objet media player (mis à jour par le réseau).
--
function PANEL:Poll()

	local mp = self.MediaPlayerId and MediaPlayer.GetById( self.MediaPlayerId )

	if not ( mp and IsValid(mp) ) then
		self.active = false
		self:SetCursor( "arrow" )
		return
	end

	-- Actif tant qu'une vidéo est en cours (en lecture ou en pause)
	self.active = mp:GetPlayerState() >= MP_STATE_PLAYING

	-- Le joueur est-il l'auteur de la vidéo en cours ? (skip direct)
	local media = mp:GetMedia()
	self.owner = ( media and media:IsOwner( LocalPlayer() ) ) or false

	local st = mp:GetVoteskipState()
	self.votes = st.votes or 0
	self.required = st.required or 0
	self.voted = st.voted or false

	self:SetCursor( self.active and "hand" or "arrow" )

end

function PANEL:Think()
	local rt = RealTime()
	if rt < self.NextPoll then return end
	self.NextPoll = rt + 0.15

	self:Poll()
end

function PANEL:OnMousePressed( code )
	if not self.active then return end
	if code ~= MOUSE_LEFT then return end

	hook.Run( MP.EVENTS.UI.VOTESKIP )

	-- Retour visuel immédiat pour un vote. Le staff et l'auteur de la vidéo
	-- passent directement (pas de bascule de vote).
	if not self._privileged and not self.owner then
		self.voted = not self.voted
	end

	self.NextPoll = RealTime() + 0.05
end

function PANEL:Paint( w, h )

	if not self.active then return end

	local f = MP.Theme.HoverFrac( self, self:IsHovered() )

	-- Staff ou auteur de la vidéo : passage direct (pas de vote)
	local direct = self._privileged or self.owner

	-- Orange (teinte plus profonde quand le joueur a déjà voté)
	local base = ( self.voted and not direct )
		and Color( 196, 104, 18 )
		or  Color( 240, 138, 28 )
	local hover = Color( 255, 162, 54 )

	draw.RoundedBox( 12, 0, 0, w, h, MP.Theme.Mix( base, hover, f ) )

	if direct then

		-- Staff → "Skip la vidéo" ; auteur de la vidéo → "Passer ma vidéo"
		local label = self._privileged and "Skip la vidéo" or "Passer ma vidéo"

		draw.SimpleText( label, "MP.UI.Title", w / 2, h / 2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	else

		local label = self.voted and "Annuler mon vote" or "Passer la vidéo"

		draw.SimpleText( label, "MP.UI.Body", w / 2, h / 2 - 10, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		local sub = string.format( "%d / %d votes nécessaires", self.votes, self.required )

		draw.SimpleText( sub, "MP.UI.Small", w / 2, h / 2 + 11,
			Color( 255, 255, 255, 225 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

end

function PANEL:OnRemove()
	hook.Remove( MP.EVENTS.UI.MEDIA_PLAYER_CHANGED, self )
end

derma.DefineControl( "MP.VoteskipBar", "", PANEL, "Panel" )

