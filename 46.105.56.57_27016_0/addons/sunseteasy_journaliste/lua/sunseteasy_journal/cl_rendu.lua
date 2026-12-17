-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_rendu.lua
--[[
    SunsetEasyRP - Journaliste
    Client : dessin de la une (lecture et redaction)

    La page est mise en page sur 1536 x 1024 unites (SunsetJournal.Layout, calquee
    sur le modele) puis dessinee a l'echelle voulue. Les polices sont creees a la
    taille reelle en pixels (jamais de mise a l'echelle d'un texte deja rendu) et
    gardees en cache, comme le decoupage des textes en lignes.

    Le nom du journal est toujours l'image fixe materials/sunseteasy_journal/titre.png.
]]--

local C = SunsetJournal.Config
local L = SunsetJournal.Layout
local PW, PH = SunsetJournal.PAGE_W, SunsetJournal.PAGE_H

local INK = Color(22, 20, 18)
local INK_DOUX = Color(70, 66, 60)
local GRIS = Color(206, 204, 198)
local GRIS_LIGNE = Color(176, 174, 168)
local GRIS_TEXTE = Color(120, 118, 112)
local ORANGE = Color(255, 138, 40)
local ROUGE = Color(220, 40, 40)
local OMBRE = Color(0, 0, 0, 90)

local matPapier = Material("sunseteasy_journal/papier.jpg", "smooth")
local matTitre = Material("sunseteasy_journal/titre.png", "smooth mips")
local RATIO_TITRE = 1383 / 168      -- format reel de titre.png (la texture, elle, est agrandie en puissances de 2)

---------------------------------------------------------------------------
-- Polices (creees a la demande, par taille en pixels)
---------------------------------------------------------------------------
local tFamilles = {
    titre    = { font = "Times New Roman", weight = 900 },
    gras     = { font = "Times New Roman", weight = 700 },
    texte    = { font = "Georgia", weight = 400 },
    italique = { font = "Georgia", weight = 400, italic = true },
    ui       = { font = "Montserrat Medium", weight = 500 },
}
local tPolices = {}

function SunsetJournal.Police(sFamille, fTaille)
    local iTaille = math.Clamp(math.Round(fTaille), 6, 250)
    local sName = "SunsetJournal." .. sFamille .. "." .. iTaille
    if not tPolices[sName] then
        local f = tFamilles[sFamille]
        surface.CreateFont(sName, { font = f.font, size = iTaille, weight = f.weight, italic = f.italic, antialias = true, extended = true })
        tPolices[sName] = true
    end
    return sName
end
local Police = SunsetJournal.Police

---------------------------------------------------------------------------
-- Majuscules (accents compris)
---------------------------------------------------------------------------
local tMaj = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü",
    ["ç"] = "Ç", ["œ"] = "Œ", ["æ"] = "Æ", ["ÿ"] = "Ÿ",
}
local tMajCache = {}
function SunsetJournal.Majuscules(s)
    local r = tMajCache[s]
    if r then return r end
    r = string.upper(s)
    for k, v in pairs(tMaj) do r = string.gsub(r, k, v) end
    tMajCache[s] = r
    return r
end
local Maj = SunsetJournal.Majuscules

---------------------------------------------------------------------------
-- Decoupage en lignes (mots trop longs coupes), avec justification
---------------------------------------------------------------------------
local tLignesCache, iLignesCache = {}, 0

local function Couper(sWord, fLargeur)
    local tOut, sCur = {}, ""
    for _, iCode in utf8.codes(sWord) do
        local sChar = utf8.char(iCode)
        if sCur ~= "" and surface.GetTextSize(sCur .. sChar) > fLargeur then
            tOut[#tOut + 1] = sCur
            sCur = sChar
        else
            sCur = sCur .. sChar
        end
    end
    if sCur ~= "" then tOut[#tOut + 1] = sCur end
    return tOut
end

-- { { mots = { {s, w}, ... }, w = largeur, fin = derniere ligne du paragraphe } }
local function Lignes(sText, sFont, fLargeur)
    local sKey = sFont .. "\1" .. math.floor(fLargeur) .. "\1" .. sText
    local t = tLignesCache[sKey]
    if t then return t end

    surface.SetFont(sFont)
    local iEspace = surface.GetTextSize(" ")
    t = {}
    for sPara in string.gmatch(sText .. "\n", "(.-)\n") do
        local tLigne, fW = {}, 0
        local function Pousser(bFin)
            t[#t + 1] = { mots = tLigne, w = fW, fin = bFin }
            tLigne, fW = {}, 0
        end
        for sWord in string.gmatch(sPara, "%S+") do
            local tMorceaux = { sWord }
            if surface.GetTextSize(sWord) > fLargeur then tMorceaux = Couper(sWord, fLargeur) end
            for _, sMot in ipairs(tMorceaux) do
                local w = surface.GetTextSize(sMot)
                local fAvec = fW + (#tLigne > 0 and iEspace or 0) + w
                if #tLigne > 0 and fAvec > fLargeur then
                    Pousser(false)
                    fAvec = w
                end
                tLigne[#tLigne + 1] = { s = sMot, w = w }
                fW = fAvec
            end
        end
        Pousser(true)
    end

    iLignesCache = iLignesCache + 1
    if iLignesCache > 300 then tLignesCache, iLignesCache = {}, 0 end
    tLignesCache[sKey] = t
    return t
end

-- Texte dans un cadre ; renvoie true s'il deborde
local function Bloc(sText, sFont, x, y, w, h, col, fInterligne, bJustifie)
    local t = Lignes(sText, sFont, w)
    local iMax = math.max(math.floor(h / fInterligne), 1)
    surface.SetFont(sFont)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    local iEspace = surface.GetTextSize(" ")
    for i = 1, math.min(#t, iMax) do
        local tL = t[i]
        local fY = y + (i - 1) * fInterligne
        local n = #tL.mots
        local fGap = iEspace
        if bJustifie and not tL.fin and n > 1 and i < #t then
            local fMots = 0
            for _, m in ipairs(tL.mots) do fMots = fMots + m.w end
            fGap = (w - fMots) / (n - 1)
            if fGap > iEspace * 3 then fGap = iEspace end   -- ligne trop creuse : pas de justification
        end
        local fX = x
        for k, m in ipairs(tL.mots) do
            local s = m.s
            if i == iMax and #t > iMax and k == n then s = s .. "…" end
            surface.SetTextPos(math.Round(fX), math.Round(fY))
            surface.DrawText(s)
            fX = fX + m.w + fGap
        end
    end
    return #t > iMax
end
SunsetJournal.Bloc = Bloc

-- Plus grande taille (pas de 4) pour laquelle le texte tient sur une ligne
local tAjustCache, iAjustCache = {}, 0
local function Ajuster(sText, sFamille, fMax, fMin, fLargeur)
    local sKey = sFamille .. "\1" .. fMax .. "\1" .. fMin .. "\1" .. math.floor(fLargeur) .. "\1" .. sText
    local r = tAjustCache[sKey]
    if r then return r[1], r[2] end
    local sFont, fW
    for f = fMax, fMin, -4 do
        sFont = Police(sFamille, f)
        surface.SetFont(sFont)
        fW = surface.GetTextSize(sText)
        if fW <= fLargeur then break end
    end
    iAjustCache = iAjustCache + 1
    if iAjustCache > 200 then tAjustCache, iAjustCache = {}, 0 end
    tAjustCache[sKey] = { sFont, fW }
    return sFont, fW
end

-- Une ligne centree, a la plus grande taille qui tient dans la largeur
local function LigneCentree(sText, sFamille, fMax, fMin, x, y, w, h, col)
    local sFont, fW = Ajuster(sText, sFamille, fMax, fMin, w)
    surface.SetFont(sFont)
    local _, fH = surface.GetTextSize(sText)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    surface.SetTextPos(math.Round(x + (w - fW) / 2), math.Round(y + (h - fH) / 2))
    surface.DrawText(sText)
end

---------------------------------------------------------------------------
-- Elements
---------------------------------------------------------------------------
local function Rect(x, y, w, h, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawRect(x, y, w, h)
end

local function Cadre(x, y, w, h, col, e)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    for i = 0, (e or 1) - 1 do surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2) end
end

-- Barres grises "texte a venir" du modele
local function FausseLignes(x, y, w, h, fPas, fEp)
    local n = math.floor(h / fPas)
    for i = 0, n - 1 do
        local fW = (i % 5 == 4) and w * 0.62 or w
        Rect(x, y + i * fPas, fW, fEp, GRIS_LIGNE)
    end
end

local function Photo(sKey, x, y, w, h, s, sVide, bRedaction)
    if sKey == "" then
        if bRedaction then
            Rect(x, y, w, h, GRIS)
            Cadre(x, y, w, h, INK_DOUX)
            draw.SimpleText(sVide, Police("texte", 24 * s), x + w / 2, y + h / 2, INK_DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    local mat, sEtat, fImg = SunsetJournal.Photo(sKey)
    if mat then
        -- recadrage (jamais d'image ecrasee) d'apres le vrai format de la photo
        local fCadre = w / h
        local u0, v0, u1, v1 = 0, 0, 1, 1
        if fImg > fCadre then
            local k = fCadre / fImg
            u0, u1 = (1 - k) / 2, (1 + k) / 2
        else
            local k = fImg / fCadre
            v0, v1 = (1 - k) / 2, (1 + k) / 2
        end
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
    else
        Rect(x, y, w, h, GRIS)
        draw.SimpleText(sEtat == "absent" and "Photo indisponible" or "Chargement de la photo…", Police("italique", 18 * s),
            x + w / 2, y + h / 2, GRIS_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    Cadre(x, y, w, h, INK)
end

local function Publicite(iNum, x, y, w, h, s)
    local tPub = C.Publicites[(iNum - 1) % #C.Publicites + 1]
    if not tPub then return end
    local m = 10 * s
    Cadre(x + m, y + m, w - m * 2, h - m * 2, INK, math.max(math.Round(3 * s), 1))
    Cadre(x + m * 1.8, y + m * 1.8, w - m * 3.6, h - m * 3.6, INK, 1)
    LigneCentree(Maj(tPub.titre), "titre", 40 * s, 12 * s, x + m * 3, y + h * 0.22, w - m * 6, h * 0.22, INK)
    draw.SimpleText("— PUBLICITÉ —", Police("gras", 13 * s), x + w / 2, y + h * 0.16, INK_DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Bloc(tPub.texte, Police("italique", 19 * s), x + m * 4, y + h * 0.5, w - m * 8, h * 0.4, INK, 24 * s, false)
end

---------------------------------------------------------------------------
-- La une
--   ed   : edition (titre, photo, cote, articles + id, date, auteur, prix si publiee)
--   x, y : coin haut gauche, w : largeur (hauteur = w / 1.5)
--   o    : { redaction = true (cadres vides visibles), survol = id de zone, choix = id de zone,
--            auteur / auteurId = signature si l'edition n'en a pas encore (brouillon) }
-- Renvoie la table des zones dont le texte deborde.
---------------------------------------------------------------------------
function SunsetJournal.DessinerUne(ed, x, y, w, o)
    o = o or {}
    local s = w / PW
    local h = PH * s
    local bRed = o.redaction == true
    local tDeborde = {}
    local function R(r) return x + r.x * s, y + r.y * s, r.w * s, r.h * s end
    local function Trait(x0, y0, x1, y1, e)
        local fE = math.max(math.Round(e * s), 1)
        if y0 == y1 then Rect(x + x0 * s, y + y0 * s, (x1 - x0) * s, fE, INK) else Rect(x + x0 * s, y + y0 * s, fE, (y1 - y0) * s, INK) end
    end

    -- papier + ombre
    Rect(x + 6 * s, y + 8 * s, w, h, OMBRE)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(matPapier)
    surface.DrawTexturedRect(x, y, w, h)

    -- nom du journal (fixe) et filets
    do
        local nx, ny, nw, nh = R(L.nom)
        local fRatio = RATIO_TITRE
        local fW = math.min(nw, nh * fRatio)
        local fH = fW / fRatio
        surface.SetDrawColor(INK.r, INK.g, INK.b, 255)
        surface.SetMaterial(matTitre)
        surface.DrawTexturedRect(nx + (nw - fW) / 2, ny + (nh - fH) / 2, fW, fH)
    end
    Trait(30, 94, 1506, 94, 2)
    Trait(30, 99, 1506, 99, 1)
    Trait(30, 122, 1506, 122, 1)

    local ix, iy, iw, ih = R(L.info)
    local sInfo = ed.id and ("N° %d  —  %s"):format(ed.numero or ed.id, Maj(SunsetJournal.Date(ed.date))) or "N° —  —  ÉDITION EN PRÉPARATION"
    local fInfo = Police("gras", 15 * s)
    draw.SimpleText(sInfo, fInfo, ix, iy + ih / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("PRIX : " .. SunsetJournal.Prix(ed.prix or C.PrixDefaut), fInfo, ix + iw, iy + ih / 2, INK, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("L'INFORMATION DE TOUTE LA VILLE", fInfo, ix + iw / 2, iy + ih / 2, INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- grand titre
    do
        local tx, ty, tw, th = R(L.titre)
        if ed.titre ~= "" then
            LigneCentree(Maj(ed.titre), "titre", 112 * s, 36 * s, tx, ty, tw, th, INK)
        elseif bRed then
            LigneCentree("VOTRE GRAND TITRE ICI", "titre", 112 * s, 36 * s, tx, ty, tw, th, GRIS_TEXTE)
        end
    end

    -- photo principale
    do
        local px, py, pw, ph = R(L.photo)
        Photo(ed.photo, px, py, pw, ph, s, "IMAGE PRINCIPALE", bRed)
    end
    Trait(1086, 250, 1086, 680, 1)

    -- colonne de droite
    do
        local tCote = ed.cote
        local cx, cy, cw, ch = R(L.cote_titre)
        local bx, by, bw, bh = R(L.cote_texte)
        if tCote.titre == "" and tCote.texte == "" and not bRed then
            Publicite(1, cx, cy, cw, bh + (by - cy), s)
        else
            if tCote.titre ~= "" then
                local sFont = Ajuster(Maj(tCote.titre), "titre", 44 * s, 16 * s, cw)
                draw.SimpleText(Maj(tCote.titre), sFont, cx, cy + ch / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif bRed then
                draw.SimpleText("VOTRE TEXTE ICI", Ajuster("VOTRE TEXTE ICI", "titre", 44 * s, 26 * s, cw), cx, cy + ch / 2, GRIS_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if tCote.texte ~= "" then
                if Bloc(tCote.texte, Police("texte", 19 * s), bx, by, bw, bh, INK, 24 * s, true) then tDeborde.cote_texte = true end
            elseif bRed then
                FausseLignes(bx, by + 4 * s, bw, bh - 8 * s, 22 * s, 11 * s)
            end
        end
    end

    -- articles du bas
    Trait(30, 692, 1506, 692, 2)
    for i = 1, 3 do
        local A = L.articles[i]
        local a = ed.articles[i]
        if i > 1 then Trait(A.col.x - 4, 708, A.col.x - 4, 972, 1) end
        local bVide = a.titre == "" and a.sous == "" and a.texte == "" and a.photo == ""
        if bVide and not bRed then
            local px, py, pw, ph = R(A.col)
            Publicite(i + 1, px, py + 4 * s, pw, ph - 8 * s, s)
        else
            local tx, ty, tw, th = R(A.titre)
            if a.titre ~= "" then
                LigneCentree(Maj(a.titre), "titre", 34 * s, 14 * s, tx, ty, tw, th, INK)
            elseif bRed then
                LigneCentree("TITRE " .. i, "titre", 34 * s, 20 * s, tx, ty, tw, th, GRIS_TEXTE)
            end
            local px, py, pw, ph = R(A.photo)
            Photo(a.photo, px, py, pw, ph, s, "IMAGE " .. i, bRed)
            local sx, sy, sw, sh = R(A.sous)
            local bx, by, bw, bh = R(A.texte)
            if a.photo == "" and not bRed then
                -- pas de photo : le texte prend toute la colonne
                local fDecal = (A.sous.x - A.photo.x) * s
                sx, sw, bx, bw = sx - fDecal, sw + fDecal, bx - fDecal, bw + fDecal
            end
            if a.sous ~= "" then
                local sFont = Ajuster(Maj(a.sous), "gras", 22 * s, 10 * s, sw)
                draw.SimpleText(Maj(a.sous), sFont, sx, sy + sh / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif bRed then
                draw.SimpleText("VOTRE TEXTE", Police("gras", 22 * s), sx, sy + sh / 2, GRIS_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if a.texte ~= "" then
                if Bloc(a.texte, Police("texte", 15 * s), bx, by, bw, bh, INK, 19 * s, true) then tDeborde["art" .. i .. "_texte"] = true end
            elseif bRed then
                FausseLignes(bx, by + 4 * s, bw, bh - 30 * s, 22 * s, 11 * s)
            end
        end
    end
    Trait(30, 984, 1506, 984, 2)

    -- pied de page
    local fx, fy, fw, fh = R(L.pied)
    local fPied = Police("italique", 14 * s)
    draw.SimpleText(SunsetJournal.NOM .. " — reproduction interdite", fPied, fx, fy + fh / 2, INK_DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    -- auteur toujours imprime, avec son SteamID : un journal troll se signale au staff
    local sAuteur = (ed.auteur and ed.auteur ~= "") and ed.auteur or o.auteur
    local sAuteurId = (ed.auteurId and ed.auteurId ~= "") and ed.auteurId or o.auteurId
    if sAuteur and sAuteur ~= "" then
        local sSigne = "Rédaction : " .. sAuteur .. ((sAuteurId and sAuteurId ~= "") and ("  ·  " .. sAuteurId) or "")
        draw.SimpleText(sSigne, fPied, fx + fw, fy + fh / 2, INK_DOUX, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- redaction : zone survolee / choisie
    if bRed then
        for _, z in ipairs(SunsetJournal.Zones()) do
            if z.id == o.survol or z.id == o.choix then
                local zx, zy, zw, zh = R(z.rect)
                local bChoix = z.id == o.choix
                surface.SetDrawColor(ORANGE.r, ORANGE.g, ORANGE.b, bChoix and 60 or 32)
                surface.DrawRect(zx, zy, zw, zh)
                Cadre(zx - 2, zy - 2, zw + 4, zh + 4, ORANGE, bChoix and 3 or 2)
            end
            if tDeborde[z.id] then
                local zx, zy, zw, zh = R(z.rect)
                Cadre(zx - 2, zy - 2, zw + 4, zh + 4, ROUGE, 2)
            end
        end
    end
    return tDeborde
end

-- Zone de redaction sous le curseur (coordonnees ecran)
function SunsetJournal.ZoneSous(mx, my, x, y, w)
    local s = w / PW
    local u, v = (mx - x) / s, (my - y) / s
    local tZones = SunsetJournal.Zones()
    for i = #tZones, 1, -1 do
        local z = tZones[i]
        local r = z.rect
        if u >= r.x and u <= r.x + r.w and v >= r.y and v <= r.y + r.h then return z end
    end
end

---------------------------------------------------------------------------
-- SWEPs : modele tenu dans la main droite (troisieme personne) et eclair du flash
---------------------------------------------------------------------------
-- Le modele du monde est un modele cote client place sur l'os de la main droite,
-- avec un decalage calcule sur l'animation du joueur (voir chaque SWEP).
function SunsetJournal.ModeleEnMain(wep, vPos, aAng, iPile)
    local pOwner = wep:GetOwner()
    local m
    if IsValid(pOwner) then
        local iBone = pOwner:LookupBone("ValveBiped.Bip01_R_Hand")
        m = iBone and pOwner:GetBoneMatrix(iBone)
    end
    if not m then
        if iPile and wep:GetBodygroup(1) ~= iPile then wep:SetBodygroup(1, iPile) end
        wep:DrawModel()
        return wep:GetPos(), wep:GetAngles()
    end
    local c = wep.cModeleMonde
    if not IsValid(c) then
        c = ClientsideModel(wep.WorldModel, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        wep.cModeleMonde = c
    end
    local vP, aA = LocalToWorld(vPos, aAng, m:GetTranslation(), m:GetAngles())
    c:SetPos(vP)
    c:SetAngles(aA)
    if iPile and c:GetBodygroup(1) ~= iPile then c:SetBodygroup(1, iPile) end
    c:SetupBones()
    c:DrawModel()
    return vP, aA
end

local matLueur = Material("sprites/light_glow02_add")
local colLueur = Color(255, 255, 255)

-- Lumiere et halo du flash pendant 0,15 s apres SetDernierFlash
function SunsetJournal.EclairFlash(wep, vPos)
    local fFlash = wep.GetDernierFlash and wep:GetDernierFlash() or 0
    local fAge = CurTime() - fFlash
    if fFlash <= 0 or fAge > 0.15 or fAge < 0 then return end
    if wep.fFlashVu ~= fFlash then
        wep.fFlashVu = fFlash
        local dl = DynamicLight(wep:EntIndex())
        if dl then
            dl.pos = vPos
            dl.r, dl.g, dl.b = 255, 250, 240
            dl.brightness = 4
            dl.Decay = 3000
            dl.Size = 520
            dl.DieTime = CurTime() + 0.2
        end
    end
    local a = 1 - fAge / 0.15
    colLueur.a = 255 * a
    render.SetMaterial(matLueur)
    render.DrawSprite(vPos, 10 + 46 * a, 10 + 46 * a, colLueur)
end

