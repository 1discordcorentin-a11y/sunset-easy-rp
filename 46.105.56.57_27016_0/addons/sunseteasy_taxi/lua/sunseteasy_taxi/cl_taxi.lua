-- oink.industries
-- lua source: addons/sunseteasy_taxi/lua/sunseteasy_taxi/cl_taxi.lua
--[[
    SunsetEasyRP - Taxi
    Client : HUD des courses (chauffeurs de taxi seulement)

    Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et
    trait de couleur (outils Sunset.Epure de la lib), jaune taxi.
      - recapitulatif en haut a gauche : client, prise en charge / destination,
        distance, temps restant, note du client (etoiles dessinees : Montserrat n'a
        pas le glyphe), prime, consigne ;
      - repere GPS sur le client puis sur la destination (colle au bord de l'ecran
        avec une fleche quand le lieu est hors champ) ;
      - zone d'arrivee dessinee au sol ;
      - bandeau a l'arrivee d'un client, a la fin et a l'echec d'une course.
    Masquable : convar client taxi_hud 0. Staff : taxi_points 1 affiche tous les points.
]]--

local C = SunsetTaxi.Config
local K = C.Couleurs

local cvHud = CreateClientConVar("taxi_hud", "1", true, false, "Récapitulatif des courses de taxi (0 = masqué)", 0, 1)
local cvPoints = CreateClientConVar("taxi_points", "0", false, false, "Staff : affiche les points des courses de taxi", 0, 1)

local tCourse                   -- { etape, depart, arrivee, nom, fin, client, veh } (index d'entites)
local fProchain = 0
local tBandeau, fBandeauFin = nil, 0

local math_sqrt, math_abs, math_min, math_max, math_sin, math_cos, math_atan2 =
    math.sqrt, math.abs, math.min, math.max, math.sin, math.cos, math.atan2

-- ---------------------------------------------------------------------------
-- Outils de dessin
-- ---------------------------------------------------------------------------
-- Polices Montserrat du HUD du serveur (lib Sunset si presente, sinon equivalent local),
-- tailles donnees pour un ecran de 1920 de large
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetTaxi_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetTaxi:Polices", function() tPolices = {} end)
local function X(v) return math.Round(v / 1920 * ScrW()) end

local function Metres(fUnites) return math.floor(fUnites * 0.01905 + 0.5) end

local function Distance(fUnites)
    local m = Metres(fUnites)
    if m >= 1000 then
        local s = string.gsub(string.format("%.1f km", m / 1000), "%.", ",")
        return s
    end
    return m .. " m"
end

local function Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return tostring(n) .. " €"
end

local function Duree(f)
    f = math_max(0, math.floor(f))
    return string.format("%d:%02d", math.floor(f / 60), f % 60)
end

-- Style "Epure" du serveur (13/12/2026) : outils Sunset.Epure de la lib, pris a la
-- premiere image (la lib peut se charger apres ce fichier)
local E

-- coupe un texte trop long avec "..." (sans couper un caractere accentue en deux)
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and string.byte(s, iFin + 1) and string.byte(s, iFin + 1) >= 128 and string.byte(s, iFin + 1) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- Enseigne "TAXI" (l'icone du metier) de largeur w (pixels) centree sur x, y
local colEnseigne, colEnseigneTexte = Color(255, 255, 255), Color(20, 20, 30)
local function Enseigne(x, y, w, a)
    local h = math.Round(w * 0.46)
    colEnseigne.r, colEnseigne.g, colEnseigne.b, colEnseigne.a = K.Jaune.r, K.Jaune.g, K.Jaune.b, 255 * (a or 1)
    colEnseigneTexte.a = colEnseigne.a
    draw.RoundedBox(math.Round(h * 0.3), x - w / 2, y - h / 2, w, h, colEnseigne)
    -- taille de police donnee pour 1920 de large : on repasse de pixels a cette base
    draw.SimpleText("TAXI", Police("Bold", math_max(8, math.Round(w * 0.34 * 1920 / ScrW()))), x, y, colEnseigneTexte,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Etoile (Montserrat n'a pas le glyphe) : pentagone central + 5 pointes,
-- polygones convexes dans le sens horaire
local tDir = {}
for k = 0, 9 do tDir[k] = { math_cos(math.rad(-90 + k * 36)), math_sin(math.rad(-90 + k * 36)) } end
local tPenta = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local tPointe = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Etoile(cx, cy, R, col)
    local r = R * 0.45
    surface.SetDrawColor(col)
    draw.NoTexture()
    for i = 1, 5 do
        local k = i * 2 - 1
        tPenta[i].x, tPenta[i].y = cx + tDir[k][1] * r, cy + tDir[k][2] * r
    end
    surface.DrawPoly(tPenta)
    for k = 0, 8, 2 do
        local kp, kn = (k + 9) % 10, k + 1
        tPointe[1].x, tPointe[1].y = cx + tDir[kp][1] * r, cy + tDir[kp][2] * r
        tPointe[2].x, tPointe[2].y = cx + tDir[k][1] * R, cy + tDir[k][2] * R
        tPointe[3].x, tPointe[3].y = cx + tDir[kn][1] * r, cy + tDir[kn][2] * r
        surface.DrawPoly(tPointe)
    end
end

-- Note du client : iMax etoiles alignees a droite sur xDroite (les perdues en gris,
-- en rouge qui clignote juste apres un accident) ; renvoie la largeur
local colVide, colPerdue = Color(120, 126, 150), Color(K.Rouge.r, K.Rouge.g, K.Rouge.b)
local colEtoileOmbre = Color(0, 0, 0, 170)
local fDernierAccident = 0
local function Etoiles(xDroite, cy, iNote, fRayon)
    local iMax = C.Note and C.Note.Etoiles or 5
    local fPas = fRayon * 2.15
    local fDepuis = CurTime() - fDernierAccident
    for i = iMax, 1, -1 do
        local col = K.Jaune
        if i > iNote then
            col = colVide
            if fDepuis < 2.5 then
                colPerdue.a = 90 + 165 * math_abs(math_sin(fDepuis * 7))
                col = colPerdue
            end
        end
        local ex = xDroite - fRayon - (iMax - i) * fPas
        Etoile(ex + 1, cy + 2, fRayon * 1.12, colEtoileOmbre)
        Etoile(ex, cy, fRayon, col)
    end
    return iMax * fPas
end

local function Ent(i)
    if not i or i <= 0 then return end
    local e = Entity(i)
    if IsValid(e) then return e end
end

local function Point(i)
    local tPts = SunsetTaxi:Points()
    return tPts and tPts[i]
end

-- Dans la voiture du client ? (pour la consigne seulement)
local function DansVoiture(eVeh)
    local lp = LocalPlayer()
    if not IsValid(eVeh) or not lp:InVehicle() then return false end
    local eSiege = lp:GetVehicle()
    return eSiege == eVeh or (IsValid(eSiege) and eSiege:GetParent() == eVeh)
end

-- ---------------------------------------------------------------------------
-- Reception
-- ---------------------------------------------------------------------------
local SON_CLIENT, SON_FIN, SON_ECHEC, SON_ACCIDENT =
    "buttons/bell1.wav", "ambient/levels/labs/coinslot1.wav", "buttons/button10.wav", "buttons/button8.wav"

local function Bandeau(sTitre, sInfo, col, fDuree, iEtoiles)
    tBandeau = { titre = sTitre, info = sInfo, col = col, recu = CurTime(), etoiles = iEtoiles }
    fBandeauFin = CurTime() + (fDuree or 6)
end

local function Chat(...)
    chat.AddText(K.Jaune, "[Taxi] ", color_white, ...)
end

net.Receive("SunsetTaxi:Course", function()
    local iEvenement = net.ReadUInt(3)
    local iEtape = net.ReadUInt(3)
    if iEtape == 0 then
        tCourse = nil
        fProchain = net.ReadFloat()
    else
        tCourse = {
            etape = iEtape, depart = net.ReadUInt(8), arrivee = net.ReadUInt(8), nom = net.ReadString(),
            fin = net.ReadFloat(), client = net.ReadUInt(16), veh = net.ReadUInt(16), etoiles = net.ReadUInt(3),
        }
    end
    local xInfo, iNoteFin
    if iEvenement == 3 then
        xInfo, iNoteFin = net.ReadUInt(32), net.ReadUInt(3)
    elseif iEvenement == 4 then
        xInfo = net.ReadString()
    end
    local iMax = C.Note and C.Note.Etoiles or 5

    local lp = LocalPlayer()
    if iEvenement == 1 and tCourse then
        local tDep = Point(tCourse.depart)
        local sLieu = tDep and tDep.nom or "?"
        local sDist = (tDep and IsValid(lp)) and ("  ·  " .. Distance(lp:GetPos():Distance(tDep.pos))) or ""
        Bandeau("NOUVEAU CLIENT", tCourse.nom .. "  ·  " .. sLieu .. sDist, K.Jaune, 7)
        surface.PlaySound(SON_CLIENT)
        Chat(tCourse.nom .. " attend un taxi : " .. sLieu .. ". Suivez le repère et arrêtez-vous à côté du client.")
    elseif iEvenement == 2 and tCourse then
        local tArr = Point(tCourse.arrivee)
        local sDest = tArr and tArr.nom or "?"
        Bandeau("CLIENT À BORD", "Destination : " .. sDest, K.Jaune, 6)
        Chat(K.Gris, tCourse.nom .. " : ", color_white, "« " .. string.format(C.Phrases[math.random(#C.Phrases)], sDest) .. " »")
    elseif iEvenement == 3 then
        local bNote = C.Note and C.Note.Actif
        Bandeau("COURSE TERMINÉE", (bNote and ("Note " .. iNoteFin .. "/" .. iMax .. "  ·  ") or "") .. "+ " .. Argent(xInfo or 0),
            K.Vert, 6, bNote and iNoteFin or nil)
        surface.PlaySound(SON_FIN)
        local tMerci = (bNote and iNoteFin < iMax - 1) and C.MerciMoyen or C.Merci
        Chat(K.Gris, "Le client : ", color_white, "« " .. tMerci[math.random(#tMerci)] .. " »")
    elseif iEvenement == 4 then
        Bandeau("COURSE ANNULÉE", xInfo ~= "" and xInfo or "Le client est parti.", K.Rouge, 6)
        surface.PlaySound(SON_ECHEC)
    elseif iEvenement == 5 and tCourse then
        fDernierAccident = CurTime()
        Bandeau("ACCIDENT", "Une étoile en moins  ·  prime : " .. Argent(SunsetTaxi:Prime(tCourse.etoiles)), K.Rouge, 4, tCourse.etoiles)
        surface.PlaySound(SON_ACCIDENT)
        Chat(K.Gris, tCourse.nom .. " : ", color_white, "« " .. C.PhrasesAccident[math.random(#C.PhrasesAccident)] .. " »")
    end
end)

-- ---------------------------------------------------------------------------
-- Repere GPS
-- ---------------------------------------------------------------------------
local tFleche = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Fleche(x, y, fAng, fTaille)
    local c, s = math_cos(fAng), math_sin(fAng)
    local function P(t, fx, fy) t.x, t.y = x + fx * c - fy * s, y + fx * s + fy * c end
    P(tFleche[1], fTaille, 0)
    P(tFleche[2], -fTaille * 0.6, fTaille * 0.75)
    P(tFleche[3], -fTaille * 0.6, -fTaille * 0.75)
    draw.NoTexture()
    surface.DrawPoly(tFleche)
end

local vLeve = Vector(0, 0, 90)

local function Repere(vPos, sTitre, fDist, fPouls)
    local w, h = ScrW(), ScrH()
    local vEye, aEye = EyePos(), EyeAngles()
    local vF, vR, vU = aEye:Forward(), aEye:Right(), aEye:Up()
    local vCible = vPos + vLeve
    local vRel = vCible - vEye
    local sc = vCible:ToScreen()
    local x, y = sc.x, sc.y
    local iMarge = 70
    local fAngle

    if vRel:Dot(vF) <= 0 or x < iMarge or x > w - iMarge or y < iMarge or y > h - iMarge then
        local dx, dy = vRel:Dot(vR), -vRel:Dot(vU)
        local fLong = math_sqrt(dx * dx + dy * dy)
        if fLong < 0.001 then dx, dy, fLong = 0, 1, 1 end
        dx, dy = dx / fLong, dy / fLong
        local cx, cy = w * 0.5, h * 0.5
        local k = math_min((cx - iMarge) / math_max(math_abs(dx), 0.0001), (cy - iMarge) / math_max(math_abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fAngle = math_atan2(dy, dx)
    end

    local iTaille = X(46)
    Enseigne(x, y, iTaille, 0.75 + 0.25 * fPouls)
    if fAngle then
        local ax, ay = x + math_cos(fAngle) * X(36), y + math_sin(fAngle) * X(36)
        surface.SetDrawColor(0, 0, 0, 150)
        Fleche(ax + 1, ay + 2, fAngle, X(11))
        surface.SetDrawColor(K.Jaune.r, K.Jaune.g, K.Jaune.b, 240)
        Fleche(ax, ay, fAngle, X(11))
    end

    local iTexteY = y > h - X(120) and (y - iTaille / 2 - X(40)) or (y + iTaille * 0.23 + X(6))
    local sPolice = Police("Bold", 15)
    E.Texte(sTitre, sPolice, x, iTexteY, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(Distance(fDist), sPolice, x, iTexteY + X(18), K.Jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Cible du repere : le client (ou son point) puis la destination
local function Cible()
    if not tCourse then return end
    if tCourse.etape == 3 then
        local tArr = Point(tCourse.arrivee)
        if tArr then return tArr.pos, tArr.nom end
        return
    end
    local tDep = Point(tCourse.depart)
    local eClient = Ent(tCourse.client)
    if eClient and not eClient:IsDormant() then return eClient:GetPos(), tCourse.nom end
    if tDep then return tDep.pos, tCourse.nom end
end

-- ---------------------------------------------------------------------------
-- Recapitulatif en haut a gauche, style "Epure" : pas de boite, le trait jaune
-- du taxi, des lignes "libelle  valeur". Range avec les autres affichages du
-- haut gauche (E.Pile, 5 = recapitulatif du metier).
-- ---------------------------------------------------------------------------
local function Recapitulatif(lp, fNow)
    local vMoi = lp:GetPos()

    -- contenu selon l'etape : lignes { libelle, valeur, couleur de la valeur }
    local sTitre, sSous, sEtat, colEtat
    local tLignes = {}
    local sConsigne
    if not tCourse then
        sTitre, sEtat, colEtat = "TAXI EN SERVICE", "LIBRE", E.cVert
        local fReste = fProchain - fNow
        sSous = fReste > 1 and ("Prochain client dans " .. math.ceil(fReste) .. " s") or "Recherche d'un client..."
        tLignes[1] = { "Paie par course", Argent(C.Paie), K.Jaune }
    else
        local tDep, tArr = Point(tCourse.depart), Point(tCourse.arrivee)
        local sDep, sArr = tDep and tDep.nom or "?", tArr and tArr.nom or "?"
        if tCourse.etape == 3 then
            sTitre, sEtat, colEtat = "COURSE EN COURS", "EN COURSE", E.cOrange
            sSous = "Client : " .. tCourse.nom
            tLignes[1] = { "Destination", sArr .. (tArr and ("  ·  " .. Distance(vMoi:Distance(tArr.pos))) or ""), E.cTexte }
            tLignes[2] = { "Temps restant", Duree(tCourse.fin - fNow), (tCourse.fin - fNow) < 60 and E.cRouge or E.cTexte }
            if C.Note and C.Note.Actif then
                local iPaie = SunsetTaxi:Prime(tCourse.etoiles)
                tLignes[3] = { "Note du client", etoiles = tCourse.etoiles }
                tLignes[4] = { "Prime", Argent(iPaie) .. (iPaie < C.Paie and ("  (" .. math.floor(iPaie / C.Paie * 100 + 0.5) .. " %)") or ""),
                    iPaie < C.Paie and E.cOrange or K.Jaune }
            else
                tLignes[3] = { "Paie", Argent(C.Paie), K.Jaune }
            end
            sConsigne = DansVoiture(Ent(tCourse.veh)) and "Arrêtez-vous dans la zone d'arrivée"
                or "Remontez au volant de la voiture du client"
        else
            local eClient = Ent(tCourse.client)
            local vClient = (eClient and not eClient:IsDormant()) and eClient:GetPos() or (tDep and tDep.pos)
            sTitre = "CLIENT EN ATTENTE"
            sEtat, colEtat = tCourse.etape == 2 and "IL MONTE" or "À PRENDRE", E.cAmbre
            sSous = "Client : " .. tCourse.nom
            tLignes[1] = { "Prise en charge", sDep .. (vClient and ("  ·  " .. Distance(vMoi:Distance(vClient))) or ""), E.cTexte }
            tLignes[2] = { "Destination", sArr, E.cTexte }
            if tCourse.etape == 1 then
                tLignes[3] = { "Il attend encore", Duree(tCourse.fin - fNow), (tCourse.fin - fNow) < 60 and E.cRouge or E.cTexte }
                if not lp:InVehicle() then
                    sConsigne = C.TaxiSeulement and ("Montez dans votre " .. C.NomTaxi) or "Montez dans votre véhicule"
                else
                    local eVeh = lp:GetVehicle()
                    if IsValid(eVeh) and IsValid(eVeh:GetParent()) then eVeh = eVeh:GetParent() end
                    sConsigne = SunsetTaxi:EstUnTaxi(eVeh) and "Arrêtez-vous à côté du client"
                        or ("Le client ne monte que dans une " .. C.NomTaxi)
                end
            else
                sConsigne = "Le client monte à bord, ne bougez pas"
            end
        end
    end

    local pTitre, pPetit, pVal = Police("Bold", 15), Police("Bold", 13), Police("Bold", 14)
    local hTitre, hLigne = X(22), X(20)
    local h = hTitre + hLigne + #tLignes * hLigne + (sConsigne and hLigne or 0)

    local x = X(25)
    local y = E.Pile("hg", "taxi", 5, h)
    local xT = x + E.Trait(x, y + X(2), h - X(4), K.Jaune) + X(9)

    -- titre, etat, puis le client
    local cy = y + hTitre / 2
    local tw = E.Texte(sTitre, pTitre, xT, cy, E.cTexte)
    E.Texte(sEtat, pPetit, xT + tw + X(9), cy, colEtat)
    local ly = y + hTitre
    E.Texte(Couper(sSous, pPetit, X(400)), pPetit, xT, ly + hLigne / 2, E.cGris)
    ly = ly + hLigne

    -- lignes : libelles a gauche, valeurs alignees sur une colonne
    local wLib = 0
    for _, t in ipairs(tLignes) do wLib = math_max(wLib, (E.Largeur(t[1], pPetit))) end
    local xVal = xT + wLib + X(14)
    for _, t in ipairs(tLignes) do
        local my = ly + hLigne / 2
        E.Texte(t[1], pPetit, xT, my, E.cGris)
        if t.etoiles then
            local fRayon = X(7)
            Etoiles(xVal + (C.Note and C.Note.Etoiles or 5) * fRayon * 2.15, my, t.etoiles, fRayon)
        else
            E.Texte(Couper(t[2], pVal, X(300)), pVal, xVal, my, t[3])
        end
        ly = ly + hLigne
    end

    if sConsigne then E.Texte(sConsigne, pVal, xT, ly + hLigne / 2, K.Jaune) end
end

-- Bandeau d'evenement, style "Epure" : pas de capsule, un trait qui bat, le titre
-- en couleur. Range en haut au centre avec les autres annonces (E.Pile, zone "hc",
-- 6 = alerte de metier).
local function DessinerBandeau(fNow, w)
    local t = tBandeau
    local a = math_min(1, fBandeauFin - fNow) * math_min(1, (fNow - t.recu) / 0.25 + 0.001)
    local pTitre, pInfo = Police("Bold", 22), Police("Bold", 16)
    local tw, iw = E.Largeur(t.titre, pTitre), E.Largeur(t.info, pInfo)
    local fRayon = X(8)
    local fLargeurEtoiles = t.etoiles and (C.Note and C.Note.Etoiles or 5) * fRayon * 2.15 or 0
    local hT, hI = X(28), X(22)
    local bh = hT + hI
    local by = E.Pile("hc", "alerte_metier", 6, bh)
    local wTexte = math_max(tw + (t.etoiles and (X(12) + fLargeurEtoiles) or 0), iw)
    local bx = math.Round((w - (X(12) + wTexte)) / 2)

    local fPouls = math_abs(math_sin(fNow * 5))
    E.Trait(bx, by + X(3), bh - X(6), t.col, a * (0.5 + 0.5 * fPouls))
    local tx = bx + X(12)
    E.Texte(t.titre, pTitre, tx, by + hT / 2, t.col, nil, nil, a)
    if t.etoiles then
        surface.SetAlphaMultiplier(a)
        Etoiles(tx + tw + X(12) + fLargeurEtoiles, by + hT / 2, t.etoiles, fRayon)
        surface.SetAlphaMultiplier(1)
    end
    E.Texte(t.info, pInfo, tx, by + hT + hI / 2, E.cTexte, nil, nil, a)
end

hook.Add("HUDPaint", "SunsetTaxi:HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not SunsetTaxi:EstChauffeur(lp) or not SunsetTaxi:Points() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local fNow = CurTime()

    if tBandeau and fNow < fBandeauFin then DessinerBandeau(fNow, ScrW()) end
    if not lp:Alive() or not cvHud:GetBool() then return end

    local vCible, sTitre = Cible()
    if vCible then
        local fDist = lp:GetPos():Distance(vCible)
        if fDist > 250 then Repere(vCible, sTitre, fDist, math_abs(math_sin(fNow * 3))) end
    end
    Recapitulatif(lp, fNow)
end)

-- ---------------------------------------------------------------------------
-- Zone d'arrivee au sol (et points pour le staff)
-- ---------------------------------------------------------------------------
local tSol = {}             -- [index du point] = position recalee au sol
local function PointAuSol(i, vPos)
    if tSol[i] then return tSol[i] end
    local tr = util.TraceLine({ start = vPos + Vector(0, 0, 80), endpos = vPos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    tSol[i] = (tr.Hit and not tr.StartSolid) and tr.HitPos or vPos
    return tSol[i]
end

-- Anneau plat (cam 3D2D), en quadrilateres dans le sens horaire
local SEGMENTS = 48
local tCos, tSin = {}, {}
for i = 0, SEGMENTS do
    tCos[i], tSin[i] = math_cos(i / SEGMENTS * math.pi * 2), math_sin(i / SEGMENTS * math.pi * 2)
end
local tQuad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Anneau(fRayon, fEpaisseur, col)
    local r1, r2 = fRayon - fEpaisseur, fRayon
    surface.SetDrawColor(col)
    draw.NoTexture()
    for i = 0, SEGMENTS - 1 do
        tQuad[1].x, tQuad[1].y = tCos[i] * r1, tSin[i] * r1
        tQuad[2].x, tQuad[2].y = tCos[i] * r2, tSin[i] * r2
        tQuad[3].x, tQuad[3].y = tCos[i + 1] * r2, tSin[i + 1] * r2
        tQuad[4].x, tQuad[4].y = tCos[i + 1] * r1, tSin[i + 1] * r1
        surface.DrawPoly(tQuad)
    end
end

local aSol = Angle(0, 0, 0)
local vLeger = Vector(0, 0, 3)
hook.Add("PostDrawTranslucentRenderables", "SunsetTaxi:Zone", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tPts = SunsetTaxi:Points()
    if not tPts then return end

    if tCourse and tCourse.etape == 3 and SunsetTaxi:EstChauffeur(lp) then
        local tArr = tPts[tCourse.arrivee]
        if tArr then
            local vSol = PointAuSol(tCourse.arrivee, tArr.pos)
            if lp:GetPos():DistToSqr(vSol) < 5000 * 5000 then
                local fPouls = math_abs(math_sin(CurTime() * 2.5))
                cam.Start3D2D(vSol + vLeger, aSol, 1)
                    Anneau(C.RayonArrivee, 14, Color(K.Jaune.r, K.Jaune.g, K.Jaune.b, 120 + 100 * fPouls))
                    Anneau(C.RayonArrivee - 14, C.RayonArrivee - 14, Color(K.Jaune.r, K.Jaune.g, K.Jaune.b, 18))
                cam.End3D2D()
            end
        end
    end

    -- staff : tous les points avec leur numero
    if cvPoints:GetBool() and SunsetTaxi:PeutEditer(lp) then
        local vMoi = lp:GetPos()
        local aFace = Angle(0, EyeAngles().y - 90, 90)
        for i, pt in ipairs(tPts) do
            local vSol = PointAuSol(i, pt.pos)
            if vMoi:DistToSqr(vSol) < 6000 * 6000 then
                cam.Start3D2D(vSol + vLeger, aSol, 1)
                    Anneau(40, 6, K.Jaune)
                    local fRad = math.rad(pt.ang or 0)
                    surface.SetDrawColor(K.Jaune)
                    surface.DrawLine(0, 0, math_cos(fRad) * 60, -math_sin(fRad) * 60)
                cam.End3D2D()
                cam.Start3D2D(vSol + Vector(0, 0, 95), aFace, 0.25)
                    draw.SimpleTextOutlined(i .. ". " .. pt.nom, Police("Bold", 40), 0, 0, K.Jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                cam.End3D2D()
            end
        end
    end
end)

