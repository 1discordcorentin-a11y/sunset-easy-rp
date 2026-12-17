-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/sunseteasy_easybuild/sh_geometrie.lua
--[[
    Sunset EasyRP - EASY BUILD : calcul de la plaque (partage)

    Une plaque est une boite de 3 unites d'epaisseur (comme models/hunter/plates/plate2x2.mdl).
    Repere local : X = largeur (TailleX), Y = longueur (TailleY), Z = epaisseur.
    Le centre de l'entite est au milieu de la plaque ; les points d'aimant sont pris
    sur son plan du milieu : 4 coins, 4 milieux des bords, le centre, puis les bords eux-memes.

    Le joueur pose deux coins opposes A et B. Le plan de la plaque depend de la forme :
      Mur   : plan vertical ; sa direction suit A -> point vise, arrondie a 45 degres.
      Sol   : plan horizontal a la hauteur de A ; bords alignes sur la grille (R : 45 degres).
      Rampe : pente a 45 degres dans la direction ou l'on regarde (montee ou descente).
    La grille d'angles part de ce qu'on vise au 1er point : plaque Easy Build, mur de la map,
    prop, sinon les axes de la map.
]]--

SunsetEB = SunsetEB or {}
local EB = SunsetEB

EB.CLASSE    = "sunset_easybuild"
EB.MODELE    = "models/hunter/plates/plate2x2.mdl"
EB.BASE      = 94.9       -- cote du modele plate2x2 (la texture s'y repete 2 fois)
EB.CASE      = 47.45      -- une case = une plaque 1x1
EB.EPAISSEUR = 3

EB.MUR, EB.SOL, EB.RAMPE = 1, 2, 3
EB.NomsFormes = { "Mur", "Sol", "Rampe" }

local HAUT = Vector(0, 0, 1)
local mathAbs, mathClamp, mathRound = math.abs, math.Clamp, math.Round

function EB.Dir(lacet)
    local r = math.rad(lacet)
    return Vector(math.cos(r), math.sin(r), 0)
end

function EB.Lacet(v)
    return math.deg(math.atan2(v.y, v.x))
end

-- Angle arrondi au multiple de "pas" le plus proche, en comptant a partir de "base"
function EB.Arrondir(a, base, pas)
    return base + mathRound(math.NormalizeAngle(a - base) / pas) * pas
end

function EB.Borner(n)
    n = tonumber(n) or 0
    if n ~= n then n = 0 end
    return mathClamp(n, EB.Config.TailleMin, EB.Config.TailleMax)
end

-- Centre, axes (X, Y, Z) et tailles d'une plaque posee
function EB.Repere(ent)
    local ang = ent:GetAngles()
    return ent:GetPos(), ang:Forward(), -ang:Right(), ang:Up(),
        EB.Borner(ent.GetTailleX and ent:GetTailleX()), EB.Borner(ent.GetTailleY and ent:GetTailleY())
end

-- Points d'aimant (coins, milieux, centre) et bords d'une plaque
function EB.Points(ent)
    local c, ex, ey, _, sx, sy = EB.Repere(ent)
    local hx, hy = ex * (sx / 2), ey * (sy / 2)
    local tPts = {}
    for i = -1, 1 do
        for j = -1, 1 do
            tPts[#tPts + 1] = c + hx * i + hy * j
        end
    end
    local p1, p2, p3, p4 = c - hx - hy, c + hx - hy, c + hx + hy, c - hx + hy
    return tPts, { { p1, p2 }, { p2, p3 }, { p3, p4 }, { p4, p1 } }
end

-- Point d'un segment [P0, P1] le plus proche d'un rayon (S, v), v unitaire.
-- grille > 0 : le point glisse par pas de "grille" depuis P0.
-- Renvoie le point, sa distance le long du rayon et son ecart au rayon.
function EB.PlusProcheSegment(S, v, P0, P1, grille)
    local u = P1 - P0
    local w0 = P0 - S
    local a, b, d, e = u:Dot(u), u:Dot(v), u:Dot(w0), v:Dot(w0)
    local den = a - b * b
    local s = 0
    if a > 1e-6 and mathAbs(den) > 1e-6 then s = (b * e - d) / den end
    s = mathClamp(s, 0, 1)
    if grille and grille > 0 and a > 1e-6 then
        local L = math.sqrt(a)
        s = mathClamp(mathRound(s * L / grille) * grille / L, 0, 1)
    end
    local p = P0 + u * s
    local t = (p - S):Dot(v)
    return p, t, (S + v * t):Distance(p)
end

-- Aimant : le point de plaque le plus proche du rayon. Les coins / milieux / centre passent
-- avant les bords. tMax = distance du point vise (rien au-dela : pas d'aimant a travers un mur).
function EB.Aimanter(S, v, tMax, grille)
    local cfg = EB.Config
    local rMax = cfg.Aimant + tMax * 0.02
    local vBoite = Vector(rMax, rMax, rMax)
    local pMeilleur, eMeilleur, sMeilleur
    for _, ent in ipairs(ents.FindAlongRay(S, S + v * (tMax + rMax), -vBoite, vBoite)) do
        if IsValid(ent) and ent:GetClass() == EB.CLASSE then
            local tPts, tBords = EB.Points(ent)
            for _, p in ipairs(tPts) do
                local t = (p - S):Dot(v)
                if t > 0 and t <= tMax + rMax then
                    local r = cfg.Aimant + t * 0.02
                    local d = (S + v * t):Distance(p)
                    if d < r and (not sMeilleur or d / r < sMeilleur) then
                        pMeilleur, eMeilleur, sMeilleur = p, ent, d / r
                    end
                end
            end
            for _, bord in ipairs(tBords) do
                local p, t, d = EB.PlusProcheSegment(S, v, bord[1], bord[2], grille)
                if t > 0 and t <= tMax + rMax then
                    local r = (cfg.Aimant + t * 0.02) * 0.6
                    if d < r and (not sMeilleur or 1 + d / r < sMeilleur) then
                        pMeilleur, eMeilleur, sMeilleur = p, ent, 1 + d / r
                    end
                end
            end
        end
    end
    return pMeilleur, eMeilleur
end

-- Ce que vise le joueur : rayon, point touche, aimant (sauf bSansAimant : Alt tenu ou case decochee)
function EB.Viser(ply, grille, bSansAimant)
    local S, v = ply:GetShootPos(), ply:GetAimVector()
    local tr = util.TraceLine({
        start = S,
        endpos = S + v * EB.Config.Portee,
        filter = ply,
        mask = MASK_SOLID,
    })
    local vise = { S = S, v = v, tr = tr }
    if tr.Hit and not tr.HitSky then
        vise.H, vise.tH = tr.HitPos, tr.Fraction * EB.Config.Portee
    end
    if bSansAimant then return vise end
    local pA, eA = EB.Aimanter(S, v, vise.tH or EB.Config.Portee, grille)
    if pA then
        vise.H, vise.tH, vise.aimant, vise.entAimant = pA, (pA - S):Dot(v), true, eA
    end
    return vise
end

-- Grille d'angles (lacet de depart) selon ce qui est vise au 1er point
function EB.LacetDeBase(vise)
    local ent = vise.entAimant
    if not IsValid(ent) and IsValid(vise.tr.Entity) then ent = vise.tr.Entity end
    if IsValid(ent) and ent:GetClass() == EB.CLASSE then
        local _, ex, ey, ez = EB.Repere(ent)
        local meilleur, l = ex, ex:Length2D()
        if ey:Length2D() > l + 0.01 then meilleur, l = ey, ey:Length2D() end
        if ez:Length2D() > l + 0.01 then meilleur = ez end
        return EB.Lacet(meilleur)
    end
    local tr = vise.tr
    if not vise.aimant and tr.HitWorld and mathAbs(tr.HitNormal.z) < 0.7 then
        return EB.Lacet(tr.HitNormal)
    end
    if IsValid(ent) and not ent:IsPlayer() then return ent:GetAngles().y end
    return 0
end

-- Grille d'angles du dessin : celle de ce qui est vise au 1er point, tournee de 45 degres
-- avec R (toutes les formes). Les plaques suivent cette grille de 90 en 90 degres.
local function Grille(psi, diag) return psi + (diag and 45 or 0) end

-- Etat du dessin au 1er point
function EB.NouvelEtat(vise, ply, diag)
    local psi = EB.LacetDeBase(vise)
    return {
        A = vise.H,
        psi = psi,
        -- direction du mur avant tout mouvement : face au joueur
        theta = EB.Arrondir(ply:EyeAngles().y + 90, Grille(psi, diag), 90),
    }
end

-- Rampe : la direction de la grille la plus proche de la vue (a l'horizontale)
local function SensRampe(base, v)
    local vh = Vector(v.x, v.y, 0)
    local g, gd
    for k = 0, 3 do
        local c = EB.Dir(base + k * 90)
        local d = c:Dot(vh)
        if not gd or d > gd then g, gd = c, d end
    end
    return g
end

local function Intersection(S, v, P, n)
    local den = v:Dot(n)
    if mathAbs(den) < 1e-4 then return end
    local t = (P - S):Dot(n) / den
    if t <= 0 or t > EB.Config.Portee then return end
    return S + v * t, t
end

-- Point B dans le plan (P, n) : point aimante projete, sinon le rayon coupe le plan
-- (s'il le coupe avant de toucher quelque chose), sinon le point touche projete.
local function PointSurPlan(vise, P, n)
    if vise.aimant then return vise.H - n * (vise.H - P):Dot(n) end
    local I, t = Intersection(vise.S, vise.v, P, n)
    if I and (not vise.H or t <= vise.tH + 0.5) then return I end
    if vise.H then return vise.H - n * (vise.H - P):Dot(n) end
    return I
end

--[[ Calcule la plaque entre A (etat.A) et ce que vise le joueur.
    etat   : { A, psi, theta } (theta est mis a jour en mode Mur)
    forme  : EB.MUR / EB.SOL / EB.RAMPE
    diag   : grille tournee de 45 degres (R, toutes les formes)
    verrou : Maj tenu, le mur garde sa direction (pour monter dans le vide)
    grille : arrondi des tailles (0 = libre)
    Renvoie { ok, raison, pos, ang, sx, sy, coins, A, B, aimant, max }
]]--
function EB.Calculer(etat, vise, forme, diag, verrou, grille)
    local cfg = EB.Config
    local A, psi, H = etat.A, etat.psi, vise.H
    local u, w, B

    if forme == EB.SOL then
        u = EB.Dir(Grille(psi, diag))
        w = HAUT:Cross(u)
        B = PointSurPlan(vise, A, HAUT)

    elseif forme == EB.RAMPE then
        local g = SensRampe(Grille(psi, diag), vise.v)
        local sens = (H and H.z < A.z - 1) and -1 or 1
        u = HAUT:Cross(g)
        w = (g + HAUT * sens):GetNormalized()
        B = PointSurPlan(vise, A, u:Cross(w))

    else -- Mur
        local bProche = false
        if H and not verrou then
            local d = H - A
            d.z = 0
            local L = d:Length()
            bProche = L <= cfg.TailleMax * 1.5
            if L > 2 and bProche then etat.theta = EB.Arrondir(EB.Lacet(d), Grille(psi, diag), 90) end
        end
        u, w = EB.Dir(etat.theta), HAUT
        local n = u:Cross(w)
        if H and (vise.aimant or bProche) then
            B = H - n * (H - A):Dot(n)
        else
            B = PointSurPlan(vise, A, n)
        end
    end

    if not B then return { ok = false, raison = "Vise un point plus proche" } end

    local d = B - A
    local du, dw = d:Dot(u), d:Dot(w)
    if grille and grille > 0 and not vise.aimant then
        du, dw = mathRound(du / grille) * grille, mathRound(dw / grille) * grille
    end
    local bMax = mathAbs(du) > cfg.TailleMax or mathAbs(dw) > cfg.TailleMax
    du, dw = mathClamp(du, -cfg.TailleMax, cfg.TailleMax), mathClamp(dw, -cfg.TailleMax, cfg.TailleMax)

    local res = { A = A, aimant = vise.aimant, max = bMax, sx = mathAbs(du), sy = mathAbs(dw) }
    res.ok = res.sx >= cfg.TailleMin and res.sy >= cfg.TailleMin
    if not res.ok then res.raison = "Trop petit : étire encore" end

    -- Pour l'apercu, une plaque trop petite reste visible (au moins 1 unite)
    du = (du < 0 and -1 or 1) * math.max(mathAbs(du), 1)
    dw = (dw < 0 and -1 or 1) * math.max(mathAbs(dw), 1)
    res.B = A + u * du + w * dw
    res.pos = A + u * (du / 2) + w * (dw / 2)
    res.ang = u:AngleEx(u:Cross(w))
    res.coins = { A, A + u * du, res.B, A + w * dw }
    res.dx, res.dy = math.max(res.sx, 1), math.max(res.sy, 1)
    return res
end

-- Test de recouvrement de deux boites orientees (axes separateurs).
-- c : centre, ax : { X, Y, Z } unitaires, e : { demi-tailles }
function EB.BoitesSeTouchent(c1, ax1, e1, c2, ax2, e2)
    local T = c2 - c1
    local tAxes = { ax1[1], ax1[2], ax1[3], ax2[1], ax2[2], ax2[3] }
    for i = 1, 3 do
        for j = 1, 3 do
            local c = ax1[i]:Cross(ax2[j])
            if c:LengthSqr() > 1e-6 then
                c:Normalize()
                tAxes[#tAxes + 1] = c
            end
        end
    end
    for _, L in ipairs(tAxes) do
        local r1 = e1[1] * mathAbs(ax1[1]:Dot(L)) + e1[2] * mathAbs(ax1[2]:Dot(L)) + e1[3] * mathAbs(ax1[3]:Dot(L))
        local r2 = e2[1] * mathAbs(ax2[1]:Dot(L)) + e2[2] * mathAbs(ax2[2]:Dot(L)) + e2[3] * mathAbs(ax2[3]:Dot(L))
        if mathAbs(T:Dot(L)) > r1 + r2 then return false end
    end
    return true
end

-- Ce qui empeche de poser la plaque, pour l'apercu (il passe au rouge) comme pour le serveur.
-- S = position des yeux du joueur, A = 1er coin. Renvoie la raison, ou nil si rien ne gene.
function EB.Obstacle(ply, pos, ang, sx, sy, S, A)
    local ex, ey, ez = ang:Forward(), -ang:Right(), ang:Up()

    -- Le 1er coin : pas trop loin, et toujours visible (pas de plaque commencee a travers un mur)
    if S:Distance(A) > EB.Config.Portee + 40 then return "Trop loin du 1er coin." end
    local trA = util.TraceLine({ start = S, endpos = A, mask = MASK_SOLID_BRUSHONLY })
    if trA.Hit and trA.HitPos:Distance(A) > 12 then return "Tu ne vois plus le 1er coin." end

    -- Une arete (ou diagonale) passe dans un mur ou un sol de la map ? On teste un peu a
    -- l'interieur des bords et du cote du joueur : une plaque posee a plat contre un mur ou
    -- sur le sol passe ; un mur qui coupe la plaque, non.
    local mx, my = math.min(8, sx / 4), math.min(8, sy / 4)
    local hx, hy = sx / 2 - mx, sy / 2 - my
    local vDecal = ez * (((S - pos):Dot(ez) >= 0) and 1.2 or -1.2)
    local c = {
        pos - ex * hx - ey * hy + vDecal,
        pos + ex * hx - ey * hy + vDecal,
        pos + ex * hx + ey * hy + vDecal,
        pos - ex * hx + ey * hy + vDecal,
    }
    for _, s in ipairs({ { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 1, 3 }, { 2, 4 } }) do
        local tr = util.TraceLine({ start = c[s[1]], endpos = c[s[2]], mask = MASK_SOLID_BRUSHONLY })
        if tr.StartSolid or (tr.Hit and mathAbs(tr.HitNormal:Dot(ez)) < 0.7) then
            return "La plaque traverse un mur ou le sol."
        end
    end

    -- Personne (ni aucun vehicule) coince dans la plaque
    local ax1, e1 = { ex, ey, ez }, { sx / 2, sy / 2, EB.EPAISSEUR / 2 }
    for _, ent in ipairs(ents.FindInSphere(pos, math.sqrt(sx * sx + sy * sy) / 2 + 120)) do
        local bJoueur = ent:IsPlayer() and ent:Alive()
        if bJoueur or ent:IsVehicle() then
            local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
            local c2, ax2
            if bJoueur then
                c2, ax2 = ent:GetPos() + (mins + maxs) / 2, { Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1) }
            else
                local a = ent:GetAngles()
                c2, ax2 = ent:LocalToWorld((mins + maxs) / 2), { a:Forward(), -a:Right(), a:Up() }
            end
            local e2 = { (maxs.x - mins.x) / 2 + 1, (maxs.y - mins.y) / 2 + 1, (maxs.z - mins.z) / 2 + 1 }
            if EB.BoitesSeTouchent(pos, ax1, e1, c2, ax2, e2) then
                if not bJoueur then return "Un véhicule est sur le passage." end
                return ent == ply and "Tu es sur le passage de la plaque." or "Un joueur est sur le passage."
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Plaques figees : personne ne les attrape au physgun, sauf les groupes de Config.Deplacer.
-- Partage : le physgun « predit » la prise cote client. Si le client croit l'attraper alors
-- que le serveur refuse, la plaque saute et revient en continu sur son ecran.
-- ---------------------------------------------------------------------------
function EB.Figee(ply, ent)
    if not IsValid(ent) or ent:GetClass() ~= EB.CLASSE then return false end
    local tGroupes = EB.Config.Deplacer
    return not (IsValid(ply) and tGroupes and tGroupes[ply:GetUserGroup()])
end

hook.Add("PhysgunPickup", "SunsetEB.Figee", function(ply, ent)
    if EB.Figee(ply, ent) then return false end
end)

-- gProtect repond « oui » au physgun pour le proprietaire (et les groupes qui ont le droit),
-- des deux cotes, et l'ordre des hooks n'est pas garanti : on lui fait dire « non » lui-meme.
local function BrancherGProtect()
    if not gProtect or not isfunction(gProtect.HandlePermissions) then return end
    if gProtect.HandlePermissions == EB.gPEnveloppe then return end
    local fOrigine = gProtect.HandlePermissions
    EB.gPEnveloppe = function(ply, ent, sPerm, ...)
        if sPerm == "weapon_physgun" and EB.Figee(ply, ent) then return false end
        return fOrigine(ply, ent, sPerm, ...)
    end
    gProtect.HandlePermissions = EB.gPEnveloppe
end
BrancherGProtect()
hook.Add("InitPostEntity", "SunsetEB.gProtect", BrancherGProtect)
timer.Simple(5, BrancherGProtect)

-- Acces au tool : VIP Diamant ou Legendaire hors essai gratuit (staff compris, s'il a pris le
-- VIP), ou superadmin (sh_config.lua). Renvoie vrai, ou faux et la phrase a montrer au joueur.
EB.MSG_RESERVE = "EasyBuild est réservé aux VIP Diamant et Légendaire."
EB.MSG_ESSAI = "EasyBuild n'est pas inclus dans l'essai gratuit du VIP."
function EB.PeutUtiliser(ply)
    if not IsValid(ply) then return false, EB.MSG_RESERVE end
    local cfg = EB.Config
    local sGrade = ply:GetUserGroup()
    if cfg.GradesToujours and cfg.GradesToujours[sGrade] then return true end
    if not (SunsetVIP and SunsetVIP.Niveau) then return false, EB.MSG_RESERVE end
    if SunsetVIP.Niveau(ply) < (cfg.VIPNiveauMin or 2) then return false, EB.MSG_RESERVE end
    if cfg.PasEnEssai ~= false and SunsetVIP.Essai and SunsetVIP.Essai(ply) then return false, EB.MSG_ESSAI end
    return true
end

