-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_garage_markers.lua
-- Marqueurs 3D des garages (PNJ + point d'apparition), visibles SEULEMENT en tenant le SWEP « weapon_bricks_garage ».
-- Aide l'admin à voir où la voiture apparaît et son orientation.

BRS_GANG_GARAGES = BRS_GANG_GARAGES or {}   -- [gid] = { npcPos, spawnPos, spawnAng }

net.Receive( "BRS.Net.SendGangGarages", function()
    BRS_GANG_GARAGES = net.ReadTable() or {}
end )

local carMin = Vector( -95, -42, 0 )
local carMax = Vector( 95, 42, 55 )

local cSpawn = Color( 46, 230, 168, 230 )
local cArrow = Color( 255, 194, 75, 255 )
local cLink  = Color( 255, 255, 255, 60 )

local function tableToAng( a )
    if( isangle( a ) ) then return a end
    if( istable( a ) ) then return Angle( a.p or a[1] or 0, a.y or a[2] or 0, a.r or a[3] or 0 ) end
    return Angle( 0, 0, 0 )
end

hook.Add( "PostDrawTranslucentRenderables", "BRS_GangGarageMarkers", function( bDepth, bSkybox )
    if( bSkybox ) then return end

    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return end

    local wep = ply:GetActiveWeapon()
    if( not IsValid( wep ) or wep:GetClass() ~= "weapon_bricks_garage" ) then return end

    for gid, g in pairs( BRS_GANG_GARAGES ) do
        if( not isvector( g.spawnPos ) ) then continue end

        local ang = tableToAng( g.spawnAng )

        -- Empreinte de la voiture (position + orientation d'apparition)
        render.DrawWireframeBox( g.spawnPos, ang, carMin, carMax, cSpawn, true )

        -- Flèche = sens dans lequel la voiture sort
        local fwd = ang:Forward()
        local tip = g.spawnPos + fwd * 150 + Vector( 0, 0, 5 )
        local base = g.spawnPos + Vector( 0, 0, 5 )
        render.DrawLine( base, tip, cArrow, true )
        local right = ang:Right()
        render.DrawLine( tip, tip - fwd * 35 + right * 22, cArrow, true )
        render.DrawLine( tip, tip - fwd * 35 - right * 22, cArrow, true )

        -- Lien PNJ -> point d'apparition
        if( isvector( g.npcPos ) ) then
            render.DrawLine( g.npcPos + Vector( 0, 0, 20 ), base, cLink, true )
        end
    end
end )

