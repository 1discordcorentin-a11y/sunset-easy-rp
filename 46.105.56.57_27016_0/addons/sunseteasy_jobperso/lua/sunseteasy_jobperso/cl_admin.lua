-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/sunseteasy_jobperso/cl_admin.lua
--[[
    Job perso : le menu du staff (superadmin, /jobperso).
    À gauche les jobs, à droite la fiche. Rien ne part au serveur avant « Créer » ou « Enregistrer ».
]]--

local J = SunsetJobPerso
local Cfg = J.Config
local SUI, C

local iChoisi = 0               -- place ouverte, 0 = nouveau job
local b = {}                    -- la fiche en cours de modification
local tPacks = {}               -- [numéro Workshop] = { titre, taille }, "attente" ou "absent"
local fnInfo                    -- remet à jour la ligne d'information du skin affichée

local function Brouillon(p)
    local j = J.Jobs[p]
    iChoisi = j and p or 0
    if not j then
        b = { qui = "", nom = "", desc = "", salaire = Cfg.Salaires[1], licence = false, armes = {}, options = {}, wsid = "", skin = "",
            jours = Cfg.JoursDefaut }
        return
    end
    b = { nom = j.nom, desc = j.desc, salaire = j.salaire, licence = j.licence, armes = table.Copy(j.armes),
        options = table.Copy(j.options), wsid = j.wsid, skin = j.skin }
end

local function Action(sNom, t)
    net.Start("SunsetJobPerso:Action")
    net.WriteString(sNom)
    net.WriteUInt(iChoisi, 8)
    net.WriteString(util.TableToJSON(t or {}))
    net.SendToServer()
end

------------------------------------------------------------------------ armes du serveur
local tArmes
local tVendues = {}
for _, t in ipairs(Cfg.Armes) do tVendues[t[1]] = t[2] end
local function Armes()
    if tArmes then return tArmes end
    tArmes = {}
    for _, w in ipairs(weapons.GetList()) do
        local sClasse, sNom = w.ClassName, w.PrintName
        if sClasse and w.Spawnable and isstring(sNom) and sNom ~= "" and not tVendues[string.lower(sClasse)] then
            if sNom:sub(1, 1) == "#" then sNom = language.GetPhrase(sNom:sub(2)) end
            tArmes[#tArmes + 1] = { nom = sNom, valeur = string.lower(sClasse) }
        end
    end
    table.sort(tArmes, function(x, y) return string.lower(x.nom) < string.lower(y.nom) end)
    for i, t in ipairs(Cfg.Armes) do table.insert(tArmes, i, { nom = t[2], valeur = t[1] }) end     -- celles de la boutique d'abord
    return tArmes
end

local function NomArme(sClasse)
    if tVendues[sClasse] then return tVendues[sClasse] end
    local w = weapons.GetStored(sClasse)
    local s = w and isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName or sClasse
    return s:sub(1, 1) == "#" and language.GetPhrase(s:sub(2)) or s
end

local function Joueurs()
    local t = {}
    for _, p in ipairs(player.GetHumans()) do t[#t + 1] = { nom = p:Nick(), valeur = p:SteamID64() } end
    return t
end

------------------------------------------------------------------------ la fiche
local function Remplir(vD, W, H, fRefaire)
    local y, iEcart, iCh = 0, SUI.R(0.5), SUI.R(2.4)
    local j = J.Jobs[iChoisi]

    local function Titre(s, x, c)
        local v = SUI.Label(vD, s, "Medium", 0.8, c or C.Muted)
        v:SetPos(x or 0, y)
        return v
    end
    local function Champ(sTitre, sCle, x, w, iMax, sExemple, fChange)
        Titre(sTitre, x)
        local v = vD:Add("SUI.Entry")
        v:SetPos(x, y + SUI.R(1.4))
        v:SetSize(w, iCh)
        v:SetMaxLength(iMax)
        v:SetPlaceholder(sExemple)
        v:SetValue(b[sCle])
        function v:OnChange(s) b[sCle] = s if fChange then fChange(s) end end
        return v
    end
    -- Des pastilles à la suite, avec retour à la ligne ; y avance tout seul
    local function Puces(vP, t, x0, iY, w)
        local x = x0
        for _, e in ipairs(t) do
            local v = vP:Add("SUI.Chip")
            v:SetData(e.nom)
            if e.icone then v:SetIcon(e.icone) end
            v:SetActive(e.actif)
            if x > x0 and x + v:GetWide() > x0 + w then x, iY = x0, iY + SUI.R(2.2) end
            v:SetPos(x, iY)
            v.DoClick = function() e.clic() timer.Simple(0, fRefaire) end
            x = x + v:GetWide() + iEcart
        end
        return iY + SUI.R(1.9)
    end
    -- Propositions sous un champ de recherche, sur une ligne
    local function Propositions(iY, tTout, sCherche, fClic)
        local v = SUI.Container(vD)
        v:SetPos(0, iY)
        v:SetSize(W, SUI.R(1.9))
        function v:Chercher(s)
            self:Clear()
            s = string.lower(string.Trim(s))
            local x = 0
            for _, e in ipairs(tTout) do
                if s == "" or string.find(string.lower(e.nom), s, 1, true) or string.find(e.valeur, s, 1, true) then
                    local vP = self:Add("SUI.Chip")
                    vP:SetData(e.nom)
                    if x + vP:GetWide() > W then vP:Remove() break end
                    vP:SetPos(x, 0)
                    vP.DoClick = function() fClic(e) timer.Simple(0, fRefaire) end
                    x = x + vP:GetWide() + iEcart
                end
            end
        end
        v:Chercher(sCherche)
        return v
    end

    -- joueur et durée
    if j then
        local vA = SUI.Avatar(vD, SUI.R(2.6), j.sid, j.pseudo ~= "" and j.pseudo or "?")
        vA:SetPos(0, y)
        local vN = SUI.Label(vD, j.pseudo ~= "" and j.pseudo or j.sid, "Bold", 1, C.Txt)
        vN:SetPos(SUI.R(3.3), y)
        local vF = SUI.Label(vD, "Job " .. J.Duree(j), "Medium", 0.8, j.actif and C.Muted or C.Red)
        vF:SetPos(SUI.R(3.3), y + SUI.R(1.4))
        for i, t in ipairs({ { "Sans fin", 0 }, { "+ 30 jours", 30 }, { "+ 7 jours", 7 } }) do
            local v = vD:Add("SUI.Button")
            v:SetLabel(t[1])
            v:SetStyle("ghost")
            v:SetFontSize(0.8)
            v:SetSize(SUI.R(7), iCh)
            v:SetPos(W - i * SUI.R(7) - (i - 1) * iEcart, y)
            v.DoClick = function() Action("prolonger", { jours = t[2] }) end
        end
        y = y + SUI.R(3.4)
    else
        local vP
        Champ("Joueur", "qui", 0, SUI.R(30), 40, "Pseudo ou SteamID", function(s) vP:Chercher(s) end)
        Titre("Durée", SUI.R(31.5))
        local t = {}
        for _, n in ipairs({ 7, 30, 90, 0 }) do
            t[#t + 1] = { nom = n == 0 and "Sans fin" or n .. " jours", actif = b.jours == n, clic = function() b.jours = n end }
        end
        Puces(vD, t, SUI.R(31.5), y + SUI.R(1.65), W - SUI.R(31.5))
        y = y + SUI.R(4.2)
        vP = Propositions(y, Joueurs(), b.qui, function(e) b.qui = e.valeur end)
        y = y + SUI.R(2.5)
    end

    -- le métier
    Champ("Nom du métier", "nom", 0, SUI.R(20), 32, "Chauffeur de maître")
    Champ("Description (dans le F4)", "desc", SUI.R(21), W - SUI.R(21), 200, "Ce que fait ce métier")
    y = y + SUI.R(4.4)

    Titre("Paie")
    Titre("Licence d'arme", SUI.R(21))
    local t = {}
    for _, n in ipairs(Cfg.Salaires) do t[#t + 1] = { nom = n .. " €", actif = b.salaire == n, clic = function() b.salaire = n end } end
    Puces(vD, t, 0, y + SUI.R(1.4), SUI.R(21))
    Puces(vD, { { nom = b.licence and "Oui" or "Non", actif = b.licence, clic = function() b.licence = not b.licence end } }, SUI.R(21), y + SUI.R(1.4), SUI.R(10))
    y = y + SUI.R(3.9)

    Titre("Options")
    t = {}
    for _, o in ipairs(Cfg.Options) do
        t[#t + 1] = { nom = o.nom, actif = b.options[o.cle] == true, clic = function() b.options[o.cle] = not b.options[o.cle] or nil end }
    end
    y = Puces(vD, t, 0, y + SUI.R(1.4), W) + SUI.R(0.6)

    -- armes
    Titre(#b.armes > 0 and ("Armes (%d)"):format(#b.armes) or "Armes")
    y = y + SUI.R(1.4)
    if #b.armes > 0 then
        t = {}
        for i, s in ipairs(b.armes) do t[i] = { nom = NomArme(s), icone = "x", actif = true, clic = function() table.remove(b.armes, i) end } end
        y = Puces(vD, t, 0, y + SUI.R(0.25), W) + SUI.R(0.35)
    end
    t = {}
    for _, e in ipairs(Armes()) do if not table.HasValue(b.armes, e.valeur) then t[#t + 1] = e end end
    local vE = vD:Add("SUI.Entry")
    vE:SetPos(0, y)
    vE:SetSize(W, iCh)
    vE:SetMaxLength(40)
    vE:SetPlaceholder("Chercher une arme à ajouter")
    local vProp = Propositions(y + SUI.R(2.8), t, "", function(e) b.armes[#b.armes + 1] = e.valeur end)
    function vE:OnChange(s) vProp:Chercher(s) end
    y = y + SUI.R(5.2)

    -- skin
    local vInfo
    local function Info()
        if not IsValid(vInfo) then return end
        local sId = b.wsid:match("[?&]id=(%d+)") or b.wsid:match("^%s*(%d+)%s*$")
        local tPack = sId and tPacks[sId]
        if sId and not tPack then
            tPack, tPacks[sId] = "attente", "attente"
            timer.Simple(0, function()
                steamworks.FileInfo(sId, function(r)
                    tPacks[sId] = r and r.title and { titre = r.title, taille = (tonumber(r.size) or 0) / 1000000 } or "absent"
                    fnInfo()
                end)
            end)
        end
        local s, c = "Sans pack : le modèle de base du serveur.", C.Muted
        if tPack == "attente" then
            s = "Recherche du pack…"
        elseif tPack == "absent" then
            s, c = "Pack introuvable sur le Workshop.", C.Red
        elseif tPack then
            local sPack = (("%s, %.1f Mo"):format(tPack.titre, tPack.taille):gsub("%.(%d Mo)$", ",%1"))
            if tPack.taille > Cfg.SkinMaxMo then
                s, c = sPack .. " : trop lourd (" .. Cfg.SkinMaxMo .. " Mo au maximum).", C.Red
            elseif j and j.wsid == sId and j.pret then
                s, c = sPack .. " : installé sur le serveur.", C.Green
            else
                s, c = sPack .. " : ajoute-le à la collection du serveur, il arrive au redémarrage.", C.Gold
            end
        end
        vInfo:SetText(SUI.Ellipsis(s, SUI.Font("Medium", 0.8), W))
        vInfo:SetTextColor(c)
        vInfo:SizeToContents()
    end
    fnInfo = Info
    Champ("Skin : lien ou numéro Workshop", "wsid", 0, SUI.R(24), 120, "https://steamcommunity.com/sharedfiles/…", function()
        timer.Create("SunsetJobPerso:Pack", 0.4, 1, Info)
    end)
    Champ("Modèle (trouvé tout seul)", "skin", SUI.R(25), W - SUI.R(25), 160, "models/…/nom.mdl")
    y = y + SUI.R(4.1)
    vInfo = Titre("")
    Info()
    y = y + SUI.R(1.7)
    if j and j.choix then
        t = {}
        for _, s in ipairs(j.choix) do t[#t + 1] = { nom = string.GetFileFromFilename(s), actif = b.skin == s, clic = function() b.skin = s end } end
        Puces(vD, t, 0, y, W)
    end

    -- en bas
    local iBas = H - iCh
    local vOk = vD:Add("SUI.Button")
    vOk:SetLabel(j and "Enregistrer" or "Créer le job")
    vOk:SetFontSize(0.9)
    vOk:SetSize(SUI.R(12), iCh)
    vOk:SetPos(W - vOk:GetWide(), iBas)
    function vOk:DoClick() Action("enregistrer", b) end
    if not j then return end

    local vS = vD:Add("SUI.Button")
    vS:SetLabel("Supprimer")
    vS:SetStyle("danger")
    vS:SetFontSize(0.85)
    vS:SetSize(SUI.R(12), iCh)
    vS:SetPos(0, iBas)
    function vS:DoClick()
        if (self.fConfirme or 0) > CurTime() then Action("supprimer") return end
        self.fConfirme = CurTime() + 3
        self:SetLabel("Cliquer encore")
        timer.Simple(3, function() if IsValid(self) then self:SetLabel("Supprimer") end end)
    end
    if j.options.spawn then
        local vP = vD:Add("SUI.Button")
        vP:SetLabel(j.pose and "Déplacer l'apparition ici" or "Poser l'apparition ici")
        vP:SetStyle(j.pose and "success" or "ghost")
        vP:SetFontSize(0.85)
        vP:SetSize(SUI.R(16), iCh)
        vP:SetPos(SUI.R(12.6), iBas)
        function vP:DoClick() Action("poser") end
    end
end

------------------------------------------------------------------------ la fenêtre
function J.MenuAdmin()
    if not LocalPlayer():IsSuperAdmin() then return end
    SUI = SunsetUI
    if not SUI or not SUI.CreateMenu then return end
    C = SUI.Col
    if IsValid(J.vAdmin) then J.vAdmin:Remove() end

    local vMenu, vWin = SUI.CreateMenu({ w = 78, h = 48, bNotice = false, bCloseOnDim = false })
    J.vAdmin, vMenu.vWin = vMenu, vWin
    local iM, W, H = SUI.R(1.6), vWin:GetWide(), vWin:GetTall()

    local vTitre = SUI.Label(vWin, "Jobs perso", "Bold", 1.35, C.Txt)
    vTitre:SetPos(iM, SUI.R(1.5))
    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(W - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end

    local y, wG = SUI.R(5), SUI.R(19)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(wG, H - y - SUI.R(4.6))
    local vNouveau = vWin:Add("SUI.Button")
    vNouveau:SetLabel("Nouveau job perso")
    vNouveau:SetStyle("ghost")
    vNouveau:SetFontSize(0.85)
    vNouveau:SetSize(wG, SUI.R(2.4))
    vNouveau:SetPos(iM, H - iM - vNouveau:GetTall())
    function vNouveau:DoClick() vMenu:Ouvrir(0) end

    local vFiche
    local function Fiche()
        if not IsValid(vMenu) then return end
        if IsValid(vFiche) then vFiche:Remove() end
        vFiche = SUI.Container(vWin)
        vFiche:SetPos(iM * 2 + wG, y)
        vFiche:SetSize(W - wG - iM * 3, H - y - iM)
        Remplir(vFiche, vFiche:GetWide(), vFiche:GetTall(), Fiche)
    end

    -- La liste seulement : un changement fait par un autre admin n'efface pas la fiche en cours
    function vMenu:Rafraichir()
        vListe:Clear()
        local n = 0
        for p = 1, Cfg.Places do
            local j = J.Jobs[p]
            if j then
                n = n + 1
                local v = vListe:AddRow("DButton", SUI.R(3.4), SUI.R(0.4))
                v:SetText("")
                function v:Paint(w, h)
                    local bOn = iChoisi == p
                    SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, (bOn or self:IsHovered()) and C.HoverO or C.RowO, bOn and C.Acc2 or C.StrokeO)
                    local iMax, f1, f2 = w - SUI.R(1.8), SUI.Font("Bold", 0.88), SUI.Font("Medium", 0.74)
                    draw.SimpleText(SUI.Ellipsis(j.nom, f1, iMax), f1, SUI.R(0.9), h * 0.33, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(SUI.Ellipsis((j.pseudo ~= "" and j.pseudo or j.sid) .. ", " .. J.Duree(j), f2, iMax), f2, SUI.R(0.9), h * 0.69,
                        j.actif and C.Muted or C.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    return true
                end
                function v:DoClick() vMenu:Ouvrir(p) end
            end
        end
        vTitre:SetText(("Jobs perso : %d sur %d"):format(n, Cfg.Places))
        vTitre:SizeToContents()
    end
    function vMenu:Ouvrir(p)
        Brouillon(p)
        Fiche()
    end
    vMenu:Rafraichir()
    vMenu:Ouvrir(J.Jobs[iChoisi] and iChoisi or 0)
end
concommand.Add("sunset_jobperso", function() J.MenuAdmin() end)

net.Receive("SunsetJobPerso:Reponse", function()
    local bOk, s, p = net.ReadBool(), net.ReadString(), net.ReadUInt(8)
    if not IsValid(J.vAdmin) then return end
    -- les jobs à jour sont arrivés juste avant ce message
    if bOk then J.vAdmin:Ouvrir(p) end
    SUI.Toast(J.vAdmin.vWin, s, bOk and 2.5 or 4, bOk and C.Green or C.Red)
end)

