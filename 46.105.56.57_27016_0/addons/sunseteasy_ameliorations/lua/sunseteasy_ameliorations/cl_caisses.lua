-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/sunseteasy_ameliorations/cl_caisses.lua
--[[
    Caisses mystère : le panneau de l'onglet « Caisse mystère » du menu F1.

    Un seul panneau en Lua pur (pas de DHTML : il marche aussi en 32 bits), posé :
      - dans le menu F1 HTML (gms_ashop, wasied/cl_menu.lua) : le JS donne le rectangle de la zone
        centrale (SetTiles, champ « caisse ») et le panneau est posé par-dessus, comme les visuels d'articles ;
      - dans l'ancien menu Lua (gms_ashop, panels/cl_main.lua) : un onglet de plus, panneau en Dock(FILL).

    Le panneau n'envoie que des demandes (A.Envoyer) : le serveur paie, tire et répond.
    Les chances ne sont jamais affichées : on montre les raretés et ce que chacune donne.
]]--

local A = SunsetAmelio
local C = A.Config
local ACT = A.ACT

--[[----------------------------------------------------------------------
    Petits outils d'affichage (kit SunsetUI s'il est là)
------------------------------------------------------------------------]]
local FALLBACK = {
    Bg1 = Color(15, 19, 38), CardO = Color(24, 27, 50), Card2O = Color(33, 36, 57), HoverO = Color(34, 37, 58),
    StrokeO = Color(35, 38, 59), Stroke2O = Color(54, 57, 76), Txt = Color(238, 240, 255), Muted = Color(154, 160, 195),
    Muted2 = Color(110, 116, 148), Acc1 = Color(255, 177, 85), Acc2 = Color(255, 122, 72), Green = Color(46, 230, 168),
    Red = Color(255, 93, 108), Gold = Color(255, 194, 75),
}

local function P() return (SunsetUI and SunsetUI.Col) or FALLBACK end

local function R(n)
    if SunsetUI and SunsetUI.R then return SunsetUI.R(n) end
    return math.Round(n * math.min(ScrH() / 52, ScrW() / 82))
end

local polices = {}
local function F(poids, taille)
    if SunsetUI and SunsetUI.Font then return SunsetUI.Font(poids, taille) end
    local k = poids .. taille
    if not polices[k] then
        polices[k] = "SunsetAmelio_" .. k
        surface.CreateFont(polices[k], { font = "Montserrat " .. poids, size = R(taille), weight = 600 })
    end
    return polices[k]
end

local function Son(k)
    if SunsetUI and SunsetUI.Sound then SunsetUI.Sound(k) return end
    surface.PlaySound(k == "hover" and "garrysmod/ui_hover.wav" or "garrysmod/ui_click.wav")
end

local function Txt(s, font, x, y, col, ax, ay)
    return draw.SimpleText(s, font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

local function Boite(r, x, y, w, h, col)
    draw.RoundedBox(r, x, y, w, h, col)
end

-- Texte sur plusieurs lignes (coupe aux espaces)
local function Lignes(s, font, wMax)
    surface.SetFont(font)
    local out, ligne = {}, ""
    for mot in string.gmatch(s, "%S+") do
        local essai = (ligne == "") and mot or (ligne .. " " .. mot)
        if surface.GetTextSize(essai) > wMax and ligne ~= "" then
            out[#out + 1] = ligne
            ligne = mot
        else
            ligne = essai
        end
    end
    if ligne ~= "" then out[#out + 1] = ligne end
    return out
end

local function DessinerLignes(lignes, font, x, y, col, hLigne)
    for i, l in ipairs(lignes) do Txt(l, font, x, y + (i - 1) * hLigne, col) end
    return #lignes * hLigne
end

local function Prix(n) return string.Comma(n, " ") .. " Suncoins" end

-- Pastille de couleur (arc-en-ciel / disco / confettis : bandes de couleurs)
local function Pastille(def, x, y, w, h, alpha)
    alpha = alpha or 255
    if def.effet then
        local n = 6
        for i = 0, n - 1 do
            local base = (def.effet == "disco") and (CurTime() * 200) or 0
            local c = HSVToColor((base + i * 60) % 360, 0.85, 1)
            surface.SetDrawColor(c.r, c.g, c.b, alpha)
            surface.DrawRect(x + math.floor(w * i / n), y, math.ceil(w / n), h)
        end
        return
    end
    local c = def.couleur
    surface.SetDrawColor(c.r, c.g, c.b, alpha)
    surface.DrawRect(x, y, w, h)
end

--[[----------------------------------------------------------------------
    Bouton
------------------------------------------------------------------------]]
local function Bouton(parent, texte, fnClic, style)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte = texte
    b.Style = style or "acc"
    b.Police = F("Bold", 0.85)
    b.OnCursorEntered = function(s) if not s.Desactive then Son("hover") end end
    b.DoClick = function(s)
        if s.Desactive then return end
        Son("click")
        fnClic(s)
    end
    b.Paint = function(s, w, h)
        local pal = P()
        local survol = s:IsHovered() and not s.Desactive
        local fond, coul
        if s.Desactive then
            fond, coul = pal.Card2O, pal.Muted2
        elseif s.Style == "acc" then
            fond, coul = survol and pal.Acc1 or pal.Acc2, color_white
        elseif s.Style == "ok" then
            fond, coul = survol and Color(80, 240, 190) or pal.Green, Color(10, 20, 20)
        else
            fond, coul = survol and pal.HoverO or pal.Card2O, pal.Txt
        end
        Boite(R(0.45), 0, 0, w, h, fond)
        Txt(s.Texte, s.Police, w / 2, h / 2, coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- Bouton qui demande un 2e clic pour payer (évite les achats par erreur)
local function BoutonPayer(parent, texte, fnPayer)
    local b
    b = Bouton(parent, texte, function(s)
        if s.Confirmer and CurTime() < s.Confirmer then
            s.Confirmer = nil
            s.Texte = s.TexteBase
            fnPayer(s)
        else
            s.Confirmer = CurTime() + 3
            s.Texte = "Clique encore pour confirmer"
        end
    end, "acc")
    b.TexteBase = texte
    b.Think = function(s)
        if s.Confirmer and CurTime() > s.Confirmer then
            s.Confirmer = nil
            s.Texte = s.TexteBase
        end
    end
    function b:SetTexteBase(t)
        self.TexteBase = t
        if not self.Confirmer then self.Texte = t end
    end
    return b
end

--[[----------------------------------------------------------------------
    Style (couleurs de la boutique v2 : cartes sombres translucides, or, raretés)
------------------------------------------------------------------------]]
local V = {
    Carte = Color(0, 0, 0, 95), Carte2 = Color(0, 0, 0, 150), Survol = Color(255, 255, 255, 16),
    Trait = Color(255, 255, 255, 24), Trait2 = Color(255, 255, 255, 60),
    Or = Color(255, 201, 60), Texte = Color(255, 245, 232), Gris = Color(200, 204, 188), Gris2 = Color(150, 156, 142),
    BtnHaut = Color(255, 217, 95), BtnBas = Color(255, 165, 36), BtnOmbre = Color(181, 95, 0), BtnTexte = Color(59, 26, 0),
}
local matDegL = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local matDegU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas
local matDegD = Material("vgui/gradient-d") -- opaque en bas   -> transparent en haut

local function Degrade(mat, x, y, w, h, c, a)
    surface.SetMaterial(mat)
    surface.SetDrawColor(c.r, c.g, c.b, a or 255)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Contour arrondi (fond transparent possible)
local function Contour(r, x, y, w, h, col, ep)
    ep = ep or 1
    if SunsetUI and SunsetUI.BoxStroke then
        SunsetUI.BoxStroke(r, x, y, w, h, Color(0, 0, 0, 0), col, ep)
        return
    end
    surface.SetDrawColor(col)
    for i = 0, ep - 1 do surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2) end
end

-- Texte coupé avec « ... » s'il dépasse
local function Raccourcir(s, font, wMax)
    surface.SetFont(font)
    if surface.GetTextSize(s) <= wMax then return s end
    while #s > 1 and surface.GetTextSize(s .. "...") > wMax do s = string.sub(s, 1, -2) end
    return s .. "..."
end

-- Petite étiquette (rareté...) : fond sombre, point de couleur, texte coloré
local function Etiquette(texte, x, y, col, font)
    font = font or F("Bold", 0.6)
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(texte)
    local h = th + R(0.3)
    local w = tw + h + R(0.4)
    Boite(math.floor(h / 2), x, y, w, h, Color(0, 0, 0, 170))
    Boite(math.floor(h / 4), x + h / 2 - h / 4, y + h / 2 - h / 4, h / 2, h / 2, col)
    Txt(texte, font, x + h, y + h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return w, h
end

local function Majuscules(s) return SunsetUI and SunsetUI.Upper and SunsetUI.Upper(s) or string.upper(s) end

--[[----------------------------------------------------------------------
    Image d'une arme : icône du modèle (comme l'onglet Armes du F1), carrée et centrée
------------------------------------------------------------------------]]
local function ModeleArme(classe)
    local sw = weapons.GetStored(classe)
    local m = sw and sw.WorldModel
    if isstring(m) and m ~= "" then return m end
    return "models/weapons/w_rif_ak47.mdl"
end

local function ImageArme(parent, classe)
    local p = vgui.Create("ModelImage", parent)
    p:SetMouseInputEnabled(false)
    p.Modele = ModeleArme(classe)
    -- Place l'image (carré centré dans x, y, w, h) ; le modèle est posé une fois la taille connue
    function p:Poser(x, y, w, h)
        local t = math.max(8, math.floor(math.min(w, h)))
        self:SetPos(math.floor(x + w / 2 - t / 2), math.floor(y + h / 2 - t / 2))
        if self.Taille ~= t then
            self:SetSize(t, t)
            self.Taille = t
            self:SetModel(self.Modele)
        end
    end
    return p
end

--[[----------------------------------------------------------------------
    Bouton principal (doré, comme les boutons de la boutique) : 2e clic pour payer
------------------------------------------------------------------------]]
local function BoutonCTA(parent, texte, fnPayer)
    local b = BoutonPayer(parent, texte, fnPayer)
    b.Police = F("Bold", 0.95)
    b.Paint = function(s, w, h)
        local r, o = R(0.55), R(0.22)
        if s.Desactive then
            Boite(r, 0, 0, w, h, Color(255, 255, 255, 18))
            Txt(s.Texte, s.Police, w / 2, h / 2, V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local hc = h - o
        Boite(r, 0, o, w, hc, V.BtnOmbre)
        Boite(r, 0, 0, w, hc, V.BtnBas)
        Degrade(matDegU, r, 0, w - r * 2, hc * 0.85, V.BtnHaut)
        surface.SetDrawColor(255, 255, 255, 90)
        surface.DrawRect(r, 1, w - r * 2, 1)
        if s:IsHovered() then Boite(r, 0, 0, w, hc, Color(255, 255, 255, 28)) end
        if s.Confirmer then
            local a = 40 + 40 * math.sin(CurTime() * 10)
            Boite(r, 0, 0, w, hc, Color(255, 255, 255, a))
        end
        Txt(s.Texte, s.Police, w / 2, hc / 2, V.BtnTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

--[[----------------------------------------------------------------------
    Armes du joueur
------------------------------------------------------------------------]]
local function TrierParNom(l)
    table.sort(l, function(a, b) return string.lower(A.NomArme(a)) < string.lower(A.NomArme(b)) end)
    return l
end

-- Armes que le joueur possède : en main et permanentes (SBuy). avecAmeliorees : + celles qui ont déjà des améliorations
local function MesArmes(avecAmeliorees)
    local vu, l = {}, {}
    local function ajouter(c)
        if isstring(c) and not vu[c] and A.ArmeEligible(c) then vu[c] = true l[#l + 1] = c end
    end

    local ply = LocalPlayer()
    if IsValid(ply) then
        for _, w in ipairs(ply:GetWeapons()) do ajouter(w:GetClass()) end
    end
    for _, t in pairs((SBuy and SBuy.tWeaponsInventory) or {}) do
        if istable(t) then ajouter(t.class) elseif isstring(t) then ajouter(t) end
    end
    if avecAmeliorees then
        for c in pairs(A.Moi.armes) do ajouter(c) end
    end

    return TrierParNom(l), vu
end

-- Arme en main si elle est dans la liste, sinon la première
local function ArmeParDefaut(liste)
    local ply = LocalPlayer()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    local enMain = IsValid(w) and w:GetClass()
    for _, c in ipairs(liste) do if c == enMain then return c end end
    return liste[1]
end

local function Contient(liste, c)
    for _, x in ipairs(liste) do if x == c then return true end end
    return false
end

local function AmeliosStats(classe)
    local a = A.Moi.armes[classe]
    if not a then return nil end
    for typ in pairs(A.TypesStats) do if a[typ] then return a end end
    return nil
end

-- Résumé des améliorations d'une arme : « Chargeur : 55 balles », « Canon : +7 % de dégâts »...
local function Resume(classe)
    local a = A.Moi.armes[classe]
    local t = {}
    for _, typ in ipairs(C.OrdreTypes) do
        if a and a[typ] then t[#t + 1] = { C.Types[typ].nom .. " : " .. A.TexteValeur(typ, a[typ], classe), A.Rarete(A.RareteDe(typ, a[typ])).couleur } end
    end
    return t
end

--[[----------------------------------------------------------------------
    Grille d'armes : une carte par arme (image, nom, étiquette)
      opts.liste       -> classes à montrer
      opts.choisie()   -> classe choisie        opts.choisir(classe)
      opts.badge(c)    -> texte, couleur (étiquette en haut de la carte)
      opts.vide        -> { titre, texte } quand la liste est vide
------------------------------------------------------------------------]]
local function GrilleArmes(parent, opts)
    local sc = vgui.Create("DScrollPanel", parent)
    local barre = sc:GetVBar()
    barre:SetWide(R(0.35))
    barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = function(_, w, h) Boite(R(0.2), 0, 0, w, h, Color(255, 255, 255, 40)) end

    local grille = sc:Add("EditablePanel")
    grille:Dock(TOP)
    local cartes = {}

    for _, classe in ipairs(opts.liste) do
        local b = vgui.Create("DButton", grille)
        b:SetText("")
        b.Nom = A.NomArme(classe)
        b.Image = ImageArme(b, classe)
        b.OnCursorEntered = function() Son("hover") end
        b.DoClick = function() Son("click") opts.choisir(classe) end
        b.PerformLayout = function(s, w, h)
            s.Image:Poser(R(0.6), R(1.5), w - R(1.2), h - R(1.5) - R(1.9))
        end
        b.Paint = function(s, w, h)
            local choisie = opts.choisie() == classe
            local survol = s:IsHovered()
            local _, cb = nil, nil
            if opts.badge then _, cb = opts.badge(classe) end
            local accent = cb or V.Or
            local r = R(0.6)

            Boite(r, 0, 0, w, h, choisie and V.Carte2 or V.Carte)
            if survol and not choisie then Boite(r, 0, 0, w, h, V.Survol) end
            local aHalo = choisie and 80 or (cb and 34 or 0)
            if aHalo > 0 then Degrade(matDegD, r, h * 0.3, w - r * 2, h * 0.7 - r, accent, aHalo) end
            Contour(r, 0, 0, w, h, choisie and V.Or or (survol and V.Trait2 or V.Trait), choisie and 2 or 1)

            local font = F("Bold", 0.7)
            Txt(Raccourcir(s.Nom, font, w - R(1)), font, w / 2, h - R(0.95), choisie and V.Texte or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.PaintOver = function(s, w, h)
            if not opts.badge then return end
            local texte, cb = opts.badge(classe)
            if texte then Etiquette(texte, R(0.45), R(0.45), cb or V.Or) end
        end
        cartes[#cartes + 1] = b
    end

    grille.PerformLayout = function(g, w)
        local gap = R(0.6)
        local cols = math.max(2, math.floor((w + gap) / (R(6.8) + gap)))
        local cw = math.floor((w - gap * (cols - 1)) / cols)
        local ch = math.floor(cw * 0.86)
        for i, b in ipairs(cartes) do
            local c, l = (i - 1) % cols, math.floor((i - 1) / cols)
            b:SetPos(c * (cw + gap), l * (ch + gap))
            b:SetSize(cw, ch)
        end
        local n = math.ceil(#cartes / cols)
        local hT = n > 0 and (n * ch + (n - 1) * gap) or 0
        if g:GetTall() ~= hT then g:SetTall(hT) end
    end

    -- Liste vide : un message à la place des cartes
    if #opts.liste == 0 then
        local v = vgui.Create("DPanel", parent)
        v.Paint = function(_, w, h)
            local vide = opts.vide or {}
            Boite(R(0.6), 0, 0, w, h, V.Carte)
            Contour(R(0.6), 0, 0, w, h, V.Trait, 1)
            Txt(vide[1] or "Aucune arme", F("Bold", 1), w / 2, h / 2 - R(0.7), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local l = Lignes(vide[2] or "", F("Medium", 0.72), w - R(3))
            for i, s in ipairs(l) do Txt(s, F("Medium", 0.72), w / 2, h / 2 + R(0.5) + (i - 1) * R(1), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
        end
        sc:Remove()
        return v
    end

    return sc
end

local VIDE_ARMES = { "Tu n'as aucune arme à améliorer", "Prends une arme en main, ou achète une arme permanente dans la boutique : elle apparaîtra ici." }

-- Titre de colonne (« TES ARMES »...)
local function TitreColonne(parent, texte)
    local t = vgui.Create("DPanel", parent)
    t:Dock(TOP)
    t:SetTall(R(1.5))
    t.Paint = function(_, w, h) Txt(Majuscules(texte), F("Bold", 0.62), 0, h / 2, V.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return t
end

-- Lignes « ce que tu peux obtenir » : une barre par rareté, de Mythique à Commun
local function DessinerRaretes(x, y, w, hR, fnTexte, actuelle)
    local gap = math.max(2, math.floor(hR * 0.14))
    for i = #C.Raretes, 1, -1 do
        local rar = C.Raretes[i]
        local c = rar.couleur
        local h = hR - gap
        local r = R(0.35)
        Boite(r, x, y, w, h, Color(0, 0, 0, 105))
        Degrade(matDegL, x + r, y, w * 0.65, h, c, i == actuelle and 90 or 45)
        if i == #C.Raretes then
            -- Mythique : un reflet passe sur la barre
            local t = (CurTime() * 0.45) % 1.6
            local bx = x + (t - 0.3) * w
            Degrade(matDegL, bx, y, w * 0.18, h, color_white, 28)
        end
        Boite(R(0.12), x, y, R(0.28), h, c)
        if i == actuelle then Contour(r, x, y, w, h, c, 2) end
        local fr = F("Bold", 0.78)
        Txt(rar.nom, fr, x + R(0.85), y + h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local fx = x + w - R(0.8)
        if i == actuelle then
            surface.SetFont(fr)
            local nw = surface.GetTextSize(rar.nom)
            Txt("ACTUEL", F("Bold", 0.55), x + R(0.85) + nw + R(0.6), y + h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if fnTexte then Txt(fnTexte(i), F("Bold", 0.78), fx, y + h / 2, V.Texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        y = y + hR
    end
    return y
end

--[[----------------------------------------------------------------------
    Le panneau
------------------------------------------------------------------------]]
local SECTIONS = {
    { id = "chargeur", type = "chargeur" },
    { id = "canon", type = "canon" },
    { id = "poignee", type = "poignee" },
    { id = "recharge", type = "recharge" },
    { id = "couleurs", nom = "Reroll Couleurs", desc = "Une couleur de traçante ou de flamme, pour toutes tes armes." },
    { id = "compteur", nom = "Compteur d'éliminations", desc = "Compte les joueurs éliminés avec une arme." },
    { id = "echange", nom = "Échange d'améliorations", desc = "Fais passer les améliorations d'une arme à une autre." },
    -- menu Lua (32 bits) seulement : la boutique v2 a son propre encadré (InfosMenu ne l'envoie pas)
    { id = "legendaire", nom = "Légendaire au choix", desc = "Tes points de reroll : choisis l'arme et l'amélioration qui passe Légendaire." },
}

local function PrixSection(id)
    if C.Types[id] then return C.Prix.caisseArme end
    if id == "couleurs" then return C.Prix.caisseCouleurs end
    if id == "compteur" then return C.Prix.compteur end
    if id == "echange" then return C.Prix.echange end
    return 0
end

local function NomSection(s) return s.nom or C.Types[s.type].caisse end

-- Points de reroll (Légendaire au choix)
local function SeuilPoints() return math.max(math.floor(tonumber(C.PointsLegendaire) or 100), 1) end
local function MesPoints() return math.max(math.floor(tonumber(A.Moi.points) or 0), 0) end

-- Prix affiché d'une section : des Suncoins, ou les points pour le Légendaire au choix
local function TextePrix(id)
    if id == "legendaire" then return MesPoints() .. " / " .. SeuilPoints() .. " points" end
    return Prix(PrixSection(id))
end
local function DescSection(s) return s.desc or C.Types[s.type].desc end

local PANEL = {}

function PANEL:Init()
    self.Section = self.Section or "chargeur"
    self.Arme = nil         -- arme choisie (caisses d'arme, compteur, échange : arme de départ)
    self.ArmeVers = nil     -- échange : arme d'arrivée

    -- Colonne des caisses
    self.Gauche = vgui.Create("DScrollPanel", self)
    self.Gauche:GetVBar():SetWide(0)
    for _, s in ipairs(SECTIONS) do self:CarteSection(s) end

    self.Detail = vgui.Create("EditablePanel", self)

    -- Animation d'ouverture, par-dessus tout le panneau
    self.Roue = vgui.Create("EditablePanel", self)
    self.Roue:SetVisible(false)
    self.Roue:SetZPos(100)
    self:PreparerRoue()

    hook.Add("SunsetAmelio_Etat", self, function(s)
        if s.Roue:IsVisible() then s.EtatEnAttente = true return end
        s:Construire()
    end)

    hook.Add("SunsetAmelio_Resultat", self, function(s, r)
        if not s:EstAffiche() then return end
        return s:Resultat(r)
    end)

    -- Armes permanentes (SBuy) : demandées si le menu ne les a pas encore, la grille se refait à leur arrivée
    hook.Add("SBuy_WeaponsInventoryUpdated", self, function(s)
        if s.Roue:IsVisible() then s.EtatEnAttente = true return end
        s:Construire()
    end)
    if SBuy and not SBuy.bWeaponsReceived and SunsetShop and IsValid(SunsetShop.vFrame) and util.NetworkStringToID("SBuy:StoreActions") ~= 0 then
        net.Start("SBuy:StoreActions")
            net.WriteUInt(2, 8)
            net.WriteUInt(0, 12)
        net.SendToServer()
    end

    if not A.Moi.charge then A.Envoyer(ACT.Etat) end
    self:Construire()
end

-- Visible à l'écran (lui et tous ses parents)
function PANEL:EstAffiche()
    local p = self
    while IsValid(p) do
        if not p:IsVisible() then return false end
        p = p:GetParent()
    end
    return true
end

-- Une seule caisse, sans la colonne de gauche (boutique v2 : les cartes sont dans la page HTML)
function PANEL:ChoisirSection(id, unique)
    local ok = false
    for _, x in ipairs(SECTIONS) do if x.id == id then ok = true end end
    if not ok then return end
    unique = unique and true or false
    if self.Section == id and self.Unique == unique then return end

    self.Section = id
    self.Unique = unique
    self.ArmeVers = nil
    if id == "echange" and self.Arme and not AmeliosStats(self.Arme) then self.Arme = nil end
    self.Gauche:SetVisible(not unique)
    self:InvalidateLayout(true)
    self:Construire()
end

function PANEL:PerformLayout(w, h)
    local g = math.Clamp(math.floor(w * 0.3), R(12), R(17))
    self.Gauche:SetPos(0, 0)
    self.Gauche:SetSize(g, h)
    if self.Unique then
        self.Detail:SetPos(0, 0)
        self.Detail:SetSize(w, h)
    else
        self.Detail:SetPos(g + R(1), 0)
        self.Detail:SetSize(w - g - R(1), h)
    end
    self.Roue:SetPos(0, 0)
    self.Roue:SetSize(w, h)
end

function PANEL:CarteSection(s)
    local b = self.Gauche:Add("DButton")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, R(0.45))
    b:SetTall(R(3.6))
    b:SetText("")
    b.DoClick = function()
        if self.Section == s.id then return end
        Son("click")
        self.Section = s.id
        self.ArmeVers = nil
        if s.id == "echange" and self.Arme and not AmeliosStats(self.Arme) then self.Arme = nil end
        self:Construire()
    end
    b.Paint = function(btn, w, h)
        local pal = P()
        local actif = self.Section == s.id
        Boite(R(0.55), 0, 0, w, h, actif and pal.Card2O or (btn:IsHovered() and pal.HoverO or pal.CardO))
        if actif then Boite(R(0.15), 0, R(0.6), R(0.25), h - R(1.2), pal.Acc1) end
        Txt(NomSection(s), F("Bold", 0.85), R(0.9), R(0.55), pal.Txt)
        Txt(TextePrix(s.id), F("SemiBold", 0.68), R(0.9), h - R(0.55), pal.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end

-- Couleur de chaque reroll (la même que le halo de sa carte dans la boutique v2)
local COULEUR_SECTION = {
    chargeur = Color(255, 138, 31), canon = Color(255, 59, 79), poignee = Color(53, 224, 138), recharge = Color(47, 211, 255),
    couleurs = Color(163, 91, 255), compteur = Color(255, 210, 63), echange = Color(91, 140, 255),
}

-- Reconstruit le détail de la section choisie
function PANEL:Construire()
    self.Detail:Clear()
    self.EtatEnAttente = nil

    local s
    for _, x in ipairs(SECTIONS) do if x.id == self.Section then s = x end end
    if not s then return end
    local cs = COULEUR_SECTION[s.id] or V.Or

    -- En-tête : titre, description, prix
    local tete = vgui.Create("DPanel", self.Detail)
    tete:Dock(TOP)
    tete:SetTall(R(3.7))
    tete:DockMargin(0, 0, 0, R(0.7))
    tete.Paint = function(_, w, h)
        Boite(R(0.15), 0, R(0.3), R(0.3), R(2.7), cs)
        Txt(NomSection(s), F("Bold", 1.5), R(0.9), R(0.05), V.Texte)
        Txt(DescSection(s), F("Medium", 0.8), R(0.9), R(2.25), V.Gris)

        local fp = F("Bold", 1)
        local prix = TextePrix(s.id)
        surface.SetFont(fp)
        local tw = surface.GetTextSize(prix)
        local pw, ph = tw + R(2.2), R(2.3)
        local px, py = w - pw, R(0.55)
        Boite(R(0.55), px, py, pw, ph, Color(0, 0, 0, 140))
        Contour(R(0.55), px, py, pw, ph, cs, 2)
        Txt(prix, fp, px + pw / 2, py + ph / 2, V.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if not A.Moi.charge then
            Txt("Chargement de tes améliorations...", F("SemiBold", 0.66), px - R(0.8), py + ph / 2, V.Gris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if C.Types[s.id] then
        self:ConstruireCaisseArme(s.id)
    elseif s.id == "couleurs" then
        self:ConstruireCouleurs()
    elseif s.id == "compteur" then
        self:ConstruireCompteur()
    elseif s.id == "echange" then
        self:ConstruireEchange()
    elseif s.id == "legendaire" then
        self:ConstruireLegendaire()
    end
end

-- Bouton de paiement en bas d'une colonne (+ une note dessous) ; désactivé pendant le chargement et l'animation
-- Texte d'un bouton de reroll : « Gratuit » tant qu'il reste des rerolls gratuits (le serveur les prend d'abord)
local function TexteReroll(debut, prix)
    local g = tonumber(A.Moi.gratuits) or 0
    if g > 0 then return debut .. "  -  Gratuit (" .. g .. " restant" .. (g > 1 and "s" or "") .. ")" end
    return debut .. "  -  " .. Prix(prix)
end

function PANEL:BoutonPaiement(parent, texte, note, fnPayer, fnActif, fnTexte)
    local pied = vgui.Create("DPanel", parent)
    pied:Dock(BOTTOM)
    pied:SetTall(note and R(4.1) or R(3))
    pied:DockMargin(0, R(0.6), 0, 0)
    pied.Paint = function(_, w, h)
        if note then Txt(note, F("Medium", 0.64), w / 2, h - R(0.05), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
    end

    local b = BoutonCTA(pied, texte, fnPayer)
    b:Dock(TOP)
    b:SetTall(R(2.9))
    b.Think2 = b.Think
    b.Think = function(btn)
        btn:Think2()
        if fnTexte then btn:SetTexteBase(fnTexte()) end
        btn.Desactive = not A.Moi.charge or self.Roue:IsVisible() or (fnActif and not fnActif())
    end
    return b
end

-- Fiche d'une arme (colonne de droite) : grande image avec halo, nom, puis le contenu propre au reroll
-- fnDessin(fiche, w, y) dessine la suite et rend le y atteint
function PANEL:FicheArme(parent, couleur, fnDessin)
    local fiche = vgui.Create("DPanel", parent)
    fiche.HautImage = R(7.2)
    fiche.Paint = function(f, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), f.HautImage + R(1.5), couleur, 55)
        if not self.Arme then
            Txt("Choisis une arme", F("Bold", 1), w / 2, f.HautImage / 2 + R(0.6), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local font = F("Bold", 1.2)
        Txt(Raccourcir(A.NomArme(self.Arme), font, w - R(2)), font, w / 2, f.HautImage + R(0.75), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if fnDessin then fnDessin(f, w, f.HautImage + R(2.6)) end
    end

    function fiche:MettreArme(classe)
        if self.ClasseImage == classe then return end
        self.ClasseImage = classe
        if IsValid(self.Image) then self.Image:Remove() end
        self.Image = classe and ImageArme(self, classe) or nil
        self:InvalidateLayout()
    end

    -- La zone basse (bouton) est dockée en BOTTOM : on garde la mise en page du Dock
    fiche.PerformLayout = function(f, w, h)
        if IsValid(f.Image) then f.Image:Poser(R(1), R(0.5), w - R(2), f.HautImage - R(0.5)) end
    end
    fiche:DockPadding(R(1), 0, R(1), R(1))
    return fiche
end

-- Deux colonnes : grille à gauche (part de la largeur), fiche à droite
local function DeuxColonnes(corps, gauche, droite, part)
    corps.PerformLayout = function(_, w, h)
        local wl = math.floor(w * (part or 0.58))
        gauche:SetPos(0, 0)
        gauche:SetSize(wl, h)
        droite:SetPos(wl + R(0.9), 0)
        droite:SetSize(w - wl - R(0.9), h)
    end
end

--[[------------------------------ Rerolls d'arme ------------------------------]]
function PANEL:ConstruireCaisseArme(typ)
    local def = C.Types[typ]
    local cs = COULEUR_SECTION[typ] or V.Or
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end

    local corps = vgui.Create("EditablePanel", self.Detail)

    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local a = A.Moi.armes[classe]
            local v = a and a[typ]
            if not v then return nil end
            local r = A.RareteDe(typ, v)
            return A.Rarete(r).nom, A.Rarete(r).couleur
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local classe = self.Arme
        local a = A.Moi.armes[classe]
        local v = a and a[typ]
        local x0, wi = R(1), w - R(2)

        -- Valeur actuelle
        if v then
            local r = A.RareteDe(typ, v)
            local rar = A.Rarete(r)
            Txt("Actuellement", F("SemiBold", 0.72), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            Txt(A.TexteValeur(typ, v, classe), F("Bold", 1.15), w / 2, y + R(1.05), rar.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.8)
        else
            local base = typ == "chargeur" and ("Chargeur d'origine : " .. A.ChargeurOrigine(classe) .. " balles") or ("Pas encore d'amélioration " .. string.lower(def.nom))
            Txt(base, F("SemiBold", 0.8), w / 2, y + R(0.3), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2)
        end

        Txt(Majuscules("Ce que tu peux obtenir"), F("Bold", 0.62), x0, y, V.Gris2)
        y = y + R(1.1)
        local dispo = f:GetTall() - y - R(5.5)
        local hR = math.Clamp(math.floor(dispo / #C.Raretes), R(1.3), R(1.9))
        DessinerRaretes(x0, y, wi, hR, function(i) return A.TextePalier(typ, i, classe) end, v and A.RareteDe(typ, v) or nil)
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Lancer le reroll  -  " .. Prix(C.Prix.caisseArme),
        "Le nouveau résultat remplace l'ancien, même s'il est moins bon.",
        function() self:Ouvrir(ACT.CaisseArme, typ, self.Arme) end,
        function() return self.Arme ~= nil end,
        function() return TexteReroll("Lancer le reroll", C.Prix.caisseArme) end)

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Reroll Couleurs ------------------------------]]
function PANEL:ConstruireCouleurs()
    local cs = COULEUR_SECTION.couleurs
    local corps = vgui.Create("EditablePanel", self.Detail)

    -- Ce que donne chaque rareté : les couleurs de chacune
    local raretes = vgui.Create("DPanel", corps)
    raretes.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        local x0, wi, y = R(1), w - R(2), R(0.9)
        Txt(Majuscules("Ce que tu peux obtenir"), F("Bold", 0.62), x0, y, V.Gris2)
        y = y + R(1.2)

        local hR = math.floor((h - y - R(0.8)) / #C.Raretes)
        for i = #C.Raretes, 1, -1 do
            local rar = C.Raretes[i]
            local c = rar.couleur
            local hb = hR - R(0.3)
            Boite(R(0.4), x0, y, wi, hb, Color(0, 0, 0, 105))
            Degrade(matDegL, x0 + R(0.4), y, wi * 0.6, hb, c, 40)
            Boite(R(0.12), x0, y, R(0.28), hb, c)
            Txt(rar.nom, F("Bold", 0.78), x0 + R(0.85), y + R(0.3), c)

            -- les couleurs de cette rareté : pastille + nom
            local cx, cy = x0 + R(0.85), y + R(1.35)
            local fn = F("SemiBold", 0.64)
            surface.SetFont(fn)
            for _, d in ipairs(A.CouleursParRarete[i] or {}) do
                local nom = (d.type == "traceur" and "Traçante " or "Flamme ") .. string.lower(d.nom)
                local tw = surface.GetTextSize(nom)
                if cx + R(1) + tw > x0 + wi - R(0.4) then cx, cy = x0 + R(0.85), cy + R(1) end
                if cy + R(0.8) < y + hb then
                    Pastille(d, cx, cy + R(0.1), R(0.6), R(0.6))
                    Txt(nom, fn, cx + R(0.85), cy, V.Texte)
                end
                cx = cx + R(0.85) + tw + R(0.9)
            end
            y = y + hR
        end
    end

    -- Ta collection : clic sur une couleur débloquée pour la porter, puis le bouton de paiement
    local collection = vgui.Create("DPanel", corps)
    collection:DockPadding(R(1), R(3.4), R(1), R(1))
    collection.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), R(5), cs, 45)
        Txt("Ta collection", F("Bold", 1.1), R(1), R(0.8), V.Texte)
        Txt("Clique une couleur débloquée pour la porter sur toutes tes armes.", F("Medium", 0.66), R(1), R(2.25), V.Gris)
    end

    local function Rangee(typ, titre)
        local r = vgui.Create("DPanel", collection)
        r:Dock(TOP)
        r:DockMargin(0, R(0.3), 0, R(0.4))
        r.Paint = function(_, w, h)
            Txt(Majuscules(titre), F("Bold", 0.62), 0, 0, V.Gris2)
        end

        local cases = {}
        local function Case(d)
            local b = vgui.Create("DButton", r)
            b:SetText("")
            b.DoClick = function()
                local id = d and d.id or ""
                if d and not A.Moi.couleurs[d.id] then return end
                if (A.Moi.equipe[typ] or "") == id then return end
                Son("click")
                A.Envoyer(ACT.Porter, typ, id)
            end
            b.Paint = function(s, w, h)
                local possede = (not d) or A.Moi.couleurs[d.id]
                local portee = (A.Moi.equipe[typ] or "") == (d and d.id or "")
                local rr = R(0.45)
                Boite(rr, 0, 0, w, h, Color(0, 0, 0, 130))
                local m = R(0.22)
                if d then
                    Pastille(d, m, m, w - m * 2, h - m * 2, possede and 255 or 28)
                    if not possede then Txt("?", F("Bold", 0.85), w / 2, h / 2, V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
                else
                    Txt("Aucune", F("Bold", 0.52), w / 2, h / 2, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if portee then
                    Contour(rr, 0, 0, w, h, V.Or, 3)
                elseif s:IsHovered() and possede then
                    Contour(rr, 0, 0, w, h, V.Trait2, 2)
                else
                    Contour(rr, 0, 0, w, h, V.Trait, 1)
                end
            end
            b:SetTooltip(d and (d.nom .. " (" .. A.Rarete(d.rarete).nom .. ")" .. (A.Moi.couleurs[d.id] and "" or " : pas encore débloquée")) or "Traçante / flamme d'origine")
            cases[#cases + 1] = b
        end

        Case(nil)
        for _, d in ipairs(C.Couleurs) do if d.type == typ then Case(d) end end

        r.PerformLayout = function(p, w, h)
            local t, gap = R(2.2), R(0.35)
            local x, y = 0, R(1.2)
            for _, b in ipairs(cases) do
                if x + t > w then x, y = 0, y + t + gap end
                b:SetPos(x, y)
                b:SetSize(t, t)
                x = x + t + gap
            end
            local hT = y + t
            if p:GetTall() ~= hT then p:SetTall(hT) end
        end
        return r
    end

    Rangee("traceur", "Traçantes")
    Rangee("flamme", "Flammes")

    self:BoutonPaiement(collection, "Lancer le reroll  -  " .. Prix(C.Prix.caisseCouleurs),
        ("Couleur déjà débloquée : %s te sont rendus."):format(Prix(math.floor(C.Prix.caisseCouleurs * (C.RemboursementDoublon or 0)))),
        function() self:Ouvrir(ACT.CaisseCouleurs) end, nil,
        function() return TexteReroll("Lancer le reroll", C.Prix.caisseCouleurs) end)

    DeuxColonnes(corps, raretes, collection, 0.5)
    corps:Dock(FILL)
end

--[[------------------------------ Compteur d'éliminations ------------------------------]]
function PANEL:ConstruireCompteur()
    local cs = COULEUR_SECTION.compteur
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end

    local corps = vgui.Create("EditablePanel", self.Detail)
    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local a = A.Moi.armes[classe]
            if a and a.compteur then return string.Comma(a.compteur, " ") .. " kills", cs end
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local a = A.Moi.armes[self.Arme]
        if a and a.compteur then
            Txt(string.Comma(a.compteur, " "), F("Bold", 2.4), w / 2, y, cs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.7)
            Txt(a.compteur > 1 and "éliminations avec cette arme" or "élimination avec cette arme", F("SemiBold", 0.8), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(1.8)
        else
            Txt("Pas encore de compteur sur cette arme", F("SemiBold", 0.85), w / 2, y + R(0.3), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.1)
        end
        local font = F("Medium", 0.74)
        local l = Lignes("Le compteur s'installe à vie sur l'arme choisie. Il compte les joueurs que tu élimines avec elle "
            .. "et s'affiche au-dessus de tes munitions quand tu l'as en main.", font, w - R(3))
        for i, s in ipairs(l) do Txt(s, font, w / 2, y + (i - 1) * R(1.05), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Installer le compteur  -  " .. Prix(C.Prix.compteur), nil,
        function() self:Ouvrir(ACT.Compteur, self.Arme) end,
        function()
            local a = self.Arme and A.Moi.armes[self.Arme]
            return self.Arme ~= nil and not (a and a.compteur)
        end)

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Légendaire au choix (menu Lua) ------------------------------]]
function PANEL:ConstruireLegendaire()
    local cs = A.Rarete(A.LEGENDAIRE).couleur
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end
    if not C.Types[self.TypeChoix or ""] then self.TypeChoix = C.OrdreTypes[1] end

    local function Rar(classe, typ)
        local a = classe and A.Moi.armes[classe]
        local v = a and a[typ]
        return v and A.RareteDe(typ, v) or 0, v
    end

    local corps = vgui.Create("EditablePanel", self.Detail)
    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local r = Rar(classe, self.TypeChoix)
            if r > 0 then return A.Rarete(r).nom, A.Rarete(r).couleur end
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local typ, classe = self.TypeChoix, self.Arme
        local r, v = Rar(classe, typ)
        local pts, seuil = MesPoints(), SeuilPoints()
        Txt(pts .. " / " .. seuil .. " points de reroll", F("Bold", 1), w / 2, y, pts >= seuil and cs or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.8)
        Txt(C.Types[typ].nom .. " actuel : " .. (v and (A.TexteValeur(typ, v, classe) .. " (" .. A.Rarete(r).nom .. ")") or "aucun"),
            F("SemiBold", 0.75), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.3)
        Txt("Légendaire : " .. A.TextePalier(typ, A.LEGENDAIRE, classe), F("Bold", 0.95), w / 2, y, cs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.9)
        local font = F("Medium", 0.7)
        local l = Lignes("Chaque reroll d'arme payé en Suncoins te donne 1 point. Avec " .. seuil .. " points, l'amélioration choisie "
            .. "passe Légendaire (valeur au hasard dans le palier Légendaire) et tout le serveur est prévenu.", font, w - R(3))
        for i, ligne in ipairs(l) do Txt(ligne, font, w / 2, y + (i - 1) * R(1), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Prendre mon Légendaire  -  " .. SeuilPoints() .. " points", nil,
        function() self:Ouvrir(ACT.Choix, self.TypeChoix, self.Arme) end,
        function() return self.Arme ~= nil and MesPoints() >= SeuilPoints() and Rar(self.Arme, self.TypeChoix) < A.LEGENDAIRE end,
        function()
            if MesPoints() < SeuilPoints() then return "Encore " .. (SeuilPoints() - MesPoints()) .. " points" end
            if self.Arme and Rar(self.Arme, self.TypeChoix) >= A.LEGENDAIRE then return "Déjà Légendaire ou mieux" end
            return "Prendre mon Légendaire  -  " .. SeuilPoints() .. " points"
        end)

    -- Choix de l'amélioration (au-dessus du bouton)
    local types = vgui.Create("DPanel", fiche)
    types:Dock(BOTTOM)
    types:SetTall(R(2.4))
    types:DockMargin(0, R(0.6), 0, 0)
    types.Paint = nil
    local boutons = {}
    for _, typ in ipairs(C.OrdreTypes) do
        local b = vgui.Create("DButton", types)
        b:SetText("")
        b.DoClick = function()
            Son("click")
            self.TypeChoix = typ -- les badges de la grille se redessinent seuls
        end
        b.Paint = function(btn, w, h)
            local on = self.TypeChoix == typ
            Boite(R(0.45), 0, 0, w, h, on and Color(255, 177, 85, 60) or (btn:IsHovered() and V.Survol or V.Carte2))
            if on then Contour(R(0.45), 0, 0, w, h, cs, 2) end
            local font = F("Bold", 0.72)
            Txt(Raccourcir(C.Types[typ].nom, font, w - R(0.6)), font, w / 2, h / 2, on and V.Texte or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        boutons[#boutons + 1] = b
    end
    types.PerformLayout = function(_, w, h)
        local n, e = #boutons, R(0.4)
        local bw = (w - e * (n - 1)) / n
        for i, b in ipairs(boutons) do
            b:SetPos(math.floor((i - 1) * (bw + e)), 0)
            b:SetSize(math.floor(bw), h)
        end
    end

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Échange ------------------------------]]
function PANEL:ConstruireEchange()
    local cs = COULEUR_SECTION.echange
    local sources = {}
    for _, c in ipairs(MesArmes(true)) do if AmeliosStats(c) then sources[#sources + 1] = c end end
    local cibles = MesArmes(false)
    if not Contient(sources, self.Arme) then self.Arme = sources[1] end
    if self.ArmeVers == self.Arme or not Contient(cibles, self.ArmeVers) then self.ArmeVers = nil end

    local corps = vgui.Create("EditablePanel", self.Detail)

    local function Badge(classe)
        local a = AmeliosStats(classe)
        if not a then return nil end
        local best = 1
        for typ in pairs(A.TypesStats) do if a[typ] then best = math.max(best, A.RareteDe(typ, a[typ])) end end
        return A.Rarete(best).nom, A.Rarete(best).couleur
    end

    local g = vgui.Create("EditablePanel", corps)
    TitreColonne(g, "1. Arme qui donne ses améliorations")
    local d = vgui.Create("EditablePanel", corps)
    TitreColonne(d, "2. Arme qui les reçoit")

    local l2
    local function RemplirCibles()
        if IsValid(l2) then l2:Remove() end
        local l = {}
        for _, c in ipairs(cibles) do if c ~= self.Arme then l[#l + 1] = c end end
        l2 = GrilleArmes(d, {
            liste = l,
            vide = { "Aucune autre arme", "Il te faut une deuxième arme pour y faire passer les améliorations." },
            choisie = function() return self.ArmeVers end,
            choisir = function(c) self.ArmeVers = c end,
            badge = Badge,
        })
        l2:Dock(FILL)
    end

    local l1 = GrilleArmes(g, {
        liste = sources,
        vide = { "Aucune arme améliorée", "Fais d'abord un reroll Chargeur, Canon, Poignée ou Rechargement sur une arme." },
        choisie = function() return self.Arme end,
        choisir = function(c)
            if self.Arme == c then return end
            self.Arme = c
            if self.ArmeVers == c then self.ArmeVers = nil end
            RemplirCibles()
        end,
        badge = Badge,
    })
    l1:Dock(FILL)
    RemplirCibles()

    -- Résumé : ce que chaque arme aura après l'échange, puis le bouton
    local resume = vgui.Create("DPanel", corps)
    resume:DockPadding(R(1), 0, R(1), R(1))
    resume.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), R(5), cs, 45)
        local x0, y = R(1), R(0.9)
        Txt("Après l'échange", F("Bold", 1.1), x0, y, V.Texte)
        y = y + R(2)
        if not self.Arme or not self.ArmeVers then
            local l = Lignes("Choisis l'arme qui donne, puis celle qui reçoit : leurs améliorations sont échangées. Le compteur d'éliminations reste sur son arme.", F("Medium", 0.74), w - R(2))
            for i, s in ipairs(l) do Txt(s, F("Medium", 0.74), x0, y + (i - 1) * R(1.05), V.Gris) end
            return
        end
        local function Bloc(classe, autre)
            Txt(Raccourcir(A.NomArme(classe), F("Bold", 0.85), w - R(2)), F("Bold", 0.85), x0, y, V.Texte)
            y = y + R(1.3)
            local t = Resume(autre)
            if #t == 0 then t = { { "aucune amélioration", V.Gris2 } } end
            for _, l in ipairs(t) do
                Boite(R(0.15), x0, y + R(0.3), R(0.4), R(0.4), l[2])
                Txt(l[1], F("SemiBold", 0.72), x0 + R(0.8), y, V.Gris)
                y = y + R(1)
            end
            y = y + R(0.8)
        end
        Bloc(self.ArmeVers, self.Arme)
        Bloc(self.Arme, self.ArmeVers)
    end

    self:BoutonPaiement(resume, "Échanger  -  " .. Prix(C.Prix.echange), nil,
        function() self:Ouvrir(ACT.Echange, self.Arme, self.ArmeVers) end,
        function() return self.Arme ~= nil and self.ArmeVers ~= nil and AmeliosStats(self.Arme) ~= nil end)

    corps.PerformLayout = function(_, w, h)
        local gap = R(0.9)
        local wr = math.floor(w * 0.3)
        local wl = math.floor((w - wr - gap * 2) / 2)
        g:SetPos(0, 0)
        g:SetSize(wl, h)
        d:SetPos(wl + gap, 0)
        d:SetSize(wl, h)
        resume:SetPos(wl * 2 + gap * 2, 0)
        resume:SetSize(w - wl * 2 - gap * 2, h)
    end

    corps:Dock(FILL)
end

--[[----------------------------------------------------------------------
    Ouverture : demande au serveur, puis animation à la réponse
------------------------------------------------------------------------]]
function PANEL:Ouvrir(action, a, b)
    if action == ACT.CaisseArme and not b then return end
    if (action == ACT.Compteur) and not a then return end
    if action == ACT.Echange and not (a and b) then return end
    if action == ACT.Choix and not (a and b) then return end

    self.Demande = { action = action, a = a, b = b, t = CurTime() }

    if action == ACT.CaisseArme or action == ACT.CaisseCouleurs then
        self:AfficherRoue("attente")
    end

    A.Envoyer(action, a, b)
end

function PANEL:Toast(texte, ok)
    self.ToastTexte, self.ToastOk, self.ToastFin = texte, ok, CurTime() + 4.5
end

function PANEL:Resultat(r)
    local dem = self.Demande
    self.Demande = nil

    if not r.ok then
        if self.Roue:IsVisible() and self.Roue.Etape == "attente" then self.Roue:SetVisible(false) end
        self:Toast(r.message ~= "" and r.message or "Impossible pour le moment.", false)
        if self.EtatEnAttente then self:Construire() end
        return true
    end

    if r.action == ACT.CaisseArme or r.action == ACT.CaisseCouleurs then
        self.DerniereDemande = dem
        self:LancerRoue(r)
        return true
    end

    if r.action == ACT.Choix and C.Types[r.typ] then
        surface.PlaySound("buttons/bell1.wav")
        self:Toast(C.Types[r.typ].nom .. " LÉGENDAIRE : " .. A.TexteValeur(r.typ, r.valeur, r.classe) .. " (" .. A.NomArme(r.classe) .. ")", true)
        return true
    end

    if r.message ~= "" then self:Toast(r.message, true) end
    return true
end

--[[----------------------------------------------------------------------
    La roue : une bande de cases qui défile puis s'arrête sur le résultat
------------------------------------------------------------------------]]
-- Proportions des cases de DÉCOR seulement (le résultat vient du serveur) ; pas de Mythique en décor
local DECOR = { 60, 26, 9, 4, 1, 0 }

local function RareteDecor()
    local total = 0
    for _, p in ipairs(DECOR) do total = total + p end
    local r, c = math.random() * total, 0
    for i, p in ipairs(DECOR) do
        c = c + p
        if r < c then return i end
    end
    return 1
end

local NB_CASES, CASE_GAGNANTE = 46, 39

local function CaseArme(typ, classe, rarete, valeur)
    if not valeur then
        local p = C.Types[typ].paliers[rarete]
        valeur = math.random(p[1], p[2])
    end
    local texte = A.TexteValeur(typ, valeur, classe)
    texte = string.gsub(texte, " de temps de recharge", " recharge")
    return { rarete = rarete, texte = texte }
end

local function CaseCouleur(rarete, def)
    if not def then
        local l = A.CouleursParRarete[rarete]
        if not l or #l == 0 then l = A.CouleursParRarete[1] end
        def = l[math.random(#l)]
    end
    return { rarete = rarete, def = def, texte = (def.type == "traceur" and "Traçante " or "Flamme ") .. string.lower(def.nom) }
end

function PANEL:PreparerRoue()
    local roue = self.Roue

    roue.Paint = function(s, w, h)
        local pal = P()
        Boite(R(0.6), 0, 0, w, h, Color(0, 0, 0, 235))

        local tc = R(6.2)            -- taille d'une case
        local ecart = R(0.35)
        local pas = tc + ecart
        local yBande = math.floor(h * 0.36 - tc / 2)
        local cx = w / 2

        if s.Etape == "attente" then
            local a = (CurTime() * 2) % 1
            Txt("Reroll en cours...", F("Bold", 1.1), cx, yBande + tc / 2, ColorAlpha(V.Texte, 150 + 100 * math.sin(a * math.pi * 2)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if CurTime() - (s.Debut or 0) > 12 then s:SetVisible(false) self:Toast("Pas de réponse du serveur, réessaie.", false) end
            return
        end

        -- position de la bande
        local t = math.Clamp((CurTime() - s.Debut) / s.Duree, 0, 1)
        local e = 1 - (1 - t) ^ 4
        local decalage = e * s.Cible

        -- tic quand une case passe sous le repère
        local idx = math.floor((decalage + pas / 2) / pas)
        if idx ~= s.DerniereCase and t < 1 then
            s.DerniereCase = idx
            surface.PlaySound("garrysmod/ui_hover.wav")
        end

        local x0 = cx - tc / 2 - decalage
        local sx, sy = s:LocalToScreen(0, 0) -- le rognage se donne en coordonnées d'écran
        render.SetScissorRect(sx + R(1), sy + yBande - R(1), sx + w - R(1), sy + yBande + tc + R(1), true)
        for i, c in ipairs(s.Cases) do
            local x = x0 + (i - 1) * pas
            if x + tc > 0 and x < w then
                local rar = A.Rarete(c.rarete)
                local gagnante = s.Etape == "fini" and i == CASE_GAGNANTE
                Boite(R(0.45), x, yBande, tc, tc, gagnante and Color(255, 255, 255, 34) or Color(255, 255, 255, 12))
                Boite(0, x, yBande + tc - R(0.45), tc, R(0.45), rar.couleur)
                if c.def then
                    Pastille(c.def, x + tc * 0.3, yBande + tc * 0.18, tc * 0.4, tc * 0.4)
                end
                if not c.lignes then c.lignes = Lignes(c.texte, F("Bold", 0.68), tc - R(0.6)) end
                local lignes = c.lignes
                local yT = c.def and (yBande + tc * 0.66) or (yBande + tc * 0.42 - #lignes * R(0.45))
                for j, l in ipairs(lignes) do
                    Txt(l, F("Bold", 0.68), x + tc / 2, yT + (j - 1) * R(0.9), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if gagnante then
                    surface.SetDrawColor(rar.couleur.r, rar.couleur.g, rar.couleur.b, 255)
                    for k = 0, 2 do surface.DrawOutlinedRect(x - k, yBande - k, tc + k * 2, tc + k * 2) end
                end
            end
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        -- repère central
        Boite(0, cx - R(0.1), yBande - R(0.9), R(0.2), tc + R(1.8), V.Or)

        if t >= 1 and s.Etape == "roule" then
            s.Etape = "fini"
            s.Fin = CurTime()
            self:FinRoue()
        end

        if s.Etape == "fini" then
            local r = s.Resultat
            local rar = A.Rarete(r.rarete)
            local f = math.Clamp((CurTime() - s.Fin) / 0.35, 0, 1)
            local y = yBande + tc + R(2)
            Txt(SunsetUI and SunsetUI.Upper and SunsetUI.Upper(rar.nom) or string.upper(rar.nom), F("Bold", 2), cx, y, ColorAlpha(rar.couleur, 255 * f), TEXT_ALIGN_CENTER)
            y = y + R(2.6)
            Txt(s.Titre or "", F("Bold", 1.1), cx, y, ColorAlpha(V.Texte, 255 * f), TEXT_ALIGN_CENTER)
            y = y + R(1.6)
            if s.SousTitre then Txt(s.SousTitre, F("Medium", 0.8), cx, y, ColorAlpha(V.Gris, 255 * f), TEXT_ALIGN_CENTER) end
        end
    end

    roue.OnMousePressed = function() end -- bloque les clics vers le panneau dessous

    -- Boutons de fin : relancer / fermer
    roue.Relancer = Bouton(roue, "", function()
        local dem = self.DerniereDemande
        if not dem then return end
        self:Ouvrir(dem.action, dem.a, dem.b)
    end, "acc")
    roue.Fermer = Bouton(roue, "Fermer", function()
        roue:SetVisible(false)
        if self.EtatEnAttente then self:Construire() end
    end, "sec")

    roue.PerformLayout = function(s, w, h)
        local wb, hb = R(13), R(2.4)
        local y = math.floor(h - R(1.4) - hb)
        s.Relancer:SetSize(wb, hb)
        s.Fermer:SetSize(R(7), hb)
        local total = wb + R(0.8) + R(7)
        s.Relancer:SetPos(math.floor(w / 2 - total / 2), y)
        s.Fermer:SetPos(math.floor(w / 2 - total / 2) + wb + R(0.8), y)
    end
end

function PANEL:AfficherRoue(etape)
    local roue = self.Roue
    roue.Etape = etape
    roue.Debut = CurTime()
    roue.Relancer:SetVisible(false)
    roue.Fermer:SetVisible(false)
    roue:SetVisible(true)
    roue:MoveToFront()
end

function PANEL:LancerRoue(r)
    local roue = self.Roue
    local cases = {}
    local gagnante

    if r.action == ACT.CaisseArme then
        local typ, classe = r.typ, r.classe
        for i = 1, NB_CASES do cases[i] = CaseArme(typ, classe, RareteDecor()) end
        gagnante = CaseArme(typ, classe, r.rarete, r.valeur)
        roue.Titre = C.Types[typ].nom .. " : " .. A.TexteValeur(typ, r.valeur, classe)
        roue.SousTitre = "sur " .. A.NomArme(classe)
        roue.Prix = C.Prix.caisseArme
    else
        local def = A.CouleurParId[r.couleur]
        for i = 1, NB_CASES do cases[i] = CaseCouleur(RareteDecor()) end
        gagnante = CaseCouleur(r.rarete, def)
        roue.Titre = gagnante.texte
        if r.rendu and r.rendu > 0 then
            roue.SousTitre = "Déjà débloquée : " .. Prix(r.rendu) .. " te sont rendus."
        elseif def and (A.Moi.equipe[def.type] == def.id) then
            roue.SousTitre = "Débloquée et portée sur toutes tes armes !"
        else
            roue.SousTitre = "Débloquée ! Choisis-la dans ta collection pour la porter."
        end
        roue.Prix = C.Prix.caisseCouleurs
    end
    cases[CASE_GAGNANTE] = gagnante

    local tc, ecart = R(6.2), R(0.35)
    local pas = tc + ecart

    roue.Cases = cases
    roue.Resultat = r
    roue.Duree = math.max((C.DureeAnimation or 6) - 0.8, 2)
    roue.Cible = (CASE_GAGNANTE - 1) * pas + math.Rand(-0.38, 0.38) * tc
    roue.DerniereCase = nil
    self:AfficherRoue("roule")
end

function PANEL:FinRoue()
    local roue = self.Roue
    local r = roue.Resultat
    surface.PlaySound("garrysmod/content_downloaded.wav")
    if r.rarete >= (C.AnnonceRareteMin or 5) then surface.PlaySound("buttons/bell1.wav") end

    roue.Relancer.Texte = TexteReroll("Relancer", roue.Prix or 0)
    roue.Relancer:SetVisible(true)
    roue.Fermer:SetVisible(true)
end

function PANEL:Paint(w, h) end

function PANEL:PaintOver(w, h)
    if not self.ToastFin or CurTime() > self.ToastFin then return end
    local pal = P()
    local font = F("SemiBold", 0.8)
    surface.SetFont(font)
    local tw = surface.GetTextSize(self.ToastTexte)
    local bw, bh = tw + R(2), R(2.2)
    local x, y = w / 2 - bw / 2, h - bh - R(4.6)
    local a = math.Clamp((self.ToastFin - CurTime()) / 0.4, 0, 1) * 255
    Boite(R(0.5), x, y, bw, bh, ColorAlpha(self.ToastOk and Color(20, 70, 55) or Color(90, 25, 35), a))
    Txt(self.ToastTexte, font, w / 2, y + bh / 2, ColorAlpha(pal.Txt, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("SunsetAmelio.Caisses", PANEL, "EditablePanel")

--[[----------------------------------------------------------------------
    Branchement dans les menus F1
------------------------------------------------------------------------]]
A.NomOnglet = "Reroll"

-- Boutique v2 (page HTML) : les cartes de la section « Améliorations d'armes » de la page Caisse mystère
local COULEURS_CARTES = {
    chargeur = "#ff8a1f", canon = "#ff3b4f", poignee = "#35e08a", recharge = "#2fd3ff",
    couleurs = "#a35bff", compteur = "#ffd23f", echange = "#5b8cff",
}
function A.InfosMenu()
    local l = {}
    for _, s in ipairs(SECTIONS) do
        if s.id ~= "legendaire" then -- la page v2 a son propre encadré pour le Légendaire au choix
            l[#l + 1] = {
                id = s.id,
                nom = NomSection(s),
                desc = DescSection(s),
                prix = PrixSection(s.id),
                c = COULEURS_CARTES[s.id] or "#ff8a1f",
                caisse = (C.Types[s.id] or s.id == "couleurs") and true or false,
                page = true, -- sa fiche est dans la page v2 (compteur et échange aussi)
            }
        end
    end
    return l
end

-- Ancien menu Lua (AShop_Main, 32 bits) : un onglet de plus
function A.CreerPanneau(parent)
    local p = vgui.Create("SunsetAmelio.Caisses", parent)
    return p
end

-- Menu HTML (SunsetShop) : le JS envoie le rectangle de la zone centrale quand l'onglet est ouvert
-- (zone = nil : autre onglet, on cache le panneau). Le panneau est gardé d'une ouverture à l'autre.
function A.ZoneMenuHTML(vFrame, zone, visible)
    if not IsValid(vFrame) then return end
    local p = vFrame.vSunsetCaisses

    if not istable(zone) then
        if IsValid(p) then p:SetVisible(false) end
        return
    end

    if not IsValid(p) then
        -- même parent que l'aperçu du personnage : le DHTML plein écran (mêmes coordonnées que le JS)
        p = vgui.Create("SunsetAmelio.Caisses", IsValid(vFrame.vHTML) and vFrame.vHTML or vFrame)
        vFrame.vSunsetCaisses = p
    end

    -- Boutique v2 : la page dit quelle caisse est ouverte (zone.s), le panneau n'en montre qu'une
    if isstring(zone.s) and p.ChoisirSection then p:ChoisirSection(zone.s, true) end

    local x, y = math.Round(tonumber(zone.x) or 0), math.Round(tonumber(zone.y) or 0)
    local w, h = math.Round(tonumber(zone.w) or 0), math.Round(tonumber(zone.h) or 0)
    p:SetPos(x, y)
    p:SetSize(w, h)
    p:SetVisible(visible ~= false and w > 10 and h > 10)
    p:MoveToFront()
end

-- Fenêtre HTML cachée (popup du menu, fermeture) : le panneau suit
function A.VisibiliteMenuHTML(vFrame, visible)
    if not IsValid(vFrame) then return end
    local p = vFrame.vSunsetCaisses
    if IsValid(p) and not visible then p:SetVisible(false) end
end

--[[----------------------------------------------------------------------
    Boutique v2 (page HTML, 64 bits) : les fiches des rerolls d'arme et des couleurs sont DANS la page.
    Le Lua lui donne l'état du joueur (AmelioEtat), reçoit ses demandes (gmod.AmelioAction) et lui
    renvoie la réponse du serveur (AmelioResultat) : la page ne fait que la mise en scène du tirage.
    Compteur et Échange aussi (pas de tirage : le serveur répond, la page affiche). En 32 bits : le panneau Lua, pour tout.
------------------------------------------------------------------------]]
local function Hex(c) return string.format("#%02x%02x%02x", c.r, c.g, c.b) end

-- Ce que la page affiche : raretés, ce que donne chaque rareté, armes du joueur avec leurs bonus, couleurs
local ADMIN_GRATUITS = "76561198004563033" -- le gérant (le serveur a sa propre copie, la seule qui compte)
local ADMIN_PAGE = { liste = 1, donner = 2, retirer = 3, tous = 4, hasard = 5 }

-- Derniers gros tirages, prêts à afficher : nom RP, avatar, rareté, ce qui est sorti, arme, heure (horloge du PC)
local function GainsPage()
    local l, dec = {}, tonumber(A.Gains and A.Gains.decalage) or 0
    for _, g in ipairs(A.Gains and A.Gains.l or {}) do
        local x, arme = "", ""
        if g.q == "couleur" then
            local def = A.CouleurParId[tostring(g.ty)]
            x = def and ((def.type == "traceur" and "Traçante " or "Flamme ") .. def.nom) or ""
        elseif C.Types[g.ty] then
            x = C.Types[g.ty].nom .. " " .. A.TexteValeur(g.ty, tonumber(g.v) or 0, g.c)
            arme = A.NomArme(tostring(g.c or ""))
        end
        if x ~= "" then
            l[#l + 1] = {
                n = tostring(g.n or ""), av = tostring(g.av or ""), r = math.Clamp(math.floor(tonumber(g.r) or 1), 1, #C.Raretes),
                x = x, a = arme, ch = g.q == "choix", t = (tonumber(g.t) or 0) + dec,
            }
        end
    end
    return l
end

function A.EtatPage()
    local nbRar = #C.Raretes

    local rar = {}
    for i, r in ipairs(C.Raretes) do rar[i] = { n = r.nom, c = Hex(r.couleur) } end

    local types = {}
    for _, typ in ipairs(C.OrdreTypes) do
        local p = {}
        for i = 1, nbRar do p[i] = A.TextePalier(typ, i) end
        types[typ] = { n = C.Types[typ].nom, p = p }
    end

    -- Armes possédées, puis celles qu'on n'a plus mais qui gardent des améliorations (h : échange seulement)
    local liste, possede = MesArmes(false)
    local toutes = {}
    for _, classe in ipairs(liste) do toutes[#toutes + 1] = classe end
    for _, classe in ipairs(MesArmes(true)) do
        if not possede[classe] and AmeliosStats(classe) then toutes[#toutes + 1] = classe end
    end

    local armes = {}
    for _, classe in ipairs(toutes) do
        local a = A.Moi.armes[classe] or {}
        local base = A.ChargeurOrigine(classe)
        -- k : compteur d'éliminations (absent = pas de compteur) ; b : chargeur d'origine
        local t = { c = classe, n = A.NomArme(classe), pc = {}, k = a.compteur, b = base > 0 and base or C.ChargeurReference }
        if not possede[classe] then t.h = true end
        for _, typ in ipairs(C.OrdreTypes) do
            -- un champ par type (pas de sous-table : vide, elle deviendrait un tableau en JSON)
            if a[typ] then t["a_" .. typ] = { v = a[typ], r = A.RareteDe(typ, a[typ]), t = A.TexteValeur(typ, a[typ], classe) } end
        end
        -- le chargeur dépend de celui d'origine de l'arme : ses paliers sont donnés arme par arme
        for i = 1, nbRar do t.pc[i] = A.TextePalier("chargeur", i, classe) end
        armes[#armes + 1] = t
    end

    local coul = {}
    for i, d in ipairs(C.Couleurs) do
        coul[i] = { id = d.id, t = d.type, n = d.nom, c = Hex(d.couleur), r = d.rarete, e = d.effet, o = A.Moi.couleurs[d.id] and true or false }
    end

    return {
        rar = rar, types = types, ordre = C.OrdreTypes, chMax = C.ChargeurMax or 40,
        armes = armes, main = ArmeParDefaut(liste) or "",
        coul = coul, trEq = A.Moi.equipe.traceur or "", flEq = A.Moi.equipe.flamme or "",
        annonce = C.AnnonceRareteMin or 5,
        rendu = math.floor((C.Prix.caisseCouleurs or 0) * (C.RemboursementDoublon or 0)),
        gratuits = math.max(math.floor(tonumber(A.Moi.gratuits) or 0), 0),
        -- Légendaire au choix : points du joueur, points demandés, numéro de la rareté Légendaire
        points = math.max(math.floor(tonumber(A.Moi.points) or 0), 0),
        seuil = math.max(math.floor(tonumber(C.PointsLegendaire) or 100), 1),
        leg = A.LEGENDAIRE or 5,
        gains = GainsPage(),
        -- bouton Options (dons de rerolls gratuits) : affichage seulement, le serveur revérifie chaque demande
        admin = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() == ADMIN_GRATUITS or false,
        charge = A.Moi.charge and true or false,
        armesOk = (not SBuy) or (SBuy.bWeaponsReceived and true or false),
    }
end

-- Appelle une fonction de la page avec un JSON, par morceaux (RunJavascript a une taille limite)
local function PageJS(vHTML, fn, json)
    if not IsValid(vHTML) then return end
    vHTML:QueueJavascript("window.__amelbuf = '';")
    local i, n = 1, #json
    while i <= n do
        local j = math.min(i + 3999, n)
        -- jamais de coupure au milieu d'un caractère UTF-8 (octets de suite : 10xxxxxx)
        while j < n and j > i and bit.band(string.byte(json, j + 1), 0xC0) == 0x80 do j = j - 1 end
        local part = string.gsub(string.gsub(string.sub(json, i, j), "\\", "\\\\"), "'", "\\'")
        vHTML:QueueJavascript("window.__amelbuf += '" .. part .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window." .. fn .. " && " .. fn .. "(JSON.parse(window.__amelbuf));")
end

-- Envoie l'état à la page s'il a changé (force : même s'il n'a pas changé)
function A.PagePousser(vHTML, force)
    if not IsValid(vHTML) or not vHTML.bPageReady then return end
    local json = util.TableToJSON(A.EtatPage()) or "{}"
    if not force and json == vHTML.sAmelioEtat then return end
    vHTML.sAmelioEtat = json
    PageJS(vHTML, "AmelioEtat", json)
end

local ACTIONS_PAGE = { arme = ACT.CaisseArme, couleurs = ACT.CaisseCouleurs, porter = ACT.Porter, compteur = ACT.Compteur, echange = ACT.Echange, choix = ACT.Choix }
local NOMS_PAGE = {}
for nom, action in pairs(ACTIONS_PAGE) do NOMS_PAGE[action] = nom end
local SONS_PAGE = {
    tic = "garrysmod/ui_hover.wav",
    fin = "garrysmod/content_downloaded.wav",
    rare = "buttons/bell1.wav",
}

-- Appelé par le menu F1 (gms_ashop, wasied/cl_menu.lua) quand il crée sa page
function A.BrancherPage(vHTML)
    if not IsValid(vHTML) then return end

    -- La page ouvre une fiche : état à jour, et ce qui manque est demandé au serveur
    vHTML:AddFunction("gmod", "AmelioDemande", function()
        if not IsValid(vHTML) then return end
        if not A.Moi.charge then A.Envoyer(ACT.Etat) end
        if SBuy and not SBuy.bWeaponsReceived and util.NetworkStringToID("SBuy:StoreActions") ~= 0 then
            net.Start("SBuy:StoreActions")
                net.WriteUInt(2, 8)
                net.WriteUInt(0, 12)
            net.SendToServer()
        end
        A.PagePousser(vHTML, true)
    end)

    -- quoi : "arme" (a = type, b = classe), "couleurs", "porter" (a = traceur / flamme, b = couleur ou ""),
    --        "compteur" (a = classe), "echange" (a = classe qui donne, b = classe qui reçoit),
    --        "choix" (Légendaire au choix : a = type, b = classe)
    vHTML:AddFunction("gmod", "AmelioAction", function(quoi, a, b)
        local action = ACTIONS_PAGE[quoi]
        if not action then return end
        a, b = isstring(a) and a or "", isstring(b) and b or ""

        if action == ACT.CaisseArme or action == ACT.Choix then
            if not A.TypesStats[a] or b == "" then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        elseif action == ACT.CaisseCouleurs then
            A.PageDemande = action
            A.Envoyer(action)
        elseif action == ACT.Compteur then
            if a == "" then return end
            A.PageDemande = action
            A.Envoyer(action, a)
        elseif action == ACT.Echange then
            if a == "" or b == "" or a == b then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        else
            if a ~= "traceur" and a ~= "flamme" then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        end
    end)

    -- Options du gérant : quoi = liste | donner | retirer | tous | hasard, n = nombre, sid = SteamID64 du joueur
    vHTML:AddFunction("gmod", "AmelioAdmin", function(quoi, n, sid)
        if not IsValid(LocalPlayer()) or LocalPlayer():SteamID64() ~= ADMIN_GRATUITS then return end
        local q = ADMIN_PAGE[quoi]
        if not q then return end
        -- la page envoie « j7656119… » : un texte fait que de chiffres arrive ici changé en nombre, et le SteamID64
        -- était perdu (le don à un joueur ne partait pas, 11/12/2026)
        local s = isstring(sid) and string.match(sid, "^j(7656119%d+)$") or ""
        A.EnvoyerAdmin(q, tonumber(n) or 1, s)
    end)

    vHTML:AddFunction("gmod", "AmelioSon", function(k)
        local s = SONS_PAGE[k]
        if s then surface.PlaySound(s) end
    end)

    -- Crochets au nom de la page : ils partent avec elle
    hook.Add("SunsetAmelio_Etat", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SunsetAmelio_Gains", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SBuy_WeaponsInventoryUpdated", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SunsetAmelio_Admin", vHTML, function(p, t) PageJS(p, "AmelioAdminInfo", util.TableToJSON(t) or "{}") end)
    hook.Add("SunsetAmelio_Resultat", vHTML, function(p, r)
        -- seulement la réponse à une demande de la page (le panneau Lua a les siennes)
        if not A.PageDemande or A.PageDemande ~= r.action then return end
        A.PageDemande = nil

        local t = {
            ok = r.ok and true or false, quoi = NOMS_PAGE[r.action] or "", message = r.message or "",
            rarete = r.rarete or 0, typ = r.typ or "", classe = r.classe or "", valeur = r.valeur or 0,
            couleur = r.couleur or "", rendu = r.rendu or 0, texte = "",
        }
        if r.ok and (r.action == ACT.CaisseArme or r.action == ACT.Choix) and C.Types[t.typ] then
            t.texte = A.TexteValeur(t.typ, t.valeur, t.classe)
        end
        PageJS(p, "AmelioResultat", util.TableToJSON(t) or "{}")
        return true
    end)
end

