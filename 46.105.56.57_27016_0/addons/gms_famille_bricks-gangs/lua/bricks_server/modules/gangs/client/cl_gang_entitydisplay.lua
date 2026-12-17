-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_entitydisplay.lua
local circleSize = 50
-- SUNSET PERF 24/09/2026 : l'anneau etait recalcule a chaque image et pour chaque joueur
-- (DrawArc = 722 triangles et ~1450 tables par appel). Meme centre, rayon et epaisseur
-- qu'avant, mais calcule une seule fois avec 36 segments (roughness 10 degres).
local ringArc
hook.Add( "PostPlayerDraw", "BricksServerHooks_PostPlayerDraw_DrawGangEntityDisplay", function( ply )
    if( not LocalPlayer():HasGang() ) then return end

    if( not IsValid( ply ) or not ply:Alive() or ply == LocalPlayer() ) then return end

    local drawColor

    if( ply:HasGang() and ply:GetGangID() == LocalPlayer():GetGangID() ) then 
        drawColor = BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen
    elseif( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
        local associationType = LocalPlayer():GetGangAssociationWith( ply )
        if( associationType ) then 
            drawColor = (BRICKS_SERVER.DEVCONFIG.GangAssociationTypes[associationType] or {}).Color
        end
    end
    
	if( not drawColor ) then return end
    
    local Distance = LocalPlayer():GetPos():DistToSqr( ply:GetPos() )
    if( Distance > BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"] ) then return end

    cam.Start3D2D( ply:GetPos() + Vector(0, 0, 0.5), ply:GetAngles(), 0.5 )
        local AlphaMulti = 1-(Distance/BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"])
        surface.SetAlphaMultiplier( AlphaMulti )
            -- SUNSET PERF 24/09/2026 : geometrie en cache au lieu de DrawArc (voir en haut du fichier)
            if( not ringArc ) then
                ringArc = BRICKS_SERVER.Func.PrecachedArc( 0, 0, circleSize/1.5, 4, 0, 360, 10 )
            end
            BRICKS_SERVER.Func.DrawCachedArc( ringArc, drawColor )
        surface.SetAlphaMultiplier( 1 )
    cam.End3D2D()
end )
