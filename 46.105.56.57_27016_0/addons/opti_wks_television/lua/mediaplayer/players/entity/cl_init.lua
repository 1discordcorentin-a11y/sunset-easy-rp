-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/players/entity/cl_init.lua
include "shared.lua"

DEFINE_BASECLASS( "mp_base" )

local pcall = pcall
local print = print
local Angle = Angle
local IsValid = IsValid
local ValidPanel = ValidPanel
local Vector = Vector
local cam = cam
local Start3D = cam.Start3D
local Start3D2D = cam.Start3D2D
local End3D2D = cam.End3D2D
local draw = draw
local math = math
local string = string
local surface = surface

local FullscreenCvar = MediaPlayer.Cvars.Fullscreen
local RenderDistCvar = MediaPlayer.Cvars.RenderDistance
local EyePos = EyePos

MEDIAPLAYER.Enable3DAudio = true

function MEDIAPLAYER:NetReadUpdate()
	local entIndex = net.ReadUInt(16)
	local ent = Entity(entIndex)
	local mpEnt = self.Entity

	if MediaPlayer.DEBUG then
		print("MEDIAPLAYER.NetReadUpdate[entity]: ", ent, entIndex)
	end

	if ent ~= mpEnt then
		if IsValid(ent) and ent ~= NULL then
			ent:InstallMediaPlayer( self )
		else
			-- Wait until the entity becomes valid
			self._EntIndex = entIndex
		end
	end
end

local RenderScale = 0.1
local InfoScale = 1/17

function MEDIAPLAYER:GetOrientation()
	local ent = self.Entity

	if ent then
		return ent:GetMediaPlayerPosition()
	end

	return nil
end

---
-- Draws the idlescreen; this is drawn when there is no media playing.
--
local IdleBg, IdleTxt = Color( 12, 14, 26 ), Color( 255, 255, 255, 170 )

function MEDIAPLAYER:DrawIdlescreen( w, h )
	-- Client 32 bits : écran de veille dessiné en Lua. La version HTML garde
	-- un navigateur Chromium en vie toute la session (mémoire -> crash).
	if SunsetUI and SunsetUI.UseLua() then
		surface.SetDrawColor( IdleBg )
		surface.DrawRect( 0, 0, w, h )
		draw.SimpleText( "Aucune vidéo en cours", "MediaTitle", w / 2, h / 2, IdleTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		return
	end

	local browser = MediaPlayer.GetIdlescreen()

	if ValidPanel(browser) then
		self:DrawHTML( browser, w, h )
	end
end

-- Écran affiché en 32 bits quand une vidéo passe sur la TV
local No32Txt2 = Color( 255, 194, 75 )
function MEDIAPLAYER:DrawNo32( w, h )
	surface.SetDrawColor( IdleBg )
	surface.DrawRect( 0, 0, w, h )
	draw.SimpleText( "Vidéo indisponible en 32 bits", "MediaTitle", w / 2, h / 2, IdleTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
	draw.SimpleText( "Lance Garry's Mod en 64 bits pour regarder", "MediaTitle", w / 2, h / 2, No32Txt2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
end

local BaseInfoHeight = 60

function MEDIAPLAYER:Draw( bDrawingDepth, bDrawingSkybox )

	local ent = self.Entity

	if --bDrawingSkybox or
			FullscreenCvar:GetBool() or -- Don't draw if we're drawing fullscreen
			not IsValid(ent) or
			(ent.IsDormant and ent:IsDormant()) then
		return
	end

	-- Optimisation : ne pas dessiner l'écran au-delà de la distance configurée
	local maxDist = RenderDistCvar:GetFloat()
	if maxDist > 0 and ent:GetPos():DistToSqr( EyePos() ) > maxDist * maxDist then
		return
	end

	local media = self:GetMedia()
	local w, h, pos, ang = self:GetOrientation()

	-- Render scale
	local rw, rh = w / RenderScale, h / RenderScale

	-- Client 32 bits (SunsetUI) : pas de lecture video (navigateur = crash
	-- memoire), message a la place de l'image
	if IsValid(media) and SunsetUI and SunsetUI.UseLua() then
		Start3D2D( pos, ang, RenderScale )
			self:DrawNo32( rw, rh )
		End3D2D()
		return
	end

	if IsValid(media) then

		-- Custom media draw function
		if media.Draw then
			Start3D2D( pos, ang, RenderScale )
				media:Draw( rw, rh )
			End3D2D()
		end
		-- TODO: else draw 'not yet implemented' screen?

		-- scale based off of height
		local scale = InfoScale * ( h / BaseInfoHeight )

		-- Media info
		Start3D2D( pos, ang, scale )
			local iw, ih = w / scale, h / scale
			self:DrawMediaInfo( media, iw, ih )
		End3D2D()

	else

		Start3D2D( pos, ang, RenderScale )
			self:DrawIdlescreen( rw, rh )
		End3D2D()

	end

end

function MEDIAPLAYER:SetMedia( media )
	if media then
		-- Set entity on media for 3D audio support and setting proper
		-- browser resolution
		media.Entity = self:GetEntity()
	end

	BaseClass.SetMedia( self, media )
end

---
-- Mouse click intersected with 3D2D screen.
--
function MEDIAPLAYER:OnMousePressed( x, y )
	local media = self:GetMedia()
	if media and media:IsMouseInputEnabled() then
		media:OnMousePressed( x, y )
	end
end

function MEDIAPLAYER:OnMouseWheeled( scrollDelta )
	local media = self:GetMedia()
	if media and media:IsMouseInputEnabled() then
		media:OnMouseWheeled( scrollDelta )
	end
end

