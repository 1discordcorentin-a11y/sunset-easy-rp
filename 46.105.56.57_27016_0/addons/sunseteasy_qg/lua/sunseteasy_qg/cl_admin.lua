-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_admin.lua
--[[
    QG : placement par un superadmin (/qgadmin ou sunset_qg_admin).
    À gauche la liste des QG, à droite ses réglages. Les points se posent à la position du joueur.
    « Voir la zone » dessine le cylindre de l'intérieur et les entrées dans le monde.
]]--

local Q = SunsetQG
local SUI, C

local iChoisi                   -- id du QG ouvert dans le menu
local bZone = false

local function Op(sOp, iLieu, sTexte, n)
    Q.Envoyer(Q.ACT_ADMIN, function()
        net.WriteString(sOp)
        net.WriteUInt(iLieu or 0, 8)
        net.WriteString(sTexte or "")
        net.WriteInt(n or 0, 16)
    end)
end

local function Remplir(vD, l, W)
    local y, iH, iE = 0, SUI.R(2.4), SUI.R(0.7)

    local function Etiquette(s, c)
        local v = SUI.Label(vD, s, "Medium", 0.8, c or C.Muted)
        v:SetPos(0, y)
        y = y + SUI.R(1.5)
    end
    local function Bouton(s, sStyle, x, w, f)
        local v = vD:Add("SUI.Button")
        v:SetLabel(s)
        v:SetStyle(sStyle)
        v:SetFontSize(0.8)
        v:SetPos(x, y)
        v:SetSize(w, iH)
        v.DoClick = f
        return v
    end
    -- Champ enregistré avec Entrée ou le bouton OK
    local function Champ(s, sValeur, sOp, x, w, bNombre)
        local v = SUI.Label(vD, s, "Medium", 0.8, C.Muted)
        v:SetPos(x, y)
        local vE = vD:Add("SUI.Entry")
        vE:SetPos(x, y + SUI.R(1.5))
        vE:SetSize(w - SUI.R(3.4), iH)
        vE:SetMaxLength(bNombre and 5 or 60)
        vE:SetNumeric(bNombre == true)
        vE:SetValue(sValeur)
        local function Valider()
            if bNombre then Op(sOp, l.id, "", math.Clamp(tonumber(vE:GetValue()) or 0, 0, 30000)) else Op(sOp, l.id, vE:GetValue()) end
        end
        vE.OnEnter = Valider
        local vOk = vD:Add("SUI.Button")
        vOk:SetLabel("OK")
        vOk:SetStyle("ghost")
        vOk:SetFontSize(0.8)
        vOk:SetPos(x + w - SUI.R(3), y + SUI.R(1.5))
        vOk:SetSize(SUI.R(3), iH)
        vOk.DoClick = Valider
    end

    Champ("Nom", l.nom, "nom", 0, W)
    y = y + SUI.R(4.6)
    local w3 = math.floor((W - iE * 2) / 3)
    Champ(l.villa and "Places par villa" or "Places", tostring(l.places), "places", 0, w3, true)
    if not l.villa then
        Champ("Rayon de l'intérieur", tostring(l.rayon), "rayon", w3 + iE, w3, true)
        Champ("Hauteur", tostring(l.hauteur), "hauteur", (w3 + iE) * 2, w3, true)
    end
    y = y + SUI.R(4.9)

    -- villas : l'arrivée vient de l'addon sunseteasy_villa, il n'y a que l'entrée à poser
    if l.villa then
        Etiquette(l.arrivee and "Intérieur : réglé tout seul" or "Intérieur : la villa n'est pas prévue sur cette map (addon sunseteasy_villa).", l.arrivee and C.Green or C.Red)
        if l.arrivee then Bouton("Aller dans la villa", "ghost", 0, SUI.R(14), function() Op("aller_dedans", l.id) end) end
    else
        Etiquette(l.arrivee and "Intérieur : posé" or "Intérieur : place-toi là où les joueurs arrivent, puis clique.", l.arrivee and C.Green or C.Gold)
        Bouton(l.arrivee and "Déplacer l'arrivée ici" or "Arrivée ici", l.arrivee and "ghost" or "accent", 0, SUI.R(14), function() Op("arrivee", l.id) end)
        if l.arrivee then
            Bouton("Aller à l'intérieur", "ghost", SUI.R(14) + iE, SUI.R(11), function() Op("aller_dedans", l.id) end)
            local vZ = Bouton(bZone and "Cacher la zone" or "Voir la zone", "ghost", SUI.R(25) + iE * 2, SUI.R(9), function(self)
                bZone = not bZone
                self:SetLabel(bZone and "Cacher la zone" or "Voir la zone")
            end)
        end
    end
    y = y + iH + SUI.R(1.2)

    Etiquette(#l.entrees > 0 and ("Entrées : " .. #l.entrees) or Q.Dire(l,
        "Entrées : mets-toi devant la porte en la regardant, puis clique.", "Entrée : l'objet se pose 2 m devant toi, là où tu regardes."), #l.entrees > 0 and C.Green or C.Gold)
    Bouton(Q.Dire(l, "Ajouter une entrée ici", "Poser l'objet devant moi"), #l.entrees > 0 and "ghost" or "accent", 0, SUI.R(14), function() Op("entree", l.id) end)
    y = y + iH + SUI.R(0.5)

    local iBas = vD:GetTall() - iH
    local vListe = vD:Add("SUI.Scroll")
    vListe:SetPos(0, y)
    vListe:SetSize(W, iBas - y - SUI.R(0.8))
    local v0 = LocalPlayer():GetPos()
    for i, e in ipairs(l.entrees) do
        local v = vListe:AddRow("DPanel", SUI.R(2.6), SUI.R(0.35))
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.RowO, C.StrokeO)
            draw.SimpleText(("Entrée %d, à %d m d'ici"):format(i, math.Round(v0:Distance(e.pos) * 0.01905)), SUI.Font("SemiBold", 0.82),
                SUI.R(0.9), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        for k, b in ipairs({ { "Retirer", "danger", "retirer_entree" }, { "Y aller", "ghost", "aller_entree" } }) do
            local vB = v:Add("SUI.Button")
            vB:SetLabel(b[1])
            vB:SetStyle(b[2])
            vB:SetFontSize(0.76)
            vB:SetSize(SUI.R(5.6), SUI.R(1.9))
            vB:SetPos(W - SUI.R(1.2) - k * SUI.R(6), SUI.R(0.35))
            function vB:DoClick() Op(b[3], l.id, "", i) end
        end
    end

    y = iBas
    local sSupprimer = Q.Dire(l, "Supprimer ce QG", "Retirer les villas")
    local vS = Bouton(sSupprimer, "danger", W - SUI.R(16), SUI.R(16))
    function vS:DoClick()
        if (self.fConfirme or 0) > CurTime() then iChoisi = nil Op("supprimer", l.id) return end
        self.fConfirme = CurTime() + 3
        self:SetLabel("Cliquer encore pour supprimer")
        timer.Simple(3, function() if IsValid(self) then self:SetLabel(sSupprimer) end end)
    end
end

function Q.MenuAdmin()
    if not LocalPlayer():IsSuperAdmin() then return end
    SUI = SunsetUI
    if not SUI or not SUI.CreateMenu then return end
    C = SUI.Col
    if IsValid(Q.vAdmin) then Q.vAdmin:Remove() end

    local vMenu, vWin = SUI.CreateMenu({ w = 64, h = 44, bNotice = false })
    Q.vAdmin = vMenu
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()

    local vTitre = SUI.Label(vWin, "Placement des QG", "Bold", 1.35, C.Txt)
    vTitre:SetPos(iM, SUI.R(1.5))
    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(W - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end

    local y, wG = SUI.R(5), SUI.R(18)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(wG, H - y - SUI.R(7.6))
    local vNouveau = vWin:Add("SUI.Button")
    vNouveau:SetLabel("Nouveau QG")
    vNouveau:SetStyle("accent")
    vNouveau:SetFontSize(0.85)
    vNouveau:SetPos(iM, H - SUI.R(4))
    vNouveau:SetSize(wG, SUI.R(2.4))
    function vNouveau:DoClick()
        iChoisi = "nouveau"
        Op("creer", 0, "Nouveau QG")
    end
    local vVillas = vWin:Add("SUI.Button")
    vVillas:SetLabel("Ajouter les villas")
    vVillas:SetStyle("ghost")
    vVillas:SetFontSize(0.85)
    vVillas:SetPos(iM, H - SUI.R(6.9))
    vVillas:SetSize(wG, SUI.R(2.4))
    function vVillas:DoClick()
        iChoisi = "nouveau"
        Op("creer_villa", 0)
    end

    local vDetail
    local xD = iM * 2 + wG
    local wD = W - xD - iM

    function vMenu:Rafraichir()
        local bVillas = false
        for _, l in ipairs(Q.Lieux) do bVillas = bVillas or l.villa == true end
        vVillas:SetVisible(not bVillas)
        if iChoisi == "nouveau" then iChoisi = Q.Lieux[#Q.Lieux] and Q.Lieux[#Q.Lieux].id end
        if not iChoisi or not Q.Lieu(iChoisi) then iChoisi = Q.Lieux[1] and Q.Lieux[1].id end

        vListe:Clear()
        for _, l in ipairs(Q.Lieux) do
            local v = vListe:AddRow("SUI.Button", SUI.R(2.7), SUI.R(0.4))
            v:SetLabel(l.nom .. (Q.Pret(l) and "" or " (à finir)"))
            v:SetStyle(l.id == iChoisi and "success" or "ghost")
            v:SetAlign(TEXT_ALIGN_LEFT)
            v:SetFontSize(0.85)
            function v:DoClick()
                iChoisi = l.id
                -- pas dans le clic lui-même : la liste (et ce bouton) est refaite
                timer.Simple(0, function() if IsValid(vMenu) then vMenu:Rafraichir() end end)
            end
        end

        if IsValid(vDetail) then vDetail:Remove() end
        local l = iChoisi and Q.Lieu(iChoisi)
        if l then
            vDetail = SUI.Container(vWin)
        else
            vDetail = SUI.EmptyPanel(vWin, "flag", "Aucun QG sur cette map", "Clique sur « Nouveau QG » pour commencer.")
        end
        vDetail:SetPos(xD, y)
        vDetail:SetSize(wD, H - y - SUI.R(1.6))
        if l then Remplir(vDetail, l, wD) end
    end
    vMenu:Rafraichir()
end
concommand.Add("sunset_qg_admin", Q.MenuAdmin)

hook.Add("SunsetQG.Lieux", "SunsetQG:Admin", function()
    if IsValid(Q.vAdmin) then Q.vAdmin:Rafraichir() end
end)

------------------------------------------------------------------------ zone dans le monde
local cZone, cEntree = Color(255, 177, 85), Color(46, 230, 168)
hook.Add("PostDrawTranslucentRenderables", "SunsetQG:Zone", function(bProfondeur, bCiel)
    if not bZone or bProfondeur or bCiel or not LocalPlayer():IsSuperAdmin() then return end
    for _, l in ipairs(Q.Lieux) do
        local a = not l.villa and l.arrivee
        if a then
            local vP1, vP2
            for i = 0, 24 do
                local f = math.rad(i * 15)
                local x, y = a.x + math.cos(f) * l.rayon, a.y + math.sin(f) * l.rayon
                local v1, v2 = Vector(x, y, a.z + 2), Vector(x, y, a.z + l.hauteur)
                if vP1 then
                    render.DrawLine(vP1, v1, cZone, true)
                    render.DrawLine(vP2, v2, cZone, true)
                end
                render.DrawLine(v1, v2, cZone, true)
                vP1, vP2 = v1, v2
            end
        end
        for _, e in ipairs(l.entrees) do
            render.DrawLine(e.pos, e.pos + Vector(0, 0, 80), cEntree, false)
        end
    end
end)

