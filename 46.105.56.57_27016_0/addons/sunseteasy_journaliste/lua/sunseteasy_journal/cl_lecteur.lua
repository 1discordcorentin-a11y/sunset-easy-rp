-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_lecteur.lua
--[[
    SunsetEasyRP - Journaliste
    Client : editions (cache), lecture d'un journal, liste "mes numeros", theme des menus
]]--

local C = SunsetJournal.Config

---------------------------------------------------------------------------
-- Theme commun des menus (palette Sunset : bleu nuit + orange)
---------------------------------------------------------------------------
local T = {
    fond     = Color(16, 22, 38, 250),
    panneau  = Color(24, 32, 52),
    ligne    = Color(32, 42, 66),
    survol   = Color(46, 60, 92),
    accent   = Color(255, 138, 76),
    accent2  = Color(232, 104, 48),
    vert     = Color(46, 204, 113),
    rouge    = Color(231, 76, 60),
    texte    = Color(235, 240, 250),
    pale     = Color(150, 162, 185),
    voile    = Color(6, 8, 14, 225),
    carte    = Color(16, 22, 38, 225),
}
SunsetJournal.Theme = T

local tUI = {}
function SunsetJournal.FontUI(iTaille, bGras)
    local iPx = math.max(math.Round(iTaille * ScrH() / 1080), 10)
    local sName = ("SunsetJournal.UI.%d.%s"):format(iPx, bGras and "b" or "m")
    if not tUI[sName] then
        surface.CreateFont(sName, { font = bGras and "Montserrat Bold" or "Montserrat Medium", size = iPx, weight = bGras and 700 or 500, extended = true })
        tUI[sName] = true
    end
    return sName
end
local FontUI = SunsetJournal.FontUI

-- Bouton plat du theme
function SunsetJournal.Bouton(pParent, sText, colFond, fnClic)
    local b = vgui.Create("DButton", pParent)
    b:SetText("")
    b.sText = sText
    b.col = colFond or T.ligne
    b.Paint = function(self, w, h)
        local col = self.col
        if not self:IsEnabled() then col = T.ligne
        elseif self:IsHovered() then col = Color(math.min(col.r + 18, 255), math.min(col.g + 18, 255), math.min(col.b + 18, 255)) end
        draw.RoundedBox(6, 0, 0, w, h, col)
        draw.SimpleText(self.sText, FontUI(17, true), w / 2, h / 2, self:IsEnabled() and T.texte or T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function(self)
        surface.PlaySound("ui/buttonclick.wav")
        if fnClic then fnClic(self) end
    end
    return b
end

---------------------------------------------------------------------------
-- Cache des editions
---------------------------------------------------------------------------
SunsetJournal.Editions = SunsetJournal.Editions or {}
local tEditions = SunsetJournal.Editions
local tRefus, tDemandes = {}, {}

-- Renvoie l'edition (ou nil) et son etat : "ok", "attente", "interdite", "absente"
function SunsetJournal.Edition(id)
    if not id or id <= 0 then return nil, "absente" end
    local ed = tEditions[id]
    if ed then return ed, "ok" end
    local r = tRefus[id]
    if r and r.jusqua > RealTime() then return nil, r.etat end
    if (tDemandes[id] or 0) <= RealTime() then
        tDemandes[id] = RealTime() + 4
        net.Start("SunsetJournal:Edition:Demande")
            net.WriteUInt(id, 20)
        net.SendToServer()
    end
    return nil, "attente"
end

net.Receive("SunsetJournal:Edition", function()
    local id = net.ReadUInt(20)
    tDemandes[id] = nil
    if net.ReadBool() then
        local sBlob = net.ReadData(net.ReadUInt(16))
        local sJson = util.Decompress(sBlob)
        local t = sJson and util.JSONToTable(sJson)
        if istable(t) then
            local ed = SunsetJournal.Normaliser(t)
            ed.id = id
            ed.date = tonumber(t.date) or os.time()
            ed.auteur = isstring(t.auteur) and t.auteur or ""
            ed.auteurId = isstring(t.auteurId) and t.auteurId or ""
            ed.auteurSteam = isstring(t.auteurSteam) and t.auteurSteam or ""
            ed.prix = tonumber(t.prix) or C.PrixDefaut
            ed.numero = tonumber(t.numero) or id
            tEditions[id] = ed
            tRefus[id] = nil
        end
    else
        tRefus[id] = { etat = net.ReadBool() and "interdite" or "absente", jusqua = RealTime() + 8 }
    end
    hook.Run("SunsetJournal:Edition", id)
end)

---------------------------------------------------------------------------
-- Lecture (id d'une edition, ou directement une table : apercu de la redaction)
---------------------------------------------------------------------------
local tZooms = { 1, 1.45, 2 }

function SunsetJournal.OuvrirLecteur(id)
    if IsValid(SunsetJournal.pLecteur) then SunsetJournal.pLecteur:Remove() end

    local p = vgui.Create("EditablePanel")
    SunsetJournal.pLecteur = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.iZoom = 1
    p.fZoom = 1
    p.fOuvert = RealTime()
    surface.PlaySound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav")

    function p:Fermer()
        surface.PlaySound("physics/cardboard/cardboard_box_impact_soft1.wav")
        self:Remove()
    end

    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            self:Fermer()
        end
        self.fZoom = Lerp(math.min(FrameTime() * 12, 1), self.fZoom, tZooms[self.iZoom])
        if math.abs(self.fZoom - tZooms[self.iZoom]) < 0.002 then self.fZoom = tZooms[self.iZoom] end
    end

    function p:OnMouseWheeled(iDelta)
        self.iZoom = math.Clamp(self.iZoom + (iDelta > 0 and 1 or -1), 1, #tZooms)
    end

    function p:OnMousePressed(iCode)
        if iCode == MOUSE_RIGHT then return self:Fermer() end
        if iCode == MOUSE_LEFT then self.iZoom = self.iZoom % #tZooms + 1 end
    end

    function p:Paint(w, h)
        local fAnim = math.min((RealTime() - self.fOuvert) / 0.25, 1)
        surface.SetDrawColor(T.voile.r, T.voile.g, T.voile.b, T.voile.a * fAnim)
        surface.DrawRect(0, 0, w, h)

        local ed, sEtat
        if istable(id) then ed, sEtat = id, "ok" else ed, sEtat = SunsetJournal.Edition(id) end
        if not ed then
            local sText = (sEtat == "attente" and "Chargement de l'édition…")
                or (sEtat == "interdite" and "Vous n'avez pas acheté cette édition.")
                or "Cette édition n'est plus disponible."
            draw.SimpleText(sText, FontUI(26, true), w / 2, h / 2, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local fBase = math.min(w * 0.94, h * 0.88 * 1.5)
            -- page dessinee en taille entiere de police : on arrondit la largeur
            local fW = math.Round(fBase * self.fZoom)
            local fH = fW / 1.5
            local mx, my = self:CursorPos()
            local x = fW <= w and (w - fW) / 2 or (w - fW) * math.Clamp(mx / w, 0, 1)
            local y = fH <= h * 0.92 and (h * 0.96 - fH) / 2 or (h - fH) * math.Clamp(my / h, 0, 1)
            local fGlisse = (1 - fAnim) * 60
            SunsetJournal.DessinerUne(ed, math.Round(x), math.Round(y + fGlisse), fW)
        end

        -- qui a ecrit ce journal (pour le signaler au staff s'il est troll)
        if ed and ed.auteur and ed.auteur ~= "" then
            local sQui = "Écrit par " .. ed.auteur
            if ed.auteurId and ed.auteurId ~= "" then sQui = sQui .. "  ·  " .. ed.auteurId end
            if ed.date and ed.id then sQui = sQui .. "  ·  publié le " .. os.date("%d/%m/%Y à %H:%M", ed.date) end
            if self.bStaff and ed.auteurSteam and ed.auteurSteam ~= "" then sQui = sQui .. "  ·  Steam : " .. ed.auteurSteam end
            local sFont = FontUI(16, true)
            surface.SetFont(sFont)
            local tw = surface.GetTextSize(sQui)
            local bh = math.Round(34 * ScrH() / 1080)
            draw.RoundedBox(8, 12, 8, tw + 28, bh, T.carte)
            draw.SimpleText(sQui, sFont, 26, 8 + bh / 2, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local sAide = "Clic gauche / molette : zoom      Clic droit / Échap : fermer"
        draw.SimpleText(sAide, FontUI(16), w / 2, h - 18, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end

    -- Staff : copier le SteamID de l'auteur, retirer l'edition
    p.bStaff = SunsetJournal.IsStaff(LocalPlayer()) and not istable(id)
    if p.bStaff then
        local k = ScrH() / 1080
        local function Edition() return (SunsetJournal.Edition(id)) end
        local bRetirer = SunsetJournal.Bouton(p, "Retirer cette édition", T.rouge, function()
            local ed = Edition()
            if not ed then return end
            SunsetJournal.Confirmer("RETIRER L'ÉDITION", ("Retirer le n°%d de %s (%s) ? Plus personne ne pourra le lire."):format(ed.numero, ed.auteur, ed.auteurId),
                "Retirer", function()
                    net.Start("SunsetJournal:Retirer")
                        net.WriteUInt(id, 20)
                    net.SendToServer()
                    if IsValid(p) then p:Remove() end
                end, T.rouge)
        end)
        bRetirer:SetSize(math.Round(220 * k), math.Round(34 * k))
        bRetirer:SetPos(ScrW() - bRetirer:GetWide() - 12, 8)
        local bCopier = SunsetJournal.Bouton(p, "Copier le SteamID", T.ligne, function()
            local ed = Edition()
            if not ed or ed.auteurId == "" then return end
            SetClipboardText(ed.auteurId)
            SunsetJournal.Notifier("SteamID copié : " .. ed.auteurId)
        end)
        bCopier:SetSize(math.Round(190 * k), math.Round(34 * k))
        bCopier:SetPos(ScrW() - bRetirer:GetWide() - bCopier:GetWide() - 22, 8)
    end
end

---------------------------------------------------------------------------
-- Mes numeros (achetes ou ecrits). bVendeur : seulement ses propres editions, avec
-- le bouton pour choisir celle que l'on vend.
---------------------------------------------------------------------------
function SunsetJournal.OuvrirMesEditions(bVendeur)
    if IsValid(SunsetJournal.pMes) then SunsetJournal.pMes:Remove() end
    net.Start("SunsetJournal:MesEditions:Demande")
    net.SendToServer()

    local f = vgui.Create("DFrame")
    SunsetJournal.pMes = f
    local fw, fh = math.min(ScrW() * 0.42, 680), math.min(ScrH() * 0.62, 620)
    f:SetSize(fw, fh)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        draw.RoundedBoxEx(10, 0, 0, w, 54, T.panneau, true, true, false, false)
        draw.SimpleText(bVendeur and "MES ÉDITIONS" or "MES NUMÉROS", FontUI(22, true), 20, 27, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SunsetJournal.NOM, FontUI(15), w - 56, 27, T.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        if not self.bRecu then
            draw.SimpleText("Chargement…", FontUI(18), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif self.bVide then
            draw.SimpleText(bVendeur and "Vous n'avez encore publié aucune édition." or "Vous n'avez encore aucun numéro.", FontUI(18), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    local bClose = SunsetJournal.Bouton(f, "×", T.ligne, function() f:Remove() end)
    bClose:SetSize(36, 36)
    bClose:SetPos(fw - 46, 9)

    local scroll = vgui.Create("DScrollPanel", f)
    scroll:Dock(FILL)
    scroll:DockMargin(14, 50, 14, 14)
    f.scroll = scroll

    hook.Add("SunsetJournal:MesEditions", f, function(self, tListe)
        if bVendeur then
            local tMiennes = {}
            for _, e in ipairs(tListe) do
                if e.auteurMoi then tMiennes[#tMiennes + 1] = e end
            end
            tListe = tMiennes
        end
        self.bRecu = true
        self.bVide = #tListe == 0
        for _, e in ipairs(tListe) do
            local row = self.scroll:Add("DButton")
            row:SetText("")
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, 8)
            row:SetTall(math.Round(64 * ScrH() / 1080))
            row.Paint = function(pnl, w, h)
                draw.RoundedBox(8, 0, 0, w, h, pnl:IsHovered() and T.survol or T.ligne)
                draw.SimpleText("N° " .. e.numero, FontUI(22, true), 16, h / 2, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(SunsetJournal.Majuscules(e.titre), FontUI(17, true), 96, h * 0.36, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(SunsetJournal.Date(e.date) .. "  ·  " .. (e.auteurMoi and "écrit par vous" or ("par " .. e.auteur)),
                    FontUI(14), 96, h * 0.7, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if e.auteurMoi and LocalPlayer():GetNW2Int("SJ_Edition", 0) == e.id then
                    draw.RoundedBox(6, w - 130, h / 2 - 15, 116, 30, T.vert)
                    draw.SimpleText("EN VENTE", FontUI(14, true), w - 72, h / 2, T.fond, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            if e.auteurMoi and SunsetJournal.IsJournalist(LocalPlayer()) then
                local bVendre = SunsetJournal.Bouton(row, "Vendre celle-ci", T.accent2, function()
                    net.Start("SunsetJournal:Vendre")
                        net.WriteUInt(e.id, 20)
                    net.SendToServer()
                end)
                bVendre:Dock(RIGHT)
                bVendre:DockMargin(0, 12, 14, 12)
                bVendre:SetWide(math.Round(150 * ScrH() / 1080))
                bVendre.Think = function(pnl) pnl:SetVisible(LocalPlayer():GetNW2Int("SJ_Edition", 0) ~= e.id) end
            end
            row.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                self:Remove()
                SunsetJournal.OuvrirLecteur(e.id)
            end
        end
    end)
end

net.Receive("SunsetJournal:MesEditions", function()
    local t = {}
    for i = 1, net.ReadUInt(8) do
        t[i] = { id = net.ReadUInt(20), numero = net.ReadUInt(16), titre = net.ReadString(), auteur = net.ReadString(), date = net.ReadUInt(32), auteurMoi = net.ReadBool() }
    end
    hook.Run("SunsetJournal:MesEditions", t)
end)

