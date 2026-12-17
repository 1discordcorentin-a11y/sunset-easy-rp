-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_jeux.lua
--[[
    Villa sur l'île : menu des jeux (seul, défi, mise) et écran de jeu commun.
    Chaque jeu donne dans V.JeuxCl[<jeu>] : Vue(T, n) caméra ; Tete(T, n) textes ; Penser(T, n) ; Clic, Lacher, Molette, Touche ; Dessiner(T, t).
    n = 1 ou 2 si je joue, rien si je regarde.
]]
local V = SunsetVilla
local UI = V.UI
V.JeuxCl = {}
local OMBRE = Color(0, 0, 0, 150)

function V.EnvoyerJeu(id, ordre, v)
    net.Start("SunsetVilla.Jeu")
    net.WriteString(id)
    net.WriteString(ordre)
    net.WriteType(v)
    net.SendToServer()
end

-- Mon numéro dans la partie
function V.MonNumero(T)
    local moi = LocalPlayer():UserID()
    return T and (T.j[1].uid == moi and 1 or T.deux and T.j[2].uid == moi and 2) or nil
end

local function argent(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or UI.Nombre(n) .. " €" end

-- ------------------------------------------------------------ menu : seul, ou défier quelqu'un du groupe
function V.Menus.jeu(id)
    local moi, autres = LocalPlayer(), {}
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= moi and V.Groupe(ply) == V.Groupe(moi) and V.DansZone(ply) then autres[#autres + 1] = ply end
    end
    local riche = moi.canAfford ~= nil
    local lignes = math.min(4, #autres)
    local f = UI.Fenetre(V.Jeux[id].nom, 470, 122 + (lignes > 0 and 74 + lignes * 40 or 28))
    local mise = 0
    UI.Poser(UI.Bouton(f, "Jouer seul", function() V.EnvoyerJeu(id, "seul") f:Remove() end, true), 20, 58, 430, 40)
    f.Dessin = function(_, l)
        draw.SimpleText(lignes > 0 and "Défier quelqu'un du groupe" .. (riche and ", avec une mise chacun" or "") or "Personne d'autre du groupe n'est dans la villa pour un défi.", "SunsetVilla.MPetit", UI.U(20), UI.U(120), UI.GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if lignes == 0 then return end
    if riche then
        for i, m in ipairs(V.Mises) do
            UI.Poser(UI.Bouton(f, m == 0 and "Sans" or UI.Nombre(m), function() mise = m end, function() return mise == m end), 20 + (i - 1) * 72, 136, 68, 34)
        end
    end
    local p = UI.Poser(vgui.Create("DScrollPanel", f), 20, 178, 430, lignes * 40)
    for _, ply in ipairs(autres) do
        local b = UI.Bouton(p, UI.Couper(ply:Nick(), "SunsetVilla.MMoyen", UI.U(380)), function()
            if IsValid(ply) then V.EnvoyerJeu(id, "defier", { uid = ply:UserID(), mise = mise }) end
            f:Remove()
        end)
        b:Dock(TOP)
        b:SetTall(UI.U(35))
        b:DockMargin(0, 0, 0, UI.U(5))
    end
end

function V.Menus.defi(D)
    local f = UI.Fenetre(V.Jeux[D.id].nom, 420, 150)
    f.Dessin = function(_, l)
        draw.SimpleText(UI.Couper(D.nom .. " te défie" .. (D.mise > 0 and " pour " .. argent(D.mise) or "") .. ".", "SunsetVilla.MMoyen", l - UI.U(40)), "SunsetVilla.MMoyen", UI.U(20), UI.U(68), UI.OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    UI.Poser(UI.Bouton(f, D.mise > 0 and "Accepter (" .. argent(D.mise) .. ")" or "Accepter", function() V.EnvoyerJeu(D.id, "accepter") f:Remove() end, true), 20, 94, 246, 38)
    UI.Poser(UI.Bouton(f, "Refuser", function() V.EnvoyerJeu(D.id, "refuser") f:Remove() end), 274, 94, 126, 38)
end

-- ------------------------------------------------------------ écran de jeu : caméra fixe, souris libre
local ecran
function V.EnJeu() return IsValid(ecran) and ecran.id or nil end
function V.TexteJeu(txt, police, x, y, c, a) draw.SimpleTextOutlined(txt, "SunsetVilla.M" .. police, x, y, c or UI.CLAIR, a or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE) end

local function quitter()
    if IsValid(ecran) then ecran:Remove() end
end
V.QuitterJeu = quitter

function V.Menus.jouer(id)
    UI.Fermer()
    quitter()
    UI.Polices()
    local J = V.JeuxCl[id]
    local p = vgui.Create("EditablePanel")
    ecran = p
    p.id = id
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:SetCursor("blank")
    if J.Ouvrir then J.Ouvrir() end
    local pos, regard, fov, abandon, vu
    local debut = RealTime()

    function p:Partie()
        local T = V.PartieDe(id)
        return T, V.MonNumero(T)
    end
    function p:Think()
        local T, n = self:Partie()
        if T then vu = true end
        local d = V.Decor()
        if not d or not LocalPlayer():Alive() or not V.DansZone(LocalPlayer()) or (T and not n) or (not T and (vu or RealTime() - debut > 3)) then return quitter() end
        if not T then return end
        if abandon and not input.IsKeyDown(KEY_X) then abandon = nil end
        if abandon and RealTime() - abandon > 1 then
            abandon = nil
            V.EnvoyerJeu(id, "abandonner")
            return quitter()
        end
        if J.Penser then J.Penser(T, n) end
    end
    function p:Paint(l, h)
        local T, n = self:Partie()
        if not T or not n then return end
        J.Tete(T, n, l, h)
        if T.phase == "fini" then
            local txt = T.gagnant and (T.gagnant == n and "Gagné !" or "Perdu") or T.deux and "Égalité" or "Terminé"
            V.TexteJeu(txt, "Geant", l / 2, h * .3, T.gagnant == n and UI.OR or UI.CLAIR)
            if T.gagnant == n and T.mise > 0 then V.TexteJeu("+ " .. argent(T.mise), "Titre", l / 2, h * .3 + UI.U(42), UI.OR) end
        end
        V.TexteJeu(abandon and "Abandon..." or (T.deux and "E : quitter l'écran     X maintenu : abandonner" or "E : arrêter"), "Petit", l / 2, h - UI.U(24), UI.GRIS)
    end
    function p:OnKeyCodePressed(k)
        local T, n = self:Partie()
        if k == KEY_E or k == KEY_ESCAPE then
            if T and not T.deux then V.EnvoyerJeu(id, "abandonner") end
            return quitter()
        end
        if k == KEY_X then abandon = RealTime() end
        if T and n and J.Touche then J.Touche(T, n, k) end
    end
    function p:OnMousePressed(b) local T, n = self:Partie() if T and n and J.Clic then J.Clic(T, n, b) end end
    function p:OnMouseReleased(b) local T, n = self:Partie() if T and n and J.Lacher then J.Lacher(T, n, b) end end
    function p:OnMouseWheeled(s) local T, n = self:Partie() if T and n and J.Molette then J.Molette(T, n, s) end return true end
    -- Caméra du jeu, dans le repère de la villa, avec un mouvement doux
    function p:Vue()
        local T, n = self:Partie()
        if not T or not n then return end
        local a, b, c, vite = J.Vue(T, n) -- vite : rapidité du mouvement de caméra
        if not pos then pos, regard, fov = a, b, c end
        local k = math.min(1, FrameTime() * (vite or 7))
        pos, regard, fov = pos + (a - pos) * k, regard + (b - regard) * k, fov + (c - fov) * k
        return pos, (regard - pos):Angle(), fov
    end
end

hook.Add("OnPauseMenuShow", "SunsetVilla.Jeux", function()
    if not IsValid(ecran) then return end
    quitter()
    return false
end)

hook.Add("CalcView", "SunsetVilla.Jeux", function()
    local d = IsValid(ecran) and V.Decor()
    if not d then return end
    local pos, ang, fov = ecran:Vue()
    if pos then return { origin = d:GetPos() + pos, angles = ang, fov = fov, znear = 2, drawviewer = false } end
end)
hook.Add("PreDrawViewModel", "SunsetVilla.Jeux", function() if IsValid(ecran) then return true end end)
hook.Add("HUDShouldDraw", "SunsetVilla.Jeux", function(n) if IsValid(ecran) and (n == "CHudCrosshair" or n == "CHudWeaponSelection") then return false end end)

-- Souris libre, bloquée au milieu : déplacement depuis la dernière image
function V.Souris()
    if not IsValid(ecran) or not system.HasFocus() then return 0, 0 end
    local x, y = ScrW() / 2, ScrH() / 2
    local a, b = input.GetCursorPos()
    input.SetCursorPos(x, y)
    if not ecran.souris then ecran.souris = true return 0, 0 end
    return a - math.floor(x), b - math.floor(y)
end

-- ------------------------------------------------------------ pour ceux qui regardent : une ligne près du jeu
hook.Add("HUDPaint", "SunsetVilla.Jeux", function()
    local d = V.Decor()
    if not d or IsValid(ecran) then return end
    local p, pris = EyePos() - d:GetPos(), false
    for id, J in pairs(V.Jeux) do
        local T = V.PartieDe(id)
        if T and not pris and p:DistToSqr(J.c) < 40000 and V.JeuxCl[id].Resume then
            pris = true
            UI.Polices()
            V.TexteJeu(V.JeuxCl[id].Resume(T) .. (T.mise > 0 and "     Mise : " .. argent(T.mise) or ""), "Petit", ScrW() / 2, UI.U(30))
        end
    end
end)

function V.Son(nom, p, vol, hauteur)
    local d = V.Decor()
    if d then sound.Play("sunset_villa/" .. nom .. ".wav", d:GetPos() + p, 68, hauteur or 100, vol or 1) end
end

function V.DessinerJeux(t, o)
    local x, y, z = V.Dessin.Oeil()
    for id, J in pairs(V.Jeux) do
        if z > 184 and (x - J.c.x) ^ 2 + (y - J.c.y) ^ 2 < 490000 then V.JeuxCl[id].Dessiner(V.PartieDe(id), t, o) end
    end
end

