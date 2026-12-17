-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/client/cl_hud.lua
-- Barre de timing affichee quand un policier vise une fading door avec le belier epaule

SDR = SDR or {}

local tZoneColors = {
    [SDR.ZONE_GREEN]  = Color(46, 204, 113),
    [SDR.ZONE_ORANGE] = Color(230, 126, 34),
    [SDR.ZONE_RED]    = Color(192, 57, 43)
}

local tZoneTexts = {
    [SDR.ZONE_GREEN]  = "PARFAIT",
    [SDR.ZONE_ORANGE] = "PRESQUE",
    [SDR.ZONE_RED]    = "MANQUE"
}

local tBlockedTexts = {
    [SDR.STATUS_NO_WARRANT] = "Le propriétaire doit être recherché pour enfoncer cette porte",
    [SDR.STATUS_ALREADY]    = "Cette porte est déjà enfoncée"
}

-- La porte visee est-elle une fading door a portee du belier ?
function SDR:GetAimedDoor()
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return nil end

    local wWeapon = pPlayer:GetActiveWeapon()
    if not IsValid(wWeapon) or not wWeapon.IsDarkRPDoorRam then return nil end
    if wWeapon.GetIronsights and not wWeapon:GetIronsights() then return nil end

    local tTrace = pPlayer:GetEyeTrace()
    if not SDR:IsFadingDoor(tTrace.Entity) then return nil end
    if pPlayer:EyePos():DistToSqr(tTrace.HitPos) > SDR.Config.MaxDistance ^ 2 then return nil end

    -- Porte deja ouverte : il n'y a plus rien a taper
    if bKeypads.FadingDoors:IsFaded(tTrace.Entity) then return nil end

    return tTrace.Entity
end

-- Style "Epure" du serveur (13/12/2026) : pas de fond, textes contoures et trait de
-- couleur (outils Sunset.Epure de la lib). La jauge de timing reste une vraie jauge,
-- plus fine, avec un bord sombre pour rester lisible sur un decor clair.
local function Rect(x, y, w, h, c, a)
    surface.SetDrawColor(c.r, c.g, c.b, a or 255)
    surface.DrawRect(math.Round(x), math.Round(y), math.Round(w), math.Round(h))
end

local cNoir = Color(0, 0, 0)

hook.Add("HUDPaint", "SDR:Minigame", function()

    local eDoor = SDR:GetAimedDoor()
    if not eDoor then return end

    -- C'est le serveur qui dit si la porte est enfoncable (le mandat n'est pas une
    -- information client) : tant qu'il n'a pas repondu, on n'affiche rien.
    local iStatus = SDR:GetStatus(eDoor)
    if not iStatus then return end

    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U

    local iWidth, iHeight = U(420), math.max(8, U(12))
    local x, y = math.Round((ScrW() - iWidth) / 2), math.floor(ScrH() * .72)

    -- Porte non enfoncable : on explique pourquoi, et ce qu'il reste a faire
    if iStatus ~= SDR.STATUS_OK then
        local tData = SDR:GetStatusData(eDoor)
        local bCanRequest = iStatus == SDR.STATUS_NO_WARRANT and tData and tData.ownerID ~= nil

        local sRaison = tBlockedTexts[iStatus] or "Porte inaccessible"
        local sAide = bCanRequest and ("Mettre %s en recherche"):format(tData.ownerName or "le propriétaire") or nil
        local pTitre, pRaison, pAide = Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 17), Sunset:CreateFont("Bold", 14)

        local wBloc = (E.Largeur(sRaison, pRaison))
        if sAide then wBloc = math.max(wBloc, E.LargeurTouche("CLIC GAUCHE", 12) + U(8) + (E.Largeur(sAide, pAide))) end
        local hTitre, hRaison, hAide = U(18), U(24), U(28)
        local hBloc = hTitre + hRaison + (sAide and hAide or 0)
        local bx, by = math.Round((ScrW() - wBloc - U(12)) / 2), y - U(24)

        E.Trait(bx, by + U(2), hBloc - U(4), tZoneColors[SDR.ZONE_RED])
        local tx = bx + U(12)
        E.Texte("BÉLIER", pTitre, tx, by + hTitre / 2, E.cGris)
        E.Texte(sRaison, pRaison, tx, by + hTitre + hRaison / 2, E.cTexte)

        -- Le clic gauche ne sert a rien ici : on le recycle en demande de mandat
        if sAide then
            local cy = by + hTitre + hRaison + hAide / 2
            local iCapW = E.Touche(tx, cy, "CLIC GAUCHE", 12)
            E.Texte(sAide, pAide, tx + iCapW + U(8), cy, E.cGris)
        end

        return
    end

    -- Titre, et a droite l'etat de la porte : progression deja infligee
    local yTitre = y - U(16)
    E.Texte("BÉLIER", Sunset:CreateFont("Bold", 15), x, yTitre, E.cTexte)

    local fProgress = math.Clamp(SDR:GetProgress(eDoor) / SDR.Config.ProgressNeeded, 0, 1)
    local iStateW, iStateH = U(150), math.max(3, U(4))
    E.Texte("PORTE", Sunset:CreateFont("Bold", 12), x + iWidth - iStateW - U(8), yTitre, E.cGris, TEXT_ALIGN_RIGHT)
    E.Barre(x + iWidth - iStateW, yTitre - iStateH / 2, iStateW, iStateH, fProgress, E.cOrange)

    -- Jauge : rouge de bout en bout, puis orange, puis vert au centre
    Rect(x - 1, y - 1, iWidth + 2, iHeight + 2, cNoir, 190)
    Rect(x, y, iWidth, iHeight, tZoneColors[SDR.ZONE_RED])

    local iOrangeW = iWidth * SDR.Config.OrangeSize * 2
    Rect(x + (iWidth - iOrangeW) / 2, y, iOrangeW, iHeight, tZoneColors[SDR.ZONE_ORANGE])

    local iGreenW = iWidth * SDR.Config.GreenSize * 2
    Rect(x + (iWidth - iGreenW) / 2, y, iGreenW, iHeight, tZoneColors[SDR.ZONE_GREEN])

    -- Dernier coup porte : marqueur qui s'efface
    local tShot = SDR.LastShot
    if tShot and CurTime() - tShot.time < 1.2 then
        local fAlpha = math.Clamp((1.2 - (CurTime() - tShot.time)) / 1.2, 0, 1)
        local cColor = tShot.zone and tZoneColors[tShot.zone] or color_white

        local mw = math.max(3, U(3))
        Rect(x + iWidth * tShot.pos - mw / 2 - 1, y - U(7) - 1, mw + 2, iHeight + U(14) + 2, cNoir, 170 * fAlpha)
        Rect(x + iWidth * tShot.pos - mw / 2, y - U(7), mw, iHeight + U(14), cColor, 255 * fAlpha)

        if tShot.zone then
            E.Texte(tShot.opened and "PORTE ENFONCÉE" or tZoneTexts[tShot.zone], Sunset:CreateFont("Bold", 24), ScrW() / 2, y - U(52), cColor, TEXT_ALIGN_CENTER, nil, fAlpha)
        end
    end

    -- Curseur
    local fCooldown = SDR:GetCooldown()
    local bReady = fCooldown <= 0

    local cw = math.max(4, U(5))
    local cx = x + iWidth * SDR:GetCursorPos(CurTime()) - cw / 2
    Rect(cx - 1, y - U(5) - 1, cw + 2, iHeight + U(10) + 2, cNoir, bReady and 200 or 80)
    Rect(cx, y - U(5), cw, iHeight + U(10), color_white, bReady and 255 or 90)

    -- Rechargement du coup : jauge qui se remplit sous la barre
    if not bReady then
        E.Barre(x, y + iHeight + U(8), iWidth, math.max(2, U(3)), 1 - (fCooldown / SDR.Config.HitCooldown), E.cGris)
    end

    E.Texte(bReady and "Clic gauche quand le curseur est au centre" or ("Bélier prêt dans %.1f s"):format(fCooldown), Sunset:CreateFont("Bold", 14),
        ScrW() / 2, y + iHeight + U(26), bReady and E.cTexte or E.cGris, TEXT_ALIGN_CENTER)

end)

