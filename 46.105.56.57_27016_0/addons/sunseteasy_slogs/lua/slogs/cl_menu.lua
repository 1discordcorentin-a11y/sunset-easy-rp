-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/cl_menu.lua
--[[
    Sunset Logs - le panel en jeu (client) : réseau commun + version Lua (clients 32 bits)

    Ouverture : !logs dans le chat, « sunset_logs » dans la console, ou clic droit sur un joueur dans
    le menu C (« Voir ses logs ») - staff seulement, vérifié par le serveur. Échap ferme.
    En 64 bits, c'est le panneau DHTML (cl_menu_html.lua) qui s'ouvre ; ici, la version Lua.
    Le panel ouvert est toujours en direct : les nouveaux logs arrivent en haut tout seuls.

    - À gauche : les modules (clic = un module, Ctrl + clic = plusieurs), avec le nombre de logs des 24 h.
    - En haut : la recherche. Un SteamID (n'importe quel format) filtre sur ce joueur : tous les logs
      qui le concernent. Un nom de joueur connecté propose le joueur. Sinon : recherche du texte.
    - Clic sur un nom dans un log : logs de ce joueur. Clic droit : copier le SteamID, profil...
    - « Revoir » sur un combat, un dégât ou une mort : la scène 3D rejouable (cl_combat.lua).
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
local C = U.C

S.Menu = S.Menu or {}
local M = S.Menu
M.f = M.f or { mods = {}, s1 = nil, n1 = nil, s2 = nil, n2 = nil, txt = "", depuis = 0, jusqua = 0, sPeriode = nil }
M.lignes = M.lignes or {}
M.compte = M.compte or {}
M.iDemande = M.iDemande or 0

local tPeriodes = {
    { "15 min", 900 }, { "1 h", 3600 }, { "3 h", 3 * 3600 }, { "6 h", 6 * 3600 }, { "12 h", 12 * 3600 }, { "24 h", 0 },
}

-- ==========================================================================
-- Petits composants
-- ==========================================================================
local function Bouton(parent, sTexte, fn, sStyle, sIcone)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.sTexte, b.sStyle = sTexte, sStyle or "contour"
    b.DoClick = function(s) U.Son() if fn then fn(s) end end
    b.Paint = function(s, w, h)
        local r = U.R(0.35)
        local bSurvol = s:IsHovered()
        if s.sStyle == "plein" or s.bActif then
            U.Boite(r, 0, 0, w, h, bSurvol and C.Acc2 or C.Acc1)
            U.Texte(s.sTexte, U.F("Bold", 0.62), w / 2, h / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif s.sStyle == "discret" then
            if bSurvol then U.Boite(r, 0, 0, w, h, C.Survol) end
            U.Texte(s.sTexte, U.F("SemiBold", 0.62), w / 2, h / 2, bSurvol and C.Txt or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            U.Cadre(r, 0, 0, w, h, bSurvol and C.Survol or C.Carte, bSurvol and C.Trait2 or C.Trait)
            U.Texte(s.sTexte, U.F("SemiBold", 0.62), w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    b.Largeur = function(s)
        local w = U.Taille(s.sTexte, U.F("Bold", 0.62))
        return w + U.R(1.4)
    end
    return b
end
S.UI.Bouton = Bouton

local function Entree(parent, sIndice)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(U.F("Medium", 0.66))
    e:SetPaintBackground(false)
    e:SetTextColor(C.Txt)
    e:SetCursorColor(C.Acc1)
    e:SetHighlightColor(U.A(C.Acc1, 90))
    e:SetUpdateOnType(true)
    e.sIndice = sIndice
    e.Paint = function(s, w, h)
        local r = U.R(0.35)
        U.Cadre(r, 0, 0, w, h, C.Fond1, s:HasFocus() and U.A(C.Acc1, 160) or C.Trait)
        local x = s.iDecal or U.R(0.6)
        if s:GetText() == "" and not s:HasFocus() then
            U.Texte(s.sIndice or "", U.F("Medium", 0.66), x, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        s:DrawTextEntryText(C.Txt, U.A(C.Acc1, 90), C.Acc1)
    end
    e:SetTextInset(U.R(0.6), 0)
    return e
end
S.UI.Entree = Entree

-- Puce d'un filtre actif (avec croix)
local function Puce(parent, sTexte, cCoul, fnRetirer)
    local p = vgui.Create("DButton", parent)
    p:SetText("")
    p.sTexte = sTexte
    p:SetTall(U.R(1.35))
    local f = U.F("SemiBold", 0.58)
    p:SetWide(U.Taille(sTexte, f) + U.R(2.1))
    p.DoClick = function() U.Son() fnRetirer() end
    p.Paint = function(s, w, h)
        U.Boite(h / 2, 0, 0, w, h, U.A(cCoul, s:IsHovered() and 70 or 40))
        U.Texte(s.sTexte, f, U.R(0.6), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        U.Texte("✕", U.F("Bold", 0.56), w - U.R(0.55), h / 2, s:IsHovered() and C.Rouge or C.Gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return p
end

-- Barre de défilement fine
local function Defilement(sp)
    local vb = sp:GetVBar()
    vb:SetWide(U.R(0.35))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = function(s, w, h) U.Boite(w / 2, 0, 0, w, h, s:IsHovered() and C.Trait2 or C.Trait) end
end
S.UI.Defilement = Defilement

-- ==========================================================================
-- Réseau
-- ==========================================================================
local function EcrireFiltres(f, iAvant)
    local tMods = {}
    for m in pairs(f.mods) do tMods[#tMods + 1] = m end
    net.WriteUInt(#tMods, 6)
    for _, m in ipairs(tMods) do net.WriteUInt(m, 8) end
    net.WriteString(f.s1 or "")
    net.WriteString(f.s2 or "")
    net.WriteString(f.txt or "")
    net.WriteUInt(f.depuis or 0, 32)
    net.WriteUInt(f.jusqua or 0, 32)
    net.WriteUInt(iAvant or 0, 32)
    net.WriteUInt(f.ref or 0, 32)
end

local tModeDemande = {}
function M.Demander(bSuite)
    if bSuite and (not M.bSuite or M.bCharge) then return end
    -- un changement de filtre ou de module quitte la scène d'un combat
    if not bSuite and M.FermerCombat then M.FermerCombat() end
    M.iDemande = (M.iDemande + 1) % 65535
    tModeDemande[M.iDemande] = bSuite and true or false
    net.Start("SLogs.Demande")
    net.WriteUInt(M.iDemande, 16)
    EcrireFiltres(M.f, bSuite and M.iDernierId or 0)
    net.SendToServer()
    M.bCharge = true
    if not bSuite then M.Direct() end
end

-- Le panel ouvert suit toujours les nouveaux logs (filtrés par le serveur)
function M.Ouvert() return IsValid(M.pnl) end
function M.Direct()
    local b = M.Ouvert()
    net.Start("SLogs.Direct")
    net.WriteBool(b)
    if b then EcrireFiltres(M.f, 0) end
    net.SendToServer()
end

net.Receive("SLogs.Liste", function()
    local id = net.ReadUInt(16)
    local bSuite = net.ReadBool()
    local iMs = net.ReadUInt(16)
    local n = net.ReadUInt(8)
    local tRows = {}
    for i = 1, n do
        tRows[i] = { id = net.ReadUInt(32), t = net.ReadUInt(32), m = net.ReadUInt(8), ref = net.ReadUInt(32), txt = net.ReadString() }
    end
    if id ~= M.iDemande then return end -- réponse d'une recherche dépassée
    M.bCharge = false
    M.bSuite = bSuite
    M.iMs = iMs
    if not tModeDemande[id] then M.lignes = {} end
    tModeDemande[id] = nil
    for _, r in ipairs(tRows) do M.lignes[#M.lignes + 1] = r end
    if #tRows > 0 then M.iDernierId = tRows[#tRows].id end
    if M.Remplir then M.Remplir(not (#M.lignes > #tRows)) end
end)

net.Receive("SLogs.Nouveaux", function()
    local tCompte = {}
    for _ = 1, net.ReadUInt(8) do
        local m = net.ReadUInt(8)
        tCompte[m] = net.ReadUInt(16)
    end
    -- le serveur les envoie du plus ancien au plus récent : on les met le plus récent en premier
    local n = net.ReadUInt(8)
    local tNew = {}
    for i = n, 1, -1 do
        tNew[i] = { id = 0, t = net.ReadUInt(32), m = net.ReadUInt(8), ref = net.ReadUInt(32), txt = net.ReadString(), fNouveau = CurTime() }
    end
    if not M.Ouvert() then return end
    for m, c in pairs(tCompte) do M.compte[m] = (M.compte[m] or 0) + c end
    for i = 1, #tNew do table.insert(M.lignes, i, tNew[i]) end
    if M.AjouterEnHaut then M.AjouterEnHaut(tNew, tCompte) end
end)

net.Receive("SLogs.Erreur", function()
    local s = net.ReadString()
    -- en attendant la scène d'un combat : l'erreur s'affiche dans la scène
    if S.Scene and S.Scene.EnAttente and S.Scene.EnAttente() then S.Scene.Erreur(s) return end
    M.bCharge = false
    if M.ErreurUI then M.ErreurUI(s) else notification.AddLegacy("Logs : " .. s, NOTIFY_ERROR, 4) end
end)

net.Receive("SLogs.Ouvrir", function()
    M.bPret = net.ReadBool()
    M.iSrv = net.ReadUInt(2)
    M.compte = {}
    for _ = 1, net.ReadUInt(8) do
        local m = net.ReadUInt(8)
        M.compte[m] = net.ReadUInt(32)
    end
    M.Ouvrir()
end)

concommand.Add("sunset_logs", function()
    net.Start("SLogs.Ouvrir")
    net.SendToServer()
end)

-- Ouvre le panel directement sur tous les logs d'un joueur (menu C, menu d'un joueur)
function M.TousLogs(sid, sNom)
    if not sid or sid == "" or sid == "0" then return end
    M.f = { mods = {}, s1 = sid, n1 = sNom, s2 = nil, n2 = nil, txt = "", depuis = 0, jusqua = 0 }
    if M.Ouvert() then
        if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
        if M.MajPuces then M.MajPuces() end
        M.Demander()
        if M.FiltresUI then M.FiltresUI() end
    else
        net.Start("SLogs.Ouvrir")
        net.SendToServer()
    end
end

-- Menu C (clic droit sur un joueur) : « Voir ses logs », pour le staff
if properties and properties.Add then
    properties.Add("slogs_joueur", {
        MenuLabel = "Voir ses logs",
        Order = 2100,
        MenuIcon = "icon16/report_magnify.png",
        Filter = function(self, ent, ply)
            return IsValid(ent) and ent:IsPlayer() and not ent:IsBot() and S.Acces(ply)
        end,
        Action = function(self, ent)
            if not IsValid(ent) then return end
            M.TousLogs(ent:SteamID64(), ent:Nick())
        end,
    })
end

-- ==========================================================================
-- La fenêtre
-- ==========================================================================
function M.Fermer()
    if IsValid(M.pnl) then
        if M.pnl.Fermer then M.pnl:Fermer()
        elseif M.pnl.Close then M.pnl:Close()
        else M.pnl:Remove() end
    end
end

-- HTML en 64 bits (cl_menu_html.lua), Lua sinon (le Chromium fait planter les clients 32 bits)
function M.Ouvrir()
    local SUI = SunsetUI
    local bLua = (SUI and SUI.UseLua) and SUI.UseLua() or not (jit and jit.arch == "x64")
    if not bLua and M.OuvrirHTML then return M.OuvrirHTML() end
    M.OuvrirLua()
end

-- Version Lua : quitter la scène d'un combat (retour à la liste)
local function FermerCombatLua()
    if S.Scene and IsValid(S.Scene.page) then S.Scene.Retour() end
end

local function Quand()
    local f = M.f
    if f.sPeriode then return f.sPeriode end
    for _, p in ipairs(tPeriodes) do if p[2] == f.depuis and f.jusqua == 0 then return p[1] end end
    return "24 h"
end

function M.OuvrirLua()
    if IsValid(M.pnl) then M.pnl:Remove() end
    M.FermerCombat = FermerCombatLua
    M.ErreurUI, M.FiltresUI, M.vHTML = nil, nil, nil
    local SUI = SunsetUI
    local vMenu, vWin
    if SUI and SUI.CreateMenu then
        vMenu, vWin = SUI.CreateMenu({ w = 78, h = 47, bNotice = false, bCloseOnDim = false })
    else
        vMenu = vgui.Create("EditablePanel")
        vMenu:SetSize(ScrW(), ScrH())
        vMenu:MakePopup()
        vMenu.Paint = function(s, w, h) surface.SetDrawColor(5, 7, 16, 215) surface.DrawRect(0, 0, w, h) end
        vMenu.Close = function(s) if s.OnClose then s:OnClose() end s:Remove() end
        vMenu.OnKeyCodePressed = function(s, k) if k == KEY_ESCAPE then s:Close() end end
        vWin = vMenu:Add("EditablePanel")
        vWin:SetSize(math.min(U.R(78), ScrW() - 20), math.min(U.R(47), ScrH() - 20))
        vWin:Center()
    end
    M.pnl, M.win = vMenu, vWin
    vMenu.OnClose = function()
        M.pnl = nil
        M.Direct()
        if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    end
    local r = U.R(0.9)
    vWin.Paint = function(s, w, h)
        U.Fenetre(r, 0, 0, w, h)
        surface.SetDrawColor(C.Trait)
        surface.DrawRect(0, U.R(2.9), w, 1)
    end

    local W, H = vWin:GetWide(), vWin:GetTall()
    local iHaut = U.R(2.9)
    local iCote = U.R(12.5)
    local pad = U.R(0.8)

    -- ---------------- en-tête ----------------
    local haut = vWin:Add("Panel")
    haut:SetPos(0, 0)
    haut:SetSize(W, iHaut)
    haut.Paint = function(s, w, h)
        U.Accent(pad, h / 2 - U.R(0.55), U.R(0.22), U.R(1.1))
        U.Texte("Logs du serveur", U.F("Bold", 0.92), pad + U.R(0.6), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local wT = U.Taille("Logs du serveur", U.F("Bold", 0.92))
        local nTotal = 0
        for _, n in pairs(M.compte) do nTotal = nTotal + n end
        local sSous = (M.iSrv == 1 and "DEV" or "Prod") .. "  ·  24 dernières heures  ·  " .. string.Comma(nTotal) .. " logs"
        if not M.bPret then sSous = sSous .. "  ·  base pas encore prête" end
        U.Texte(sSous, U.F("Medium", 0.6), pad + U.R(0.6) + wT + U.R(0.8), h / 2, C.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bFermer = Bouton(haut, "✕", function() M.Fermer() end, "discret")
    bFermer:SetSize(U.R(1.7), U.R(1.7))
    bFermer:SetPos(W - pad - U.R(1.7), (iHaut - U.R(1.7)) / 2)

    -- toujours en direct : simple témoin
    local bDirect = haut:Add("Panel")
    bDirect:SetSize(U.R(6.2), U.R(1.6))
    bDirect:SetPos(W - pad - U.R(1.7) - U.R(0.5) - U.R(6.2), (iHaut - U.R(1.6)) / 2)
    bDirect:SetTooltip("Les nouveaux logs arrivent en haut tout seuls")
    bDirect.Paint = function(s, w, h)
        local rr = U.R(0.35)
        U.Cadre(rr, 0, 0, w, h, U.A(C.Vert, 30), U.A(C.Vert, 120))
        local a = 150 + math.sin(CurTime() * 5) * 100
        U.Rond(U.R(0.75), h / 2, U.R(0.22), U.A(C.Vert, a))
        U.Texte("En direct", U.F("SemiBold", 0.6), U.R(1.25), h / 2, C.Vert, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bAvancee = Bouton(haut, "Recherche avancée", function() M.Avancee() end, "contour")
    bAvancee:SetSize(bAvancee:Largeur() + U.R(0.4), U.R(1.6))
    bAvancee:SetPos(W - pad - U.R(1.7) - U.R(0.5) - U.R(6.2) - U.R(0.5) - bAvancee:GetWide(), (iHaut - U.R(1.6)) / 2)

    -- ---------------- modules (à gauche) ----------------
    local cote = vWin:Add("DScrollPanel")
    cote:SetPos(0, iHaut + 1)
    cote:SetSize(iCote, H - iHaut - 1)
    Defilement(cote)
    cote.Paint = function(s, w, h)
        surface.SetDrawColor(C.Trait)
        surface.DrawRect(w - 1, 0, 1, h)
    end
    M.cote = cote

    local function Item(sNom, cCoul, fnActif, fnClic, fnCompte)
        local it = cote:Add("DButton")
        it:SetText("")
        it:Dock(TOP)
        it:DockMargin(U.R(0.4), 0, U.R(0.4), U.R(0.08))
        it:SetTall(U.R(1.55))
        it.DoClick = function() U.Son() fnClic() end
        it.Paint = function(s, w, h)
            local bActif = fnActif()
            if bActif then
                U.Boite(U.R(0.3), 0, 0, w, h, U.A(cCoul or C.Acc1, 38))
                U.Boite(0, 0, U.R(0.25), U.R(0.14), h - U.R(0.5), cCoul or C.Acc1)
            elseif s:IsHovered() then
                U.Boite(U.R(0.3), 0, 0, w, h, C.Survol)
            end
            local x = U.R(0.6)
            if cCoul then
                U.Rond(x + U.R(0.2), h / 2, U.R(0.2), cCoul)
                x = x + U.R(0.75)
            end
            U.Texte(sNom, U.F(bActif and "Bold" or "SemiBold", 0.62), x, h / 2, bActif and C.Txt or C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local n = fnCompte and fnCompte()
            if n then
                U.Texte(string.Comma(n), U.F("Medium", 0.56), w - U.R(0.55), h / 2, C.Gris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        return it
    end
    local function Titre(sNom)
        local t = cote:Add("Panel")
        t:Dock(TOP)
        t:DockMargin(U.R(0.4), U.R(0.55), U.R(0.4), U.R(0.1))
        t:SetTall(U.R(1))
        t.Paint = function(s, w, h)
            U.Texte(string.upper(sNom), U.F("Bold", 0.5), U.R(0.6), h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local pEspace = cote:Add("Panel")
    pEspace:Dock(TOP)
    pEspace:SetTall(U.R(0.5))
    pEspace.Paint = nil
    Item("Tous les logs", nil, function() return next(M.f.mods) == nil end, function()
        M.f.mods = {}
        M.Demander()
    end, function()
        local n = 0
        for _, v in pairs(M.compte) do n = n + v end
        return n
    end)
    -- catégories réservées aux superadmins : cachées aux autres (le serveur ne leur envoie rien de toute façon)
    local tMesMods = S.ModulesDe(LocalPlayer())
    for _, sGroupe in ipairs(S.GroupesDe(LocalPlayer())) do
        Titre(sGroupe)
        for _, mod in ipairs(tMesMods) do
            if mod.groupe == sGroupe then
                Item(mod.nom, mod.couleur, function() return M.f.mods[mod.id] == true end, function()
                    if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                        M.f.mods[mod.id] = (not M.f.mods[mod.id]) or nil
                    else
                        local bSeul = M.f.mods[mod.id] and table.Count(M.f.mods) == 1
                        M.f.mods = {}
                        if not bSeul then M.f.mods[mod.id] = true end
                    end
                    M.Demander()
                end, function() return M.compte[mod.id] or 0 end)
            end
        end
    end
    local pAide = cote:Add("Panel")
    pAide:Dock(TOP)
    pAide:DockMargin(U.R(0.4), U.R(0.6), U.R(0.4), U.R(0.4))
    pAide:SetTall(U.R(2.6))
    pAide.Paint = function(s, w, h)
        local mp = U.MiseEnPage("Ctrl + clic : plusieurs modules. Les logs sont effacés au bout de 24 h.", w - U.R(1.2), 0.52)
        U.Dessiner(mp, U.R(0.6), 0)
    end

    -- ---------------- contenu ----------------
    local zone = vWin:Add("Panel")
    zone:SetPos(iCote + 1, iHaut + 1)
    zone:SetSize(W - iCote - 1, H - iHaut - 1)
    M.zone = zone
    M.ConstruireListe(zone)
    M.Demander()
end

-- ==========================================================================
-- La liste des logs
-- ==========================================================================
local LIGNE = {}

function LIGNE:Init()
    self:SetText("")
    self:SetCursor("arrow")
end

function LIGNE:Preparer(l, wTexte)
    self.l = l
    self.mp = U.MiseEnPage(l.txt, wTexte, 0.66, 8)
    self:SetTall(math.max(U.R(1.75), self.mp.h + U.R(0.7)))
end

function LIGNE:Paint(w, h)
    local l = self.l
    if not l then return end
    local bSurvol = self:IsHovered()
    local mod = S.ParId[l.m]
    local cMod = mod and mod.couleur or C.Gris
    -- une ligne sur deux plus claire
    if self.bImpair then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Txt, 9)) end
    if bSurvol then U.Boite(U.R(0.3), 0, 0, w, h, C.Ligne) end
    if l.fNouveau then
        local a = math.Clamp(1 - (CurTime() - l.fNouveau) / 4, 0, 1)
        if a > 0 then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Vert, 40 * a)) else l.fNouveau = nil end
    end
    local pad = U.R(0.6)
    local yT = U.R(0.35)
    -- heure
    U.Texte(U.Heure(l.t), U.F("Medium", 0.58), pad, yT + U.R(0.08), C.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    -- module
    local xMod = pad + U.R(4.9)
    local sMod = mod and mod.nom or "?"
    local fMod = U.F("Bold", 0.52)
    local wMod = U.Taille(sMod, fMod) + U.R(0.8)
    U.Boite(U.R(0.25), xMod, yT, wMod, U.R(1.0), U.A(cMod, 34))
    U.Texte(sMod, fMod, xMod + wMod / 2, yT + U.R(0.5), cMod, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    -- texte
    local mx, my = self:CursorPos()
    if not bSurvol then mx, my = nil, nil end
    self.sSurvol = U.Dessiner(self.mp, self.xTexte, yT, mx, my)
    -- bouton « Revoir » : combats, dégâts et morts rattachés à une scène
    self.bSurBouton = false
    if l.ref > 0 then
        local bw, bh = U.R(4.4), U.R(1.15)
        local bx, by = w - pad - bw, yT - U.R(0.05)
        local bIci = mx and mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        self.bSurBouton = bIci
        U.Boite(U.R(0.3), bx, by, bw, bh, bIci and C.Acc2 or U.A(C.Acc1, 225))
        U.Texte("▶ Revoir", U.F("Bold", 0.55), bx + bw / 2, by + bh / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self:SetCursor((self.sSurvol or self.bSurBouton) and "hand" or "arrow")
end

function LIGNE:OnMousePressed(k)
    local l = self.l
    if not l then return end
    if k == MOUSE_LEFT then
        if self.bSurBouton then
            U.Son()
            M.OuvrirCombat(l.ref, l)
        elseif self.sSurvol then
            U.Son()
            M.FiltrerJoueur(self.sSurvol, M.NomDans(l.txt, self.sSurvol))
        end
    elseif k == MOUSE_RIGHT then
        if self.sSurvol then
            local sid = self.sSurvol
            local sNom = M.NomDans(l.txt, sid)
            U.MenuJoueur(sid, sNom, M.TousLogs, function() M.FiltrerJoueur(sid, sNom) end,
                (M.f.s1 and M.f.s1 ~= sid) and function() M.f.s2, M.f.n2 = sid, sNom M.MajPuces() M.Demander() end or nil)
        else
            local m = DermaMenu()
            m:AddOption("Copier la ligne", function() U.Copier(os.date("%d/%m %H:%M:%S", l.t) .. " [" .. (S.ParId[l.m] and S.ParId[l.m].nom or "?") .. "] " .. S.Brut(l.txt)) end):SetIcon("icon16/page_copy.png")
            if l.ref > 0 then
                m:AddOption("Revoir le combat en 3D", function() M.OuvrirCombat(l.ref, l) end):SetIcon("icon16/control_play.png")
            end
            m:Open()
        end
    end
end
vgui.Register("SLogs.Ligne", LIGNE, "DButton")

function M.NomDans(sTxt, sid)
    for _, g in ipairs(S.Segments(sTxt)) do
        if g[1] == 1 and g[3] == sid then return g[2] end
    end
end

function M.FiltrerJoueur(sid, sNom)
    M.f.s1, M.f.n1 = sid, sNom
    M.f.s2, M.f.n2 = nil, nil
    M.MajPuces()
    M.Demander()
end

function M.ConstruireListe(zone)
    zone:Clear()
    local W, H = zone:GetWide(), zone:GetTall()
    local pad = U.R(0.8)

    local liste = zone:Add("Panel")
    liste:SetSize(W, H)
    M.pListe = liste

    -- barre de recherche
    local e = Entree(liste, "Rechercher : un nom, un mot, un SteamID…")
    e:SetPos(pad, pad)
    e:SetSize(W - pad * 2 - U.R(5.6), U.R(1.75))
    e.iDecal = U.R(0.6)
    M.eRecherche = e
    if M.f.txt ~= "" then e:SetText(M.f.txt) end

    local bPeriode = Bouton(liste, "", function(s)
        local m = DermaMenu()
        for _, p in ipairs(tPeriodes) do
            m:AddOption("Dernières " .. p[1], function()
                M.f.depuis, M.f.jusqua, M.f.sPeriode = p[2], 0, nil
                M.MajPuces()
                M.Demander()
            end)
        end
        m:Open()
    end, "contour")
    bPeriode:SetSize(U.R(5.2), U.R(1.75))
    bPeriode:SetPos(W - pad - U.R(5.2), pad)
    bPeriode.Paint = function(s, w, h)
        U.Cadre(U.R(0.35), 0, 0, w, h, s:IsHovered() and C.Survol or C.Carte, C.Trait)
        U.Texte(Quand() .. "  ▾", U.F("SemiBold", 0.6), w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- suggestions de joueurs connectés
    local sug = liste:Add("DPanel")
    sug:SetVisible(false)
    sug:SetDrawOnTop(true)
    sug.Paint = function(s, w, h) U.Cadre(U.R(0.35), 0, 0, w, h, C.Carte2, C.Trait2) end
    local function Suggestions(sTxt)
        sug:Clear()
        sTxt = string.lower(string.Trim(sTxt or ""))
        if #sTxt < 2 or S.VersSID64(sTxt) then sug:SetVisible(false) return end
        local tTrouve = {}
        for _, p in ipairs(player.GetAll()) do
            local a = string.lower(p:Nick())
            local b = isfunction(p.SteamName) and string.lower(p:SteamName()) or ""
            if string.find(a, sTxt, 1, true) or string.find(b, sTxt, 1, true) then
                tTrouve[#tTrouve + 1] = p
                if #tTrouve >= 6 then break end
            end
        end
        if #tTrouve == 0 then sug:SetVisible(false) return end
        local hL = U.R(1.6)
        sug:SetPos(pad, pad + U.R(1.85))
        sug:SetSize(U.R(18), #tTrouve * hL + U.R(0.4))
        for i, p in ipairs(tTrouve) do
            local b = sug:Add("DButton")
            b:SetText("")
            b:SetPos(U.R(0.2), U.R(0.2) + (i - 1) * hL)
            b:SetSize(U.R(17.6), hL)
            local sid, sNom, sJob = p:SteamID64(), p:Nick(), team.GetName(p:Team())
            local cJob = team.GetColor(p:Team())
            local av = b:Add("AvatarImage")
            av:SetSize(hL - U.R(0.4), hL - U.R(0.4))
            av:SetPos(U.R(0.3), U.R(0.2))
            av:SetSteamID(sid, 32)
            av:SetMouseInputEnabled(false)
            b.Paint = function(s, w, h)
                if s:IsHovered() then U.Boite(U.R(0.25), 0, 0, w, h, C.Survol) end
                U.Texte(sNom, U.F("SemiBold", 0.62), hL + U.R(0.1), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                U.Texte(sJob, U.F("Medium", 0.55), w - U.R(0.5), h / 2, cJob, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                U.Son()
                e:SetText("")
                M.f.txt = ""
                sug:SetVisible(false)
                M.FiltrerJoueur(sid, sNom)
            end
        end
        sug:SetVisible(true)
        sug:MoveToFront()
    end

    local function Appliquer(sTxt)
        sTxt = string.Trim(sTxt or "")
        local sid = S.VersSID64(sTxt)
        if sid then
            local p = U.JoueurDe(sid)
            e:SetText("")
            M.f.txt = ""
            M.FiltrerJoueur(sid, IsValid(p) and p:Nick() or nil)
            return
        end
        if sTxt == M.f.txt then return end
        M.f.txt = sTxt
        M.MajPuces()
        M.Demander()
    end
    e.OnValueChange = function(s, v)
        Suggestions(v)
        timer.Create("SLogs.Recherche", 0.5, 1, function()
            if IsValid(s) then Appliquer(s:GetText()) end
        end)
    end
    e.OnEnter = function(s)
        timer.Remove("SLogs.Recherche")
        sug:SetVisible(false)
        Appliquer(s:GetText())
    end
    e.OnLoseFocus = function()
        timer.Simple(0.2, function() if IsValid(sug) then sug:SetVisible(false) end end)
    end

    -- puces des filtres
    local puces = liste:Add("Panel")
    puces:SetPos(pad, pad + U.R(1.75) + U.R(0.45))
    puces:SetSize(W - pad * 2, U.R(1.35))
    M.pPuces = puces

    -- la liste
    local yListe = pad + U.R(1.75) + U.R(0.45) + U.R(1.35) + U.R(0.45)
    local hPied = U.R(1.9)
    local sp = liste:Add("DScrollPanel")
    sp:SetPos(pad * 0.5, yListe)
    sp:SetSize(W - pad, H - yListe - hPied)
    Defilement(sp)
    M.sp = sp
    local wLigne = sp:GetWide() - U.R(0.6)
    local xTexte = U.R(0.6) + U.R(4.9) + U.R(6.3)

    local function Creer(l, bEnHaut)
        local r = sp:Add("SLogs.Ligne")
        r:Dock(TOP)
        r:DockMargin(0, 0, U.R(0.15), 1)
        r.xTexte = xTexte
        local wTexte = wLigne - xTexte - U.R(0.6) - ((l.ref > 0) and U.R(5) or 0)
        r:Preparer(l, wTexte)
        if bEnHaut then r:MoveToBack() end
        return r
    end
    -- lignes alternées : la parité suit la place de la ligne dans M.lignes (ordre d'affichage)
    local function Parites()
        local tIdx = {}
        for i, l in ipairs(M.lignes) do tIdx[l] = i end
        for _, r in ipairs(sp:GetCanvas():GetChildren()) do
            if r.l then r.bImpair = (tIdx[r.l] or 1) % 2 == 0 end
        end
    end

    local vide = liste:Add("Panel")
    vide:SetPos(pad, yListe + U.R(3))
    vide:SetSize(W - pad * 2, U.R(4))
    vide:SetMouseInputEnabled(false)
    vide.Paint = function(s, w, h)
        if M.bCharge and #M.lignes == 0 then
            U.Texte("Chargement…", U.F("SemiBold", 0.72), w / 2, h / 2, C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif not M.bCharge and #M.lignes == 0 then
            U.Texte("Aucun log ne correspond.", U.F("SemiBold", 0.72), w / 2, h / 2 - U.R(0.5), C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            U.Texte("Change les filtres ou la période.", U.F("Medium", 0.6), w / 2, h / 2 + U.R(0.6), C.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- pied : compteur + plus anciens
    local pied = liste:Add("Panel")
    pied:SetPos(pad, H - hPied)
    pied:SetSize(W - pad * 2, hPied)
    pied.Paint = function(s, w, h)
        local sTxt = string.Comma(#M.lignes) .. " log" .. (#M.lignes > 1 and "s" or "") .. " affiché" .. (#M.lignes > 1 and "s" or "")
        if M.iMs then sTxt = sTxt .. "  ·  recherche en " .. M.iMs .. " ms" end
        if M.bSuite then sTxt = sTxt .. "  ·  descends pour voir les plus anciens" end
        U.Texte(sTxt, U.F("Medium", 0.56), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if M.bCharge and #M.lignes > 0 then
            U.Texte("Chargement…", U.F("SemiBold", 0.56), w, h / 2, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- chargement des plus anciens en bas de la liste
    sp.Think = function(s)
        local vb = s:GetVBar()
        if M.bSuite and not M.bCharge and vb.CanvasSize > 0 and vb:GetScroll() >= vb.CanvasSize - U.R(3) then
            M.Demander(true)
        end
    end

    M.Remplir = function(bNouvelle)
        if not IsValid(sp) then return end
        if bNouvelle then
            sp:Clear()
            sp:GetVBar():SetScroll(0)
            for i, l in ipairs(M.lignes) do Creer(l).bImpair = i % 2 == 0 end
        else
            local n = #sp:GetCanvas():GetChildren()
            for i = n + 1, #M.lignes do Creer(M.lignes[i]).bImpair = i % 2 == 0 end
        end
    end
    M.AjouterEnHaut = function(tNew)
        if not IsValid(sp) or #tNew == 0 then return end
        for i = #tNew, 1, -1 do Creer(tNew[i], true) end
        sp:InvalidateLayout(true)
        sp:GetCanvas():InvalidateLayout(true)
        Parites()
    end

    M.MajPuces()
    if #M.lignes > 0 then M.Remplir(true) end
end

function M.MajPuces()
    local p = M.pPuces
    if not IsValid(p) then return end
    p:Clear()
    local x = 0
    local function Ajout(sTxt, cCoul, fn)
        local b = Puce(p, sTxt, cCoul, fn)
        b:SetPos(x, 0)
        x = x + b:GetWide() + U.R(0.35)
    end
    local f = M.f
    if f.s1 then
        Ajout("Joueur : " .. (f.n1 or util.SteamIDFrom64(f.s1)), C.Acc1, function()
            f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil
            M.MajPuces() M.Demander()
        end)
    end
    if f.s2 then
        Ajout("Avec : " .. (f.n2 or util.SteamIDFrom64(f.s2)), C.Acc2, function()
            f.s2, f.n2 = nil, nil
            M.MajPuces() M.Demander()
        end)
    end
    if f.txt ~= "" then
        Ajout("Texte : « " .. f.txt .. " »", C.Bleu, function()
            f.txt = ""
            if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
            M.MajPuces() M.Demander()
        end)
    end
    if f.depuis > 0 or f.jusqua > 0 then
        Ajout("Période : " .. Quand(), C.Vert, function()
            f.depuis, f.jusqua, f.sPeriode = 0, 0, nil
            M.MajPuces() M.Demander()
        end)
    end
    if x == 0 then
        local t = p:Add("Panel")
        t:SetSize(p:GetWide(), p:GetTall())
        t.Paint = function(s, w, h)
            U.Texte("Aucun filtre : tous les logs des 24 dernières heures. Clique sur un nom pour voir ses logs.",
                U.F("Medium", 0.56), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

-- ==========================================================================
-- Combat : on remplace la liste par la fiche du combat
-- ==========================================================================
function M.OuvrirCombat(iRef, l)
    if not IsValid(M.zone) or not S.Scene then return end
    if IsValid(M.pListe) then M.pListe:SetVisible(false) end
    S.Scene.Ouvrir(M.zone, iRef, l, function()
        if IsValid(M.pListe) then M.pListe:SetVisible(true) end
    end)
end

-- ==========================================================================
-- Recherche avancée (fenêtre par-dessus la liste)
-- ==========================================================================
function M.Avancee()
    if not IsValid(M.zone) then return end
    if IsValid(M.pAvancee) then M.pAvancee:Remove() return end
    local f = M.f
    local zone = M.zone
    local W, H = zone:GetWide(), zone:GetTall()
    local p = zone:Add("DPanel")
    p:SetSize(W, H)
    p:MoveToFront()
    M.pAvancee = p
    p.Paint = function(s, w, h)
        surface.SetDrawColor(C.Bas)
        surface.DrawRect(0, 0, w, h)
    end
    local pad = U.R(1.2)
    local x0, wCol = pad, math.min(U.R(36), W - pad * 2)
    local y = pad

    local function Libelle(sTxt, sAide)
        local l = p:Add("Panel")
        l:SetPos(x0, y)
        l:SetSize(wCol, U.R(1.1))
        l.Paint = function(s, w, h)
            U.Texte(sTxt, U.F("Bold", 0.62), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if sAide then
                local wT = U.Taille(sTxt, U.F("Bold", 0.62))
                U.Texte(sAide, U.F("Medium", 0.55), wT + U.R(0.6), h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        y = y + U.R(1.25)
    end

    local tTitre = p:Add("Panel")
    tTitre:SetPos(x0, y)
    tTitre:SetSize(W - pad * 2, U.R(1.6))
    tTitre.Paint = function(s, w, h)
        U.Texte("Recherche avancée", U.F("Bold", 0.9), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    y = y + U.R(2.3)

    -- joueurs
    local tChoix = {}
    local function ChampJoueur(sTitre, sAide, sid, sNom)
        Libelle(sTitre, sAide)
        local e = Entree(p, "SteamID, SteamID64 ou lien de profil")
        e:SetPos(x0, y)
        e:SetSize(wCol - U.R(6.4), U.R(1.7))
        e:SetText(sid and util.SteamIDFrom64(sid) or "")
        e.sNom = sNom
        local b = Bouton(p, "Choisir ▾", function()
            local m = DermaMenu()
            local tJ = player.GetAll()
            table.sort(tJ, function(a, b2) return string.lower(a:Nick()) < string.lower(b2:Nick()) end)
            for _, pl in ipairs(tJ) do
                m:AddOption(pl:Nick() .. "  (" .. team.GetName(pl:Team()) .. ")", function()
                    e:SetText(pl:SteamID())
                    e.sNom = pl:Nick()
                end)
            end
            m:Open()
        end, "contour")
        b:SetPos(x0 + wCol - U.R(6), y)
        b:SetSize(U.R(6), U.R(1.7))
        y = y + U.R(2.4)
        return e
    end
    local e1 = ChampJoueur("Joueur", "tous les logs qui le concernent", f.s1, f.n1)
    local e2 = ChampJoueur("Avec le joueur", "seulement les logs entre les deux", f.s2, f.n2)

    Libelle("Le log contient", "un mot, un nom RP, une arme, un keypad…")
    local eTxt = Entree(p, "Texte (facultatif)")
    eTxt:SetPos(x0, y)
    eTxt:SetSize(wCol, U.R(1.7))
    eTxt:SetText(f.txt or "")
    y = y + U.R(2.4)

    -- modules
    Libelle("Modules", "aucun coché = tous")
    local tMods = table.Copy(f.mods)
    local xm, ym = x0, y
    local wMax = W - pad * 2
    for _, mod in ipairs(S.ModulesDe(LocalPlayer())) do
        local fM = U.F("SemiBold", 0.58)
        local bw = U.Taille(mod.nom, fM) + U.R(1.6)
        if xm + bw > x0 + wMax then xm, ym = x0, ym + U.R(1.6) end
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(xm, ym)
        b:SetSize(bw, U.R(1.35))
        b.DoClick = function() U.Son() tMods[mod.id] = (not tMods[mod.id]) or nil end
        b.Paint = function(s, w, h)
            local bOn = tMods[mod.id]
            U.Boite(h / 2, 0, 0, w, h, bOn and U.A(mod.couleur, 70) or (s:IsHovered() and C.Survol or C.Carte))
            U.Rond(U.R(0.55), h / 2, U.R(0.18), mod.couleur)
            U.Texte(mod.nom, fM, U.R(0.95), h / 2, bOn and C.Txt or C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        xm = xm + bw + U.R(0.35)
    end
    y = ym + U.R(2.2)

    -- période
    Libelle("Période", "heures du jour ; si « de » est après maintenant, c'est la veille")
    local tPer = { depuis = f.depuis, jusqua = f.jusqua }
    local xp = x0
    for _, per in ipairs(tPeriodes) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(xp, y)
        b:SetSize(U.R(3.6), U.R(1.35))
        b.DoClick = function() U.Son() tPer.depuis, tPer.jusqua, tPer.bPerso = per[2], 0, false end
        b.Paint = function(s, w, h)
            local bOn = not tPer.bPerso and tPer.depuis == per[2] and tPer.jusqua == 0
            U.Boite(h / 2, 0, 0, w, h, bOn and U.A(C.Vert, 70) or (s:IsHovered() and C.Survol or C.Carte))
            U.Texte(per[1], U.F("SemiBold", 0.58), w / 2, h / 2, bOn and C.Txt or C.Txt2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        xp = xp + U.R(3.95)
    end
    y = y + U.R(1.8)
    local lDe = p:Add("Panel")
    lDe:SetPos(x0, y)
    lDe:SetSize(U.R(2.2), U.R(1.7))
    lDe.Paint = function(s, w, h) U.Texte("ou de", U.F("SemiBold", 0.6), 0, h / 2, C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    local eDe = Entree(p, "14:00")
    eDe:SetPos(x0 + U.R(2.3), y)
    eDe:SetSize(U.R(3.6), U.R(1.7))
    local lA = p:Add("Panel")
    lA:SetPos(x0 + U.R(6.2), y)
    lA:SetSize(U.R(1.2), U.R(1.7))
    lA.Paint = function(s, w, h) U.Texte("à", U.F("SemiBold", 0.6), w / 2, h / 2, C.Txt2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    local eA = Entree(p, "15:30")
    eA:SetPos(x0 + U.R(7.5), y)
    eA:SetSize(U.R(3.6), U.R(1.7))
    local function Perso() tPer.bPerso = true end
    eDe.OnValueChange, eA.OnValueChange = Perso, Perso
    y = y + U.R(2.6)

    -- « HH:MM » -> secondes écoulées depuis cette heure (aujourd'hui, ou hier si c'est dans le futur)
    local function Ecart(s)
        local h, m = string.match(string.Trim(s or ""), "^(%d%d?)[:hH](%d%d)$")
        if not h then h = string.match(string.Trim(s or ""), "^(%d%d?)[hH]?$") m = "0" end
        h, m = tonumber(h), tonumber(m)
        if not h or h > 23 or m > 59 then return nil end
        local d = os.date("*t")
        d.hour, d.min, d.sec = h, m, 0
        local t = os.time(d)
        if t > os.time() then t = t - 86400 end
        return math.max(0, os.time() - t)
    end

    local bOk = Bouton(p, "Rechercher", function()
        local s1, s2 = S.VersSID64(e1:GetText()), S.VersSID64(e2:GetText())
        if e1:GetText() ~= "" and not s1 then notification.AddLegacy("Le SteamID du joueur n'est pas valide.", NOTIFY_ERROR, 4) return end
        if e2:GetText() ~= "" and not s2 then notification.AddLegacy("Le SteamID du 2e joueur n'est pas valide.", NOTIFY_ERROR, 4) return end
        local function Nom(sid, e)
            if not sid then return nil end
            local pl = U.JoueurDe(sid)
            return IsValid(pl) and pl:Nick() or e.sNom
        end
        f.s1, f.n1 = s1, Nom(s1, e1)
        f.s2, f.n2 = s2, Nom(s2, e2)
        if not f.s1 then f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil end
        f.txt = string.Trim(eTxt:GetText())
        f.mods = tMods
        if tPer.bPerso and (eDe:GetText() ~= "" or eA:GetText() ~= "") then
            local iDe, iA = Ecart(eDe:GetText()), Ecart(eA:GetText())
            if eDe:GetText() ~= "" and not iDe then notification.AddLegacy("Heure de début : écris-la comme 14:00.", NOTIFY_ERROR, 4) return end
            if eA:GetText() ~= "" and not iA then notification.AddLegacy("Heure de fin : écris-la comme 15:30.", NOTIFY_ERROR, 4) return end
            f.depuis, f.jusqua = iDe or 0, iA or 0
            f.sPeriode = (eDe:GetText() ~= "" and ("de " .. eDe:GetText()) or "") .. (eA:GetText() ~= "" and (" à " .. eA:GetText()) or "")
        else
            f.depuis, f.jusqua, f.sPeriode = tPer.depuis or 0, 0, nil
        end
        if IsValid(M.eRecherche) then M.eRecherche:SetText(f.txt) end
        p:Remove()
        M.MajPuces()
        M.Demander()
    end, "plein")
    bOk:SetPos(x0, y)
    bOk:SetSize(U.R(7), U.R(1.8))
    local bRaz = Bouton(p, "Tout effacer", function()
        M.f = { mods = {}, txt = "", depuis = 0, jusqua = 0 }
        if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
        p:Remove()
        M.MajPuces()
        M.Demander()
    end, "contour")
    bRaz:SetPos(x0 + U.R(7.5), y)
    bRaz:SetSize(U.R(6), U.R(1.8))
    local bAnnuler = Bouton(p, "Annuler", function() p:Remove() end, "discret")
    bAnnuler:SetPos(x0 + U.R(14), y)
    bAnnuler:SetSize(U.R(5), U.R(1.8))
end

