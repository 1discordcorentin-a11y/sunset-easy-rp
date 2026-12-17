-- oink.industries
-- lua source: addons/opti_sunset_pepperspray/lua/dps/client/cl_functions.lua
-- Make the player screen good
function DPS:MakeScreenNice()

    timer.Create('DPS:ScreenGood2', 0.05, 0,function()

        local ply = LocalPlayer()

        if ply.iSens and ply.iSens > 0 then
            ply.iSens = ply.iSens - 2
        end

        if ply.iAlpha and ply.iAlpha > 0 then
            ply.iAlpha = ply.iAlpha - 2
        end

        if ply.iRelation and ply.iRelation > 0 then
            ply.iRelation = ply.iRelation - 0.02
        end

        if ply.iBloom and ply.iBloom < 1 then
            ply.iBloom = ply.iBloom + 0.01
        end

        -- Tout est revenu à la normale : on arrête le timer 20Hz
        -- (sinon il tourne indéfiniment sur le client de la victime)
        if (ply.iSens or 0) <= 0 and (ply.iAlpha or 0) <= 0
            and (ply.iRelation or 0) <= 0 and (ply.iBloom or 1) >= 1 then
            timer.Remove('DPS:ScreenGood2')
        end

    end)

end
