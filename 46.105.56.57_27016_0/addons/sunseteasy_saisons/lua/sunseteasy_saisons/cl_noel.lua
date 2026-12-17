-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_noel.lua
--[[
    SunsetEasyRP - Saisons
    Client : traineau, feux d'artifice, calendrier de l'Avent, bonnet, carillon du marche

    Rien ne tourne en continu : le traineau et les feux n'existent que pendant leur passage, le
    bonnet n'est dessine que pour ceux qui l'ont, et le carillon ne joue que pres du marche.
]]--

local C = SunsetSaisons.Config
local NO = C.Noel

local M_TRAINEAU, M_FEU, M_AVIS_FEU, M_TEMPETE, M_AVENT, M_AVENT_GAIN, M_BONNET, M_CADEAU = 1, 2, 3, 4, 5, 6, 7, 8
local colTag, colTexte, colGain = Color(214, 48, 49), Color(235, 228, 218), Color(120, 230, 120)

local function Chat(...)
    chat.AddText(colTag, "[Noël] ", colTexte, ...)
end

local function VolumeSons()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
end

-- ---------------------------------------------------------------------------
-- Traineau : un modele client le temps du passage
-- ---------------------------------------------------------------------------
local tPassage

local function FinTraineau()
    hook.Remove("Think", "SunsetSaisons:Traineau")
    if tPassage then
        if IsValid(tPassage.ent) then tPassage.ent:Remove() end
        if tPassage.son then tPassage.son:Stop() end
    end
    tPassage = nil
end

local function TraineauThink()
    local t = CurTime()
    local p = tPassage
    if not p or t > p.fin then FinTraineau() return end
    -- avance a vitesse constante le long des points du trace, en tournant en douceur dans les virages
    local fD = math.Clamp((t - p.debut) / (p.fin - p.debut), 0, 1) * p.total
    local i = 2
    while i < #p.pts and p.cumul[i] < fD do i = i + 1 end
    local fSeg = p.cumul[i] - p.cumul[i - 1]
    local v = LerpVector(fSeg > 0 and (fD - p.cumul[i - 1]) / fSeg or 1, p.pts[i - 1], p.pts[i])
    v.z = v.z + math.sin(t * 1.3) * 18
    p.ent:SetPos(v)
    p.ang = LerpAngle(math.Clamp(FrameTime() * 2.5, 0, 1), p.ang, (p.pts[i] - p.pts[i - 1]):Angle())
    p.ent:SetAngles(p.ang)
    if p.son then
        local fDist = v:Distance(EyePos())
        p.son:ChangeVolume(math.Clamp(1 - fDist / 4000, 0, 1) * 0.5 * VolumeSons(), 0.2)
    end
end

local function DemarrerTraineau(iRoute, fDebut, fDuree)
    FinTraineau()
    local tR = NO.Traineau.Routes[iRoute]
    if not tR or #tR < 2 then return end
    local ent = ClientsideModel(NO.Traineau.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    ent:SetAngles((tR[2] - tR[1]):Angle())
    ent:SetModelScale(NO.Traineau.Echelle, 0)
    ent:SetPos(tR[1])
    local pLocal = LocalPlayer()
    local son = IsValid(pLocal) and CreateSound(pLocal, NO.Traineau.Son) or nil
    if son then son:PlayEx(0, 100) end
    local tCumul, fTotal = { 0 }, 0
    for i = 2, #tR do
        fTotal = fTotal + tR[i - 1]:Distance(tR[i])
        tCumul[i] = fTotal
    end
    tPassage = { ent = ent, pts = tR, cumul = tCumul, total = fTotal, ang = (tR[2] - tR[1]):Angle(),
        debut = fDebut, fin = fDebut + fDuree, son = son }
    hook.Add("Think", "SunsetSaisons:Traineau", TraineauThink)
end

-- ---------------------------------------------------------------------------
-- Feux d'artifice : pas de tir le plus proche, un seul emetteur partage
-- ---------------------------------------------------------------------------
local MAT_FUSEE = Material("sunseteasy_saisons/neige/fusee")
local tCouleurs = { { 255, 70, 70 }, { 90, 230, 110 }, { 255, 215, 90 }, { 110, 170, 255 }, { 255, 120, 230 }, { 255, 255, 255 } }
local tSonsBoom = { "sunseteasy_saisons/fusee_boom_v2.wav" }

local function SiteProche()
    local vEye, vBest, fBest = EyePos(), nil, math.huge
    for _, v in ipairs(NO.Feux.Sites) do
        local d = v.pos:DistToSqr(vEye)
        if d < fBest then vBest, fBest = v, d end
    end
    return vBest
end

local function Explosion(v, tCol, fTaille)
    local iQualite = SunsetSaisons.CV.feuilles:GetInt()
    local em = ParticleEmitter(v)
    if not em then return end
    local n = NO.Feux.Etincelles[iQualite] or NO.Feux.Etincelles[1]
    for _ = 1, n do
        local p = em:Add(MAT_FUSEE, v)
        if p then
            local vDir = VectorRand()
            vDir:Normalize()
            p:SetVelocity(vDir * math.Rand(0.75, 1) * 520 * fTaille)
            p:SetGravity(Vector(0, 0, -110))
            p:SetAirResistance(90)
            p:SetDieTime(math.Rand(1.4, 2.3))
            p:SetStartSize(math.Rand(42, 62))
            p:SetEndSize(0)
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetColor(tCol[1], tCol[2], tCol[3])
        end
    end
    em:Finish()
    local fVol = VolumeSons()
    if fVol > 0 then
        sound.Play(tSonsBoom[math.random(#tSonsBoom)], v, 95, math.random(90, 110), 0.6 * fVol)
    end
end

-- Forme dessinee : chaque point part du centre et s'ecarte jusqu'a sa place, le dessin grandit sans se
-- deformer. Tournee vers celui qui regarde : chacun la voit de face.
local tNomsFormes = {}

local tFormeNormale = { Taille = NO.Feux.TailleForme, Duree = 2.6, Depart = 0.4, Particule = 30 }

local function ExplosionForme(v, sNom, tR)
    local tForme = SunsetSaisons.FormesFeu[sNom]
    local em = tForme and ParticleEmitter(v)
    if not em then return end
    tR = tR or tFormeNormale
    local vD = (v - EyePos()):Angle():Right()
    local iPas = SunsetSaisons.CV.feuilles:GetInt() >= 2 and 2 or 4
    for _, c in ipairs(tForme) do
        for i = 4, #c - 1, iPas do
            local vO = vD * (c[i] * tR.Taille)
            vO.z = c[i + 1] * tR.Taille
            local p = em:Add(MAT_FUSEE, v + vO * tR.Depart)
            if p then
                p:SetVelocity(vO * ((1 - tR.Depart) / tR.Duree))
                p:SetGravity(Vector(0, 0, -6))
                p:SetDieTime(tR.Duree)
                p:SetStartSize(tR.Particule)
                p:SetEndSize(tR.Particule * 0.5)
                p:SetStartAlpha(255)
                p:SetEndAlpha(0)
                p:SetColor(c[1], c[2], c[3])
            end
        end
    end
    em:Finish()
    local fVol = VolumeSons()
    if fVol > 0 then
        sound.Play(tSonsBoom[math.random(#tSonsBoom)], v, 95, math.random(90, 110), 0.6 * fVol)
    end
end

local function TirerFusee(bGrande)
    if SunsetSaisons.CV.feuilles:GetInt() <= 0 then return end
    local vSite = SiteProche()
    if not vSite then return end
    local vBas = vSite.pos + Vector(math.Rand(-500, 500), math.Rand(-500, 500), 0)
    local bForme = math.random() < NO.Feux.ChanceForme
    local fHaut = bForme and vSite.haut[1] or math.Rand(vSite.haut[1], vSite.haut[2])
    local em = ParticleEmitter(vBas)
    if em then
        local p = em:Add(MAT_FUSEE, vBas)
        if p then
            p:SetVelocity(Vector(0, 0, fHaut / 1.1))
            p:SetDieTime(1.1)
            p:SetStartSize(14)
            p:SetEndSize(6)
            p:SetStartAlpha(255)
            p:SetEndAlpha(200)
            p:SetColor(255, 220, 170)
        end
        em:Finish()
    end
    local fV = VolumeSons()
    if fV > 0 then   -- sifflement du depart, porte moyenne
        sound.Play("sunseteasy_saisons/fusee_depart_v2.wav", vBas, 80, math.random(95, 105), 0.5 * fV)
    end
    local tCol = tCouleurs[math.random(#tCouleurs)]
    timer.Simple(1.1, function()
        if bForme then
            ExplosionForme(vBas + Vector(0, 0, fHaut), tNomsFormes[math.random(#tNomsFormes)])
        else
            Explosion(vBas + Vector(0, 0, fHaut), tCol, bGrande and 1.5 or 1)
        end
    end)
end

for sNom in pairs(SunsetSaisons.FormesFeu or {}) do
    if sNom ~= "bonne_annee" then tNomsFormes[#tNomsFormes + 1] = sNom end
end

-- Bandeau a l'ecran : compteur du 31 decembre (date publiee par le serveur), puis spectacle en cours
local fDebutFeu, fFinFeu, bFeuFinal = 0, 0, false
local colBandeau, colBandeauTexte = Color(14, 18, 44, 210), Color(255, 225, 130)

local function Duree(n)
    n = math.ceil(n)
    if n >= 3600 then return string.format("%d:%02d:%02d", math.floor(n / 3600), math.floor(n / 60) % 60, n % 60) end
    return string.format("%d:%02d", math.floor(n / 60), n % 60)
end

local function BandeauFeu()
    local t = CurTime()
    local sTexte
    if t < fFinFeu then
        if t < fDebutFeu then
            sTexte = (bFeuFinal and "Feu d'artifice final" or "Feu d'artifice") .. " au centre-ville dans " .. Duree(fDebutFeu - t)
        else
            sTexte = (bFeuFinal and "Feu d'artifice final" or "Feu d'artifice") .. " en cours au centre-ville !"
        end
    else
        local fProchain = GetGlobalFloat("SunsetSaisons.FeuProchain", 0)
        if fProchain <= t then return end
        sTexte = (GetGlobalBool("SunsetSaisons.FeuFinal", false) and "Feu d'artifice final" or "Prochain feu d'artifice") ..
            " au centre-ville dans " .. Duree(fProchain - t)
    end
    draw.WordBox(8, ScrW() / 2, 92, sTexte, "DermaLarge", colBandeau, colBandeauTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function AnnoncerFeu(fDebut, fFin, bFinale)
    fDebutFeu, fFinFeu, bFeuFinal = fDebut, fFin, bFinale == true
end

local fFinBonneAnnee = 0

local function DemarrerFeu(fDebut, fDuree, bFinale)
    local BA = NO.Feux.BonneAnnee
    SunsetSaisons:Crepuscule(fDebut + fDuree + (bFinale and BA.Duree + 2 or 4))
    AnnoncerFeu(fDebut, fDebut + fDuree, bFinale)
    Chat("Le feu d'artifice commence au centre-ville, levez les yeux !")
    timer.Create("SunsetSaisons:Feu", 0.2, 0, function()
        local t = CurTime()
        if t > fDebut + fDuree then
            timer.Remove("SunsetSaisons:Feu")
            return
        end
        if t < fDebut then return end
        -- de plus en plus dense ; salve finale sur les 20 dernieres secondes
        local fReste = fDebut + fDuree - t
        local fChance = fReste < 20 and 0.8 or 0.42
        if math.random() < fChance then TirerFusee(math.random() < (bFinale and 0.3 or 0.12)) end
    end)
    if bFinale then
        -- derniere image du spectacle : BONNE ANNEE 2027 geant dans le ciel, sur le pas de tir le plus proche
        timer.Create("SunsetSaisons:BonneAnnee", math.max(0.1, fDebut + fDuree - 2 - CurTime()), 1, function()
            local vSite = SiteProche()
            if vSite then ExplosionForme(vSite.pos + Vector(0, 0, vSite.haut[1]), "bonne_annee", BA) end
        end)
        fFinBonneAnnee = fDebut + 12
        hook.Add("HUDPaint", "SunsetSaisons:BonneAnnee", function()
            local t = CurTime()
            if t > fFinBonneAnnee then
                hook.Remove("HUDPaint", "SunsetSaisons:BonneAnnee")
                return
            end
            local fA = math.Clamp((fFinBonneAnnee - t) / 2, 0, 1) * 255
            draw.SimpleTextOutlined("BONNE ANNÉE !", "DermaLarge", ScrW() / 2, ScrH() * 0.2, Color(255, 225, 120, fA),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, fA * 0.8))
        end)
    end
end

-- ---------------------------------------------------------------------------
-- Calendrier de l'Avent (menu 100 % Lua : pas de DHTML, qui fait planter les clients 32 bits)
-- ---------------------------------------------------------------------------
local function OuvrirAvent(bOuvert, iJour, iMasque)
    if IsValid(SunsetSaisons.pAvent) then SunsetSaisons.pAvent:Remove() end
    if not bOuvert then
        Chat("Le calendrier de l'Avent n'est ouvert que du 1er au 24 décembre.")
        return
    end
    local pFrame = vgui.Create("DFrame")
    SunsetSaisons.pAvent = pFrame
    pFrame:SetSize(516, 420)
    pFrame:Center()
    pFrame:SetTitle("")
    pFrame:MakePopup()
    pFrame.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(20, 26, 30, 245))
        draw.RoundedBoxEx(8, 0, 0, w, 34, Color(120, 24, 28), true, true, false, false)
        draw.SimpleText("Calendrier de l'Avent", "DermaLarge", 14, 17, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for i = 1, 24 do
        local bFaite = bit.band(iMasque, bit.lshift(1, i - 1)) ~= 0
        local bAujourdhui = i == iJour
        local p = vgui.Create("DButton", pFrame)
        p:SetPos(12 + ((i - 1) % 6) * 82, 46 + math.floor((i - 1) / 6) * 90)
        p:SetSize(76, 84)
        p:SetText("")
        p:SetEnabled(bAujourdhui and not bFaite)
        p.Paint = function(s, w, h)
            local col = Color(44, 54, 60)
            if bFaite then col = Color(38, 90, 62)
            elseif bAujourdhui then col = s:IsHovered() and Color(216, 62, 62) or Color(176, 42, 44) end
            draw.RoundedBox(6, 0, 0, w, h, col)
            draw.SimpleText(tostring(i), "DermaLarge", w / 2, h / 2 - 6, (i > iJour and not bFaite) and Color(120, 128, 134) or color_white,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if bFaite then
                draw.SimpleText("ouvert", "DermaDefault", w / 2, h - 14, Color(190, 235, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif bAujourdhui then
                draw.SimpleText("ouvrir", "DermaDefault", w / 2, h - 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        p.DoClick = function()
            net.Start("SunsetSaisons:AventOuvrir")
            net.SendToServer()
        end
    end
end

-- ---------------------------------------------------------------------------
-- Bonnet de Noel : un seul modele client, deplace sur chaque joueur qui l'a gagne
-- ---------------------------------------------------------------------------
local B = NO.Bonnet
local eBonnet
local DIST_BONNET = 2000 * 2000     -- au-dela, le bonnet fait quelques pixels : on ne le dessine pas

local function DessinerBonnet(pPlayer)
    if not pPlayer:GetNWBool("Saisons.Bonnet", false) then return end
    if pPlayer:GetPos():DistToSqr(EyePos()) > DIST_BONNET then return end
    local iAtt = pPlayer:LookupAttachment("eyes")
    if iAtt <= 0 then return end
    local tAtt = pPlayer:GetAttachment(iAtt)
    if not tAtt then return end
    if not IsValid(eBonnet) then
        eBonnet = ClientsideModel(B.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(eBonnet) then return end
        eBonnet:SetNoDraw(true)
        if B.Echelle ~= 1 then eBonnet:SetModelScale(B.Echelle, 0) end
    end
    local a = tAtt.Ang
    eBonnet:SetPos(tAtt.Pos + a:Up() * B.Haut - a:Forward() * B.Arriere)
    eBonnet:SetAngles(a)
    eBonnet:SetupBones()
    eBonnet:DrawModel()
end

-- ---------------------------------------------------------------------------
-- Carillon du marche de Noel : une verification par seconde, joue seulement a proximite
-- ---------------------------------------------------------------------------
local MA = NO.Marche
local PA = C.Patinoire
local sonCarillon

local function ArreterCarillon()
    if sonCarillon then
        sonCarillon:Stop()
        sonCarillon = nil
    end
end

local function Carillon()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local fVol = VolumeSons() * MA.Volume
    local vEye = EyePos()
    local fDist = math.min(MA.Pos:Distance(vEye), PA.Pos:Distance(vEye))     -- aussi autour de la patinoire
    if fDist > MA.RayonSon or fVol <= 0 then
        ArreterCarillon()
        return
    end
    if not sonCarillon then
        sonCarillon = CreateSound(pLocal, MA.Son)
        if sonCarillon then sonCarillon:PlayEx(0, 100) end
    end
    if sonCarillon then sonCarillon:ChangeVolume(fVol * (1 - fDist / MA.RayonSon), 1) end
end

-- ---------------------------------------------------------------------------
-- Messages du serveur
-- ---------------------------------------------------------------------------
net.Receive("SunsetSaisons:Noel", function()
    local n = net.ReadUInt(4)
    if n == M_TRAINEAU then
        local iRoute, fDebut, fDuree = net.ReadUInt(4), net.ReadFloat(), net.ReadFloat()
        DemarrerTraineau(iRoute, fDebut, fDuree)
        Chat("Le traîneau du Père Noël traverse le centre-ville ! Écoute les grelots, il va lâcher des cadeaux.")
    elseif n == M_FEU then
        local fDebut, fDuree, bFinale = net.ReadFloat(), net.ReadFloat(), net.ReadBool()
        DemarrerFeu(fDebut, fDuree, bFinale)
    elseif n == M_AVIS_FEU then
        local bFinale, fDebut = net.ReadBool(), net.ReadFloat()
        AnnoncerFeu(fDebut, fDebut + 1, bFinale)
        Chat(bFinale and "Dernier feu d'artifice dans 5 minutes au centre-ville : rendez-vous pour le passage à la nouvelle année !"
            or "Feu d'artifice dans 5 minutes au centre-ville !")
    elseif n == M_TEMPETE then
        Chat(net.ReadBool() and "Une tempête de neige s'abat sur la ville, prudence sur la route !" or "La tempête se calme.")
    elseif n == M_AVENT then
        local bOuvert, iJour, iMasque = net.ReadBool(), net.ReadUInt(5), net.ReadUInt(24)
        OuvrirAvent(bOuvert, iJour, iMasque)
    elseif n == M_AVENT_GAIN then
        local iJour, iArgent, iCoins = net.ReadUInt(5), net.ReadUInt(20), net.ReadUInt(12)
        surface.PlaySound("sunseteasy_saisons/cadeau_trouve_v2.wav")
        Chat("Case du " .. iJour .. " décembre : ", colGain, "+" .. iArgent .. " €" .. (iCoins > 0 and (" et +" .. iCoins .. " Suncoins") or ""))
    elseif n == M_BONNET then
        Chat(net.ReadString() .. " a trouvé tous les cadeaux et gagne le bonnet de Noël !")
    elseif n == M_CADEAU then
        local v, iArgent = net.ReadVector(), net.ReadUInt(20)
        surface.PlaySound("sunseteasy_saisons/cadeau_trouve_v2.wav")
        Explosion(v + Vector(0, 0, 30), tCouleurs[math.random(#tCouleurs)], 0.2)
        Chat("Cadeau du Père Noël : ", colGain, "+" .. iArgent .. " €")
    end
end)

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local bConseil = false

local function Etat()
    if SunsetSaisons.bHiver then
        if not bConseil then
            bConseil = true
            timer.Simple(45, function()
                if SunsetSaisons.bHiver then Chat("Regarde la neige par terre et appuie sur E pour faire une boule de neige !") end
            end)
        end
        hook.Add("PostPlayerDraw", "SunsetSaisons:Bonnet", DessinerBonnet)
    else
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Bonnet")
        FinTraineau()
    end
end

local function Periode(sPeriode)
    if sPeriode == "noel" then
        timer.Create("SunsetSaisons:Carillon", 1, 0, Carillon)
        hook.Add("HUDPaint", "SunsetSaisons:BandeauFeu", BandeauFeu)
    else
        timer.Remove("SunsetSaisons:Carillon")
        hook.Remove("HUDPaint", "SunsetSaisons:BandeauFeu")
        ArreterCarillon()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Noel", Etat)
hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Noel", Periode)

