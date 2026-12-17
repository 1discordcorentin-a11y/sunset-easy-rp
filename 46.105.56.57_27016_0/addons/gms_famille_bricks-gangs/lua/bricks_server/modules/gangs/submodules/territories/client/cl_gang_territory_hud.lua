-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/submodules/territories/client/cl_gang_territory_hud.lua
-- Territoires en zones : HUD haut d'écran (zone où tu te trouves + famille propriétaire + barre de capture)
-- et contour 3D de la zone. Remplace l'affichage des drapeaux.

BRS_GANG_ZONES = BRS_GANG_ZONES or {}            -- [key] = { min = Vector, max = Vector }
BRS_GANG_ZONE_CONTEST = BRS_GANG_ZONE_CONTEST or {} -- [key] = { g = gangID, name = string, pct = 0-100 }

net.Receive( "BRS.Net.SendGangZones", function()
    BRS_GANG_ZONES = net.ReadTable() or {}

    -- Le menu Territoires ne liste que les territoires ayant une zone : on le rafraîchit à réception.
    hook.Run( "BRS.Hooks.RefreshGangTerritories" )
end )

net.Receive( "BRS.Net.SendGangZoneContest", function()
    BRS_GANG_ZONE_CONTEST = net.ReadTable() or {}
end )

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de carte
-- bleu nuit, un trait de la couleur du territoire, le nom, « Contrôlé par … » et la barre de capture
-- sans fond. La place en haut à gauche est donnée par Sunset.Epure.Pile (sous le rappel des touches,
-- la radio et une annonce de famille, au-dessus des notifications).
local cTxt    = Color( 238, 240, 255 )
local cMuted  = Color( 204, 209, 232 )
local cGold   = Color( 255, 194, 75 )
local cGreen  = Color( 46, 230, 168 )

local function InBox( p, mn, mx )
    return p.x >= mn.x and p.x <= mx.x and p.y >= mn.y and p.y <= mx.y and p.z >= mn.z and p.z <= mx.z
end

-- Infos d'affichage d'une zone (nom + couleur), portées par la zone elle-même.
local function ZoneInfo( key )
    local z = (BRS_GANG_ZONES or {})[key]
    if( not z ) then return nil end

    local col = cGold
    if( istable( z.color ) ) then
        col = Color( z.color[1] or 255, z.color[2] or 255, z.color[3] or 255 )
    end

    return { name = z.name or "?", color = col }
end

-- Zone dans laquelle se trouve le joueur local (nil sinon).
local function CurrentZoneKey()
    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return nil end

    local pos = ply:GetPos()
    for key, z in pairs( BRS_GANG_ZONES ) do
        if( z.min and z.max and InBox( pos, z.min, z.max ) ) then
            return key
        end
    end
    return nil
end

--[[ ------------------------------------------------- HUD haut d'écran ]]--

hook.Add( "HUDPaint", "BRS_GangZoneHUD", function()
    local key = CurrentZoneKey()
    if( not key ) then return end

    local cfg = ZoneInfo( key )
    if( not cfg ) then return end

    local terrColor = cfg.color or cGold
    local terr = BRS_GANG_TERRITORIES[key] or {}
    local contest = BRS_GANG_ZONE_CONTEST[key]

    -- Nom du propriétaire
    local ownerName, ownerFree = nil, true
    if( terr.Claimed and terr.GangID ) then
        ownerFree = false
        local gt = (BRICKS_SERVER_GANGS or {})[terr.GangID]
        ownerName = (gt and gt.Name) or nil
        if( not ownerName and isfunction( BRICKS_SERVER.Func.RequestTerritoryGangs ) ) then
            BRICKS_SERVER.Func.RequestTerritoryGangs()
            ownerName = "..."
        end
    end

    local E = Sunset and Sunset.Epure
    if( not E ) then return end
    local U = E.U

    local fTitre, fSous, fPetit = Sunset:CreateFont( "Bold", 20 ), Sunset:CreateFont( "Bold", 15 ), Sunset:CreateFont( "Bold", 14 )
    local _, hTitre = E.Largeur( "A", fTitre )
    local _, hSous = E.Largeur( "A", fSous )
    local _, hPetit = E.Largeur( "A", fPetit )
    local hBarre = math.max( 4, U( 5 ) )
    local hHaut = hTitre + hSous
    local h = hHaut + (contest and (U( 6 ) + hPetit + U( 4 ) + hBarre + 1) or 0)

    -- En haut a gauche : le centre est pris par la barre du HUD, la droite par le logo
    local x = U( 25 )
    local y = E.Pile( "hg", "famille_territoire", 4, h )

    -- trait de la couleur du territoire (le long du titre + propriétaire)
    local tx = x + E.Trait( x, y, hHaut, terrColor ) + U( 10 )
    E.Texte( string.upper( cfg.name or "?" ), fTitre, tx, y, cTxt, nil, TEXT_ALIGN_TOP )

    if( ownerFree ) then
        E.Texte( BRICKS_SERVER.Func.L( "gangZoneOwnerNone" ), fSous, tx, y + hTitre, cMuted, nil, TEXT_ALIGN_TOP )
    else
        local ow = E.Texte( "Contrôlé par ", fSous, tx, y + hTitre, cMuted, nil, TEXT_ALIGN_TOP )
        E.Texte( ownerName or "?", fSous, tx + ow, y + hTitre, cGold, nil, TEXT_ALIGN_TOP )
    end

    -- Barre de capture (contestation en cours), sous le nom
    if( contest ) then
        local bw = U( 260 )
        local by = y + hHaut + U( 6 )

        E.Texte( BRICKS_SERVER.Func.L( "gangZoneCapturing" ) .. " · " .. (contest.name or "?"), fPetit, x, by, cGreen, nil, TEXT_ALIGN_TOP )
        E.Texte( (contest.pct or 0) .. " %", fPetit, x + bw, by, cGreen, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
        E.Barre( x, by + hPetit + U( 4 ), bw, hBarre, (contest.pct or 0) / 100, cGreen )
    end
end )

--[[ ------------------------------------------------- contour 3D des zones proches ]]--

hook.Add( "PostDrawTranslucentRenderables", "BRS_GangZoneBoxes", function( bDepth, bSkybox )
    if( bSkybox ) then return end

    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return end

    -- RP : le contour n'est visible que quand on tient l'outil de zones (Territory Placer).
    local wep = ply:GetActiveWeapon()
    if( not IsValid( wep ) or wep:GetClass() ~= "gmod_tool" ) then return end
    if( ply:GetInfo( "gmod_toolmode" ) ~= "bricks_server_territory_placer" ) then return end

    local eyePos = ply:EyePos()
    local renderDist = BRICKS_SERVER.DEVCONFIG.GangZoneRenderDistance or 4000
    local renderDistSqr = renderDist * renderDist

    for key, z in pairs( BRS_GANG_ZONES ) do
        if( not z.min or not z.max ) then continue end

        local center = (z.min + z.max) * 0.5
        if( eyePos:DistToSqr( center ) > renderDistSqr ) then continue end

        local col = istable( z.color ) and Color( z.color[1] or 255, z.color[2] or 255, z.color[3] or 255 ) or cGold

        render.DrawWireframeBox( vector_origin, angle_zero, z.min, z.max, Color( col.r, col.g, col.b, 220 ), true )
    end
end )

