-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/client/cl_hooks.lua
MKFishs.tPlayerInventory = MKFishs.tPlayerInventory or {}
MKFishs.tInventoryCounts = MKFishs.tInventoryCounts or {}
MKFishs.tFishingZones = MKFishs.tFishingZones or {}
MKFishs.tToolConfig = MKFishs.tToolConfig or {}

-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKFishs:OnScreenSizeChanged", function()

    MKFishs.ScrW = ScrW()
    MKFishs.ScrH = ScrH()

    MKFishs.tRegistedFonts = {}

end)

-- Sac de peche, consigne et peche en cours.
-- Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et trait
-- de couleur. Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut
-- se charger apres ce fichier). Le sac n'affiche que les poissons qu'on a.
local E
local fBarLerp = 0
local iAlphaText = 0
hook.Add("HUDPaint", "MKFishs:HUDPaint", function()

    local ply = LocalPlayer()
    if not ply:Alive() then return end
    if not MKFishs.Config.FishingJobs[team.GetName(ply:Team())] then return end

    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local U = E.U

    local tInvCounts = MKFishs.tInventoryCounts
    local tFishsConfig = MKFishs.Config.FishsTypes

    -- sac : une ligne par sorte de poisson qu'on a, le total a cote du titre
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne = U(22), U(20)

    local iLignes, iTotal, wNb, wNom = 0, 0, 0, 0
    for i, t in ipairs(tFishsConfig) do
        local c = tInvCounts[t.sFishName]
        if c and (c.count or 0) > 0 then
            iLignes = iLignes + 1
            iTotal = iTotal + (c.total or 0)
            wNb = math.max(wNb, (E.Largeur("x" .. c.count, pVal)))
            wNom = math.max(wNom, (E.Largeur(t.sFishName, pVal)))
        end
    end

    local h = hTitre + iLignes * hLigne
    local x = U(25)
    local y = E.Pile("hg", "peche", 5, h)
    local xT = x + E.Trait(x, y + U(2), h - U(4), E.cBleu) + U(9)

    local tw = E.Texte("SAC DE PÊCHE", pTitre, xT, y + hTitre / 2, E.cTexte)
    if iLignes == 0 then
        E.Texte("vide", pPetit, xT + tw + U(9), y + hTitre / 2, E.cGris)
    else
        E.Texte(DarkRP.formatMoney(iTotal), pPetit, xT + tw + U(9), y + hTitre / 2, E.cVert)
    end

    local ly = y + hTitre + hLigne / 2
    for i, t in ipairs(tFishsConfig) do
        local c = tInvCounts[t.sFishName]
        if c and (c.count or 0) > 0 then
            E.Texte("x" .. c.count, pVal, xT, ly, E.cBleu)
            E.Texte(t.sFishName, pVal, xT + wNb + U(8), ly, E.cTexte)
            E.Texte(DarkRP.formatMoney(c.total or 0), pPetit, xT + wNb + U(8) + wNom + U(14), ly, E.cGris)
            ly = ly + hLigne
        end
    end

    local iFrameTime = FrameTime()

    -- consigne dans une zone de peche (en haut au centre, rangee avec les annonces)
    local bInZone = ply:GetNWBool("MKFishs:InFishingZone", false)
    iAlphaText = Lerp(iFrameTime * 8, iAlphaText, (bInZone and 255 or 0))

    if iAlphaText > 3 then
        local eActiveWeapon = ply:GetActiveWeapon()
        local bCanne = IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "mkfishs_rod"
        local hy = E.Pile("hc", "peche_consigne", 7, U(24))
        E.Texte(bCanne and "Clic gauche pour pêcher" or "Prenez votre canne à pêche en main", Sunset:CreateFont("Bold", 17),
            ScrW() / 2, hy + U(12), E.cTexte, TEXT_ALIGN_CENTER, nil, iAlphaText / 255)
    end

    -- peche en cours : barre fine sous le viseur, et la touche de la peche automatique
    local bIsFishing = ply:GetNWBool("MKFishs:FishingPlayer", false)
    if bIsFishing then
        
        local iFishingTime = (MKFishs.Config.FishingTime or 5)
        local iTime = math.min(ply:GetNWInt("MKFishs:FishingTime", 0), iFishingTime)
        local bAutoFish = ply:GetNWBool("MKFishs:AutoFishing", false)

        local iPercentage = math.Round(iTime / iFishingTime * 100)
        fBarLerp = Lerp(iFrameTime * 3, fBarLerp, math.Clamp(iPercentage / 100, 0, 1))

        local iBas = E.Action("PÊCHE EN COURS", ("%i %%"):format(iPercentage), fBarLerp, E.cAmbre)

        local sAuto = bAutoFish and "Arrêter la pêche automatique" or "Lancer la pêche automatique"
        local pAuto = Sunset:CreateFont("Bold", 14)
        local kw = E.LargeurTouche("E", 12)
        local ax = (ScrW() - kw - U(8) - (E.Largeur(sAuto, pAuto))) / 2
        local ay = iBas + U(20)
        E.Touche(ax, ay, "E", 12)
        E.Texte(sAuto, pAuto, ax + kw + U(8), ay, bAutoFish and E.cVert or E.cGris)

    else
        fBarLerp = 0
    end

end)

-- Draw a box in the world
hook.Add("PostDrawTranslucentRenderables", "MKFishs:PostDrawTranslucentRenderables", function()

    local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
    local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})

    local tToolConfig = MKFishs.tToolConfig
    local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "mkfishs_config")
	
    if bIsUsingTool and tToolConfig.bShouldDrawBox then

        local vecEndPos = (isvector(tToolConfig.vecEndPos) and tToolConfig.vecEndPos or LocalPlayer():GetEyeTrace().HitPos)
        render.SetColorMaterial()

        cam.IgnoreZ(true)
		    render.DrawWireframeBox(Vector(), Angle(), tToolConfig.vecStartPos, vecEndPos, color_white)
        cam.IgnoreZ(false)

	end
		
end)
