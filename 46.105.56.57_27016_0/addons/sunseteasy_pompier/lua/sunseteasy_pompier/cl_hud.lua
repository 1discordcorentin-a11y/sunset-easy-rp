-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_hud.lua
--[[
    SunsetEasyRP - Pompiers
    Client : recapitulatif en haut a gauche (pompiers en service seulement)

    Style "Epure" du serveur (13/12/2026) : pas de boite, un trait de couleur
    (qui bat quand il y a le feu), du texte contoure (outils Sunset.Epure de la
    lib). Range avec les autres affichages du haut gauche (E.Pile).
      - titre "SAPEURS-POMPIERS" et l'etat en couleur ;
      - incendies en cours : cause, distance, depuis combien de temps (le plus
        proche en premier, les mega-feux en rouge) ;
      - ronde en cours : points a controler (vert une fois controles), temps restant ;
      - rien a faire : touche "!ronde" dessinee comme une touche, avec la paie.
    Masquable : convar client pompier_hud 0.
]]--

local C = SunsetPompier.Config

local cvHud = CreateClientConVar("pompier_hud", "1", true, false, "Récapitulatif des pompiers en haut à gauche (0 = masqué)", 0, 1)

local E     -- Sunset.Epure, pris a la premiere image (la lib peut se charger apres ce fichier)

local function Argent(n)
    local s = tostring(math.floor(n))
    return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) .. " $"
end

local function Duree(f)
    f = math.max(0, math.floor(f))
    return string.format("%d:%02d", math.floor(f / 60), f % 60)
end

local function Depuis(f)
    local m = math.floor(math.max(0, f) / 60)
    return m < 1 and "< 1 min" or (m .. " min")
end

-- coupe un texte trop long avec "..." (sans couper un caractere accentue en deux)
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and string.byte(s, iFin + 1) and string.byte(s, iFin + 1) >= 128 and string.byte(s, iFin + 1) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- petit carre de couleur devant une ligne (bord sombre pour rester lisible)
local function Carre(x, cy, c)
    local s = math.max(4, E.U(6))
    x, cy = math.Round(x), math.Round(cy - s / 2)
    surface.SetDrawColor(0, 0, 0, 170)
    surface.DrawRect(x - 1, cy - 1, s + 2, s + 2)
    surface.SetDrawColor(c.r, c.g, c.b, 255)
    surface.DrawRect(x, cy, s, s)
end

local tTri = {}
local function ParDistance(a, b) return a.d < b.d end

hook.Add("HUDPaint", "SunsetPompier:HUD", function()
    if not cvHud:GetBool() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not SunsetPompier:IsFirefighter(lp) then return end

    local U = E.U
    local fNow = CurTime()
    local vMe = lp:GetPos()
    local tAlerts = SunsetPompier.GetAlerts and SunsetPompier:GetAlerts() or {}
    local tRonde = SunsetPompier.GetRonde and SunsetPompier:GetRonde()

    local n = 0
    for _, a in pairs(tAlerts) do
        n = n + 1
        local t = tTri[n] or {}
        tTri[n] = t
        t.a, t.d = a, vMe:Distance(a.pos)
    end
    for i = n + 1, #tTri do tTri[i] = nil end
    table.sort(tTri, ParDistance)
    local bMega = false
    for i = 1, n do if tTri[i].a.mega then bMega = true end end

    local MAX_FEUX = 5
    local nFeux = math.min(n, MAX_FEUX)
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne, hCmd = U(22), U(20), U(24)

    local h = hTitre + nFeux * hLigne + (n > MAX_FEUX and hLigne or 0)
    if tRonde then h = h + hLigne + #tRonde.pts * hLigne end
    if n == 0 and not tRonde then h = h + hCmd + hLigne end

    local colEtat = bMega and E.cRouge or (n > 0 and E.cOrange or (tRonde and E.cAmbre or E.cVert))
    local sEtat = n > 1 and (n .. " INCENDIES") or (n == 1 and "1 INCENDIE") or (tRonde and "RONDE" or "RAS")
    if bMega then sEtat = sEtat .. "  ·  MAJEUR" end

    -- place dans la pile du haut gauche (5 = recapitulatif du metier)
    local x = U(25)
    local y = E.Pile("hg", "pompier", 5, h)

    -- le trait bat quand il y a le feu
    local fTrait = n > 0 and (0.5 + 0.5 * math.abs(math.sin(fNow * (bMega and 6 or 3.5)))) or 1
    local xT = x + E.Trait(x, y + U(2), h - U(4), colEtat, fTrait) + U(9)
    local xTexte = xT + U(13)

    local cy = y + hTitre / 2
    local tw = E.Texte("SAPEURS-POMPIERS", pTitre, xT, cy, E.cTexte)
    E.Texte(sEtat, pPetit, xT + tw + U(9), cy, colEtat)
    local ly = y + hTitre

    -- incendies : cause, puis distance et duree sur une colonne
    local wNom = 0
    for i = 1, nFeux do
        local t = tTri[i]
        t.s = Couper(t.a.cause, pVal, U(240))
        wNom = math.max(wNom, (E.Largeur(t.s, pVal)))
    end
    for i = 1, nFeux do
        local t = tTri[i]
        local my = ly + hLigne / 2
        Carre(xT, my, t.a.mega and E.cRouge or E.cOrange)
        E.Texte(t.s, pVal, xTexte, my, E.cTexte)
        E.Texte(SunsetPompier.Meters(t.d) .. " m  ·  " .. Depuis(fNow - (t.a.debut or fNow)), pPetit, xTexte + wNom + U(14), my, E.cGris)
        ly = ly + hLigne
    end
    if n > MAX_FEUX then
        E.Texte("+ " .. (n - MAX_FEUX) .. " autre(s) incendie(s)", pPetit, xTexte, ly + hLigne / 2, E.cGris)
        ly = ly + hLigne
    end

    -- ronde en cours
    if tRonde then
        local nFaits = 0
        for _, pt in ipairs(tRonde.pts) do if pt.fait then nFaits = nFaits + 1 end end
        local my = ly + hLigne / 2
        local rw = E.Texte("RONDE DE PRÉVENTION", pPetit, xT, my, E.cAmbre)
        E.Texte(nFaits .. "/" .. #tRonde.pts .. "  ·  " .. Duree(tRonde.fin - fNow), pPetit, xT + rw + U(10), my, E.cTexte)
        ly = ly + hLigne

        wNom = 0
        for _, pt in ipairs(tRonde.pts) do wNom = math.max(wNom, (E.Largeur(pt.nom, pVal))) end
        for _, pt in ipairs(tRonde.pts) do
            my = ly + hLigne / 2
            Carre(xT, my, pt.fait and E.cVert or E.cAmbre)
            E.Texte(pt.nom, pVal, xTexte, my, pt.fait and E.cGris or E.cTexte)
            E.Texte(pt.fait and "contrôlé" or (SunsetPompier.Meters(vMe:Distance(pt.pos)) .. " m"), pPetit, xTexte + wNom + U(14), my,
                pt.fait and E.cVert or E.cGris)
            ly = ly + hLigne
        end
    end

    -- rien a faire : la commande dessinee comme une touche
    if n == 0 and not tRonde then
        local my = ly + hCmd / 2
        local kw = E.Touche(xT, my, "!ronde", 12)
        E.Texte("lancer une ronde de prévention", pPetit, xT + kw + U(8), my, E.cTexte)
        E.Texte(Argent(C.Ronde.Total) .. " la ronde complète", pPetit, xT, ly + hCmd + hLigne / 2, E.cAmbre)
    end
end)

