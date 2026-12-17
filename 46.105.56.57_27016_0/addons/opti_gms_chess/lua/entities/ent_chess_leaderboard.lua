-- oink.industries
-- lua source: addons/opti_gms_chess/lua/entities/ent_chess_leaderboard.lua
AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_gmodentity"
ENT.PrintName   = "Classement Échecs / Dames"
ENT.Author      = "my_hat_stinks"
ENT.Information  = "Panneau mural affichant le classement Elo"
ENT.Category    = "Jeux de plateau"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.AdminSpawnable = true

ENT.Model = Model( "models/hunter/plates/plate2x2.mdl" )

function ENT:Initialize()
	if SERVER then
		self:SetModel( self.Model )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )

		local phys = self:GetPhysicsObject()
		if IsValid( phys ) then phys:Wake() end

		self.IsChessEntity = true -- reuse the no-gravgun / no-pocket / no-buy protections
	else
		self.NextRequest = 0
		self:SetRenderBounds( Vector(-90,-90,-90), Vector(90,90,90) ) -- so the wider 3D2D panel isn't culled at the edges
	end
end

-- Only admins can physgun it (so they can place it on a wall); players can't move it.
function ENT:PhysgunPickup( ply )
	return IsValid( ply ) and ply:IsAdmin()
end

if SERVER then return end

-- ---------------------------------------------------------------------------
--  Client: shared leaderboard cache + rendering
-- ---------------------------------------------------------------------------
surface.CreateFont( "ChessLB_Title", { font = "Tahoma", size = 58, weight = 800 } )
surface.CreateFont( "ChessLB_Head",  { font = "Tahoma", size = 40, weight = 700 } )
surface.CreateFont( "ChessLB_Rank",  { font = "Tahoma", size = 28, weight = 700 } )
surface.CreateFont( "ChessLB_Name",  { font = "Tahoma", size = 26, weight = 500 } )

-- ===========================================================================
--  RÉGLAGE DU PANNEAU  —  modifie UNIQUEMENT ces valeurs, puis recharge/redémarre
-- ---------------------------------------------------------------------------
--  Le panneau est rigidement collé à la plaque (il bouge/tourne avec elle).
--
--    Face   : sur quelle face de la plaque dessiner.
--             "up" | "down" | "forward" | "back" | "right" | "left"
--             -> change jusqu'à ce que le texte soit BIEN À PLAT sur la plaque.
--                (si le panneau est invisible, c'est la face opposée -> ex: "up" <-> "down")
--    Roll   : rotation du texte dans le plan, en degrés : 0 / 90 / 180 / 270
--             -> pour mettre le texte DROIT.
--    Pitch / Yaw : petits ajustements d'angle (rarement utiles).
--    Scale  : taille du panneau (0.18 par défaut).
--    Offset : distance devant la face, en unités (évite le z-fighting).
--    Distance : distance max (unités) à laquelle le panneau s'affiche (anti-lag).
-- ===========================================================================
local CONFIG = {
	Face     = "up",
	Roll     = 90,
	Pitch    = -90,
	Yaw      = 0,
	Scale    = 0.18,
	Offset   = 1,
	Distance = 500,  -- le panneau ne s'affiche qu'en-dessous de cette distance (unités) -> évite le lag à l'autre bout de la map
}
-- ===========================================================================

-- Local-space facing for each face (Forward = the plate axis we draw on)
local FACE_ANGLE = {
	up      = Angle(-90, 0,   0),
	down    = Angle( 90, 0,   0),
	forward = Angle(  0, 0,   0),
	back    = Angle(  0, 180, 0),
	right   = Angle(  0, 90,  0),
	left    = Angle(  0, -90, 0),
}
local FACE_NORMAL = {
	up      = Vector(0,0,1),  down = Vector(0,0,-1),
	forward = Vector(1,0,0),  back = Vector(-1,0,0),
	right   = Vector(0,1,0),  left = Vector(0,-1,0),
}

ChessBoardLB = ChessBoardLB or { Chess = {}, Draughts = {} }
net.Receive( "Chess BoardLeaderboard", function()
	local t = net.ReadTable() or {}
	ChessBoardLB.Chess    = t.Chess    or {}
	ChessBoardLB.Draughts = t.Draughts or {}
end)

local colBg     = Color( 18, 20, 26, 245 )
local colPanel  = Color( 255, 255, 255, 12 )
local colAccent = Color( 95, 175, 255 )
local colText   = Color( 236, 238, 243 )
local colSub    = Color( 150, 156, 168 )
local colGold   = Color( 240, 200, 90 )
local colSilver = Color( 200, 205, 215 )
local colBronze = Color( 205, 150, 95 )

local function rankColor( i )
	return (i == 1 and colGold) or (i == 2 and colSilver) or (i == 3 and colBronze) or colSub
end

-- Truncate a string with "…" so it fits within maxW pixels for the given font
local function fitText( str, font, maxW )
	str = tostring( str or "N/A" )
	surface.SetFont( font )
	if surface.GetTextSize( str ) <= maxW then return str end
	while #str > 1 and surface.GetTextSize( str.."…" ) > maxW do
		str = string.sub( str, 1, #str - 1 )
	end
	return str.."…"
end

-- Draws one column (title + up to 8 rows) inside the 3D2D canvas
local function drawColumn( rows, x, w, title )
	draw.SimpleText( title, "ChessLB_Head", x + w/2, -174, colAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	surface.SetDrawColor( colAccent.r, colAccent.g, colAccent.b, 120 )
	surface.DrawRect( x + 10, -150, w - 20, 2 )

	if (not rows) or #rows == 0 then
		draw.SimpleText( "Aucune donnée", "ChessLB_Name", x + w/2, 0, colSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		return
	end

	local nameX   = x + 52
	local eloRight = x + w - 14
	local y = -126
	for i = 1, math.min( #rows, 8 ) do
		local r = rows[i]
		if (i % 2) == 0 then
			draw.RoundedBox( 4, x + 6, y - 16, w - 12, 32, colPanel )
		end
		draw.SimpleText( i..".", "ChessLB_Rank", x + 14, y, rankColor( i ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		-- Reserve space for the score, then fit the name into whatever is left -> they never overlap
		local eloStr = tostring( math.floor( tonumber(r.elo) or 1400 ) )
		surface.SetFont( "ChessLB_Name" )
		local eloW = surface.GetTextSize( eloStr )
		draw.SimpleText( fitText( r.rpname, "ChessLB_Name", (eloRight - eloW - 14) - nameX ), "ChessLB_Name", nameX, y, colText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( eloStr, "ChessLB_Name", eloRight, y, colAccent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		y = y + 34
	end
end

function ENT:Draw()
	self:DrawModel()

	-- Distance cull: don't render the leaderboard (or ask the server for data) when far away.
	-- The plate itself still draws; only the costly 3D2D + net requests are skipped.
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if lp:GetPos():DistToSqr( self:GetPos() ) > (CONFIG.Distance * CONFIG.Distance) then return end

	-- Ask the server for fresh data while the panel is being rendered (server caches/throttles)
	if (self.NextRequest or 0) < CurTime() then
		self.NextRequest = CurTime() + 10
		net.Start( "Chess RequestBoardLeaderboard" )
		net.SendToServer()
	end

	-- Rigidly bolt the panel to the plate's local frame, so it stays stuck no matter how the plate is moved.
	local localAng = FACE_ANGLE[CONFIG.Face] or FACE_ANGLE.up
	localAng = Angle( localAng.p, localAng.y, localAng.r ) -- copy (don't mutate the shared table)
	localAng:RotateAroundAxis( localAng:Forward(), CONFIG.Roll  ) -- text rotation in-plane
	localAng:RotateAroundAxis( localAng:Right(),   CONFIG.Pitch )
	localAng:RotateAroundAxis( localAng:Up(),      CONFIG.Yaw   )

	local nLocal = FACE_NORMAL[CONFIG.Face] or FACE_NORMAL.up
	local ang    = self:LocalToWorldAngles( localAng )
	local pos    = self:LocalToWorld( nLocal * CONFIG.Offset )

	local scale = math.max( 0.01, CONFIG.Scale )

	cam.Start3D2D( pos, ang, scale )
		draw.RoundedBox( 18, -350, -245, 700, 490, colBg )
		draw.SimpleText( "CLASSEMENT ELO", "ChessLB_Title", 0, -212, colText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		-- Always show both rankings (the Dames column shows "Aucune donnée" until someone plays draughts)
		drawColumn( ChessBoardLB.Chess,    -345, 340, "Échecs" )
		drawColumn( ChessBoardLB.Draughts,    5, 340, "Dames" )
		surface.SetDrawColor( 255, 255, 255, 18 )
		surface.DrawRect( -1, -150, 2, 380 )
	cam.End3D2D()
end

