-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/cl_hud.lua
--[[
    Sunset EasyRP - PlateUp
    HUD (cuisiniers uniquement), style « Épuré » du serveur (13/12/2026) : pas de boîte,
    textes contourés, trait de couleur et touches dessinées (outils Sunset.Epure de la lib),
    rangé avec les autres affichages (E.Pile) :
      - bas centre : objet tenu, appareil visé, actions possibles (touche + action)
      - haut gauche : plat du jour + commandes prises (PlateUp.DrawOrdersPanel)
      - aide en haut à droite pendant HelpDuration s (5 min) à la prise du métier
        (revient avec !cuisine), avec le conseil « prochaine étape » déduit de l'objet tenu
      - réticule : point + anneau, anneau accentué quand l'appareil visé est utilisable
      (pas de halo : la bibliothèque halo recopie tout l'écran à chaque image -> image
      fantôme décalée et chute de FPS)
    Tout est en Lua (par-frame) selon la convention Sunset.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local T = PlateUp.Colors
local Items = PlateUp.Items

local cCross = Color(255, 255, 255, 130)

-- Outils Sunset.Epure de la lib, pris à la première image (la lib peut se charger après ce fichier)
local E

-- ---------------------------------------------------------------------------
--  Cible visée (même trace que le SWEP)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : PlateUp_HUD = 175 Ko/s de dechets dans la capture du 28/10, alors
-- que l'admin n'etait pas cuisinier : findTarget tourne a chaque image pour TOUT le monde
-- (plat dresse a manger vise) et recreait 2 tables de trace, 2 tables de resultat et
-- 2 Vector de boite. Memes traces, mais tables reutilisees (champ output du moteur).
local tTrLine = { mask = MASK_SOLID }
local tTrHull = { mask = MASK_SOLID, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) }
local tTrRes = {}
tTrLine.output = tTrRes
tTrHull.output = tTrRes

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : PlateUp_HUD encore 122 Ko/s. Le bout de la trace
-- (vStart + vise * distance) est calcule dans un Vector reutilise : meme produit puis meme addition
-- composante par composante (l'addition ne depend pas de l'ordre), et le moteur copie start / endpos.
-- 2 Vector de moins par recherche.
local vTrEnd = Vector(0, 0, 0)
local function finTrace(ply, vStart)
    vTrEnd:Set(ply:GetAimVector())
    vTrEnd:Mul(C.UseDistance)
    vTrEnd:Add(vStart)
    return vTrEnd
end

local function findTarget(ply)
    local vStart = ply:EyePos()
    local vEnd = finTrace(ply, vStart)
    tTrLine.start, tTrLine.endpos, tTrLine.filter = vStart, vEnd, ply
    tTrRes.Entity = nil -- jamais l'entite d'une trace precedente
    local tr = util.TraceLine(tTrLine)
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    tTrHull.start, tTrHull.endpos, tTrHull.filter = vStart, vEnd, ply
    tTrRes.Entity = nil
    tr = util.TraceHull(tTrHull)
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    return nil
end

-- SUNSET PERF 30/10/2026 : ce HUD tourne a chaque image chez TOUS les joueurs, partout sur la carte,
-- et findTarget lance 2 traces meme a l'autre bout de la ville, loin de tout objet PlateUp. Une trace
-- de C.UseDistance ne peut toucher un objet PlateUp que s'il est a moins de C.UseDistance + son rayon de
-- l'oeil. 4 fois par seconde, on regarde s'il y en a un a cette distance + MARGE_PROCHE ; sinon
-- findTarget n'est pas appele (il ne pouvait rien trouver). Le test est refait tout de suite si l'oeil
-- a bouge de plus de MARGE_PROCHE / 2 depuis (vehicule rapide, teleport) ou si un objet PlateUp
-- apparait : entre deux tests, rien ne peut entrer a portee sans etre deja dans la marge.
-- Meme cible, meme HUD.
local MARGE_PROCHE = 1000
local DEPLACEMENT_MAX2 = (MARGE_PROCHE / 2) ^ 2
local tObjetsPlatup = setmetatable({}, { __mode = "k" })
local bProche, fProchainTest = true, 0
local vDernierOeil = Vector(0, 0, 0)
-- classe "platup_*" : connue des la creation (contrairement aux variables reseau) ; PlatupKind est
-- verifie au test (l'arme platup_hands n'en a pas et n'est jamais visee)
local function suivre(e)
    if string.find(e:GetClass(), "^platup_") then tObjetsPlatup[e] = true fProchainTest = 0 end
end
for _, e in ipairs(ents.GetAll()) do suivre(e) end -- lua refresh
hook.Add("OnEntityCreated", "PlateUp_HUD_Objets", suivre)
local function procheDePlatup(ply)
    local vOeil = ply:EyePos()
    local t = RealTime()
    if t < fProchainTest and vOeil:DistToSqr(vDernierOeil) < DEPLACEMENT_MAX2 then return bProche end
    fProchainTest = t + 0.25
    vDernierOeil:Set(vOeil)
    bProche = false
    for e in pairs(tObjetsPlatup) do
        if IsValid(e) then
            if e.PlatupKind then
                local r = C.UseDistance + e:BoundingRadius() + MARGE_PROCHE
                if e:GetPos():DistToSqr(vOeil) < r * r then bProche = true break end
            end
        else
            tObjetsPlatup[e] = nil
        end
    end
    return bProche
end

-- Joueur visé (donner un plat dressé)
local function findPlayerTarget(ply)
    local vStart = ply:EyePos()
    tTrLine.start, tTrLine.endpos, tTrLine.filter = vStart, finTrace(ply, vStart), ply
    tTrRes.Entity = nil
    local tr = util.TraceLine(tTrLine)
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:Alive() then return tr.Entity end
    return nil
end

local tKindNames = {
    provider = "Caisse", counter = "Plan de travail", hob = "Plaque de cuisson", oven = "Four",
    sink = "Évier", platestack = "Pile d'assiettes", bin = "Poubelle", table = "Table", customer = "Client", board = "Menu du jour",
}

-- ---------------------------------------------------------------------------
--  Conseil « prochaine étape » déduit des règles de l'objet tenu (sh_items)
-- ---------------------------------------------------------------------------
local tPlaceNames = { hob = "la plaque de cuisson", oven = "le four", any = "la plaque ou le four" }
local tAddCache = {}

-- Objets sur lesquels on peut poser l'objet tenu (règles `add` des autres objets)
local function addTargets(sId)
    local t = tAddCache[sId]
    if t then return t end
    t = {}
    for id, d in pairs(Items) do
        if d.add and d.add[sId] and id ~= sId then t[#t + 1] = d.name end
    end
    table.sort(t)
    tAddCache[sId] = t
    return t
end

local function nextStep(hand)
    if not hand then
        return "Quand un « ! » apparaît au-dessus d'une table, clic gauche dessus pour prendre la commande. Les ingrédients sont dans les caisses."
    end
    local d = Items[hand.id]
    if not d then return nil end
    if hand.plated then return "Servez-le au client qui l'a commandé : clic gauche sur le client (ou sur sa table). Clic gauche sur un joueur : vous le lui donnez. Touche E maintenue : vous le mangez." end
    if d.isDirtyPlate then return "Déposez-la dans l'évier (clic gauche), puis lavez : clic droit maintenu sur l'évier." end
    if d.isPlate then return "Rangez-la sur la pile d'assiettes, ou posez-la sur un plat prêt pour le dresser." end
    if d.act then return "Posez sur un plan de travail, puis clic droit maintenu : " .. string.lower(d.act.verb or "préparer") .. "." end
    if d.cook then return "Posez sur " .. (tPlaceNames[d.cook.on] or tPlaceNames.any) .. " : la cuisson démarre toute seule. Reprenez-le avant qu'il brûle." end
    if d.portion then
        if d.portion.needsPlate then
            return "Posez sur un plan de travail, prenez une assiette, puis clic droit maintenu dessus pour servir une portion."
        end
        return "Posez sur un plan de travail, puis clic droit maintenu pour couper une part."
    end
    if d.fill then return "Remplissez d'eau : clic gauche sur l'évier." end
    if d.plate or d.plateable then return "Dressez sur une assiette : clic gauche sur la pile d'assiettes." end
    local t = addTargets(hand.id)
    if #t > 0 then
        return "À poser sur : " .. table.concat(t, ", ", 1, math.min(#t, 3)) .. (#t > 3 and "..." or "") .. " (clic gauche sur l'objet posé)."
    end
    return nil
end

-- ---------------------------------------------------------------------------
--  Aide au démarrage (haut droite)
-- ---------------------------------------------------------------------------
local fHelpUntil = 0
local tHelp = {
    { side = "left",  key = "Clic gauche", txt = "Prendre, poser, dresser, servir, prendre la commande, ramasser" },
    { side = "right", key = "Clic droit",  txt = "Maintenir : découper, pétrir, laver, servir une portion" },
    { side = nil,     key = "E",    txt = "Manger : E sur un plat dressé posé, ou maintenir avec le plat en main" },
    { side = "left",  key = "Clic gauche", txt = "Sur un joueur, plat en main : le lui donner (il le mange avec E)" },
    { side = nil,     key = "R",    txt = "Livre de recettes : le plat du jour, étape par étape" },
}
local sHelpFoot = "Le conseil en bas de l'écran indique quoi faire ensuite.  ·  !cuisine pour revoir cette aide"

net.Receive("PlateUp_Help", function()
    fHelpUntil = CurTime() + (C.HelpDuration or 60)
end)

local function drawHelp(sHint)
    local fLeft = fHelpUntil - CurTime()
    if fLeft <= 0 then return end
    local fA = math.Clamp(fLeft / 1.5, 0, 1) -- fondu de sortie

    local U = E.U
    local pPetit, pTitre = Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 16)
    local hTitre, hCmd, hLigne = U(22), U(24), U(18)

    local iKeyW, iTxtW = 0, 0
    for _, l in ipairs(tHelp) do
        iKeyW = math.max(iKeyW, E.LargeurTouche(l.key, 12))
        iTxtW = math.max(iTxtW, (E.Largeur(l.txt, pPetit)))
    end
    local iMaxW = iKeyW + U(8) + iTxtW
    local tFoot = PlateUp.WrapText(sHelpFoot, pPetit, iMaxW)
    local tHint = sHint and PlateUp.WrapText(sHint, pPetit, iMaxW) or nil
    local h = hTitre + #tHelp * hCmd + U(4) + #tFoot * hLigne
    if tHint then h = h + U(6) + hLigne + #tHint * hLigne end

    -- en haut à droite, sous le logo du serveur
    local x, y = ScrW() - U(25) - iMaxW, math.max(U(90), math.floor(ScrH() * 0.095))
    E.Trait(x - U(12), y + U(2), h - U(4), T.acc1, fA)

    local tw = E.Texte("COMMENT JOUER", pPetit, x, y + hTitre / 2, T.acc1, nil, nil, fA)
    E.Texte("Mains de cuisinier", pTitre, x + tw + U(9), y + hTitre / 2, E.cTexte, nil, nil, fA)
    local ly = y + hTitre
    for _, l in ipairs(tHelp) do
        E.Touche(x, ly + hCmd / 2, l.key, 12, fA)
        E.Texte(l.txt, pPetit, x + iKeyW + U(8), ly + hCmd / 2, E.cTexte, nil, nil, fA)
        ly = ly + hCmd
    end
    ly = ly + U(4)
    for _, s in ipairs(tFoot) do
        E.Texte(s, pPetit, x, ly + hLigne / 2, E.cGris, nil, nil, fA)
        ly = ly + hLigne
    end
    -- conseil « prochaine étape » selon l'objet tenu
    if tHint then
        ly = ly + U(6)
        E.Texte("PROCHAINE ÉTAPE", pPetit, x, ly + hLigne / 2, T.acc1, nil, nil, fA)
        ly = ly + hLigne
        for _, s in ipairs(tHint) do
            E.Texte(s, pPetit, x, ly + hLigne / 2, E.cTexte, nil, nil, fA)
            ly = ly + hLigne
        end
    end
end

-- ---------------------------------------------------------------------------
--  Réticule
-- ---------------------------------------------------------------------------
local function drawCrosshair(bAny, bOk)
    local cx, cy = math.floor(ScrW() / 2), math.floor(ScrH() / 2)
    local c = bOk and T.acc1 or (bAny and T.muted or cCross)
    surface.SetDrawColor(c)
    surface.DrawRect(cx - 1, cy - 1, 3, 3)
    surface.DrawCircle(cx, cy, bAny and 9 or 6, c)
end

-- ---------------------------------------------------------------------------
--  HUD principal
-- ---------------------------------------------------------------------------
hook.Add("HUDPaint", "PlateUp_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if IsValid(PlateUp.BookFrame) then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local bCook = PlateUp.CanCook(ply)
    local hand = PlateUp.GetHand(ply)
    local entAim = procheDePlatup(ply) and findTarget(ply) or nil
    -- plat dressé posé sur l'appareil visé : n'importe qui peut le manger (touche E)
    local slotDish = nil
    if entAim and entAim.PlatupKind ~= "customer" and entAim.PlatupKind ~= "table" and not (entAim.GetFire and entAim:GetFire()) then
        local it = PlateUp.GetEntItem(entAim)
        if it and it.plated then slotDish = it end
    end
    -- non-cuisinier : rien du tout, sauf un plat à manger (posé devant lui, ou en main
    -- s'il l'a reçu du cuisinier) : petite carte « Touche E : manger »
    local fEatNow = ply:GetNWFloat("pu_eatprog", 0)
    if not bCook and not (hand and hand.plated) and not slotDish and fEatNow <= 0 then return end

    local wep = ply:GetActiveWeapon()
    local bHands = bCook and IsValid(wep) and wep:GetClass() == "platup_hands"
    local ent = bCook and entAim or nil
    local plyTarget = (bHands and hand and hand.plated) and findPlayerTarget(ply) or nil

    -- panneau « Comment jouer » (déclenché par le serveur à la prise du métier / !cuisine),
    -- visible même sans les mains équipées, avec le conseil « prochaine étape »
    if bCook then drawHelp(nextStep(hand)) end

    if not hand and not bHands and not ent and not slotDish and fEatNow <= 0 then return end

    -- lignes d'action
    local tLines = {}
    local bTargetOk = false
    if ent and C.RequireHands and not bHands then
        tLines[#tLines + 1] = { key = "Mains", label = "Équipez les mains de cuisinier pour utiliser la cuisine", ok = false }
    elseif ent then
        local use = PlateUp.ResolveUse(ply, ent, hand)
        if use and use.label and use.label ~= "" then
            tLines[#tLines + 1] = { key = "Clic gauche", side = "left", label = use.label, ok = use.ok ~= false }
            if use.ok ~= false then bTargetOk = true end
        end
        local act = PlateUp.ResolveAct(ply, ent, hand)
        if act and act.label and act.label ~= "" then
            tLines[#tLines + 1] = { key = "Clic droit", side = "right", label = act.label .. (act.ok ~= false and "  (maintenir)" or ""), ok = act.ok ~= false }
            if act.ok ~= false then bTargetOk = true end
        end
    end

    -- plat dressé en main + joueur visé : on peut le lui donner
    if IsValid(plyTarget) then
        tLines[#tLines + 1] = { key = "Clic gauche", side = "left", label = "Donner : " .. PlateUp.ItemName(hand) .. " à " .. plyTarget:Nick(), ok = true }
        bTargetOk = true
    end

    -- plat dressé en main (cuisinier ou non) : touche E maintenue pour le manger ;
    -- plat dressé posé sur l'appareil visé : touche E pour le manger (n'importe qui)
    if hand and hand.plated then
        local fEat = ply:GetNWFloat("pu_eatprog", 0)
        tLines[#tLines + 1] = { key = "E", label = "Manger le plat  (maintenir)" .. (fEat > 0 and ("  " .. math.floor(fEat * 100) .. " %") or ""), ok = true }
    elseif slotDish or fEatNow > 0 then
        tLines[#tLines + 1] = { key = "E", label = (fEatNow > 0 and ("Miam...  " .. math.floor(fEatNow * 100) .. " %") or ("Manger : " .. PlateUp.ItemName(slotDish))), ok = true }
    end

    -- bloc du bas de l'écran : objet tenu, appareil visé, puis une ligne par action
    -- (rangé au-dessus du grade et du conteneur : E.Pile, zone "bc", 5 = mains du cuisinier)
    local U = E.U
    local pTitre, pPetit, pLigne = Sunset:CreateFont("Bold", 16), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local sTitle = hand and ((bCook and "Mains : " or "Vous tenez : ") .. PlateUp.ItemName(hand)) or (bCook and "Mains vides" or (slotDish and ("Plat : " .. PlateUp.ItemName(slotDish)) or "Bon appétit"))
    local sEntName = entAim and (tKindNames[entAim.PlatupKind] or entAim.PrintName or "") or nil

    local iMaxW = (E.Largeur(sTitle, pTitre))
    if sEntName then iMaxW = math.max(iMaxW, (E.Largeur(sEntName, pPetit))) end
    local iKeyW = 0
    for _, l in ipairs(tLines) do iKeyW = math.max(iKeyW, E.LargeurTouche(l.key, 12)) end
    for _, l in ipairs(tLines) do iMaxW = math.max(iMaxW, iKeyW + U(8) + (E.Largeur(l.label, pLigne))) end

    local hTitre, hNom, hLigne = U(24), U(18), U(25)
    local h = hTitre + (sEntName and hNom or 0) + #tLines * hLigne
    local x = math.floor((ScrW() - iMaxW - U(12)) / 2)
    local y = E.Pile("bc", "cuisine", 5, h)

    E.Trait(x, y + U(2), h - U(4), T.acc1)
    local tx = x + U(12)
    E.Texte(sTitle, pTitre, tx, y + hTitre / 2, hand and E.cTexte or E.cGris)
    local ly = y + hTitre
    if sEntName then
        E.Texte(sEntName, pPetit, tx, ly + hNom / 2 - U(2), T.acc1)
        ly = ly + hNom
    end
    for _, l in ipairs(tLines) do
        E.Touche(tx, ly + hLigne / 2, l.key, 12, l.ok and 1 or 0.6)
        E.Texte(l.label, pLigne, tx + iKeyW + U(8), ly + hLigne / 2, l.ok and E.cTexte or E.cGris, nil, nil, l.ok and 1 or 0.8)
        ly = ly + hLigne
    end

    if bHands then
        drawCrosshair(ent ~= nil or plyTarget ~= nil, bTargetOk)

        -- plat du jour + commandes prises (coin haut GAUCHE)
        local d = PlateUp.GetDishOfDay()
        if d then PlateUp.DrawOrdersPanel(ply, d) end
    end
end)

-- ---------------------------------------------------------------------------
--  Panneau haut gauche : plat du jour et liste des commandes dont on a pris note
-- ---------------------------------------------------------------------------
local tOrdersCache, fOrdersAt = {}, 0

-- Commandes en attente, regroupées par table (numérotées par ordre de création)
local function collectOrders(ply)
    if fOrdersAt > CurTime() then return tOrdersCache end
    fOrdersAt = CurTime() + 0.5
    local tTables = {}
    for _, e in ipairs(ents.FindByClass("platup_table*")) do
        if IsValid(e) and e.PlatupKind == "table" then tTables[#tTables + 1] = e end
    end
    table.sort(tTables, function(a, b) return a:EntIndex() < b:EntIndex() end)
    local tIndex = {}
    for i, t in ipairs(tTables) do tIndex[t] = i end

    local fMaxD = (C.CookNearbyDistance or 2500) ^ 2
    local vPos = ply:GetPos()
    local tGroups = {}
    for _, c in ipairs(ents.FindByClass("platup_customer")) do
        if IsValid(c) and c:GetCState() == 3 and c:GetPos():DistToSqr(vPos) < fMaxD then
            local tbl = c:GetTableEnt()
            local iNum = IsValid(tbl) and tIndex[tbl] or 0
            local o = PlateUp.OrderFromString(c:GetOrderStr())
            if o then
                tGroups[iNum] = tGroups[iNum] or { num = iNum, orders = {}, p0 = c:GetP0(), p1 = c:GetP1() }
                table.insert(tGroups[iNum].orders, PlateUp.OrderName(o))
            end
        end
    end
    local t = {}
    for _, g in pairs(tGroups) do t[#t + 1] = g end
    table.sort(t, function(a, b) return a.num < b.num end)
    tOrdersCache = t
    return t
end

function PlateUp.DrawOrdersPanel(ply, d)
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local U = E.U
    local tGroups = collectOrders(ply)

    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hCmd, hLigne = U(22), U(24), U(20)

    local iLines = 0
    for _, g in ipairs(tGroups) do iLines = iLines + #g.orders end
    local h = hTitre + hCmd + hLigne + #tGroups * hLigne + iLines * hLigne

    -- rangé avec les autres affichages du haut gauche (E.Pile, 5 = récapitulatif du métier)
    local x = U(25)
    local y = E.Pile("hg", "cuisine", 5, h)
    local xT = x + E.Trait(x, y + U(2), h - U(4), T.acc1) + U(9)

    -- plat du jour, et la touche du livre de recettes
    local cy = y + hTitre / 2
    local tw = E.Texte("PLAT DU JOUR", pPetit, xT, cy, T.acc1)
    E.Texte(d.name, pTitre, xT + tw + U(9), cy, E.cTexte)
    cy = y + hTitre + hCmd / 2
    local kw = E.Touche(xT, cy, "R", 12)
    E.Texte("Livre de recettes", pPetit, xT + kw + U(8), cy, E.cGris)

    -- commandes prises, par table, avec la patience restante
    local ly = y + hTitre + hCmd
    tw = E.Texte("COMMANDES", pPetit, xT, ly + hLigne / 2, T.acc1)
    if iLines == 0 then
        E.Texte("aucune pour l'instant", pPetit, xT + tw + U(9), ly + hLigne / 2, E.cGris)
        return
    end
    ly = ly + hLigne

    for _, g in ipairs(tGroups) do
        local my = ly + hLigne / 2
        local gw = E.Texte(g.num > 0 and ("Table " .. g.num) or "Table", pPetit, xT, my, E.cGris)
        if g.p1 > g.p0 then
            local fFrac = math.Clamp((g.p1 - CurTime()) / (g.p1 - g.p0), 0, 1)
            local bh = math.max(3, U(4))
            E.Barre(xT + gw + U(10), my - bh / 2, U(60), bh, fFrac, fFrac > 0.5 and E.cVert or (fFrac > 0.25 and E.cAmbre or E.cRouge))
        end
        ly = ly + hLigne
        for _, s in ipairs(g.orders) do
            E.Texte("• " .. s, pVal, xT + U(6), ly + hLigne / 2, E.cTexte)
            ly = ly + hLigne
        end
    end
end

