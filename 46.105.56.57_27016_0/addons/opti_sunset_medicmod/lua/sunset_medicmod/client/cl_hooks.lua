-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/client/cl_hooks.lua
local tPoisonEffect = {

	[ "$pp_colour_addr" ] = 0.3,
	[ "$pp_colour_addg" ] = 0.3,
	[ "$pp_colour_addb" ] = 0,
	[ "$pp_colour_brightness" ] = 0,
	[ "$pp_colour_contrast" ] = 1,
	[ "$pp_colour_colour" ] = 0.8,
	[ "$pp_colour_mulr" ] = 0,
	[ "$pp_colour_mulg" ] = 0,
	[ "$pp_colour_mulb" ] = 0

}

-- Like GTA V death
local cColorModel = {r = 0.239, g = 0.340, b = 0.409}
local iColorPlus = 0.1
local iColorMinus = 2.5

local tAliveEffect = {

    [ "$pp_colour_addr" ] = cColorModel.r * iColorPlus * iColorMinus,
    [ "$pp_colour_addg" ] = cColorModel.g * iColorPlus * iColorMinus,
    [ "$pp_colour_addb" ] = cColorModel.b * iColorPlus * iColorMinus,
    [ "$pp_colour_brightness" ] = 0,
    [ "$pp_colour_contrast" ] = 0.6,
    [ "$pp_colour_colour" ] = 0,
    [ "$pp_colour_mulr" ] = 0,
    [ "$pp_colour_mulg" ] = 0,
    [ "$pp_colour_mulb" ] = 0

}
	
-- Cache des matériaux Imgur : on les récupère une seule fois au chargement
-- au lieu d'allouer une closure + faire un lookup d'URL à chaque frame du HUD.
local mPoisonIcon, mComaIcon, mMedicIcon
WasiedImgur:GetMaterial("https://i.imgur.com/c9o4iBI.png", function(m) mPoisonIcon = m end)
WasiedImgur:GetMaterial("https://i.imgur.com/ZhgU3Li.png", function(m) mComaIcon = m end)
WasiedImgur:GetMaterial("https://i.imgur.com/eA1N2gM.png", function(m) mMedicIcon = m end)

-- When a player is poisoned, we show the effect for it
hook.Add("RenderScreenspaceEffects", "SMedicMod:RenderScreenspaceEffects", function()

    if LocalPlayer():IsPoisoned() then
        
        DrawColorModify( tPoisonEffect )
        DrawMotionBlur( 0.1, 0.7, 0.05 )

    end

    -- Zone GF / purge : pas d'effet ecran de mort (gere par sunseteasy_zonegf / sunseteasy_purge)
    if not LocalPlayer():Alive() and not LocalPlayer():GetNWBool("ZoneGF:InZone", false) and not GetGlobalBool("SPurge:Active", false) then
        tAliveEffect[ "$pp_colour_addr" ] = math.abs(math.sin( CurTime() * 1.8 )) * 0.2
        DrawColorModify( tAliveEffect )
    end

end)

-- When a player is poisoned, we show the HUD for it
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de
-- boîtes bleues pour le coma, textes sans fond, barre de soin fine.
local iAlphaLerp = 0
local cPoison = Color(46, 230, 168)
local cSoin = Color(46, 230, 168)

hook.Add("HUDPaint", "SMedicMod:HUDPaint", function()

    local E = Sunset and Sunset.Epure
    if not E then return end

    local ply = LocalPlayer()
    local U = E.U

    if ply:IsPoisoned() then

        local fPoison = Sunset:CreateFont("Bold", 24)
        local iIco = U(32)
        -- en bas à droite, au-dessus des munitions (et de « SAFEZONE » s'il est affiché)
        local cy = E.Pile("bd", "poison", 2, iIco) + iIco / 2
        local x = Sunset.ScrW - U(20) - E.Largeur("Empoisonné", fPoison)

        E.Texte("Empoisonné", fPoison, x, cy, cPoison)
        if mPoisonIcon then
            E.Image(mPoisonIcon, x - U(10) - iIco, cy - iIco / 2, iIco, iIco)
        end

    end

    -- Zone GF : pas d'ecran de coma (alpha force a 0 -> tout le bloc disparait)
    iAlphaLerp = (ply:GetNWBool("ZoneGF:InZone", false) or GetGlobalBool("SPurge:Active", false)) and 0
        or Lerp(FrameTime() * 6, iAlphaLerp, (not ply:Alive() and 255 or 0))

    -- SUNSET PERF 29/10/2026 : l'ecran de coma n'est plus dessine chez les vivants (alpha sous 1 :
    -- rien de visible). Les deux polices restent creees ici (Sunset:CreateFont les cree au premier appel).
    local fComa, fComaSous = Sunset:CreateFont("Bold", 26), Sunset:CreateFont("Bold", 20)
    if iAlphaLerp >= 1 then

        local fA = iAlphaLerp / 255
        local cx = Sunset.ScrW / 2

        if mComaIcon then
            surface.SetMaterial(mComaIcon)
            surface.SetDrawColor(0, 0, 0, 150 * fA)
            surface.DrawTexturedRectRotated(cx + math.max(1, U(1)), Sunset.ScrH - RY(232) + math.max(1, U(2)), RX(64), RY(64), math.sin(CurTime() * 2) * 10)
            surface.SetDrawColor(255, 255, 255, iAlphaLerp)
            surface.DrawTexturedRectRotated(cx, Sunset.ScrH - RY(232), RX(64), RY(64), math.sin(CurTime() * 2) * 10)
        end

        local iDeathTime = ply:GetDeathTime()
        local sSous
        if ply:IsCantBeRevived() then
            sSous = "Vous avez été pris en charge par un médecin"
        elseif iDeathTime == 0 then
            sSous = "Appuyez sur n'importe quelle touche pour réapparaître"
        else
            sSous = ("Vous devez attendre %i secondes avant de réapparaître"):format(iDeathTime)
        end

        E.Texte("VOUS ÊTES DANS LE COMA", fComa, cx, Sunset.ScrH - RY(172), E.cTexte, TEXT_ALIGN_CENTER, nil, fA)
        E.Texte(sSous, fComaSous, cx, Sunset.ScrH - RY(142), iDeathTime == 0 and E.cAmbre or E.cGris, TEXT_ALIGN_CENTER, nil, fA)

    end

    if SMedicMod.Config.MedicTeams[team.GetName(ply:Team())] and ply:Alive() then

        local fDist = Sunset:CreateFont("Bold", 20)

        for i, p in ipairs(player.GetAll()) do

            if p == ply then continue end
            if not IsValid(p) or p:Alive() then continue end
    
            if p:IsCantBeRevived() then continue end

            -- Zone GF : pas de reperes medecin (mort geree par sunseteasy_zonegf, respawn auto)
            if p:GetNWBool("ZoneGF:InZone", false) or GetGlobalBool("SPurge:Active", false) then continue end

            local vecPos = p:GetRagdollPos()
    
            local tScreen = vecPos:ToScreen()
            local x, y = tScreen.x, tScreen.y
            local iDistance = vecPos:DistToSqr(ply:GetPos())

            E.Texte(Sunset:ConvertMeters(iDistance), fDist, x, y - Sunset:RY(10), E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            if mMedicIcon then
                E.Image(mMedicIcon, x - RX(20), y - RY(50), math.Round(RX(40)), math.Round(RY(40)))
            end

        end

    end

    if ply:GetNWBool("SMedicMod:IsHealing", false) then

        local sPoints = ""
        local iPointsCount = math.floor(CurTime() % 3) + 1

        for i = 1, iPointsCount do sPoints = sPoints .. "." end
        local fFrac = math.Clamp(ply:GetNWInt("SMedicMod:HealTime", 0) / SMedicMod.Config.TimeToHeal, 0, 1)

        -- l'écran noir reste (le joueur est sur la table de soin), le reste passe en fin
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, Sunset.ScrW, Sunset.ScrH)

        local cx, cy = Sunset.ScrW / 2, Sunset.ScrH / 2
        local wB, hB = U(320), math.max(4, U(5))
        local sTexte = "Vous êtes en train de vous faire soigner"
        local fSoin = Sunset:CreateFont("Bold", 24)
        local wTexte = E.Largeur(sTexte, fSoin)
        E.Texte(sTexte .. sPoints, fSoin, cx - wTexte / 2, cy - U(8), E.cTexte)
        -- piste claire : sur l'écran noir, la piste sombre d'E.Barre ne se verrait pas
        surface.SetDrawColor(255, 255, 255, 45)
        surface.DrawRect(math.Round(cx - wB / 2), cy + U(22), wB, hB)
        surface.SetDrawColor(cSoin)
        surface.DrawRect(math.Round(cx - wB / 2), cy + U(22), math.Round(wB * fFrac), hB)
        E.Texte(math.floor(fFrac * 100) .. " %", Sunset:CreateFont("Bold", 18), cx + wB / 2 + U(12), cy + U(22) + hB / 2, E.cTexte)

    end

end)

-- When a ragdoll need to be transported to the hospital
-- ents.FindByClass est coûteux (alloue une table + scan), on met le résultat
-- en cache 0,5 s au lieu de le refaire à chaque frame.
local tRagdollCache, fNextRagdollScan = {}, 0
hook.Add("PostDrawTranslucentRenderables", "SMedicMod:PostDrawTranslucentRenderables", function()

    if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

    if CurTime() > fNextRagdollScan then
        tRagdollCache = ents.FindByClass("prop_ragdoll")
        fNextRagdollScan = CurTime() + 0.5
    end

    for i, e in ipairs(tRagdollCache) do
        
        if not IsValid(e) then continue end
        if not IsValid(e:GetRagdollOwner()) then continue end

        local pOwner = e:GetRagdollOwner()
        if not pOwner:WantRespawnAtHospital() then continue end

        local vecPos = e:GetPos() + e:GetUp() * 50.5
        local angPos = Angle(0, math.sin(CurTime() * 2) * 5 + LocalPlayer():EyeAngles().y - 90, 90)
    
        if LocalPlayer():GetPos():DistToSqr(e:GetPos()) > 500 ^ 2 then return end
    
        cam.Start3D2D(vecPos, angPos, 0.05)
    
            draw.SimpleText("Transporter le corps à l'hopital", Sunset:CreateFont("Bold", 60), 0, 300, color_white, 1, 1)
    
        cam.End3D2D()

    end

end)
