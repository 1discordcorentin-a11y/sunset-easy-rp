-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/client/cl_interfaces_lua.lua
--[[
    Sunset PlayerLoad - Interface Lua (clients 32 bits)

    Même écran que la version DHTML (cl_interfaces.lua) : accueil, écran de
    chargement et pop-up "jeu en 32 bits", dessinés en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par CreateMenuPanel quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester
    depuis un client 64 bits. En 32 bits, le navigateur Chromium du DHTML
    plein écran ne trouve plus assez de mémoire et fait crasher le jeu.

    - Le cadre plein écran reste SPL.MainMenu, opaque, fond peint dessus : le
      hook RenderScene (cl_network) et le fondu AlphaTo marchent comme avant.
    - Les appels Lua -> JS deviennent des méthodes du cadre :
      vFrame:SPLProgress / SPLData / SPLDone / SPLShowLoading / SPLClose.
    - Les actions (Rejoindre, liens utiles, AFK auto) appellent le même code
      Lua que le pont JS : SPL:BeginLoading, SPL.Config.Buttons[i].fcFunction.
    - Données : le même payload que le HTML (BuildPayload de cl_interfaces).

    sh_spl_loader inclut ce fichier AVANT la librairie Sunset : SunsetUI est
    lu à l'ouverture du menu (InitKit), jamais au chargement du fichier.
]]

SPL = SPL or {}

-- Kit SunsetUI (renseigné par InitKit à l'ouverture)
local SUI, C, R
local mGradL, mGradR, mGradU, mGradD

local function InitKit()
    SUI = SunsetUI
    C = SUI.Col
    R = SUI.R
    -- Sens des VTF : L opaque à gauche, R à droite, U en haut, D en bas
    mGradL, mGradR = SUI.Mat.GradL, SUI.Mat.GradR
    mGradU, mGradD = SUI.Mat.GradU, SUI.Mat.GradD
end

-- Version Lua de l'écran ? (client 32 bits ou "sunset_ui_lua 1")
function SPL:UseLuaMenu()
    return istable(SunsetUI) and isfunction(SunsetUI.UseLua) and SunsetUI.UseLua() == true
end

-- ============================================
-- COULEURS (créées une seule fois)
-- ============================================

-- Fond (#bg du CSS)
local cBgTop     = Color(14, 18, 40)          -- #0e1228
local cBgMid     = Color(10, 13, 28)          -- #0a0d1c
local cBgBot     = Color(8, 9, 15)            -- #08090f
local cHazeTop   = Color(26, 33, 66)          -- #1a2142 (voile du haut)
local cHazeBot   = Color(18, 15, 34)          -- #120f22 (voile du bas)
local cOrb1      = Color(255, 122, 72)        -- halo orange (#orb1)
local cOrb2      = Color(120, 80, 255)        -- halo violet (#orb2)
local cVignette  = Color(0, 0, 0, 55)

-- Accueil / chargement
local cGlowAcc   = Color(255, 99, 79)         -- teinte des ombres du dégradé
local cWhite18   = Color(255, 255, 255, 46)   -- pastille de l'icône "play"
local cWhite85   = Color(255, 255, 255, 217)  -- flèche du bouton
local cSheen     = Color(255, 255, 255, 102)  -- reflet de la barre (.4)
local cTrack     = Color(255, 255, 255, 15)   -- fond de la barre (.06)
local cChipBg    = Color(255, 194, 75, 18)    -- pastille AFK (.07)
local cChipLine  = Color(255, 194, 75, 64)    -- (.25)
local cWarnIco   = Color(255, 194, 75, 204)   -- icône d'avertissement (.8)
local cGreenBg   = Color(46, 230, 168, 26)    -- pastille "terminé" (.1)
local cGreenLine = Color(46, 230, 168, 115)   -- (.45)
local cDiscordL  = Color(88, 101, 242, 166)   -- lien Discord survolé
local cDiscordT  = Color(182, 189, 255)
local cDiscordS  = Color(88, 101, 242)
local cAmberL    = Color(255, 194, 75, 140)   -- lien Boutique survolé

-- Pop-up 32 bits (liserés pré-mélangés sur la carte)
local cOverlay   = Color(4, 6, 14, 184)
local cM32Top    = Color(21, 26, 51)          -- #151a33
local cM32Bot    = Color(13, 17, 34)          -- #0d1122
local cM32Line   = Color(91, 76, 58)          -- rgba(255,194,75,.3)
local cIcoBg     = Color(49, 46, 54)          -- rgba(255,194,75,.12)
local cIcoLine   = Color(119, 97, 61)         -- rgba(255,194,75,.42)
local cTagBg     = Color(49, 34, 58)          -- rgba(255,93,108,.12)
local cTagLine   = Color(115, 53, 74)         -- rgba(255,93,108,.4)

-- Reproduction de la fenêtre de lancement Steam
local cStwBg     = Color(34, 37, 44)          -- #22252c
local cStwLine   = Color(52, 54, 61)          -- rgba(255,255,255,.08)
local cStwList   = Color(26, 29, 35)          -- #1a1d23
local cStwSel    = Color(28, 39, 53)          -- rgba(42,127,212,.1) sur la liste
local cStwTxt    = Color(199, 208, 221)       -- #c7d0dd
local cStwX      = Color(107, 114, 128)       -- #6b7280
local cStwLbl    = Color(123, 145, 168)       -- #7b91a8
local cStwBlue   = Color(26, 159, 255)        -- #1a9fff
local cStwBtn    = Color(61, 68, 80)          -- #3d4450
local cStwPlay   = Color(42, 127, 212)        -- #2a7fd4

-- ============================================
-- POLICES (peu de combinaisons : partagées avec le reste du kit)
-- ============================================

local tFontDefs = {
    label = { "Bold", 0.95 },      -- sur-titre, liens utiles, bouton OK, titre Steam
    join  = { "Bold", 1.15 },      -- bouton principal
    caps  = { "Bold", 0.7 },       -- "LIENS UTILES", étiquette "32 BITS"
    tiny  = { "Bold", 0.62 },      -- libellé de la fenêtre Steam
    small = { "Bold", 0.8 },       -- compteur i / n, numéros, boutons Steam
    time  = { "Bold", 0.84 },      -- temps restant avant l'AFK
    info  = { "SemiBold", 0.84 },  -- pastille AFK, avertissement bas de page
    step  = { "SemiBold", 0.92 },  -- étapes du pop-up 32 bits
    title = { "Bold", 1.5 },       -- titre d'étape, pourcentage, titre du pop-up
    body  = { "Medium", 0.9 },     -- description d'étape, texte du pop-up
    mono  = { "Medium", 0.78 },    -- nom du modèle, note, texte Steam
    logo  = { "Bold", 4.2 },       -- nom du serveur si le logo manque (accueil)
    logoS = { "Bold", 2 },         -- idem, écran de chargement
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey]
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SPL:LuaFonts", function()
    tFontCache = {}
end)

-- ============================================
-- TEXTES ET PETITS HELPERS
-- ============================================

-- Étapes du chargement (identiques au JS)
local STAGES = {
    [1] = { "Chargement des modèles", "Préparation des modèles pour votre expérience de jeu..." },
    [2] = { "Synchronisation des données", "Synchronisation de vos données avec le serveur..." },
    [3] = { "Chargement terminé !", "Téléportation en ville..." },
}

-- Sons de l'interface (mêmes clés que gmod.PlaySound côté JS)
local function Snd(sKey)
    SPL:PlaySound(sKey == "hover" and "ButtonHover" or "ButtonClick")
end

-- Icône d'un lien utile d'après son nom (btnIcon côté JS)
local function BtnIcon(sName)
    sName = string.lower(sName or "")
    if sName:find("disc", 1, true) then return "msg" end
    if sName:find("work", 1, true) then return "tool" end
    if sName:find("bout", 1, true) or sName:find("shop", 1, true) then return "cart" end
    return "external"
end

-- Un caractère UTF-8
local CHARPAT = "[\1-\127\194-\244][\128-\191]*"

local function EaseOut(t)
    t = math.Clamp(t, 0, 1)
    local u = 1 - t
    return 1 - u * u * u
end

-- Retour élastique (cubic-bezier à dépassement du CSS)
local function EaseBack(t, s)
    t = math.Clamp(t, 0, 1)
    local u = t - 1
    return 1 + (s + 1) * u * u * u + s * u * u
end

local function EaseSine(t)
    return (1 - math.cos(math.pi * t)) / 2
end

-- 0 -> 1 -> 0 (animations CSS "alternate")
local function PingPong(f)
    f = f % 2
    return f > 1 and 2 - f or f
end

-- Entrée en cascade des blocs de l'accueil (.hero>* : rise .6s)
local function Rise(fT, fDelay)
    return EaseOut((fT - fDelay) / 0.6)
end

-- Pas de ligne de SUI.DrawLines (même calcul)
local function LineStep(sFont, fLineH)
    local _, iH = SUI.TextSize("Ag", sFont)
    return math.Round(iH * fLineH)
end

-- Couleur du dégradé d'accent à la position f (0 = gauche, 1 = droite)
local function AccentAt(f, out)
    if f <= 0.45 then return SUI.LerpColor(f / 0.45, C.Acc1, C.Acc2, out) end
    return SUI.LerpColor((f - 0.45) / 0.55, C.Acc2, C.Acc3, out)
end

-- Texte espacé (letter-spacing du CSS) et/ou coloré lettre par lettre
-- (texte en dégradé) : la mise en page est calculée une fois, le dessin ne
-- fait que parcourir les tables.
local function BuildSpaced(sText, sFont, iSpacing, bGrad)
    surface.SetFont(sFont)
    local t = { sFont = sFont, tChars = {}, tX = {}, iW = 0, iH = draw.GetFontHeight(sFont) }
    local tW = {}
    local x = 0
    for sChar in string.gmatch(tostring(sText or ""), CHARPAT) do
        local iCW = surface.GetTextSize(sChar)
        local n = #t.tChars + 1
        t.tChars[n], t.tX[n], tW[n] = sChar, x, iCW
        x = x + iCW + iSpacing
    end
    t.iW = math.max(0, x - iSpacing)

    if bGrad and t.iW > 0 then
        t.tCols = {}
        for i = 1, #t.tChars do
            local c = AccentAt(math.Clamp((t.tX[i] + tW[i] / 2) / t.iW, 0, 1), Color(0, 0, 0))
            c.r, c.g, c.b = math.Round(c.r), math.Round(c.g), math.Round(c.b)
            t.tCols[i] = c
        end
    end
    return t
end

local function DrawSpaced(t, x, y, cColor, iAlignX, iAlignY)
    if iAlignX == TEXT_ALIGN_CENTER then x = x - t.iW / 2
    elseif iAlignX == TEXT_ALIGN_RIGHT then x = x - t.iW end
    if iAlignY == TEXT_ALIGN_CENTER then y = y - t.iH / 2
    elseif iAlignY == TEXT_ALIGN_BOTTOM then y = y - t.iH end
    x, y = math.Round(x), math.Round(y)

    surface.SetFont(t.sFont)
    local tCols = t.tCols
    if not tCols then surface.SetTextColor(cColor) end
    for i = 1, #t.tChars do
        if tCols then surface.SetTextColor(tCols[i]) end
        surface.SetTextPos(x + t.tX[i], y)
        surface.DrawText(t.tChars[i])
    end
end

-- Dégradé d'accent sur un rectangle (sans arrondi : pas de stencil)
local function AccentRect(x, y, w, h)
    if w <= 0 or h <= 0 then return end
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Halo doux (box-shadow) : boîtes arrondies empilées. fAlpha (0-255) est
-- l'opacité au bord de l'élément, qui décroît sur iLayers * iStep pixels.
local function Glow(r, x, y, w, h, c, fAlpha, iLayers, iStep, iOffY)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    if fAlpha < 1 then return end
    local a = fAlpha / iLayers
    iOffY = iOffY or 0
    for i = iLayers, 1, -1 do
        local e = i * iStep
        draw.RoundedBox(r + e, x - e, y - e + iOffY, w + e * 2, h + e * 2, SUI.Alpha(c, a))
    end
end

-- ============================================
-- BARRE DE PROGRESSION (masque arrondi + reflet)
-- Paramètres en variables du module : pas de closure créée à chaque image.
-- ============================================

local tFill = { r = 0, x = 0, y = 0, w = 0, h = 0, fSheen = 0 }

local function FillMask()
    draw.RoundedBox(tFill.r, tFill.x, tFill.y, tFill.w, tFill.h, color_white)
end

local function FillRender()
    local b = tFill
    AccentRect(b.x, b.y, b.w, b.h)

    -- .sheen : bande claire (30% -> 50% -> 70%) qui traverse le remplissage
    local iHalf = math.max(1, math.Round(b.w * 0.2))
    local cx = math.Round(b.x + b.w * (-0.5 + 2 * b.fSheen))
    surface.SetDrawColor(cSheen)
    surface.SetMaterial(mGradR)
    surface.DrawTexturedRect(cx - iHalf, b.y, iHalf, b.h)
    surface.SetMaterial(mGradL)
    surface.DrawTexturedRect(cx, b.y, iHalf, b.h)
end

-- ============================================
-- FOND ANIMÉ
-- Un radial-gradient du CSS = UN polygone en éventail (surface.DrawPoly
-- dessine un triangle fan depuis le 1er sommet) : centre en u = 0 (opaque),
-- bord en u = 1 (transparent), texturé avec vgui/gradient-l. L'interpolation
-- des UV dans chaque triangle donne un fondu radial linéaire et lisse : pas
-- d'anneaux visibles, une seule passe de remplissage, aucun render target.
-- ============================================

local SEG = 48
local tSin, tCos = {}, {}
for i = 0, SEG do
    -- même sens de parcours que Sunset:DrawDisc (sens horaire à l'écran)
    local a = math.rad(-i * 360 / SEG)
    tSin[i + 1] = math.sin(a)
    tCos[i + 1] = math.cos(a)
end

-- u un peu en retrait des bords : évite que le filtrage bilinéaire ne
-- mélange les deux extrémités de la texture (liseré opaque sur le bord)
local U_IN, U_OUT = 0.01, 0.99

-- cColor + iAlpha = couleur au centre ; fRX, fRY = rayon où elle s'annule
local function NewRadial(cColor, iAlpha, fRX, fRY)
    local g = { fRX = fRX, fRY = fRY, c = Color(cColor.r, cColor.g, cColor.b, iAlpha) }
    g.tPoly = { { x = 0, y = 0, u = U_IN, v = 0.5 } }
    for i = 1, SEG + 1 do
        g.tPoly[i + 1] = { x = 0, y = 0, u = U_OUT, v = 0.5 }
    end
    return g
end

-- Sommets recalculés seulement quand le centre bouge (pas d'allocation)
local function DrawRadial(g, cx, cy)
    cx, cy = math.Round(cx), math.Round(cy)
    if g.iX ~= cx or g.iY ~= cy then
        local t = g.tPoly
        t[1].x, t[1].y = cx, cy
        for i = 1, SEG + 1 do
            local p = t[i + 1]
            p.x = cx + tSin[i] * g.fRX
            p.y = cy + tCos[i] * g.fRY
        end
        g.iX, g.iY = cx, cy
    end
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(g.c)
    surface.DrawPoly(g.tPoly)
end

-- ============================================
-- FENÊTRE STEAM DESSINÉE (pop-up 32 bits)
-- ============================================

local function DrawSteam(x, y, S)
    local w, p = S.w, S.p
    SUI.Shadow(R(0.6), x, y, w, S.h, R(0.6))
    SUI.BoxStroke(R(0.6), x, y, w, S.h, cStwBg, cStwLine)

    -- Titre + croix
    local yy = y + p
    draw.SimpleText("Garry's Mod", F("label"), x + p, yy + S.iTitleH / 2, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local iX = R(0.8)
    SUI.DrawIcon("x", x + w - p - iX, math.Round(yy + (S.iTitleH - iX) / 2), iX, cStwX)
    yy = yy + S.iTitleH + R(0.9)

    DrawSpaced(S.tLbl, x + p, yy, cStwLbl, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    yy = yy + S.tLbl.iH + R(0.5)

    -- Liste des options de lancement
    local lx, lw = x + p, w - p * 2
    draw.RoundedBox(R(0.35), lx, yy, lw, S.iListH, cStwList)
    local ox, ow = lx + R(0.5), lw - R(1)
    local oy = yy + R(0.5)
    local iRad = R(0.85)
    local iRadR = math.floor(iRad / 2)

    -- "Jouer à Garry's Mod"
    local cy = oy + S.iOptH / 2
    draw.RoundedBox(iRadR, ox + R(0.6), math.Round(cy - iRad / 2), iRad, iRad, C.White)
    draw.SimpleText("Jouer à Garry's Mod", F("mono"), ox + R(0.6) + iRad + R(0.6), cy, cStwTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- "Play Garry's Mod (64-bit)" : sélectionnée, cerclée d'ambre
    oy = oy + S.iOptH
    cy = oy + S.iOptH / 2
    local r = R(0.3)
    draw.RoundedBox(r + 1, ox - 1, oy - 1, ow + 2, S.iOptH + 2, C.Gold)
    draw.RoundedBox(math.max(r - 1, 0), ox + 1, oy + 1, ow - 2, S.iOptH - 2, cStwSel)
    local rx = ox + R(0.6)
    draw.RoundedBox(iRadR, rx, math.Round(cy - iRad / 2), iRad, iRad, C.White)
    local iIn = iRad - R(0.18) * 2
    draw.RoundedBox(math.floor(iIn / 2), rx + R(0.18), math.Round(cy - iIn / 2), iIn, iIn, cStwBlue)
    draw.SimpleText("Play Garry's Mod (64-bit)", F("small"), rx + iRad + R(0.6), cy, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    yy = yy + S.iListH + R(0.8)

    -- Case "Toujours utiliser cette option" (cochée, cerclée d'ambre)
    local iBox = R(0.95)
    local rb = R(0.2)
    cy = yy + S.iChkH / 2
    local bx, by = x + p, math.Round(cy - iBox / 2)
    draw.RoundedBox(rb + 4, bx - 4, by - 4, iBox + 8, iBox + 8, C.Gold)
    draw.RoundedBox(rb + 2, bx - 2, by - 2, iBox + 4, iBox + 4, cStwBg)
    draw.RoundedBox(rb, bx, by, iBox, iBox, cStwBlue)
    SUI.DrawIconC("check", bx + iBox / 2, by + iBox / 2, R(0.65), C.White)
    draw.SimpleText("Toujours utiliser cette option", F("mono"), bx + iBox + R(0.6), cy, cStwTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    yy = yy + S.iChkH + R(1.1)

    -- Boutons "Jouer" (cerclé d'ambre) / "Annuler"
    local rr = R(0.25)
    local fx = math.Round(x + (w - S.iFootW) / 2)
    draw.RoundedBox(rr + 4, fx - 4, yy - 4, S.iPlayW + 8, S.iBtnH + 8, C.Gold)
    draw.RoundedBox(rr + 2, fx - 2, yy - 2, S.iPlayW + 4, S.iBtnH + 4, cStwBg)
    draw.RoundedBox(rr, fx, yy, S.iPlayW, S.iBtnH, cStwPlay)
    draw.SimpleText("Jouer", F("small"), fx + S.iPlayW / 2, yy + S.iBtnH / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    fx = fx + S.iPlayW + R(0.6)
    draw.RoundedBox(rr, fx, yy, S.iCancelW, S.iBtnH, cStwBtn)
    draw.SimpleText("Annuler", F("small"), fx + S.iCancelW / 2, yy + S.iBtnH / 2, cStwTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ============================================
-- CONSTRUCTION DE L'ÉCRAN
-- vFrame : le cadre plein écran créé par CreateMenuPanel (SPL.MainMenu)
-- tData  : le payload du HTML (BuildPayload)
-- ============================================

function SPL:BuildLuaMenu(vFrame, tData)

    InitKit()
    tData = istable(tData) and tData or {}
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end

    local W, H = vFrame:GetWide(), vFrame:GetTall()
    local fNow0 = RealTime()
    local iLift = 3 -- marge haute des boutons (translateY(-2px) au survol)
    local cTmpIco = Color(0, 0, 0)

    local tButtons = istable(tData.buttons) and tData.buttons or {}
    local tAfk = (istable(tData.afk) and (tonumber(tData.afk.delay) or 0) > 0) and tData.afk or nil

    -- État de l'écran ("state" côté JS)
    local st = {
        sView = (tData.view == "loading") and "load" or "home",
        bStarted = false,
        bClosing = false,
        iStage = 0,
        fStageT = fNow0,
        fTarget = 0,
        fShown = 0,
        fDataT0 = 0,
        fDataDur = 0,
        sCnt = "",
        sModel = "",
        fHome = 0,
        fLoad = 0,
        fOn1 = 0, fDone1 = 0, fOn2 = 0, fDone2 = 0, fLine = 0,
        fHeroT0 = fNow0,
        bNoLogo = not isstring(tData.logo) or tData.logo == "",
        fLogoWait = fNow0 + 2.5,
    }

    -- Logo : en cache dans data/sunset_ui dès la 2e connexion. S'il n'arrive
    -- pas (lien mort, pas un PNG/JPG), le nom du serveur s'affiche à la place.
    if not st.bNoLogo then
        st.mLogo = SUI.WebMaterial(tData.logo, function(m) st.mLogo = m end)
    end

    local function DrawLogo(cx, y, iMaxW, iH, bSmall)
        if st.mLogo then
            SUI.DrawMaterialContain(st.mLogo, cx - iMaxW / 2, y, iMaxW, iH)
            return
        end
        if not st.bNoLogo and RealTime() < st.fLogoWait then return end

        -- polices du repli créées seulement si le logo manque
        local t = bSmall and st.tLogoS or st.tLogoL
        if not t then
            if bSmall then
                t = BuildSpaced(tData.server or "", F("logoS"), R(0.12), true)
                st.tLogoS = t
            else
                t = BuildSpaced(tData.server or "", F("logo"), R(0.252), true)
                st.tLogoL = t
            end
        end
        DrawSpaced(t, cx, y + iH / 2, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- ------------------------------------------------------------------
    -- Fond (calculé pour la taille de l'écran)
    -- ------------------------------------------------------------------
    local tBg = {
        iSplit = math.Round(H * 0.6),
        -- radial-gradient(ellipse at 50% -20% / 50% 120%) : voiles fixes
        gHazeTop = NewRadial(cHazeTop, 255, W * 0.389, H * 0.933),
        gHazeBot = NewRadial(cHazeBot, 255, W * 0.424, H * 1.018),
        -- #orb1 / #orb2 : .16 / .15 au centre, transparents à 68 % du rayon
        gOrb1 = NewRadial(cOrb1, 41, R(25), R(25)),
        gOrb2 = NewRadial(cOrb2, 38, R(26.9), R(26.9)),
        iOrb1X = R(10), iOrb1Y = R(8),
        iOrb2X = W - R(10), iOrb2Y = H - R(8),
        iDriftX = R(4), iDriftY = R(3),
        iVigW = math.Round(W * 0.25), iVigH = math.Round(H * 0.3),
        iGridCX = math.Round(W / 2), iGridCY = math.Round(H * 0.45),
        tGridV = {}, tGridH = {},
        tParts = {},
        iPartRise = R(7),
    }

    -- Grille : masque radial du CSS (plein jusqu'à 15 %, nul à 75 %)
    local function GridMask(d) return math.Clamp((0.75 - d) / 0.6, 0, 1) end
    local iGrid = math.max(R(3.2), 8)
    for x = 0, W, iGrid do
        local a = math.Round(8 * GridMask(math.abs(x - tBg.iGridCX) / (W * 0.707)))
        if a > 0 then tBg.tGridV[#tBg.tGridV + 1] = { x = x, c = SUI.Alpha(C.White, a) } end
    end
    for y = 0, H, iGrid do
        local a = math.Round(8 * GridMask(math.abs(y - tBg.iGridCY) / (H * 0.778)))
        if a > 0 then tBg.tGridH[#tBg.tGridH + 1] = { y = y, c = SUI.Alpha(C.White, a) } end
    end

    -- Particules (mêmes formules que le JS, moins nombreuses)
    for i = 0, 15 do
        local iS = math.max(2, R(0.12 + (i % 4) * 0.05))
        tBg.tParts[i + 1] = {
            x = math.Round(((i * 37 + 13) % 100) / 100 * W),
            y = math.Round((18 + (i * 53) % 72) / 100 * H),
            iS = iS,
            iHalo = iS + R(0.5),
            fDur = 7 + (i % 7) * 1.7,
            fDelay = i * 1.3,
        }
    end

    -- Avertissement bas de page
    local tWarn
    if isstring(tData.warning) and tData.warning ~= "" then
        local iI = R(0.95)
        local iTW, iTH = SUI.TextSize(tData.warning, F("info"))
        tWarn = { sText = tData.warning, iI = iI, iTW = iTW, iH = math.max(iI, iTH) }
        tWarn.iTotal = iI + R(0.55) + iTW
    end

    local function PaintFrame(_, w, h)
        local fNow = RealTime()

        -- Dégradé vertical de base (opaque : le monde n'est pas rendu derrière)
        surface.SetDrawColor(cBgMid)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(mGradU)
        surface.SetDrawColor(cBgTop)
        surface.DrawTexturedRect(0, 0, w, tBg.iSplit)
        surface.SetMaterial(mGradD)
        surface.SetDrawColor(cBgBot)
        surface.DrawTexturedRect(0, tBg.iSplit, w, h - tBg.iSplit)

        -- Voiles haut / bas
        DrawRadial(tBg.gHazeTop, w / 2, -0.2 * h)
        DrawRadial(tBg.gHazeBot, w / 2, 1.2 * h)

        -- Halos qui dérivent (16 s / 19 s, aller-retour)
        local e1 = EaseSine(PingPong(fNow / 16))
        local e2 = EaseSine(PingPong(fNow / 19))
        DrawRadial(tBg.gOrb1, tBg.iOrb1X + e1 * tBg.iDriftX, tBg.iOrb1Y + e1 * tBg.iDriftY)
        DrawRadial(tBg.gOrb2, tBg.iOrb2X - e2 * tBg.iDriftX, tBg.iOrb2Y - e2 * tBg.iDriftY)

        -- Grille (chaque trait s'efface vers les bords)
        local iCX, iCY = tBg.iGridCX, tBg.iGridCY
        local tV, tH = tBg.tGridV, tBg.tGridH
        surface.SetMaterial(mGradD)
        for i = 1, #tV do
            surface.SetDrawColor(tV[i].c)
            surface.DrawTexturedRect(tV[i].x, 0, 1, iCY)
        end
        surface.SetMaterial(mGradU)
        for i = 1, #tV do
            surface.SetDrawColor(tV[i].c)
            surface.DrawTexturedRect(tV[i].x, iCY, 1, h - iCY)
        end
        surface.SetMaterial(mGradR)
        for i = 1, #tH do
            surface.SetDrawColor(tH[i].c)
            surface.DrawTexturedRect(0, tH[i].y, iCX, 1)
        end
        surface.SetMaterial(mGradL)
        for i = 1, #tH do
            surface.SetDrawColor(tH[i].c)
            surface.DrawTexturedRect(iCX, tH[i].y, w - iCX, 1)
        end

        -- Particules qui montent (floaty)
        local tParts = tBg.tParts
        for i = 1, #tParts do
            local p = tParts[i]
            local f = ((fNow + p.fDelay) % p.fDur) / p.fDur
            local fOp
            if f < 0.25 then
                fOp = f / 0.25 * 0.6
            elseif f < 0.6 then
                fOp = 0.6 - (f - 0.25) / 0.35 * 0.25
            else
                fOp = 0.35 * (1 - (f - 0.6) / 0.4)
            end
            local y = math.Round(p.y - tBg.iPartRise * f)
            draw.RoundedBox(math.floor(p.iHalo / 2), p.x - math.floor(p.iHalo / 2), y - math.floor(p.iHalo / 2), p.iHalo, p.iHalo, SUI.Alpha(C.White, 26 * fOp))
            draw.RoundedBox(math.floor(p.iS / 2), p.x - math.floor(p.iS / 2), y - math.floor(p.iS / 2), p.iS, p.iS, SUI.Alpha(C.White, 102 * fOp))
        end

        -- Vignette
        surface.SetDrawColor(cVignette)
        surface.SetMaterial(mGradL)
        surface.DrawTexturedRect(0, 0, tBg.iVigW, h)
        surface.SetMaterial(mGradR)
        surface.DrawTexturedRect(w - tBg.iVigW, 0, tBg.iVigW, h)
        surface.SetMaterial(mGradU)
        surface.DrawTexturedRect(0, 0, w, tBg.iVigH)
        surface.SetMaterial(mGradD)
        surface.DrawTexturedRect(0, h - tBg.iVigH, w, tBg.iVigH)

        -- Avertissement (#warn, sur les deux vues)
        if tWarn then
            local y = h - R(1.7) - tWarn.iH
            local x = math.Round((w - tWarn.iTotal) / 2)
            SUI.DrawIcon("alert", x, math.Round(y + (tWarn.iH - tWarn.iI) / 2), tWarn.iI, cWarnIco)
            draw.SimpleText(tWarn.sText, F("info"), x + tWarn.iI + R(0.55), y + tWarn.iH / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- ------------------------------------------------------------------
    -- Vues
    -- ------------------------------------------------------------------
    local vHome = vgui.Create("DPanel", vFrame)
    vHome:SetPos(0, 0)
    vHome:SetSize(W, H)
    vHome:SetAlpha(0)

    local vLoad = vgui.Create("DPanel", vFrame)
    vLoad:SetPos(0, 0)
    vLoad:SetSize(W, H)
    vLoad:SetAlpha(0)
    vLoad:SetMouseInputEnabled(false)

    -- ==================================================================
    -- ACCUEIL
    -- ==================================================================
    local L = { iRise = R(1.1) }
    L.tEye = BuildSpaced(SUI.Upper(tData.welcome or ""), F("label"), R(0.414))
    if L.tEye.iW == 0 then L.tEye.iH = 0 end
    L.iLogoH, L.iLogoW = R(7.5), R(32)
    L.sJoin = tostring(tData.joinLabel or "Rejoindre")
    L.iJoinTW = SUI.TextSize(L.sJoin, F("join"))
    L.iJoinW = R(1.4) + R(2.2) + R(0.9) + L.iJoinTW + R(0.9) + R(1) + R(2.4)
    L.iJoinH = R(1.05) * 2 + R(2.2)
    L.tOr = BuildSpaced(SUI.Upper("Liens utiles"), F("caps"), R(0.154))
    L.iSbH = R(0.78) * 2 + draw.GetFontHeight(F("label")) + 2

    -- Pastille AFK : "texte avant %s" <MM:SS> "texte après"
    if tAfk then
        local sText = tostring(tAfk.text or "%s")
        local iPos = string.find(sText, "%s", 1, true)
        L.sAfkA = iPos and sText:sub(1, iPos - 1) or sText
        L.sAfkB = iPos and (sText:sub(iPos + 2):gsub("%%s", "")) or ""
        L.iAfkAW = SUI.TextSize(L.sAfkA, F("info"))
        L.iAfkBW = L.sAfkB ~= "" and SUI.TextSize(L.sAfkB, F("info")) or 0
        -- largeur fixe pour MM:SS (chiffres tabulaires en CSS) : pas de tremblement
        local iDigit = 0
        for i = 0, 9 do iDigit = math.max(iDigit, (SUI.TextSize(tostring(i), F("time")))) end
        L.iSlot = iDigit * 4 + SUI.TextSize(":", F("time"))
        L.iAfkI = R(0.95)
        L.iChipH = R(0.6) * 2 + math.max(L.iAfkI, draw.GetFontHeight(F("info"))) + 2
        L.iChipW = 2 + R(1.15) * 2 + L.iAfkI + R(0.6) + L.iAfkAW + R(0.25) + L.iSlot + R(0.25) + L.iAfkBW

        st.fAfkEnd = fNow0 + tonumber(tAfk.delay)
        st.iAfkLeft = -1
        st.sAfkTime = "--:--"
    end

    -- Colonne centrée (flex column du .hero)
    local iTotal = L.tEye.iH + R(1.2) + L.iLogoH + R(2.4) + L.iJoinH
    if #tButtons > 0 then iTotal = iTotal + R(1.9) + L.tOr.iH + R(1) + L.iSbH end
    if tAfk then iTotal = iTotal + R(2) + L.iChipH end

    local y = math.Round((H - iTotal) / 2)
    L.yEye = y
    y = y + L.tEye.iH + R(1.2)
    L.yLogo = y
    y = y + L.iLogoH + R(2.4)
    L.yJoin = y
    y = y + L.iJoinH
    if #tButtons > 0 then
        y = y + R(1.9)
        L.yOr = y
        y = y + L.tOr.iH + R(1)
        L.ySb = y
        y = y + L.iSbH
    end
    if tAfk then
        y = y + R(2)
        L.yChip = y
    end

    -- Bouton principal "Rejoindre la ville"
    local vJoin = vgui.Create("DButton", vHome)
    vJoin:SetText("")
    vJoin:SetSize(L.iJoinW, L.iJoinH + iLift)
    vJoin.iX, vJoin.iY = math.Round((W - L.iJoinW) / 2), L.yJoin - iLift
    vJoin:SetPos(vJoin.iX, vJoin.iY + L.iRise)
    vJoin:SetAlpha(0)
    vJoin.fHover = 0

    function vJoin:OnCursorEntered() Snd("hover") end

    function vJoin:DoClick()
        Snd("click")
        vFrame:StartLoading(false)
    end

    function vJoin:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 12)
        local f = self.fHover
        local oy = iLift - math.Round(2 * f)
        local bh = h - iLift
        local r = R(1)

        SUI.Accent(r, 0, oy, w, bh)
        if f > 0 then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.White, 26 * f)) end
        if self:IsDown() then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.Black, 22)) end

        local cy = oy + bh / 2
        local x = R(1.4)
        local iBox = R(2.2)
        draw.RoundedBox(R(0.65), x, math.Round(cy - iBox / 2), iBox, iBox, cWhite18)
        SUI.DrawIconC("play", x + iBox / 2, cy, R(1), C.White)
        x = x + iBox + R(0.9)
        draw.SimpleText(L.sJoin, F("join"), x, cy, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + L.iJoinTW + R(0.9) + math.Round(R(0.3) * f)
        SUI.DrawIcon("chevr", x, math.Round(cy - R(0.5)), R(1), cWhite85)
        return true
    end

    -- Liens utiles (Discord, Workshop, Boutique...)
    local tSbStyles = {
        discord  = { cLine = cDiscordL, cTxt = cDiscordT, cShadow = cDiscordS, iShadow = 64 },
        boutique = { cLine = cAmberL, cTxt = C.Gold, cShadow = C.Gold, iShadow = 46 },
        default  = { cLine = C.Stroke2, cTxt = C.Txt },
    }

    local tSbPanels = {}
    if #tButtons > 0 then
        local iGap = R(0.8)
        local tRow, iRowW = {}, -iGap
        for i, tBtn in ipairs(tButtons) do
            local sName = tostring(tBtn.name or "")
            local iTW = SUI.TextSize(sName, F("label"))
            local iW = 2 + R(1.2) * 2 + R(1.05) + R(0.65) + iTW + R(0.65) + R(0.8)
            tRow[i] = { tBtn = tBtn, sName = sName, iTW = iTW, iW = iW }
            iRowW = iRowW + iW + iGap
        end

        local x = math.Round((W - iRowW) / 2)
        for i, t in ipairs(tRow) do
            local vSb = vgui.Create("DButton", vHome)
            vSb:SetText("")
            vSb:SetSize(t.iW, L.iSbH + iLift)
            vSb.iX, vSb.iY = x, L.ySb - iLift
            vSb:SetPos(vSb.iX, vSb.iY + L.iRise)
            vSb:SetAlpha(0)
            vSb.fHover = 0
            vSb.sLabel = t.sName
            vSb.iTextW = t.iTW
            vSb.sIcon = BtnIcon(t.sName)
            vSb.iIdx = t.tBtn.idx
            vSb.tStyle = tSbStyles[string.lower(tostring(t.tBtn.type or "default"))] or tSbStyles.default
            vSb.cTmpBg = Color(0, 0, 0)
            vSb.cTmpLine = Color(0, 0, 0)
            vSb.cTmpTxt = Color(0, 0, 0)
            vSb.cTmpExt = Color(0, 0, 0)

            function vSb:OnCursorEntered() Snd("hover") end

            -- Même code que le pont JS gmod.Action(idx)
            function vSb:DoClick()
                Snd("click")
                local tBtn = SPL.Config.Buttons[math.floor(tonumber(self.iIdx) or 0)]
                if tBtn and not tBtn.bIsJoinButton and isfunction(tBtn.fcFunction) then
                    tBtn.fcFunction()
                end
            end

            function vSb:Paint(w, h)
                self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 12)
                local f = self.fHover
                local tStyle = self.tStyle
                local oy = iLift - math.Round(2 * f)
                local bh = h - iLift
                local r = R(0.8)

                draw.RoundedBox(r, 0, oy, w, bh, SUI.LerpColor(f, C.Card, C.Card2, self.cTmpBg))
                SUI.Outline(r, 0, oy, w, bh, SUI.LerpColor(f, C.Stroke, tStyle.cLine, self.cTmpLine))

                local cTxt = SUI.LerpColor(f, C.Muted, tStyle.cTxt, self.cTmpTxt)
                local cy = oy + bh / 2
                local x = 1 + R(1.2)
                local iI = R(1.05)
                SUI.DrawIcon(self.sIcon, x, math.Round(cy - iI / 2), iI, cTxt)
                x = x + iI + R(0.65)
                draw.SimpleText(self.sLabel, F("label"), x, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                x = x + self.iTextW + R(0.65)

                -- icône "lien externe" à 40 % (couleur tampon : cTxt change à chaque image)
                local cE = self.cTmpExt
                cE.r, cE.g, cE.b, cE.a = cTxt.r, cTxt.g, cTxt.b, 102
                local iE = R(0.8)
                SUI.DrawIcon("external", x, math.Round(cy - iE / 2), iE, cE)
                return true
            end

            tSbPanels[#tSbPanels + 1] = vSb
            x = x + t.iW + iGap
        end
    end

    -- Entrée en cascade des boutons (les textes sont décalés dans Paint)
    function vHome:Think()
        if self.bRiseDone then return end
        local t = RealTime() - st.fHeroT0
        local e = Rise(t, 0.28)
        vJoin:SetPos(vJoin.iX, vJoin.iY + math.Round((1 - e) * L.iRise))
        vJoin:SetAlpha(255 * e)
        e = Rise(t, 0.46)
        for i = 1, #tSbPanels do
            local v = tSbPanels[i]
            v:SetPos(v.iX, v.iY + math.Round((1 - e) * L.iRise))
            v:SetAlpha(255 * e)
        end
        if t > 1.2 then self.bRiseDone = true end
    end

    function vHome:Paint(w, h)
        local fNow = RealTime()
        local t = fNow - st.fHeroT0
        local fBase = surface.GetAlphaMultiplier()
        local cx = w / 2

        -- "BIENVENUE SUR"
        local e = Rise(t, 0.08)
        if e > 0 and L.tEye.iW > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            DrawSpaced(L.tEye, cx, L.yEye + (1 - e) * L.iRise, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        -- Logo (ou nom du serveur)
        e = Rise(t, 0.16)
        if e > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            DrawLogo(cx, L.yLogo + (1 - e) * L.iRise, L.iLogoW, L.iLogoH, false)
        end

        -- Ombre + halo "respirant" (2,6 s) du bouton principal, sous le bouton
        e = Rise(t, 0.28)
        if e > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            local jx, jy = vJoin:GetPos()
            local jw, jh = vJoin:GetSize()
            local oy = jy + iLift - math.Round(2 * vJoin.fHover)
            jh = jh - iLift
            local r = R(1)
            Glow(r, jx, oy, jw, jh, cGlowAcc, 40, 4, R(0.5), R(0.9))
            local b = EaseSine(PingPong(fNow / 1.3))
            local fSc = 0.97 + 0.07 * b
            local gw, gh = jw * fSc + 6, jh * fSc + 6
            Glow(r + 3, jx + (jw - gw) / 2, oy + (jh - gh) / 2, gw, gh, cGlowAcc, 255 * (0.3 + 0.35 * b) * 0.22, 4, R(0.28), 0)
        end

        if L.yOr then
            -- "LIENS UTILES" entre deux traits
            e = Rise(t, 0.38)
            if e > 0 then
                surface.SetAlphaMultiplier(fBase * e)
                local yy = math.Round(L.yOr + (1 - e) * L.iRise)
                local iLineW = R(6)
                local iHalf = math.Round(L.tOr.iW / 2)
                local yLine = yy + math.Round(L.tOr.iH / 2)
                surface.SetDrawColor(C.Stroke2)
                surface.SetMaterial(mGradR)
                surface.DrawTexturedRect(cx - iHalf - R(1) - iLineW, yLine, iLineW, 1)
                surface.SetMaterial(mGradL)
                surface.DrawTexturedRect(cx + iHalf + R(1), yLine, iLineW, 1)
                DrawSpaced(L.tOr, cx, yy, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end

            -- Ombre colorée des liens Discord / Boutique au survol
            e = Rise(t, 0.46)
            for i = 1, #tSbPanels do
                local v = tSbPanels[i]
                if v.tStyle.cShadow and v.fHover > 0.01 then
                    surface.SetAlphaMultiplier(fBase * e)
                    local vx, vy = v:GetPos()
                    local vw, vh = v:GetSize()
                    Glow(R(0.8), vx, vy + iLift - math.Round(2 * v.fHover), vw, vh - iLift, v.tStyle.cShadow, v.tStyle.iShadow * v.fHover, 3, R(0.4), R(0.4))
                end
            end
        end

        -- Pastille du compte à rebours AFK
        if tAfk then
            e = Rise(t, 0.56)
            if e > 0 then
                surface.SetAlphaMultiplier(fBase * e)
                local x = math.Round(cx - L.iChipW / 2)
                local yy = math.Round(L.yChip + (1 - e) * L.iRise)
                local r = math.floor(L.iChipH / 2)
                draw.RoundedBox(r, x, yy, L.iChipW, L.iChipH, cChipBg)
                SUI.Outline(r, x, yy, L.iChipW, L.iChipH, cChipLine)
                local cy = yy + L.iChipH / 2
                x = x + 1 + R(1.15)
                SUI.DrawIcon("clock", x, math.Round(cy - L.iAfkI / 2), L.iAfkI, C.Gold)
                x = x + L.iAfkI + R(0.6)
                draw.SimpleText(L.sAfkA, F("info"), x, cy, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                x = x + L.iAfkAW + R(0.25)
                draw.SimpleText(st.sAfkTime, F("time"), x + L.iSlot / 2, cy, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if L.sAfkB ~= "" then
                    draw.SimpleText(L.sAfkB, F("info"), x + L.iSlot + R(0.25), cy, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end

        surface.SetAlphaMultiplier(fBase)
    end

    -- ==================================================================
    -- CHARGEMENT
    -- ==================================================================
    local LL = {
        iBoxW = math.min(R(40), math.floor(W * 0.88)),
        iLogoH = R(4.2),
        iLogoW = R(18),
        iTitleH = draw.GetFontHeight(F("title")),
        iDescH = draw.GetFontHeight(F("body")),
        iBarH = R(1.05),
        iDot = R(2.5),
        iDone = R(5),
        tPct = {},
    }
    LL.iBase = LL.iLogoH + R(2.2) + LL.iTitleH + R(0.45) + LL.iDescH + R(2.1) + LL.iTitleH + R(0.55) + LL.iBarH + R(0.8) + R(1.8)
    -- "i / n" aligné sur la ligne de base du pourcentage
    LL.iCntDrop = math.Round((LL.iTitleH - draw.GetFontHeight(F("small"))) * 0.22)
    -- "0%" à "100%" en dégradé, mis en page une fois
    for i = 0, 100 do
        LL.tPct[i] = BuildSpaced(i .. "%", F("title"), 0, true)
    end

    -- Pastille d'étape (.stepDot : neutre / en cours / terminée)
    local function DrawDot(x, y, s, sIcon, fOn, fDone)
        local r = math.floor(s / 2)
        if fOn > 0.01 then Glow(r, x, y, s, s, cGlowAcc, 115 * fOn, 3, R(0.3), R(0.35)) end
        draw.RoundedBox(r, x, y, s, s, C.Card2)
        SUI.Outline(r, x, y, s, s, C.Stroke)
        if fOn > 0.01 then SUI.Accent(r, x, y, s, s, nil, 255 * fOn) end
        if fDone > 0.01 then
            draw.RoundedBox(r, x, y, s, s, SUI.Alpha(C.Green, 31 * fDone))
            SUI.Outline(r, x, y, s, s, SUI.Alpha(C.Green, 115 * fDone))
        end

        local iI = R(1.05)
        if fDone > 0.5 then
            SUI.DrawIconC("check", x + s / 2, y + s / 2, iI, C.Green)
        else
            SUI.DrawIconC(sIcon, x + s / 2, y + s / 2, iI, SUI.LerpColor(fOn, C.Muted2, C.White, cTmpIco))
        end
    end

    function vLoad:Paint(w, h)
        local fNow = RealTime()
        local bDone = st.iStage >= 3
        local iTotal = LL.iBase + (bDone and (LL.iDone + R(1.4)) or (LL.iDot + R(1.5)))
        local y = math.Round((h - iTotal) / 2)
        local cx = math.Round(w / 2)
        local x0 = cx - math.floor(LL.iBoxW / 2)

        DrawLogo(cx, y, LL.iLogoW, LL.iLogoH, true)
        y = y + LL.iLogoH + R(2.2)

        if bDone then
            -- Coche verte (pop .5s), remplace les étapes
            local e = EaseBack((fNow - st.fStageT) / 0.5, 1.5)
            local s = math.max(2, math.Round(LL.iDone * (0.4 + 0.6 * e)))
            local r = math.floor(s / 2)
            local dx, dy = cx - r, math.Round(y + (LL.iDone - s) / 2)
            local fBase = surface.GetAlphaMultiplier()
            surface.SetAlphaMultiplier(fBase * math.Clamp(e, 0, 1))
            Glow(r, dx, dy, s, s, C.Green, 64, 4, R(0.45), 0)
            draw.RoundedBox(r, dx, dy, s, s, cGreenBg)
            SUI.Outline(r, dx, dy, s, s, cGreenLine)
            SUI.DrawIconC("check", cx, dy + s / 2, math.Round(R(2.2) * s / LL.iDone), C.Green)
            surface.SetAlphaMultiplier(fBase)
            y = y + LL.iDone + R(1.4)
        else
            -- Modèles -> données
            local s = LL.iDot
            local iLine = R(4.5)
            local x = cx - math.floor((s * 2 + R(0.7) * 2 + iLine) / 2)
            DrawDot(x, y, s, "box", st.fOn1, st.fDone1)
            local lx, ly = x + s + R(0.7), y + math.floor(s / 2) - 1
            surface.SetDrawColor(C.Stroke)
            surface.DrawRect(lx, ly, iLine, 2)
            AccentRect(lx, ly, math.Round(iLine * st.fLine), 2)
            DrawDot(lx + iLine + R(0.7), y, s, "db", st.fOn2, st.fDone2)
            y = y + s + R(1.5)
        end

        local tStage = STAGES[st.iStage] or STAGES[1]
        draw.SimpleText(tStage[1], F("title"), cx, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + LL.iTitleH + R(0.45)
        draw.SimpleText(tStage[2], F("body"), cx, y, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + LL.iDescH + R(2.1)

        -- Pourcentage + compteur
        DrawSpaced(LL.tPct[math.Clamp(math.floor(st.fShown), 0, 100)], x0, y, nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if st.sCnt ~= "" then
            draw.SimpleText(st.sCnt, F("small"), x0 + LL.iBoxW, y + LL.iTitleH - LL.iCntDrop, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
        y = y + LL.iTitleH + R(0.55)

        -- Barre lissée + reflet
        local bw, bh = LL.iBoxW, LL.iBarH
        local r = math.floor(bh / 2)
        draw.RoundedBox(r, x0, y, bw, bh, cTrack)
        SUI.Outline(r, x0, y, bw, bh, C.Stroke)
        local fw = math.Round((bw - 2) * st.fShown / 100)
        if fw >= 2 then
            tFill.x, tFill.y, tFill.w, tFill.h = x0 + 1, y + 1, fw, bh - 2
            tFill.r = math.min(math.floor((bh - 2) / 2), math.floor(fw / 2))
            tFill.fSheen = (fNow % 1.5) / 1.5
            Sunset:DrawStencilMask(FillMask, FillRender)
        end
        y = y + bh + R(0.8)

        -- Fichier en cours de préchargement
        if st.sModel ~= "" then
            local sF = F("mono")
            local sTxt = SUI.Ellipsis(st.sModel, sF, bw - R(1.4))
            local tw, th = SUI.TextSize(sTxt, sF)
            local mw, mh = tw + R(1.4), th + R(0.56)
            local mx, my = cx - math.floor(mw / 2), math.Round(y + (R(1.8) - mh) / 2)
            draw.RoundedBox(R(0.5), mx, my, mw, mh, C.Card)
            SUI.Outline(R(0.5), mx, my, mw, mh, C.Stroke)
            draw.SimpleText(sTxt, sF, cx, my + mh / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ==================================================================
    -- POP-UP "JEU EN 32 BITS"
    -- ==================================================================
    local vM32

    local function HideM32()
        if not IsValid(vM32) or vM32.bHiding then return end
        vM32.bHiding = true
        vM32:SetMouseInputEnabled(false)
        vM32:AlphaTo(0, 0.15, 0, function()
            if IsValid(vM32) then vM32:Remove() end
        end)
    end

    local function ShowM32(d)
        local sBtn = tostring(d.btn or "J'ai compris")
        local iDelay = math.floor(tonumber(d.delay) or 0)

        -- Mise en page (calculée une fois)
        local M = {}
        local cw = math.min(R(60), math.floor(W * 0.92))
        local px = R(1.8)

        -- En-tête : icône, titre, étiquette
        M.iIco = R(2.8)
        M.tTag = BuildSpaced(SUI.Upper("32 bits"), F("caps"), R(0.082))
        M.iTagW = M.tTag.iW + R(0.7) * 2 + 2
        M.iTagH = M.tTag.iH + R(0.3) * 2 + 2
        M.tTitle = SUI.Wrap(tostring(d.title or ""), F("title"), cw - px * 2 - M.iIco - R(1) - M.iTagW - R(1))
        M.iTitleH = #M.tTitle * LineStep(F("title"), 1)
        M.yHead = R(1.5)
        M.iHeadH = math.max(M.iIco, M.iTitleH, M.iTagH)
        local yy = M.yHead + M.iHeadH

        -- Texte
        yy = yy + R(1)
        M.yTxt = yy
        local sText = tostring(d.text or "")
        M.tTxt = sText ~= "" and SUI.Wrap(sText, F("body"), cw - px * 2) or {}
        yy = yy + #M.tTxt * LineStep(F("body"), 1.3)

        -- Fenêtre Steam (colonne gauche)
        local S = { w = R(24), p = R(1) }
        S.iTitleH = draw.GetFontHeight(F("label"))
        local sLbl = SUI.Upper("Sélectionnez une option de lancement (2)")
        S.tLbl = BuildSpaced(sLbl, F("tiny"), R(0.062))
        if S.tLbl.iW > S.w - S.p * 2 then S.tLbl = BuildSpaced(sLbl, F("tiny"), 0) end
        S.iOptH = R(0.55) * 2 + draw.GetFontHeight(F("small"))
        S.iListH = R(0.5) * 2 + S.iOptH * 2
        S.iChkH = R(0.2) * 2 + math.max(R(0.95), draw.GetFontHeight(F("mono")))
        S.iBtnH = R(0.45) * 2 + draw.GetFontHeight(F("small"))
        S.iPlayW = SUI.TextSize("Jouer", F("small")) + R(1.5) * 2
        S.iCancelW = SUI.TextSize("Annuler", F("small")) + R(1.5) * 2
        S.iFootW = S.iPlayW + R(0.6) + S.iCancelW
        S.h = S.p + S.iTitleH + R(0.9) + S.tLbl.iH + R(0.5) + S.iListH + R(0.8) + S.iChkH + R(1.1) + S.iBtnH + S.p
        M.S = S

        -- Étapes numérotées + note (colonne droite)
        local iRightW = cw - px * 2 - S.w - R(1.6)
        M.xRight = px + S.w + R(1.6)
        M.iN = R(1.6)
        local iStepLH = LineStep(F("step"), 1.2)
        local iStepTW = iRightW - M.iN - R(0.75)
        M.tSteps = {}
        local yr = 0
        for i, sStep in ipairs(istable(d.steps) and d.steps or {}) do
            local tLines = SUI.Wrap(tostring(sStep), F("step"), iStepTW)
            M.tSteps[i] = { y = yr, sNum = tostring(i), tLines = tLines }
            yr = yr + math.max(M.iN + R(0.05), #tLines * iStepLH) + R(0.85)
        end
        if #M.tSteps > 0 then yr = yr - R(0.85) end

        local sNote = tostring(d.note or "")
        if sNote ~= "" then
            yr = yr + R(0.3)
            M.yNote = yr
            M.iNoteI = R(0.9)
            M.tNote = SUI.Wrap(sNote, F("mono"), iRightW - M.iNoteI - R(0.55))
            yr = yr + #M.tNote * LineStep(F("mono"), 1.2)
        end

        -- Colonnes centrées verticalement l'une par rapport à l'autre
        yy = yy + R(1.4)
        local iColsH = math.max(S.h, yr)
        M.yStw = yy + math.floor((iColsH - S.h) / 2)
        M.yRight = yy + math.floor((iColsH - yr) / 2)
        yy = yy + iColsH

        -- Pied : bouton OK
        yy = yy + R(1.5)
        M.iOkH = R(0.85) * 2 + draw.GetFontHeight(F("label"))
        M.yOk = yy
        yy = yy + M.iOkH + R(1.6)
        local ch = math.min(yy, H - R(1))

        local cNoteIco = SUI.Alpha(C.Muted2, 178)

        -- Fond assombri (bloque l'accueil derrière)
        vM32 = vgui.Create("DPanel", vFrame)
        vM32:SetPos(0, 0)
        vM32:SetSize(W, H)
        vM32:SetAlpha(0)
        vM32:AlphaTo(255, 0.28)
        vM32.fT0 = RealTime()

        local vCard = vgui.Create("DPanel", vM32)
        vCard:SetSize(cw, ch)
        local iCardX, iCardY = math.Round((W - cw) / 2), math.Round((H - ch) / 2)
        vCard:SetPos(iCardX, iCardY + R(1.2))
        vCard:SetAlpha(0)

        -- Bouton "J'ai compris", verrouillé pendant le délai
        local vOk = vgui.Create("DButton", vCard)
        vOk:SetText("")
        vOk.fHover = 0
        vOk.bWait = iDelay > 0
        vOk.iLeft = iDelay
        vOk.fEnd = RealTime() + iDelay

        local function SetOkLabel(s)
            vOk.sLabel = s
            local iW = SUI.TextSize(s, F("label")) + R(1.9) * 2
            vOk:SetSize(iW, M.iOkH + iLift)
            vOk:SetPos(cw - px - iW, M.yOk - iLift)
        end
        SetOkLabel(vOk.bWait and (sBtn .. " (" .. iDelay .. ")") or sBtn)
        vOk:SetCursor(vOk.bWait and "arrow" or "hand")

        function vOk:OnCursorEntered()
            if not self.bWait then Snd("hover") end
        end

        function vOk:DoClick()
            if self.bWait or vM32.bHiding then return end
            Snd("click")
            HideM32()
        end

        function vOk:Think()
            if not self.bWait then return end
            local iLeft = math.ceil(self.fEnd - RealTime())
            if iLeft <= 0 then
                self.bWait = false
                self:SetCursor("hand")
                SetOkLabel(sBtn)
            elseif iLeft ~= self.iLeft then
                self.iLeft = iLeft
                SetOkLabel(sBtn .. " (" .. iLeft .. ")")
            end
        end

        function vOk:Paint(w, h)
            local bOn = not self.bWait
            self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 12)
            local f = self.fHover
            local oy = iLift - math.Round(2 * f)
            local bh = h - iLift
            local r = R(0.8)
            local cTxt = C.White
            if bOn then
                SUI.Accent(r, 0, oy, w, bh)
                if f > 0 then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.White, 26 * f)) end
                if self:IsDown() then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.Black, 22)) end
            else
                draw.RoundedBox(r, 0, oy, w, bh, C.Card2O)
                cTxt = C.Muted2
            end
            draw.SimpleText(self.sLabel, F("label"), w / 2, oy + bh / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end

        function vM32:Paint(w, h)
            surface.SetDrawColor(cOverlay)
            surface.DrawRect(0, 0, w, h)

            -- ombre portée + lueur ambrée de la carte (suivent son apparition)
            local x, y = vCard:GetPos()
            local fBase = surface.GetAlphaMultiplier()
            surface.SetAlphaMultiplier(fBase * vCard:GetAlpha() / 255)
            SUI.Shadow(R(1.2), x, y, cw, ch, R(1))
            Glow(R(1.2), x, y, cw, ch, C.Acc1, 18, 3, R(0.8), 0)
            surface.SetAlphaMultiplier(fBase)
        end

        -- Entrée de la carte (mIn .38s : glisse + léger rebond)
        function vM32:Think()
            if self.bPlaced then return end
            local t = (RealTime() - self.fT0) / 0.38
            local e = EaseBack(t, 1.2)
            vCard:SetPos(iCardX, iCardY + math.Round((1 - e) * R(1.2)))
            vCard:SetAlpha(255 * math.Clamp(t, 0, 1))
            if t >= 1 then self.bPlaced = true end
        end

        function vCard:Paint(w, h)
            local r = R(1.2)
            draw.RoundedBox(r, 0, 0, w, h, cM32Line)
            SUI.GradientV(r - 1, 1, 1, w - 2, h - 2, cM32Top, cM32Bot)

            -- En-tête
            local cy = M.yHead + M.iHeadH / 2
            SUI.BoxStroke(R(0.75), px, math.Round(cy - M.iIco / 2), M.iIco, M.iIco, cIcoBg, cIcoLine)
            SUI.DrawIconC("alert", px + M.iIco / 2, cy, R(1.45), C.Gold)
            SUI.DrawLines(M.tTitle, F("title"), px + M.iIco + R(1), math.Round(cy - M.iTitleH / 2), C.Txt, TEXT_ALIGN_LEFT, 1)
            local tx = w - px - M.iTagW
            SUI.BoxStroke(R(0.45), tx, math.Round(cy - M.iTagH / 2), M.iTagW, M.iTagH, cTagBg, cTagLine)
            DrawSpaced(M.tTag, tx + M.iTagW / 2, cy, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Texte
            if #M.tTxt > 0 then
                SUI.DrawLines(M.tTxt, F("body"), px, M.yTxt, C.Muted, TEXT_ALIGN_LEFT, 1.3)
            end

            -- Fenêtre Steam
            DrawSteam(px, M.yStw, M.S)

            -- Étapes numérotées
            local xr = M.xRight
            local iN = M.iN
            local rN = math.floor(iN / 2)
            for i = 1, #M.tSteps do
                local tS = M.tSteps[i]
                local ys = M.yRight + tS.y
                local ny = ys + R(0.05)
                Glow(rN, xr, ny, iN, iN, cGlowAcc, 89, 2, R(0.25), R(0.2))
                SUI.Accent(rN, xr, ny, iN, iN)
                draw.SimpleText(tS.sNum, F("small"), xr + iN / 2, ny + iN / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                SUI.DrawLines(tS.tLines, F("step"), xr + iN + R(0.75), ys, C.Txt, TEXT_ALIGN_LEFT, 1.2)
            end

            -- Note
            if M.tNote then
                local yn = M.yRight + M.yNote
                SUI.DrawIcon("alert", xr, yn + R(0.12), M.iNoteI, cNoteIco)
                SUI.DrawLines(M.tNote, F("mono"), xr + M.iNoteI + R(0.55), yn, C.Muted2, TEXT_ALIGN_LEFT, 1.2)
            end

            -- Ombre du bouton OK une fois déverrouillé
            if not vOk.bWait then
                local ox, oy = vOk:GetPos()
                local ow, oh = vOk:GetSize()
                Glow(R(0.8), ox, oy + iLift - math.Round(2 * vOk.fHover), ow, oh - iLift, cGlowAcc, 70, 3, R(0.4), R(0.6))
            end
        end
    end

    -- ==================================================================
    -- ÉTAT : équivalent des fonctions JS (setStage, showView, startLoading)
    -- ==================================================================
    local function SetStage(n)
        if st.iStage == n then return end
        st.iStage = n
        st.fStageT = RealTime()
        if n == 2 then
            st.fShown, st.fTarget = 0, 0
            st.sCnt, st.sModel = "", ""
        elseif n == 3 then
            st.fTarget = 100
            st.fDataDur = 0
            st.sCnt, st.sModel = "", ""
        end
    end

    local function ShowView(sView)
        st.sView = sView
        vHome:SetMouseInputEnabled(sView == "home")
    end

    -- Vue de départ (init() côté JS)
    if st.sView == "load" then
        st.bStarted = true
        SetStage(1)
    elseif istable(tData.x86) then
        -- Avertissement 32 bits par dessus l'accueil (jamais pendant le chargement)
        ShowM32(tData.x86)
    end
    ShowView(st.sView)

    -- ==================================================================
    -- CADRE : méthodes appelées par cl_interfaces (ex-appels Lua -> JS)
    -- Branchées en dernier : si la construction échoue, le cadre est intact.
    -- ==================================================================

    -- Clic sur "Rejoindre" ou compte à rebours AFK écoulé (startLoading JS)
    function vFrame:StartLoading(bAfk)
        if st.bStarted or st.bClosing then return end
        st.bStarted = true
        HideM32()
        SetStage(1)
        ShowView("load")
        SPL:BeginLoading(bAfk and true or false)
    end

    function vFrame:SPLShowLoading()
        if st.bStarted then return end
        st.bStarted = true
        SetStage(1)
        ShowView("load")
    end

    function vFrame:SPLProgress(fPct, iCur, iTotal, sModel)
        if st.iStage ~= 1 then SetStage(1) end
        st.fTarget = math.Clamp(tonumber(fPct) or 0, 0, 100)
        iCur, iTotal = tonumber(iCur) or 0, tonumber(iTotal) or 0
        st.sCnt = iTotal > 0 and string.format("%d / %d", iCur, iTotal) or ""
        sModel = tostring(sModel or "")
        st.sModel = sModel:match("([^/]*)$") or sModel
    end

    function vFrame:SPLData(iMs)
        SetStage(2)
        st.fDataT0 = RealTime()
        local fMs = tonumber(iMs)
        if not fMs or fMs == 0 then fMs = 1000 end
        st.fDataDur = math.max(300, fMs) / 1000
    end

    function vFrame:SPLDone()
        SetStage(3)
    end

    function vFrame:SPLClose()
        st.bClosing = true
    end

    function vFrame:Think()
        local fNow = RealTime()

        -- Fondu entre les vues (.35s)
        local bHome = st.sView == "home"
        st.fHome = SUI.Approach(st.fHome, bHome and 1 or 0, 10)
        st.fLoad = SUI.Approach(st.fLoad, bHome and 0 or 1, 10)
        vHome:SetAlpha(st.fHome * 255)
        vLoad:SetAlpha(st.fLoad * 255)
        if vHome:IsVisible() ~= (st.fHome > 0) then vHome:SetVisible(st.fHome > 0) end
        if vLoad:IsVisible() ~= (st.fLoad > 0) then vLoad:SetVisible(st.fLoad > 0) end

        -- Compte à rebours AFK (à 0 : chargement + envoi en Zone AFK)
        if tAfk then
            local iLeft = math.max(0, math.ceil(st.fAfkEnd - fNow))
            if iLeft ~= st.iAfkLeft then
                st.iAfkLeft = iLeft
                st.sAfkTime = string.format("%02d:%02d", math.floor(iLeft / 60), iLeft % 60)
            end
            if iLeft <= 0 then self:StartLoading(true) end
        end

        -- Barre : les données avancent seules sur la durée annoncée
        if st.iStage == 2 and st.fDataDur > 0 then
            st.fTarget = math.min(100, (fNow - st.fDataT0) / st.fDataDur * 100)
        end
        st.fShown = st.fShown + (st.fTarget - st.fShown) * math.min(FrameTime() * 7.7, 1)
        if st.fTarget - st.fShown < 0.05 then st.fShown = st.fTarget end

        -- Pastilles d'étapes (transition .35s, trait .5s)
        local iS = st.iStage
        st.fOn1 = SUI.Approach(st.fOn1, iS == 1 and 1 or 0, 9)
        st.fDone1 = SUI.Approach(st.fDone1, iS >= 2 and 1 or 0, 9)
        st.fOn2 = SUI.Approach(st.fOn2, iS == 2 and 1 or 0, 9)
        st.fDone2 = SUI.Approach(st.fDone2, iS >= 3 and 1 or 0, 9)
        st.fLine = SUI.Approach(st.fLine, iS >= 2 and 1 or 0, 7)
    end

    vFrame.Paint = PaintFrame
    vFrame.bLuaMenu = true

    return vFrame

end

