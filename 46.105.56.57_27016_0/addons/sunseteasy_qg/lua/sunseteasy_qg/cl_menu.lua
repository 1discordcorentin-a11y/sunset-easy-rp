-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_menu.lua
--[[
    QG : les fenêtres du joueur (kit SunsetUI, en Lua pour tout le monde : 32 et 64 bits).
      - à l'entrée : « Mon QG » et les QG où on est invité ;
      - à l'intérieur : les présents, les invitations (propriétaire), sortir, fermer.
    Villas : la fenêtre normale est en DHTML (cl_villa.lua). Ici, la même en Lua pour le 32 bits, que
    le DHTML ferait planter.
]]--

local Q = SunsetQG

local SUI, C            -- SunsetUI se charge après cet addon selon l'ordre alphabétique : lu à l'ouverture

local function Kit()
    SUI = SunsetUI
    C = SUI and SUI.Col
    return SUI ~= nil and SUI.CreateMenu ~= nil
end

------------------------------------------------------------------------ morceaux communs
local function ToucheUtiliser()
    local s = input.LookupBinding("+use")
    return s and input.GetKeyCode(s) or KEY_E
end

-- Fenêtre avec titre, sous-titre et croix ; renvoie le menu, la fenêtre et le y sous l'en-tête
local function Fenetre(w, h, sTitre, sSous)
    if IsValid(Q.vMenu) then Q.vMenu:Remove() end
    local vMenu, vWin = SUI.CreateMenu({ w = w, h = h, iToggleKey = ToucheUtiliser(), bNotice = false })
    Q.vMenu = vMenu

    local iM, iH = SUI.R(1.6), SUI.R(5)
    local vTete = SUI.Container(vWin)
    vTete:SetPos(iM, 0)
    vTete:SetSize(vWin:GetWide() - iM * 2, iH)
    vTete.sTitre, vTete.sSous = sTitre, sSous
    function vTete:Paint(pw, ph)
        local iMax = pw - SUI.R(3.4)
        local sF1, sF2 = SUI.Font("Bold", 1.35), SUI.Font("Medium", 0.85)
        draw.SimpleText(SUI.Ellipsis(self.sTitre, sF1, iMax), sF1, 0, ph * 0.40, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(self.sSous, sF2, iMax), sF2, 0, ph * 0.70, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    vWin.vTete = vTete

    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(vWin:GetWide() - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end
    return vMenu, vWin, iH
end

local function Bouton(vParent, sTexte, sStyle, x, y, w, h, fClic)
    local v = vParent:Add("SUI.Button")
    v:SetLabel(sTexte)
    v:SetStyle(sStyle)
    v:SetFontSize(0.85)
    v:SetSize(w, h)
    v:SetPos(x, y)
    v.DoClick = fClic
    return v
end

-- Ligne : photo, nom, sous-titre ; renvoie la ligne (les boutons se posent à droite)
local function Ligne(v, iW, iH, sSid64, sNom, sSous, cSous)
    local iA = iH - SUI.R(1.1)
    local vA = SUI.Avatar(v, iA, sSid64, sNom)
    vA:SetPos(SUI.R(0.7), math.Round((iH - iA) / 2))
    v.iDroite = v.iDroite or 0
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, C.RowO, C.StrokeO)
        local x = SUI.R(1.4) + iA
        local iMax = w - x - self.iDroite - SUI.R(0.8)
        local sF1, sF2 = SUI.Font("Bold", 0.92), SUI.Font("Medium", 0.76)
        draw.SimpleText(SUI.Ellipsis(sNom, sF1, iMax), sF1, x, h * 0.35, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(sSous, sF2, iMax), sF2, x, h * 0.68, cSous or C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return v
end

local function Titre(vParent, sTexte, x, y)
    local v = SUI.Label(vParent, sTexte, "Bold", 0.95, C.Txt)
    v:SetPos(x, y)
    return v
end

local function Personnes(n, iPlaces)
    if n == 0 then return "Personne à l'intérieur" end
    return n .. "/" .. iPlaces .. " à l'intérieur"
end

------------------------------------------------------------------------ fenêtre de l'entrée
net.Receive("SunsetQG:Entree", function()
    local l, iEntree, nMien = Q.Lieu(net.ReadUInt(8)), net.ReadUInt(6), net.ReadUInt(7)
    local t = {}
    for i = 1, net.ReadUInt(5) do
        t[i] = { id = net.ReadUInt(32), sid = net.ReadString(), nom = net.ReadString(), n = net.ReadUInt(7) }
    end
    if l and Kit() then Q.MenuEntree(l, iEntree, nMien, t) end
end)

function Q.MenuEntree(l, iEntree, nMien, tInvites)
    local vMenu, vWin, y = Fenetre(36, 30, l.nom, "Chaque groupe a le sien : les autres joueurs ne vous voient pas.")
    local iM = SUI.R(1.6)
    local w = vWin:GetWide() - iM * 2

    local function Entrer(iSession)
        Q.Envoyer(Q.ACT_ENTRER, function()
            net.WriteUInt(l.id, 8)
            net.WriteUInt(iEntree, 6)
            net.WriteUInt(iSession, 32)
        end)
        vMenu:Close()
    end

    local iH, iB = SUI.R(4.2), SUI.R(7)
    local function Poser(v, iSession, sSid64, sNom, n, sStyle)
        v.iDroite = iB + SUI.R(0.8)
        Ligne(v, v:GetWide(), iH, sSid64, sNom, Personnes(n, l.places), n > 0 and C.Green or nil)
        local bPlein = iSession ~= 0 and n >= l.places
        local vB = Bouton(v, bPlein and "Plein" or "Entrer", sStyle, v:GetWide() - iB - SUI.R(0.8), math.Round((iH - SUI.R(2.4)) / 2),
            iB, SUI.R(2.4), function() Entrer(iSession) end)
        vB:SetEnabled(not bPlein)
    end

    local ply = LocalPlayer()
    local vMoi = SUI.Container(vWin)
    vMoi:SetPos(iM, y)
    vMoi:SetSize(w, iH)
    Poser(vMoi, 0, ply:SteamID64(), "Mon QG", nMien, "accent")
    y = y + iH + SUI.R(1.3)

    Titre(vWin, "Invitations", iM, y)
    y = y + SUI.R(1.9)
    local iReste = vWin:GetTall() - y - SUI.R(1.4)
    if #tInvites == 0 then
        local v = SUI.EmptyPanel(vWin, "users", "Aucune invitation", "Un ami peut t'inviter depuis son QG.")
        v:SetPos(iM, y)
        v:SetSize(w, iReste)
        return
    end
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(w, iReste)
    local iBarre = #tInvites * (iH + SUI.R(0.5)) > iReste and SUI.R(0.8) or 0
    for _, s in ipairs(tInvites) do
        local v = vListe:AddRow("DPanel", iH, SUI.R(0.5))
        v:SetWide(w - iBarre)
        Poser(v, s.id, s.sid, "QG de " .. s.nom, s.n, "success")
    end
end

------------------------------------------------------------------------ état de la session
net.Receive("SunsetQG:Etat", function()
    local bOuvrir = net.ReadBool()
    local t = { lieu = net.ReadUInt(8), proprio = net.ReadString(), nom = net.ReadString(), membres = {}, invites = {}, bannis = {}, n = 0 }
    for i = 1, net.ReadUInt(7) do
        local m = { ply = net.ReadEntity(), staff = net.ReadBool() }
        t.membres[i] = m
        if not m.staff then t.n = t.n + 1 end
    end
    for _ = 1, net.ReadUInt(7) do t.invites[net.ReadString()] = true end
    t.mode, t.mdp = net.ReadUInt(2), net.ReadString()       -- villas : accès, et mot de passe pour son propriétaire
    for _ = 1, net.ReadUInt(7) do t.bannis[net.ReadString()] = true end
    local nEssai = net.ReadUInt(16)
    t.essai = nEssai > 0 and CurTime() + nEssai or nil      -- villa à l'essai : heure de fin
    t.bMoi = LocalPlayer():SteamID64() == t.proprio
    Q.Etat = t
    Q.Suivre()                                   -- on vient d'entrer : cache les autres sans attendre
    if bOuvrir then
        local l = Q.Lieu(t.lieu)
        if l and l.villa then Q.OuvrirVilla("dedans") else Q.MenuInterieur() end
    elseif IsValid(Q.vMenu) and Q.vMenu.Rafraichir then
        Q.vMenu:Rafraichir()
    end
end)

-- Sorti du QG (ou expulsé) : la fenêtre de gestion n'a plus de sens
hook.Add("SunsetQG.Change", "SunsetQG:Menu", function()
    if IsValid(Q.vMenu) and Q.vMenu.Rafraichir then Q.vMenu:Close() end
end)

-- Joueurs invitables : seulement les amis Steam connectés, pour que personne ne spamme le serveur d'invitations.
-- Les bannis restent dans la liste, amis ou non, pour pouvoir les débannir.
local function Invitables(sFiltre)
    local moi, t = LocalPlayer(), {}
    local tPresents = {}
    for _, m in ipairs(Q.Etat.membres) do
        if IsValid(m.ply) then tPresents[m.ply] = true end
    end
    sFiltre = string.lower(string.Trim(sFiltre or ""))
    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and not tPresents[p] and not p:IsBot() then
            local sNom = p:Nick()
            local sBas = string.lower(sNom)
            if sFiltre == "" or string.find(sBas, sFiltre, 1, true) then
                if Q.Etat.bannis[p:SteamID64() or ""] then
                    t[#t + 1] = { ply = p, nom = sNom, bas = sBas, rang = 0, sous = "Banni de ta villa", banni = true }     -- en haut
                elseif p:GetFriendStatus() == "friend" then
                    t[#t + 1] = { ply = p, nom = sNom, bas = sBas, rang = 1, sous = "Ami Steam", ami = true }
                end
            end
        end
    end
    table.sort(t, function(a, b)
        if a.rang ~= b.rang then return a.rang < b.rang end
        return a.bas < b.bas
    end)
    return t
end

Q.Invitables = Invitables

-- Vide et remplit une liste sans perdre le défilement
local function Remplir(vListe, f)
    local iPos = vListe:GetVBar():GetScroll()
    vListe:Clear()
    f()
    if iPos > 0 then
        timer.Simple(0, function()
            if IsValid(vListe) then vListe:GetVBar():SetScroll(iPos) end
        end)
    end
end

------------------------------------------------------------------------ villas (32 bits)
-- Réglage de l'accès : deux boutons, et le mot de passe. Renvoie sa hauteur et de quoi le mettre à jour.
local function BlocAcces(vParent, x, y, w, vMenu)
    local iH, iE = SUI.R(2.4), SUI.R(0.5)
    local w2, wOk = math.floor((w - iE) / 2), SUI.R(8)
    local vMdp, vOk, tVu, bSaisir
    local function Afficher()
        local bCle = bSaisir or tVu.mode == Q.MOTDEPASSE
        vMenu.vPublic:SetStyle(bCle and "ghost" or "success")
        vMenu.vCle:SetStyle(bCle and "success" or "ghost")
        vMdp:SetVisible(bCle)
        vOk:SetVisible(bCle)
    end
    vMenu.vPublic = Bouton(vParent, "Tout le monde", "ghost", x, y, w2, iH, function()
        bSaisir = false
        Afficher()
        Q.VillaAcces(Q.PUBLIC)
    end)
    vMenu.vCle = Bouton(vParent, "Mot de passe", "ghost", x + w2 + iE, y, w2, iH, function()
        bSaisir = true
        Afficher()
    end)
    vMdp = vParent:Add("SUI.Entry")
    vMdp:SetPlaceholder("Mot de passe")
    vMdp:SetMaxLength(Q.Config.Villa.MdpMax)
    vMdp:SetPos(x, y + iH + iE)
    vMdp:SetSize(w - wOk - iE, iH)
    local function Valider() Q.VillaAcces(Q.MOTDEPASSE, vMdp:GetValue()) end
    vMdp.OnEnter = Valider
    vOk = Bouton(vParent, "Enregistrer", "ghost", x + w - wOk, y + iH + iE, wOk, iH, Valider)
    return iH * 2 + iE, function(t)
        if not tVu or tVu.mdp ~= t.mdp then vMdp:SetValue(t.mdp) end
        if t.mode == Q.MOTDEPASSE then bSaisir = false end
        tVu = t
        Afficher()
    end
end

local function Refus(vMenu, vWin)
    function vMenu:Refus(s) SUI.Toast(vWin, s, 4, C.Red) end
end

function Q.MenuVillas()
    local i = Q.VillaInfos
    local l = i and Q.Lieu(i.lieu)
    if not l or not Kit() then return end
    local bMienne = i.mienne ~= nil
    local vMenu, vWin, y0 = Fenetre(bMienne and 62 or 38, 38, l.nom,
        bMienne and "Entre chez toi, ou rejoins une villa ouverte." or "Rejoins une villa ouverte.")
    vMenu.sVue = "entree"
    Refus(vMenu, vWin)
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()
    local wG = bMienne and SUI.R(24) or 0
    local ply = LocalPlayer()

    local MajAcces, vMoi, vEntrer
    if bMienne then
        vMoi = SUI.Container(vWin)
        vMoi:SetPos(iM, y0)
        vMoi:SetSize(wG, SUI.R(4.2))
        Ligne(vMoi, wG, SUI.R(4.2), ply:SteamID64(), "Ta villa", Q.VillaFin(i.mienne.fin))
        Titre(vWin, "Qui peut entrer", iM, y0 + SUI.R(5.5))
        local _
        _, MajAcces = BlocAcces(vWin, iM, y0 + SUI.R(7.5), wG, vMenu)
        vEntrer = Bouton(vWin, "Entrer dans ma villa", "accent", iM, H - SUI.R(4.2), wG, SUI.R(2.8), function() Q.VillaEntrer(0) end)
    end

    -- louer, ou prolonger : un deuxième clic confirme avant de payer
    local vLouer, fSur = nil, 0
    if Q.VillaLocation() then
        vLouer = Bouton(vWin, "", bMienne and "ghost" or "accent", iM, H - SUI.R(bMienne and 7.6 or 4.2), bMienne and wG or W - iM * 2, SUI.R(2.8), function()
            if fSur > RealTime() then fSur = 0 Q.VillaLouer() else fSur = RealTime() + 4 end
        end)
        function vLouer:Maj()
            local o = Q.VillaLocation()
            if not o then self:SetVisible(false) return end
            self:SetEnabled(o.manque == "")
            self:SetLabel(o.manque ~= "" and "Il te manque " .. o.manque or fSur > RealTime() and "Payer " .. o.prix .. " ?"
                or (bMienne and "Prolonger de " or "Louer une villa ") .. o.jours .. " jours : " .. o.prix)
        end
        vLouer:Maj()
    end
    if vLouer and not bMienne then H = H - SUI.R(4.2) end         -- la liste s'arrête au-dessus du bouton

    -- essai gratuit, une seule fois ; en cours, le même bouton y retourne
    local vEssai
    if not bMienne and (i.essai or i.minutes > 0) then
        vEssai = Bouton(vWin, "", "success", iM, H - SUI.R(vLouer and 3.4 or 4.2), W - iM * 2, SUI.R(2.8), function()
            if Q.VillaInfos.essai then Q.VillaEntrer(0) else Q.VillaEssayer() end
        end)
        function vEssai:Maj()
            local k = Q.VillaInfos
            self:SetVisible(k.essai ~= nil or k.minutes > 0)
            self:SetLabel(k.essai and "Retourner dans la villa (essai : " .. Q.VillaReste(k.essai) .. ")" or "Essayer " .. k.minutes .. " minutes, seul et une seule fois")
        end
        vEssai:Maj()
        H = H - SUI.R(vLouer and 3.4 or 4.2)
    end

    local x = bMienne and iM * 2 + wG or iM
    local w = W - x - iM
    Titre(vWin, "Villas ouvertes", x, y0)
    local yL = y0 + SUI.R(2)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(x, yL)
    vListe:SetSize(w, H - yL - SUI.R(1.4))
    local vVide = SUI.EmptyPanel(vWin, "users", "Aucune villa ouverte", "Dès qu'un propriétaire entre chez lui, sa villa apparaît ici.")
    vVide:SetPos(x, yL)
    vVide:SetSize(w, H - yL - SUI.R(1.4))

    local iH, iB = SUI.R(4), SUI.R(7.4)
    local iOuvert, vChamp                      -- villa dont on tape le mot de passe
    function vMenu:Rafraichir()
        local t = Q.VillaInfos
        if bMienne ~= (t.mienne ~= nil) then Q.MenuVillas() return end   -- vient de louer, ou location finie
        if MajAcces and t.mienne then MajAcces(t.mienne) end
        -- pendant la frappe, la liste attend : la refaire effacerait le texte
        if IsValid(vChamp) and vChamp:HasFocus() and vChamp:GetValue() ~= "" then return end
        vVide:SetVisible(#t.villas == 0)
        Remplir(vListe, function()
            local iLarge = w - SUI.R(0.8)
            for _, s in ipairs(t.villas) do
                local bSuper = LocalPlayer():IsSuperAdmin()
                local bPlein, bSaisie = s.n >= l.places and not bSuper, iOuvert == s.id and s.mdp
                local v = vListe:AddRow("DPanel", iH, SUI.R(0.45))
                v:SetWide(iLarge)
                v.iDroite = iB + SUI.R(0.8)
                local sSous, cSous = "Mot de passe", C.Gold
                if s.essai then sSous = "À l'essai"
                elseif s.invite then sSous, cSous = "Tu es invité", C.Green
                elseif s.publique then sSous, cSous = "Ouverte à tous", C.Green
                elseif not s.mdp then sSous = bSuper and "Mot de passe, pas pour toi (superadmin)" or "Mot de passe déjà donné" end
                Ligne(v, iLarge, iH, s.sid, "Villa de " .. s.nom, sSous .. " · " .. s.n .. "/" .. l.places, cSous)
                local vB = Bouton(v, bPlein and "Pleine" or bSaisie and "Annuler" or "Rejoindre", bSaisie and "ghost" or "success",
                    iLarge - iB - SUI.R(0.6), math.Round((iH - SUI.R(2.3)) / 2), iB, SUI.R(2.3), function()
                        if not s.mdp then Q.VillaEntrer(s.id) return end
                        iOuvert = not bSaisie and s.id or nil
                        vChamp = nil
                        timer.Simple(0, function() if IsValid(vMenu) then vMenu:Rafraichir() end end)
                    end)
                vB:SetEnabled(not bPlein)
                if bSaisie and not bPlein then
                    local vL = vListe:AddRow("DPanel", SUI.R(2.5), SUI.R(0.6))
                    vL:SetWide(iLarge)
                    function vL:Paint() end
                    vChamp = vL:Add("SUI.Entry")
                    vChamp:SetPlaceholder("Mot de passe")
                    vChamp:SetMaxLength(Q.Config.Villa.MdpMax)
                    vChamp:SetSize(iLarge - iB - SUI.R(1.2), SUI.R(2.4))
                    local vC = vChamp
                    local function Valider() Q.VillaEntrer(s.id, vC:GetValue()) end
                    vChamp.OnEnter = Valider
                    Bouton(vL, "Entrer", "accent", iLarge - iB - SUI.R(0.6), 0, iB, SUI.R(2.4), Valider)
                    vChamp:RequestFocus()
                end
            end
        end)
    end
    local fSuite = RealTime() + 3
    function vMenu:OnThink()
        if vLouer then vLouer:Maj() end
        if vEssai then vEssai:Maj() end
        if RealTime() < fSuite then return end
        fSuite = RealTime() + 3
        Q.VillaDemander()
    end
    vMenu:Rafraichir()
end

------------------------------------------------------------------------ fenêtre de l'intérieur
function Q.MenuInterieur()
    local t = Q.Etat
    local l = t and Q.Lieu(t.lieu)
    if not l or not Kit() then return end
    local bMoi = t.bMoi and not t.essai          -- pendant l'essai d'une villa : rien à gérer, il est tout seul
    local vMenu, vWin, y0 = Fenetre(bMoi and 62 or 32, 42, t.bMoi and Q.Dire(l, "Ton QG", "Ta villa") or (Q.Dire(l, "QG de ", "Villa de ") .. t.nom),
        Q.Dire(l, l.nom, t.essai and "Encore " .. Q.VillaReste(t.essai) .. " d'essai, tout seul" or t.mode == Q.PUBLIC and "Ouverte à tous" or "Fermée par un mot de passe"))
    Refus(vMenu, vWin)
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()
    local wG = bMoi and math.Round((W - iM * 3) * 0.46) or (W - iM * 2)     -- colonne des présents
    local iBas = SUI.R(5.2)                                                  -- bandeau des boutons
    local iH, iB = SUI.R(3.5), SUI.R(2.2)

    -- Présents
    local vTitre = Titre(vWin, "", iM, y0)
    local vPresents = vWin:Add("SUI.Scroll")
    vPresents:SetPos(iM, y0 + SUI.R(2))
    vPresents:SetSize(wG, H - y0 - SUI.R(2) - iBas)

    local function ListePresents()
        local e = Q.Etat
        if not e then return end
        vTitre:SetText("À l'intérieur : " .. e.n .. "/" .. l.places)
        vTitre:SizeToContents()
        Remplir(vPresents, function()
            local iLarge = wG - SUI.R(0.8)
            for _, m in ipairs(e.membres) do
                local p = m.ply
                if IsValid(p) then
                    local v = vPresents:AddRow("DPanel", iH, SUI.R(0.45))
                    v:SetWide(iLarge)
                    local sSid = p:SteamID64()
                    local bProprio = sSid == e.proprio
                    local bSortir = bMoi and not bProprio and not m.staff
                    local bBan = bSortir and l.villa
                    v.iDroite = bSortir and (iB * (bBan and 2 or 1) + SUI.R(bBan and 1 or 0.6)) or 0
                    Ligne(v, iLarge, iH, sSid, p:Nick(), m.staff and "Staff" or (bProprio and "Propriétaire" or Q.Dire(l, "Invité", "Visiteur")),
                        bProprio and C.Acc1 or nil)
                    if bSortir then
                        local vB = Bouton(v, "", "close", iLarge - iB - SUI.R(0.6), math.Round((iH - iB) / 2), iB, iB, function()
                            Q.Envoyer(Q.ACT_EXPULSER, function() net.WriteEntity(p) end)
                        end)
                        vB:SetIcon("x")
                        vB:SetTooltip("Faire sortir")
                    end
                    if bBan then
                        local vB = Bouton(v, "", "close", iLarge - iB * 2 - SUI.R(1), math.Round((iH - iB) / 2), iB, iB, function()
                            Q.Envoyer(Q.ACT_BANNIR, function() net.WriteEntity(p) end)
                        end)
                        vB:SetIcon("lock")
                        vB:SetTooltip("Bannir jusqu'à la fermeture de la villa")
                    end
                end
            end
        end)
    end

    -- Invitations (propriétaire seulement)
    local ListeInvites, MajAcces
    if bMoi then
        local xD = iM * 2 + wG
        local wD = W - xD - iM
        if l.villa then
            Titre(vWin, "Qui peut entrer", xD, y0)
            local h
            h, MajAcces = BlocAcces(vWin, xD, y0 + SUI.R(2), wD, vMenu)
            y0 = y0 + h + SUI.R(3.2)
        end
        Titre(vWin, "Inviter un ami Steam", xD, y0)
        local vCherche = vWin:Add("SUI.Entry")
        vCherche:SetPlaceholder("Chercher un ami")
        vCherche:SetIcon("search")
        vCherche:SetMaxLength(32)
        vCherche:SetPos(xD, y0 + SUI.R(2))
        vCherche:SetSize(wD, SUI.R(2.5))

        local yL = y0 + SUI.R(5)
        local vJoueurs = vWin:Add("SUI.Scroll")
        vJoueurs:SetPos(xD, yL)
        vJoueurs:SetSize(wD, H - yL - iBas)
        local vVide = SUI.EmptyPanel(vWin, "search", "Personne", "Aucun ami Steam connecté à inviter.")
        vVide:SetPos(xD, yL)
        vVide:SetSize(wD, H - yL - iBas)

        local wB = SUI.R(6.4)
        ListeInvites = function()
            local e = Q.Etat
            if not e then return end
            local tJ = Invitables(vCherche:GetValue())
            vVide:SetVisible(#tJ == 0)
            Remplir(vJoueurs, function()
                local iLarge = wD - SUI.R(0.8)
                for _, r in ipairs(tJ) do
                    local v = vJoueurs:AddRow("DPanel", iH, SUI.R(0.45))
                    v:SetWide(iLarge)
                    v.iDroite = wB + SUI.R(0.6)
                    local sSid = r.ply:SteamID64()
                    Ligne(v, iLarge, iH, sSid, r.nom, r.sous, r.banni and C.Red or r.ami and C.Green or nil)
                    local bDeja, bBanni = e.invites[sSid] == true, e.bannis[sSid] == true
                    local vB = Bouton(v, bBanni and "Débannir" or bDeja and "Invité" or "Inviter", (bDeja or bBanni) and "ghost" or "success", iLarge - wB - SUI.R(0.6),
                        math.Round((iH - iB) / 2), wB, iB, function()
                            Q.Envoyer(bBanni and Q.ACT_DEBANNIR or Q.ACT_INVITER, function() net.WriteEntity(r.ply) end)
                        end)
                    vB:SetEnabled(bBanni or not bDeja)
                end
            end)
        end
        function vCherche:OnChange() ListeInvites() end
    end

    -- Boutons du bas
    local yB, hB = H - SUI.R(3.9), SUI.R(2.6)
    local sFermer = Q.Dire(l, "Fermer le QG", "Fermer la villa")
    local vSortir = Bouton(vWin, Q.Dire(l, "Sortir du QG", "Sortir de la villa"), "accent", iM, yB, bMoi and SUI.R(l.villa and 19 or 12) or wG, hB, function()
        Q.Envoyer(Q.ACT_SORTIR)
        vMenu:Close()
    end)
    vSortir:SetIcon("back")
    if bMoi then
        -- Deux clics : tout le monde sort
        local w = SUI.R(17)
        local vFermer = Bouton(vWin, sFermer, "danger", W - iM - w, yB, w, hB)
        function vFermer:DoClick()
            if (self.fConfirme or 0) > CurTime() then
                Q.Envoyer(Q.ACT_FERMER)
                vMenu:Close()
                return
            end
            self.fConfirme = CurTime() + 3
            self:SetLabel("Faire sortir tout le monde ?")
            timer.Simple(3, function()
                if IsValid(self) then self:SetLabel(sFermer) end
            end)
        end
    end

    function vMenu:Rafraichir()
        ListePresents()
        if bMoi and l.villa then vSortir:SetLabel(#Q.Etat.membres > 1 and "Sortir (tout le monde sort)" or "Sortir de la villa") end
        if ListeInvites then ListeInvites() end
        if MajAcces and Q.Etat then MajAcces(Q.Etat) end
    end
    vMenu:Rafraichir()
end

