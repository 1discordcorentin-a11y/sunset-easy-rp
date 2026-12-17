-- oink.industries
-- lua source: addons/opti_wks_piano/lua/entities/gmt_instrument_base/cl_init.lua
include("shared.lua")

ENT.DEBUG = false

ENT.KeysDown = {}
ENT.KeysWasDown = {}

ENT.AllowAdvancedMode = false
ENT.AdvancedMode = false
ENT.ShiftMode = false

ENT.PageTurnSound = Sound( "GModTower/inventory/move_paper.wav" )

// Résolution de référence (le HUD a été conçu en 1080p). L'interface est mise à l'échelle
// par rapport à la HAUTEUR de l'écran pour occuper la même proportion quelle que soit la
// résolution. Le facteur n'est JAMAIS inférieur à 1 : on ne rapetisse jamais en dessous du
// design d'origine (1080p), on ne fait que GRANDIR sur 2K (~1.33) et 4K (2.0).
local INSTRUMENT_DESIGN_HEIGHT = 1080

// Multiplicateur réglable par le joueur, en plus de l'adaptation automatique.
// Dans la console (touche ²/~) : gmt_piano_hud_scale 1.5  → interface 50% plus grande.
// (Sert aussi à vérifier que cette version du script est bien chargée : si la commande
//  existe et agit en direct, c'est le nouveau code qui tourne.)
local cvarHUDScale = CreateClientConVar( "gmt_piano_hud_scale", "1.2", true, false,
	"Taille de l'interface des instruments (multiplicateur ; 1 = auto selon la resolution).", 0.5, 4 )

local function InstrumentHUDScale()
	local auto = math.max( 1, ScrH() / INSTRUMENT_DESIGN_HEIGHT )
	return auto * math.Clamp( cvarHUDScale:GetFloat(), 0.5, 4 )
end

// Les polices ne peuvent pas être redimensionnées à chaque frame : on les (re)crée à la
// bonne taille au chargement, à chaque changement de résolution et quand le joueur change
// le multiplicateur ci-dessus.
local function CreateInstrumentFonts()
	local scale = InstrumentHUDScale()

	surface.CreateFont( "InstrumentKeyLabel", {
		size = math.max( 1, math.Round( 22 * scale ) ), weight = 400, antialias = true, font = "Impact"
	} )
	surface.CreateFont( "InstrumentNotice", {
		size = math.max( 1, math.Round( 30 * scale ) ), weight = 400, antialias = true, font = "Impact"
	} )

	// Partition dessinée en Lua (plus de page web : marche aussi en 32 bits)
	surface.CreateFont( "InstrumentSheetNote", {
		size = math.max( 1, math.Round( 26 * scale ) ), weight = 700, antialias = true, extended = true, font = "Roboto"
	} )
	surface.CreateFont( "InstrumentSheetTitle", {
		size = math.max( 1, math.Round( 22 * scale ) ), weight = 800, antialias = true, extended = true, font = "Roboto"
	} )
	surface.CreateFont( "InstrumentSheetSmall", {
		size = math.max( 1, math.Round( 16 * scale ) ), weight = 600, antialias = true, extended = true, font = "Roboto"
	} )
end

CreateInstrumentFonts()
hook.Add( "OnScreenSizeChanged", "InstrumentFontRescale", CreateInstrumentFonts )
cvars.AddChangeCallback( "gmt_piano_hud_scale", function() CreateInstrumentFonts() end, "InstrumentFontRescale" )

// --- Volume personnel des instruments (réglé par chaque joueur via le panneau 3D2D) ---
// Chacun choisit a quel point IL entend les autres jouer (0 = muet ... 100 = normal).
// La persistance se fait dans data/volume_piano.txt (voir plus bas), pas dans un .cfg :
// d'où le flag d'archive a false.
local cvarInstVolume = CreateClientConVar( "gmt_piano_volume", "100", false, false,
	"Volume personnel des instruments, de 0 a 100 %.", 0, 100 )

local function InstrumentPersonalVolume()
	return math.Clamp( cvarInstVolume:GetFloat() / 100, 0, 1 )
end

// Sauvegarde du choix dans le data du joueur : garrysmod/data/volume_piano.txt
local PIANO_VOLUME_FILE = "volume_piano.txt"

// Au chargement : si le fichier existe, on restaure la valeur sauvegardée.
local savedVol = file.Read( PIANO_VOLUME_FILE, "DATA" )
if savedVol then
	RunConsoleCommand( "gmt_piano_volume", tostring( math.Clamp( tonumber( savedVol ) or 100, 0, 100 ) ) )
end

// A chaque changement (clic sur le panneau OU commande console) : on réécrit le fichier.
cvars.AddChangeCallback( "gmt_piano_volume", function( _, _, newValue )
	file.Write( PIANO_VOLUME_FILE, tostring( math.Clamp( tonumber( newValue ) or 100, 0, 100 ) ) )
end, "PianoVolumeSave" )

// Polices du panneau 3D2D : taille FIXE (indépendante de la résolution) car affichées dans le monde.
surface.CreateFont( "InstrumentPanelTitle", { size = 26, weight = 600, antialias = true, font = "Tahoma" } )
surface.CreateFont( "InstrumentPanelValue", { size = 44, weight = 800, antialias = true, font = "Tahoma" } )
surface.CreateFont( "InstrumentPanelNote",  { size = 16, weight = 500, antialias = true, font = "Tahoma" } )

// For drawing purposes
// Override by adding MatWidth/MatHeight to key data
ENT.DefaultMatWidth = 128
ENT.DefaultMatHeight = 128
// Override by adding TextX/TextY to key data
ENT.DefaultTextX = 5
ENT.DefaultTextY = 10
ENT.DefaultTextColor = Color( 150, 150, 150, 255 )
ENT.DefaultTextColorActive = Color( 80, 80, 80, 255 )
ENT.DefaultTextInfoColor = Color( 120, 120, 120, 150 )

ENT.MaterialDir	= ""
ENT.KeyMaterials = {}

ENT.MainHUD = {
	Material = nil,
	X = 0,
	Y = 0,
	TextureWidth = 128,
	TextureHeight = 128,
	Width = 128,
	Height = 128,
}

ENT.AdvMainHUD = {
	Material = nil,
	X = 0,
	Y = 0,
	TextureWidth = 128,
	TextureHeight = 128,
	Width = 128,
	Height = 128,
}

// Partition (dessinée en Lua, voir plus bas). Show = false pour un instrument sans partition.
ENT.BrowserHUD = {
	Show = true,
}

function ENT:Initialize()
	self:PrecacheMaterials()
end

function ENT:Think()

	if !IsValid( LocalPlayer().Instrument ) || LocalPlayer().Instrument != self then return end

	if self.DelayKey && self.DelayKey > CurTime() then return end

	// Update last pressed
	for keylast, keyData in pairs( self.KeysDown ) do
		self.KeysWasDown[ keylast ] = self.KeysDown[ keylast ]
	end

	// Get keys
	for key, keyData in pairs( self.Keys ) do

		// Update key status
		self.KeysDown[ key ] = input.IsKeyDown( key )

		// Check for note keys
		if self:IsKeyTriggered( key ) then
		
			if self.ShiftMode && keyData.Shift then
				self:OnRegisteredKeyPlayed( keyData.Shift.Sound )
				self:SheetNotePlayed( keyData.Shift.Label )
			elseif !self.ShiftMode then
				self:OnRegisteredKeyPlayed( keyData.Sound )
				self:SheetNotePlayed( keyData.Label )
			end
			
		end

	end

	// Get control keys
	for key, keyData in pairs( self.ControlKeys ) do

		// Update key status
		self.KeysDown[ key ] = input.IsKeyDown( key )

		// Check for control keys
		if self:IsKeyTriggered( key ) then
			keyData( self, true )
		end
		
		// was a control key released?
		if self:IsKeyReleased( key ) then
			keyData( self, false )
		end

	end

	// Send da keys to everyone
	//self:SendKeys()

end

function ENT:IsKeyTriggered( key )
	return self.KeysDown[ key ] && !self.KeysWasDown[ key ]
end

function ENT:IsKeyReleased( key )
	return self.KeysWasDown[ key ] && !self.KeysDown[ key ]
end

function ENT:OnRegisteredKeyPlayed( key )

	// Play on the client first
	local sound = self:GetSound( key )
	self:EmitSound( sound, 100 )

	// Network it
	net.Start( "InstrumentNetwork" )

		net.WriteEntity( self )
		net.WriteInt( INSTNET_PLAY, 3 )
		net.WriteString( key )

	net.SendToServer()

	// Add the notes (limit to max notes)
	/*if #self.KeysToSend < self.MaxKeys then

		if !table.HasValue( self.KeysToSend, key ) then // only different notes, please
			table.insert( self.KeysToSend, key )
		end

	end*/

end

// Network it up, yo
function ENT:SendKeys()

	if !self.KeysToSend then return end

	// Send the queue of notes to everyone

	// Play on the client first
	for _, key in ipairs( self.KeysToSend ) do

		local sound = self:GetSound( key )

		if sound then
			self:EmitSound( sound, 100 )
		end

	end

	// Clear queue
	self.KeysToSend = nil

end

function ENT:DrawKey( mainX, mainY, key, keyData, bShiftMode, scale )

	scale = scale or 1

	if keyData.Material then
		if ( self.ShiftMode && bShiftMode && input.IsKeyDown( key ) ) ||
		   ( !self.ShiftMode && !bShiftMode && input.IsKeyDown( key ) ) then

			surface.SetTexture( self.KeyMaterialIDs[ keyData.Material ] )
			surface.DrawTexturedRect( mainX + keyData.X * scale, mainY + keyData.Y * scale, 
									  self.DefaultMatWidth * scale, self.DefaultMatHeight * scale )
		end
		
	end

	// Draw keys
	if keyData.Label then

		local offsetX = self.DefaultTextX
		local offsetY = self.DefaultTextY
		local color = self.DefaultTextColor

		if ( self.ShiftMode && bShiftMode && input.IsKeyDown( key ) ) ||
		   ( !self.ShiftMode && !bShiftMode && input.IsKeyDown( key ) ) then
		   
			color = self.DefaultTextColorActive
			if keyData.AColor then color = keyData.AColor end
		else
			if keyData.Color then color = keyData.Color end
		end

		// Override positions, if needed
		if keyData.TextX then offsetX = keyData.TextX end
		if keyData.TextY then offsetY = keyData.TextY end
		
		draw.DrawText( keyData.Label, "InstrumentKeyLabel", 
						mainX + ( keyData.X + offsetX ) * scale,
						mainY + ( keyData.Y + offsetY ) * scale,
						color, TEXT_ALIGN_CENTER )
	end
end

function ENT:DrawHUD()

	surface.SetDrawColor( 255, 255, 255, 255 )

	local scale = InstrumentHUDScale()
	local mainX, mainY, mainWidth, mainHeight = 0, 0, 0, 0

	// Sélectionne le HUD à afficher selon le mode (basique / avancé)
	local hud
	if self.MainHUD.Material && !self.AdvancedMode then
		hud = self.MainHUD
	elseif self.AdvMainHUD.Material && self.AdvancedMode then
		hud = self.AdvMainHUD
	end

	if hud then

		mainWidth  = hud.Width * scale
		mainHeight = hud.Height * scale

		// Centré horizontalement, ancré en bas de l'écran, le tout mis à l'échelle.
		mainX = ( ScrW() / 2 ) - ( mainWidth / 2 )
		mainY = ScrH() - ( hud.BottomOffset * scale )

		surface.SetTexture( hud.MatID )
		surface.DrawTexturedRect( mainX, mainY, hud.TextureWidth * scale, hud.TextureHeight * scale )

	end

	// Draw keys (over top of main)
	for key, keyData in pairs( self.Keys ) do
	
		self:DrawKey( mainX, mainY, key, keyData, false, scale )

		if keyData.Shift then
			self:DrawKey( mainX, mainY, key, keyData.Shift, true, scale )
		end
	end

	// Ancienne partition web encore ouverte (lua refresh en pleine partie) : on la ferme
	if ValidPanel( self.Browser ) then
		self.Browser:Remove()
		self.Browser = nil
		self.bSheetOpen = true
	end

	// Partition
	if self.BrowserHUD.Show then

		if self.bSheetOpen then
			self:DrawSheetMusic( mainX, mainY, mainWidth, scale )
		else
			draw.DrawText( "ESPACE POUR LA PARTITION", "InstrumentKeyLabel",
							mainX + ( mainWidth / 2 ), mainY + 60 * scale,
							self.DefaultTextInfoColor, TEXT_ALIGN_CENTER )
		end

	end

	// Advanced mode
	if self.AllowAdvancedMode && !self.AdvancedMode then

		draw.DrawText( "CTRL POUR LE MODE AVANCÉ", "InstrumentKeyLabel", 
						mainX + ( mainWidth / 2 ), mainY + mainHeight + 30 * scale,
						self.DefaultTextInfoColor, TEXT_ALIGN_CENTER )
						
	elseif self.AllowAdvancedMode && self.AdvancedMode then
	
		draw.DrawText( "CTRL POUR LE MODE BASIQUE", "InstrumentKeyLabel", 
						mainX + ( mainWidth / 2 ), mainY + mainHeight + 30 * scale,
						self.DefaultTextInfoColor, TEXT_ALIGN_CENTER )
	end

end

// This is so I don't have to do GetTextureID in the table EACH TIME, ugh
function ENT:PrecacheMaterials()

	if !self.Keys then return end

	self.KeyMaterialIDs = {}

	for name, keyMaterial in pairs( self.KeyMaterials ) do
		if type( keyMaterial ) == "string" then // TODO: what the fuck, this table is randomly created
			self.KeyMaterialIDs[name] = surface.GetTextureID( keyMaterial )
		end
	end

	if self.MainHUD.Material then
		self.MainHUD.MatID = surface.GetTextureID( self.MainHUD.Material )
	end

	if self.AdvMainHUD.Material then
		self.AdvMainHUD.MatID = surface.GetTextureID( self.AdvMainHUD.Material )
	end

end

// ---------------------------------------------------------------------------
// Partition dessinée en Lua, au format Virtual Piano.
// L'ancienne partition était une page web (gmtower.org) qui ne répond plus, et une page
// web fait planter les clients 32 bits : tout est donc dessiné avec surface / draw.
//  - Notes : les caractères des touches du mode avancé (1 ! 2 @ 3 4 $ ... b B n m)
//  - [abc] = notes à jouer ensemble ; | ou - = pause ; espaces / retours = mise en page
//  - Morceaux : ENT.Partitions (dans l'instrument) puis garrysmod/data/partitions_piano/*.txt
//    du joueur (nom du fichier = titre, _ = espace)
// En mode avancé, la note à jouer est surlignée et la partition avance quand on la joue.
// ---------------------------------------------------------------------------
local SHEET_NOTES = "1!2@34$5%6^78*9(0qQwWeErtTyYuiIoOpPasSdDfgGhHjJklLzZxcCvVbBnm"
local SheetValid = {}
for i = 1, #SHEET_NOTES do SheetValid[ string.sub( SHEET_NOTES, i, i ) ] = true end

local SHEET_DIR = "partitions_piano"
local SHEET_MAX_FILE = 20000 // octets max par fichier perso
local SHEET_LIGNES = 4 // lignes visibles

// Un joueur ne joue que d'un instrument à la fois : l'état de lecture est commun
local Sheet = { iMorceau = 1, iCurseur = 0, tAccord = {}, tListe = nil }
local SheetParseCache = {}
local SheetLayout = nil

local COUL_PAPIER = Color( 250, 244, 228, 240 )
local COUL_BORD = Color( 120, 80, 40, 255 )
local COUL_TITRE = Color( 70, 40, 20, 255 )
local COUL_ACTU = Color( 255, 190, 70, 255 )
local COUL_ACTU_TXT = Color( 40, 25, 10, 255 )
local COUL_A_VENIR = Color( 46, 30, 20, 255 )
local COUL_JOUE = Color( 150, 140, 125, 255 )
local COUL_PAUSE = Color( 170, 140, 110, 255 )
local COUL_AIDE = Color( 110, 85, 60, 255 )
local COUL_BRAVO = Color( 40, 140, 60, 255 )

// Découpe le texte en jetons : { s = texte affiché, notes = { ... } (nil pour une pause),
// set = { [note] = true } pour un accord, bEspace / bRetour = séparation avant le jeton }
local function SheetParse( s )
	local t = SheetParseCache[ s ]
	if t then return t end

	t = {}
	local bEspace, bRetour = false, false
	local i, n = 1, #s
	while i <= n do
		local c = string.sub( s, i, i )
		if c == "\n" then
			bRetour = true
		elseif c == " " || c == "\t" || c == "\r" then
			bEspace = true
		elseif c == "[" then
			local j = string.find( s, "]", i + 1, true )
			local sIn = string.sub( s, i + 1, ( j || ( n + 1 ) ) - 1 )
			local tNotes, tSet = {}, {}
			for k = 1, #sIn do
				local c2 = string.sub( sIn, k, k )
				if SheetValid[ c2 ] && !tSet[ c2 ] then
					tSet[ c2 ] = true
					tNotes[ #tNotes + 1 ] = c2
				end
			end
			if #tNotes == 1 then
				t[ #t + 1 ] = { s = tNotes[ 1 ], notes = tNotes, bEspace = bEspace, bRetour = bRetour }
				bEspace, bRetour = false, false
			elseif #tNotes > 1 then
				t[ #t + 1 ] = { s = "[" .. table.concat( tNotes ) .. "]", notes = tNotes, set = tSet, bEspace = bEspace, bRetour = bRetour }
				bEspace, bRetour = false, false
			end
			i = j || n
		elseif c == "|" || c == "-" then
			t[ #t + 1 ] = { s = c, bEspace = bEspace, bRetour = bRetour }
			bEspace, bRetour = false, false
		elseif SheetValid[ c ] then
			t[ #t + 1 ] = { s = c, notes = { c }, bEspace = bEspace, bRetour = bRetour }
			bEspace, bRetour = false, false
		end
		i = i + 1
	end

	SheetParseCache[ s ] = t
	return t
end

// Prochain jeton à jouer à partir de i (saute les pauses) ; #t + 1 = morceau fini
local function SheetNext( t, i )
	local n = #t
	while i <= n && !t[ i ].notes do i = i + 1 end
	return math.min( i, n + 1 )
end

local function SheetCurrent()
	local tListe = Sheet.tListe
	if !tListe || #tListe == 0 then return end

	Sheet.iMorceau = math.Clamp( Sheet.iMorceau, 1, #tListe )
	local p = tListe[ Sheet.iMorceau ]
	local t = SheetParse( p.Notes || "" )
	if Sheet.iCurseur < 1 || Sheet.iCurseur > #t + 1 then
		Sheet.iCurseur = SheetNext( t, 1 )
		Sheet.tAccord = {}
	end
	return t, p
end

// Mise en page mot par mot (un mot = jetons collés), recalculée seulement si le morceau,
// la largeur ou l'échelle changent
local function SheetBuildLayout( t, maxW, scale )
	local L = SheetLayout
	if L && L.t == t && L.maxW == maxW && L.scale == scale then return L end

	surface.SetFont( "InstrumentSheetNote" )
	local _, fH = surface.GetTextSize( "W" )
	local fEsp = 0.6 * fH
	local fPas = 2 * scale

	L = { t = t, maxW = maxW, scale = scale, tX = {}, tL = {}, tW = {}, tOff = {}, tDebut = { 1 } }

	for i = 1, #t do
		local tok = t[ i ]
		L.tW[ i ] = surface.GetTextSize( tok.s )
		if tok.set then
			// position de chaque caractère de l'accord (pour griser les notes déjà jouées)
			local off = {}
			for k = 2, #tok.s do
				off[ k ] = surface.GetTextSize( string.sub( tok.s, 1, k - 1 ) )
			end
			L.tOff[ i ] = off
		end
	end

	local iLigne, x = 1, 0
	local i, n = 1, #t
	while i <= n do
		// fin du mot
		local j = i
		local wMot = L.tW[ i ]
		while j < n && !t[ j + 1 ].bEspace && !t[ j + 1 ].bRetour do
			j = j + 1
			wMot = wMot + fPas + L.tW[ j ]
		end

		local xMot = x
		if i > 1 && x > 0 then
			if t[ i ].bRetour then
				iLigne = iLigne + 1
				L.tDebut[ iLigne ] = i
				xMot = 0
			else
				xMot = x + fEsp
			end
		end
		if xMot > 0 && xMot + wMot > maxW then
			iLigne = iLigne + 1
			L.tDebut[ iLigne ] = i
			xMot = 0
		end

		x = xMot
		for k = i, j do
			if k > i then
				local xn = x + fPas
				if xn + L.tW[ k ] > maxW && x > 0 then // mot trop long : on coupe au jeton
					iLigne = iLigne + 1
					L.tDebut[ iLigne ] = k
					xn = 0
				end
				x = xn
			end
			L.tX[ k ] = x
			L.tL[ k ] = iLigne
			x = x + L.tW[ k ]
		end

		i = j + 1
	end

	L.nLignes = ( n > 0 ) && iLigne || 0
	L.tDebut[ L.nLignes + 1 ] = n + 1

	SheetLayout = L
	return L
end

local function SheetText( col, x, y, s )
	surface.SetTextColor( col.r, col.g, col.b, col.a )
	surface.SetTextPos( math.Round( x ), math.Round( y ) )
	surface.DrawText( s )
end

// Morceaux de l'instrument + fichiers perso du joueur
function ENT:SheetList()
	local tListe = {}
	for _, p in ipairs( self.Partitions || {} ) do
		tListe[ #tListe + 1 ] = p
	end

	file.CreateDir( SHEET_DIR )
	local tFichiers = file.Find( SHEET_DIR .. "/*.txt", "DATA", "nameasc" )
	for _, f in ipairs( tFichiers || {} ) do
		local sChemin = SHEET_DIR .. "/" .. f
		local iTaille = file.Size( sChemin, "DATA" ) || 0
		if iTaille > 0 && iTaille <= SHEET_MAX_FILE then
			local s = file.Read( sChemin, "DATA" )
			if s && s != "" then
				local sTitre = string.gsub( string.StripExtension( f ), "_", " " )
				tListe[ #tListe + 1 ] = { Titre = sTitre, Notes = s, bPerso = true }
			end
		end
	end

	return tListe
end

function ENT:DrawSheetMusic( mainX, mainY, mainWidth, scale )

	if !Sheet.tListe then Sheet.tListe = self:SheetList() end
	local t, p = SheetCurrent()

	surface.SetFont( "InstrumentSheetNote" )
	local _, fH = surface.GetTextSize( "W" )
	surface.SetFont( "InstrumentSheetSmall" )
	local _, fHs = surface.GetTextSize( "W" )

	local fW = math.min( ScrW() - 20, math.max( mainWidth, 640 * scale ) )
	local pad = 14 * scale
	local fTitre = 30 * scale
	local fLigne = fH + 12 * scale
	local fHaut = pad + fTitre + SHEET_LIGNES * fLigne + 4 * scale + 2 * fHs + pad
	local fBas = ( mainY > 0 && mainY || ScrH() * 0.7 ) - 12 * scale
	local X = math.Round( ScrW() / 2 - fW / 2 )
	local Y = math.Round( fBas - fHaut )

	draw.RoundedBox( 10, X - 2, Y - 2, fW + 4, fHaut + 4, COUL_BORD )
	draw.RoundedBox( 8, X, Y, fW, fHaut, COUL_PAPIER )

	local xT, yT = X + pad, Y + pad

	if !t then
		draw.SimpleText( "Aucune partition", "InstrumentSheetTitle", xT, yT, COUL_TITRE )
		draw.SimpleText( "Ajoute des fichiers .txt dans garrysmod/data/" .. SHEET_DIR, "InstrumentSheetSmall", xT, yT + fTitre, COUL_AIDE )
		return
	end

	// En-tête
	local sTitre = p.Titre || "?"
	if p.bPerso then sTitre = sTitre .. "  (perso)" end
	draw.SimpleText( sTitre, "InstrumentSheetTitle", xT, yT, COUL_TITRE )
	draw.SimpleText( Sheet.iMorceau .. " / " .. #Sheet.tListe, "InstrumentSheetSmall", X + fW - pad, yT + 3 * scale, COUL_AIDE, TEXT_ALIGN_RIGHT )

	// Notes : la ligne en cours en 2e position, 4 lignes affichées
	local L = SheetBuildLayout( t, fW - 2 * pad, scale )
	local bSuivi = self.AdvancedMode
	local iCur = Sheet.iCurseur
	local bFini = iCur > #t
	local iL = L.tL[ iCur ] || L.nLignes
	local iPremiere = math.max( 1, math.min( iL - 1, L.nLignes - ( SHEET_LIGNES - 1 ) ) )
	local iDernier = L.tDebut[ math.min( iPremiere + SHEET_LIGNES, L.nLignes + 1 ) ] - 1
	local yL0 = yT + fTitre

	surface.SetFont( "InstrumentSheetNote" )
	for i = L.tDebut[ iPremiere ] || 1, iDernier do
		local tok = t[ i ]
		local x = xT + L.tX[ i ]
		local y = yL0 + ( L.tL[ i ] - iPremiere ) * fLigne + 6 * scale

		if !tok.notes then
			SheetText( COUL_PAUSE, x, y, tok.s )
		elseif bSuivi && i == iCur then
			draw.RoundedBox( 4, x - 3 * scale, y - 2 * scale, L.tW[ i ] + 6 * scale, fH + 4 * scale, COUL_ACTU )
			if tok.set then
				local off = L.tOff[ i ]
				local nC = #tok.s
				SheetText( COUL_ACTU_TXT, x, y, "[" )
				for k = 2, nC - 1 do
					local c = string.sub( tok.s, k, k )
					SheetText( Sheet.tAccord[ c ] && COUL_JOUE || COUL_ACTU_TXT, x + off[ k ], y, c )
				end
				SheetText( COUL_ACTU_TXT, x + off[ nC ], y, "]" )
			else
				SheetText( COUL_ACTU_TXT, x, y, tok.s )
			end
		else
			SheetText( ( bSuivi && i < iCur ) && COUL_JOUE || COUL_A_VENIR, x, y, tok.s )
		end
	end

	// Aide
	local yA = yL0 + SHEET_LIGNES * fLigne + 4 * scale
	if bSuivi && bFini && #t > 0 then
		draw.SimpleText( "Bravo ! ENTRÉE : recommencer · DROITE : morceau suivant", "InstrumentSheetSmall", xT, yA, COUL_BRAVO )
	else
		draw.SimpleText( "GAUCHE/DROITE morceau · HAUT/BAS ligne · ENTRÉE début · ESPACE fermer", "InstrumentSheetSmall", xT, yA, COUL_AIDE )
	end
	if bSuivi then
		draw.SimpleText( "[ ] = ensemble · | = pause · MAJ = touches noires (majuscules et symboles)", "InstrumentSheetSmall", xT, yA + fHs, COUL_AIDE )
	else
		draw.SimpleText( "CTRL : mode avancé pour suivre les notes", "InstrumentSheetSmall", xT, yA + fHs, COUL_AIDE )
	end

end

function ENT:OpenSheetMusic()

	if !self.BrowserHUD.Show then return end

	if ValidPanel( self.Browser ) then self.Browser:Remove() end
	self.Browser = nil

	// Relu à chaque ouverture : un fichier perso ajouté apparaît sans relancer le jeu
	Sheet.tListe = self:SheetList()
	Sheet.iMorceau = math.Clamp( Sheet.iMorceau, 1, math.max( 1, #Sheet.tListe ) )
	self.bSheetOpen = true

end

function ENT:CloseSheetMusic()

	self.bSheetOpen = false

	if ValidPanel( self.Browser ) then self.Browser:Remove() end
	self.Browser = nil

end

function ENT:ToggleSheetMusic()

	if self.bSheetOpen then
		self:CloseSheetMusic()
	else
		self:OpenSheetMusic()
	end

end

function ENT:SheetMusicChange( d )

	if !self.bSheetOpen || !Sheet.tListe then return end
	local n = #Sheet.tListe
	if n == 0 then return end

	Sheet.iMorceau = ( Sheet.iMorceau - 1 + d ) % n + 1
	Sheet.iCurseur = 0
	Sheet.tAccord = {}
	self:EmitSound( self.PageTurnSound, 100, d > 0 && math.random( 120, 150 ) || math.random( 100, 120 ) )

end

function ENT:SheetMusicForward() self:SheetMusicChange( 1 ) end
function ENT:SheetMusicBack() self:SheetMusicChange( -1 ) end

// Saute à la ligne précédente / suivante
function ENT:SheetMusicLine( d )

	if !self.bSheetOpen then return end
	local t = SheetCurrent()
	local L = SheetLayout
	if !t || !L || L.t != t || L.nLignes == 0 then return end

	local iL = L.tL[ Sheet.iCurseur ] || ( L.nLignes + 1 )
	local iCible = math.Clamp( iL + d, 1, L.nLignes )
	Sheet.iCurseur = SheetNext( t, L.tDebut[ iCible ] )
	Sheet.tAccord = {}

end

function ENT:SheetMusicUp() self:SheetMusicLine( -1 ) end
function ENT:SheetMusicDown() self:SheetMusicLine( 1 ) end

function ENT:SheetMusicRestart()

	if !self.bSheetOpen then return end
	Sheet.iCurseur = 0
	Sheet.tAccord = {}

end

// Appelé à chaque note jouée par le joueur (c = caractère de la touche)
function ENT:SheetNotePlayed( c )

	if !self.bSheetOpen || !self.AdvancedMode || !c then return end
	local t = SheetCurrent()
	if !t then return end

	local i = Sheet.iCurseur
	local tok = t[ i ]
	if !tok || !tok.notes then return end

	if tok.set then
		if !tok.set[ c ] then return end
		Sheet.tAccord[ c ] = true
		for _, c2 in ipairs( tok.notes ) do
			if !Sheet.tAccord[ c2 ] then return end
		end
	elseif tok.notes[ 1 ] != c then
		return // mauvaise note : on attend la bonne
	end

	Sheet.iCurseur = SheetNext( t, i + 1 )
	Sheet.tAccord = {}

end

function ENT:OnRemove()

	self:CloseSheetMusic()

end

function ENT:Shutdown()

	self:CloseSheetMusic()

	self.AdvancedMode = false
	self.ShiftMode = false

	if self.OldKeys then
		self.Keys = self.OldKeys
		self.OldKeys = nil
	end

end

function ENT:ToggleAdvancedMode()
	self.AdvancedMode = !self.AdvancedMode
	Sheet.tAccord = {}
end

function ENT:ToggleShiftMode()
	self.ShiftMode = !self.ShiftMode
end

function ENT:ShiftMod() end // Called when they press shift
function ENT:CtrlMod() end // Called when they press cntrl

hook.Add( "HUDPaint", "InstrumentPaint", function()

	if IsValid( LocalPlayer().Instrument ) then

		// HUD
		local inst = LocalPlayer().Instrument
		inst:DrawHUD()

		// Notice bar
		local name = inst.PrintName or "INSTRUMENT"
		name = string.upper( name )

		local barHeight = 60 * InstrumentHUDScale()

		surface.SetDrawColor( 0, 0, 0, 180 )
		surface.DrawRect( 0, ScrH() - barHeight, ScrW(), barHeight )

		draw.SimpleText( "APPUYEZ SUR TAB POUR QUITTER LE " .. name, "InstrumentNotice", ScrW() / 2, ScrH() - ( barHeight / 2 ), Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1 )

	end

end )

// Override regular keys
hook.Add( "PlayerBindPress", "InstrumentHook", function( ply, bind, pressed )

	if IsValid( ply.Instrument ) then

		// Laisser passer le micro pour pouvoir parler tout en jouant
		if string.find( string.lower( bind ), "voicerecord", 1, true ) then return end

		return true
	end

end )

net.Receive( "InstrumentNetwork", function( length, client )

	local ent = net.ReadEntity()
	local enum = net.ReadInt( 3 )

	// When the player uses it or leaves it
	if enum == INSTNET_USE then

		if IsValid( LocalPlayer().Instrument ) then
			LocalPlayer().Instrument:Shutdown()
		end

		// ent valide = on s'installe à l'instrument ; ent NULL = on le quitte.
		// (Le serveur envoie une entité NULL via RemoveOwner pour signaler la sortie ;
		//  écrire ent.DelayKey sur une entité NULL provoquait "Tried to use a NULL entity!".)
		if IsValid( ent ) then

			ent.DelayKey = CurTime() + .1 // delay to the key a bit so they don't play on use key
			LocalPlayer().Instrument = ent

			// Quand le joueur s'installe au piano : passer en mode avancé et ouvrir
			// la partition automatiquement.
			if ent.AllowAdvancedMode && !ent.AdvancedMode then
				ent:CtrlMod()
			end

			ent:OpenSheetMusic()

		else
			LocalPlayer().Instrument = nil
		end

	// Play the notes for everyone else
	elseif enum == INSTNET_HEAR then

		// Instrument doesn't exist
		if !IsValid( ent ) then return end

		// Don't play for the owner, they've already heard it!
		if IsValid( LocalPlayer().Instrument ) && LocalPlayer().Instrument == ent then
			return
		end

		// Gather note
		local key = net.ReadString()
		local sound = ent:GetSound( key )

		if sound then
			// Applique le volume personnel de CE joueur (réglable via le panneau 3D2D près du piano).
			local vol = InstrumentPersonalVolume()
			if vol > 0 then
				ent:EmitSound( sound, 80, 100, vol )
			end
		end

		// Gather notes
		/*local keys = net.ReadTable()
	
		for i=1, #keys do

			local key = keys[1]
			local sound = ent:GetSound( key )
			
			if sound then
				ent:EmitSound( sound, 80 )

				local eff = EffectData()
				eff:SetOrigin( ent:GetPos() + Vector(0, 0, 60) )
				eff:SetEntity( ent )

				util.Effect( "musicnotes", eff, true, true )
			end
			
		end*/

	end

end )

// =====================================================================================
//  Panneau 3D2D : volume personnel du piano (un réglage propre a chaque joueur)
//  - Affiché UNIQUEMENT a moins de 300 unités (optimisation : les pianos lointains sont ignorés).
//  - Viser le panneau et faire clic gauche sur "-" / "+" pour régler SON volume (0 a 100 %).
// =====================================================================================

// ---------------------------------------------------------------------------------------
//  CONFIG du panneau — modifie ces valeurs pour le placer / orienter / dimensionner.
//  Le panneau est FIXE par rapport au piano : position et angle sont en repère LOCAL du piano,
//  donc le panneau suit l'orientation du piano (et reste a la même place dessus).
// ---------------------------------------------------------------------------------------
// Position, en repère LOCAL du piano :  x = avant(+)/arrière(-)  |  y = gauche(+)/droite(-)  |  z = haut(+)/bas(-)
local INST_PANEL_OFFSET = Vector( 0, -40, 37 )
// Orientation, relative au piano. Tourne surtout le YAW (2e nombre) pour faire face au bon côté.
// Si le texte apparaît a l'envers / en miroir, ajoute ou enlève 180 au yaw.
local INST_PANEL_ANGLE  = Angle( 180, 180, -90 )
// Taille (unités monde par "pixel" de design). Plus grand = panneau plus gros.
local INST_PANEL_SCALE  = 0.18
// Distance max d'affichage, en unités (optimisation : au-dela, le panneau n'est pas traité).
local INST_PANEL_RANGE  = 300
// Pas du +/- en %.
local INST_PANEL_STEP   = 10
// ---------------------------------------------------------------------------------------

local INST_PANEL_RANGE_SQR = INST_PANEL_RANGE * INST_PANEL_RANGE

// Boutons (pixels de design ; origine au centre du panneau, +x = droite, +y = bas).
// w/h = taille du bouton ; la zone cliquable fait EXACTEMENT cette taille (INST_BTN_HIT_PAD = 0).
// Mets une valeur > 0 dans INST_BTN_HIT_PAD si un jour tu veux une marge de tolérance autour.
local INST_BTN_MINUS   = { x = -150, y = 18, w = 64, h = 64 }
local INST_BTN_PLUS    = { x =  150, y = 18, w = 64, h = 64 }
local INST_BTN_HIT_PAD = 0

local INST_COL_BG     = Color( 10, 10, 12, 228 )
local INST_COL_TITLE  = Color( 255, 255, 255 )
local INST_COL_VALUE  = Color( 130, 230, 130 )
local INST_COL_BTN    = Color( 255, 255, 255, 45 )
local INST_COL_BTN_HL = Color( 120, 200, 255, 130 )
local INST_COL_NOTE   = Color( 160, 160, 160, 220 )

// Bouton actuellement visé (partagé entre le rendu et la gestion du clic), recalculé chaque frame.
// btn : -1 = "-", 1 = "+", 0 = aucun
local instPanelHover = { inst = nil, btn = 0 }

// [OPTIM] Cache des instruments proches (voir le hook plus bas)
local instPanelCache, instPanelCacheExpire = {}, 0

local function InstPointInBtn( lx, ly, btn )
	local hw = btn.w * 0.5 + INST_BTN_HIT_PAD
	local hh = btn.h * 0.5 + INST_BTN_HIT_PAD
	return lx >= btn.x - hw && lx <= btn.x + hw &&
	       ly >= btn.y - hh && ly <= btn.y + hh
end

// Coordonnées locales (lx, ly) du viseur sur le plan FIXE du panneau, ou nil si le viseur ne le croise pas.
// Plan testé : normale = ang:Up() (le panneau est dans le plan Forward/Right). Axes alignés sur le rendu
// cam.Start3D2D : 2D-x = ang:Forward(), 2D-y = ang:Right() (vérifié en jeu : +Right pointe vers le BAS du
// panneau ici, donc PAS de signe "-" sur ly, sinon la zone cliquable se retrouve décalée au-dessus du bouton).
local function InstAimToPanel( panelPos, panelAng, eyePos, aimVec )

	local hit = util.IntersectRayWithPlane( eyePos, aimVec, panelPos, panelAng:Up() )
	if !hit then return end

	local d = hit - panelPos
	return d:Dot( panelAng:Forward() ) / INST_PANEL_SCALE,
	       d:Dot( panelAng:Right() )   / INST_PANEL_SCALE

end

local function InstrumentDrawVolumePanel( panelPos, panelAng, hoverBtn )

	local vol = math.Round( math.Clamp( cvarInstVolume:GetFloat(), 0, 100 ) )

	cam.Start3D2D( panelPos, panelAng, INST_PANEL_SCALE )

		draw.RoundedBox( 16, -260, -78, 520, 156, INST_COL_BG )

		// Texte demandé
		draw.SimpleText( "Règle le volume du piano (pour toi)", "InstrumentPanelTitle",
			0, -44, INST_COL_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		// Boutons - et + (rectangle dérivé de w/h -> identique a la zone cliquable ; surlignés quand visés)
		draw.RoundedBox( 10, INST_BTN_MINUS.x - INST_BTN_MINUS.w * 0.5, INST_BTN_MINUS.y - INST_BTN_MINUS.h * 0.5,
			INST_BTN_MINUS.w, INST_BTN_MINUS.h, hoverBtn == -1 && INST_COL_BTN_HL || INST_COL_BTN )
		draw.RoundedBox( 10, INST_BTN_PLUS.x - INST_BTN_PLUS.w * 0.5, INST_BTN_PLUS.y - INST_BTN_PLUS.h * 0.5,
			INST_BTN_PLUS.w, INST_BTN_PLUS.h, hoverBtn == 1 && INST_COL_BTN_HL || INST_COL_BTN )

		draw.SimpleText( "-", "InstrumentPanelValue", INST_BTN_MINUS.x, INST_BTN_MINUS.y - 4,
			INST_COL_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( "+", "InstrumentPanelValue", INST_BTN_PLUS.x, INST_BTN_PLUS.y - 4,
			INST_COL_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		// Valeur courante, entre les deux boutons
		draw.SimpleText( vol .. " %", "InstrumentPanelValue", 0, INST_BTN_MINUS.y - 2,
			INST_COL_VALUE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		// Petite note en bas, en gris
		draw.SimpleText( "Le volume sera sauvegardé pour vous", "InstrumentPanelNote", 0, 63,
			INST_COL_NOTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	cam.End3D2D()

end

hook.Add( "PostDrawTranslucentRenderables", "InstrumentVolumePanel", function( bDepth, bSkybox )

	// On ne traite que la vraie passe de rendu monde (pas la profondeur ni le skybox) : sur les
	// passes ignorées on NE touche pas au survol pour ne pas l'effacer juste avant la lecture du clic.
	if bDepth || bSkybox then return end

	local ply = LocalPlayer()
	if !IsValid( ply ) then return end

	// Réinitialisé ici : si on ne vise aucun bouton sur cette passe, aucun clic ne sera capté.
	instPanelHover.inst = nil
	instPanelHover.btn  = 0

	// Pas de panneau quand on est soi-même assis a un instrument (on joue, le HUD est déjà la).
	if IsValid( ply.Instrument ) then return end

	// On se base sur la vue RÉELLE du joueur (et non la caméra de rendu) pour que le calcul soit
	// identique sur toutes les passes (reflets d'eau, etc.) et ne capte pas de faux clics.
	local eyePos = ply:EyePos()
	local aimVec = ply:GetAimVector()

	// [OPTIM] FindInSphere tournait 2x par frame meme sans aucun instrument autour
	// (~0.16 ms/frame mesures). Cache des instruments proches rafraichi 2x/s :
	// cout nul loin de tout piano, panneau affiche en 0.5s max en s'approchant.
	local now = RealTime()
	if now >= instPanelCacheExpire then
		instPanelCacheExpire = now + 0.5
		instPanelCache = {}
		for _, ent in ipairs( ents.FindInSphere( eyePos, INST_PANEL_RANGE ) ) do
			if IsValid( ent ) && string.StartWith( ent:GetClass(), "gmt_instrument_" ) then
				instPanelCache[#instPanelCache + 1] = ent
			end
		end
	end
	if #instPanelCache == 0 then return end

	for _, ent in ipairs( instPanelCache ) do

		if !IsValid( ent ) then continue end

		// Position/orientation FIXES, calculées depuis le repère local du piano (voir CONFIG en haut).
		local panelPos = ent:LocalToWorld( INST_PANEL_OFFSET )
		local panelAng = ent:LocalToWorldAngles( INST_PANEL_ANGLE )
		if eyePos:DistToSqr( panelPos ) > INST_PANEL_RANGE_SQR then continue end

		local hoverBtn = 0
		local lx, ly = InstAimToPanel( panelPos, panelAng, eyePos, aimVec )
		if lx then
			if InstPointInBtn( lx, ly, INST_BTN_MINUS ) then
				hoverBtn = -1
			elseif InstPointInBtn( lx, ly, INST_BTN_PLUS ) then
				hoverBtn = 1
			end
		end

		if hoverBtn != 0 then
			instPanelHover.inst = ent
			instPanelHover.btn  = hoverBtn
		end

		InstrumentDrawVolumePanel( panelPos, panelAng, hoverBtn )

	end

end )

// Clic gauche sur "-" / "+" : ajuste le volume. On retire IN_ATTACK de la commande pour ne pas
// tirer/utiliser l'arme pendant qu'on clique le panneau. Un seul cran par clic (front montant).
local instLastAttack = false

hook.Add( "CreateMove", "InstrumentVolumeClick", function( cmd )

	local btn = instPanelHover.btn
	local attack = cmd:KeyDown( IN_ATTACK )

	if btn != 0 && IsValid( instPanelHover.inst ) then

		cmd:RemoveKey( IN_ATTACK )

		if attack && !instLastAttack then
			local cur = math.Clamp( cvarInstVolume:GetFloat(), 0, 100 )
			local new = math.Clamp( cur + btn * INST_PANEL_STEP, 0, 100 )
			if new != cur then
				RunConsoleCommand( "gmt_piano_volume", tostring( new ) )
				surface.PlaySound( "ui/buttonclick.wav" )
			end
		end

	end

	instLastAttack = attack

end )
