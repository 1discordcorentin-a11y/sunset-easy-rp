-- oink.industries
-- lua source: addons/opti_gms_chess/lua/chess/sh_player_ext.lua

local PLAYER = FindMetaTable( "Player" )
if not PLAYER then return end

function PLAYER:GetChessElo()
	return self:GetNWInt( "ChessElo", 1400 ) or 1400
end
function PLAYER:GetDraughtsElo()
	return self:GetNWInt( "DraughtsElo", 1400 ) or 1400
end
if CLIENT then return end
-- Sets the networked elo (read instantly for gameplay) and persists it to MySQL.
function PLAYER:SetChessElo( num )
	Chess_SetElo( self:SteamID(), math.floor( tonumber(num) or 1400 ), false )
end
function PLAYER:SetDraughtsElo( num )
	Chess_SetElo( self:SteamID(), math.floor( tonumber(num) or 1400 ), true )
end

-- ============================================================================
--  Anti-farm : pas de changement d'Elo si on a déjà disputé une partie classée
--  contre LE MÊME adversaire il y a moins de 10 minutes.
--  Stocké en mémoire (les entrées ne sont PAS effacées à la déconnexion, sinon
--  on pourrait reset le cooldown en se reconnectant). Purge des entrées périmées.
-- ============================================================================
local CHESS_ELO_COOLDOWN = 600 -- 10 minutes
local EloPairTime = {}
local function eloPairKey( a, b )
	local x, y = a:SteamID(), b:SteamID()
	return (x < y) and (x.."|"..y) or (y.."|"..x)
end
function Chess_EloPairOnCooldown( a, b )
	if not (IsValid(a) and IsValid(b)) then return false end
	return (CurTime() - (EloPairTime[eloPairKey(a,b)] or -CHESS_ELO_COOLDOWN)) < CHESS_ELO_COOLDOWN
end
function Chess_StampEloPair( a, b )
	if IsValid(a) and IsValid(b) then EloPairTime[eloPairKey(a,b)] = CurTime() end
end
local function notifyEloCooldown( a, b )
	local msg = "Aucun changement d'Elo : partie classée trop récente contre ce joueur (anti-farm, 10 min)."
	if IsValid(a) then a:ChatPrint( msg ) end
	if IsValid(b) then b:ChatPrint( msg ) end
end
timer.Create( "Chess EloPair Purge", 300, 0, function() -- enlève les cooldowns expirés (mémoire)
	local cut = CurTime() - CHESS_ELO_COOLDOWN
	for k, t in pairs( EloPairTime ) do
		if t < cut then EloPairTime[k] = nil end
	end
end)

function PLAYER:RefreshChessElo()
	-- Convert old PData stuff (legacy local storage -> MySQL)
	if self:GetPData("ChessElo") then
		Chess_SetElo( self:SteamID(), self:GetPData("ChessElo"), false )
		self:RemovePData("ChessElo")
	end
	if self:GetPData("DraughtsElo") then
		Chess_SetElo( self:SteamID(), self:GetPData("DraughtsElo"), true )
		self:RemovePData("DraughtsElo")
	end

	-- Async: pulls stored elo into the networked vars (defaults to 1400 if no row yet)
	Chess_LoadElo( self )
end
hook.Add( "PlayerInitialSpawn", "Chess InitialSpawn InitElo", function(ply)
	ply:RefreshChessElo()
end)

function PLAYER:ExpectedChessWin( against )
	return (1/ (1+( 10^( (against:GetChessElo() - self:GetChessElo())/400 ) )) )
end
function PLAYER:ExpectedDraughtsWin( against )
	return (1/ (1+( 10^( (against:GetDraughtsElo() - self:GetDraughtsElo())/400 ) )) )
end

function PLAYER:GetChessKFactor() --Imitating FIDE's K-factor ranges
	local games = tonumber(self:GetPData( "ChessGamesPlayed", 0 )) or 0
	if games<30 then
		self:SetPData( "ChessEloKFactor", 15 )
		return 30
	end
	local k = self:GetChessElo()>=2400 and 10 or self:GetPData( "ChessEloKFactor", 15 ) or 15
	self:SetPData( "ChessEloKFactor", k )
	return k
end
function PLAYER:GetDraughtsKFactor() --Imitating FIDE's K-factor ranges
	local games = self:GetPData( "DraughtsGamesPlayed", 0 )
	if games<30 then
		self:SetPData( "DraughtsEloKFactor", 15 )
		return 30
	end
	local k = self:GetDraughtsElo()>=2400 and 10 or self:GetPData( "DraughtsEloKFactor", 15 ) or 15
	self:SetPData( "DraughtsEloKFactor", k )
	return k
end

function PLAYER:DoChessElo( score, against )
	if IsValid(against) and Chess_EloPairOnCooldown( self, against ) then
		notifyEloCooldown( self, against )
		return
	end
	if IsValid(against) then Chess_StampEloPair( self, against ) end

	local mod = math.ceil(self:GetChessKFactor() * (score - self:ExpectedChessWin(against)))
	local NewElo = math.floor( self:GetChessElo() + mod )
	
	self:SetChessElo( NewElo )

	if IsValid(against) then
		local amod = mod*(-1)
		local aNewElo = math.floor( against:GetChessElo() + amod )

		against:SetChessElo( aNewElo )
		Chess_GetRank( against, false, function( rank )
			if not IsValid(against) then return end
			against:ChatPrint( "Votre classement Elo aux échecs a changé de "..tostring(amod).." à "..tostring(aNewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "")  )
		end)
	end
	Chess_GetRank( self, false, function( rank )
		if not IsValid(self) then return end
		self:ChatPrint( "Votre classement Elo aux échecs a changé de "..tostring(mod).." à "..tostring(NewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
	end)
end
function PLAYER:ChessWin( against )
	if not IsValid(against) then return end
	
	self:DoChessElo(1, against)
end
function PLAYER:ChessDraw( against ) self:DoChessElo(0.5, against) end

function PLAYER:DoDraughtsElo( score, against )
	if IsValid(against) and Chess_EloPairOnCooldown( self, against ) then
		notifyEloCooldown( self, against )
		return
	end
	if IsValid(against) then Chess_StampEloPair( self, against ) end

	local mod = math.ceil(self:GetDraughtsKFactor() * (score - self:ExpectedDraughtsWin(against)))
	local NewElo = math.floor( self:GetDraughtsElo() + mod )
	
	self:SetDraughtsElo( NewElo )

	if IsValid(against) then
		local amod = mod*(-1)
		local aNewElo = math.floor( against:GetDraughtsElo() + amod )

		against:SetDraughtsElo( aNewElo )
		Chess_GetRank( against, true, function( rank )
			if not IsValid(against) then return end
			against:ChatPrint( "Votre classement Elo aux dames a changé de "..tostring(amod).." à "..tostring(aNewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
		end)
	end
	Chess_GetRank( self, true, function( rank )
		if not IsValid(self) then return end
		self:ChatPrint( "Votre classement Elo aux dames a changé de "..tostring(mod).." à "..tostring(NewElo).." !" ..(rank and " Vous êtes #"..tostring(rank).." sur ce serveur." or "") )
	end)
end
function PLAYER:DraughtsWin( against ) self:DoDraughtsElo(1, against) end
function PLAYER:DraughtsDraw( against ) self:DoDraughtsElo(0.5, against) end

