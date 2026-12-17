-- oink.industries
-- lua source: addons/opti_sunset_pepperspray/lua/dps/client/cl_hooks.lua
-- Display the Spray on the player screen
hook.Add('HUDPaint','DrawPPbaloon',function()

    local ply = LocalPlayer()
    if not ply.iSens then return end

    local iSens = ply.iSens
    local iBloom = ply.iBloom or 0
    local iRelation = ply.iRelation or 0

    -- Effet totalement dissipé : on coupe le rendu. Sans ce garde,
    -- DrawTexturedRect plein écran + DrawBloom tournent à chaque frame
    -- indéfiniment après une seule pulvérisation.
    if iSens <= 0 and iRelation <= 0 and iBloom >= 1 then return end

    surface.SetDrawColor( ColorAlpha(color_white, iSens/2) )
    surface.DrawTexturedRect( 0, 0, ScrW(), ScrH() )

        -- DrawColorModify est commenté en aval : on n'alloue plus la table
        -- tColorsModif à chaque frame (code mort).

        DrawBloom( iBloom, 5, 9, 9, 1, 1, 1, 0.9, 0.9 )
    --	DrawMotionBlur( 110.35, LocalPlayer().iAlpha, 0)
    --	DrawMotionBlur( 0.35, LocalPlayer().iRelation, 0)

end)
