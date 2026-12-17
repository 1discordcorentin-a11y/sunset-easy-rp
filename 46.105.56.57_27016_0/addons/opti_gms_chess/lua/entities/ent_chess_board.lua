-- oink.industries
-- lua source: addons/opti_gms_chess/lua/entities/ent_chess_board.lua

if SERVER then
	AddCSLuaFile()
	
	--From client
	util.AddNetworkString( "Chess ClientRequestMove" )
	util.AddNetworkString( "Chess ClientWager" )
	util.AddNetworkString( "Chess ClientCallDraw" )
	
	util.AddNetworkString( "Chess ClientResign" )
	util.AddNetworkString( "Chess RequestSeat" )
	util.AddNetworkString( "Chess RequestSync" ) -- Client asks for the current board state (used with PVS-filtered updates)
	util.AddNetworkString( "Chess RequestAI" ) -- Client asks to start a game against the AI
	
	--2-way
	util.AddNetworkString( "Chess DrawOffer" )
	util.AddNetworkString( "Chess PromotionSelection" )
	util.AddNetworkString( "Chess Update" )
	--From server
	util.AddNetworkString( "Chess GameOver" )
end

ENT.Type = "anim"
ENT.Model = Model("models/weapons/w_slam.mdl")

-- This is a quick swap to alternate settings so you don't need to configure it yourself
-- Set to `true` if your users aren't expected to have CS:S mounted
local UseHL2Model = false

ENT.Models = {
	["board"] = Model("models/props_phx/games/chess/board.mdl"),
	["table"] = (UseHL2Model and Model( "models/props_c17/furnituretable001a.mdl" ) or Model("models/props/de_tides/restaurant_table.mdl")),
	["hl2table"] = Model( "models/props_c17/furnituretable001a.mdl" ),
	
	["BlackPawn"] = Model("models/props_phx/games/chess/black_pawn.mdl"),      ["WhitePawn"] = Model("models/props_phx/games/chess/white_pawn.mdl"),
	["BlackRook"] = Model("models/props_phx/games/chess/black_rook.mdl"),      ["WhiteRook"] = Model("models/props_phx/games/chess/white_rook.mdl"),
	["BlackKnight"] = Model("models/props_phx/games/chess/black_knight.mdl"),  ["WhiteKnight"] = Model("models/props_phx/games/chess/white_knight.mdl"),
	["BlackBishop"] = Model("models/props_phx/games/chess/black_bishop.mdl"),  ["WhiteBishop"] = Model("models/props_phx/games/chess/white_bishop.mdl"),
	["BlackQueen"] = Model("models/props_phx/games/chess/black_queen.mdl"),    ["WhiteQueen"] = Model("models/props_phx/games/chess/white_queen.mdl"),
	["BlackKing"] = Model("models/props_phx/games/chess/black_king.mdl"),      ["WhiteKing"] = Model("models/props_phx/games/chess/white_king.mdl"),
	
	["dama"] = Model("models/props_phx/games/chess/white_dama.mdl"),
}

-- 2D mode icons
ENT.Characters = {
	["BlackPawn"] = "♟",    ["WhitePawn"] = "♙",
	["BlackRook"] = "♜",    ["WhiteRook"] = "♖",
	["BlackKnight"] = "♞",	["WhiteKnight"] = "♘",
	["BlackBishop"] = "♝",	["WhiteBishop"] = "♗",
	["BlackQueen"] = "♛",   ["WhiteQueen"] = "♕",
	["BlackKing"] = "♚",    ["WhiteKing"] = "♔",
}

-- Board position (Offset from ground)
ENT.BoardHeight = Vector(0, 0, (UseHL2Model and 17 or 30))

-- Table position
ENT.TableOffset = Vector(0, 0, (UseHL2Model and 10 or 0))

-- Table phys box
ENT.PhysBox = {
	mins = Vector(-30, -30, -0),
	maxs = Vector(30, 30, 33)
}

ENT.PrintName		= "Échecs"
ENT.Author			= "my_hat_stinks"
ENT.Information		= "Un plateau d'échecs"
ENT.Category		= "Jeux de plateau"

ENT.Game = "Chess"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AdminSpawnable = true

ENT.IsChessBoard = true


ENT.TopLeft = Vector(2.5,-15.5,-16) --Local pos of the board's corner (Used for alignment)
ENT.SquareH = 78.5 ENT.SquareW = 80.2 --For drawing square highlights
ENT.RealH = 4 ENT.RealW = 3.9 --For vector positions

ENT.MoveTime = 0.3 --Time it takes to complete a move
ENT.MoveSound = Sound( "physics/wood/wood_solid_impact_soft1.wav" )
ENT.CheckSound = Sound( "physics/concrete/rock_impact_hard1.wav" )

local NumToLetter = {"a", "b", "c", "d", "e", "f", "g", "h", ["a"]=1, ["b"]=2, ["c"]=3, ["d"]=4, ["e"]=5, ["f"]=6, ["g"]=7, ["h"]=8} --Used extensively for conversions
local PassantFlags = {1,2,4,8,16,32,64,128} --Bitflags, translate to board positions 1-8. For En Passant rule

--Status
local CHESS_INACTIVE = 0
local CHESS_WHITEMOVE = 1
local CHESS_BLACKMOVE = 2
local CHESS_WHITEPROMO = 3
local CHESS_BLACKPROMO = 4
local CHESS_WAGER = 5

--Captured piece squares
local CHESS_WCAP1 = 10
local CHESS_WCAP2 = 11
local CHESS_BCAP1 = 12
local CHESS_BCAP2 = 13

-- Draw Offer
local PLAYER_NONE  = 0 -- Nobody offering to draw
local PLAYER_WHITE = 1 -- White offering to draw
local PLAYER_BLACK = 2 -- Black offering to draw

--Draws
local CHESS_DRAW_50 = 0
local CHESS_DRAW_3 = 1

ENT.StartState = CHESS_WHITEMOVE

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "BlackPassant" )
	self:NetworkVar( "Int", 1, "WhitePassant" )
	
	self:NetworkVar( "Int", 2, "ChessState" )
	self:NetworkVar( "Bool", 0, "Playing" )
	self:NetworkVar( "Int", 3, "DrawOffer" )
	
	self:NetworkVar( "Float", 0, "WhiteWager" )
	self:NetworkVar( "Float", 1, "BlackWager" )
	
	self:NetworkVar( "Entity", 0, "WhitePlayer" )
	self:NetworkVar( "Entity", 1, "BlackPlayer" )
	self:NetworkVar( "Entity", 2, "TableEnt" )
	
	self:NetworkVar( "Int", 4, "MoveCount" )
	self:NetworkVar( "Bool", 1, "Repetition" )
	
	self:NetworkVar( "Bool", 2, "PSWager" )
	
	self:NetworkVar( "Float", 2, "WhiteTime" )
	self:NetworkVar( "Float", 3, "BlackTime" )
end
local ChessScale = Matrix({
	{0.1225,0,0,0},
	{0,0.1225,0,0},
	{0,0,0.1225,0},
	{0,0,0,0},
})

local SpawnedEnts = {}
function ENT:SpawnFunction( ply, tr, ClassName )
	if (not tr.Hit) then return end
	
	local SpawnPos = tr.HitPos --+ (tr.HitNormal*16)
	
	local board = (IsValid(self) and self) or ents.Create( ClassName )
	board.SavePos = SpawnPos
	board:SetPos( SpawnPos )
	board:Spawn()
	
	SpawnedEnts[board]=true
	
	return board
end
function ENT:Initialize()
	if SERVER then
		local pos,ang = self:GetPos(),self:GetAngles()
		
		local tbl = ents.Create( "prop_physics" )
		tbl:SetModel(self.Models["table"])
		tbl:SetPos(pos + self.TableOffset)
		tbl:Spawn()
		tbl:SetCollisionGroup(COLLISION_GROUP_PLAYER)
		tbl:PhysicsInitBox(self.PhysBox.mins - self.TableOffset, self.PhysBox.maxs - self.TableOffset)
		tbl:SetMoveType(MOVETYPE_NONE)
		tbl:SetMaxHealth(1000000)
		tbl.IsChessEntity = true
		
		if not self.SkipBlackChair then
			local BlackSeat = ents.Create( "prop_vehicle_prisoner_pod" )
			BlackSeat:SetModel( "models/nova/chair_plastic01.mdl" )
			BlackSeat:SetPos( self.BlackChairPos or (pos+ (self:GetRight()*60)) )
			BlackSeat:SetAngles( self.BlackChairAng or ang )
			BlackSeat:Spawn()
			BlackSeat:SetMoveType( MOVETYPE_NONE )
			BlackSeat:SetCollisionGroup( COLLISION_GROUP_WORLD )
			BlackSeat.IsChessEntity = true
			
			self.BlackSeat = BlackSeat
			BlackSeat:SetNWBool("IsChessSeat", true)
			BlackSeat:SetNWEntity( "ChessBoard", self )
			
			BlackSeat.DoorData = {NonOwnable = true}
			if BlackSeat.setKeysNonOwnable then BlackSeat:setKeysNonOwnable( true ) end
		end
		if not self.SkipWhiteChair then
			local WhiteSeat = ents.Create( "prop_vehicle_prisoner_pod" )
			WhiteSeat:SetModel( "models/nova/chair_plastic01.mdl" )
			WhiteSeat:SetPos( self.WhiteChairPos or (pos+ (self:GetRight()*-60)) )
			ang:RotateAroundAxis( self:GetUp(),180 )
				WhiteSeat:SetAngles( self.WhiteChairAng or ang )
			ang:RotateAroundAxis( self:GetUp(),180 )
			WhiteSeat:Spawn()
			WhiteSeat:SetMoveType( MOVETYPE_NONE )
			WhiteSeat:SetCollisionGroup( COLLISION_GROUP_WORLD )
			WhiteSeat.IsChessEntity = true
		
			--Set some stuff up so we can see it's for chess
			self.WhiteSeat = WhiteSeat
			WhiteSeat:SetNWBool("IsChessSeat", true)
			WhiteSeat:SetNWEntity( "ChessBoard", self )
			
			--Darkrp lets people steal seats...
			WhiteSeat.DoorData = {NonOwnable = true}
			if WhiteSeat.setKeysNonOwnable then WhiteSeat:setKeysNonOwnable( true ) end
		end
		
		self.IsChessEntity = true
		
		ang:RotateAroundAxis(self:GetRight(), 90)
		self:SetPos(pos + self.BoardHeight + self.TableOffset)
		self:SetAngles(ang)
		
		self.TableEnt = tbl self:SetTableEnt( tbl )
		self:SetParent( tbl )
		
		self:SetChessState( CHESS_INACTIVE )
		self:SetPlaying( false )
		
	
		timer.Simple( 1, function()
			if not IsValid(self) then return end
			
			local phys = self:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end
			
			local phys = IsValid(tbl) and tbl:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end
			
			local phys = IsValid(WhiteSeat) and WhiteSeat:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end
			
			local phys = IsValid(BlackSeat) and BlackSeat:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end

			-- Re-assert non-ownable now that DarkRP has had time to register the seats as doors,
			-- otherwise the "Press E to buy" prompt keeps showing on the chairs.
			for _, seat in ipairs( { self.WhiteSeat, self.BlackSeat } ) do
				if IsValid(seat) then
					seat.DoorData = seat.DoorData or {}
					seat.DoorData.NonOwnable = true
					if seat.setKeysNonOwnable then seat:setKeysNonOwnable( true ) end
				end
			end
		end)
	end
	
	self.Pieces = { ["a"] = {}, ["b"] = {}, ["c"] = {}, ["d"] = {}, ["e"] = {}, ["f"] = {}, ["g"] = {}, ["h"] = {} }
	
	self:SetModel( self.Models["board"] )
	//self:SetModelScale( 0.35, 0 )
	
	self:DrawShadow( false )
	
	local mins = self:OBBMins()*0.1
	local maxs = self:OBBMaxs()*0.1
	-- self:PhysicsInitBox( mins, maxs )
	self:PhysicsInit(SOLID_NONE)
	if CLIENT then
		self:EnableMatrix( "RenderMultiply", ChessScale )
		hook.Add( "KeyPress", self, self.GetSpectateUse )
		-- PrePlayerDraw is now a single shared hook (see "Chess GlobalPlayerDim") instead of one per board.
		self.NeedsSync = true -- Ask the server for the current position once we exist clientside
	end
	
	self:ResetBoard()
end
function ENT:OnRemove()
	if SERVER then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )
		
		if IsValid(WhitePly) then
			WhitePly:SetNWBool( "IsInChess", false )
			WhitePly:SetNWEntity( "ActiveChessBoard", NULL )
		end
		if IsValid(BlackPly) then
			BlackPly:SetNWBool( "IsInChess", false )
			BlackPly:SetNWEntity( "ActiveChessBoard", NULL )
		end
		
		if self:GetPlaying() then
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			net.Start( "Chess GameOver" )
				net.WriteTable( {Color(150,255,150), "Plateau retiré ! ", Color(255,255,255), WhiteName, Color(150,255,150), " contre ", Color(100,100,100), BlackName, Color(150,255,150)," — partie interrompue !"} )
			self:SendAnnounce()
			self:EndGame( "Error" )
		end
		
		if IsValid( self.WhiteSeat ) then self.WhiteSeat:Remove() end
		if IsValid( self.BlackSeat ) then self.BlackSeat:Remove() end
		if IsValid( self.TableEnt ) then self.TableEnt:Remove() end
		
		for GridLet,column in pairs( self.Pieces ) do
			for GridNum,square in pairs( column ) do
				if IsValid( square.Ent ) then
					square.Ent:Remove()
				end
			end
		end
	end
	if CLIENT then
		-- SUNSET PERF 24/09/2026 : la table s'appelle PiecesEnts (et non PiecesEnt) ; les 16-32 modeles clients des pieces fuyaient a chaque suppression du plateau
		if self.PiecesEnts then
			for _, pieceEnt in pairs( self.PiecesEnts ) do
				if IsValid( pieceEnt ) then pieceEnt:Remove() end
			end
			self.PiecesEnts = nil
		end
		if IsValid( self:GetTableEnt() ) and IsValid( self:GetTableEnt().ClientChessTable ) then
			self:GetTableEnt().ClientChessTable:Remove()
		end
	end
end
if SERVER then
	hook.Add( "ShutDown", "Chess Server Shutdown", function()
		local Ents = ents.FindByClass( "ent_chess_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				v:EndGame( "Error" )
			end
		end
		local Ents = ents.FindByClass( "ent_draughts_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				v:EndGame( "Error" )
			end
		end
	end)
end

function ENT:GetTableGrid( tbl, key1, key2 )
	if type(key1)=="number" then key1=NumToLetter[key1+1] end
	return tbl and tbl[key1] and tbl[key1][8-key2]
end
function ENT:GetTableKey( tbl, key1, key2 )
	if type(key1)=="string" then key1=NumToLetter[key1]-1 end
	return tbl and tbl[key1] and tbl[key1][8-key2]
end

function ENT:GetSquare( GridLet, GridNum, tbl )
	tbl = tbl or self.Pieces
	return tbl[GridLet] and tbl[GridLet][GridNum]
end
function ENT:SquareTeam( square )
	if square.Team then return square.Team end
	
	return (IsValid(square.Ent) and (square.Ent:GetWhite() and "White" or "Black"))
end
function ENT:SquareMoved( square )
	if square.Moved~=nil then return square.Moved end
	
	return (IsValid(square.Ent) and square.Ent:GetMoved())
end
function ENT:SquareClass( square )
	if square.Class~=nil then return square.Class end
	
	return (IsValid(square.Ent) and square.Ent:GetRole())
end
function ENT:SquareColor( GridLet, GridNum )
	local NumEven = ((GridNum/2) == math.floor(GridNum/2))
	local LetEven = ((NumToLetter[GridLet]/2) == math.floor(NumToLetter[GridLet]/2))
	
	return (NumEven==LetEven) and "Black" or "White"
end

function ENT:GetRookMoves( tbl, GridLet, GridNum, IsWhite, limit, CheckTable )
	limit = limit or 8
	local count = 0
	for TargetRow = GridNum+1,8 do
		local target = self:GetSquare( GridLet, TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[GridLet][TargetRow] = true
			end
			break
		end
		tbl[GridLet][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetRow = GridNum-1,1,-1 do
		local target = self:GetSquare( GridLet, TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[GridLet][TargetRow] = true
			end
			break
		end
		tbl[GridLet][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetColumn = NumToLetter[GridLet]+1,8 do
		local target = self:GetSquare( NumToLetter[TargetColumn], GridNum, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[NumToLetter[TargetColumn]][GridNum] = true
			end
			break
		end
		tbl[NumToLetter[TargetColumn]][GridNum] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetColumn = NumToLetter[GridLet]-1,1,-1 do
		local target = self:GetSquare( NumToLetter[TargetColumn], GridNum, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[NumToLetter[TargetColumn]][GridNum] = true
			end
			break
		end
		tbl[NumToLetter[TargetColumn]][GridNum] = true
		count = count+1 if count>=limit then break end
	end
end
function ENT:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, limit, CheckTable )
	limit = limit or 8
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum+1,8 do
		TargetColumn = TargetColumn+1 if TargetColumn>8 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum+1,8 do
		TargetColumn = TargetColumn-1 if TargetColumn<1 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum-1,1,-1 do
		TargetColumn = TargetColumn+1 if TargetColumn>8 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum-1,1,-1 do
		TargetColumn = TargetColumn-1 if TargetColumn<1 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
end
function ENT:GetMove( GridLet, GridNum, IgnoreCheck, CheckTable )
	if not (GridLet and GridNum) then return {} end
	if not NumToLetter[GridLet] then return {} end
	if NumToLetter[GridLet]<1 or NumToLetter[GridLet]>8 then return {} end
	if GridNum<1 or GridNum>8 then return {} end
	
	local square = self:GetSquare( GridLet, GridNum, CheckTable )
	if not square then return {} end
	
	local class = square.Class or (IsValid(square.Ent) and square.Ent:GetRole())
	if not class then return {} end
	
	local IsWhite = self:SquareTeam(square)=="White"
	local Moved = self:SquareMoved(square)
	
	local ChecksPerformed = false --Castling checks for check differently, flag it as done here
	local tbl = { ["a"] = {}, ["b"] = {}, ["c"] = {}, ["d"] = {}, ["e"] = {}, ["f"] = {}, ["g"] = {}, ["h"] = {} }
	if class=="Pawn" then
		local TargetRow = IsWhite and GridNum+1 or GridNum-1
		
		local CapOne = self:GetSquare( NumToLetter[NumToLetter[GridLet]-1], TargetRow, CheckTable )
		if CapOne then --There's a unit here
			local TargetWhite = self:SquareTeam(CapOne)=="White"
			if TargetWhite~=IsWhite then
				tbl[NumToLetter[NumToLetter[GridLet]-1]][TargetRow] = true
			end
		elseif (IsWhite and TargetRow==6) or ((not IsWhite) and TargetRow==3) then --Clear, EnPasse check
			local PassantCheck = IsWhite and self:GetBlackPassant() or self:GetWhitePassant()
			if (NumToLetter[GridLet]>1) and bit.band(PassantCheck, PassantFlags[ NumToLetter[GridLet]-1 ])==PassantFlags[NumToLetter[GridLet]-1]  then
				tbl[NumToLetter[NumToLetter[GridLet]-1]][TargetRow] = "ENPASSANT"
			end
		end
		
		local CapTwo = self:GetSquare( NumToLetter[NumToLetter[GridLet]+1], TargetRow, CheckTable )
		if CapTwo then
			local TargetWhite = self:SquareTeam(CapTwo)=="White"
			if TargetWhite~=IsWhite then
				tbl[NumToLetter[NumToLetter[GridLet]+1]][TargetRow] = true
			end
		elseif (IsWhite and TargetRow==6) or ((not IsWhite) and TargetRow==3) then --Clear, EnPasse check
			local PassantCheck = IsWhite and self:GetBlackPassant() or self:GetWhitePassant()
			if (NumToLetter[GridLet]<8) and bit.band(PassantCheck, PassantFlags[ NumToLetter[GridLet]+1 ])==PassantFlags[NumToLetter[GridLet]+1] then
				tbl[NumToLetter[NumToLetter[GridLet]+1]][TargetRow] = "ENPASSANT"
			end
		end
		
		local FrontOne = self:GetSquare( GridLet, TargetRow, CheckTable )
		if (not FrontOne) then --It's clear, we can move
			tbl[GridLet][TargetRow] = true
			if not Moved then
				TargetRow = IsWhite and TargetRow+1 or TargetRow-1
				if (TargetRow>0 and TargetRow<9) and (not self:GetSquare( GridLet, TargetRow, CheckTable )) then tbl[GridLet][TargetRow] = "PAWNDOUBLE" end
			end
		end
	elseif class=="Rook" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="Bishop" then
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="Queen" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="King" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 1, CheckTable )
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 1, CheckTable )
		
		ChecksPerformed = true --King performs it's own checks for Check
		
		local InCheck = true
		if not IgnoreCheck then
			for CheckLet,File in pairs(tbl) do
				for CheckNum,v in pairs(File) do
					local Positions = table.Copy( self.Pieces )
					Positions[GridLet][GridNum] = nil
					Positions[CheckLet][CheckNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					if self:CheckForCheck( Positions, IsWhite ) then
						tbl[CheckLet][CheckNum] = nil --Puts us in check, remove it
					end
				end
			end
			
			InCheck = self:CheckForCheck( self.Pieces, IsWhite )
		end
		
		if (not Moved) and (not InCheck) then --Castling
			local Kingside = self:GetSquare( "h", GridNum, CheckTable )
			local Queenside = self:GetSquare( "a", GridNum, CheckTable )
			if Kingside and not self:SquareMoved(Kingside) then
				if not (self:GetSquare( "f", GridNum, CheckTable ) or self:GetSquare( "g", GridNum, CheckTable )) then
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["f"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local FSafe = not self:CheckForCheck( Positions, IsWhite )
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["g"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local GSafe = not self:CheckForCheck( Positions, IsWhite )
					if FSafe and GSafe then
						tbl["g"][GridNum] = "CASTLEKINGSIDE"
					end
				end
			end
			if Queenside and not self:SquareMoved(Queenside) then
				if not (self:GetSquare( "b", GridNum, CheckTable ) or self:GetSquare( "c", GridNum, CheckTable ) or self:GetSquare( "d", GridNum, CheckTable )) then
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["c"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local CSafe = not self:CheckForCheck( Positions, IsWhite )
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["d"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local DSafe = not self:CheckForCheck( Positions, IsWhite )
					if CSafe and DSafe then
						tbl["c"][GridNum] = "CASTLEQUEENSIDE"
					end
				end
			end
		end
	elseif class=="Knight" then
		local Up = NumToLetter[GridLet] + 2
		if Up and Up >=1 and Up<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Up], GridNum-1, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Up], GridNum+1, CheckTable )
			if (GridNum-1>=1) and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Up]][GridNum-1] = true
			end
			if (GridNum+1<=8) and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Up]][GridNum+1] = true
			end
		end
		
		local Down = NumToLetter[GridLet] - 2
		if Down and Down>=1 and Down<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Down], GridNum-1, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Down], GridNum+1, CheckTable )
			if (GridNum-1>=1) and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Down]][GridNum-1] = true
			end
			if (GridNum+1<=8) and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Down]][GridNum+1] = true
			end
		end
		
		local Let = NumToLetter[GridLet]
		
		local Left = GridNum - 2
		if Left and Left>=1 and Left<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Let-1], Left, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Let+1], Left, CheckTable )
			if Let>1 and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let-1]][Left] = true
			end
			if Let<8 and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let+1]][Left] = true
			end
		end
		
		local Right = GridNum + 2
		if Right and Right>=1 and Right<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Let-1], Right, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Let+1], Right, CheckTable )
			if Let>1 and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let-1]][Right] = true
			end
			if Let<8 and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let+1]][Right] = true
			end
		end
	end
	
	if not IgnoreCheck then
		for CheckLet,File in pairs(tbl) do
			for CheckNum,v in pairs(File) do
				local Positions = table.Copy( self.Pieces )
				Positions[GridLet][GridNum] = nil
				Positions[CheckLet][CheckNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				if self:CheckForCheck( Positions, IsWhite ) then
					tbl[CheckLet][CheckNum] = nil --Puts us in check, remove it
				end
			end
		end
	end
	
	return tbl
end

function ENT:CastlingCheck( square, IsWhite )
	if not square then return false,false end
	
	local GridNum = IsWhite and 1 or 8
	local moved = self:SquareMoved( square )
	local InCheck = self:CheckForCheck( self.Pieces, IsWhite )
	local Queenside, Kingside = false, false
	if (not Moved) and (not InCheck) then --Castling
		local Kingside = self:GetSquare( "h", GridNum, CheckTable )
		local Queenside = self:GetSquare( "a", GridNum, CheckTable )
		if Kingside and not self:SquareMoved(Kingside) then
			if not (self:GetSquare( "f", GridNum, CheckTable ) or self:GetSquare( "g", GridNum, CheckTable )) then
				local Positions = table.Copy( self.Pieces ) Positions["d"][GridNum] = nil Positions["f"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				local FSafe = not self:CheckForCheck( Positions, IsWhite )
				local Positions = table.Copy( self.Pieces ) Positions["d"][GridNum] = nil Positions["g"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				local GSafe = not self:CheckForCheck( Positions, IsWhite )
				if FSafe and GSafe then
					Kingside = true
				end
			end
		end
		if Queenside and not self:SquareMoved(Queenside) then
			if not (self:GetSquare( "b", GridNum, CheckTable ) or self:GetSquare( "c", GridNum, CheckTable ) or self:GetSquare( "d", GridNum, CheckTable )) then
				local Positions = table.Copy( self.Pieces ) Positions["d"][GridNum] = nil Positions["c"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				local CSafe = not self:CheckForCheck( Positions, IsWhite )
				local Positions = table.Copy( self.Pieces ) Positions["d"][GridNum] = nil Positions["d"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				local DSafe = not self:CheckForCheck( Positions, IsWhite )
				if CSafe and DSafe then
					Queenside = true
				end
			end
		end
	end
	return Queenside, Kingside
end

function ENT:RefreshSquares()
	self.Squares = {}
	self.LastSquaresUpdatePos = self:GetPos()
	
	local pos = self:LocalToWorld( self.TopLeft )
	
	local forward = -self:GetRight() * self.RealH
	local right = self:GetUp() * self.RealW
	
	for i=0,7 do
		self.Squares[i] = {}
		for n=0,7 do
			local offsetX = ((right*i)+(right*0.5))
			local offsetY = ((forward*n)+(forward*0.5))
			
			self.Squares[i][n] = pos + (offsetX + offsetY)
		end
	end
	local HalfW = (self:GetRight() * self.RealW/2)
	self.Squares[CHESS_WCAP1] = {}
	self.Squares[CHESS_WCAP2] = {}
	self.Squares[CHESS_BCAP1] = {}
	self.Squares[CHESS_BCAP2] = {}
	for n=0,7 do
		local offsetXOne = ((right*8.5)+(right*0.5))
		local offsetXTwo = ((right*9.3)+(right*0.5))
		local offsetY = ((HalfW*-(7+n))+(forward*0.5))
		
		self.Squares[CHESS_WCAP1][n] = pos + (offsetXOne + offsetY)
		self.Squares[CHESS_WCAP2][n] = pos + (offsetXTwo + offsetY)
	end
	for n=0,7 do
		local offsetXOne = ((right*-1.4)+(right*0.5))
		local offsetXTwo = ((right*-2.2)+(right*0.5))
		local offsetY = ((HalfW*(n-7))+(forward*0.5))
		
		self.Squares[CHESS_BCAP1][n] = pos + (offsetXOne + offsetY)
		self.Squares[CHESS_BCAP2][n] = pos + (offsetXTwo + offsetY)
	end
end
function ENT:GetSquarePos( GridLetter, GridNumber)
	return self:GetTableKey( self.Squares, GridLetter, GridNumber )
end
function ENT:ResetBoard()
	if SERVER then
		self.AnnounceTo = nil -- new game -> previous players no longer get this board's messages

		-- A board lives for the whole map and hosts many games in a row. Wipe any AI state from the
		-- previous game so it can never carry over into the next one (e.g. a human-vs-human game) and
		-- make the AI start playing for a seated player. RequestAI re-sets these right after this call.
		self.AISide       = nil
		self.AIDifficulty = nil
		self.AIPending    = nil

		self:SetDrawOffer( PLAYER_NONE )

		self:SetWhiteWager( -1 )
		self:SetBlackWager( -1 )
		
		self:SetWhitePassant( 0 )
		self:SetBlackPassant( 0 )
		
		self:SetWhiteTime( 600 )
		self:SetBlackTime( 600 )
		
		self:SetMoveCount( 0 )
		self:SetRepetition( false )
		self.RepetitionTable = {}
	end
	self:RefreshSquares()
	
	if self.Pieces then
		for _,File in pairs( self.Pieces ) do
			for _,Square in pairs(File) do
				if IsValid(Square.Ent) then Square.Ent:SetGridNum(-1) Square.Ent:Remove() end
			end
		end
	end
	self.Pieces = {
		["a"] = {
			[1] = {Team="White",Class="Rook",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Rook",Moved=false},
		},
		["b"] = {
			[1] = {Team="White",Class="Knight",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Knight",Moved=false},
		},
		["c"] = {
			[1] = {Team="White",Class="Bishop",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Bishop",Moved=false},
		},
		["d"] = {
			[1] = {Team="White",Class="Queen",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Queen",Moved=false},
		},
		["e"] = {
			[1] = {Team="White",Class="King",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="King",Moved=false},
		},
		["f"] = {
			[1] = {Team="White",Class="Bishop",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Bishop",Moved=false},
		},
		["g"] = {
			[1] = {Team="White",Class="Knight",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Knight",Moved=false},
		},
		["h"] = {
			[1] = {Team="White",Class="Rook",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Rook",Moved=false},
		},
		[CHESS_WCAP1] = {}, [CHESS_WCAP2] = {}, [CHESS_BCAP1] = {}, [CHESS_BCAP2] = {},
	}
	self:Update()
end

-- Writes the current board state to an already-open net message
function ENT:WriteState( Move1, Move2 )
	Move1,Move2 = Move1 or {},Move2 or {}
	net.WriteEntity( self )
	net.WriteTable( self.Pieces )
	net.WriteTable( Move1 )
	net.WriteTable( Move2 )
end
function ENT:Update( Move1, Move2 )
	if CLIENT then return end

	-- Only send to players who can actually see this board, plus the two players (in case of edge PVS).
	-- Players who were out of PVS re-sync via "Chess RequestSync" when the board comes back into view.
	local rf = RecipientFilter()
	rf:AddPVS( self:GetPos() )
	local w,b = self:GetWhitePlayer(), self:GetBlackPlayer()
	if IsValid(w) then rf:AddPlayer(w) end
	if IsValid(b) then rf:AddPlayer(b) end
	if rf:GetCount() <= 0 then return end -- Nobody can see this board; they re-sync when they come into view

	net.Start( "Chess Update" )
		self:WriteState( Move1, Move2 )
	net.Send( rf )
end

-- Sends an already-open "Chess GameOver" message ONLY to the two players of this game.
-- (current players, plus the ones stored right before EndGame set them to NULL).
function ENT:SendAnnounce()
	if CLIENT then return end

	local rf = RecipientFilter()
	local added = false
	local function add( p ) if IsValid(p) then rf:AddPlayer(p) added = true end end
	add( self:GetWhitePlayer() )
	add( self:GetBlackPlayer() )
	if self.AnnounceTo then add( self.AnnounceTo[1] ) add( self.AnnounceTo[2] ) end
	if added then net.Send( rf ) end -- if nobody to tell, the unsent message is dropped on the next net.Start
end

ENT.LastTick = 0
ENT.LastTickTeam = ""
function ENT:Think()
	if SERVER then
		if self.Removing then return end
		-- if not (IsValid(self.TableEnt) and IsValid(self.WhiteSeat) and IsValid(self.BlackSeat)) then -- Make sure entities exist
		if not (IsValid(self.TableEnt)) then -- Make sure entities exist
			self.Removing = true
			self:Remove()
			return
		end
		
		-- Stabilise the table occasionally instead of every tick (was per-tick + allocated a Vector each time).
		-- The table is MOVETYPE_NONE with collisions off, so this only matters if a breakable model takes damage.
		if (not self.NextStabilize) or (CurTime()>self.NextStabilize) then
			self.TableEnt:SetHealth( 1000000 ) -- If the table's a breakable model this should prevent destruction.
			self.TableEnt:SetVelocity( vector_origin )
			self.NextStabilize = CurTime()+5
		end
		
		if (not self.NextUnlock) or (CurTime()>self.NextUnlock) then -- Force unlock seats
			if IsValid(self.WhiteSeat) then self.WhiteSeat:Fire( "Unlock", "", 0 ) end
			if IsValid(self.BlackSeat) then self.BlackSeat:Fire( "Unlock", "", 0 ) end
			
			self.NextUnlock = CurTime()+10
			
			if self:GetChessState()~=CHESS_WAGER then
				self:SetWhiteWager( -1 )
				self:SetBlackWager( -1 )
			end
		end
		
		if self:GetChessState()==CHESS_WHITEMOVE or self:GetChessState()==CHESS_WHITEPROMO then
			if self.LastTickTeam=="White" then self:SetWhiteTime( math.max(0,self:GetWhiteTime()-(CurTime()-self.LastTick)) ) end
			self.LastTickTeam = "White"
			
			if self:GetWhiteTime()<=0 then
				local WhitePly = self:GetPlayer( "White" )
				local BlackPly = self:GetPlayer( "Black" )
				
				local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
				local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
				
				self:EndGame( "Black" )
				net.Start( "Chess GameOver" )
					net.WriteTable( {Color(150,255,150), "Temps écoulé ! ", Color(100,100,100), BlackName, Color(150,255,150), self:GetElo(BlackPly), " a gagné contre ", Color(255,255,255), WhiteName, Color(150,255,150), self:GetElo(WhitePly),"."} )
					net.WriteString( "icon16/clock.png" )
				self:SendAnnounce()
			end
		elseif self:GetChessState()==CHESS_BLACKMOVE or self:GetChessState()==CHESS_BLACKPROMO then
			if self.LastTickTeam=="Black" then self:SetBlackTime( math.max(0,self:GetBlackTime()-(CurTime()-self.LastTick)) ) end
			self.LastTickTeam = "Black"
			
			if self:GetBlackTime()<=0 then
				local WhitePly = self:GetPlayer( "White" )
				local BlackPly = self:GetPlayer( "Black" )
				
				local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
				local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
				
				self:EndGame( "White" )
				net.Start( "Chess GameOver" )
					net.WriteTable( {Color(150,255,150), "Temps écoulé ! ", Color(255,255,255), WhiteName, Color(150,255,150), self:GetElo(BlackPly), " a gagné contre ", Color(100,100,100), BlackName, Color(150,255,150), self:GetElo(WhitePly),"."} )
					net.WriteString( "icon16/clock.png" )
				self:SendAnnounce()
			end
		else
			self.LastTickTeam = ""
		end
		self.LastTick = CurTime()

		-- AI opponent: when it's the AI's turn, schedule a move after a short "thinking" delay.
		-- Guard: never act for a side that a human actually occupies (stale AISide must not hijack a player).
		if self.AISide and self:GetPlaying() and (not self.AIPending) and (not IsValid(self:GetPlayer(self.AISide))) then
			local st = self:GetChessState()
			if (self.AISide=="White" and st==CHESS_WHITEMOVE) or (self.AISide=="Black" and st==CHESS_BLACKMOVE) then
				self.AIPending = true
				timer.Simple( math.Rand(0.6, 1.4), function() if IsValid(self) then self:DoAIMove() end end )
			end
		end
	else --if CLIENT then
		-- Re-sync the board state when it first appears or comes back into the PVS.
		-- Think stops while the entity is dormant (out of PVS); a big time gap means we just became visible.
		local now = CurTime()
		if self.NeedsSync or (self.LastClientThink and (now-self.LastClientThink)>0.5) then
			self.NeedsSync = nil
			net.Start( "Chess RequestSync" )
				net.WriteEntity( self )
			net.SendToServer()
		end
		self.LastClientThink = now

		-- SUNSET PERF 29/10/2026 : pieces creees en avance, une par image (voir ENT:ChessPreloadPieces)
		if self.ChessPreloadPieces then self:ChessPreloadPieces() end

		local tbl = self:GetTableEnt()
		if IsValid(tbl) then
			if tbl.ChessIsErrorModel or tbl:GetModel()=="models/error.mdl" then --Much cheaper than a file.Find
				tbl.ChessIsErrorModel = true
				self:SetParent( nil )
				tbl:SetNoDraw( true )
				
				tbl.ClientChessTable = IsValid(tbl.ClientChessTable) and tbl.ClientChessTable or ClientsideModel( self.Models["hl2table"] )
				local ent = tbl.ClientChessTable
				
				if not tbl.PerformedChessTableSetup then
					ent:SetPos( tbl:GetPos()+Vector(0,0,13) )
					
					tbl:SetMoveType( MOVETYPE_NONE )
					tbl:PhysicsInit( SOLID_NONE )
					tbl:SetCollisionGroup( COLLISION_GROUP_WORLD )
					
					ent:SetMoveType( MOVETYPE_NONE )
					ent:PhysicsInit( SOLID_VPHYSICS )
					ent:SetCollisionGroup( COLLISION_GROUP_WEAPON )
					
					self:SetMoveType( MOVETYPE_NONE )
					self:PhysicsInit( SOLID_NONE )
					self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
					
					tbl.PerformedChessTableSetup = true
				end
				
				tbl:SetModel( self.Models["hl2table"] )
				tbl:SetPos( ent:GetPos() )
				tbl:SetNoDraw( true )
				self:SetPos( ent:GetPos()+Vector(0,0,17) )
			elseif IsValid( tbl.ClientChessTable ) then
				tbl.ClientChessTable:Remove()
				tbl.PerformedChessTableSetup = nil
			end
		end
	end
end

function ENT:GetPlayer( team )
	if (team=="White" or team==true) then
		return (self:GetWhitePlayer())
	else
		return (self:GetBlackPlayer())
	end
end
function ENT:EndGame( winner, HideMsg )
	self:SetChessState( CHESS_INACTIVE )
	self:SetPlaying( false )
	self.AISide = nil
	self.AIPending = nil
	
	local White = self:GetPlayer( "White" )
	local Black = self:GetPlayer( "Black" )
	self.AnnounceTo = { White, Black } -- so end-of-game messages still reach them after they're nulled below
	timer.Simple( 0.5, function()
		-- Only tear down players who are STILL tied to THIS finished game. If a player has already moved
		-- on (re-sat at another board, or this board started a fresh game) leaving their state alone here
		-- stops this stale timer from wrongly clearing IsInChess/ActiveChessBoard for them — which would
		-- otherwise break their camera/HUD/movement-lock (and eject them) in the new game.
		if (not IsValid(self)) or self:GetPlaying() then return end
		if IsValid(White) and White:GetNWEntity( "ActiveChessBoard", nil )==self then
			White:SetNWBool( "IsInChess", false )
			White:SetNWEntity( "ActiveChessBoard", NULL )
			if White:GetVehicle()==self.WhiteSeat then White:ExitVehicle() end
		end
		if IsValid(Black) and Black:GetNWEntity( "ActiveChessBoard", nil )==self then
			Black:SetNWBool( "IsInChess", false )
			Black:SetNWEntity( "ActiveChessBoard", NULL )
			if Black:GetVehicle()==self.BlackSeat then Black:ExitVehicle() end
		end
	end)
	
	self:SetWhitePlayer( NULL )
	self:SetBlackPlayer( NULL )
	
	local winnings = (self.WagerValue or 0)*2
	if IsValid( White ) then
		if winner=="White" then
			if IsValid(Black) then White:ChessWin( Black ) end
			if self.WagerValue then
				if self:GetPSWager() then
					White:PS_GivePoints( winnings )
				else
					if White.addMoney then White:addMoney( winnings ) else White:SetDarkRPVar( "money", (White:getDarkRPVar( "money" ) or 0) + winnings ) end
				end
			end
		elseif winner~="Black" then
			if winner~="Error" and IsValid(Black) then White:ChessDraw( Black ) end
			if self.WagerValue then
				if self:GetPSWager() then
					White:PS_GivePoints( self.WagerValue )
				else
					if White.addMoney then White:addMoney( self.WagerValue ) else White:SetDarkRPVar( "money", (White:getDarkRPVar( "money" ) or 0) + self.WagerValue ) end
				end
			end
		end
	end
	if IsValid( Black ) then
		if winner=="Black" then
			if IsValid(White) then Black:ChessWin( White ) end
			if self.WagerValue then
				if self:GetPSWager() then
					Black:PS_GivePoints( winnings )
				else
					if Black.addMoney then Black:addMoney( winnings ) else Black:SetDarkRPVar( "money", (Black:getDarkRPVar( "money" ) or 0) + winnings ) end
				end
			end
		elseif winner~="White" then
			if self.WagerValue then
				if self:GetPSWager() then
					Black:PS_GivePoints( self.WagerValue )
				else
					if Black.addMoney then Black:addMoney( self.WagerValue ) else Black:SetDarkRPVar( "money", (Black:getDarkRPVar( "money" ) or 0) + self.WagerValue ) end
				end
			end
		end
	end
end
function ENT:DoCapture( square, EndLet, EndNum )
	if not square then return end
	
	table.Empty( self.RepetitionTable ) --When it's gone, it's gone for good
	self:SetRepetition( false )
	
	self:SetMoveCount( 0 )
	
	local class = square.Class
	
	local made = false
	local CapLet,CapNum
	if square.Team=="White" then --Black captured
		for i=CHESS_BCAP1,CHESS_BCAP2 do
			for n=1,8 do
				local CapSq = self:GetSquare( i, n )
				if not CapSq then
					self.Pieces[i][n] = {Team="White", Class=class, Moved=false}
					CapSq = self.Pieces[i][n]
					
					made = true
					CapLet,CapNum = i,n
					break
				end
			end
			if made then break end
		end
	else
		for i=CHESS_WCAP1,CHESS_WCAP2 do
			for n=1,8 do
				local CapSq = self:GetSquare( i, n )
				if not CapSq then
					self.Pieces[i][n] = {Team="Black", Class=class, Moved=false}
					CapSq = self.Pieces[i][n]
					
					made = true
					CapLet,CapNum = i,n
					break
				end
			end
			if made then break end
		end
	end
	
	return {From={EndLet,EndNum}, To={CapLet,CapNum}}
end

function ENT:CheckForCheck( tbl, CheckWhite )
	if not tbl then return true end --Assume invalid move
	
	local king, KingLet, KingNum
	for GridLet,File in pairs(tbl) do
		for GridNum,square in pairs(File) do
			if square and self:SquareClass(square)=="King" and ((CheckWhite and self:SquareTeam(square)=="White") or ((not CheckWhite) and self:SquareTeam(square)=="Black")) then
				king = square
				KingLet = GridLet
				KingNum = GridNum
				break
			end
		end
		if king then break end
	end
	if not king then return true end --Assume invalid
	
	for GridLet,File in pairs(tbl) do
		for GridNum,square in pairs(File) do
			if square and ((CheckWhite and self:SquareTeam(square)=="Black") or ((not CheckWhite) and self:SquareTeam(square)=="White")) then
				local Moves = self:GetMove( GridLet, GridNum, true, tbl )
				if Moves[KingLet] and Moves[KingLet][KingNum] then return true end --Something can take the king
			end
		end
	end
	
	return false --King is safe
end
function ENT:IsCheckmate( CheckWhite )
--	local IsCheck = self:CheckForCheck( self.Pieces, CheckWhite ) --We no longer check for check here, this is also a stalemate check
--	if not IsCheck then return false end
	
	for GridLet,File in pairs(self.Pieces) do
		for GridNum,square in pairs(File) do
			if square and ((CheckWhite and self:SquareTeam(square)=="White") or ((not CheckWhite) and self:SquareTeam(square)=="Black")) then
				local Moves = self:GetMove( GridLet, GridNum, false, tbl )
				for MoveLet,File in pairs(Moves) do
					if table.Count(File)>0 then return false end --There's a valid move, it's fine
				end
			end
		end
	end
	
	return true
end
function ENT:NoMaterialCheck()
	local BlackMat = {}
	local WhiteMat = {}
	
	for GridLet,File in pairs(self.Pieces) do
		if GridLet==CHESS_WCAP1 or GridLet==CHESS_WCAP2 or GridLet==CHESS_BCAP1 or GridLet==CHESS_BCAP2 then continue end
		for GridNum,square in pairs(File) do
			if square then
				local IsWhite = self:SquareTeam(square)=="White"
				local Class = self:SquareClass(square)
				if Class=="Queen" or Class=="Rook" or Class=="Pawn" then return false end --Always sufficient material
				if Class=="King" then continue end --Don't count king
				
				if IsWhite then
					table.insert( WhiteMat, {Square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				else
					table.insert( BlackMat, {square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				end
			end
		end
	end
	
	if #BlackMat==0 and #WhiteMat==0 then return true end --Kings only, draw
	if #BlackMat==1 and #WhiteMat==0 and (BlackMat[1].Class=="Bishop" or BlackMat[1].Class=="Knight") then return true end --King versus King+Bishop/Knight
	if #BlackMat==0 and #WhiteMat==1 and (WhiteMat[1].Class=="Bishop" or WhiteMat[1].Class=="Knight") then return true end --King versus King+Bishop/Knight
	
	local BishopCol
	for i=1,#BlackMat do
		if BlackMat[i].Class~="Bishop" then return false end --Has non-bishops, it's fine
		if not BishopCol then BishopCol = self:SquareColor(BlackMat[i].GridLet,BlackMat[i].GridNum) end
		if BishopCol~=self:SquareColor(BlackMat[i].GridLet,BlackMat[i].GridNum) then return false end --Bishops are on different colours, it's fine
	end
	for i=1,#WhiteMat do
		if WhiteMat[i].Class~="Bishop" then return false end
		if not BishopCol then BishopCol = self:SquareColor(WhiteMat[i].GridLet,WhiteMat[i].GridNum) end
		if BishopCol~=self:SquareColor(WhiteMat[i].GridLet,WhiteMat[i].GridNum) then return false end --Even if it's the enemy on a different colour, checkmate is possible
	end
	
	return true
end

function table.EqualsTable( CheckTable, MatchTable, depth )
	if not (CheckTable and MatchTable) then return false end
	depth = depth or 1
	if depth>=15 then error("Unable to match tables: Tables too deep!") end
	
	if table.Count( CheckTable ) ~= table.Count( MatchTable ) then return false end
	for k,v in pairs( CheckTable ) do
		if type(v)=="table" then
			if type(MatchTable[k])~="table" then return false end
			if not table.EqualsTable( v, MatchTable[k], depth+1 ) then return false end
		elseif type(v)=="Entity" then
		else
			if MatchTable[k]~=v then return false end
		end
	end
	return true
end
function ENT:DoRepetition()
	local Pieces = self.Pieces
	local WKing = self:GetSquare( "d", 1 )
	local BKing = self:GetSquare( "d", 8 )
	local WCQ, WCK = self:CastlingCheck( WKing, true ) --WhiteCastleQueenside, Kingside
	local BCQ, BCK = self:CastlingCheck( BKing, false ) --BlackCastleQueenside, Kingside
	for _,Saved in pairs( self.RepetitionTable ) do
		if table.EqualsTable( Saved.Pieces, Pieces ) and Saved.WCQ==WCQ and Saved.WCK==WCK and Saved.BCQ==BCQ and Saved.BCK==BCK then
			Saved.Count = Saved.Count+1
			if Saved.Count>=3 then self:SetRepetition( true ) end
			return
		end
	end
	self:SetRepetition( false )
	--No match
	table.insert( self.RepetitionTable, {
		WCQ = WCQ, WCK = WCK, BCQ = BCQ, BCK = BCK,
		Pieces = table.Copy( Pieces ), Count = 1
	})
end

function ENT:DoMove( StartLet, StartNum, EndLet, EndNum )
	if CLIENT then return end
	if not (StartLet and EndLet and StartNum and EndNum) then return end
	if (StartLet==EndLet) and (StartNum==EndNum) then return end
	
	local Start = self:GetSquare( StartLet, StartNum )
	if not Start then return end
	
	local Moves = self:GetMove( StartLet, StartNum )
	if not Moves[EndLet][EndNum] then return end
	local Move = Moves[EndLet][EndNum]
	
	self:SetWhitePassant( 0 ) --Reset after the move verified
	self:SetBlackPassant( 0 )
	self:SetRepetition( false )
	
	self:SetMoveCount( ((Start.Class=="Pawn") and 0) or self:GetMoveCount()+1 )
	local IgnoreRepetition
	
	local CapMove
	if Move=="PAWNDOUBLE" then
		if Start.Team=="White" then
			self:SetWhitePassant( PassantFlags[NumToLetter[StartLet]] )
		else
			self:SetBlackPassant( PassantFlags[NumToLetter[StartLet]] )
		end
	elseif Move=="ENPASSANT" then
		local Take = self:GetSquare( EndLet, StartNum )
		if Take and Take.Class then
			CapMove = self:DoCapture( Take, EndLet, StartNum )
		end
		self.Pieces[EndLet][StartNum] = nil
		IgnoreRepetition = true --Passant state is counted, and is never the same
	elseif Move=="CASTLEKINGSIDE" then
		CapMove = self:DoMove( "h", StartNum, "f", StartNum )
	elseif Move=="CASTLEQUEENSIDE" then
		CapMove = self:DoMove( "a", StartNum, "d", StartNum )
	end
	
	local End = self:GetSquare( EndLet, EndNum )
	if not End then
		self.Pieces[EndLet] = self.Pieces[EndLet] or {}
		self.Pieces[EndLet][EndNum] = self.Pieces[EndLet][EndNum] or {}
		End = self.Pieces[EndLet][EndNum]
	end
	if End.Class then
		CapMove = self:DoCapture( End, EndLet, EndNum )
	end
	
	End.Team=Start.Team
	End.Class=Start.Class
	End.Moved=true
	
	self.Pieces[StartLet][StartNum] = nil
	
	local ply = self:GetPlayer( End.Team )
	if (EndNum==1 or EndNum==8) and End.Class=="Pawn" and IsValid(ply) then --End of the board
		net.Start( "Chess PromotionSelection" )
			net.WriteInt( NumToLetter[EndLet], 5 )
		net.Send( ply )
		self:SetChessState( End.Team=="White" and CHESS_WHITEPROMO or CHESS_BLACKPROMO )
	else
		self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
	end
	
	local move = {From={StartLet,StartNum},To={EndLet,EndNum}}
	self:Update( move, CapMove )
	
	local IsCheck = self:CheckForCheck( self.Pieces, End.Team~="White" )
	local Checkmate = self:IsCheckmate( End.Team~="White" )
	if IsCheck and Checkmate then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )
		
		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
		self:EndGame( End.Team )
		net.Start( "Chess GameOver" )
			if End.Team=="White" then
				net.WriteTable( {Color(255,255,255), WhiteName, Color(150,255,150), self:GetElo(WhitePly), " a maté ", Color(100,100,100), BlackName, Color(150,255,150), self:GetElo(BlackPly),"!"} )
			else
				net.WriteTable( {Color(100,100,100), BlackName, Color(150,255,150), self:GetElo(BlackPly), " a maté ", Color(255,255,255), WhiteName, Color(150,255,150), self:GetElo(WhitePly),"!"} )
			end
			net.WriteString( "icon16/medal_gold_2.png" )
		self:SendAnnounce()
		
		return
	elseif Checkmate then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )
		
		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
		self:EndGame()
		net.Start( "Chess GameOver" )
			net.WriteTable( {Color(150,255,150), "Pat ! ", Color(255,255,255), WhiteName, Color(150,255,150), self:GetElo(WhitePly), " fait nulle avec ", Color(100,100,100), BlackName, Color(150,255,150), self:GetElo(BlackPly),"!"} )
			net.WriteString( "icon16/medal_silver_1.png" )
		self:SendAnnounce()
		
		return
	end
	
	local NoMaterial = self:NoMaterialCheck()
	if NoMaterial then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )
		
		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
		self:EndGame()
		net.Start( "Chess GameOver" )
			net.WriteTable( {Color(150,255,150), "Matériel insuffisant ! ", Color(255,255,255), WhiteName, Color(150,255,150), " fait nulle avec ", Color(100,100,100), BlackName, Color(150,255,150),"!"} )
			net.WriteString( "icon16/medal_silver_1.png" )
		self:SendAnnounce()
		
		return
	end
	
	if IgnoreRepetition then
		self:SetRepetition( false )
	else
		self:DoRepetition()
	end
	return move
end
function ENT:GetElo( ply )
	return IsValid(ply) and " ("..ply:GetChessElo()..")" or ""
end
local GameNamesFr = { ["Chess"] = "aux échecs", ["Draughts"] = "aux dames" }
function ENT:GameName()
	return GameNamesFr[self.Game] or "à un jeu de plateau"
end

-- ===========================================================================
--  AI opponent
--    Facile (1)    : coup légal au hasard (légère préférence capture) — volontairement faible
--    Moyen (2)     : negamax profondeur 2 (évaluation matérielle)
--    Difficile (3) : negamax profondeur 3 + alpha-bêta (captures en premier)
-- ===========================================================================
local AI_LETTERS = {"a","b","c","d","e","f","g","h"}
local AI_VALUE = { Pawn=100, Knight=320, Bishop=330, Rook=500, Queen=900, King=20000 }
local AI_INF = 1000000000
-- SUNSET PERF 24/09/2026 : 6000 -> 1500 noeuds ; 6000 = ~50 ms mesures hors jeu (75-150 ms estimes sur le serveur) de gel par coup de l'IA Difficile, 1500 = ~12 ms
local AI_NODE_BUDGET = 1500 -- safety cap: the search can never freeze the server for long
local aiNodes = 0
local function aiOther( s ) return (s=="White") and "Black" or "White" end

-- Reduce a live board to a light {Team,Class,Moved} copy (string columns only)
local function aiReduce( self, src )
	local out = {}
	for let, col in pairs( src ) do
		if type(let)=="string" then
			local nc = {}
			for num, sq in pairs( col ) do
				if sq and (sq.Class or IsValid(sq.Ent)) then
					nc[num] = { Team = self:SquareTeam(sq), Class = self:SquareClass(sq), Moved = self:SquareMoved(sq) }
				end
			end
			out[let] = nc
		end
	end
	return out
end
local function aiClone( board )
	local out = {}
	for let, col in pairs( board ) do
		local nc = {}
		for num, s in pairs( col ) do nc[num] = { Team = s.Team, Class = s.Class, Moved = s.Moved } end
		out[let] = nc
	end
	return out
end
-- Apply a move on a reduced board (simplified: move + capture + auto-queen)
local function aiApply( board, fl, fn, tl, tn )
	local p = board[fl] and board[fl][fn]
	if not p then return end
	board[fl][fn] = nil
	local class = (p.Class=="Pawn" and (tn==1 or tn==8)) and "Queen" or p.Class
	board[tl] = board[tl] or {}
	board[tl][tn] = { Team = p.Team, Class = class, Moved = true }
end
local function aiEval( board, side )
	local mine, foe, myKing, foeKing = 0, 0, false, false
	for _, col in pairs( board ) do
		for _, sq in pairs( col ) do
			if sq and sq.Class then
				local v = AI_VALUE[sq.Class] or 0
				if sq.Team==side then mine = mine + v if sq.Class=="King" then myKing = true end
				else foe = foe + v if sq.Class=="King" then foeKing = true end end
			end
		end
	end
	if not myKing then return -AI_INF end
	if not foeKing then return  AI_INF end
	return mine - foe
end
-- Pseudo-legal moves for `side` on `board`, captures first (alpha-beta ordering)
local function aiGenMoves( self, board, side )
	local caps, quiet = {}, {}
	for let, col in pairs( board ) do
		for num, sq in pairs( col ) do
			if sq and sq.Team==side then
				local mv = self:GetMove( let, num, true, board )
				for tl, file in pairs( mv ) do
					for tn, v in pairs( file ) do
						if v then
							local dest = board[tl] and board[tl][tn]
							if (dest and dest.Class) or v=="ENPASSANT" then caps[#caps+1] = { let, num, tl, tn }
							else quiet[#quiet+1] = { let, num, tl, tn } end
						end
					end
				end
			end
		end
	end
	for i = 1, #quiet do caps[#caps+1] = quiet[i] end
	return caps
end
local function aiNegamax( self, board, side, depth, alpha, beta )
	aiNodes = aiNodes + 1
	if depth <= 0 or aiNodes > AI_NODE_BUDGET then return aiEval( board, side ) end
	local moves = aiGenMoves( self, board, side )
	if #moves == 0 then return aiEval( board, side ) end
	local best = -AI_INF
	for i = 1, #moves do
		local m = moves[i]
		local child = aiClone( board )
		aiApply( child, m[1], m[2], m[3], m[4] )
		local score = -aiNegamax( self, child, aiOther(side), depth-1, -beta, -alpha )
		if score > best then best = score end
		if best > alpha then alpha = best end
		if alpha >= beta then break end
	end
	return best
end

-- Promote any AI pawn sitting on the last rank to a Queen (DoMove doesn't prompt a player-less side)
function ENT:AIAutoPromote()
	if not self.AISide then return end
	local rank = (self.AISide=="White") and 8 or 1
	for _, GridLet in ipairs( AI_LETTERS ) do
		local sq = self:GetSquare( GridLet, rank )
		if sq and self:SquareTeam(sq)==self.AISide and self:SquareClass(sq)=="Pawn" then
			if IsValid(sq.Ent) then sq.Ent:SetGridNum(-1) sq.Ent:Remove() end
			sq.Class = "Queen"
			self:Update()
		end
	end
end

function ENT:DoAIMove()
	self.AIPending = false
	if CLIENT then return end
	if (not self.AISide) or (not self:GetPlaying()) then return end
	if IsValid( self:GetPlayer( self.AISide ) ) then return end -- a human sits on the AI's side: never play for them

	local state = self:GetChessState()
	local aiWhite = (self.AISide=="White")
	if not ((aiWhite and state==CHESS_WHITEMOVE) or ((not aiWhite) and state==CHESS_BLACKMOVE)) then return end

	-- Legal root moves (correct self-check filtering, on the live board), captures first
	local caps, quiet = {}, {}
	for GridLet, column in pairs( self.Pieces ) do
		if type(GridLet)=="string" then
			for GridNum, square in pairs( column ) do
				if square and self:SquareTeam(square)==self.AISide then
					local mv = self:GetMove( GridLet, GridNum )
					for tl, file in pairs( mv ) do
						for tn, v in pairs( file ) do
							if v then
								local dest = self:GetSquare( tl, tn )
								if v=="ENPASSANT" or (dest and self:SquareTeam(dest)~=self.AISide) then caps[#caps+1] = { GridLet, GridNum, tl, tn }
								else quiet[#quiet+1] = { GridLet, GridNum, tl, tn } end
							end
						end
					end
				end
			end
		end
	end
	local root = {}
	for i = 1, #caps  do root[#root+1] = caps[i]  end
	for i = 1, #quiet do root[#root+1] = quiet[i] end
	if #root == 0 then return end

	local diff = self.AIDifficulty or 1
	local pick
	if diff <= 1 or self.IsDraughts then
		-- Facile (et toutes les dames pour l'instant) : aléatoire (légère préférence capture)
		if #caps > 0 and math.random() < 0.5 then pick = caps[ math.random(#caps) ] else pick = root[ math.random(#root) ] end
	else
		local depth = (diff >= 3) and 3 or 2
		aiNodes = 0
		local base = aiReduce( self, self.Pieces )
		local bestScore, bestMoves = -AI_INF, {}
		for i = 1, #root do
			local m = root[i]
			local child = aiClone( base )
			aiApply( child, m[1], m[2], m[3], m[4] )
			local score = -aiNegamax( self, child, aiOther(self.AISide), depth-1, -AI_INF, AI_INF )
			if score > bestScore then bestScore = score bestMoves = { m }
			elseif score == bestScore then bestMoves[#bestMoves+1] = m end
		end
		pick = bestMoves[ math.random(#bestMoves) ]
	end

	self:DoMove( pick[1], pick[2], pick[3], pick[4] )
	self:AIAutoPromote()
end

if CLIENT then
	-- Stop spectating --
	local function EndSpec(board)
		if IsValid(LocalPlayer()) then
			if LocalPlayer().Chess_Spectating==board then
				LocalPlayer().Chess_Spectating = nil
			end
		end
		
		if not IsValid(board) then return end
		
		if board.SpectatingTable then chat.AddText( HatsChat and {"LINEICON", Icon=Material( "icon16/controller.png" )} or "", Color(150,255,150), "Vous n'observez plus cette partie." ) end
		board.SpectatingTable = false
	end
	function ENT:EndSpectating()
		EndSpec(self)
	end
	
	-- Reset Board --
	local ChessPanel, WagerPanel
	function ENT:Refresh()
		for GridLet,column in pairs( self.Pieces ) do
			for GridNum,square in pairs( column ) do
				if (not IsValid( square.Ent )) or (NumToLetter[square.Ent:GetGridLet()]~=GridLet) or (square.Ent:GetGridNum()~=GridNum) then
					column[GridNum] = nil
				end
			end
		end
	end
	
	-- Do Move --
	function ENT:RequestMove( StartLet, StartNum, EndLet, EndNum)
		if not (StartLet and StartNum and EndLet and EndNum) then return end
		
		net.Start( "Chess ClientRequestMove" )
			net.WriteInt( StartLet+1, 5 )
			net.WriteInt( 8-StartNum, 5 )
			net.WriteInt( EndLet+1, 5 )
			net.WriteInt( 8-EndNum, 5 )
		net.SendToServer()
	end
	
	-- In-Game VGUI --
	local PanelCol = {
		Main = Color(0,0,0,200), ToMove = Color(200,200,200,20), Text = Color(180,180,180),
		White = Color(255,255,255), Black = Color(20,20,20,255),
	}
	surface.CreateFont( "ChessTextSmall", { font = "Arial", size = 16, weight = 600})
	surface.CreateFont( "ChessText", { font = "Arial", size = 24, weight = 600})
	surface.CreateFont( "ChessTextLarge", { font = "Arial", size = 32, weight = 600})
	-- Modern HUD palette + fonts --
	local HUDCol = {
		Bg       = Color(24, 26, 32, 240),
		Section  = Color(255, 255, 255, 14),
		SectionA = Color(95, 175, 255, 38),
		Accent   = Color(95, 175, 255),
		Text     = Color(236, 238, 243),
		Sub      = Color(150, 156, 168),
		White    = Color(240, 240, 245),
		Black    = Color(132, 137, 148),
		Btn      = Color(255, 255, 255, 20),
		BtnHover = Color(255, 255, 255, 38),
		BtnText  = Color(228, 230, 236),
		Danger   = Color(206, 80, 72),
		DangerH  = Color(224, 96, 88),
	}
	surface.CreateFont( "ChessHUDName",  { font = "Tahoma", size = 21, weight = 700 } )
	surface.CreateFont( "ChessHUDLabel", { font = "Tahoma", size = 13, weight = 500 } )
	surface.CreateFont( "ChessHUDBtn",   { font = "Tahoma", size = 15, weight = 600 } )
	surface.CreateFont( "ChessHUDBig",   { font = "Tahoma", size = 25, weight = 700 } )
	surface.CreateFont( "ChessHUDTitle", { font = "Tahoma", size = 13, weight = 600 } )
	surface.CreateFont( "ChessHUDFoot",  { font = "Tahoma", size = 13, weight = 600 } )

	-- Shared modern flat button style (also used by the draughts board)
	function ENT:StyleHUDButton( btn, danger )
		btn:SetFont( "ChessHUDBtn" )
		btn:SetTextColor( HUDCol.BtnText )
		btn.Paint = function( s, w, h )
			local col = HUDCol.Btn
			if not s:IsEnabled() then
				col = HUDCol.Section
			elseif danger then
				col = s:IsHovered() and HUDCol.DangerH or HUDCol.Danger
			elseif s:IsHovered() then
				col = HUDCol.BtnHover
			end
			draw.RoundedBox( 6, 0, 0, w, h, col )
		end
	end
	ENT.HUDCol = HUDCol -- expose palette to derived boards (draughts)
	ENT.HUDServerName = "Sunset EasyRP" -- shown above the player name in the HUD (change this to your server name)

	-- Returns the local player's Elo for this game (overridden by the draughts board)
	function ENT:LocalHUDElo()
		local p = LocalPlayer()
		return IsValid(p) and p:GetChessElo() or 0
	end

	-- Vertical, right-side, modern in-game HUD.
	-- Buttons appear only when they're actually usable (e.g. "Proposer nulle" only while playing).
	function ENT:CreateChessPanel()
		EndSpec(self)

		local board = self
		local W = 244
		local PAD = 10

		local frame = vgui.Create( "DFrame" )
		frame:SetWide( W )
		frame:SetTall( 360 )
		frame:SetPos( ScrW()-W-24, math.max( 150, math.floor(ScrH()*0.24) ) )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDraggable( false )
		frame:SetDeleteOnClose( true )
		frame:DockPadding( PAD, PAD, PAD, PAD )
		frame.Paint = function( s, w, h )
			if not IsValid(board) then
				s:Remove()
				gui.EnableScreenClicker( false )
				return
			end
			draw.RoundedBox( 10, 0, 0, w, h, HUDCol.Bg )
		end

		-- Header: server title, name, Elo + side --
		local header = vgui.Create( "DPanel", frame )
		header:Dock( TOP )
		header:SetTall( 64 )
		header:DockMargin( 0, 0, 0, 8 )
		header.Paint = function( s, w, h )
			local ply = LocalPlayer()
			draw.SimpleText( (board.PrintName or "Échecs").." - "..(board.HUDServerName or ""), "ChessHUDTitle", 0, 2, HUDCol.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			draw.SimpleText( IsValid(ply) and ply:Nick() or "—", "ChessHUDName", 0, 16, HUDCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			draw.SimpleText( "Elo : "..(IsValid(board) and board:LocalHUDElo() or 0), "ChessHUDBtn", 0, 44, HUDCol.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

			local side = "Spectateur"
			if IsValid(board) and IsValid(ply) then
				if ply==board:GetWhitePlayer() then side = "Blanc" elseif ply==board:GetBlackPlayer() then side = "Noir" end
			end
			draw.SimpleText( side, "ChessHUDBtn", w, 46, HUDCol.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )

			surface.SetDrawColor( 255, 255, 255, 18 )
			surface.DrawRect( 0, h-1, w, 1 )
		end

		-- "Au trait" (whose turn) --
		local info = vgui.Create( "DPanel", frame )
		info:Dock( TOP )
		info:SetTall( 52 )
		info:DockMargin( 0, 0, 0, 8 )
		info.Paint = function( s, w, h )
			draw.RoundedBox( 6, 0, 0, w, h, HUDCol.Section )
			draw.SimpleText( "ÉTAT", "ChessHUDLabel", 8, 6, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			local st = IsValid(board) and board:GetChessState()
			local str, col = "—", HUDCol.Sub
			if st then
				str = (st==CHESS_WAGER and "Mises") or (st==CHESS_INACTIVE and "En attente")
					or ((st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO) and "Blanc")
					or ((st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO) and "Noir") or "—"
				col = ((st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO) and HUDCol.White)
					or ((st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO) and HUDCol.Black) or HUDCol.Sub
			end
			draw.SimpleText( str, "ChessHUDBig", w/2, h/2+7, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		-- Clocks (active side highlighted) --
		local clocks = vgui.Create( "DPanel", frame )
		clocks:Dock( TOP )
		clocks:SetTall( 64 )
		clocks:DockMargin( 0, 0, 0, 10 )
		clocks.Paint = function( s, w, h )
			if not IsValid(board) then return end
			local st = board:GetChessState()
			local wAct = (st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO)
			local bAct = (st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO)
			local rh = (h-6)/2
			draw.RoundedBox( 6, 0, 0, w, rh, wAct and HUDCol.SectionA or HUDCol.Section )
			draw.SimpleText( "Blanc", "ChessHUDLabel", 10, rh/2, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(board:GetWhiteTime() or 600,1), "%02i:%02i" ), "ChessHUDBig", w-10, rh/2, wAct and HUDCol.Accent or HUDCol.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			local by = rh+6
			draw.RoundedBox( 6, 0, by, w, rh, bAct and HUDCol.SectionA or HUDCol.Section )
			draw.SimpleText( "Noir", "ChessHUDLabel", 10, by+rh/2, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(board:GetBlackTime() or 600,1), "%02i:%02i" ), "ChessHUDBig", w-10, by+rh/2, bAct and HUDCol.Accent or HUDCol.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end

		-- Footer: view options as labelled buttons --
		local footer = vgui.Create( "DPanel", frame )
		footer:Dock( BOTTOM )
		footer:SetTall( 28 )
		footer:DockMargin( 0, 10, 0, 0 )
		footer.Paint = function() end

		local rotateBtn = vgui.Create( "DButton", footer )
		rotateBtn:Dock( LEFT )
		rotateBtn:SetWide( (W-PAD*2-6)/2 )
		rotateBtn:SetText( "Pivoter la vue" )
		self:StyleHUDButton( rotateBtn )
		rotateBtn:SetFont( "ChessHUDFoot" )
		rotateBtn.DoClick = function() if IsValid(board) then board.FlipView = not board.FlipView end end

		local coordsBtn = vgui.Create( "DButton", footer )
		coordsBtn:Dock( FILL )
		coordsBtn:DockMargin( 6, 0, 0, 0 )
		coordsBtn:SetText( "Coordonnées" )
		self:StyleHUDButton( coordsBtn )
		coordsBtn:SetFont( "ChessHUDFoot" )
		coordsBtn.DoClick = function()
			local cv = GetConVar( "chess_gridletters" )
			if cv then RunConsoleCommand( "chess_gridletters", cv:GetBool() and "0" or "1" ) end
		end
		coordsBtn.PaintOver = function( s, w, h ) -- highlight when coordinates are on
			local cv = GetConVar( "chess_gridletters" )
			if cv and cv:GetBool() then
				surface.SetDrawColor( HUDCol.Accent )
				surface.DrawOutlinedRect( 0, 0, w, h, 1 )
			end
		end

		-- Action buttons (created top-to-bottom; shown contextually) --
		local OfferDraw = vgui.Create( "DButton", frame )
		OfferDraw:Dock( TOP )
		OfferDraw:SetTall( 30 )
		OfferDraw:DockMargin( 0, 0, 0, 6 )
		OfferDraw:SetText( "Proposer nulle" )
		self:StyleHUDButton( OfferDraw )
		OfferDraw.DoClick = function( s )
			if IsValid(board) and not board:GetPlaying() then
				chat.AddText( Color(150,255,150), "Vous ne pouvez pas proposer une nulle avant le début de la partie !" )
				return
			end
			net.Start( "Chess DrawOffer" ) net.SendToServer()
		end
		OfferDraw.Think = function( s )
			if IsValid(board) and board:GetDrawOffer()~=PLAYER_NONE then
				if s.TextChanged then return end
				s.TextChanged = true
				if LocalPlayer()==board:GetWhitePlayer() then
					s:SetText( board:GetDrawOffer()==PLAYER_WHITE and "Nulle proposée" or "Accepter la nulle" )
				elseif LocalPlayer()==board:GetBlackPlayer() then
					s:SetText( board:GetDrawOffer()==PLAYER_BLACK and "Nulle proposée" or "Accepter la nulle" )
				end
			elseif s.TextChanged then
				s.TextChanged = false
				s:SetText( "Proposer nulle" )
			end
		end
		frame.OfferDraw = OfferDraw

		-- Shown only while seated and waiting alone (no opponent, game not started)
		local PlayAI = vgui.Create( "DButton", frame )
		PlayAI:Dock( TOP )
		PlayAI:SetTall( 30 )
		PlayAI:DockMargin( 0, 0, 0, 6 )
		PlayAI:SetText( "Jouer contre l'IA" )
		self:StyleHUDButton( PlayAI )
		PlayAI.DoClick = function( s ) Chess_OpenAIMenu( board ) end

		local MoveLimit = vgui.Create( "DButton", frame )
		MoveLimit:Dock( TOP )
		MoveLimit:SetTall( 30 )
		MoveLimit:DockMargin( 0, 0, 0, 6 )
		MoveLimit:SetText( "Nulle (50 coups)" )
		self:StyleHUDButton( MoveLimit )
		MoveLimit.DoClick = function( s )
			net.Start( "Chess ClientCallDraw" ) net.WriteUInt( CHESS_DRAW_50, 2 ) net.SendToServer()
		end

		local Repetition = vgui.Create( "DButton", frame )
		Repetition:Dock( TOP )
		Repetition:SetTall( 30 )
		Repetition:DockMargin( 0, 0, 0, 6 )
		Repetition:SetText( "Nulle (répétition)" )
		self:StyleHUDButton( Repetition )
		Repetition.DoClick = function( s )
			net.Start( "Chess ClientCallDraw" ) net.WriteUInt( CHESS_DRAW_3, 2 ) net.SendToServer()
		end

		local DermaMode = vgui.Create( "DButton", frame )
		DermaMode:Dock( TOP )
		DermaMode:SetTall( 30 )
		DermaMode:DockMargin( 0, 0, 0, 6 )
		DermaMode:SetText( "Mode 2D" )
		self:StyleHUDButton( DermaMode )
		DermaMode.DoClick = function( s )
			if IsValid(Chess_2DDermaPanel) then Chess_2DDermaPanel:Remove() else Chess_Open2DBoard( board ) end
		end

		local Resign = vgui.Create( "DButton", frame )
		Resign:Dock( TOP )
		Resign:SetTall( 30 )
		Resign:DockMargin( 0, 0, 0, 0 )
		Resign:SetText( "Abandonner" )
		self:StyleHUDButton( Resign, true )
		Resign.DoClick = function( s )
			net.Start( "Chess ClientResign" ) net.SendToServer()
		end

		-- Contextual visibility + grow/shrink the panel to fit --
		frame.Think = function( s )
			if not IsValid(board) then return end

			local playing = board:GetPlaying()
			OfferDraw:SetVisible( playing )
			MoveLimit:SetVisible( playing and board:GetMoveCount()>=50 )
			Repetition:SetVisible( playing and board:GetRepetition() )

			-- "Jouer contre l'IA" appears only while seated and waiting alone (no opponent)
			local lp = LocalPlayer()
			local mine = (lp==board:GetWhitePlayer() and "White") or (lp==board:GetBlackPlayer() and "Black") or nil
			local foe = mine and ((mine=="White") and board:GetBlackPlayer() or board:GetWhitePlayer())
			PlayAI:SetVisible( (not playing) and mine~=nil and (not IsValid(foe)) and board:GetChessState()~=CHESS_WAGER )

			local h = PAD*2 + (64+8) + (52+8) + (64+10) + (10+28) -- fixed sections + footer
			for _, b in ipairs( {OfferDraw, PlayAI, MoveLimit, Repetition, DermaMode, Resign} ) do
				if b:IsVisible() then h = h + 30 + 6 end
			end
			h = h - 6 -- last visible button (Resign) has no bottom margin
			if s._lastH ~= h then
				s._lastH = h
				s:SetTall( h )
			end
		end

		return frame
	end
	-- Modern wager prompt, styled to match the in-game HUD
	local function CreateWagerPanel( board )
		local W = 260
		local PAD = 10
		local function fmt( n ) return (string.Comma( math.floor(tonumber(n) or 0) ):gsub( ",", " " )) end

		local maxWager = (GetConVar("chess_max_wager") and GetConVar("chess_max_wager"):GetInt()) or 100000
		local isPS = board:GetPSWager()
		local myFunds = ((isPS and LocalPlayer():PS_GetPoints()) or ((not isPS) and LocalPlayer():getDarkRPVar("money"))) or 0
		local sliderMax = math.Clamp( myFunds, 0, maxWager )
		local unit = isPS and "" or " $"

		local frame = vgui.Create( "DFrame" )
		frame:SetSize( W, 144 )
		frame:SetPos( (ScrW()-W)/2, (ScrH()/2)-160 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDraggable( false )
		frame:SetDeleteOnClose( true )
		frame:DockPadding( PAD, PAD+24, PAD, PAD )
		frame.Paint = function( s, w, h )
			draw.RoundedBox( 10, 0, 0, w, h, HUDCol.Bg )
			draw.SimpleText( "Mise", "ChessHUDName", PAD, PAD-2, HUDCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			draw.SimpleText( "Max : "..fmt(maxWager)..unit, "ChessHUDLabel", w-PAD, PAD+6, HUDCol.Sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
		end
		frame.Think = function( s )
			if not (IsValid(board) and board:GetChessState()==CHESS_WAGER) then s:Remove() end
		end

		-- Amount selector: editable value (top-right) + full-width custom slider --
		local wagerVal = 0

		local selPanel = vgui.Create( "DPanel", frame )
		selPanel:Dock( TOP )
		selPanel:SetTall( 52 )
		selPanel:DockMargin( 0, 0, 0, 4 )
		selPanel.Paint = function() end

		local topRow = vgui.Create( "DPanel", selPanel )
		topRow:Dock( TOP )
		topRow:SetTall( 24 )
		topRow.Paint = function( s, w, h )
			draw.SimpleText( "Montant", "ChessHUDLabel", 0, h/2, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		local valueEntry = vgui.Create( "DTextEntry", topRow )
		valueEntry:Dock( RIGHT )
		valueEntry:SetWide( 96 )
		valueEntry:SetNumeric( true )
		valueEntry:SetText( "0" )
		valueEntry:SetFont( "ChessHUDFoot" )
		valueEntry:SetPaintBackground( false )
		valueEntry.Paint = function( s, w, h )
			draw.RoundedBox( 4, 0, 0, w, h, HUDCol.Section )
			s:DrawTextEntryText( HUDCol.Text, HUDCol.Accent, HUDCol.Text )
		end
		valueEntry.OnValueChange = function( s, val )
			wagerVal = math.Clamp( math.floor( tonumber(val) or 0 ), 0, sliderMax )
		end

		local sliderBar = vgui.Create( "DPanel", selPanel )
		sliderBar:Dock( FILL )
		sliderBar:DockMargin( 0, 6, 0, 0 )
		sliderBar.Paint = function( s, w, h )
			local trackY = h/2 - 3
			local frac = (sliderMax > 0) and (wagerVal / sliderMax) or 0
			local fillW = math.Clamp( w*frac, 0, w )
			draw.RoundedBox( 3, 0, trackY, w, 6, HUDCol.Section )         -- track
			draw.RoundedBox( 3, 0, trackY, fillW, 6, HUDCol.Accent )      -- filled
			draw.RoundedBox( 8, math.Clamp( fillW-8, 0, w-16 ), h/2 - 8, 16, 16, HUDCol.Text ) -- handle
		end
		local function sliderSetFromCursor( s )
			local x = s:CursorPos()
			wagerVal = math.Round( math.Clamp( x / math.max(1, s:GetWide()), 0, 1 ) * sliderMax )
			valueEntry:SetText( tostring(wagerVal) )
		end
		sliderBar.OnMousePressed = function( s, mc )
			if mc ~= MOUSE_LEFT then return end
			s.Dragging = true
			s:MouseCapture( true )
			sliderSetFromCursor( s )
		end
		sliderBar.OnMouseReleased = function( s, mc )
			s.Dragging = false
			s:MouseCapture( false )
		end
		sliderBar.Think = function( s )
			if s.Dragging then sliderSetFromCursor( s ) end
		end

		-- Buttons --
		local ButtonPanel = vgui.Create( "DPanel", frame )
		ButtonPanel:Dock( BOTTOM )
		ButtonPanel:SetTall( 30 )
		ButtonPanel:DockMargin( 0, 10, 0, 0 )
		ButtonPanel.Paint = function() end

		local AcceptButton = vgui.Create( "DButton", ButtonPanel )
		AcceptButton:Dock( LEFT )
		AcceptButton:SetWide( 78 )
		AcceptButton:SetText( "Accepter" )
		AcceptButton:SetEnabled( false )
		board:StyleHUDButton( AcceptButton )
		AcceptButton:SetFont( "ChessHUDFoot" )
		AcceptButton.WagerVal = -1
		AcceptButton.Think = function( s )
			if LocalPlayer()==board:GetWhitePlayer() then
				if board:GetBlackWager() and board:GetBlackWager()>=0 then
					s:SetEnabled( true )
					s:SetText( fmt(board:GetBlackWager())..unit )
					s.WagerVal = board:GetBlackWager()
				end
			elseif LocalPlayer()==board:GetBlackPlayer() then
				if board:GetWhiteWager() and board:GetWhiteWager()>=0 then
					s:SetEnabled( true )
					s:SetText( fmt(board:GetWhiteWager())..unit )
					s.WagerVal = board:GetWhiteWager()
				end
			end
		end
		AcceptButton.DoClick = function()
			net.Start( "Chess ClientWager" )
				net.WriteUInt( math.Clamp(AcceptButton.WagerVal, 0, maxWager), 24 )
			net.SendToServer()
		end

		local ExitButton = vgui.Create( "DButton", ButtonPanel )
		ExitButton:Dock( RIGHT )
		ExitButton:SetWide( 78 )
		ExitButton:SetText( "Quitter" )
		board:StyleHUDButton( ExitButton, true )
		ExitButton:SetFont( "ChessHUDFoot" )
		ExitButton.DoClick = function( s )
			net.Start( "Chess ClientResign" ) net.SendToServer()
		end

		local WagerButton = vgui.Create( "DButton", ButtonPanel )
		WagerButton:Dock( FILL )
		WagerButton:DockMargin( 6, 0, 6, 0 )
		WagerButton:SetText( "Miser" )
		board:StyleHUDButton( WagerButton )
		WagerButton:SetFont( "ChessHUDFoot" )
		WagerButton.DoClick = function( s )
			net.Start( "Chess ClientWager" )
				net.WriteUInt( math.Clamp(wagerVal or 0, 0, maxWager), 24 )
			net.SendToServer()
		end

		-- Keep the panel modal (mouse focus + guaranteed cursor) BUT don't hold the keyboard: a MakePopup
		-- frame captures every key, which kills this player's push-to-talk voice the whole time it's open.
		-- Re-grab the keyboard only while the amount field is focused, then release it.
		frame:MakePopup()
		frame:SetKeyboardInputEnabled( false )
		valueEntry.OnGetFocus  = function() frame:SetKeyboardInputEnabled( true ) end
		valueEntry.OnLoseFocus = function() frame:SetKeyboardInputEnabled( false ) end
		return frame
	end
	
	-- Camera control --
	local IsInChess, ScreenPos, ScreenAng, ActiveBoard
	local function ChessSeatCam( ply, pos, ang, fov, nearz, farz )
		if ply:GetNWBool( "IsInChess", false ) or IsValid(ply.Chess_Spectating) then
			ActiveBoard = nil
			if ply:GetNWBool( "IsInChess", false ) then
				ActiveBoard = ply:GetNWEntity( "ActiveChessBoard", nil )
			else
				ActiveBoard = ply.Chess_Spectating
			end
			if not IsValid(ActiveBoard) then return end
			
			if ply:GetNWBool( "IsInChess", false ) then
				if not IsValid(ChessPanel) then
					ChessPanel = IsValid(ActiveBoard.ChessPanel) and ActiveBoard.ChessPanel or ActiveBoard:CreateChessPanel() --Autorefresh fix
					ActiveBoard.ChessPanel = ChessPanel
				end
				if ActiveBoard:GetChessState()==CHESS_WAGER then
					if not IsValid(WagerPanel) then
						WagerPanel = IsValid(ActiveBoard.WagerPanel) and ActiveBoard.WagerPanel or CreateWagerPanel( ActiveBoard ) --Autorefresh fix
						ActiveBoard.WagerPanel = WagerPanel
					end
				elseif IsValid( WagerPanel ) then
					WagerPanel:Remove()
				end
			end
			
			local ViewPos = ActiveBoard:GetPos() + Vector(0,0,30)
			if ply.Chess_Spectating then
				ply.Chess_ViewAngle = ply.Chess_ViewAngle or ActiveBoard:GetRight()*-20
				
				local ctime = RealTime()
				local delta = ctime - (ActiveBoard.LastCameraUpdate or ctime)
				ActiveBoard.LastCameraUpdate = ctime
				
				ply.Chess_ViewMomentum = ply.Chess_ViewMomentum or math.random(-100,100)
				
				
				ply.Chess_ViewAngle:Rotate( Angle(0,ply.Chess_ViewMomentum*delta,0) )
				ply.Chess_ViewMomentum = math.Approach( ply.Chess_ViewMomentum, 0, delta*150 )
				
				local IsMouseDown = input.IsMouseDown( MOUSE_LEFT )
				local MouseClick = IsMouseDown and (not ActiveBoard.WasMouseDown)
				
				local mouseX = gui.MouseX()
				
				if IsMouseDown and not MouseClick then
					ply.Chess_ViewMomentum = ((ActiveBoard.LastX or mouseX) - mouseX) * delta * 500
				end
				
				ActiveBoard.LastX = mouseX
				ActiveBoard.WasMouseDown = IsMouseDown
				
				ViewPos = ViewPos + ply.Chess_ViewAngle
			elseif ply==ActiveBoard:GetBlackPlayer() then
				ViewPos = ViewPos + ActiveBoard:GetRight() * (ActiveBoard.FlipView and (-20) or 20)
			else
				ViewPos = ViewPos + ActiveBoard:GetRight() * (ActiveBoard.FlipView and 20 or (-20))
			end
			
			local ViewAng = (ActiveBoard:GetPos()-ViewPos):Angle()
			if input.IsKeyDown( KEY_LALT ) then
				ViewAng = ang
				gui.EnableScreenClicker(false)
			else
				gui.EnableScreenClicker(true)
			end
			local view = {
				origin = ViewPos,
				angles = ViewAng,
				fov = fov,
				znear = nearz,
				zfar = farz,
				drawviewer = true,
			}
			
			IsInChess = true
			ScreenPos = ViewPos
			ScreenAng = ViewAng
			
			return view
		elseif IsInChess then --Exit
			gui.EnableScreenClicker(false)
			
			IsInChess = false
			ScreenPos = nil
			ScreenAng = nil
			ActiveBoard = nil
		else --Not in seat, and not just exited. Don't disable mouse here
			if IsValid( ChessPanel ) then ChessPanel:Remove() end
			if IsValid( WagerPanel ) then WagerPanel:Remove() end
			IsInChess = false
			ScreenPos = nil
			ScreenAng = nil
			ActiveBoard = nil
		end
	end
	hook.Add( "CalcView", "ChessBoardSeatCam", ChessSeatCam )
	
	function ENT:ResetHighlights()
		self.Highlight = {-1,-1}
		self.Selected = {-1,-1}
		self.Moves = {}
	end
	
	function ENT:GetTraceFilter()
		local tbl = player.GetAll()--{self}
		
		for GridLet,column in pairs( self.Pieces ) do
			for GridNum,square in pairs( column ) do
				if (IsValid( square.Ent )) then table.insert( tbl, square.Ent ) end
			end
		end
		
		return tbl
	end
	
	-- SUNSET PERF 24/09/2026 : distance max (au carre) d'affichage des pieces, voir ENT:Draw
	local CHESS_PIECES_DRAW_DIST_SQR = 1000 * 1000
	local ColHover,ColText,ColSel = Color(0,255,0,50),Color(50,50,50,200),Color(150,50,50,150)
	local ColBlack,ColWhite,ColMove = Color(0,0,0,120),Color(255,255,255,10),Color(50,50,150,150)
	-- Cache the ConVar objects so Draw() doesn't do a name lookup every frame (and 64x inside the grid loop)
	local cvDebug, cvGridLetters
	local function ChessDebugBool()
		if cvDebug==nil then cvDebug = GetConVar("chess_debug") or false end
		return cvDebug and cvDebug:GetBool() or false
	end
	local function ChessGridBool()
		if cvGridLetters==nil then cvGridLetters = GetConVar("chess_gridletters") or false end
		return cvGridLetters and cvGridLetters:GetBool() or false
	end

	-- SUNSET PERF 29/10/2026 : pic de 121 ms dans un seul Draw a la capture joueur du 28/10 (t=231 s,
	-- 128 ms de Lua dans l'image), puis 23 ms pour le damier a l'image suivante. Au premier Draw proche,
	-- les 16 a 32 modeles clients des pieces etaient crees d'un coup et chaque modele de piece encore
	-- jamais utilise etait charge dans la meme image (12 modeles pour les echecs, 3 pour les dames).
	-- Prechargement depuis Think (plateau dans le PVS, a moins de ~3000 u ; les pieces se dessinent a
	-- 1000 u) : un modele client de plus par image, tous plateaux confondus, avec le modele de la piece
	-- qu'il dessinera. Draw trouve les modeles deja crees, et cree lui-meme ceux qui manquent s'il
	-- passe avant la fin (arrivee directe pres du plateau). Rendu identique : les modeles
	-- clients sont NoDraw, Draw pose position et modele avant chaque DrawModel.
	local CHESS_PRELOAD_DIST_SQR = 3000 * 3000
	local iChessPreloadFrame = -1
	local function ChessPreloadEnt( self, i, mdl )
		local ent = ClientsideModel( mdl )
		ent:SetNoDraw( true )
		ent:EnableMatrix( "RenderMultiply", ChessScale )
		self.PiecesEnts[i] = ent
	end
	function ENT:ChessPreloadPieces()
		local ctime = CurTime()
		if (self.ChessPreloadNextCheck or 0)>ctime then return end
		if iChessPreloadFrame==FrameNumber() then return end
		if EyePos():DistToSqr( self:GetPos() )>CHESS_PRELOAD_DIST_SQR then
			self.ChessPreloadNextCheck = ctime+0.5
			return
		end

		self.PiecesEnts = self.PiecesEnts or {}
		local PiecesEnts = self.PiecesEnts

		-- Meme parcours que Draw : la i-eme piece est dessinee avec PiecesEnts[i]
		local i = 0
		for let,column in pairs( self.Pieces ) do
			for num,square in pairs( column ) do
				if square.Team and square.Class then
					i = i+1
					if not IsValid( PiecesEnts[i] ) then
						iChessPreloadFrame = FrameNumber()
						ChessPreloadEnt( self, i, self.Models[ square.Team .. square.Class ] or self.Models["WhitePawn"] )
						return
					end
				end
			end
		end
		-- Dames : Draw passe par le modele "dama" a chaque image pour les dames doublees
		if self.DrawDouble and self.Models["dama"] and not self.ChessPreloadedDama and IsValid( PiecesEnts[1] ) then
			iChessPreloadFrame = FrameNumber()
			self.ChessPreloadedDama = true
			local mdl = PiecesEnts[1]:GetModel()
			PiecesEnts[1]:SetModel( self.Models["dama"] )
			if mdl then PiecesEnts[1]:SetModel( mdl ) end
			return
		end
		-- tout est pret ; on revoit chaque seconde (etat du plateau recu plus tard, nouvelle partie)
		self.ChessPreloadNextCheck = ctime+1
	end

	function ENT:Draw()
		if self.IsInCheck then
			if not self.PlayedCheckSound then
				sound.Play( self.CheckSound, self:GetPos() )
				self.PlayedCheckSound = true
			end
		else
			self.PlayedCheckSound = nil
		end
		
		if IsValid(Chess_2DDermaPanel) then return end -- In 2D mode, skip 3D rendering
		local ctime = CurTime()
		
		-- Scale model
		if (self.LastReScaleTime or 0)+10<ctime then self:EnableMatrix("RenderMultiply", ChessScale) self.LastReScaleTime=ctime end
		
		-- Scale pieces
		-- SUNSET PERF 29/10/2026 : plus les 16 modeles clients crees d'un coup au premier Draw, meme de
		-- loin (pieces non dessinees au-dela de 1000 u) : ChessPreloadPieces les cree en avance, et la
		-- boucle des pieces plus bas cree ceux qui manquent juste avant de les dessiner
		if not self.PiecesEnts then
			self.PiecesEnts = {}
		end
		
		-- Track framerate so we can skip during lag
		if FrameTime()>=0.33 and not self.SpectatingTable then --Less than 30 fps
			if self.FPSFailTimeout and self.FPSFailTimeout<ctime then
				self.FPSFailCount = 0
			end
			
			if (not self.FPSNextCheck) or self.FPSNextCheck<=ctime then
				self.FPSNextCheck = ctime+0.1
				self.FPSFailTimeout = ctime+2
				self.FPSFailCount = (self.FPSFailCount or 0)+1
				if self.FPSFailCount>=30 then
					self.LowFPSCheck = ctime+5
				end
			end
		end
		local InChessGame = LocalPlayer():GetNWBool("IsInChess",false)
		
		if self:GetPos()~=self.LastSquaresUpdatePos then
			self:RefreshSquares()
		end
		
		-- SUNSET PERF 24/09/2026 : pieces non dessinees au-dela de ~1000 u (jusqu'a 32 DrawModel par plateau et par image) ; joueurs et spectateurs du plateau toujours servis
		local PiecesNear = EyePos():DistToSqr( self:GetPos() ) < CHESS_PIECES_DRAW_DIST_SQR
		-- Draw pieces if in game, spectating, or high enough FPS
		if InChessGame or self.SpectatingTable or (PiecesNear and not (self.LowFPSCheck and self.LowFPSCheck>ctime)) then
			local i=0
			for let,column in pairs( self.Pieces ) do
				for num,square in pairs( column ) do
					if not (square.Team and square.Class) then continue end
					i=(i or 0)+1
					local pos = self:GetSquarePos( let, num )
					
					if square.Moving and square.MoveStart then
						local delta = math.Clamp( (RealTime()-square.MoveStart)/self.MoveTime, 0,1 )
						if delta==1 or (not delta) then
							square.Moving = false
							sound.Play( self.MoveSound, pos )
						else
							local Height = (delta*6)>=3 and (6-(delta*6)) or (delta*6)
							pos = Vector(
								square.MoveFrom[1] + (pos[1]-square.MoveFrom[1])*delta,
								square.MoveFrom[2] + (pos[2]-square.MoveFrom[2])*delta,
								pos[3] + Height
							)
						end
					end
					
					if not IsValid( self.PiecesEnts[i] ) then
						-- SUNSET PERF 29/10/2026 : cree directement avec le modele de la piece (le SetModel
						-- juste dessous n'a plus rien a faire ; le pion blanc n'est plus charge pour rien)
						self.PiecesEnts[i] = ClientsideModel( self.Models[ square.Team .. square.Class ] or self.Models["WhitePawn"] )
						self.PiecesEnts[i]:SetNoDraw( true )
						self.PiecesEnts[i]:EnableMatrix( "RenderMultiply", ChessScale )
					end
					if self.PiecesEnts[i]:GetPos()~=pos then self.PiecesEnts[i]:SetPos( pos ) end
					if self.PiecesEnts[i]:GetModel()~=self.Models[ square.Team .. square.Class ] then
						self.PiecesEnts[i]:SetModel( self.Models[ square.Team .. square.Class ] )
					end
					self.PiecesEnts[i]:DrawModel()
					if self.DrawDouble and self.DrawDouble[ square.Class ] then
						self.PiecesEnts[i]:SetModel( self.Models[ "dama" ] ) --Prevents invisible pieces
						self.PiecesEnts[i]:SetModel( self.Models[ square.Team .. square.Class ] ) 
						self.PiecesEnts[i]:SetPos( pos + Vector(0,0,(self.PiecesEnts[i]:OBBMaxs()[3]-self.PiecesEnts[i]:OBBMins()[3])*0.1225) )
						self.PiecesEnts[i]:DrawModel()
					end
				end
			end
		elseif not PiecesNear then
			-- SUNSET PERF 24/09/2026 : plateau lointain -> pas de dessin, mais on termine les deplacements
			-- comme avant (son joue a la fin du coup), pour ne pas rejouer un vieux son quand on s'approche
			for let,column in pairs( self.Pieces ) do
				for num,square in pairs( column ) do
					if square.Moving and square.MoveStart and square.Team and square.Class then
						local delta = math.Clamp( (RealTime()-square.MoveStart)/self.MoveTime, 0,1 )
						if delta==1 or (not delta) then
							square.Moving = false
							sound.Play( self.MoveSound, self:GetSquarePos( let, num ) )
						end
					end
				end
			end
		end
		self:DrawModel()
		
		-- Remove highlights
		if not InChessGame then
			self.Highlight = nil
			self.Selected = nil
			self.Moves = nil
			
			self.FlipView = false
			
			if not cvars.Bool("chess_debug") then return end
		end
		
		self.Highlight = self.Highlight or {-1,-1}
		self.Selected = self.Selected or {-1,-1}
		self.Moves = self.Moves or {}
		local IsMouseDown = input.IsMouseDown( MOUSE_LEFT )
		local MouseClick = IsMouseDown and (not self.WasMouseDown)
		if ActiveBoard==self then
			self.Highlight[1]=(-1) self.Highlight[2]=(-1)
			local x,y = gui.MouseX(), gui.MouseY()
			
			local Target = ScreenPos + (gui.ScreenToVector( x, y )*10000)
			
			local tr = util.TraceLine( {start=ScreenPos, endpos=Target, filter=self:GetTraceFilter()} )
			
			local pos = self:WorldToLocal( tr.HitPos )
			local x,y = -1,-1
			if pos[2]>self.TopLeft[2] and pos[3]>self.TopLeft[3] then
				for i=0,8 do --Fall off the top
					if pos[2]<(self.TopLeft[2]+(self.RealW*i)) then break end
					y = i
				end
				for i=0,8 do
					if pos[3]<(self.TopLeft[3]+(self.RealH*i)) then break end
					x = i
				end
			end
			self.Highlight = {x,y}
			if self.Highlight[1]==8 then self.Highlight[1] = -1 end
			if self.Highlight[2]==8 then self.Highlight[2] = -1 end
			
			if MouseClick then
				if self.Selected and self:GetTableGrid( self.Moves, x, y ) then
					self:RequestMove( self.Selected[1], self.Selected[2], x, y )
					self:ResetHighlights()
				else
					self:ResetHighlights()
					self.Selected = {x,y}
					self.Moves = self:GetMove( NumToLetter[x+1], 8-y )
				end
			end
		else
			self.Selected[1]=(-1) self.Selected[2]=(-1)
			self.Highlight[1]=(-1) self.Highlight[2]=(-1)
			self.Moves = {}
			
			if not cvars.Bool("chess_debug") then return end
		end
		
		local pos = self:LocalToWorld( self.TopLeft )
		local ang = self:GetUp():Angle()

		local showDebug = ChessDebugBool()
		local showLetters = ChessGridBool()
		cam.Start3D2D( pos, ang, 0.05 )
			for i=0,7 do
				for n=0,7 do
					local xpos = self.SquareW*i
					local ypos = self.SquareH*n
					
					local square = self:GetTableGrid( self.Pieces, i,n )
					if square and IsValid(square.Ent) then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, square.Ent:GetWhite() and ColWhite or ColBlack )
					end
					if self.Highlight[1]==i and self.Highlight[2]==n then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColHover )
					end
					if self:GetTableGrid( self.Moves, i, n ) then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColMove )
					end
					if self.Selected[1]==i and self.Selected[2]==n then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColSel )
					end
					if showDebug then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, Color(255,255,255, 50) )
					end
					
					if showLetters then
						ypos = ypos + self.SquareH - 20
						local str = NumToLetter[i+1]..tostring(8-n)
						draw.SimpleText( str, "ChessTextSmall", xpos+6, ypos+1, PanelCol.Black )
						draw.SimpleText( str, "ChessTextSmall", xpos+5, ypos,   PanelCol.White )
					end
				end
			end
		cam.End3D2D()
		
		self.WasMouseDown = input.IsMouseDown( MOUSE_LEFT )
	end
	
	-- AI difficulty popup (global so both the playing HUD and the spectator HUD can open it)
	function Chess_OpenAIMenu( board )
		if not IsValid(board) then return end
		if IsValid(Chess_AIMenu) then Chess_AIMenu:Remove() end

		local W = 260
		local nButtons = board.IsDraughts and 1 or 3 -- draughts: Facile only (look-ahead AI is chess-only)
		local frame = vgui.Create( "DFrame" )
		Chess_AIMenu = frame
		frame:SetSize( W, 56 + nButtons*38 + 34 )
		frame:SetPos( (ScrW()-W)/2, (ScrH()/2)-180 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDraggable( false )
		frame:SetDeleteOnClose( true )
		frame:DockPadding( 10, 56, 10, 10 )
		frame.Paint = function( s, w, h )
			draw.RoundedBox( 10, 0, 0, w, h, HUDCol.Bg )
			draw.SimpleText( "Jouer contre l'IA", "ChessHUDName",  10, 8,  HUDCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			draw.SimpleText( "Choisis la difficulté", "ChessHUDLabel", 10, 34, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		end

		local function diffBtn( text, enabled, diff )
			local b = vgui.Create( "DButton", frame )
			b:Dock( TOP )
			b:SetTall( 30 )
			b:DockMargin( 0, 0, 0, 8 )
			b:SetText( text )
			board:StyleHUDButton( b )
			b:SetEnabled( enabled )
			if enabled then
				b.DoClick = function()
					net.Start( "Chess RequestAI" )
						net.WriteEntity( board )
						net.WriteUInt( diff, 4 )
					net.SendToServer()
					frame:Remove()
				end
			end
			return b
		end

		-- Draughts only gets Facile (the look-ahead AI is chess-only for now)
		diffBtn( "Facile", true, 1 )
		if not board.IsDraughts then
			diffBtn( "Moyen", true, 2 )
			diffBtn( "Difficile", true, 3 )
		end

		local close = vgui.Create( "DButton", frame )
		close:Dock( BOTTOM )
		close:SetTall( 24 )
		close:SetText( "Annuler" )
		board:StyleHUDButton( close, true )
		close.DoClick = function() frame:Remove() end

		-- Mouse-only menu (difficulty buttons). Release the keyboard so it can't block push-to-talk voice.
		frame:MakePopup()
		frame:SetKeyboardInputEnabled( false )
	end

	-- Start Spectating --
	function ENT:GetSpectateUse(ply,key)
		if ply~=LocalPlayer() then return end
		if key~=IN_USE then return end
		if input.IsMouseDown( MOUSE_LEFT ) then return end
		
		if CurTime()<(self.Spec_LastPoll or 0)+1 then return end
		self.Spec_LastPoll = CurTime()
		
		if ply==self:GetWhitePlayer() or ply==self:GetBlackPlayer() then
			EndSpec(self)
			return
		end
		
		local tr = util.TraceLine( {start=ply:EyePos(), endpos=ply:EyePos()+(ply:GetAimVector()*150), filter=ply} )
		if not (tr.Hit and IsValid(tr.Entity)) then EndSpec(self) return end
		if (tr.Entity~=self:GetTableEnt()) then EndSpec(self) return end
		
		if not self.SpectatingTable then
			chat.AddText( HatsChat and {"LINEICON", Icon=Material( "icon16/controller.png" )} or "", Color(150,255,150), "Vous observez désormais cette partie." )
		end
		self.SpectatingTable = true
		ply.Chess_Spectating = self
		
		local board = self
		local W = 244
		local PAD = 10

		local frame = vgui.Create( "DFrame" )
		frame:SetWide( W )
		frame:SetTall( PAD*2 + (46+8) + (52+8) + (64+10) + 5*30 + 4*6 )
		frame:SetPos( ScrW()-W-24, math.max( 150, math.floor(ScrH()*0.24) ) )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDraggable( false )
		frame:SetDeleteOnClose( true )
		frame:DockPadding( PAD, PAD, PAD, PAD )
		frame.Paint = function( s, w, h )
			if not (IsValid(board) and board.SpectatingTable) then
				s:Remove()
				gui.EnableScreenClicker( false )
				return
			end
			draw.RoundedBox( 10, 0, 0, w, h, HUDCol.Bg )
		end

		-- Header --
		local header = vgui.Create( "DPanel", frame )
		header:Dock( TOP )
		header:SetTall( 46 )
		header:DockMargin( 0, 0, 0, 8 )
		header.Paint = function( s, w, h )
			draw.SimpleText( (board.PrintName or "Échecs").." - "..(board.HUDServerName or ""), "ChessHUDTitle", 0, 2, HUDCol.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			draw.SimpleText( "Mode spectateur", "ChessHUDName", 0, 16, HUDCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			surface.SetDrawColor( 255, 255, 255, 18 )
			surface.DrawRect( 0, h-1, w, 1 )
		end

		-- "État" (whose turn) --
		local info = vgui.Create( "DPanel", frame )
		info:Dock( TOP )
		info:SetTall( 52 )
		info:DockMargin( 0, 0, 0, 8 )
		info.Paint = function( s, w, h )
			draw.RoundedBox( 6, 0, 0, w, h, HUDCol.Section )
			draw.SimpleText( "ÉTAT", "ChessHUDLabel", 8, 6, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			local st = IsValid(board) and board:GetChessState()
			local str, col = "—", HUDCol.Sub
			if st then
				str = (st==CHESS_WAGER and "Mises") or (st==CHESS_INACTIVE and "En attente")
					or ((st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO) and "Blanc")
					or ((st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO) and "Noir") or "—"
				col = ((st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO) and HUDCol.White)
					or ((st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO) and HUDCol.Black) or HUDCol.Sub
			end
			draw.SimpleText( str, "ChessHUDBig", w/2, h/2+7, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		-- Clocks --
		local clocks = vgui.Create( "DPanel", frame )
		clocks:Dock( TOP )
		clocks:SetTall( 64 )
		clocks:DockMargin( 0, 0, 0, 10 )
		clocks.Paint = function( s, w, h )
			if not IsValid(board) then return end
			local st = board:GetChessState()
			local wAct = (st==CHESS_WHITEMOVE or st==CHESS_WHITEPROMO)
			local bAct = (st==CHESS_BLACKMOVE or st==CHESS_BLACKPROMO)
			local rh = (h-6)/2
			draw.RoundedBox( 6, 0, 0, w, rh, wAct and HUDCol.SectionA or HUDCol.Section )
			draw.SimpleText( "Blanc", "ChessHUDLabel", 10, rh/2, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(board:GetWhiteTime() or 600,1), "%02i:%02i" ), "ChessHUDBig", w-10, rh/2, wAct and HUDCol.Accent or HUDCol.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			local by = rh+6
			draw.RoundedBox( 6, 0, by, w, rh, bAct and HUDCol.SectionA or HUDCol.Section )
			draw.SimpleText( "Noir", "ChessHUDLabel", 10, by+rh/2, HUDCol.Sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(board:GetBlackTime() or 600,1), "%02i:%02i" ), "ChessHUDBig", w-10, by+rh/2, bAct and HUDCol.Accent or HUDCol.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end

		-- Buttons --
		local function spbtn( text, danger )
			local b = vgui.Create( "DButton", frame )
			b:Dock( TOP )
			b:SetTall( 30 )
			b:DockMargin( 0, 0, 0, 6 )
			b:SetText( text )
			board:StyleHUDButton( b, danger )
			return b
		end

		local JoinWhite = spbtn( "Jouer Blanc" )
		JoinWhite.DoClick = function( s )
			net.Start( "Chess RequestSeat" ) net.WriteEntity( board ) net.WriteBool( true ) net.SendToServer()
		end
		JoinWhite.Think = function( s )
			if not IsValid(board) then return end
			if board:GetPlaying() then s:SetEnabled(false) s:SetText("Jeu en cours")
			elseif IsValid(board:GetWhitePlayer()) then s:SetEnabled(false) s:SetText("Blanc occupé")
			else s:SetEnabled(true) s:SetText("Jouer Blanc") end
		end

		local JoinBlack = spbtn( "Jouer Noir" )
		JoinBlack.DoClick = function( s )
			net.Start( "Chess RequestSeat" ) net.WriteEntity( board ) net.WriteBool( false ) net.SendToServer()
		end
		JoinBlack.Think = function( s )
			if not IsValid(board) then return end
			if board:GetPlaying() then s:SetEnabled(false) s:SetText("Jeu en cours")
			elseif IsValid(board:GetBlackPlayer()) then s:SetEnabled(false) s:SetText("Noir occupé")
			else s:SetEnabled(true) s:SetText("Jouer Noir") end
		end

		local PlayAI = spbtn( "Jouer contre l'IA" )
		PlayAI.DoClick = function( s )
			Chess_OpenAIMenu( board )
		end
		PlayAI.Think = function( s )
			if not IsValid(board) then return end
			local busy = board:GetPlaying() or IsValid(board:GetWhitePlayer()) or IsValid(board:GetBlackPlayer())
			s:SetEnabled( not busy )
			s:SetText( board:GetPlaying() and "Jeu en cours" or (busy and "Table occupée") or "Jouer contre l'IA" )
		end

		local DermaMode = spbtn( "Mode 2D" )
		DermaMode.DoClick = function( s )
			if IsValid(Chess_2DDermaPanel) then Chess_2DDermaPanel:Remove() else Chess_Open2DBoard( board ) end
		end

		local StopSpec = spbtn( "Arrêter d'observer", true )
		StopSpec:DockMargin( 0, 0, 0, 0 )
		StopSpec.DoClick = function( s )
			EndSpec( board )
		end
	end
	
	-- Render Stuff --
	local function CleanupPlayerDraw(ply)
		if ply.Chess_OldCol then
			ply:SetColor( ply.Chess_OldCol )
			ply.Chess_OldCol = nil
		end
		if ply.Chess_OldRenderMode then
			ply:SetRenderMode( ply.Chess_OldRenderMode )
			ply.Chess_OldRenderMode = nil
		end
	end
	-- Single shared hook instead of one PrePlayerDraw per board (which ran for every drawn player, every frame, per board).
	-- Same behaviour: while the local player is in a game, any player who is in a chess game is drawn semi-transparent.
	hook.Add( "PrePlayerDraw", "Chess GlobalPlayerDim", function( ply )
		if not IsValid(ply) then return end

		local client = LocalPlayer()
		if not (IsValid(client) and client:GetNWBool( "IsInChess", false )) then
			if ply.Chess_OldCol~=nil or ply.Chess_OldRenderMode~=nil then CleanupPlayerDraw(ply) end
			return
		end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end

		local c = ply:GetColor()
		ply.Chess_OldCol = ply.Chess_OldCol or c
		ply.Chess_OldRenderMode = ply.Chess_OldRenderMode or ply:GetRenderMode()

		ply:SetColor( Color(c.r, c.g, c.b, 50) )
		ply:SetRenderMode( RENDERMODE_TRANSALPHA )
	end)
	
	-- net.Receive( "Chess DrawOffer", function()
		-- if IsValid( ChessPanel ) and IsValid( ChessPanel.OfferDraw ) then
			-- ChessPanel.OfferDraw:SetText( "Accepter la nulle" )
		-- end
	-- end)
	net.Receive( "Chess GameOver", function() -- Now used for all messages
		local tbl = net.ReadTable()
		local emote = net.ReadString()
		if HatsChat then
			local Mat
			if emote and emote~="" then
				Mat = Material(emote)
			end
			if (not Mat) then
				Mat = Material( "icon16/controller.png" )
			end
			if not Mat:IsError() then
				table.insert(tbl, 1, {"LINEICON", Icon=Mat} )
			end
		end
		chat.AddText( unpack( tbl ) )
	end)
	net.Receive( "Chess PromotionSelection", function()
		local File = net.ReadInt( 5 )
		local Frame = vgui.Create( "DFrame" )
		Frame:SetSize( 100, 225 )
		Frame:SetPos( (ScrW()/2) - 50, (ScrH()/2)-112 )
		Frame:SetDraggable( false )
		Frame:ShowCloseButton( false )
		Frame:DockMargin( 5,5,5,5 )
		Frame:DockPadding( 5,5,5,5 )
		-- Mouse-only prompt (you click a piece). Keep MakePopup for the cursor, but release the keyboard so
		-- it doesn't hold this player's push-to-talk voice hostage while the prompt is up.
		Frame:MakePopup()
		Frame:SetKeyboardInputEnabled( false )
		Frame:SetTitle( "" )
		Frame.Paint = function( s,w,h )
			draw.RoundedBox( 4, 0, 0, w, h, Color(0,0,0,150) )
		end
		
		local Queen = vgui.Create( "DButton", Frame )
		Queen.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Queen" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Queen:SetText( "Dame" )
		Queen:Dock( TOP )
		Queen:SetSize( 90, 50 )
		Queen:DockMargin( 0,0,0,0 )
		
		local Rook = vgui.Create( "DButton", Frame )
		Rook.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Rook" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Rook:SetText( "Tour" )
		Rook:Dock( TOP )
		Rook:SetSize( 90, 50 )
		Rook:DockMargin( 0,5,0,0 )
		
		local Bishop = vgui.Create( "DButton", Frame )
		Bishop.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Bishop" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Bishop:SetText( "Fou" )
		Bishop:Dock( TOP )
		Bishop:SetSize( 90, 50 )
		Bishop:DockMargin( 0,5,0,0 )
		
		local Knight = vgui.Create( "DButton", Frame )
		Knight.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Knight" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Knight:SetText( "Cavalier" )
		Knight:Dock( TOP )
		Knight:SetSize( 90, 50 )
		Knight:DockMargin( 0,5,0,0 )
	end)
	
	net.Receive( "Chess Update", function()
		local board = net.ReadEntity()
		local pieces = net.ReadTable()
		
		local Move1 = net.ReadTable()
		local Move2 = net.ReadTable()
		
		if IsValid(board) and pieces then
			board.Pieces = pieces
			if Move1.To then
				if Move1.From then
					board.Pieces[Move1.To[1]][Move1.To[2]].Moving = true
					board.Pieces[Move1.To[1]][Move1.To[2]].MoveStart = RealTime()
					board.Pieces[Move1.To[1]][Move1.To[2]].MoveFrom = board:GetSquarePos( Move1.From[1],Move1.From[2] )
				else
					sound.Play( board.MoveSound, board:GetSquarePos( Move1.To[1],Move1.To[2]) or board:GetPos() )
				end
			end
			if Move2.To then
				if Move2.From then
					board.Pieces[Move2.To[1]][Move2.To[2]].Moving = true
					board.Pieces[Move2.To[1]][Move2.To[2]].MoveStart = RealTime()
					board.Pieces[Move2.To[1]][Move2.To[2]].MoveFrom = board:GetSquarePos( Move2.From[1],Move2.From[2] )
				else
					sound.Play( board.MoveSound, board:GetSquarePos( Move2.To[1],Move2.To[2]) or board:GetPos()  )
				end
			end
			
			if Move1.To and board.Pieces and board.Pieces[Move1.To[1]] and board.Pieces[Move1.To[1]][Move1.To[2]] then
				board.IsInCheck = board:CheckForCheck( board.Pieces, Move1.To and board.Pieces[Move1.To[1]][Move1.To[2]].Team~="White" )
			else
				board.IsInCheck = false
			end
		end
	end)
end
if SERVER then
	-- Per-player rate limiting for incoming net messages.
	-- Without this, a single malicious client can spam move requests; each one runs the (heavy) move/check generation.
	local ChessNetCooldown = {}
	local function ChessRateLimit( ply, msg, delay )
		local bucket = ChessNetCooldown[ply]
		if not bucket then bucket = {} ChessNetCooldown[ply] = bucket end

		local t = CurTime()
		if (bucket[msg] or 0) > t then return false end
		bucket[msg] = t + delay
		return true
	end
	hook.Add( "PlayerDisconnected", "Chess RateLimit Cleanup", function( ply ) ChessNetCooldown[ply] = nil end )

	-- Returns true if the player still has the funds for a wager. Used to re-check BOTH players when a wager locks in,
	-- otherwise the player who set the wager could spend their money before the opponent matches (money dupe / negative balance).
	local function ChessHasFunds( p, amount, isPointshop )
		if not IsValid(p) then return false end
		if isPointshop then return p:PS_HasPoints( amount ) end
		return (p:getDarkRPVar( "money" ) or 0) >= amount
	end

	-- Send the current board state to a single requesting player (re-sync after being out of PVS)
	net.Receive( "Chess RequestSync", function( len, ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "sync", 0.5 ) then return end

		local board = net.ReadEntity()
		if not (IsValid(board) and board.IsChessBoard) then return end
		if ply:GetPos():DistToSqr( board:GetPos() ) > 4000000 then return end -- ~2000u, generous PVS guard

		net.Start( "Chess Update" )
			board:WriteState()
		net.Send( ply )
	end)

	net.Receive( "Chess ClientRequestMove", function(len, ply)
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "move", 0.1 ) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		if (not cvars.Bool( "chess_debug" )) and ((IsWhite and board:GetChessState()~=CHESS_WHITEMOVE) or ((not IsWhite) and board:GetChessState()~=CHESS_BLACKMOVE)) then return end
		
		local StartLet, StartNum =	NumToLetter[math.Clamp(net.ReadInt(5),1,8)], math.Clamp(net.ReadInt(5),1,8)
		local EndLet, EndNum =		NumToLetter[math.Clamp(net.ReadInt(5),1,8)], math.Clamp(net.ReadInt(5),1,8)
		
		local StartSquare = board:GetSquare( StartLet, StartNum )
		if not StartSquare then return end
		
		if (not cvars.Bool( "chess_debug" )) and ((IsWhite and board:SquareTeam(StartSquare)~="White") or ((not IsWhite) and board:SquareTeam(StartSquare)~="Black")) then return end
		
		if IsWhite and board:GetDrawOffer()==PLAYER_WHITE then
			board:SetDrawOffer( PLAYER_NONE )
		elseif (not IsWhite) and board:GetDrawOffer()==PLAYER_BLACK then
			board:SetDrawOffer( PLAYER_NONE )
		end
		
		board:DoMove( StartLet, StartNum, EndLet, EndNum )
	end)
	
	net.Receive( "Chess DrawOffer", function( len,ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "drawoffer", 0.5 ) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		if board:GetDrawOffer()==(IsWhite and PLAYER_BLACK or PLAYER_WHITE) then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )
			
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			board:EndGame()
			net.Start( "Chess GameOver" )
				net.WriteTable( {Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly), " et ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly), " ont convenu d'une nulle."} )
				net.WriteString( "icon16/medal_silver_1.png" )
			board:SendAnnounce()
		else
			board:SetDrawOffer( IsWhite and PLAYER_WHITE or PLAYER_BLACK )
			-- board.DrawOffer = IsWhite and "White" or "Black"
			-- net.Start( "Chess DrawOffer" )
			-- net.Send( board:GetPlayer( IsWhite and "Black" or "White" ) )
		end
	end)
	net.Receive( "Chess ClientCallDraw", function( len,ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "calldraw", 0.5 ) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		local DrawType = net.ReadUInt( 2 )
		if DrawType==CHESS_DRAW_50 then
			if not cvars.Bool("chess_limitmoves") then ply:ChatPrint( "Cette option est désactivée sur ce serveur." ) return end
			if board:GetMoveCount()<50 then ply:ChatPrint( "Cette option est disponible après 50 coups sans prise ni mouvement de pion." ) return end
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )
			
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			board:EndGame()
			net.Start( "Chess GameOver" )
				if IsWhite then
					net.WriteTable( {Color(150,255,150), "50 coups ! ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly), " a réclamé la nulle contre ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly),"!"} )
				else
					net.WriteTable( {Color(150,255,150), "50 coups ! ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly), " a réclamé la nulle contre ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly),"!"} )
				end
				net.WriteString( "icon16/medal_bronze_1.png" )
			board:SendAnnounce()
		elseif DrawType==CHESS_DRAW_3 then
			if not board:GetRepetition() then ply:ChatPrint( "Cette option est disponible lorsque la position se répète trois fois." ) return end
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )
			
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			board:EndGame()
			net.Start( "Chess GameOver" )
				if IsWhite then
					net.WriteTable( {Color(150,255,150), "Triple répétition ! ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly), " a réclamé la nulle contre ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly),"!"} )
				else
					net.WriteTable( {Color(150,255,150), "Triple répétition ! ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly), " a réclamé la nulle contre ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly),"!"} )
				end
				net.WriteString( "icon16/medal_bronze_1.png" )
			board:SendAnnounce()
		end
	end)
	net.Receive( "Chess ClientWager", function( len,ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "wager", 0.25 ) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		if board:GetChessState()~=CHESS_WAGER then return end
		
		local wager = net.ReadUInt( 24 )
		if (not wager) or wager<0 then return end

		local maxWager = (GetConVar("chess_max_wager") and GetConVar("chess_max_wager"):GetInt()) or 100000
		if wager > maxWager then wager = maxWager end -- authoritative cap

		if board:GetPSWager() then
			if not ply:PS_HasPoints( wager ) then return end
		else
			if wager>(ply:getDarkRPVar( "money" ) or 0) then return end
		end
		
		if IsWhite then
			if board:GetBlackWager()>=0 and wager==board:GetBlackWager() then
				-- Re-check BOTH players can still afford it before locking the wager in (anti money-dupe).
				local matchPS = board:GetPSWager()
				if not (ChessHasFunds(ply, wager, matchPS) and ChessHasFunds(board:GetPlayer("Black"), wager, matchPS)) then
					board:SetWhiteWager( -1 ) board:SetBlackWager( -1 )
					ply:ChatPrint( "Mise annulée : fonds insuffisants." )
					return
				end

				board:SetPlaying( true )
				board:SetChessState( board.StartState )

				local PlyName = ply:Nick() or "[N/A]"
				local OtherPly = board:GetPlayer( "Black" )
				local OtherName = IsValid(OtherPly) and OtherPly:Nick() or "[N/A]"
				net.Start( "Chess GameOver" )
					if IsWhite then
						net.WriteTable( {Color(255,255,255), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(100,100,100), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
					else
						net.WriteTable( {Color(100,100,100), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(255,255,255), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
					end
				board:SendAnnounce()
				
				board.WagerValue = wager
				
				if board:GetPSWager() then
					OtherPly:PS_TakePoints( board.WagerValue )
					ply:PS_TakePoints( board.WagerValue )
				else
					if OtherPly.addMoney then OtherPly:addMoney( -board.WagerValue ) else OtherPly:SetDarkRPVar( "money", (OtherPly:getDarkRPVar( "money" ) or 0) - board.WagerValue ) end
					if ply.addMoney then ply:addMoney( -board.WagerValue ) else ply:SetDarkRPVar( "money", (ply:getDarkRPVar( "money" ) or 0) - board.WagerValue ) end
				end
			else
				board:SetWhiteWager( wager )
			end
		else
			if board:GetWhiteWager()>=0 and wager==board:GetWhiteWager() then
				-- Re-check BOTH players can still afford it before locking the wager in (anti money-dupe).
				local matchPS = board:GetPSWager()
				if not (ChessHasFunds(ply, wager, matchPS) and ChessHasFunds(board:GetPlayer("White"), wager, matchPS)) then
					board:SetWhiteWager( -1 ) board:SetBlackWager( -1 )
					ply:ChatPrint( "Mise annulée : fonds insuffisants." )
					return
				end

				board:SetPlaying( true )
				board:SetChessState( board.StartState )

				local PlyName = ply:Nick() or "[N/A]"
				local OtherPly = board:GetPlayer( "White" )
				local OtherName = IsValid(OtherPly) and OtherPly:Nick() or "[N/A]"
				net.Start( "Chess GameOver" )
					if IsWhite then
						net.WriteTable( {Color(255,255,255), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(100,100,100), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
					else
						net.WriteTable( {Color(100,100,100), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(255,255,255), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
					end
				board:SendAnnounce()
				
				board.WagerValue = wager
				
				if board:GetPSWager() then
					OtherPly:PS_TakePoints( board.WagerValue )
					ply:PS_TakePoints( board.WagerValue )
				else
					if OtherPly.addMoney then OtherPly:addMoney( -board.WagerValue ) else OtherPly:SetDarkRPVar( "money", (OtherPly:getDarkRPVar( "money" ) or 0) - board.WagerValue ) end
					if ply.addMoney then ply:addMoney( -board.WagerValue ) else ply:SetDarkRPVar( "money", (ply:getDarkRPVar( "money" ) or 0) - board.WagerValue ) end
				end
			else
				board:SetBlackWager( wager )
			end
		end
	end)
	
	local PromotionClass = {["Queen"] = true, ["Bishop"] = true, ["Rook"] = true, ["Knight"] = true}
	net.Receive( "Chess PromotionSelection", function( len, ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "promote", 0.25 ) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		if (IsWhite and board:GetChessState()~=CHESS_WHITEPROMO) or ((not IsWhite) and board:GetChessState()~=CHESS_BLACKPROMO) then return end
		
		local GridNum = (IsWhite and 8) or 1
		
		local Class = net.ReadString()
		local GridLetter = NumToLetter[net.ReadInt(5)]
		if not (GridLetter and Class) then return end
		if not PromotionClass[Class] then return end
		
		local square = board:GetSquare( GridLetter, GridNum )
		if not square then return end
		if (IsWhite and board:SquareTeam( square )~="White") or ((not IsWhite) and board:SquareTeam( square )~="Black") then return end
		if square.Class~="Pawn" then return end
		
		if IsValid(square.Ent) then square.Ent:SetGridNum(-1) square.Ent:Remove() end
		
		square.Class = Class
		
		board:Update( {To={GridLet,GridNum}} )
		
		local IsCheck = board:CheckForCheck( board.Pieces, square.Team~="White" )
		local Checkmate = board:IsCheckmate( square.Team~="White" )
		if IsCheck and Checkmate then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )
			
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			board:EndGame( square.Team )
			net.Start( "Chess GameOver" )
				if square.Team=="White" then
					net.WriteTable( {Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly), " a maté ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly),"!"} )
				else
					net.WriteTable( {Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly), " a maté ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly),"!"} )
				end
				net.WriteString( "icon16/medal_gold_2.png" )
			board:SendAnnounce()
		elseif Checkmate then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )
			
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Blanc anonyme]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Noir anonyme]"
			board:EndGame()
			net.Start( "Chess GameOver" )
				net.WriteTable( {Color(150,255,150), "Pat ! ", Color(255,255,255), WhiteName, Color(150,255,150), board:GetElo(WhitePly), " fait nulle avec ", Color(100,100,100), BlackName, Color(150,255,150), board:GetElo(BlackPly),"!"} )
				net.WriteString( "icon16/medal_silver_1.png" )
			board:SendAnnounce()
		else
			board:SetChessState( IsWhite and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
		end
	end)
	
	----------------
	-- Start Game --
	----------------
	
	local function GameStart( ply, board )
		local IsWhite = (ply==board:GetWhitePlayer())
		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
		
		if (board:GetPlaying() or not IsValid(OtherPly)) and not cvars.Bool( "chess_debug" ) then return end
		
		board:ResetBoard()
		local IsDarkRP = gmod.GetGamemode().Name=="DarkRP"
		if (not cvars.Bool( "chess_debug" )) and IsDarkRP and cvars.Bool( "chess_darkrp_wager" ) and cvars.Bool( "chess_wagers" ) then
			board:SetPlaying( false )
			board:SetChessState( CHESS_WAGER )
			board:SetPSWager( false )
			
			if IsValid(OtherPly) and OtherPly:IsBot() then if IsWhite then board:SetBlackWager(0) else board:SetWhiteWager(0) end end
			if IsValid(ply) and ply:IsBot() then if IsWhite then board:SetWhiteWager(0) else board:SetBlackWager(0) end end
		elseif (not cvars.Bool( "chess_debug" )) and cvars.Bool( "chess_wagers" ) and PS and PS.Items then
			board:SetPlaying( false )
			board:SetPSWager( true )
			board:SetChessState( CHESS_WAGER )
			
			if IsValid(OtherPly) and OtherPly:IsBot() then if IsWhite then board:SetBlackWager(0) else board:SetWhiteWager(0) end end
			if IsValid(ply) and ply:IsBot() then if IsWhite then board:SetWhiteWager(0) else board:SetBlackWager(0) end end
		else
			board:SetPlaying( true )
			board:SetChessState( board.StartState )
			board:SetPSWager( false )
			board.WagerValue = nil
			
			local PlyName = ply:Nick() or "[N/A]"
			local OtherName = IsValid(OtherPly) and OtherPly:Nick() or "[N/A]"
			net.Start( "Chess GameOver" )
				if IsWhite then
					net.WriteTable( {Color(255,255,255), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(100,100,100), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
				else
					net.WriteTable( {Color(100,100,100), PlyName, Color(150,255,150), board:GetElo(ply), " a défié ", Color(255,255,255), OtherName, Color(150,255,150), board:GetElo(OtherPly)," "..board:GameName().." !"} )
				end
			board:SendAnnounce()
		end
	end
	
	-- Block physically getting into a chess seat while a game is running (e.g. the empty AI seat).
	-- This blocks the USE-key entry at the door; legitimate server-side seating happens before the game starts.
	hook.Add( "CanPlayerEnterVehicle", "Chess BlockSeatHijack", function( ply, vehicle, role )
		if not (IsValid(vehicle) and vehicle:GetNWBool("IsChessSeat", false)) then return end
		local board = vehicle:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then return end
		if board:GetPlaying() then
			local IsWhite = (vehicle==board.WhiteSeat)
			local owner = IsWhite and board:GetWhitePlayer() or board:GetBlackPlayer()
			if ply ~= owner then return false end
		end
	end)

	hook.Add( "PlayerEnteredVehicle", "Chess PlayerEnter BeginGame", function( ply, seat )
		if not seat:GetNWBool("IsChessSeat", false) then return end

		local board = seat:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then return end

		ply.CanExitChess = false
		ply:GodEnable()
		
		ply:SetNWBool( "IsInChess", true )
		ply:SetNWEntity( "ActiveChessBoard", board )
		
		local IsWhite = (seat==board.WhiteSeat)
		if (not IsWhite) and seat~=board.BlackSeat then return end
		if IsWhite then board:SetWhitePlayer( ply ) else board:SetBlackPlayer( ply ) end
		
		GameStart( ply, board )
	end)
	net.Receive( "Chess RequestSeat", function(l,ply)
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "seat", 0.5 ) then return end

		local board = net.ReadEntity()
		local IsWhite = net.ReadBool()
		if not (IsValid(board) and board.IsChessBoard) then return end
		
		if ply:GetPos():DistToSqr(board:GetPos()) > 20000 then
			ply:ChatPrint( "Trop loin." )
			return
		end

		if board:GetPlaying() then -- a game (incl. vs AI) is running -> can't sit down
			ply:ChatPrint( "Jeu en cours." )
			return
		end

		if ply:GetNWBool("IsInChess", false) then -- Already in a game?
			local onBoard = ply:GetNWEntity( "ActiveChessBoard", nil )
			if IsValid(onBoard) and (ply==onBoard:GetWhitePlayer() or ply==onBoard:GetBlackPlayer()) then
				ply:ChatPrint( "Vous êtes déjà à une table." )
				return
			end
		end
		
		local seat
		if IsWhite then
			if IsValid( board:GetWhitePlayer() ) then
				ply:ChatPrint( "Cette place est occupée." )
				return
			end
			
			seat = board.WhiteSeat
			board:SetWhitePlayer( ply )
			
			if board:GetBlackPlayer()==ply then board:SetBlackPlayer( NULL ) end
		else
			if IsValid( board:GetBlackPlayer() ) then
				ply:ChatPrint( "Cette place est occupée." )
				return
			end
			
			seat = board.BlackSeat
			board:SetBlackPlayer( ply )
			
			if board:GetWhitePlayer()==ply then board:SetWhitePlayer( NULL ) end
		end
		
		ply:SetNWBool( "IsInChess", true )
		ply:SetNWEntity( "ActiveChessBoard", board )
		
		if IsValid(seat) then
			local driver = seat:GetDriver()
			if IsValid(driver) and driver~=ply then
				driver.CanExitChess = true
				ply:ExitVehicle()
			end
			
			ply:EnterVehicle( seat )
		end
		
		GameStart( ply, board )
	end)

	net.Receive( "Chess RequestAI", function( l, ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "ai", 1 ) then return end

		local board = net.ReadEntity()
		local diff  = net.ReadUInt( 4 )
		if not (IsValid(board) and board.IsChessBoard) then return end
		if diff < 1 or diff > 3 then return end

		if ply:GetPos():DistToSqr(board:GetPos()) > 20000 then ply:ChatPrint( "Trop loin." ) return end
		if board:GetPlaying() then ply:ChatPrint( "Cette table est occupée." ) return end
		-- During the wager phase GetPlaying() is false but two humans are negotiating; reject AI here
		-- so a stray/late request can't slip in and convert their game into an AI game.
		if board:GetChessState()==CHESS_WAGER then ply:ChatPrint( "Cette table est occupée." ) return end

		-- Where is the player? (already sitting, or about to sit as White)
		local mySide
		if ply == board:GetWhitePlayer() then mySide = "White"
		elseif ply == board:GetBlackPlayer() then mySide = "Black" end

		if mySide then
			-- Already seated: the other side must be free of a human
			local other = (mySide=="White") and board:GetBlackPlayer() or board:GetWhitePlayer()
			if IsValid(other) then ply:ChatPrint( "Un joueur occupe déjà l'autre côté." ) return end
		else
			-- Not seated: take White; both seats must be free
			if ply:GetNWBool("IsInChess", false) then ply:ChatPrint( "Vous êtes déjà à une table." ) return end
			if IsValid(board:GetWhitePlayer()) or IsValid(board:GetBlackPlayer()) then ply:ChatPrint( "Cette table est occupée." ) return end
			mySide = "White"
			board:SetWhitePlayer( ply )
			ply:SetNWBool( "IsInChess", true )
			ply:SetNWEntity( "ActiveChessBoard", board )
			if IsValid(board.WhiteSeat) then ply:EnterVehicle( board.WhiteSeat ) end -- hook -> GameStart no-ops (no opponent)
		end

		local aiSide = (mySide=="White") and "Black" or "White"
		if aiSide=="White" then board:SetWhitePlayer( NULL ) else board:SetBlackPlayer( NULL ) end -- no player on the AI side

		-- Start the game directly (no wager vs AI).
		-- ResetBoard() clears AI state, so assign AISide AFTER it, otherwise the AI would never move.
		board:ResetBoard()
		board.AISide       = aiSide
		board.AIDifficulty = diff
		board.AIPending    = nil
		board:SetPlaying( true )
		board:SetChessState( board.StartState )

		local names = { [1]="Facile", [2]="Moyen", [3]="Difficile" }
		net.Start( "Chess GameOver" )
			net.WriteTable( {Color(255,255,255), ply:Nick(), Color(150,255,150), board:GetElo(ply), " affronte l'IA ("..(names[diff] or "Facile")..")."} )
			net.WriteString( "icon16/computer.png" )
		board:SendAnnounce()
	end)

	--------------
	-- End Game --
	--------------
	
	hook.Add( "CanExitVehicle", "Chess CanExitVehicle Anti-minge", function( seat, ply )
		if not (IsValid(ply) and IsValid(seat)) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		if not seat:GetNWBool("IsChessSeat", false) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		if board:GetPlaying() and (not ply.CanExitChess) then return false end
	end)
	local function LeaveGame( ply, seat, board )
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", NULL )
		
		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
		
		board:SetChessState( CHESS_INACTIVE )
		if not board:GetPlaying() then
			if IsWhite then
				board:SetWhitePlayer( NULL )
			else
				board:SetBlackPlayer( NULL )
			end
			return
		end
		board:SetPlaying( false )
		
		local PlyName = IsValid(ply) and ply:Nick() or "[N/A]"
		local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Noir anonyme]" or "[Blanc anonyme]")
		
		board:EndGame( IsWhite and "Black" or "White", true )
		net.Start( "Chess GameOver" )
			if IsWhite then
				net.WriteTable( {Color(255,255,255), PlyName, Color(150,255,150), board:GetElo(ply), " a abandonné face à ", Color(100,100,100), OtherName, Color(150,255,150), board:GetElo(OtherPly),"!"} )
			else
				net.WriteTable( {Color(100,100,100), PlyName, Color(150,255,150), board:GetElo(ply), " a abandonné face à ", Color(255,255,255), OtherName, Color(150,255,150), board:GetElo(OtherPly),"!"} )
			end
			net.WriteString( "icon16/medal_bronze_3.png" )
		board:SendAnnounce()
		
		board:SetChessState( CHESS_INACTIVE )
		board:SetPlaying( false )
		
		if IsValid(OtherPly) then
			OtherPly:ExitVehicle()
			
			OtherPly:SetNWBool( "IsInChess", false )
			OtherPly:SetNWEntity( "ActiveChessBoard", NULL )
		end
	end
	hook.Add( "PlayerLeaveVehicle", "Chess PlayerLeave ResignGame", function( ply, seat )
		if not (IsValid(ply) and IsValid(seat)) then return end
		if not seat:GetNWBool("IsChessSeat", false) then return end
		
		ply:SetPos( seat:GetPos() - (seat:GetForward()*10) )
		--ply:SetAngles( seat:GetAngles() ) --Doesn't work?
		ply:GodDisable()
		
		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", nil )
		
		local board = seat:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then return end
		
		-- During a game the player can't leave on their own (+use is blocked above), so reaching here means
		-- they were force-ejected — i.e. staff bringing/ejecting them. Treat it as a forfeit (opponent wins,
		-- the table frees) and let them go where they were sent, instead of ever snapping them back onto the
		-- chair. (This replaces the old "re-seat" anti-minge, which is what blocked staff from removing them.)
		LeaveGame( ply, seat, board )
	end)
	net.Receive( "Chess ClientResign", function( len,ply )
		if not IsValid(ply) then return end
		if not ChessRateLimit( ply, "resign", 0.5 ) then return end
		if not ply:GetNWBool( "IsInChess", false ) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard" )
		if not IsValid(board) then return end
		
		LeaveGame( ply, seat, board )
		
		local seat = ply:GetVehicle()
		if IsValid(seat) then
			ply.CanExitChess = true
			ply:ExitVehicle()
		end
	end)
	
	hook.Add( "PlayerDisconnected", "Chess PlayerDisconnect ResignGame", function( ply )
		if not (IsValid(ply)) then return end
		
		-- local seat = ply:GetVehicle()
		-- if not (IsValid(seat) and seat:GetNWBool("IsChessSeat", false)) then return end
		if not ply:GetNWBool( "IsInChess", false ) then return end
		local board = ply:GetNWEntity( "ActiveChessBoard" )
		
		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", nil )
		
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		if IsWhite then board:SetWhitePlayer( NULL ) else board:SetBlackPlayer( NULL ) end
		
		board:SetChessState( CHESS_INACTIVE )
		if not board:GetPlaying() then return end
		board:SetPlaying( false )
		
		local OtherPly 
		if IsWhite then OtherPly = board:GetBlackPlayer() else OtherPly = board:GetWhitePlayer() end
		
		local PlyName = IsValid(ply) and ply:Nick() or "[N/A]"
		local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Noir anonyme]" or "[Blanc anonyme]")
		
		board:EndGame( IsWhite and "Black" or "White", true )
		net.Start( "Chess GameOver" )
			if IsWhite then
				net.WriteTable( {Color(255,255,255), PlyName, Color(150,255,150), board:GetElo(ply), " a quitté rageusement contre ", Color(100,100,100), OtherName, Color(150,255,150), board:GetElo(OtherPly),"!"} )
			else
				net.WriteTable( {Color(100,100,100), PlyName, Color(150,255,150), board:GetElo(ply), " a quitté rageusement contre ", Color(255,255,255), OtherName, Color(150,255,150), board:GetElo(OtherPly),"!"} )
			end
			net.WriteString( "icon16/medal_gold_2.png" )
		board:SendAnnounce()
		
		board:SetChessState( CHESS_INACTIVE )
		board:SetPlaying( false )
		
		if IsValid( OtherPly ) then OtherPly:ExitVehicle() end
	end)
	hook.Add( "CanPlayerSuicide", "Chess PlayerSuicide Prevention", function( ply )
		if not (IsValid(ply)) then return end
		
		if not ply:GetNWBool( "IsInChess", false ) then return end
		
		return false
	end)
	
	
	-------------------------------
	-- Save/Load Board Positions --
	-------------------------------
	
	local SaveSystem = {}
	local SaveFile = game.GetMap()
	SaveSystem.Load = function( self )
		if not SaveFile then SaveFile=game.GetMap() end
		if not file.IsDir( "chessboard", "DATA" ) then file.CreateDir( "chessboard", "DATA" ) end
		local data = file.Read( "chessboard/"..SaveFile..".txt", "DATA" )
		
		if data then
			local tbl = util.JSONToTable(data) or {}
			for _,v in pairs(tbl) do
				local ent = ents.Create( v.class )
				if IsValid(ent) then
					ent.SavePos = SpawnPos
					ent:SetPos( v.pos )
					
					if v.ang then ent:SetAngles( v.ang ) end
					
					if v.skipWhite then
						ent.SkipWhiteChair = true
					else
						ent.WhiteChairPos = v.posWhite
						ent.WhiteChairAng = v.angWhite
					end
					if v.skipBlack then
						ent.SkipBlackChair = true
					else
						ent.BlackChairPos = v.posBlack
						ent.BlackChairAng = v.angBlack
					end
					
					ent:Spawn()
				end
			end
		end
		
		if file.Exists( "chessboard/savedata.txt", "DATA" ) then --Read old system
			local data = file.Read( "chessboard/savedata.txt", "DATA" )
			
			if data then
				local tbl = util.JSONToTable(data) or {}
				for _,v in pairs(tbl) do
					local ent = ents.Create( v.class )
					if IsValid(ent) then ent.SavePos = SpawnPos ent:SetPos( v.pos ) ent:Spawn() end
				end
			end
			
			file.Delete( "chessboard/savedata.txt", "DATA" )
			self:Save()
		end
		return true
	end
	
	local function GetSaveData(board)
		local ang = board:GetAngles()
		ang:RotateAroundAxis(board:GetRight(),-90)
		
		local pos
		if (board.BoardHeight and board.TableOffset) then
			pos = board:GetPos() - board.BoardHeight - board.TableOffset
		elseif (board.SavePos) then
			pos = board.SavePos
		else
			pos = board:GetPos()
		end
		
		local data = {
			class=board:GetClass(),
			pos = pos,
			ang = ang
		}
		if IsValid(board.WhiteSeat) then
			data.posWhite = board.WhiteSeat:GetPos()
			data.angWhite = board.WhiteSeat:GetAngles()
		else
			data.skipWhite = true
		end
		if IsValid(board.BlackSeat) then
			data.posBlack = board.BlackSeat:GetPos()
			data.angBlack = board.BlackSeat:GetAngles()
		else
			data.skipBlack = true
		end
		
		return data
	end
	SaveSystem.Save = function( self )
		if not SaveFile then SaveFile=game.GetMap() end
		
		local SaveTbl = {}
		local Ents = ents.FindByClass( "ent_chess_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				table.insert(SaveTbl, GetSaveData(v))
			end
		end
		local Ents = ents.FindByClass( "ent_draughts_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				table.insert(SaveTbl, GetSaveData(v))
			end
		end
		
		if not file.IsDir( "chessboard", "DATA" ) then file.CreateDir( "chessboard", "DATA" ) end
		file.Write( "chessboard/"..SaveFile..".txt", util.TableToJSON(SaveTbl) )
		return true
	end
	hook.Add( "InitPostEntity", "Chess InitPostEntity LoadBoards", function() SaveSystem:Load() end)
	hook.Add( "PostCleanupMap", "Chess PostCleanup LoadBoards", function() SaveSystem:Load() end)
	
	local SaveCommands = {
		["/chesssave"] = true, ["/savechess"] = true, ["!chesssave"] = true, ["!savechess"] = true,
		["/draughtssave"] = true, ["/savedraughts"] = true, ["!draughtssave"] = true, ["!savedraughts"] = true,
		["/checkerssave"] = true, ["/savecheckers"] = true, ["!checkerssave"] = true, ["!savecheckers"] = true,
	}
	hook.Add( "PlayerSay", "Chess PlayerSay SaveBoards", function( ply, str, tm )
		if not IsValid(ply) then return end
		if not ply:IsSuperAdmin() then return end
		
		if SaveCommands[str:lower()] then
			local saved = SaveSystem:Save()
			ply:ChatPrint( saved and "Positions des plateaux sauvegardées" or "Échec de la sauvegarde !" )
		end
	end)
	local function ChessSave( ply, c, a )
		if IsValid(ply) and not ply:IsSuperAdmin() then ply:ChatPrint( "Vous ne pouvez pas faire ça" ) end
		
		local saved = SaveSystem:Save()
		if IsValid(ply) then
			ply:ChatPrint( saved and "Positions des plateaux sauvegardées" or "Échec de la sauvegarde !" )
		else
			print( saved and "Positions des plateaux sauvegardées" or "Échec de la sauvegarde !" )
		end
	end
	concommand.Add( "chess_save", ChessSave ) concommand.Add( "draughts_save", ChessSave ) concommand.Add( "checkers_save", ChessSave )

	-- Re-create every board from the saved file. Use this to recover a board stuck in a bad state
	-- (frozen game, missing seats, etc.) without restarting the map. Run from the SERVER console, or
	-- in-game as a superadmin. NOTE: this interrupts every game currently in progress on every board.
	local function ChessRespawn( ply )
		if IsValid(ply) and not ply:IsSuperAdmin() then
			ply:ChatPrint( "Vous ne pouvez pas faire ça." )
			return
		end

		-- Snapshot current placement first, so boards come back exactly where they are now. This also
		-- protects boards that were placed but never saved (otherwise they'd be removed and not respawned).
		SaveSystem:Save()

		local removed = 0
		for _, class in ipairs( { "ent_chess_board", "ent_draughts_board" } ) do
			for _, b in ipairs( ents.FindByClass( class ) ) do
				if IsValid(b) then b:Remove() removed = removed + 1 end -- OnRemove ends the game & frees players
			end
		end

		SaveSystem:Load() -- re-spawn from the file we just wrote

		local spawned = #ents.FindByClass( "ent_chess_board" ) + #ents.FindByClass( "ent_draughts_board" )
		local msg = "[Echecs] "..removed.." plateau(x) retire(s), "..spawned.." re-cree(s) depuis la sauvegarde."
		if IsValid(ply) then ply:ChatPrint( msg ) end
		print( msg )
	end
	concommand.Add( "chess_respawn", ChessRespawn ) concommand.Add( "draughts_respawn", ChessRespawn )

	-- Staff tool: force a player out of their chess game (counts as a resign, frees the table) so a
	-- blocking/AFK player can be removed. The seat anti-minge normally re-seats anyone ejected mid-game,
	-- which is why a plain "bring" doesn't work — this does it cleanly. If an in-game admin runs it, the
	-- target is also teleported to them (so it doubles as a "bring"). Usage: chess_kick <nom|steamid|userid>.
	local function ChessFindPlayer( ident )
		if not ident or ident=="" then return nil end
		local low, num = ident:lower(), tonumber( ident )
		for _, p in ipairs( player.GetAll() ) do
			if (num and p:UserID()==num) or p:SteamID()==ident or p:SteamID64()==ident then return p end
		end
		local exact, partial
		for _, p in ipairs( player.GetAll() ) do
			local n = p:Nick():lower()
			if n==low then exact = p break end
			if (not partial) and n:find( low, 1, true ) then partial = p end
		end
		return exact or partial
	end
	local function ChessKick( admin, cmd, args )
		local function tell( s ) if IsValid(admin) then admin:ChatPrint( s ) else print( s ) end end
		if IsValid(admin) and not admin:IsAdmin() then tell( "Réservé au staff." ) return end

		local ident = (args and args[1]) and table.concat( args, " " ) or ""
		local target = ChessFindPlayer( ident )
		if not IsValid(target) then tell( "Joueur introuvable : '"..ident.."'. Usage: chess_kick <nom|steamid>" ) return end
		if not target:GetNWBool( "IsInChess", false ) then tell( target:Nick().." n'est pas à une table d'échecs." ) return end

		local board = target:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then tell( target:Nick().." n'a pas de plateau actif." ) return end

		LeaveGame( target, nil, board )          -- forfeit: opponent wins (if a game was running) and the table frees
		target.CanExitChess = true               -- let the anti-minge release instead of re-seating
		if IsValid( target:GetVehicle() ) then target:ExitVehicle() end
		if IsValid(admin) then                   -- in-game admin -> also bring the player to them
			local a = admin
			timer.Simple( 0.1, function()        -- after the exit settles, so the bring position sticks
				if IsValid(target) and IsValid(a) then target:SetPos( a:GetPos() + a:GetForward()*60 + Vector(0,0,10) ) end
			end )
		end

		tell( target:Nick().." a été retiré de la table (partie abandonnée)." )
	end
	concommand.Add( "chess_kick", ChessKick ) concommand.Add( "chess_forfeit", ChessKick )
end

hook.Add( "GravGunPickupAllowed", "Chess PreventGrav", function( ply, ent )
	if IsValid(ent) and ent.IsChessEntity then return false end
end)
hook.Add( "canPocket", "Chess DarkRP PreventPocket", function( ply, ent )
	if IsValid(ent) and ent.IsChessEntity then return false,"Merci de ne pas interférer avec les échecs." end
end)
-- Stop players buying/owning the chess table & seats through DarkRP's door/keys system
hook.Add( "playerBuyDoor", "Chess DarkRP BlockBuy", function( ply, ent )
	if not (IsValid(ent) and ent.IsChessEntity) then return end

	if IsValid(ply) then
		if DarkRP and DarkRP.notify then
			DarkRP.notify( ply, 1, 4, "Vous ne pouvez pas posséder ça." )
		else
			ply:ChatPrint( "Vous ne pouvez pas posséder ça." )
		end
	end
	return false
end)
-- NOTE: we intentionally do NOT override PlayerCanHearPlayersVoice for chess players. They use the
-- server's normal (proximity) voice like everyone else, so a seated player is heard only by people
-- nearby — NOT across the whole map. A previous version forced them globally audible (returning true
-- for every listener), which is why every citizen on the map could hear the players at the tables.
-- That override has been removed; proximity already lets the two opponents (sat face to face) and any
-- nearby spectators hear each other.


-- Override Movement --

-- These hooks fire for every player every movement tick. This cached scan lets them early-out cheaply
-- (one bool instead of a GetNWBool per player) whenever nobody on the server is in a chess game.
local ChessAnyActive, ChessNextScan = false, 0
local function ChessHasActivePlayers()
	local t = CurTime()
	if t >= ChessNextScan then
		ChessNextScan = t + 0.2
		ChessAnyActive = false
		for _, p in ipairs( player.GetAll() ) do
			if p:GetNWBool( "IsInChess", false ) then ChessAnyActive = true break end
		end
	end
	return ChessAnyActive
end
local function CancelMovement( ply, mvData )
	if SERVER and not ChessHasActivePlayers() then return end -- Nobody is playing, skip the per-player work
	if (not IsValid(ply)) or not (ply:GetNWBool("IsInChess", false) or IsValid(ply.Chess_Spectating)) then return end -- Not in chess
	
	local board = ply:GetNWEntity( "ActiveChessBoard", nil )
	if (not IsValid(board)) or (ply~=board:GetWhitePlayer() and ply~=board:GetBlackPlayer()) then -- Invalid board
		if SERVER or (not IsValid(ply.Chess_Spectating)) then -- Not a client in spectate mode
			return
		end
	end
	
	local zero = Vector()
	mvData:SetButtons( 0 )
	mvData:SetVelocity( zero )
	mvData:SetMaxSpeed( 0 )
	mvData:SetMaxClientSpeed( 0 )
	mvData:SetForwardSpeed( 0 )
	mvData:SetSideSpeed( 0 )
	
	return mvData
end
hook.Add( "SetupMove",  "Chess_CancelMovement", CancelMovement )
hook.Add( "Move",       "Chess_CancelMovement", CancelMovement )
hook.Add( "FinishMove", "Chess_CancelMovement", CancelMovement )

if CLIENT then
	-- Prevent movement while spectating
	-- This is clientside only so easily overridden,
	-- but that's not a big deal in this case
	local function CancelCommands( ply, cUserCmd )
		if not (IsValid(ply) and IsValid(ply.Chess_Spectating)) then return end
		
		-- local zero = Vector()
		cUserCmd:ClearMovement()
	end
	hook.Add( "CreateMove", "Chess_CancelMovement", function(cUserCmd) CancelCommands(LocalPlayer(), cUserCmd) end)
end

