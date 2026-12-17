-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/sunseteasy_ppa/cl_hud.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : HUD de l'epreuve, en bas au centre de l'ecran

    Style "Epure" du serveur (13/12/2026) : pas de capsule, textes contoures
    et trait de couleur (outils Sunset.Epure de la lib), range avec les autres
    affichages du bas de l'ecran (Pile "bc").
      - une ligne : cibles touchees, erreurs (petits carres gris -> rouges), et
        dessous la barre fine du temps restant pour la cible en cours ;
      - le compte a rebours au milieu de l'ecran ;
      - le resultat a la place de la ligne pendant quelques secondes.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config
local K = C.Couleurs

local ETAT_DEBUT, ETAT_CIBLE, ETAT_FIN, ETAT_ERREUR, ETAT_LANCE = 1, 2, 3, 4, 5
local BITS_ETAT = 3

-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetPPA_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetPPA:Polices", function() tPolices = {} end)

local function X(v) return math.Round(v / 1920 * ScrW()) end

-- Majuscules qui gardent les accents (string.upper laisse "é" tel quel)
local tAccents = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û" }
local function Maj(s)
    s = string.upper(s or "")
    for a, b in pairs(tAccents) do s = string.gsub(s, a, b) end
    return s
end

-- Etat local de l'epreuve (affichage seulement : le serveur decide de tout)
local E = nil   -- { sPermis, iTotal, iMax, fDebut, iTouches, iErreurs, fExpire, fDelai, fTouche, tErreurs, fSecousse }
local R = nil   -- resultat affiche quelques secondes

local function Son(s, iPitch, fVol)
    local p = LocalPlayer()
    if IsValid(p) then p:EmitSound(s, 75, iPitch or 100, fVol or 0.8, CHAN_AUTO) end
end

net.Receive("SunsetPPA:Etat", function()
    local iType = net.ReadUInt(BITS_ETAT)
    if iType == ETAT_DEBUT then
        E = { sPermis = net.ReadString(), iTotal = net.ReadUInt(8), iMax = net.ReadUInt(4), eStand = net.ReadEntity(),
              fLimite = net.ReadFloat(), bAttente = true, iTouches = 0, iErreurs = 0, tErreurs = {} }
        R = nil
        if SunsetPPA.FermerMenu then SunsetPPA:FermerMenu() end
    elseif iType == ETAT_LANCE then
        if not E then return end
        E.bAttente = false
        E.fDebut = net.ReadFloat()
    elseif iType == ETAT_CIBLE then
        if not E then return end
        local iTouches = net.ReadUInt(8)
        if iTouches > E.iTouches then
            E.fTouche = CurTime()
            Son("buttons/blip1.wav", 150 + math.min(iTouches, 30) * 2)
        end
        E.iTouches = iTouches
        E.fExpire = net.ReadFloat()
        E.fDelai = net.ReadFloat()
    elseif iType == ETAT_ERREUR then
        if not E then return end
        E.iErreurs = net.ReadUInt(4)
        net.ReadString()
        E.tErreurs[E.iErreurs] = CurTime()
        E.fSecousse = CurTime()
        Son("buttons/button10.wav", 110, 0.55)
    elseif iType == ETAT_FIN then
        local tE = E or {}
        R = { bOk = net.ReadBool(), sRaison = net.ReadString(), iTouches = net.ReadUInt(8), iTotal = net.ReadUInt(8),
              fDebut = CurTime(), fFin = CurTime() + 4.5, sPermis = tE.sPermis, iErreurs = tE.iErreurs or 0, iMax = tE.iMax or C.ErreursMax }
        E = nil
        if R.bOk then
            Son("buttons/blip1.wav", 200)
            timer.Simple(0.12, function() Son("buttons/blip1.wav", 240) end)
            Son("garrysmod/save_load4.wav", 100)
        else
            Son("buttons/button8.wav", 90)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut se charger
-- apres ce fichier). "E" est deja l'etat de l'epreuve dans ce fichier.
local Ep

local cMelange = Color(255, 255, 255)
local function Melange(a, b, t)
    cMelange.r, cMelange.g, cMelange.b = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b)
    return cMelange
end

-- Erreurs : petits carres alignes a partir de x, creux tant que l'erreur n'est pas
-- commise, rouges ensuite (avec un petit sursaut)
local function LargeurErreurs(iMax)
    local s = math.max(6, Ep.U(9))
    return iMax * s + (iMax - 1) * Ep.U(5)
end

local function Erreurs(x, cy, iMax, iErreurs, tQuand, fNow)
    local s = math.max(6, Ep.U(9))
    local iPas = s + Ep.U(5)
    for i = 1, iMax do
        local px, py = math.Round(x + (i - 1) * iPas), math.Round(cy - s / 2)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(px - 1, py - 1, s + 2, s + 2)
        if i <= iErreurs then
            local t = math.Clamp((fNow - (tQuand[i] or 0)) / 0.25, 0, 1)
            local g = math.Round(Ep.U(3) * (1 - t))
            surface.SetDrawColor(K.Rouge.r, K.Rouge.g, K.Rouge.b, 255)
            surface.DrawRect(px - g, py - g, s + g * 2, s + g * 2)
        else
            surface.SetDrawColor(130, 136, 160, 255)
            surface.DrawRect(px, py, s, s)
            surface.SetDrawColor(26, 29, 46, 255)
            surface.DrawRect(px + 2, py + 2, s - 4, s - 4)
        end
    end
end

hook.Add("HUDPaint", "SunsetPPA:Epreuve", function()
    if not E and not R then return end
    Ep = Ep or (Sunset and Sunset.Epure)
    if not Ep then return end
    local U = Ep.U
    local sw, sh = ScrW(), ScrH()
    local fNow = CurTime()

    if E then
        local tP = C.Permis[E.sPermis] or {}
        local iMax = E.iMax or C.ErreursMax

        -- une ligne : EXAMEN PPA  3 / 10 cibles   ERREURS [] [] []
        local pPetit, pGros = Police("Bold", 13), Police("Bold", 19)
        local sExamen = "EXAMEN " .. Maj(tP.Nom or "PPA")
        local sCibles = E.iTouches .. " / " .. E.iTotal .. " cibles"
        local wExamen, wCibles, wErr = Ep.Largeur(sExamen, pPetit), Ep.Largeur(sCibles, pGros), Ep.Largeur("ERREURS", pPetit)
        local wLigne = wExamen + U(10) + wCibles + U(22) + wErr + U(9) + LargeurErreurs(iMax)
        local hLigne, hBarre = U(26), math.max(3, U(4))
        local h = hLigne + U(5) + hBarre
        local w = U(12) + wLigne

        local x, y = math.Round(sw / 2 - w / 2), Ep.Pile("bc", "ppa", 4, h)
        -- petite secousse a chaque erreur
        if E.fSecousse and fNow - E.fSecousse < 0.3 then
            x = x + math.Round(math.sin((fNow - E.fSecousse) * 60) * U(6) * (1 - (fNow - E.fSecousse) / 0.3))
        end

        Ep.Trait(x, y + U(2), h - U(2), K.Jaune)
        local tx, cy = x + U(12), y + hLigne / 2
        Ep.Texte(sExamen, pPetit, tx, cy + U(1), Ep.cGris)
        tx = tx + wExamen + U(10)
        local fTouche = E.fTouche and math.Clamp((fNow - E.fTouche) / 0.2, 0, 1) or 1
        Ep.Texte(sCibles, pGros, tx, cy, Melange(K.Jaune, Ep.cTexte, fTouche))
        tx = tx + wCibles + U(22)
        Ep.Texte("ERREURS", pPetit, tx, cy + U(1), Ep.cGris)
        Erreurs(tx + wErr + U(9), cy + U(1), iMax, E.iErreurs, E.tErreurs, fNow)

        -- temps restant pour la cible en cours
        local f, c = 0, K.Jaune
        if E.fExpire and E.fDelai and E.fDelai > 0 then
            f = math.Clamp((E.fExpire - fNow) / E.fDelai, 0, 1)
            if f <= 0.35 then c = Melange(K.Rouge, K.Jaune, f / 0.35) end
        end
        Ep.Barre(x + U(12), y + hLigne + U(5), wLigne, hBarre, f, c)

        -- en attente du bouton rouge du comptoir
        if E.bAttente then
            local a = (180 + 75 * math.sin(fNow * 5)) / 255
            Ep.Texte("Appuie sur E en visant le bouton rouge du comptoir", Police("Bold", 22), sw / 2, sh * 0.40, Ep.cTexte, TEXT_ALIGN_CENTER, nil, a)
            Ep.Texte("pour lancer les cibles jaunes", Police("Bold", 17), sw / 2, sh * 0.40 + U(30), K.Jaune, TEXT_ALIGN_CENTER)
            Ep.Texte(("%d erreurs maximum : tir raté ou cible trop lente"):format(iMax), Police("Bold", 14), sw / 2, sh * 0.40 + U(56), Ep.cGris, TEXT_ALIGN_CENTER)
            return
        end

        -- compte a rebours au centre de l'ecran
        if E.fDebut and fNow < E.fDebut then
            local fReste = E.fDebut - fNow
            local iReste = math.ceil(fReste)
            if E.iDernierBip ~= iReste then
                E.iDernierBip = iReste
                Son("buttons/blip1.wav", 90)
            end
            local t = 1 - (fReste - math.floor(fReste))          -- 0 -> 1 pendant chaque seconde
            local a = math.Clamp(1.4 - t, 0, 1)
            Ep.Texte(tostring(iReste), Police("Bold", 110), sw / 2, sh * 0.42 - U(12) * t, Ep.cTexte, TEXT_ALIGN_CENTER, nil, a)
            Ep.Texte("Touche les cibles jaunes le plus vite possible", Police("Bold", 19), sw / 2, sh * 0.42 + U(84), Ep.cTexte, TEXT_ALIGN_CENTER)
            Ep.Texte(("%d erreurs maximum : tir raté ou cible trop lente"):format(iMax), Police("Bold", 14), sw / 2, sh * 0.42 + U(110), Ep.cGris, TEXT_ALIGN_CENTER)
        elseif E.fDebut and E.iDernierBip ~= 0 then
            E.iDernierBip = 0
            Son("buttons/blip1.wav", 160)
        end
        return
    end

    if R then
        if fNow > R.fFin then R = nil return end
        local tP = C.Permis[R.sPermis or ""] or {}
        local a = math.Clamp((R.fFin - fNow) / 0.5, 0, 1) * math.Clamp((fNow - R.fDebut) / 0.2, 0, 1)
        local c = R.bOk and K.Vert or K.Rouge
        local sTitre = R.bOk and ("PERMIS OBTENU  ·  " .. Maj(tP.Nom or "PPA")) or "EXAMEN ÉCHOUÉ"
        local sLigne = R.bOk and "Valable jusqu'à ta déconnexion"
            or ((R.sRaison ~= "" and R.sRaison or "Annulé") .. ("  ·  %d / %d cibles"):format(R.iTouches, R.iTotal))
        local pTitre, pLigne = Police("Bold", 22), Police("Bold", 15)
        local hT, hL = U(28), U(22)
        local h = hT + hL
        local w = U(12) + math.max((Ep.Largeur(sTitre, pTitre)), (Ep.Largeur(sLigne, pLigne)))
        local x, y = math.Round(sw / 2 - w / 2), Ep.Pile("bc", "ppa", 4, h)

        Ep.Trait(x, y + U(3), h - U(6), c, a)
        Ep.Texte(sTitre, pTitre, x + U(12), y + hT / 2, c, nil, nil, a)
        Ep.Texte(sLigne, pLigne, x + U(12), y + hT + hL / 2, Ep.cTexte, nil, nil, a)
    end
end)

-- Halo sur le bouton du comptoir tant qu'il n'a pas ete presse
local matHalo = Material("sprites/light_glow02_add")
hook.Add("PostDrawTranslucentRenderables", "SunsetPPA:Bouton", function(bProf, bCiel)
    if bCiel or not E or not E.bAttente or not IsValid(E.eStand) then return end
    local vPos = E.eStand:LocalToWorld(C.Bouton)
    local f = 0.6 + 0.4 * math.sin(CurTime() * 5)
    render.SetMaterial(matHalo)
    render.DrawSprite(vPos, 22 * f + 10, 22 * f + 10, Color(255, 60, 60, 200 * f))
end)

-- Le viseur de l'arme d'examen doit rester visible meme si un HUD le masque
hook.Add("HUDShouldDraw", "SunsetPPA:Viseur", function(sNom)
    if sNom == "CHudCrosshair" and E then return true end
end)

