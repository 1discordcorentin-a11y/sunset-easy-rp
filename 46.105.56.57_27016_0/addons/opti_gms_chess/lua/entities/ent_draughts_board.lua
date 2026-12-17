-- oink.industries
-- lua source: addons/opti_gms_chess/lua/entities/ent_draughts_board.lua

if SERVER then
   AddCSLuaFile()
end

ENT.Type = "anim"
ENT.Model = Model("models/weapons/w_slam.mdl")
ENT.Base = "ent_chess_board"
ENT.Models = {
	["board"] = Model("models/props_phx/games/chess/board.mdl"),
	["table"] = Model("models/props/de_tides/restaurant_table.mdl"),
	["hl2table"] = Model( "models/props_c17/furnituretable001a.mdl" ),
	
	["dama"] = Model("models/props_phx/games/chess/white_pawn.mdl"),
	
	["WhiteMan"] = Model("models/props_phx/games/chess/white_dama.mdl"),	["BlackMan"] = Model("models/props_phx/games/chess/black_dama.mdl"),
	["WhiteKing"] = Model("models/props_phx/games/chess/white_dama.mdl"),	["BlackKing"] = Model("models/props_phx/games/chess/black_dama.mdl"),
}
ENT.Characters = { -- Notepad's being weird and not showing these characters. If you can't see them, they'll still show up in-game.
	["WhiteMan"] = Model("⛀"),		["BlackMan"] = Model("⛂"),
	["WhiteKing"] = Model("⛁"),		["BlackKing"] = Model("⛃"),
}
ENT.DrawDouble = {
	["King"] = true,
}

ENT.PrintName		= "Dames"
ENT.Author			= "my_hat_stinks"
ENT.Information		= "Un plateau de dames"
ENT.Category		= "Jeux de plateau"

ENT.Game = "Draughts"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AdminSpawnable = true

--Status
local CHESS_INACTIVE = 0
local CHESS_WHITEMOVE = 1
local CHESS_BLACKMOVE = 2
local CHESS_WHITEPROMO = 3	local CHESS_WHITEJUMP = 3
local CHESS_BLACKPROMO = 4	local CHESS_BLACKJUMP = 4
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

local NumToLetter = {"a", "b", "c", "d", "e", "f", "g", "h", ["a"]=1, ["b"]=2, ["c"]=3, ["d"]=4, ["e"]=5, ["f"]=6, ["g"]=7, ["h"]=8} --Used extensively for conversions

ENT.StartState = CHESS_BLACKMOVE

function ENT:SetupDataTables()
--	self:NetworkVar( "Int", 0, "BlackPassant" )
--	self:NetworkVar( "Int", 1, "WhitePassant" )
	
	self:NetworkVar( "Int", 2, "ChessState" )
	self:NetworkVar( "Bool", 0, "Playing" )
	self:NetworkVar( "Int", 3, "DrawOffer" )
	
	self:NetworkVar( "Float", 0, "WhiteWager" )
	self:NetworkVar( "Float", 1, "BlackWager" )
	
	self:NetworkVar( "Entity", 0, "WhitePlayer" )
	self:NetworkVar( "Entity", 1, "BlackPlayer" )
	self:NetworkVar( "Entity", 2, "TableEnt" )
	
--	self:NetworkVar( "Int", 3, "MoveCount" )
--	self:NetworkVar( "Bool", 1, "Repetition" )
	
	self:NetworkVar( "Bool", 2, "PSWager" )
	
	self:NetworkVar( "Float", 2, "WhiteTime" )
	self:NetworkVar( "Float", 3, "BlackTime" )
	
	--Draughts vars
	self:NetworkVar( "Bool", 1, "JumpMove" )
	self:NetworkVar( "Int", 0, "JumpLet" )
	self:NetworkVar( "Int", 1, "JumpNum" )
end

function ENT:Initialize()
	self.ChessDerived = true
	self.IsDraughts = true
	
	return self.BaseClass.Initialize( self )
end

function ENT:GetManMoves( tbl, GridLet, GridNum, IsWhite )
	local CapMove = false
	
	--Forward Right
	local TargetRow = GridNum+ (IsWhite and 1 or (-1))
	local TargetColumn = NumToLetter[GridLet]+1
	if TargetRow<=8 and TargetRow>=1 and TargetColumn<=8 and TargetColumn>=1 then
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then --Enemy piece
				local CapRow = TargetRow+ (IsWhite and 1 or (-1))
				local CapCol = TargetColumn+1
				
				if CapRow<=8 and CapRow>=1 and CapCol<=8 and CapCol>=1 then --In range
					local target = self:GetSquare( NumToLetter[CapCol], CapRow )
					if not target then --Empty space
						tbl[NumToLetter[CapCol]][CapRow] = {"CAPTURE", NumToLetter[TargetColumn], TargetRow} --Capture move
						CapMove = true --Flag as capture move
					end
				end
			end
		else
			tbl[NumToLetter[TargetColumn]][TargetRow] = true --Standard valid move
		end
	end
	--Forward Left
	local TargetRow = GridNum+ (IsWhite and 1 or (-1))
	local TargetColumn = NumToLetter[GridLet]-1
	if TargetRow<=8 and TargetRow>=1 and TargetColumn<=8 and TargetColumn>=1 then
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				local CapRow = TargetRow+ (IsWhite and 1 or (-1))
				local CapCol = TargetColumn-1
				
				if CapRow<=8 and CapRow>=1 and CapCol<=8 and CapCol>=1 then
					local target = self:GetSquare( NumToLetter[CapCol], CapRow )
					if not target then
						tbl[NumToLetter[CapCol]][CapRow] = {"CAPTURE", NumToLetter[TargetColumn], TargetRow}
						CapMove = true
					end
				end
			end
		else
			tbl[NumToLetter[TargetColumn]][TargetRow] = true --Standard valid move
		end
	end
	
	return CapMove
end
function ENT:GetKingMoves( tbl, GridLet, GridNum, IsWhite )
	local CapMove = self:GetManMoves( tbl, GridLet, GridNum, IsWhite ) --Forward moves
	
	--Back Right
	local TargetRow = GridNum+ (IsWhite and (-1) or (1))
	local TargetColumn = NumToLetter[GridLet]+1
	if TargetRow<=8 and TargetRow>=1 and TargetColumn<=8 and TargetColumn>=1 then
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				local CapRow = TargetRow+ (IsWhite and (-1) or (1))
				local CapCol = TargetColumn+1
				
				if CapRow<=8 and CapRow>=1 and CapCol<=8 and CapCol>=1 then
					local target = self:GetSquare( NumToLetter[CapCol], CapRow )
					if not target then
						tbl[NumToLetter[CapCol]][CapRow] = {"CAPTURE", NumToLetter[TargetColumn], TargetRow}
						CapMove = true
					end
				end
			end
		else
			tbl[NumToLetter[TargetColumn]][TargetRow] = true --Standard valid move
		end
	end
	--Back Left
	local TargetRow = GridNum+ (IsWhite and (-1) or (1))
	local TargetColumn = NumToLetter[GridLet]-1
	if TargetRow<=8 and TargetRow>=1 and TargetColumn<=8 and TargetColumn>=1 then
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				local CapRow = TargetRow+ (IsWhite and (-1) or (1))
				local CapCol = TargetColumn-1
				
				if CapRow<=8 and CapRow>=1 and CapCol<=8 and CapCol>=1 then
					local target = self:GetSquare( NumToLetter[CapCol], CapRow )
					if not target then
						tbl[NumToLetter[CapCol]][CapRow] = {"CAPTURE", NumToLetter[TargetColumn], TargetRow}
						CapMove = true
					end
				end
			end
		else
			tbl[NumToLetter[TargetColumn]][TargetRow] = true --Standard valid move
		end
	end
	
	return CapMove
end
function ENT:GetMove( GridLet, GridNum, IgnoreCap )
	if not (GridLet and GridNum) then return {} end
	if not NumToLetter[GridLet] then return {} end
	if NumToLetter[GridLet]<1 or NumToLetter[GridLet]>8 then return {} end
	if GridNum<1 or GridNum>8 then return {} end
	
	local square = self:GetSquare( GridLet, GridNum )
	if not square then return {} end
	
	local class = square.Class or (IsValid(square.Ent) and square.Ent:GetRole())
	if not class then return {} end
	
	if self:GetJumpMove() and self:GetJumpLet()~=0 and self:GetJumpNum()~=0 and (NumToLetter[GridLet]~=self:GetJumpLet() or GridNum~=self:GetJumpNum()) then return {} end
	
	local IsWhite = self:SquareTeam(square)=="White"
	local Moved = self:SquareMoved(square)
	
	local CanJump = IgnoreCap or self:CanCapture( IsWhite )
	local tbl = { ["a"] = {}, ["b"] = {}, ["c"] = {}, ["d"] = {}, ["e"] = {}, ["f"] = {}, ["g"] = {}, ["h"] = {} }
	if class=="King" then
		self:GetKingMoves( tbl, GridLet, GridNum, IsWhite )
	else
		self:GetManMoves( tbl, GridLet, GridNum, IsWhite )
	end
	
	if CanJump then
		for CheckLet,File in pairs(tbl) do
			for CheckNum,v in pairs(File) do
				if v==true then
					tbl[CheckLet][CheckNum] = nil --We can capture, but this isn't a capture move
				end
			end
		end
	end
	return tbl
end

function ENT:ResetBoard()
	if SERVER then
		self.AnnounceTo = nil -- new game -> previous players no longer get this board's messages
		self:SetDrawOffer( PLAYER_NONE )

		self:SetWhiteWager( -1 )
		self:SetBlackWager( -1 )
		
		self:SetWhiteTime( 600 )
		self:SetBlackTime( 600 )
		
		self:SetJumpMove( false )
		self:SetJumpLet( 0 )
		self:SetJumpNum( 0 )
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
			[1] = {Team="White",Class="Man",Moved=false}, [3] = {Team="White",Class="Man",Moved=false}, [7] = {Team="Black",Class="Man",Moved=false},
		},
		["b"] = {
			[2] = {Team="White",Class="Man",Moved=false}, [6] = {Team="Black",Class="Man",Moved=false}, [8] = {Team="Black",Class="Man",Moved=false},
		},
		["c"] = {
			[1] = {Team="White",Class="Man",Moved=false}, [3] = {Team="White",Class="Man",Moved=false}, [7] = {Team="Black",Class="Man",Moved=false},
		},
		["d"] = {
			[2] = {Team="White",Class="Man",Moved=false}, [6] = {Team="Black",Class="Man",Moved=false}, [8] = {Team="Black",Class="Man",Moved=false},
		},
		["e"] = {
			[1] = {Team="White",Class="Man",Moved=false}, [3] = {Team="White",Class="Man",Moved=false}, [7] = {Team="Black",Class="Man",Moved=false},
		},
		["f"] = {
			[2] = {Team="White",Class="Man",Moved=false}, [6] = {Team="Black",Class="Man",Moved=false}, [8] = {Team="Black",Class="Man",Moved=false},
		},
		["g"] = {
			[1] = {Team="White",Class="Man",Moved=false}, [3] = {Team="White",Class="Man",Moved=false}, [7] = {Team="Black",Class="Man",Moved=false},
		},
		["h"] = {
			[2] = {Team="White",Class="Man",Moved=false}, [6] = {Team="Black",Class="Man",Moved=false}, [8] = {Team="Black",Class="Man",Moved=false},
		},
		[CHESS_WCAP1] = {}, [CHESS_WCAP2] = {}, [CHESS_BCAP1] = {}, [CHESS_BCAP2] = {},
	}
	self:Update()
end

function ENT:CanCapture( White )
	for Let,column in pairs( self.Pieces ) do
		for Num,square in pairs( column ) do
			if square.Team==(White and "White" or "Black") then
				local moves = self:GetMove( Let, Num, true )
				for _,column in pairs( moves ) do
					for _,move in pairs( column ) do
						if type(move)=="table" and move[1]=="CAPTURE" then return true end
					end
				end
			end
		end
	end
	
	return false
end
function ENT:CanMove( White )
	for Let,column in pairs( self.Pieces ) do
		for Num,square in pairs( column ) do
			if square.Team==(White and "White" or "Black") then
				local moves = self:GetMove( Let, Num )
				for _,column in pairs( moves ) do
					for _,move in pairs( column ) do
						if move then return true end
					end
				end
			end
		end
	end
	
	return false
end

function ENT:NoMaterialCheck()
	local BlackMat = {}
	local WhiteMat = {}
	
	for GridLet,File in pairs(self.Pieces) do
		if GridLet==CHESS_WCAP1 or GridLet==CHESS_WCAP2 or GridLet==CHESS_BCAP1 or GridLet==CHESS_BCAP2 then continue end
		for GridNum,square in pairs(File) do
			if square then
				local IsWhite = self:SquareTeam(square)=="White"
				
				if IsWhite then
					table.insert( WhiteMat, {Square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				else
					table.insert( BlackMat, {square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				end
			end
		end
	end
	
	if (#BlackMat+#WhiteMat)==0 then self:EndGame() return false end
	if #WhiteMat==0 then self:EndGame("Black") return false end
	if #BlackMat==0 then self:EndGame("White") return false end
	
	return true
end
function ENT:EndGame( winner, NoMsg )
	self:SetChessState( CHESS_INACTIVE )
	self:SetPlaying( false )
	
	local White = self:GetPlayer( "White" )
	local Black = self:GetPlayer( "Black" )
	self.AnnounceTo = { White, Black }
	local WhiteName = IsValid(White) and White:Nick() or "[Blanc anonyme]"
	local BlackName = IsValid(Black) and Black:Nick() or "[Noir anonyme]"
	if not NoMsg then
		net.Start( "Chess GameOver" )
			if winner=="White" then
				net.WriteTable( {" ", Color(255,255,255), WhiteName, Color(150,255,150), " a gagné contre ", Color(100,100,100), BlackName, Color(150,255,150), "!"} )
			else
				net.WriteTable( {" ", Color(100,100,100), BlackName, Color(150,255,150), " a gagné contre ", Color(255,255,255), WhiteName, Color(150,255,150), "!"} )
			end
			net.WriteString( "icon16/medal_gold_2.png" )
		self:SendAnnounce()
	end
	
	timer.Simple( 0.5, function()
		if not IsValid(self) then return end
		if IsValid(Black) and Black:GetVehicle()==self.BlackSeat then Black:ExitVehicle() end
		if IsValid(White) and White:GetVehicle()==self.WhiteSeat then White:ExitVehicle() end
	end)
	
	local winnings = (self.WagerValue or 0)*2
	if IsValid( White ) then
		if winner=="White" then
			if IsValid(Black) then White:DraughtsWin( Black ) end
			if self.WagerValue then
				if self:GetPSWager() then
					White:PS_GivePoints( winnings )
				else
					if White.addMoney then White:addMoney( winnings ) else White:SetDarkRPVar( "money", (White:getDarkRPVar( "money" ) or 0) + winnings ) end
				end
			end
		elseif winner~="Black" then
			if IsValid(Black) and winner~="Error" then White:DraughtsDraw( Black ) end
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
			if IsValid(White) then Black:DraughtsWin( White ) end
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
					White:PS_GivePoints( self.WagerValue )
				else
					if White.addMoney then White:addMoney( self.WagerValue ) else White:SetDarkRPVar( "money", (White:getDarkRPVar( "money" ) or 0) + self.WagerValue ) end
				end
			end
		end
	end
end
function ENT:DoCapture( square, EndLet, EndNum )
	if not square then return end
	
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
function ENT:DoMove( StartLet, StartNum, EndLet, EndNum )
	if CLIENT then return end
	if not (StartLet and EndLet and StartNum and EndNum) then return end
	if (StartLet==EndLet) and (StartNum==EndNum) then return end
	
	local Start = self:GetSquare( StartLet, StartNum )
	if not Start then return end
	
	local Moves = self:GetMove( StartLet, StartNum )
	if not Moves[EndLet][EndNum] then return end
	local Move = Moves[EndLet][EndNum]
	
	local CapMove
	if type(Move)=="table" then
		if Move[1]=="CAPTURE" then
			local CapLet, CapNum = Move[2], Move[3]
			local square = self:GetSquare( CapLet, CapNum )
			if CapLet and CapNum then
				CapMove = self:DoCapture( square, CapLet, CapNum )
				self.Pieces[CapLet][CapNum] = nil
			end
		end
	end
	
	local End = self:GetSquare( EndLet, EndNum )
	if not End then
		self.Pieces[EndLet] = self.Pieces[EndLet] or {}
		self.Pieces[EndLet][EndNum] = self.Pieces[EndLet][EndNum] or {}
		End = self.Pieces[EndLet][EndNum]
	end
	
	End.Team=Start.Team
	End.Class=Start.Class
	End.Moved=true
	
	self.Pieces[StartLet][StartNum] = nil
	
	local ply = self:GetPlayer( End.Team )
	if (EndNum==1 or EndNum==8) and End.Class=="Man" then --End of the board, promote
		End.Class = "King"
//		self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
//		
//		self:SetJumpMove( false )
//		self:SetJumpLet( 0 )
//		self:SetJumpNum( 0 )
	end
	if type(Move)=="table" and Move[1]=="CAPTURE" then
		self:SetJumpMove(false)
		if self:CanCapture( End.Team=="White" ) then
			local GetMoves = self:GetMove(EndLet, EndNum)
			local Cap = false
			for _,column in pairs( GetMoves ) do
				for _,move in pairs(column) do
					if move and move~=true then
						Cap=true
					end
				end
			end
			if Cap then
				self:SetJumpMove( true )
				self:SetJumpLet( NumToLetter[EndLet] )
				self:SetJumpNum( EndNum )
			else
				self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
				
				self:SetJumpMove( false )
				self:SetJumpLet( 0 )
				self:SetJumpNum( 0 )
			end
		else
			self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
			
			self:SetJumpMove( false )
			self:SetJumpLet( 0 )
			self:SetJumpNum( 0 )
		end
	else --Standard move, other player's turn
		self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
		
		self:SetJumpMove( false )
		self:SetJumpLet( 0 )
		self:SetJumpNum( 0 )
	end
	
	local move = {From={StartLet,StartNum},To={EndLet,EndNum}}
	self:Update( move, CapMove )
	
	self:NoMaterialCheck()
	
	if self:GetChessState()==CHESS_BLACKMOVE and not self:CanMove( false ) then self:EndGame( "White" ) end
	if self:GetChessState()==CHESS_WHITEMOVE and not self:CanMove( true ) then self:EndGame( "Black" ) end
	
	return move
end

function ENT:GetElo( ply )
	return IsValid(ply) and " ("..ply:GetDraughtsElo()..")" or ""
end

if CLIENT then
	local PanelCol = {
		Main = Color(0,0,0,200), ToMove = Color(200,200,200,20), Text = Color(180,180,180),
		White = Color(255,255,255), Black = Color(20,20,20,255),
	}
	local StateToString = {[CHESS_INACTIVE] = "En attente", [CHESS_WHITEMOVE] = "Blanc", [CHESS_BLACKMOVE] = "Noir", [CHESS_WHITEPROMO] = "Blanc (saut)", [CHESS_BLACKPROMO] = "Noir (saut)", [CHESS_WAGER] = "Mises"}
	-- Local player's Elo for draughts (overrides the chess base)
	function ENT:LocalHUDElo()
		local p = LocalPlayer()
		return IsValid(p) and p:GetDraughtsElo() or 0
	end

	-- Vertical, right-side, modern in-game HUD (draughts variant: no 50-move / repetition draws)
	function ENT:CreateChessPanel()
		self:EndSpectating()

		local board = self
		local HUDCol = self.HUDCol -- inherited palette from the chess base
		local W = 244
		local PAD = 10

		local frame = vgui.Create( "DFrame" )
		frame:SetWide( W )
		frame:SetTall( 320 )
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
			draw.SimpleText( (board.PrintName or "Dames").." - "..(board.HUDServerName or ""), "ChessHUDTitle", 0, 2, HUDCol.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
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

		-- "Au trait" (whose turn, + jump indicator) --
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
				str = (StateToString[st] or "—")..( (board:GetPlaying() and board:GetJumpMove() and " (saut)") or "" )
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

		-- Action buttons (shown contextually) --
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

			OfferDraw:SetVisible( board:GetPlaying() )

			-- "Jouer contre l'IA" appears only while seated and waiting alone
			local lp = LocalPlayer()
			local mine = (lp==board:GetWhitePlayer() and "White") or (lp==board:GetBlackPlayer() and "Black") or nil
			local foe = mine and ((mine=="White") and board:GetBlackPlayer() or board:GetWhitePlayer())
			PlayAI:SetVisible( (not board:GetPlaying()) and mine~=nil and (not IsValid(foe)) and board:GetChessState()~=CHESS_WAGER )

			local h = PAD*2 + (64+8) + (52+8) + (64+10) + (10+28)
			for _, b in ipairs( {OfferDraw, PlayAI, DermaMode, Resign} ) do
				if b:IsVisible() then h = h + 30 + 6 end
			end
			h = h - 6
			if s._lastH ~= h then
				s._lastH = h
				s:SetTall( h )
			end
		end

		return frame
	end
end

