-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "SDeliverys:OnScreenSizeChanged", function()

    SDeliverys.ScrW = ScrW()
    SDeliverys.ScrH = ScrH()

    SDeliverys.tRegistedFonts = {}

end)

-- Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et trait
-- de couleur. Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut
-- se charger apres ce fichier).
local E

-- Marqueur "GPS" dans le monde : le titre et la distance contoures au-dessus du
-- point, et un petit trait qui bat pour montrer l'endroit exact.
-- Caché si le point est derrière le joueur (la distance reste dans le récapitulatif).
local function DrawWorldBeacon(vWorldPos, sTitle, sDistance, cAccent)

    local vScreen = vWorldPos:ToScreen()
    if not vScreen.visible then return end

    local U = E.U
    local x, y = vScreen.x, vScreen.y

    local hTrait = U(12)
    local yTrait = y - U(8) - hTrait
    E.Trait(x - math.max(3, U(3)) / 2, yTrait, hTrait, cAccent, 0.55 + 0.45 * math.abs(math.sin(CurTime() * 3)))
    E.Texte(sDistance, Sunset:CreateFont("Bold", 15), x, yTrait - U(3), cAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    E.Texte(sTitle, Sunset:CreateFont("Bold", 17), x, yTrait - U(21), E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

end

-- Draw the delivery HUD
hook.Add("HUDPaint", "SDeliverys:HUDPaint", function()

    if not LocalPlayer():Alive() then return end

    E = E or (Sunset and Sunset.Epure)
    if not E then return end

    local bIsDelivering = LocalPlayer():IsOnDelivery()
    local vecPointPos = LocalPlayer():GetDeliveryPoint()

    if bIsDelivering then
        
        if not SDeliverys.Config.DeliveryJobs[team.GetName(LocalPlayer():Team())] then return end

        local iDistance = LocalPlayer():GetPos():DistToSqr(vecPointPos)

        -- recapitulatif en haut a gauche, range avec les autres (E.Pile, 5 = metier)
        local U = E.U
        local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
        local hTitre, hLigne = U(22), U(20)
        local h = hTitre + 3 * hLigne
        local x = U(25)
        local y = E.Pile("hg", "livreur", 5, h)
        local xT = x + E.Trait(x, y + U(2), h - U(4), E.cBleu) + U(9)

        local tw = E.Texte("LIVRAISON", pTitre, xT, y + hTitre / 2, E.cTexte)
        E.Texte(("%i / %i"):format(LocalPlayer():GetDeliveryStage(), LocalPlayer():GetMaxMissions()), pPetit, xT + tw + U(9), y + hTitre / 2, E.cBleu)

        local xVal = xT + (E.Largeur("Distance", pPetit)) + U(14)
        local ly = y + hTitre + hLigne / 2
        E.Texte("Point", pPetit, xT, ly, E.cGris)
        E.Texte(tostring(LocalPlayer():GetDeliveryPointName()), pVal, xVal, ly, E.cTexte)
        E.Texte("Objet", pPetit, xT, ly + hLigne, E.cGris)
        E.Texte(tostring(LocalPlayer():GetDeliveryPackage()), pVal, xVal, ly + hLigne, E.cTexte)
        E.Texte("Distance", pPetit, xT, ly + hLigne * 2, E.cGris)
        E.Texte(Sunset:ConvertMeters(iDistance), pVal, xVal, ly + hLigne * 2, E.cBleu)

        DrawWorldBeacon(vecPointPos, "Point de livraison", Sunset:ConvertMeters(iDistance), E.cBleu)

    else
        
        if not SDeliverys.Config.DeliveryJobs[team.GetName(LocalPlayer():Team())] then return end
            
        -- SUNSET PERF 24/09/2026 : PNJ mis en cache (FindNPC = ents.FindByClass a
        -- chaque image). On ne recherche que si le cache est invalide, 1x/s max.
        local eDeliveryNPC = SDeliverys.eCachedNPC
        if not IsValid(eDeliveryNPC) then
            if (SDeliverys.fNextNPCSearch or 0) > CurTime() then return end
            SDeliverys.fNextNPCSearch = CurTime() + 1
            eDeliveryNPC = SDeliverys:FindNPC()
            SDeliverys.eCachedNPC = eDeliveryNPC or nil
        end
        if not IsValid(eDeliveryNPC) then return end

        local vecNPCpos = eDeliveryNPC:GetPos() + Vector(0, 0, 70)
        local iDistance = LocalPlayer():GetPos():DistToSqr(vecNPCpos)

        DrawWorldBeacon(vecNPCpos, "PDG de l'entreprise", Sunset:ConvertMeters(iDistance), E.cVert)

    end

    local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
    local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})

    local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "sdeliverys_config")
    if bIsUsingTool then

        if #SDeliverys.tToolData == 0 then return end

        for i, t in ipairs(SDeliverys.tToolData) do

            local x, y = t.vecPos:ToScreen().x, t.vecPos:ToScreen().y
            local iDistance = LocalPlayer():GetPos():DistToSqr(t.vecPos)
        
            draw.SimpleText(Sunset:ConvertMeters(iDistance), SDeliverys:Font("Medium", 22), x, y - RY(10), color_white, 0, 0)
            draw.SimpleText(("Point n°%i"):format(i), SDeliverys:Font("Bold", 25), x, y + RY(5), color_white, 0, 0)
        
        end

	end

end)    

-- Draw a sphere when a player use the tool in the world
hook.Add("PostDrawTranslucentRenderables", "SDeliverys:PostDrawTranslucentRenderables", function()

    local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
    local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})

    local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "sdeliverys_config")
    if bIsUsingTool then

        local vecEndPos = LocalPlayer():GetEyeTrace().HitPos
        SDeliverys:Draw3D2DSphere(vecEndPos, 60, SDeliverys:GetColor("blue_bg1"), 2500, 30)

        if not SDeliverys.tToolData or #SDeliverys.tToolData == 0 then return end

        for i, t in ipairs(SDeliverys.tToolData) do
            SDeliverys:Draw3D2DSphere(t.vecPos, 60, SDeliverys:GetColor("blue_bg1"), 2000, 30)
        end

	end

    local bIsDelivering = LocalPlayer():IsOnDelivery()
    local vecPointPos = LocalPlayer():GetDeliveryPoint()
    
    if bIsDelivering then
        SDeliverys:Draw3D2DSphere(vecPointPos, 60, SDeliverys:GetColor("blue_bg1"), 1500, 30)
    end
		
end)
