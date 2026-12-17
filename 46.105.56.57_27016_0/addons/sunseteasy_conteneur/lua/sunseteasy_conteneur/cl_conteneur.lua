-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/sunseteasy_conteneur/cl_conteneur.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : HUD, GPS, invites, camera de decoupe, disqueuse, etincelles, sons

      - rappel en bas de l'ecran tant qu'un conteneur est en ville, dans le
        style "Epure" du HUD depuis le 13/12/2026 (plus de capsule : un trait
        de couleur, l'icone et du texte sans fond) : "Conteneur en ville",
        [F2] GPS, distance ; il ne passe en version longue ("CONTENEUR
        BRAQUABLE EN VILLE", "Attention, votre vie peut etre en danger") que
        quelques secondes quand le joueur appuie sur F2 ;
      - GPS (F2) : repere au-dessus du conteneur, colle au bord de l'ecran avec
        une fleche quand il est hors champ ;
      - "Maintenir E" en visant le cadenas / la mallette, barre de progression ;
      - pendant la decoupe : vue a la 3e personne, disqueuse dans la main droite
        (modele fait maison, disque qui tourne), arme cachee, gerbe d'etincelles,
        lumiere orange, son de disqueuse ; tout s'arrete si le joueur meurt.
]]--

local C = SunsetConteneur.Config
local S = SunsetConteneur
local K = C.Couleurs
local P = S.P
local FERME, OUVERTURE, OUVERT, PILLE = S.FERME, S.OUVERTURE, S.OUVERT, S.PILLE
local A_ARRIVEE, A_BRAQUAGE, A_PILLE, A_PARTI = 1, 2, 3, 4

local matIcone = Material("sunseteasy_conteneur/icone.png", "smooth mips")
local matSpark = "effects/spark"

-- ---------------------------------------------------------------------------
-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetConteneur_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetConteneur:Polices", function() tPolices = {} end)
local function X(v) return math.Round(v / 1920 * ScrW()) end
S.Police, S.X = Police, X

local function Metres(f) return math.floor(f * 0.01905 + 0.5) end

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : SunsetConteneur:HUD 152 Ko/s de dechets (~1,2 Ko
-- par image), surtout 5 a 7 Color() neuves par image (capsule, touche, halo, melange). Les couleurs fixes
-- sont creees une fois ; les couleurs calculees sont ecrites dans des couleurs reutilisees, avec le meme
-- plafond a 255 que Color(). Toutes sont lues tout de suite par le dessin (rien ne les garde) : meme rendu.
local function Teinte(col, r, g, b, a)
    col.r, col.g, col.b, col.a = math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255), math.min(tonumber(a or 255), 255)
    return col
end
local cMelange = Color(0, 0, 0)
local cToucheOmbre, cToucheBord, cBleu = Color(0, 0, 0, 120), Color(255, 255, 255, 30), Color(32, 37, 66)

-- = Color(Lerp(...)) dans cMelange (le resultat est lu tout de suite)
local function Melange(a, b, t)
    return Teinte(cMelange, Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
end
local function NomTouche()
    return string.upper(input.GetKeyName(C.ToucheGPS) or "F2")
end

-- ---------------------------------------------------------------------------
-- Etat connu du client (annonces du serveur + entite toujours transmise)
-- ---------------------------------------------------------------------------
local tInfo = nil        -- { pos, lieu, recu, deplie, braquage }
local bGPS = false

local function Conteneur()
    return S:Actif()
end

net.Receive("SunsetConteneur:Annonce", function()
    local iType = net.ReadUInt(3)
    local fNow = CurTime()
    if iType == A_ARRIVEE then
        local v, sLieu = net.ReadVector(), net.ReadString()
        -- 12/12/2026 : capsule directement repliee ; elle ne se deplie que si le joueur appuie sur F2
        tInfo = { pos = v, lieu = sLieu, recu = fNow, deplie = 0 }
        bGPS = false
        surface.PlaySound("sunseteasy_conteneur/arrivee.wav")
        chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Un conteneur est arrivé en ville" ..
            (sLieu ~= "" and (" (" .. sLieu .. ")") or "") .. " ! Braquez-le pour gagner son contenu. ",
            K.Gris, "(" .. NomTouche() .. " : GPS)")
    elseif iType == A_BRAQUAGE then
        local v = net.ReadVector()
        tInfo = tInfo or { pos = v, lieu = "", recu = fNow }
        tInfo.pos, tInfo.braquage = v, fNow
        chat.AddText(K.Rouge, "[Conteneur] ", color_white, "Braquage en cours : le cadenas du conteneur est attaqué !")
    elseif iType == A_PILLE then
        -- qui a gagne et son gain
        local i, sNom, sArgent, iSC = net.ReadUInt(4), net.ReadString(), net.ReadString(), net.ReadUInt(16)
        local R = S:Rarete(i)
        if R then
            -- apres l'ouverture de la mallette (pas de rarete devoilee avant le pop-up du gagnant)
            timer.Simple(C.DelaiPopup or 1.4, function()
                chat.AddText(K.Ambre, "[Conteneur] ", color_white, sNom .. " a braqué le conteneur : lot ", R.couleur, S.Maj(R.nom),
                    color_white, ", + " .. sArgent .. (iSC > 0 and (" et + " .. iSC .. " Suncoins") or "") .. (i >= 3 and " !" or "."))
            end)
        end
        tInfo, bGPS = nil, false
    elseif iType == A_PARTI then
        local sRaison = net.ReadString()
        if sRaison == "reparti" then
            chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Le conteneur est reparti : personne ne l'a braqué à temps.")
        elseif sRaison == "retire" then
            chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Le conteneur a été retiré.")
        end
        tInfo, bGPS = nil, false
    end
end)

-- F2 : GPS vers le conteneur
hook.Add("PlayerButtonDown", "SunsetConteneur:GPS", function(p, iTouche)
    if iTouche ~= C.ToucheGPS or p ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if not S:Concerne(p) then return end
    local ent = Conteneur()
    if not ent and not tInfo then return end
    bGPS = not bGPS
    surface.PlaySound(bGPS and "buttons/button24.wav" or "buttons/button16.wav")
    if tInfo then tInfo.deplie = math.max(tInfo.deplie or 0, CurTime() + 4) end
end)

-- ---------------------------------------------------------------------------
-- Dessin : outils. Style « Épuré » (13/12/2026), le même que le HUD et les
-- notifications : plus de capsule ni de fond. Du texte avec un fin contour
-- sombre et l'ombre du HUD, un petit trait de couleur debout, des rectangles.
-- Seules les touches gardent leur petit fond (comme le rappel F1 / F4 / F6).
-- ---------------------------------------------------------------------------

-- Texte sans fond : contour fin (4 passes), ombre, puis le texte. Renvoie sa largeur.
-- ay : centre par defaut (TEXT_ALIGN_TOP / TEXT_ALIGN_BOTTOM sinon).
local function TexteE(sTexte, sP, x, y, c, ax, ay)
    surface.SetFont(sP)
    local tw, th = surface.GetTextSize(sTexte)
    if ax == TEXT_ALIGN_CENTER then x = x - tw / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - tw end
    if ay == TEXT_ALIGN_BOTTOM then y = y - th elseif ay ~= TEXT_ALIGN_TOP then y = y - th / 2 end
    x, y = math.ceil(x), math.ceil(y)
    local o1, o2 = math.max(1, X(1)), math.max(1, X(2))
    surface.SetTextColor(0, 0, 0, 160)
    surface.SetTextPos(x - o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x + o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x, y - o1) surface.DrawText(sTexte)
    surface.SetTextPos(x, y + o1) surface.DrawText(sTexte)
    surface.SetTextColor(0, 0, 0, 215)
    surface.SetTextPos(x + o1, y + o2) surface.DrawText(sTexte)
    surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
    surface.SetTextPos(x, y) surface.DrawText(sTexte)
    return tw
end

-- Gris des textes secondaires : plus clair que K.Gris, qui se perd sans fond derriere lui
local cGrisClair = Color(204, 209, 232)

local function LargeurTexte(sTexte, sP)
    surface.SetFont(sP)
    return (surface.GetTextSize(sTexte))
end

-- Trait de couleur debout (piste sombre dessous) ; renvoie sa largeur
local function Trait(x, y, h, c, iAlpha)
    local w = math.max(3, X(3))
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(c.r, c.g, c.b, iAlpha or 255)
    surface.DrawRect(x, y, w, h)
    return w
end

-- Icone du conteneur avec son ombre, coin haut gauche en (x, y)
local function Icone(x, y, iT)
    x, y = math.Round(x), math.Round(y)
    surface.SetMaterial(matIcone)
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawTexturedRect(x + math.max(1, X(1)), y + math.max(1, X(2)), iT, iT)
    surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRect(x, y, iT, iT)
end

-- Touche dessinee comme une touche de clavier ; renvoie la largeur
local function LargeurTouche(sTexte)
    return math.max(LargeurTexte(sTexte, Police("Bold", 15)) + X(14), X(28))
end

local function Touche(x, y, sTexte)
    local sP = Police("Bold", 15)
    local w, h = LargeurTouche(sTexte), X(26)
    x = math.Round(x)
    draw.RoundedBox(X(6), x, y - h / 2 + X(2), w, h, cToucheOmbre)
    draw.RoundedBox(X(6), x, y - h / 2, w, h, cToucheBord)
    draw.RoundedBox(X(5), x + 1, y - h / 2 + 1, w - 2, h - 3, cBleu)
    draw.SimpleText(sTexte, sP, x + w / 2, y - X(1), K.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w
end

-- ---------------------------------------------------------------------------
-- Repere GPS (au-dessus du conteneur, au bord de l'ecran s'il est hors champ)
-- ---------------------------------------------------------------------------
local tFleche = { {}, {}, {} }
local cFlecheOmbre = Color(0, 0, 0, 170)
local function Fleche(x, y, fAng, fT, c)
    local cs, sn = math.cos(fAng), math.sin(fAng)
    local function Pt(t, fx, fy) t.x, t.y = x + fx * cs - fy * sn, y + fx * sn + fy * cs end
    Pt(tFleche[1], fT, 0)
    Pt(tFleche[2], -fT * 0.6, fT * 0.75)
    Pt(tFleche[3], -fT * 0.6, -fT * 0.75)
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tFleche)
end

local vLeve = Vector(0, 0, 118)
-- SUNSET PERF 30/10/2026 : vPos + vLeve et vCible - EyePos() calcules dans 2 Vector reutilises (memes
-- additions composante par composante ; ToScreen, Dot ne gardent pas le Vector) : 2 Vector de moins par image.
local vCible, vRel = Vector(0, 0, 0), Vector(0, 0, 0)
local function DessinerGPS(vPos, fDist, cAccent, fNow)
    local w, h = ScrW(), ScrH()
    vCible:Set(vPos)
    vCible:Add(vLeve)
    vRel:Set(vCible)
    vRel:Sub(EyePos())
    local aOeil = EyeAngles()
    local sc = vCible:ToScreen()
    local x, y = sc.x, sc.y
    local iMarge = X(80)
    local fAng
    if vRel:Dot(aOeil:Forward()) <= 0 or x < iMarge or x > w - iMarge or y < iMarge or y > h - iMarge then
        local dx, dy = vRel:Dot(aOeil:Right()), -vRel:Dot(aOeil:Up())
        local l = math.sqrt(dx * dx + dy * dy)
        if l < 0.001 then dx, dy, l = 0, 1, 1 end
        dx, dy = dx / l, dy / l
        local cx, cy = w / 2, h / 2
        local k = math.min((cx - iMarge) / math.max(math.abs(dx), 0.0001), (cy - iMarge) / math.max(math.abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fAng = math.atan2(dy, dx)
    end
    -- l'icone seule (plus de disque sombre ni de halo), soulignee d'un trait de couleur qui pulse ;
    -- la fleche si le conteneur est hors champ
    local r = X(24)
    Icone(x - r, y - r, r * 2)
    local wS, hS = X(30), math.max(3, X(3))
    local xS, yS = math.Round(x - wS / 2), math.Round(y + r - X(4))
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(xS, yS, wS, hS)
    surface.SetDrawColor(cAccent.r, cAccent.g, cAccent.b, 130 + 125 * math.abs(math.sin(fNow * 3)))
    surface.DrawRect(xS, yS, wS, hS)
    if fAng then
        local fx, fy = x + math.cos(fAng) * (r + X(14)), y + math.sin(fAng) * (r + X(14))
        Fleche(fx + math.max(1, X(1)), fy + math.max(1, X(2)), fAng, X(10), cFlecheOmbre)
        Fleche(fx, fy, fAng, X(10), cAccent)
    end
    local iTy = y > h - X(140) and (y - r - X(42)) or (y + r + X(5))
    local sP = Police("Bold", 16)
    TexteE("Conteneur", sP, x, iTy, K.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    TexteE(Metres(fDist) .. " m", sP, x, iTy + X(19), cAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- ---------------------------------------------------------------------------
-- Rappel du bas de l'ecran (ligne courte ; version longue apres F2)
-- ---------------------------------------------------------------------------
local fDeplie = 0      -- animation 0 (courte) -> 1 (longue)

local function DessinerCapsule(ent, fNow, fDist)
    local sw, sh = ScrW(), ScrH()
    -- place en bas au centre, partagée avec le grade et le braquage des PNJ (lib Sunset)
    local Pile = Sunset and Sunset.Epure and Sunset.Epure.Pile
    local iEtat = IsValid(ent) and ent:GetEtat() or FERME
    local bBraquage = IsValid(ent) and IsValid(ent:GetDecoupeur())
    local bOuvert = iEtat == OUVERTURE or iEtat == OUVERT
    local bVeutDeplier = tInfo and (tInfo.deplie or 0) > fNow
    fDeplie = math.Approach(fDeplie, bVeutDeplier and 1 or 0, FrameTime() * 4)
    local e = fDeplie * fDeplie * (3 - 2 * fDeplie)

    local cAccent = (bBraquage or bOuvert) and K.Rouge or K.Ambre
    local sTouche = NomTouche()
    local sDist = Metres(fDist) .. " m"
    local kw = LargeurTouche(sTouche)
    local wTrait = math.max(3, X(3))
    -- le trait pulse pendant un braquage (il remplace le halo de l'ancienne capsule)
    local iTrait = bBraquage and (105 + 150 * math.abs(math.sin(fNow * 7))) or 255

    if e > 0.5 then
        -- version longue : trois lignes a droite de l'icone
        local sTitre = bBraquage and "BRAQUAGE EN COURS" or (bOuvert and "CONTENEUR FORCÉ : LA MALLETTE EST À PRENDRE" or "CONTENEUR BRAQUABLE EN VILLE")
        local sLigne = (bGPS and "Retirer le GPS" or "Mettre un GPS vers le conteneur") .. "   ·   " .. sDist
        local sDanger = "Attention, votre vie peut être en danger"
        local fTitre, fLigne, fPetit = Police("Bold", 20), Police("Bold", 16), Police("Bold", 15)
        local iIco, hBloc = X(46), X(74)
        local wBloc = math.max(LargeurTexte(sTitre, fTitre), kw + X(9) + LargeurTexte(sLigne, fLigne), LargeurTexte(sDanger, fPetit))
        local x = math.Round(sw / 2 - (wTrait + X(12) + iIco + X(12) + wBloc) / 2)
        local y = Pile and Pile("bc", "conteneur", 2, hBloc) or (sh - X(26) - hBloc)
        surface.SetAlphaMultiplier((e - 0.5) * 2)
        Trait(x, y, hBloc, cAccent, iTrait)
        Icone(x + wTrait + X(12), y + (hBloc - iIco) / 2, iIco)
        local tx = x + wTrait + X(12) + iIco + X(12)
        TexteE(sTitre, fTitre, tx, y + X(11), cAccent)
        Touche(tx, y + X(38), sTouche)
        TexteE(sLigne, fLigne, tx + kw + X(9), y + X(38), K.Texte)
        TexteE(sDanger, fPetit, tx, y + X(63), Melange(K.Rouge, K.Texte, 0.35))
        surface.SetAlphaMultiplier(1)
    else
        -- ligne courte : trait, icone, « Conteneur en ville », [F2] GPS, distance
        local sP = Police("Bold", 17)
        local sTxt = bBraquage and "Braquage en cours" or (bOuvert and "Conteneur forcé" or "Conteneur en ville")
        local sGPS = bGPS and "GPS actif" or "GPS"
        local iIco, hLigne = X(28), X(28)
        local twTxt, twGPS = LargeurTexte(sTxt, sP), LargeurTexte(sGPS, sP)
        local w = wTrait + X(10) + iIco + X(10) + twTxt + X(14) + kw + X(8) + twGPS + X(16) + LargeurTexte(sDist, sP)
        local x = math.Round(sw / 2 - w / 2)
        local cy = Pile and (Pile("bc", "conteneur", 2, hLigne) + hLigne / 2) or (sh - X(49))
        surface.SetAlphaMultiplier(1 - e * 2)
        Trait(x, cy - hLigne / 2, hLigne, cAccent, iTrait)
        x = x + wTrait + X(10)
        Icone(x, cy - iIco / 2, iIco)
        x = x + iIco + X(10)
        TexteE(sTxt, sP, x, cy, (bBraquage or bOuvert) and K.Rouge or K.Texte)
        x = x + twTxt + X(14)
        Touche(x, cy, sTouche)
        x = x + kw + X(8)
        TexteE(sGPS, sP, x, cy, bGPS and K.Vert or cGrisClair)
        TexteE(sDist, sP, x + twGPS + X(16), cy, K.Ambre)
        surface.SetAlphaMultiplier(1)
    end
end

-- ---------------------------------------------------------------------------
-- Invite "Maintenir E" et barre de progression de celui qui agit
-- ---------------------------------------------------------------------------
local function DessinerAction(ent, lp, fNow)
    local sw, sh = ScrW(), ScrH()
    local bDecoupe = ent:GetDecoupeur() == lp
    local bMallette = ent:GetOuvreur() == lp
    if bDecoupe or bMallette then
        -- une barre fine a la place de l'anneau (rien que des rectangles)
        local f = math.Clamp(bDecoupe and S:Progression(ent) or S:ProgressionMallette(ent), 0, 1)
        local cx, cy = sw / 2, math.Round(sh * 0.64)
        local wB, hB = X(240), math.max(4, X(5))
        local xB = math.Round(cx - wB / 2)
        TexteE(bDecoupe and "DÉCOUPE DU CADENAS" or "OUVERTURE DE LA MALLETTE", Police("Bold", 20), cx, cy - X(20), K.Texte, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(xB - 1, cy - 1, wB + 2, hB + 2)
        surface.SetDrawColor(Melange(K.Ambre, K.Orange, f))
        surface.DrawRect(xB, cy, math.Round(wB * f), hB)
        TexteE(math.floor(f * 100) .. " %", Police("Bold", 18), xB + wB + X(12), cy + hB / 2, K.Texte)
        TexteE("Garde E enfoncé", Police("Bold", 15), cx, cy + hB + X(16), cGrisClair, TEXT_ALIGN_CENTER)
        return
    end

    local sQuoi = S:Vise(lp, ent)
    if not sQuoi then return end
    local cx, cy = sw / 2, math.Round(sh * 0.58)
    local sTexte, cTexte = nil, K.Texte
    if S:MetierInterdit(lp) then
        sTexte, cTexte = "Ton métier ne peut pas braquer ce conteneur", cGrisClair
    elseif sQuoi == "cadenas" then
        local q = ent:GetDecoupeur()
        if IsValid(q) then
            sTexte, cTexte = "Quelqu'un découpe déjà le cadenas", cGrisClair
        else
            local fA = ent:GetAcquis()
            sTexte = "Maintenir pour découper le cadenas" .. (fA > 0 and (" (" .. math.floor(fA * 100) .. " %)") or "")
        end
    elseif sQuoi == "mallette" then
        sTexte = IsValid(ent:GetOuvreur()) and "Quelqu'un force déjà la mallette" or "Maintenir pour forcer la mallette"
        if IsValid(ent:GetOuvreur()) then cTexte = cGrisClair end
    end
    if not sTexte then return end
    -- la touche E puis le texte, sans capsule
    local sP = Police("Bold", 19)
    local bTouche = cTexte == K.Texte
    local kw = bTouche and (LargeurTouche("E") + X(10)) or 0
    local x = math.Round(cx - (kw + LargeurTexte(sTexte, sP)) / 2)
    if bTouche then Touche(x, cy, "E") end
    TexteE(sTexte, sP, x + kw, cy, cTexte)
end

hook.Add("HUDPaint", "SunsetConteneur:HUD", function()
    local ent = Conteneur()
    if not ent then
        -- plus de conteneur actif (pille, parti) : on oublie l'annonce ; delai de grace
        -- si l'annonce d'arrivee est passee avant l'entite
        if tInfo and CurTime() - (tInfo.recu or 0) > 4 then tInfo, bGPS = nil, false end
        if not tInfo then return end
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fNow = CurTime()

    -- metiers non concernes (Mairie, Police & Pompier, Services Publics, Fun, Legal sauf Citoyen) :
    -- ni capsule ni GPS ; seulement "ton metier ne peut pas braquer" s'ils visent le cadenas
    if not S:Concerne(lp) then
        bGPS = false
        if IsValid(ent) and lp:Alive() then DessinerAction(ent, lp, fNow) end
        return
    end

    if ent and not tInfo then
        tInfo = { pos = ent:GetPos(), lieu = ent:GetLieu(), recu = 0, deplie = 0 }   -- arrive apres l'annonce
    end
    local vPos = IsValid(ent) and ent:GetPos() or tInfo.pos
    local fDist = lp:GetPos():Distance(vPos)

    if lp:Alive() then
        if bGPS and fDist > C.GPSCacheDistance then
            local bRouge = IsValid(ent) and (IsValid(ent:GetDecoupeur()) or ent:GetEtat() ~= FERME)
            DessinerGPS(vPos, fDist, bRouge and K.Rouge or K.Ambre, fNow)
        end
        if IsValid(ent) then DessinerAction(ent, lp, fNow) end
    end
    DessinerCapsule(ent, fNow, fDist)
end)

-- ---------------------------------------------------------------------------
-- Camera de decoupe (3e personne, par-dessus l'epaule droite)
-- ---------------------------------------------------------------------------
local fCam, entCam = 0, nil
local tTraceCam = { mask = MASK_SOLID_BRUSHONLY, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }

hook.Add("CalcView", "SunsetConteneur:Camera", function(p, vOrigine, aAngles, fFov)
    if not C.CameraDecoupe then return end
    local ent = next(S.Liste) and S:EstDecoupeur(p)
    local ft = FrameTime()
    if ent then
        entCam = ent
        fCam = math.min(1, fCam + ft * 2.5)
    else
        fCam = math.max(0, fCam - ft * 3)
    end
    if fCam <= 0 or not IsValid(entCam) then return end
    local e = fCam * fCam * (3 - 2 * fCam)
    local fT = RealTime()
    local vVise = entCam:LocalToWorld(Vector(62, 12, 42))
    local vLocal = Vector(104, 58 + 6 * math.sin(fT * 0.35), 64 + 3 * math.sin(fT * 0.5))
    local vCam = entCam:LocalToWorld(vLocal)
    tTraceCam.start, tTraceCam.endpos = vVise, vCam
    local tr = util.TraceHull(tTraceCam)
    if tr.Hit then vCam = tr.HitPos end
    local aCam = (vVise - vCam):Angle()
    return {
        origin = LerpVector(e, vOrigine, vCam),
        angles = LerpAngle(e, aAngles, aCam),
        fov = fFov,
        drawviewer = e > 0.15,
    }
end)

-- le regard reste pointe sur le cadenas (la pose des bras suit la visee)
hook.Add("CreateMove", "SunsetConteneur:Visee", function(cmd)
    if next(S.Liste) == nil then return end
    local lp = LocalPlayer()
    local ent = S:EstDecoupeur(lp)
    if not ent then return end
    cmd:SetViewAngles((ent:LocalToWorld(P.CadenasVisee) - lp:EyePos()):Angle())
end)

-- ---------------------------------------------------------------------------
-- Disqueuse dans la main droite (vue par tout le monde), arme cachee
-- ---------------------------------------------------------------------------
local cvDisqueuse = CreateClientConVar("conteneur_disqueuse", "0 0 0 0 0 0", true, false,
    "Recalage de la disqueuse dans la main : x y z pitch yaw roll (repere de la main)")
local vDecal, aDecal = Vector(), Angle()
local function LireDecalage()
    local t = string.Explode(" ", string.Trim(cvDisqueuse:GetString()))
    vDecal = Vector(tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0)
    aDecal = Angle(tonumber(t[4]) or 0, tonumber(t[5]) or 0, tonumber(t[6]) or 0)
end
LireDecalage()
cvars.AddChangeCallback("conteneur_disqueuse", LireDecalage, "SunsetConteneur")

local tDisqueuses = {}   -- [joueur] = modele client
local tPointCoupe = {}   -- [joueur] = position du point de contact du disque (image courante)
local tArmesCachees = {} -- [arme] = ancien RenderOverride (false si aucun)
local function RienDessiner() end

hook.Add("PostPlayerDraw", "SunsetConteneur:Disqueuse", function(p)
    if next(S.Liste) == nil then return end
    if not S:EstDecoupeur(p) then return end
    local m = tDisqueuses[p]
    if not IsValid(m) then
        m = ClientsideModel(C.ModeleDisqueuse, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
        m:SetNoDraw(true)
        tDisqueuses[p] = m
    end
    local iMain = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local mat = iMain and p:GetBoneMatrix(iMain)
    if not mat then return end
    local vPos, aAng = LocalToWorld(vDecal, aDecal, mat:GetTranslation(), mat:GetAngles())
    m:SetPos(vPos)
    m:SetAngles(aAng)
    local iDisque = m.iDisque or m:LookupBone("disque")
    m.iDisque = iDisque
    if iDisque then m:ManipulateBoneAngles(iDisque, Angle((RealTime() * 1500) % 360, 0, 0)) end
    m:SetupBones()
    m:DrawModel()
    local iAtt = m.iCoupe or m:LookupAttachment("coupe")
    m.iCoupe = iAtt
    local att = iAtt and iAtt > 0 and m:GetAttachment(iAtt)
    tPointCoupe[p] = att and att.Pos or nil
end)

local function CacherArme(p, bCacher)
    local w = p:GetActiveWeapon()
    if bCacher and IsValid(w) and tArmesCachees[w] == nil then
        tArmesCachees[w] = w.RenderOverride or false
        w.RenderOverride = RienDessiner
    end
end

-- ---------------------------------------------------------------------------
-- Etincelles, lumiere, sons de la disqueuse
-- ---------------------------------------------------------------------------
local emetteur
local fReliquat = 0
local tSons = {}         -- [conteneur] = { boucle, pDecoupeur, fProchain }

local function Etincelles(ent, vPoint, fNombre)
    if not emetteur then emetteur = ParticleEmitter(vPoint, false) end
    if not emetteur then return end
    emetteur:SetPos(vPoint)
    local vAvant, vDroite, vHaut = ent:GetForward(), ent:GetRight(), ent:GetUp()
    fReliquat = fReliquat + fNombre
    while fReliquat >= 1 do
        fReliquat = fReliquat - 1
        local pr = emetteur:Add(matSpark, vPoint + VectorRand() * 0.4)
        if pr then
            local vDir = vAvant * math.Rand(0.3, 1.1) + vDroite * math.Rand(-0.7, 0.4) - vHaut * math.Rand(0.2, 1.0)
            pr:SetVelocity(vDir * math.Rand(90, 260))
            pr:SetDieTime(math.Rand(0.25, 0.8))
            pr:SetStartAlpha(255)
            pr:SetEndAlpha(0)
            pr:SetStartSize(math.Rand(0.5, 1.1))
            pr:SetEndSize(0)
            pr:SetStartLength(math.Rand(3, 9))
            pr:SetEndLength(0)
            pr:SetGravity(Vector(0, 0, -520))
            pr:SetAirResistance(18)
            pr:SetCollide(true)
            pr:SetBounce(0.35)
            pr:SetColor(255, math.random(150, 215), math.random(60, 110))
        end
    end
end

local function ArreterSon(ent, t)
    if t.boucle then t.boucle:Stop() end
    if IsValid(ent) then
        sound.Play("vehicles/digger_grinder_stop1.wav", ent:LocalToWorld(P.Coupe), 75, 135, 0.7)
    end
    tSons[ent] = nil
end

hook.Add("Think", "SunsetConteneur:Disqueuse", function()
    -- armes cachees : on rend celles dont le porteur ne decoupe plus
    for w, ancien in pairs(tArmesCachees) do
        local o = IsValid(w) and w:GetOwner()
        if not IsValid(w) or not IsValid(o) or not S:EstDecoupeur(o) or o:GetActiveWeapon() ~= w then
            if IsValid(w) then w.RenderOverride = ancien or nil end
            tArmesCachees[w] = nil
        end
    end
    for p, m in pairs(tDisqueuses) do
        if not IsValid(p) or not S:EstDecoupeur(p) then
            if IsValid(m) then m:Remove() end
            tDisqueuses[p], tPointCoupe[p] = nil, nil
        end
    end
    for ent, t in pairs(tSons) do
        if not IsValid(ent) or not IsValid(ent:GetDecoupeur()) or ent:GetDecoupeur() ~= t.p then ArreterSon(ent, t) end
    end
    if next(S.Liste) == nil then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fNow = CurTime()
    local ft = FrameTime()
    for ent in pairs(S.Liste) do
        local p = IsValid(ent) and ent:GetEtat() == FERME and ent:GetDecoupeur()
        if IsValid(p) then
            CacherArme(p, true)
            local vCoupe = ent:LocalToWorld(P.Coupe)
            local bPres = lp:GetPos():DistToSqr(vCoupe) < 1600 * 1600
            if bPres then
                local vDisque = tPointCoupe[p]
                if vDisque and vDisque:DistToSqr(vCoupe) < 30 * 30 then
                    Etincelles(ent, vDisque, ft * 70)
                end
                Etincelles(ent, vCoupe, ft * 45)
                local d = DynamicLight(ent:EntIndex() + 4096)
                if d then
                    d.pos = vCoupe + ent:GetForward() * 6
                    d.r, d.g, d.b = 255, 150, 60
                    d.brightness = math.Rand(1.2, 2.6)
                    d.decay = 2000
                    d.size = math.Rand(70, 110)
                    d.dietime = fNow + 0.1
                end
            end
            local t = tSons[ent]
            if not t then
                local b = CreateSound(p, "vehicles/digger_grinder_loop1.wav")
                t = { boucle = b, p = p, fProchain = fNow + 0.4 }
                tSons[ent] = t
                if b then
                    b:SetSoundLevel(80)
                    b:PlayEx(0.2, 80)
                    b:ChangeVolume(0.75, 0.4)
                    b:ChangePitch(135, 0.5)
                end
            end
            if bPres and fNow >= t.fProchain then
                t.fProchain = fNow + math.Rand(0.22, 0.55)
                sound.Play("npc/manhack/grind" .. math.random(1, 5) .. ".wav", vCoupe, 74, math.random(122, 145), 0.55)
            end
        end
    end
end)

function S.OnConteneurRetire(ent)
    local t = tSons[ent]
    if t then ArreterSon(ent, t) end
end

-- Le HUD d'armes / viseur disparait pendant la decoupe (vue a la 3e personne)
hook.Add("HUDShouldDraw", "SunsetConteneur:Viseur", function(sNom)
    if sNom ~= "CHudCrosshair" or next(S.Liste) == nil then return end
    local lp = LocalPlayer()
    if IsValid(lp) and S:EstDecoupeur(lp) then return false end
end)

