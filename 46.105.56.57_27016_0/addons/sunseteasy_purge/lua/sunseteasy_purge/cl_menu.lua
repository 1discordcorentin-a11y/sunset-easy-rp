-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/cl_menu.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : menu de la purge (touche C.ToucheMenu, !purge ou purge_menu)

    En Lua pur avec le kit SunsetUI (opti_lib_sunsetlibrary), comme les autres menus Sunset en
    version Lua : pas de navigateur, rien de lourd a l'ouverture, meme rendu pour tout le monde.
    Onglets : Classement (rafraichi toutes les 3 s tant que le menu est ouvert), Armes (une
    principale + un pistolet, redonnes a chaque apparition), Regles, Admin (admins seulement).
]]--

local P = SunsetPurge
local CFG = P.Config

local SUI, C
local vMenu, vContenu
local sOnglet = "classement"
local tOnglets = {}
local tSel = { p = 0, s = 0 }
local cRougePurge = Color(225, 35, 35)

local function F(sPoids, fRem) return SUI.Font(sPoids, fRem) end
local function R(n) return SUI.R(n) end

local function Demander()
    net.Start(P.NET)
        net.WriteUInt(P.CL_CLASSEMENT, 4)
    net.SendToServer()
end

local function Admin(iAction, iArg)
    net.Start(P.NET)
        net.WriteUInt(P.CL_ADMIN, 4)
        net.WriteUInt(iAction, 4)
        net.WriteUInt(iArg or 0, 12)
    net.SendToServer()
end

local function Titre(vParent, sTitre, sSous)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(R(3.4))
    v:DockMargin(0, 0, 0, R(0.8))
    local sHaut = SUI.Upper(sTitre)
    function v:Paint(w, h)
        draw.SimpleText(sHaut, F("Bold", 1.3), 0, 0, C.Txt)
        local s = isfunction(sSous) and sSous() or sSous
        if s and s ~= "" then draw.SimpleText(s, F("SemiBold", 0.8), 0, R(2), C.Muted) end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Classement
-- ---------------------------------------------------------------------------
local tColonnes = {
    { titre = "#", w = 3, champ = "rang" },
    { titre = "Joueur", champ = "nom" },
    { titre = "Points", w = 6, champ = "pts" },
    { titre = "Kills", w = 5, champ = "k" },
    { titre = "Morts", w = 5, champ = "m" },
    { titre = "Zombies", w = 6, champ = "z" },
    { titre = "Serie max", w = 6.5, champ = "record" },
}
local tMedailles = { Color(255, 194, 75), Color(201, 212, 239), Color(226, 154, 99) }

local tColCache, iColW = nil, -1
local function Colonnes(w)
    if w == iColW then return tColCache end
    local iFixe = 0
    for _, c in ipairs(tColonnes) do if c.w then iFixe = iFixe + R(c.w) end end
    local tX, x = {}, 0
    for i, c in ipairs(tColonnes) do
        local cw = c.w and R(c.w) or math.max(R(8), w - iFixe)
        tX[i] = { x0 = x, x1 = x + cw }
        x = x + cw
    end
    tColCache, iColW = tX, w
    return tX
end

local vLignes
local function RemplirClassement()
    if not IsValid(vLignes) then return end
    vLignes:Clear()
    local tC = P.ClassementComplet or {}
    local sMoi = LocalPlayer():SteamID64()
    if #tC == 0 then
        local v = vLignes:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(R(6))
        function v:Paint(w, h)
            draw.SimpleText(P:Phase() == P.PHASE_RIEN and "Aucune purge en cours." or "Personne n'a encore marque de points.",
                F("SemiBold", 0.85), w / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    for i, t in ipairs(tC) do
        local v = vLignes:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(R(2.3))
        v:DockMargin(0, 0, 0, R(0.25))
        local tTxt = { tostring(i), t.nom, P:FormatNombre(t.pts), tostring(t.k), tostring(t.m), tostring(t.z), tostring(t.record) }
        local bMoi = t.sid == sMoi
        function v:Paint(w, h)
            draw.RoundedBox(R(0.6), 0, 0, w, h, bMoi and SUI.Alpha(C.Acc2, 40) or (i <= 3 and C.Card2O or C.RowO))
            local tX = Colonnes(w)
            for j, c in ipairs(tColonnes) do
                local col = tX[j]
                local cTxt = (j == 1 and tMedailles[i]) or (j == 3 and C.Acc1) or C.Txt
                local sF = (j <= 3) and F("Bold", 0.85) or F("SemiBold", 0.85)
                local s = j == 2 and SUI.Ellipsis(tTxt[j], sF, col.x1 - col.x0 - R(1.2)) or tTxt[j]
                if j == 2 then
                    draw.SimpleText(s, sF, col.x0 + R(0.6), h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(s, sF, (col.x0 + col.x1) / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end

function P:OnClassement()
    if sOnglet == "classement" then RemplirClassement() end
end

local function PageClassement(vP)
    Titre(vP, "Classement de la purge", function()
        if (P.MonRang or 0) > 0 then return ("Ton rang : #%d sur %d  -  kill %d pts, zombie %d pts, boss %d pts a partager"):format(
            P.MonRang, P.NbClasses, CFG.Points.Kill, CFG.Points.Zombie, CFG.Points.Boss) end
        return ("Kill %d pts, zombie %d pts, boss %d pts a partager, ravitaillement %d pts"):format(
            CFG.Points.Kill, CFG.Points.Zombie, CFG.Points.Boss, CFG.Points.Ravitaillement)
    end)
    local vTete = vP:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(R(1.9))
    vTete:DockMargin(0, 0, R(1), R(0.3))
    function vTete:Paint(w, h)
        local tX = Colonnes(w)
        for j, c in ipairs(tColonnes) do
            local col = tX[j]
            c.sHaut = c.sHaut or SUI.Upper(c.titre)
            local s = c.sHaut
            if j == 2 then
                draw.SimpleText(s, F("Bold", 0.68), col.x0 + R(0.6), h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(s, F("Bold", 0.68), (col.x0 + col.x1) / 2, h / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    local vScroll = vP:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vLignes = vScroll
    RemplirClassement()
end

-- ---------------------------------------------------------------------------
-- Armes
-- ---------------------------------------------------------------------------
local function Section(vParent, sTitre)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(R(1.8))
    v:DockMargin(0, R(0.6), 0, R(0.4))
    function v:Paint(w, h) draw.SimpleText(SUI.Upper(sTitre), F("Bold", 0.72), 0, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
end

local function Cartes(vParent, sListe, sCle)
    local tArmes = P:ArmesDisponibles(sListe)
    table.insert(tArmes, 1, { index = 0, nom = "Aucune" })
    local vGrille = vParent:Add("DIconLayout")
    vGrille:Dock(TOP)
    vGrille:SetSpaceX(R(0.6))
    vGrille:SetSpaceY(R(0.6))
    for _, a in ipairs(tArmes) do
        local b = vGrille:Add("DButton")
        b:SetText("")
        b:SetSize(R(10), R(3.2))
        b.fH = 0
        function b:Paint(w, h)
            local bOn = tSel[sCle] == a.index
            self.fH = SUI.Approach(self.fH, self:IsHovered() and 1 or 0, 14)
            if bOn then
                SUI.Accent(R(0.7), 0, 0, w, h)
            else
                SUI.BoxStroke(R(0.7), 0, 0, w, h, self.fH > 0.5 and C.HoverO or C.CardO, C.StrokeO)
            end
            draw.SimpleText(a.nom, F("Bold", 0.85), w / 2, h / 2, bOn and C.White or (a.index == 0 and C.Muted or C.Txt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        function b:DoClick()
            SUI.Sound("click")
            tSel[sCle] = a.index
        end
    end
    vGrille:InvalidateLayout(true)
    vGrille:SizeToChildren(false, true)
end

local function PageArmes(vP)
    Titre(vP, "Tes armes", "Tu les recois a chaque apparition, avec tes armes perma du F1 et des munitions. Elles ne tombent pas a ta mort.")
    local t = P.MonChoix or {}
    tSel.p, tSel.s = t.p or 0, t.s or 0
    Section(vP, "Arme principale")
    Cartes(vP, "Principales", "p")
    Section(vP, "Pistolet")
    Cartes(vP, "Secondaires", "s")
    local vBas = vP:Add("DPanel")
    vBas:Dock(BOTTOM)
    vBas:SetTall(R(2.6))
    vBas.Paint = nil
    local b = vBas:Add("SUI.Button")
    b:Dock(RIGHT)
    b:SetWide(R(12))
    b:SetLabel(SUI.Upper("Valider"))
    function b:DoClick()
        net.Start(P.NET)
            net.WriteUInt(P.CL_ARMES, 4)
            net.WriteUInt(tSel.p, 6)
            net.WriteUInt(tSel.s, 6)
        net.SendToServer()
    end
end

function P:OnChoix()
    if sOnglet == "armes" then
        local t = P.MonChoix or {}
        tSel.p, tSel.s = t.p or 0, t.s or 0
    end
end

-- ---------------------------------------------------------------------------
-- Regles
-- ---------------------------------------------------------------------------
-- Une ligne par regle : un DLabel du moteur coupe son texte vers 1000 caracteres, d'ou un
-- label par ligne
local function LignesRegles()
    local B = CFG.BonusKill
    local tBonus = {}
    if B.vie then tBonus[#tBonus + 1] = "te rend ta vie" end
    if (tonumber(B.armure) or 0) > 0 then tBonus[#tBonus + 1] = "remonte ton armure a " .. B.armure end
    local tL = {
        "Pendant la purge, tous les crimes sont permis dans toute la ville.",
        "",
        "-  Tout le monde est Citoyen : plus de metiers, plus de medecin. Tu reapparais au bout de " .. CFG.RespawnSecondes .. " s sur un point du centre-ville, protege " .. CFG.ProtectionSecondes .. " s (tirer annule la protection).",
        "-  Tes armes perma du F1 et les armes choisies dans l'onglet Armes te sont redonnees a chaque apparition, avec des munitions" .. ((tonumber(CFG.ArmureDepart) or 0) > 0 and (" et au moins " .. CFG.ArmureDepart .. " d'armure") or "") .. ".",
        "-  Les achats F4, les props et les safezones sont coupes. La Zone GF est fermee.",
        "-  Chaque kill rapporte " .. CFG.Points.Kill .. " points" .. (#tBonus > 0 and (" et " .. table.concat(tBonus, " et ")) or "") .. ".",
        "-  A " .. CFG.Series.PrimeDes .. " kills d'affilee, ta tete est mise a prix : celui qui te tue gagne la prime.",
        "-  Des zombies rodent dans les rues (" .. CFG.Points.Zombie .. " points chacun). Toutes les " .. CFG.Vagues.TouteLesMinutes .. " minutes, une vague arrive, suivie du boss " .. CFG.Boss.Nom .. " : ses " .. CFG.Points.Boss .. " points sont partages entre ceux qui le blessent. A moitie mort, il appelle des zombies ; a la fin, il enrage.",
    }
    if CFG.Cible.Active then
        tL[#tL + 1] = "-  Toutes les " .. CFG.Cible.TouteLesMinutes .. " minutes, le n°1 devient LA CIBLE : tout le monde voit sa position. Celui qui l'abat gagne " .. CFG.Cible.PointsChasseur .. " points ; s'il tient " .. P:FormatTemps(CFG.Cible.DureeSecondes) .. ", c'est lui qui en gagne " .. CFG.Cible.PointsSurvie .. "."
    end
    if CFG.LuneDeSang.Active then
        tL[#tL + 1] = "-  Une fois dans la soiree, sans prevenir, la LUNE DE SANG se leve : " .. CFG.LuneDeSang.DureeMinutes .. " minutes de zombies en masse, et tous les points comptent x" .. CFG.LuneDeSang.Multiplicateur .. "."
    end
    tL[#tL + 1] = "-  Toutes les " .. CFG.Ravitaillement.TouteLesMinutes .. " minutes, un ravitaillement tombe en ville : le premier qui l'ouvre (E) le garde."
    tL[#tL + 1] = "-  Des garages sont ouverts en ville : appuie sur E sur une borne pour sortir tes vehicules."
    if CFG.MortSubiteMinutes > 0 then
        tL[#tL + 1] = "-  Les " .. CFG.MortSubiteMinutes .. " dernieres minutes : MORT SUBITE, tous les points sont doubles."
    end
    local tR = {}
    for i, v in ipairs(CFG.Recompenses) do tR[i] = "#" .. i .. " " .. P:FormatNombre(v) .. " $" end
    tL[#tL + 1] = ""
    tL[#tL + 1] = "A la fin, les " .. #CFG.Recompenses .. " premiers gagnent de l'argent : " .. table.concat(tR, ", ") .. "."
    tL[#tL + 1] = "Chacun retrouve ensuite son metier."
    return tL
end

local function PageRegles(vP)
    Titre(vP, "Regles de la purge", "")
    local vScroll = vP:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    for _, sLigne in ipairs(LignesRegles()) do
        local l = vScroll:Add("DLabel")
        l:Dock(TOP)
        l:DockMargin(0, 0, 0, R(0.35))
        l:SetFont(F("SemiBold", 0.9))
        l:SetTextColor(C.Txt)
        l:SetWrap(true)
        l:SetAutoStretchVertical(true)
        l:SetText(sLigne == "" and " " or sLigne)
    end
end

-- ---------------------------------------------------------------------------
-- Admin
-- ---------------------------------------------------------------------------
local function PageAdmin(vP)
    Titre(vP, "Admin", function()
        local iPhase = P:Phase()
        if iPhase == P.PHASE_ANNONCE then return "Annonce en cours : debut dans " .. P:FormatTemps(GetGlobalFloat("SPurge:Debut") - CurTime()) end
        if iPhase == P.PHASE_PURGE then return "Purge en cours : fin dans " .. P:FormatTemps(GetGlobalFloat("SPurge:Fin") - CurTime()) end
        return "Aucune purge en cours. Lancer = " .. CFG.AnnonceSecondes / 60 .. " min d'annonce, puis la purge."
    end)
    local tBoutons = {
        { "Lancer 3 h", function() Admin(P.ADM_LANCER, 180) end, "accent" },
        { "Lancer 2 h", function() Admin(P.ADM_LANCER, 120) end, "ghost" },
        { "Lancer 1 h", function() Admin(P.ADM_LANCER, 60) end, "ghost" },
        { "Prolonger 30 min", function() Admin(P.ADM_PROLONGER, 30) end, "ghost" },
        { "Lancer une vague", function() Admin(P.ADM_VAGUE) end, "ghost" },
        { "Lacher un ravitaillement", function() Admin(P.ADM_RAVITO) end, "ghost" },
        { "Zombies on / off", function() Admin(P.ADM_ZOMBIES) end, "ghost" },
        { "Voir les points (30 s)", function() Admin(P.ADM_POINTS) end, "ghost" },
        { "Lune de sang", function() Admin(P.ADM_LUNE) end, "ghost" },
        { "Designer la Cible", function() Admin(P.ADM_CIBLE) end, "ghost" },
        { "Terminer la purge", function()
            Derma_Query("Terminer la purge maintenant ? Les recompenses seront donnees.", "Purge",
                "Terminer", function() Admin(P.ADM_ARRETER) end, "Annuler")
        end, "danger" },
    }
    local vGrille = vP:Add("DIconLayout")
    vGrille:Dock(TOP)
    vGrille:SetSpaceX(R(0.6))
    vGrille:SetSpaceY(R(0.6))
    for _, t in ipairs(tBoutons) do
        local b = vGrille:Add("SUI.Button")
        b:SetSize(R(14), R(2.6))
        b:SetLabel(t[1])
        b:SetStyle(t[3])
        b.DoClick = t[2]
    end
    local vAide = vP:Add("DLabel")
    vAide:Dock(TOP)
    vAide:DockMargin(0, R(1.2), 0, 0)
    vAide:SetFont(F("SemiBold", 0.78))
    vAide:SetTextColor(C.Muted)
    vAide:SetWrap(true)
    vAide:SetAutoStretchVertical(true)
    vAide:SetText("Console : purge_start [minutes] [annonce en s], purge_stop, purge_annuler (sans recompenses), purge_prolonger [minutes].\n"
        .. "Points d'apparition : purge_point_ajouter / purge_point_retirer (en plus des points automatiques du centre-ville).\n"
        .. "Garages : purge_garage_ajouter (borne a tes pieds, les vehicules sortent la ou tu vises) / purge_garage_retirer.")
end

-- ---------------------------------------------------------------------------
-- Fenetre
-- ---------------------------------------------------------------------------
local tPages = { classement = PageClassement, armes = PageArmes, regles = PageRegles, admin = PageAdmin }

local function Afficher(sId)
    sOnglet = sId
    for id, b in pairs(tOnglets) do b:SetActive(id == sId) end
    if not IsValid(vContenu) then return end
    vContenu:Clear()
    vLignes = nil
    tPages[sId](vContenu)
end

-- sOngletVoulu (facultatif) : onglet a afficher, ex. "armes" au lancement de la purge
function P:OuvrirMenu(sOngletVoulu)
    if IsValid(vMenu) then
        if sOngletVoulu and tPages[sOngletVoulu] then Afficher(sOngletVoulu) return end
        vMenu:Close()
        return
    end
    if sOngletVoulu and tPages[sOngletVoulu] then sOnglet = sOngletVoulu end
    SUI = SunsetUI
    if not (SUI and SUI.CreateMenu) then
        chat.AddText(cRougePurge, "[PURGE] ", color_white, "Menu indisponible (kit SunsetUI absent).")
        return
    end
    C = SUI.Col
    Demander()

    local vWin
    vMenu, vWin = SUI.CreateMenu({ w = 72, h = 46, iToggleKey = CFG.ToucheMenu, bNotice = false })
    local fProchaineDemande = CurTime() + 3
    function vMenu:OnThink()
        if CurTime() > fProchaineDemande then
            fProchaineDemande = CurTime() + 3
            if sOnglet == "classement" then Demander() end
        end
    end

    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(R(15))
    vSide:DockPadding(R(1.2), R(1.2), R(1.2), R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(R(1.2), 0, 0, w, h, C.Side, true, false, true, false)
    end

    local vMarque = vSide:Add("DPanel")
    vMarque:Dock(TOP)
    vMarque:SetTall(R(4.4))
    vMarque:DockMargin(0, 0, 0, R(0.8))
    function vMarque:Paint(w, h)
        draw.SimpleText("LA PURGE", F("Bold", 1.5), R(0.4), R(0.3), cRougePurge)
        draw.SimpleText("Halloween " .. os.date("%Y"), F("SemiBold", 0.78), R(0.4), R(2.5), C.Muted)
    end

    tOnglets = {}
    local tListe = {
        { "classement", "Classement", "trophy" },
        { "armes", "Armes", "target" },
        { "regles", "Regles", "map" },
    }
    if P:EstAdmin(LocalPlayer()) then tListe[#tListe + 1] = { "admin", "Admin", "activity" } end
    for _, t in ipairs(tListe) do
        local b = vSide:Add("SUI.SideTab")
        b:Dock(TOP)
        b:SetTall(R(2.6))
        b:DockMargin(0, 0, 0, R(0.35))
        b:SetLabel(t[2])
        b:SetIcon(t[3])
        b.DoClick = function() Afficher(t[1]) end
        tOnglets[t[1]] = b
    end

    local vFermer = vSide:Add("SUI.Button")
    vFermer:Dock(BOTTOM)
    vFermer:SetTall(R(2.4))
    vFermer:SetLabel("Fermer")
    vFermer:SetStyle("close")
    vFermer.DoClick = function() vMenu:Close() end

    vContenu = vWin:Add("DPanel")
    vContenu:Dock(FILL)
    vContenu:DockPadding(R(1.6), R(1.4), R(1.6), R(1.4))
    vContenu.Paint = nil

    if not tPages[sOnglet] or (sOnglet == "admin" and not tOnglets.admin) then sOnglet = "classement" end
    Afficher(sOnglet)
end

concommand.Add("purge_menu", function() P:OuvrirMenu() end)

-- Touche du menu (hors chat / console / autre menu au clavier)
hook.Add("PlayerButtonDown", "SunsetPurge:Touche", function(ply, iBouton)
    if iBouton ~= CFG.ToucheMenu or not IsFirstTimePredicted() then return end
    -- hors purge, la touche reste au menu principal du serveur (opti_sunset_f5menu) ; !purge marche toujours
    if P:Phase() == P.PHASE_RIEN then return end
    if ply ~= LocalPlayer() or gui.IsGameUIVisible() or vgui.GetKeyboardFocus() then return end
    if IsValid(vMenu) then return end -- la fenetre se ferme elle-meme avec la meme touche
    P:OuvrirMenu()
end)

