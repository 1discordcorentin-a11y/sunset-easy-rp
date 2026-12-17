-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_hud.lua
--[[
    SunsetEasyRP - Journaliste
    Client : recapitulatif en haut a gauche

    Style "Epure" du serveur (13/12/2026) : pas de boite, un trait de couleur,
    du texte contoure (outils Sunset.Epure de la lib), touches dessinees comme
    des touches. Range avec les autres affichages du haut gauche (E.Pile).
      - journaliste : pellicule, edition en vente (prix, ventes), delai avant la
        prochaine edition, puis les commandes de l'outil en main ;
      - autre joueur, journal en main : le numero et son titre, et les commandes.
    Masque dans le viseur de l'appareil (le viseur a ses propres indications).
    Masquable : convar client journal_hud 0.
]]--

local C = SunsetJournal.Config

local cvHud = CreateClientConVar("journal_hud", "1", true, false, "Récapitulatif du journaliste en haut à gauche (0 = masqué)", 0, 1)

local E     -- Sunset.Epure, pris a la premiere image (la lib peut se charger apres ce fichier)

-- coupe un texte trop long avec "..." sans couper un caractere accentue
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and (string.byte(s, iFin + 1) or 0) >= 128 and (string.byte(s, iFin + 1) or 0) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- Commandes de l'outil en main
local function Commandes(wep, bJournaliste)
    local sClasse = IsValid(wep) and wep:GetClass() or ""
    if sClasse == "sunseteasy_appareil_photo" then
        return {
            { "Clic G", "Prendre une photo" },
            { "Clic D", "Viseur (molette : zoom)" },
            { "R", "Ouvrir la rédaction" },
        }
    elseif sClasse == "sunseteasy_journal_vente" then
        return {
            { "Clic G", "Vendre au joueur visé" },
            { "Clic D", "Choisir l'édition à vendre" },
            { "R", "Ouvrir la rédaction" },
        }
    elseif sClasse == "sunseteasy_journal" then
        return {
            { "Clic G", "Lire le journal" },
            { "Clic D", "Mes anciens numéros" },
            { "R", "Jeter le journal" },
        }
    elseif bJournaliste then
        return { { "!redaction", "Ouvrir la rédaction" } }
    end
    return {}
end

hook.Add("HUDPaint", "SunsetJournal:HUD", function()
    if not cvHud:GetBool() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local wep = lp:GetActiveWeapon()
    if IsValid(wep) and wep.IsSunsetAppareil and wep:GetViseur() then return end

    local bJournaliste = SunsetJournal.IsJournalist(lp)
    local bJournal = IsValid(wep) and wep:GetClass() == "sunseteasy_journal"
    if not bJournaliste and not bJournal then return end

    -- lignes d'information : { libelle, valeur, couleur }
    local tInfos = {}
    local sTitre, sSous, sEtat, colEtat
    if bJournaliste then
        sTitre = "JOURNALISTE"
        local tPell = SunsetJournal.MaPellicule
        if not tPell then SunsetJournal.DemanderPellicule() end
        local bPleine = tPell and #tPell >= C.PhotosMax
        tInfos[#tInfos + 1] = { "Pellicule", tPell and ("%d / %d"):format(#tPell, C.PhotosMax) or "...", bPleine and E.cRouge or E.cTexte }
        if SunsetJournal.EnvoiEnCours() then
            tInfos[#tInfos + 1] = { "Photo", "envoi en cours...", E.cAmbre }
        end
        local id = lp:GetNW2Int("SJ_Edition", 0)
        if id > 0 then
            tInfos[#tInfos + 1] = { "En vente", ("mon n°%d  ·  %s"):format(lp:GetNW2Int("SJ_Numero", 0), SunsetJournal.Prix(lp:GetNW2Int("SJ_Prix", 0))), E.cTexte }
            tInfos[#tInfos + 1] = { "Exemplaires vendus", tostring(lp:GetNW2Int("SJ_Ventes", 0)), E.cVert }
            sEtat, colEtat = "EN VENTE", E.cVert
        else
            tInfos[#tInfos + 1] = { "En vente", "aucune édition", E.cGris }
            sEtat, colEtat = "À PUBLIER", E.cAmbre
        end
        local fReste = lp:GetNW2Float("SJ_ProchainePub", 0) - CurTime()
        tInfos[#tInfos + 1] = { "Prochaine édition", fReste > 1 and ("dans " .. SunsetJournal.Duree(fReste)) or "possible", fReste > 1 and E.cGris or E.cVert }
        if IsValid(wep) and wep.IsSunsetAppareil then
            local tFiltre = C.Filtres[wep.iFiltre or 1]
            tInfos[#tInfos + 1] = { "Filtre", (tFiltre and tFiltre.nom or "Couleur") .. "  (R dans le viseur)", E.cTexte }
        end
    else
        local id = wep:GetEdition()
        local ed = id > 0 and SunsetJournal.Edition(id)
        sTitre = ed and ("JOURNAL N°%d"):format(ed.numero or id) or "JOURNAL"
        sSous = ed and ("« " .. SunsetJournal.Majuscules(ed.titre) .. " »" .. ((ed.auteur or "") ~= "" and ("  ·  " .. ed.auteur) or "")) or SunsetJournal.NOM
    end
    local tCmd = Commandes(wep, bJournaliste)

    local U = E.U
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne, hCmd = U(22), U(20), U(24)
    local h = hTitre + (sSous and hLigne or 0) + #tInfos * hLigne
    if #tCmd > 0 then h = h + U(4) + #tCmd * hCmd end

    -- place dans la pile du haut gauche (5 = recapitulatif du metier, 6 = journal en main)
    local x = U(25)
    local y = E.Pile("hg", bJournaliste and "journaliste" or "journal", bJournaliste and 5 or 6, h)

    local xT = x + E.Trait(x, y + U(2), h - U(4), bJournaliste and colEtat or E.cAmbre) + U(9)

    -- titre et etat
    local cy = y + hTitre / 2
    local tw = E.Texte(sTitre, pTitre, xT, cy, E.cTexte)
    if sEtat then E.Texte(sEtat, pPetit, xT + tw + U(9), cy, colEtat) end
    local ly = y + hTitre
    if sSous then
        E.Texte(Couper(sSous, pPetit, U(400)), pPetit, xT, ly + hLigne / 2, E.cGris)
        ly = ly + hLigne
    end

    -- informations : les libelles a gauche, les valeurs alignees sur une colonne
    local wLib = 0
    for _, t in ipairs(tInfos) do wLib = math.max(wLib, (E.Largeur(t[1], pPetit))) end
    for _, t in ipairs(tInfos) do
        local my = ly + hLigne / 2
        E.Texte(t[1], pPetit, xT, my, E.cGris)
        E.Texte(t[2], pVal, xT + wLib + U(14), my, t[3])
        ly = ly + hLigne
    end

    -- commandes : la touche puis son action
    if #tCmd > 0 then
        ly = ly + U(4)
        local wTouche = 0
        for _, t in ipairs(tCmd) do wTouche = math.max(wTouche, E.LargeurTouche(t[1], 12)) end
        for _, t in ipairs(tCmd) do
            local my = ly + hCmd / 2
            E.Touche(xT, my, t[1], 12)
            E.Texte(t[2], pPetit, xT + wTouche + U(8), my, E.cTexte)
            ly = ly + hCmd
        end
    end
end)

