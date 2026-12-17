-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_hud.lua
--[[
    QG : affichage en jeu, au style Épuré (outils Sunset.Epure de la librairie).
      - dans le monde : le nom du QG au-dessus de l'entrée, « Sortie » au point d'arrivée ;
      - sous le viseur : la touche E quand on est à portée ;
      - en haut à gauche, dans un QG : à qui il est et combien on est ;
      - après une invitation : la direction de l'entrée, jusqu'à ce qu'on entre.
]]--

local Q = SunsetQG
local C = Q.Config

local DIST_PANNEAU = 500 * 500

Q.Guide = nil       -- { lieu, nom, fin } : invitation à suivre

-- Le menu ne propose que les amis Steam. Revérifié ici : avec un jeu trafiqué, on ne peut toujours pas déranger un inconnu.
net.Receive("SunsetQG:Invite", function()
    local p, l, sNom = net.ReadEntity(), Q.Lieu(net.ReadUInt(8)), net.ReadString()
    if not l or not IsValid(p) or not p:IsPlayer() or p:GetFriendStatus() ~= "friend" then return end
    Q.Guide = { lieu = l.id, nom = sNom, fin = CurTime() + C.InvitationDuree }
    notification.AddLegacy(sNom .. Q.Dire(l, " t'invite dans son QG (" .. l.nom .. "). Va à l'entrée et appuie sur E.",
        " t'invite dans sa villa. Va à l'entrée des villas et appuie sur E."), NOTIFY_HINT, 5)
    surface.PlaySound("buttons/blip1.wav")
end)

-- La villa où se trouve cette position, session ou pas
function Q.VillaA(v)
    for _, l in ipairs(Q.Lieux) do
        if l.villa and l.arrivee and Q.DansLieu(l, v) then return l end
    end
end

------------------------------------------------------------------------ points proches (4 fois par seconde)
local tPanneaux = {}        -- { pos, titre, sous }
local tAction               -- { texte } sous le viseur

local function Chercher()
    tPanneaux, tAction = {}, nil
    local ply = LocalPlayer()
    if not IsValid(ply) or not Q.Lieux[1] then return end
    local v = ply:GetPos()
    local iSession = Q.SessionDe(ply)
    local bLibre = ply:Alive() and not ply:InVehicle()

    if iSession ~= 0 then
        local l = Q.Etat and Q.Lieu(Q.Etat.lieu)
        if not l or not l.arrivee then return end
        tPanneaux[1] = { pos = l.arrivee, titre = "Sortie", sous = "E" }
        if bLibre and Q.APortee(ply, l.arrivee) then tAction = Q.Dire(l, "Sortir ou gérer le QG", "Sortir ou gérer la villa") end
        return
    end

    -- dans la villa sans session (staff en noclip, superadmin qui aménage) : la sortie marche quand même
    local lVilla = Q.VillaA(v)
    if lVilla then
        tPanneaux[1] = { pos = lVilla.arrivee, titre = "Sortie", sous = "E" }
        if bLibre and Q.APortee(ply, lVilla.arrivee) then tAction = "Sortir de la villa" end
        return
    end

    -- l'entrée des villas a son propre écran : pas de texte en plus, sauf si l'objet n'est pas là
    local bObjet = ents.FindByClass("sunset_villa_entree")[1] ~= nil
    for _, l in ipairs(Q.Lieux) do
        if Q.Pret(l) and not (l.villa and bObjet) then
            for _, e in ipairs(l.entrees) do
                if v:DistToSqr(e.pos) < DIST_PANNEAU then
                    tPanneaux[#tPanneaux + 1] = { pos = e.pos, titre = l.nom, sous = "E pour entrer" }
                end
            end
        end
    end
    if bLibre then
        local l = Q.EntreeProche(ply)
        if l then tAction = Q.Dire(l, "Entrer : " .. l.nom, "Choisir une villa") end
    end

    if Q.Guide and (Q.Guide.fin < CurTime() or not Q.Lieu(Q.Guide.lieu)) then Q.Guide = nil end
end
timer.Create("SunsetQG:Points", 0.25, 0, Chercher)
Q.Chercher = Chercher

hook.Add("SunsetQG.Change", "SunsetQG:HUD", function(iSession)
    if iSession ~= 0 then Q.Guide = nil end
    Chercher()
end)

------------------------------------------------------------------------ panneaux dans le monde
local cBlanc, cAmbre, cOmbre = Color(238, 240, 255), Color(255, 177, 85), Color(0, 0, 0, 200)
local vHaut = Vector(0, 0, 66)

hook.Add("PostDrawTranslucentRenderables", "SunsetQG", function(bProfondeur, bCiel)
    if bProfondeur or bCiel or not tPanneaux[1] then return end
    local vOeil = EyePos()
    local sTitre, sSous = Sunset:Font3D2D("Bold", 60), Sunset:Font3D2D("Bold", 34)
    for _, p in ipairs(tPanneaux) do
        -- toujours tourné vers le joueur
        local v = p.pos + vHaut
        local iYaw = math.deg(math.atan2(vOeil.y - v.y, vOeil.x - v.x))
        cam.Start3D2D(v, Angle(0, iYaw + 90, 90), 0.1)
            draw.SimpleText(p.titre, sTitre, 3, 4, cOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.titre, sTitre, 0, 0, cBlanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.sous, sSous, 2, 51, cOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.sous, sSous, 0, 48, cAmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end)

------------------------------------------------------------------------ à l'écran
local E

-- [E] Entrer : Planque du port
local function DessinerAction()
    local sPolice = Sunset:CreateFont("Bold", 16)
    local wT = E.LargeurTouche("E")
    local w = wT + E.U(8) + E.Largeur(tAction, sPolice)
    local x, y = math.Round((ScrW() - w) / 2), math.floor(ScrH() * 0.62)
    E.Touche(x, y, "E")
    E.Texte(tAction, sPolice, x + wT + E.U(8), y, E.cTexte)
end

-- | QG de Maxime                3/8
-- | /qg pour inviter
local function DessinerBandeau(t, l)
    local h = E.U(42)
    local x, y = E.U(25), E.Pile("hg", "qg", 7, h)
    local w = E.Trait(x, y, h, E.cAmbre)
    local sGras, sPetit = Sunset:CreateFont("Bold", 17), Sunset:CreateFont("Bold", 14)
    local xT = x + w + E.U(9)
    local sA, sDe = Q.Dire(l, "Ton QG", "Ta villa"), Q.Dire(l, "QG de ", "Villa de ")
    local wTitre = E.Texte(t.bMoi and sA or (sDe .. t.nom), sGras, xT, y + E.U(10), E.cTexte)
    E.Texte(t.n .. "/" .. l.places, sGras, xT + wTitre + E.U(8), y + E.U(10), E.cAmbre)
    local sBas = Q.Dire(l, "/qg", "/mavilla") .. (t.bMoi and not t.essai and " pour inviter ou sortir" or " pour sortir")
    if t.essai then sBas = "Essai : encore " .. Q.VillaReste(t.essai) .. ", " .. sBas end
    E.Texte(sBas, sPetit, xT, y + E.U(31), E.cGris)
end

-- Direction de l'entrée la plus proche du QG où on est invité
local function DessinerGuide(G)
    local l = Q.Lieu(G.lieu)
    if not l or not l.entrees[1] then return end
    local v = LocalPlayer():GetPos()
    local ePres, fPres
    for _, e in ipairs(l.entrees) do
        local d = v:DistToSqr(e.pos)
        if not fPres or d < fPres then ePres, fPres = e, d end
    end
    if fPres < (l.villa and 260 or 160) ^ 2 then return end        -- arrivé : l'entrée se voit
    local p = (ePres.pos + vHaut):ToScreen()
    if not p.visible then return end
    local m = E.U(90)
    local x, y = math.Clamp(p.x, m, ScrW() - m), math.Clamp(p.y, m, ScrH() - m)
    E.Texte(Q.Dire(l, "QG de ", "Villa de ") .. G.nom, Sunset:CreateFont("Bold", 15), x, y, E.cTexte, TEXT_ALIGN_CENTER)
    -- 1 unité = 1,905 cm (règle de Source)
    E.Texte(math.Round(math.sqrt(fPres) * 0.01905) .. " m", Sunset:CreateFont("Bold", 13), x, y + E.U(18), E.cAmbre, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "SunsetQG", function()
    local t, G = Q.Etat, Q.Guide
    if not tAction and not t and not G then return end
    E = E or (Sunset and Sunset.Epure)
    if not E or not LocalPlayer():Alive() then return end
    if t then
        local l = Q.Lieu(t.lieu)
        if l then DessinerBandeau(t, l) end
    elseif G then
        DessinerGuide(G)
    end
    if tAction and not IsValid(Q.vMenu) then DessinerAction() end
end)

