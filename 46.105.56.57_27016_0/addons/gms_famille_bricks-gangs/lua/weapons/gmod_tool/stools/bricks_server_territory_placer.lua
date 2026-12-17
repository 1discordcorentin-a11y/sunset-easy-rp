-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/weapons/gmod_tool/stools/bricks_server_territory_placer.lua
TOOL.Category = "Bricks Server"
TOOL.Name = "Territory Placer"
TOOL.Command = nil
TOOL.ConfigName = ""

-- Clic gauche : place les 2 coins d'une NOUVELLE zone dont le nom est celui tapé dans les options de l'outil.
function TOOL:LeftClick( trace )
	if( !trace.HitPos || IsValid( trace.Entity ) && trace.Entity:IsPlayer() ) then return false end
	if( CLIENT ) then return true end

	local ply = self:GetOwner()

	if( not BRICKS_SERVER.Func.HasAdminAccess( ply ) ) then
		DarkRP.notify( ply, 1, 2, BRICKS_SERVER.Func.L( "noToolPermission" ) )
		return
	end

	if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then return end

	if( not ply.BRS_ZoneCornerA ) then
		-- Premier coin
		ply.BRS_ZoneCornerA = trace.HitPos
		DarkRP.notify( ply, 1, 4, BRICKS_SERVER.Func.L( "gangZoneCorner1" ) )
	else
		-- Second coin -> création de la zone avec le nom saisi
		local name = ply.BRS_ZoneNewName
		local _, savedName = BRICKS_SERVER.Func.GangCreateZone( name, ply.BRS_ZoneCornerA, trace.HitPos )
		ply.BRS_ZoneCornerA = nil

		DarkRP.notify( ply, 0, 4, BRICKS_SERVER.Func.L( "gangZoneSaved", savedName or "?" ) )
	end
end

-- Clic droit : supprime la zone dans laquelle on vise (ou un ancien drapeau visé).
function TOOL:RightClick( trace )
	if( CLIENT ) then return true end

	local ply = self:GetOwner()

	if( not BRICKS_SERVER.Func.HasAdminAccess( ply ) ) then
		DarkRP.notify( ply, 1, 2, BRICKS_SERVER.Func.L( "noToolPermission" ) )
		return
	end

	-- Annule un placement de coin en cours
	if( ply.BRS_ZoneCornerA ) then
		ply.BRS_ZoneCornerA = nil
	end

	-- Nettoyage : un ancien drapeau visé est supprimé
	if( IsValid( trace.Entity ) and trace.Entity:GetClass() == "bricks_server_territory" ) then
		trace.Entity:Remove()
		DarkRP.notify( ply, 1, 2, BRICKS_SERVER.Func.L( "gangTerritoryRemoved" ) )
		return
	end

	-- Sinon : supprimer la zone contenant le point visé
	local key = BRICKS_SERVER.Func.GangZoneAtPoint( trace.HitPos )
	if( not key ) then
		DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "gangZoneNoneHere" ) )
		return
	end

	local ok, name = BRICKS_SERVER.Func.GangClearZone( key )
	if( ok ) then
		DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "gangZoneCleared", name or "?" ) )
	end
end

function TOOL:DrawToolScreen( width, height )
	if( not BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then return end

	surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
	surface.DrawRect( 0, 0, width, height )

	surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 0 ) )
	surface.DrawRect( 0, 0, width, 60 )

	draw.SimpleText( language.GetPhrase( "tool.bricks_server_territory_placer.name" ), "BRICKS_SERVER_Font33", width/2, 30, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then return end

	local name = BRS_TERRITORY_TOOLNAME
	if( not name or name == "" ) then name = BRICKS_SERVER.Func.L( "none" ) end

	draw.SimpleText( BRICKS_SERVER.Func.L( "gangZoneToolName" ), "BRICKS_SERVER_Font33", width/2, 60+((height-60)/2)-15, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
	draw.SimpleText( name, "BRICKS_SERVER_Font25", width/2, 60+((height-60)/2)-15, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
end

function TOOL.BuildCPanel( panel )
	panel:AddControl("Header", { Text = BRICKS_SERVER.Func.L( "gangTerritory" ), Description = BRICKS_SERVER.Func.L( "gangTerritoryDesc" ) })

	if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then return end

	local entry = vgui.Create( "DTextEntry", panel )
	entry:SetTall( 30 )
	entry:SetPlaceholderText( BRICKS_SERVER.Func.L( "gangZoneNamePlaceholder" ) )
	entry:SetText( BRS_TERRITORY_TOOLNAME or "" )
	panel:AddItem( entry )

	local function pushName( val )
		BRS_TERRITORY_TOOLNAME = string.sub( val or "", 1, 40 )
		net.Start( "BRS.Net.ToolTerritoryName" )
			net.WriteString( BRS_TERRITORY_TOOLNAME )
		net.SendToServer()
	end

	-- Envoi débounce à chaque frappe + sur Entrée.
	entry.OnValueChange = function( _, val )
		BRS_TERRITORY_TOOLNAME = string.sub( val or "", 1, 40 )
		timer.Create( "BRS_ZoneNameNet", 0.4, 1, function() pushName( BRS_TERRITORY_TOOLNAME ) end )
	end
	entry.OnEnter = function( self ) pushName( self:GetValue() ) end
end

if( CLIENT ) then
	BRS_TERRITORY_TOOLNAME = BRS_TERRITORY_TOOLNAME or ""

	language.Add( "tool.bricks_server_territory_placer.name", BRICKS_SERVER.Func.L( "gangTerritoryPlacer" ) )
	language.Add( "tool.bricks_server_territory_placer.desc", BRICKS_SERVER.Func.L( "gangTerritoryDescSmall" ) )
	language.Add( "tool.bricks_server_territory_placer.0", BRICKS_SERVER.Func.L( "gangZoneToolInstructions" ) )
elseif( SERVER and BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then
	util.AddNetworkString( "BRS.Net.ToolTerritoryName" )
	net.Receive( "BRS.Net.ToolTerritoryName", function( len, ply )
		if( not BRICKS_SERVER.Func.HasAdminAccess( ply ) ) then return end

		ply.BRS_ZoneNewName = string.sub( net.ReadString() or "", 1, 40 )
	end )
end

