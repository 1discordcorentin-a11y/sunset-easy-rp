-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_system.lua
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "gangVariables" ), "bricks_server_config_gangs", "gangs" )

net.Receive( "BRS.Net.OpenGangMenu", function()
    if( not IsValid( BRICKS_SERVER_GANGMENU ) ) then
		BRICKS_SERVER_GANGMENU = vgui.Create( "bricks_server_gangmenu" )
	elseif( not BRICKS_SERVER_GANGMENU:IsVisible() ) then
		BRICKS_SERVER_GANGMENU:SetVisible( true )
    end
end )

hook.Add( "PlayerButtonDown", "BricksServerHooks_PlayerButtonDown_OpenGangMenu", function( ply, button )
	local bindText, bindButton = BRICKS_SERVER.Func.GetClientBind( "GangMenuBind" )
	if( button == bindButton and CurTime() >= (BRS_GANGMENUCOOLDOWN or 0) ) then
		BRS_GANGMENUCOOLDOWN = CurTime()+1
		RunConsoleCommand( "gang" )
	end
end )

net.Receive( "BRS.Net.GangNetworkMessage", function()
	local gangID = LocalPlayer():GetGangID()

	if( not BRS_GANG_CHATS ) then
		BRS_GANG_CHATS = {}
	end

	if( not BRS_GANG_CHATS[gangID] ) then
		BRS_GANG_CHATS[gangID] = {}
	end

	local messageKey = table.insert( BRS_GANG_CHATS[gangID], { (net.ReadInt( 32 ) or 0), net.ReadString(), net.ReadString() } )

	hook.Run( "BRS.Hooks.InsertGangChat", messageKey )
end )

function BRICKS_SERVER.Func.RequestPlyGangInfo( plySteamID )
    if( CurTime() < (BRS_REQUEST_PLYGANGINFO_COOLDOWN or 0) ) then return end

    BRS_REQUEST_PLYGANGINFO_COOLDOWN = CurTime()+1

	net.Start( "BRS.Net.RequestPlyGangInfo" )
		net.WriteString( plySteamID )
    net.SendToServer()
end

net.Receive( "BRS.Net.SendPlyGangInfo", function()
    if( not BRS_PLYGANGINFO ) then
        BRS_PLYGANGINFO = {}
    end

	local plySteamID = net.ReadString()

	if( not plySteamID ) then return end

	local hasGang = net.ReadBool()
	if( hasGang ) then
		local gangName, gangIcon, groupName, groupColor = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadColor()

		BRS_PLYGANGINFO[plySteamID] = {
			Name = gangName,
			GroupName = groupName,
			GroupColor = groupColor
		}

		if( gangIcon ) then
			BRICKS_SERVER.Func.GetImage( gangIcon, function( mat ) 
				BRS_PLYGANGINFO[plySteamID].Icon  = mat 
			end )
		end
	else
		BRS_PLYGANGINFO[plySteamID] = {}
	end

	timer.Simple( 10, function () 
		BRS_PLYGANGINFO[plySteamID] = nil
	end )
end )
