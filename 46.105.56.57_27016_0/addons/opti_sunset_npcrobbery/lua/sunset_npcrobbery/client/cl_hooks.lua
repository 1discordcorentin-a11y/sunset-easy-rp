-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/sunset_npcrobbery/client/cl_hooks.lua
local fBarLerp = 0

-- Fonts are cached once instead of being rebuilt every frame
local fHUD, fHUDBold, fPetit

-- Called when a new robbery start
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : textes
-- sans fond, barre fine à la place de la grosse barre blanche. L'alerte de la police se range
-- en haut au centre, la progression du braquage en bas au centre (Sunset.Epure.Pile).
hook.Add("HUDPaint", "SNR:HUDPaint", function()

    local E = Sunset and Sunset.Epure
    if not E then return end

    fHUD = fHUD or Sunset:CreateFont("Bold", 20)
    fHUDBold = fHUDBold or Sunset:CreateFont("Bold", 18)
    fPetit = fPetit or Sunset:CreateFont("Bold", 16)

    if SNR.Config.PoliceTeams[team.GetName(LocalPlayer():Team())] and #SNR.tRobberys > 0 then

        local _, hTexte = E.Largeur("Ay", fHUD)
        local y = E.Pile("hc", "braquage", 5, hTexte)
        local sTexte = "Un braquage vient d'être signalé !"
        local wTexte = E.Largeur(sTexte, fHUD)
        local x = math.Round(Sunset.ScrW / 2 - wTexte / 2)
        E.Trait(x - E.U(13), y, hTexte, E.cRouge, 0.45 + 0.55 * math.abs(math.sin(CurTime() * 5)))
        E.Texte(sTexte, fHUD, x, y, E.cTexte, nil, TEXT_ALIGN_TOP)

        for i, t in ipairs(SNR.tRobberys) do
            
            if t.bBool then
                    
            	local vecPos = t.vecEntPos:ToScreen()
    
                if not vecPos.visible then continue end
                local x, y = vecPos.x, vecPos.y

                local iDistance = SNR:GetDistance(LocalPlayer():GetPos(), t.vecEntPos)
                E.Texte(SNR:ConvertMeters(iDistance), fHUD, x, y + Sunset:RY(32), E.cAmbre, TEXT_ALIGN_CENTER)

            end
               
        end

    end

    if SNR.tRobberysZones then

        for e, b in pairs(SNR.tRobberysZones) do

            if not IsValid(e) then continue end
            if not b then continue end

            local iTime = e:GetNWInt("SNR:TimeRobbery", 0)
            local fFrac = math.Clamp(iTime / (SNR.Config.TimeBeforeBags or 60), 0, 1)
            fBarLerp = Lerp(math.min(1, FrameTime() * 3), fBarLerp, fFrac)

            local U = E.U
            local wB, hB = U(240), math.max(4, U(5))
            local h = U(40)
            local y = E.Pile("bc", "braquage", 3, h)
            local cx = Sunset.ScrW / 2
            local xB = math.Round(cx - wB / 2)

            E.Texte("BRAQUAGE EN COURS", fPetit, cx, y + U(9), E.cTexte, TEXT_ALIGN_CENTER)
            E.Barre(xB, y + h - hB - U(8), wB, hB, fBarLerp, E.cAmbre)
            E.Texte(("%i %%"):format(math.Round(fFrac * 100)), fHUDBold, xB + wB + U(12), y + h - hB / 2 - U(8), E.cTexte)

            break -- une seule barre à l'écran

        end

    end

end)
