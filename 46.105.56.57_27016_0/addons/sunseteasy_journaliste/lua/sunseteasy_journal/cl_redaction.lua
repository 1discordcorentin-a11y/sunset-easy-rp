-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_redaction.lua
--[[
    SunsetEasyRP - Journaliste
    Client : la redaction (mise en page de la une)

      - a gauche, la une telle qu'elle sera imprimee : clic sur un texte pour
        l'ecrire, clic sur un cadre photo puis sur une photo de la pellicule (ou
        glisser-deposer la photo sur le cadre), clic droit sur une photo pour la retirer ;
      - a droite, la pellicule (photos prises a l'appareil), le prix de vente et
        le bouton de publication.

    Le brouillon est garde sur le PC du journaliste (data/sunset_journal/brouillon.json).
    Le nom du journal ne fait pas partie du brouillon : il est fixe.
]]--

local C = SunsetJournal.Config
local T = SunsetJournal.Theme
local FontUI = SunsetJournal.FontUI
local Bouton = SunsetJournal.Bouton
local FICHIER = "sunset_journal/brouillon.json"
local DRAG = "SunsetJournalPhoto"

---------------------------------------------------------------------------
-- Brouillon
---------------------------------------------------------------------------
function SunsetJournal.Brouillon()
    if SunsetJournal.tBrouillon then return SunsetJournal.tBrouillon end
    local sRaw = file.Read(FICHIER, "DATA")
    local t = sRaw and util.JSONToTable(sRaw) or {}
    local b = SunsetJournal.Normaliser(t)
    b.prix = math.Clamp(math.floor(tonumber(t.prix) or C.PrixDefaut), C.PrixMin, C.PrixMax)
    SunsetJournal.tBrouillon = b
    return b
end

local function Sauver()
    timer.Create("SunsetJournal:Brouillon", 0.4, 1, function()
        if SunsetJournal.tBrouillon then file.Write(FICHIER, util.TableToJSON(SunsetJournal.tBrouillon)) end
    end)
end

local function PhotoUtilisee(b, sKey)
    for _, s in ipairs(SunsetJournal.PhotosDe(b)) do
        if s == sKey then return true end
    end
    return false
end

-- Une photo supprimee de la pellicule disparait aussi du brouillon
local function RetirerDuBrouillon(sKey)
    local b = SunsetJournal.Brouillon()
    if b.photo == sKey then b.photo = "" end
    for i = 1, 3 do
        if b.articles[i].photo == sKey then b.articles[i].photo = "" end
    end
    Sauver()
end

---------------------------------------------------------------------------
-- Fenetres du theme
---------------------------------------------------------------------------
local pModale

function SunsetJournal.ModaleOuverte()
    return IsValid(pModale)
end

local function Fenetre(fw, fh, sTitre)
    local f = vgui.Create("DFrame")
    pModale = f
    f:SetSize(fw, fh)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(true)
    f:MakePopup()
    f:DoModal()
    f.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.panneau)
        draw.RoundedBoxEx(10, 0, 0, w, 50, T.fond, true, true, false, false)
        draw.SimpleText(sTitre, FontUI(19, true), 18, 25, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return f
end

function SunsetJournal.Confirmer(sTitre, sTexte, sOk, fnOk, colOk)
    local k = ScrH() / 1080
    local f = Fenetre(math.Round(520 * k), math.Round(230 * k), sTitre)
    local lbl = vgui.Create("DLabel", f)
    lbl:SetFont(FontUI(17))
    lbl:SetTextColor(T.texte)
    lbl:SetText(sTexte)
    lbl:SetWrap(true)
    lbl:SetContentAlignment(7)
    lbl:Dock(FILL)
    lbl:DockMargin(18, 30, 18, 8)
    local bas = vgui.Create("DPanel", f)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(44 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = nil
    local bOk = Bouton(bas, sOk, colOk or T.accent2, function() f:Remove() fnOk() end)
    bOk:Dock(RIGHT)
    bOk:SetWide(math.Round(170 * k))
    local bNon = Bouton(bas, "Annuler", T.ligne, function() f:Remove() end)
    bNon:Dock(RIGHT)
    bNon:DockMargin(0, 0, 10, 0)
    bNon:SetWide(math.Round(130 * k))
end

-- Saisie d'un texte de la une
local function EditerTexte(z, fnFin)
    local b = SunsetJournal.Brouillon()
    local k = ScrH() / 1080
    local f = Fenetre(math.Round(680 * k), math.Round((z.multiligne and 470 or 230) * k), SunsetJournal.Majuscules(z.libelle))

    local entry = vgui.Create("DTextEntry", f)
    entry:Dock(z.multiligne and FILL or TOP)
    entry:DockMargin(18, 26, 18, 8)
    if not z.multiligne then entry:SetTall(math.Round(44 * k)) end
    entry:SetMultiline(z.multiligne == true)
    entry:SetFont(FontUI(19))
    entry:SetUpdateOnType(true)
    entry:SetValue(SunsetJournal.GetChamp(b, z) or "")
    entry.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, T.ligne)
        self:DrawTextEntryText(T.texte, T.accent, T.texte)
    end
    -- longueur bornee, y compris pour un texte colle
    entry.AllowInput = function(self)
        return SunsetJournal.Longueur(self:GetValue()) >= z.limite
    end
    entry.OnValueChange = function(self, sVal)
        if SunsetJournal.Longueur(sVal) > z.limite then
            local sCut = string.sub(sVal, 1, utf8.offset(sVal, z.limite + 1) - 1)
            self:SetText(sCut)
            self:SetCaretPos(utf8.len(sCut) or #sCut)
        end
    end

    local bas = vgui.Create("DPanel", f)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(44 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = function(self, w, h)
        local n = SunsetJournal.Longueur(entry:GetValue())
        draw.SimpleText(("%d / %d caractères"):format(n, z.limite), FontUI(15), 4, h / 2, n >= z.limite and T.accent or T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local function Valider()
        local sVal = SunsetJournal.Nettoyer(entry:GetValue(), z.limite, z.multiligne == true)
        SunsetJournal.SetChamp(b, z, sVal)
        Sauver()
        f:Remove()
        if fnFin then fnFin() end
    end
    local bOk = Bouton(bas, "Valider", T.accent2, Valider)
    bOk:Dock(RIGHT)
    bOk:SetWide(math.Round(150 * k))
    local bNon = Bouton(bas, "Annuler", T.ligne, function() f:Remove() end)
    bNon:Dock(RIGHT)
    bNon:DockMargin(0, 0, 10, 0)
    bNon:SetWide(math.Round(120 * k))
    local bVide = Bouton(bas, "Effacer", T.ligne, function() entry:SetValue("") entry:RequestFocus() end)
    bVide:Dock(RIGHT)
    bVide:DockMargin(0, 0, 10, 0)
    bVide:SetWide(math.Round(120 * k))

    if not z.multiligne then entry.OnEnter = Valider end
    entry:RequestFocus()
    entry:SetCaretPos(SunsetJournal.Longueur(entry:GetValue()))
end

---------------------------------------------------------------------------
-- Publication
---------------------------------------------------------------------------
local function Publier()
    local b = SunsetJournal.Brouillon()
    if b.titre == "" or b.photo == "" then
        return SunsetJournal.Notifier("Il faut au moins le grand titre et la photo principale.", true)
    end
    local fReste = LocalPlayer():GetNW2Float("SJ_ProchainePub", 0) - CurTime()
    if fReste > 1 then
        return SunsetJournal.Notifier(("Prochaine édition possible dans %s."):format(SunsetJournal.Duree(fReste)), true)
    end
    SunsetJournal.Confirmer("PUBLIER L'ÉDITION",
        ("Publier cette une au prix de %s l'exemplaire ?\nElle ne pourra plus être modifiée. Votre nom et votre SteamID sont imprimés dessus : un journal troll est sanctionné."):format(SunsetJournal.Prix(b.prix)),
        "Publier", function()
            local t = { titre = b.titre, photo = b.photo, cote = b.cote, articles = b.articles }
            local sBlob = util.Compress(util.TableToJSON(t))
            net.Start("SunsetJournal:Publier")
                net.WriteUInt(#sBlob, 16)
                net.WriteData(sBlob, #sBlob)
                net.WriteUInt(b.prix, 20)
            net.SendToServer()
        end)
end

net.Receive("SunsetJournal:Publier:Resultat", function()
    local bOk = net.ReadBool()
    local sText = net.ReadString()
    local id = net.ReadUInt(20)
    if bOk then
        SunsetJournal.Notifier("Édition publiée et mise en vente ! Pile de journaux en main, clic gauche sur un joueur pour la vendre.")
        surface.PlaySound("garrysmod/save_load1.wav")
    else
        SunsetJournal.Notifier(sText, true)
    end
end)

---------------------------------------------------------------------------
-- Fenetre de redaction
---------------------------------------------------------------------------
function SunsetJournal.OuvrirRedaction()
    if not SunsetJournal.IsJournalist(LocalPlayer()) then
        return SunsetJournal.Notifier("La rédaction est réservée aux journalistes.", true)
    end
    -- deja ouverte (R maintenu) : on ne la recree pas
    if IsValid(SunsetJournal.pRedaction) then return end
    SunsetJournal.DemanderPellicule(true)

    local b = SunsetJournal.Brouillon()
    local sw, sh = ScrW(), ScrH()
    local k = sh / 1080
    local iMarge = math.Round(18 * k)
    local iHaut = math.Round(64 * k)
    local iBarre = math.Round(380 * k)

    local f = vgui.Create("EditablePanel")
    SunsetJournal.pRedaction = f
    f:SetSize(sw, sh)
    f:MakePopup()       -- clavier compris : on ne marche pas pendant la redaction
    f.sChoix = nil      -- zone photo choisie
    f.tDeborde = {}

    function f:Think()
        local pFocus = vgui.GetKeyboardFocus()
        local bSaisie = IsValid(pFocus) and pFocus:GetClassName() == "TextEntry"
        if input.IsKeyDown(KEY_ESCAPE) and not IsValid(SunsetJournal.pLecteur) and not IsValid(pModale) and not bSaisie then
            gui.HideGameUI()
            self:Remove()
        end
    end

    f.Paint = function(self, w, h)
        surface.SetDrawColor(T.voile)
        surface.DrawRect(0, 0, w, h)
        draw.RoundedBox(0, 0, 0, w, iHaut, T.fond)
        draw.SimpleText("RÉDACTION", FontUI(26, true), iMarge, iHaut / 2, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetFont(FontUI(26, true))
        local tw = surface.GetTextSize("RÉDACTION")
        draw.SimpleText(SunsetJournal.NOM, FontUI(18), iMarge + tw + 14, iHaut / 2 + 2, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- etat : edition en vente / delai de publication / textes trop longs
        local pLocal = LocalPlayer()
        local tEtat = {}
        local iEd = pLocal:GetNW2Int("SJ_Edition", 0)
        if iEd > 0 then
            tEtat[#tEtat + 1] = ("En vente : n°%d à %s  ·  %d vendu(s)"):format(iEd, SunsetJournal.Prix(pLocal:GetNW2Int("SJ_Prix", 0)), pLocal:GetNW2Int("SJ_Ventes", 0))
        end
        local fReste = pLocal:GetNW2Float("SJ_ProchainePub", 0) - CurTime()
        tEtat[#tEtat + 1] = fReste > 1 and ("Prochaine édition dans " .. SunsetJournal.Duree(fReste)) or "Prêt à publier"
        if next(self.tDeborde) then tEtat[#tEtat + 1] = "Texte trop long dans un cadre (en rouge)" end
        draw.SimpleText(table.concat(tEtat, "      "), FontUI(16), w - iBarre - iMarge * 2, iHaut / 2, next(self.tDeborde) and T.rouge or T.pale, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local bFermer = Bouton(f, "×", T.ligne, function() f:Remove() end)
    bFermer:SetSize(iHaut - iMarge, iHaut - iMarge)
    bFermer:SetPos(sw - iHaut + iMarge / 2, iMarge / 2)

    -----------------------------------------------------------------------
    -- La une
    -----------------------------------------------------------------------
    local page = vgui.Create("DPanel", f)
    page:SetPos(iMarge, iHaut + iMarge)
    page:SetSize(sw - iBarre - iMarge * 3, sh - iHaut - iMarge * 2)
    page.sSurvol = nil

    function page:Geometrie()
        local w, h = self:GetSize()
        local fW = math.Round(math.min(w, (h - 30 * k) * 1.5))
        return math.Round((w - fW) / 2), 0, fW
    end

    function page:ZoneCurseur()
        local mx, my = self:CursorPos()
        local x, y, fW = self:Geometrie()
        return SunsetJournal.ZoneSous(mx, my, x, y, fW)
    end

    page.Paint = function(self, w, h)
        local x, y, fW = self:Geometrie()
        if self.sDrag and not dragndrop.IsDragging() then self.sDrag = nil end
        local z = (self:IsHovered() or self.sDrag) and self:ZoneCurseur()
        self.sSurvol = z and z.id or nil
        f.tDeborde = SunsetJournal.DessinerUne(b, x, y, fW, { redaction = true, survol = self.sSurvol, choix = f.sChoix,
            auteur = LocalPlayer():Nick(), auteurId = LocalPlayer():SteamID() })

        local sAide
        if f.sChoix then
            sAide = "Cliquez sur une photo de la pellicule pour la placer dans le cadre choisi."
        elseif z then
            sAide = z.type == "photo" and ("%s : cliquez puis choisissez une photo, ou glissez-en une ici. Clic droit : retirer."):format(z.libelle)
                or ("%s : cliquez pour écrire (%d caractères max)."):format(z.libelle, z.limite)
        else
            sAide = "Cliquez sur un texte pour l'écrire, glissez les photos de la pellicule dans les cadres. Le nom du journal est fixe."
        end
        draw.SimpleText(sAide, FontUI(16), w / 2, h - 4, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        self:SetCursor(z and "hand" or "arrow")
    end

    page.OnMousePressed = function(self, iCode)
        local z = self:ZoneCurseur()
        if not z then
            f.sChoix = nil
            return
        end
        if z.type == "texte" then
            if iCode == MOUSE_LEFT then
                f.sChoix = nil
                EditerTexte(z)
            elseif iCode == MOUSE_RIGHT and (SunsetJournal.GetChamp(b, z) or "") ~= "" then
                local m = DermaMenu()
                m:AddOption("Effacer ce texte", function() SunsetJournal.SetChamp(b, z, "") Sauver() end):SetIcon("icon16/cross.png")
                m:Open()
            end
            return
        end
        if iCode == MOUSE_RIGHT then
            if SunsetJournal.GetChamp(b, z) ~= "" then
                local m = DermaMenu()
                m:AddOption("Retirer la photo", function() SunsetJournal.SetChamp(b, z, "") Sauver() end):SetIcon("icon16/picture_delete.png")
                m:Open()
            end
            return
        end
        f.sChoix = (f.sChoix ~= z.id) and z.id or nil
        surface.PlaySound("ui/buttonclick.wav")
    end

    page:Receiver(DRAG, function(self, tPanels, bDepose)
        self.sDrag = not bDepose
        if not bDepose then return end
        local z = self:ZoneCurseur()
        local pThumb = tPanels and tPanels[1]
        if z and z.type == "photo" and IsValid(pThumb) and pThumb.sKey then
            SunsetJournal.SetChamp(b, z, pThumb.sKey)
            f.sChoix = nil
            Sauver()
            surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
        end
    end)

    -----------------------------------------------------------------------
    -- Barre de droite : pellicule, prix, publication
    -----------------------------------------------------------------------
    local barre = vgui.Create("DPanel", f)
    barre:SetPos(sw - iBarre - iMarge, iHaut + iMarge)
    barre:SetSize(iBarre, sh - iHaut - iMarge * 2)
    barre.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        local tPell = SunsetJournal.MaPellicule
        draw.SimpleText("PELLICULE", FontUI(20, true), 16, 26 * k, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%d / %d"):format(tPell and #tPell or 0, C.PhotosMax), FontUI(17, true), w - 16, 26 * k, T.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local sAide = f.sChoix and "Choisissez la photo à placer" or "Glissez une photo sur un cadre"
        draw.SimpleText(sAide, FontUI(14), 16, 52 * k, f.sChoix and T.accent or T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if tPell and #tPell == 0 then
            draw.SimpleText("Aucune photo.", FontUI(16, true), w / 2, h * 0.3, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Appareil photo en main : clic gauche.", FontUI(14), w / 2, h * 0.3 + 24 * k, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local bas = vgui.Create("DPanel", barre)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(196 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = function(self, w, h)
        draw.SimpleText("PRIX DE VENTE", FontUI(15, true), 0, 14 * k, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%s - %s"):format(SunsetJournal.Prix(C.PrixMin), SunsetJournal.Prix(C.PrixMax)), FontUI(13), w, 14 * k, T.pale, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local prix = vgui.Create("DPanel", bas)
    prix:Dock(TOP)
    prix:DockMargin(0, math.Round(30 * k), 0, 0)
    prix:SetTall(math.Round(46 * k))
    prix.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, T.ligne)
        draw.SimpleText(SunsetJournal.Prix(b.prix), FontUI(22, true), w / 2, h / 2, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    prix.OnMouseWheeled = function(_, iDelta)
        b.prix = math.Clamp(b.prix + (iDelta > 0 and 50 or -50), C.PrixMin, C.PrixMax)
        Sauver()
    end
    local function Pas(iPas)
        return function()
            b.prix = math.Clamp(b.prix + iPas, C.PrixMin, C.PrixMax)
            Sauver()
        end
    end
    local bMoins = Bouton(prix, "-", T.panneau, Pas(-50))
    bMoins:Dock(LEFT)
    bMoins:SetWide(math.Round(46 * k))
    local bPlus = Bouton(prix, "+", T.panneau, Pas(50))
    bPlus:Dock(RIGHT)
    bPlus:SetWide(math.Round(46 * k))

    local bPublier = Bouton(bas, "PUBLIER L'ÉDITION", T.accent2, Publier)
    bPublier:Dock(BOTTOM)
    bPublier:SetTall(math.Round(50 * k))
    local ligne = vgui.Create("DPanel", bas)
    ligne:Dock(BOTTOM)
    ligne:DockMargin(0, 0, 0, math.Round(10 * k))
    ligne:SetTall(math.Round(40 * k))
    ligne.Paint = nil
    local bApercu = Bouton(ligne, "Aperçu", T.ligne, function()
        SunsetJournal.OuvrirLecteur(table.Merge(table.Copy(b), { auteur = LocalPlayer():Nick(), auteurId = LocalPlayer():SteamID() }))
    end)
    bApercu:Dock(LEFT)
    bApercu:SetWide(math.Round((iBarre - 28) / 2 - 5))
    local bVider = Bouton(ligne, "Nouvelle une", T.ligne, function()
        SunsetJournal.Confirmer("NOUVELLE UNE", "Effacer tous les textes et les photos de la une en cours ?", "Tout effacer", function()
            local iPrix = b.prix
            local tNeuf = SunsetJournal.Normaliser({})
            for k2 in pairs(b) do b[k2] = nil end
            table.Merge(b, tNeuf)
            b.prix = iPrix
            f.sChoix = nil
            Sauver()
        end, T.rouge)
    end)
    bVider:Dock(RIGHT)
    bVider:SetWide(math.Round((iBarre - 28) / 2 - 5))

    local scroll = vgui.Create("DScrollPanel", barre)
    scroll:Dock(FILL)
    scroll:DockMargin(12, math.Round(70 * k), 6, 12)
    local vbar = scroll:GetVBar()
    vbar:SetWide(6)
    vbar.Paint = nil
    vbar.btnUp.Paint, vbar.btnDown.Paint = nil, nil
    vbar.btnGrip.Paint = function(_, w, h) draw.RoundedBox(3, 0, 0, w, h, T.survol) end

    local grille = vgui.Create("DIconLayout", scroll)
    grille:Dock(FILL)
    grille:SetSpaceX(8)
    grille:SetSpaceY(8)

    local function Vignettes(tPell)
        grille:Clear()
        local iW = math.floor((iBarre - 12 - 6 - 6 - 8) / 2)
        local iH = math.floor(iW * C.PhotoHauteur / C.PhotoLargeur)
        for i = #tPell, 1, -1 do
            local sKey = tPell[i]
            local v = grille:Add("DButton")
            v:SetSize(iW, iH)
            v:SetText("")
            v.sKey = sKey
            v:Droppable(DRAG)
            v.Paint = function(self, w, h)
                local mat, sEtat = SunsetJournal.Photo(sKey)
                if mat then
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(mat)
                    surface.DrawTexturedRect(0, 0, w, h)
                else
                    draw.RoundedBox(4, 0, 0, w, h, T.ligne)
                    draw.SimpleText(sEtat == "absent" and "Indisponible" or "Chargement…", FontUI(13), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                local bUtil = PhotoUtilisee(b, sKey)
                if bUtil then
                    draw.RoundedBox(4, 4, h - 22, 70, 18, T.accent2)
                    draw.SimpleText("À LA UNE", FontUI(12, true), 39, h - 13, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if self:IsHovered() or f.sChoix then
                    surface.SetDrawColor(T.accent.r, T.accent.g, T.accent.b, self:IsHovered() and 255 or 120)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                end
            end
            v.DoClick = function()
                if not f.sChoix then
                    return SunsetJournal.Notifier("Cliquez d'abord sur un cadre photo de la une (ou glissez la photo dessus).")
                end
                for _, z in ipairs(SunsetJournal.Zones()) do
                    if z.id == f.sChoix then SunsetJournal.SetChamp(b, z, sKey) end
                end
                f.sChoix = nil
                Sauver()
                surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
            end
            v.DoRightClick = function()
                local m = DermaMenu()
                m:AddOption("Agrandir", function() SunsetJournal.ApercuPhoto(sKey) end):SetIcon("icon16/zoom.png")
                m:AddOption("Supprimer de la pellicule", function()
                    SunsetJournal.Confirmer("SUPPRIMER LA PHOTO", "Supprimer définitivement cette photo de la pellicule ?" ..
                        (PhotoUtilisee(b, sKey) and "\nElle sera aussi retirée de la une en cours." or ""), "Supprimer", function()
                            RetirerDuBrouillon(sKey)
                            SunsetJournal.SupprimerPhoto(sKey)
                        end, T.rouge)
                end):SetIcon("icon16/delete.png")
                m:Open()
            end
        end
        grille:InvalidateLayout(true)
    end
    hook.Add("SunsetJournal:Pellicule", f, function(_, tPell) Vignettes(tPell) end)
    if SunsetJournal.MaPellicule then Vignettes(SunsetJournal.MaPellicule) end
end

-- Photo de la pellicule en grand
function SunsetJournal.ApercuPhoto(sKey)
    local p = vgui.Create("EditablePanel")
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.OnMousePressed = function(self) self:Remove() end
    p.Think = function(self)
        if input.IsKeyDown(KEY_ESCAPE) then gui.HideGameUI() self:Remove() end
    end
    p.Paint = function(self, w, h)
        surface.SetDrawColor(0, 0, 0, 235)
        surface.DrawRect(0, 0, w, h)
        local mat, _, fRatio = SunsetJournal.Photo(sKey)
        if not mat then return end
        local fW = math.min(w * 0.9, h * 0.85 * fRatio)
        local fH = fW / fRatio
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect((w - fW) / 2, (h - fH) / 2, fW, fH)
        draw.SimpleText("Cliquer pour fermer", FontUI(16), w / 2, h - 20, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end

-- !redaction / !journal dans le chat, ou la console : sunset_journal_redaction
concommand.Add("sunset_journal_redaction", function() SunsetJournal.OuvrirRedaction() end)
hook.Add("OnPlayerChat", "SunsetJournal:Commande", function(pPlayer, sText)
    if pPlayer ~= LocalPlayer() then return end
    local s = string.lower(string.Trim(sText))
    if s == "!redaction" or s == "/redaction" or s == "!rédaction" then
        SunsetJournal.OuvrirRedaction()
        return true
    end
    if s == "!journaux" or s == "/journaux" then
        SunsetJournal.OuvrirMesEditions()
        return true
    end
end)

