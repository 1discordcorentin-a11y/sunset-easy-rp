-- oink.industries
-- lua source: addons/opti_gms_zone/lua/customzones/client/cl_zones.lua
// Multiple Customizable Zone Areas
// The Commander

CreateClientConVar( "cz_notificationtoggle", "0", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_musictoggle", "0", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_musicvolume", "1", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_showzones", "0", true, true ) -- DO NOT EDIT THIS

local noz = surface.GetTextureID( "particle/Particle_Glow_04_Additive" )
local strDisp = nil
local tDisp = CurTime()
local yofs = 0
local disalpha = 0
local cl_zonesound_dur = CurTime()
local cl_zonemusic_tgl = cl_zonemusic_tgl or true

hook.Add( "AreaEnter", "CL_AreaHandle", function( ply )	
	if ply != LocalPlayer() then return end
	local tblZone = GetZoneInfo( LocalPlayer().strCurZone )
	if LocalPlayer():GetInfoNum( "cz_musictoggle", 1 ) == 0 then
		if  tblZone.ZoneMusic and cl_zonemusic_tgl then
			cl_zonesound = CreateSound( LocalPlayer(), tblZone.ZoneMusic )
			cl_zonesound:Play()
			cl_zonesound:ChangeVolume(LocalPlayer():GetInfoNum( "cz_musicvolume", 1 ))
			cl_zonesound_dur = CurTime() + tblZone.ZoneMusicDuration
		end
	end
	
	if tblZone.VIP == true then
		if LocalPlayer():IsDonator() then
		elseif tblZone.VIP == true && !LocalPlayer():IsDonator() then
			LocalPlayer():EmitSound( "vo/npc/male01/gethellout.wav", 100, 100 )
			LocalPlayer():ChatPrint( CS.viptext )
			LocalPlayer():EmitSound( "buttons/button15.wav", 100, 100 )
		end
	end
	
	if tblZone.Admin == true then
		if LocalPlayer():IsModerator() then
		elseif tblZone.Admin == true && !LocalPlayer():IsModerator() then
			LocalPlayer():EmitSound( "vo/npc/male01/gethellout.wav", 100, 100 )
			LocalPlayer():ChatPrint( CS.admintext )
			LocalPlayer():EmitSound( "buttons/button15.wav", 100, 100 )
		end
	end
	
	-- reset display
	yofs = -30
	tDisp = CurTime() + tonumber(CS.zonedisplaytime)
	
	strDisp = tblZone.PrintName
	
	if tblZone.TopText then
		strDisp2 = tblZone.TopText
	end
	if tblZone.BottomText then
		strDisp3 = tblZone.BottomText
	end
	
	if tblZone.TopTextColour then
		strDispColourTop = tblZone.TopTextColour
	end
	if tblZone.MiddleTextColour then
		strDispColourMiddle = tblZone.MiddleTextColour
	end
	if tblZone.BottomTextColour then
		strDispColourBottom = tblZone.BottomTextColour
	end
	
	if tblZone.TextGlow then
		strDispColourGlow = tblZone.TextGlowColour
	end
	
	if !tblZone.TextGlow then
		strDispColourGlow = color_black
	end
	
end)

hook.Add( "AreaExit", "CL_AreaHandle", function(  ply )	
	if ply != LocalPlayer() then return end
	if LocalPlayer():GetInfoNum( "cz_musictoggle", 0 ) == 0 then
		if cl_zonesound and cl_zonemusic_tgl then
			cl_zonesound:FadeOut( .5 )
			tDisp = CurTime() 
		end
	end
end)

hook.Add( "Think", "CL_AreaMusicHandle", function()
	-- Sortie immediate dans le cas courant (aucune musique de zone en cours)
	-- pour eviter une lecture de convar a chaque frame.
	if not cl_zonesound then return end
	if not cl_zonemusic_tgl then return end
	if cl_zonesound_dur >= CurTime() then return end

	local ply = LocalPlayer()
	if ply:GetInfoNum( "cz_musictoggle", 0 ) ~= 0 then return end
	if not ply.strCurZone then return end

	local tblZone = GetZoneInfo( ply.strCurZone )
	if tblZone and tblZone.ZoneMusic then
		cl_zonesound:Stop()
		cl_zonesound:Play()
		cl_zonesound:ChangeVolume( ply:GetInfoNum( "cz_musicvolume", 1 ) )
		cl_zonesound_dur = CurTime() + tblZone.ZoneMusicDuration
	end
end)

net.Receive( "network_zones", function( len )
	Zones = net.ReadTable()
end )

function ModifyZone( zoneID, StartPos, EndPos, TopText, ZoneName, BottomText, ZoneMusic, ZoneMusicDuration, adminonly, viponly, godmode, gravity, CantSpawnProps, GravityAmount, maxhealth, deathzone, deathzonesilent, TopTextColour, MiddleTextColour, BottomTextColour, TextGlow, TextGlowColour, NoWeapons )
	if not Zones[zoneID] then return end
	Zones[zoneID].StartVector			= StartPos
	Zones[zoneID].EndVector 			= EndPos
	Zones[zoneID].TopText	 			= TopText
	Zones[zoneID].PrintName 			= ZoneName
	Zones[zoneID].BottomText 			= BottomText
	Zones[zoneID].ZoneMusic 			= ZoneMusic
	Zones[zoneID].ZoneMusicDuration		= ZoneMusicDuration
	Zones[zoneID].Admin					= adminonly
	Zones[zoneID].VIP					= viponly
	Zones[zoneID].GodMode				= godmode
	Zones[zoneID].Gravity				= gravity
	Zones[zoneID].GravityAmount			= GravityAmount
	Zones[zoneID].CantSpawnProps		= CantSpawnProps
	Zones[zoneID].maxhealth				= maxhealth
	Zones[zoneID].deathzone				= deathzone
	Zones[zoneID].deathzonesilent		= deathzonesilent
	Zones[zoneID].TopTextColour			= TopTextColour
	Zones[zoneID].MiddleTextColour		= MiddleTextColour
	Zones[zoneID].BottomTextColour		= BottomTextColour
	Zones[zoneID].TextGlow				= TextGlow
	Zones[zoneID].TextGlowColour		= TextGlowColour
	Zones[zoneID].NoWeapons				= NoWeapons
	NetworkZoneToServer( zoneID )
	print("Zone Modified Successfully!")
end

function RemoveZone( zoneID )
	if not Zones[zoneID] then return end
	Zones[zoneID] = nil
	NetworkZoneRemoval( zoneID )
	print("Zone Removed Successfully!")
end

function NetworkZoneRemoval( zoneID )
	net.Start( "network_zone_cl" )
		net.WriteString( zoneID )
		net.WriteTable( {remove = true} )
	net.SendToServer()
end

function NetworkZoneToServer( zoneID )
	if not Zones[zoneID] then return end
	net.Start( "network_zone_cl" )
		net.WriteString( zoneID )
		net.WriteTable( Zones[zoneID] )
	net.SendToServer()

end

function StartCreateZone( zoneID )
	zoneID = "zone_" .. zoneID
	if Zones[zoneID] then
		chat.AddText( Color( 100, 100, 255 ), "A zone by the name: ", Color(255, 0, 0), zoneID, Color( 100, 100, 255 ), " already exists." )
		return
	end
	net.Start("create_zone_cl")
	net.WriteString( zoneID )
	net.SendToServer()
end

function CZ_Error( errornum )
	if errornum == 1 then
		chat.AddText( Color( 150, 150, 255 ), "You are not currently setting up a new zone." )
	else
		chat.AddText( Color( 150, 150, 255 ), "Unknown Zone Error!" )
	end
end

-- ===============================
-- Badge "SAFEZONE" en bas de l'ecran (zones "Disable Weapons")
-- ===============================
-- S'appuie sur le flag LocalPlayer().cz_noweapons deja entretenu cote client par
-- la boucle de zone (sh_zones.lua). Aucun calcul de zone refait ici.
-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset) :
-- plus de carte ni de pastille, un trait vert qui pulse, le titre et le sous-titre
-- sans fond, avec le meme fondu + glissement qu'avant.
local SAFE_VERT = Color( 46, 230, 168 )

local cz_safeAnim = 0 -- 0 = cache, 1 = visible (lerp pour l'animation)

hook.Add( "HUDPaint", "CZ_SafeZoneHUD", function()
	if not CS or not CS.safezone or not CS.safezone.Enabled then return end
	local E = Sunset and Sunset.Epure
	if not E then return end
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	-- Animation : cible 1 dans une safezone, 0 sinon (fondu + glissement vertical).
	local target = ply.cz_noweapons and 1 or 0
	cz_safeAnim = Lerp( FrameTime() * 12, cz_safeAnim, target )
	local f = cz_safeAnim
	if f <= 0.01 then return end

	local title  = CS.safezone.Text or "SAFEZONE"
	local sub    = CS.safezone.SubText or ""
	local hasSub = sub ~= ""

	local U = E.U
	local fTitre, fSous = Sunset:CreateFont( "Bold", 18 ), Sunset:CreateFont( "Bold", 14 )
	local tw = E.Largeur( title, fTitre )
	local sw = hasSub and E.Largeur( sub, fSous ) or 0

	local wTrait, gap = math.max( 3, U( 3 ) ), U( 10 )
	local h = hasSub and U( 40 ) or U( 24 )
	local w = wTrait + gap + math.max( tw, sw )

	-- En bas a droite, juste au-dessus des munitions (ou dans le coin sans arme a munitions) :
	-- la place est donnee par Sunset.Epure.Pile, partagee avec les autres affichages du coin.
	local bx = ScrW() - U( 20 ) - w
	local by = E.Pile( "bd", "safezone", 1, h )
	by = by + ( 1 - f ) * 14 -- glisse vers le bas en disparaissant

	local pulse = 0.55 + 0.45 * math.abs( math.sin( CurTime() * 3 ) )
	E.Trait( bx, by, h, SAFE_VERT, f * pulse )

	local txX = bx + wTrait + gap
	if hasSub then
		E.Texte( title, fTitre, txX, by + U( 11 ), SAFE_VERT, nil, nil, f )
		E.Texte( sub, fSous, txX, by + U( 30 ), E.cGris, nil, nil, f )
	else
		E.Texte( title, fTitre, txX, by + h * 0.5, SAFE_VERT, nil, nil, f )
	end
end )

function CZ_Message( message )
	if message == 1 then
		chat.AddText( Color( 150, 150, 255 ), "Zone creation started. Go to the ", color_black, "bottom left ", Color(150,150,255), "of your new zone and rerun the ", Color(255,145,0), "!setpoint ", Color(150,150,255), "command." )
		chat.AddText( Color( 150, 150, 255 ), "Type ", Color(255,145,0), "!zonecancel ", Color(150,150,255), "to cancel this process." )
	elseif message == 2 then
		chat.AddText( Color( 150, 150, 255 ), "Point Set. Go to the ", color_black, "top right ", Color(150,150,255), "of your new zone and rerun the ", Color(255,145,0), "!setpoint ", Color(150,150,255), "command." )
		chat.AddText( Color( 150, 150, 255 ), "Type ", Color(255,145,0), "!zonecancel ", Color(150,150,255), "to cancel this process." )
	elseif message == 3 then
		chat.AddText( Color( 150, 150, 255 ), "Zone created! Edit your new zone in the zone creation menu." )
	elseif message == 4 then
		chat.AddText( Color( 150, 150, 255 ), "Zone creation cancelled. To start a new zone, use the creation menu." )
	else
		chat.AddText( Color( 150, 150, 255 ), "Unknown Zone Error!" )
	end
end
