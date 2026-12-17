-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/cl_functions.lua
Sunset.tRegistedFonts = Sunset.tRegistedFonts or {}
Sunset.ScrW = Sunset.ScrW or ScrW()
Sunset.ScrH = Sunset.ScrH or ScrH()

function Sunset:RX(x)
    return x / 1920 * Sunset.ScrW
end

function Sunset:RY(y)
    return y / 1080 * Sunset.ScrH
end

function RX(x)
	return Sunset:RX(x) 
end

function RY(y)
	return Sunset:RY(y) 
end

function Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)

    local sDefaultFont, iDefaultSize = sFont, iSize

    if isnumber(sFont) and isstring(iSize) then
        sFont, iSize = iSize, sFont
    elseif isnumber(sFont) and not iSize then
        iSize = sFont
        sFont = "Medium"
    end
    
    sFont = sFont or "Medium"
    if not Sunset.Constants["sFonts"][sFont] then return end

    iSize = iSize or 25
    iWeigth = iWeigth or 600
    b3D2D = b3D2D or false
    
    local sFontName = ((b3D2D and "Sunset:Font:3D2D:%s:%i" or "Sunset:Font:%s:%i")):format(sFont, iSize)
    if not Sunset.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or Sunset:RX(iSize)),
            weight = (b3D2D and iWeigth or Sunset:RY(iWeigth))
        })

        Sunset.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function Sunset:Font3D2D(sFont, iSize)
    return Sunset:CreateFont(sFont, iSize, nil, true)
end

Sunset.Font = Font
Sunset.tRegisteredDics = Sunset.tRegisteredDics or {}
Sunset.tRegisteredPolys = Sunset.tRegisteredPolys or {}
-- SUNSET PERF 24/09/2026 : tampons de dessin deja translates (1 par disque en cache) + compteur
-- d'entrees, pour plafonner le cache (voir DrawDisc).
Sunset.tRegisteredDiscDraws = Sunset.tRegisteredDiscDraws or {}
Sunset.iRegisteredDicsCount = Sunset.iRegisteredDicsCount or 0

-- SUNSET PERF 24/09/2026 : au-dela de ce nombre de disques differents, le cache est vide puis
-- reconstruit a la demande (memoire bornee quoi qu'il arrive).
local DISC_CACHE_MAX = 128

-- Draw a filled circle
function Sunset:DrawDisc(x, y, iRadius, iProgress, cColor, iOffset)

	if not isnumber(x) or not isnumber(y) then return end

	iOffset = iOffset or 0
	iRadius = iRadius or 25
	iProgress = math.floor(iProgress or 360) -- the loop only uses integer steps, so flooring keeps identical geometry
	cColor = cColor or color_white

	-- SUNSET PERF 24/09/2026 : fuite memoire. Un rayon anime (Lerp) ou un decalage qui tourne
	-- (crochetage) donnait une cle nouvelle a CHAQUE image -> ~30-70 Mo jamais liberes par
	-- crochetage. On arrondit rayon au 1/4 de pixel et decalage au degre (ecart visuel < 1/8 px
	-- et < 0,5 degre) : le nombre de disques differents devient borne.
	iRadius = math.Round(iRadius * 4) / 4
	iOffset = math.Round(iOffset)

    -- Cache the geometry relative to the origin (no x/y in the key) so the same disc isn't rebuilt
    -- every frame and the cache can't grow unbounded when the disc moves around the screen.
    local sId = ("%s_%s_%s"):format(iRadius, iProgress, iOffset)
    local tDisc = Sunset.tRegisteredDics[sId]
    if not tDisc then

        -- SUNSET PERF 24/09/2026 : plafond du cache (garde-fou si un appelant varie encore trop).
        if Sunset.iRegisteredDicsCount >= DISC_CACHE_MAX then
            Sunset.tRegisteredDics = {}
            Sunset.tRegisteredDiscDraws = {}
            Sunset.iRegisteredDicsCount = 0
        end
        Sunset.iRegisteredDicsCount = Sunset.iRegisteredDicsCount + 1

        tDisc = {}
        tDisc[1] = { x = 0, y = 0 }
        for i = 0, iProgress do
            local iRad = math.rad(-i + iOffset)
            tDisc[#tDisc + 1] = { x = math.sin(iRad) * iRadius, y = math.cos(iRad) * iRadius }
        end
        tDisc[#tDisc + 1] = { x = 0, y = 0 }

        Sunset.tRegisteredDics[sId] = tDisc

    end

	draw.NoTexture()
	surface.SetDrawColor(cColor)

    -- Translate the cached origin-relative polygon to (x, y) by baking the offset into the
    -- vertices. We deliberately avoid cam.PushModelMatrix here: surface.DrawPoly does not
    -- reliably honour the model matrix inside a VGUI Paint on every render path (notably with
    -- multicore rendering enabled, or when another addon leaves render state dirty), which
    -- collapsed the disc to the panel origin and left only a quadrant visible in production.
    -- The trig is still cached above, so this stays cheap (just additions, no sin/cos per frame).
    -- SUNSET PERF 24/09/2026 : le tampon translate est garde par disque et reutilise. Meme
    -- position qu'a l'appel precedent (icones du HUD) -> rien n'est recalcule ; sinon les
    -- sommets sont mis a jour sur place. Plus aucune table allouee par image (avant : 363 par
    -- disque complet et par image).
    local tCache = Sunset.tRegisteredDiscDraws[sId]
    if not tCache then
        tCache = { tDraw = {} }
        Sunset.tRegisteredDiscDraws[sId] = tCache
    end

    local tDraw = tCache.tDraw
    if tCache.x ~= x or tCache.y ~= y or #tDraw ~= #tDisc then
        for i = 1, #tDisc do
            local p = tDisc[i]
            local d = tDraw[i]
            if d then
                d.x, d.y = p.x + x, p.y + y
            else
                tDraw[i] = { x = p.x + x, y = p.y + y }
            end
        end
        tCache.x, tCache.y = x, y
    end

    surface.DrawPoly(tDraw)

end

-- Draw a progress circle
function Sunset:DrawArc(x, y, iRadius, iRadiusTwo, iProgress, cColor, iOffset)

	iRadiusTwo = iRadiusTwo or Sunset:RY(5)
	iOffset = iOffset or 0

    Sunset:DrawStencilMask(function()
        Sunset:DrawDisc(x, y, iRadius, nil, color_white)
    end, function()
        Sunset:DrawDisc(x, y, iRadius + iRadiusTwo, iProgress, cColor, iOffset)
    end, true)

	return iOffset

end

-- Draw a reversed stencil mask
function Sunset:DrawStencilMask(fcMask, fcRender, bInvert)

	if not isfunction(fcMask) or not isfunction(fcRender) then return end

	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilWriteMask(1)
	render.SetStencilTestMask(1)

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(1)

	fcMask()

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilReferenceValue(bInvert and 0 or 1)

	fcRender()

	render.SetStencilEnable(false)
	render.ClearStencil()

end

-- Wrap a text
function Sunset:WrapText(sText, sFont, iMaxWeigth)

    surface.SetFont(sFont)

    local tLines = {}
    local tWords = string.Split(sText, " ")
    local sLine = ""

    for _, sWord in ipairs(tWords) do

        local iWordW = surface.GetTextSize(sWord)
        local iLineW = surface.GetTextSize(sLine)

        if iLineW + iWordW > iMaxWeigth then
            tLines[#tLines + 1] = sLine
            sLine = ""
        end

        if sLine ~= "" then
            sLine = ("%s "):format(sLine)
        end

        sLine = ("%s%s"):format(sLine, sWord)

    end

    if sLine ~= "" then
        tLines[#tLines + 1] = sLine
    end

    return table.concat(tLines, "\n")

end

-- Auto wrap a text
function Sunset:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end

local mBlur = Sunset:GetMaterial("blurscreen")
function Sunset:DrawBlur(vPanel, iAmount) 

	local x, y = vPanel:LocalToScreen(0, 0)
	local scrW, scrH = Sunset.ScrW, Sunset.ScrH

	surface.SetDrawColor(color_white)
	surface.SetMaterial(mBlur)

	for i = 1, 3 do 
		mBlur:SetFloat("$blur", (i / 3) * (iAmount or 6)) 
		mBlur:Recompute() 
		render.UpdateScreenEffectTexture() 
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH) 
	end

end

function Sunset:DrawHUDBlur(x, y, w, h, amount)

    surface.SetDrawColor(color_white)
    surface.SetMaterial(mBlur)

    for i = 1, 3 do

        mBlur:SetFloat("$blur", (i / 3) * (amount or 6))
        mBlur:Recompute()

        render.SetScissorRect(x, y, x + w, y + h, true)
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, Sunset.ScrW, Sunset.ScrH)
        render.SetScissorRect(0, 0, 0, 0, false)

    end

end

-- Draw a 3D2D Sphere on a position
function Sunset:Draw3D2DSphere(vecPos, iRadius, cColor, iDistance, iSphereQuality, iOffset)

    iRadius = iRadius or 100
    cColor = cColor or color_white

    iDistance = iDistance or 500 ^ 2
    iSphereQuality = iSphereQuality or 45
    iOffset = iOffset or 10

    if LocalPlayer():GetPos():DistToSqr(vecPos) > iDistance then return end
    
    local iCurrentRadius = 10
    local iAnimStart = 0
    local iAnimDuration = 0.5
    local vecCurrentColor = cColor:ToVector()
    local vecNewColor = cColor:ToVector()

    local cNegative = ColorAlpha(color_black, 0)

    if iCurrentRadius ~= iRadius then
        iCurrentRadius = Lerp((SysTime() - iAnimStart) / iAnimDuration, iCurrentRadius, iRadius)

        if math.ceil(iCurrentRadius) == math.ceil(iRadius) then
            iCurrentRadius = iRadius
        end
    end

    vecCurrentColor = LerpVector(FrameTime(), vecCurrentColor, vecNewColor)

    -- Clear stencil
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    -- Draw our stencil
    render.SetColorMaterial()
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilTestMask(0xFF)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)

    render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
    render.DrawSphere(vecPos, -iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_INCR)
    render.DrawSphere(vecPos, -(iCurrentRadius - iOffset), iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius - iOffset, iSphereQuality, iSphereQuality, cNegative)
    
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    cam.Start2D()
        surface.SetDrawColor(vecCurrentColor:ToColor())
        surface.DrawRect(0, 0, Malkidow.ScrW, Malkidow.ScrH)
    cam.End2D()

    render.SetStencilEnable(false)
    render.ClearStencil()

end

-- Lerp a color
function Sunset:LerpColor(iTime, cForm, cTo)

    iTime = iTime or FrameTime()
    cForm = cForm or color_white
    cTo = cTo or color_white

    local r = Lerp(iTime, cForm.r, cTo.r)
    local g = Lerp(iTime, cForm.g, cTo.g)
    local b = Lerp(iTime, cForm.b, cTo.b)
    local a = Lerp(iTime, cForm.a, cTo.a)

    return Color(r, g, b, a)

end

-- Draw a text with multiple colors in it
function Sunset:MultiColorText(sFont, x, y, xAlign, yAlign, ...)

	surface.SetFont(sFont)

	local tArgs = {...}
	local CurX = x
	local CurColor = nil
	local AllText = ""

	for _, v in ipairs(tArgs) do

		if not IsColor(v) then
			AllText = AllText .. tostring(v)
		end

	end

	local w, h = surface.GetTextSize(AllText)

	if xAlign == 1 then
		CurX = x - w/2
	elseif xAlign == TEXT_ALIGN_RIGHT then
		CurX = x - w
	end

	if yAlign == 1 then
		y = y - h/2
	elseif yAlign == TEXT_ALIGN_BOTTOM then
		y = y - h
	end

	for _, v in ipairs(tArgs) do

		if IsColor(v) or istable(v) then

			CurColor = Color(v.r, v.g, v.b, v.a)
			continue

		elseif CurColor == nil then
			CurColor = color_white
		end

		local sText = tostring(v)
        draw.DrawText(sText, sFont, CurX, y, CurColor)

		CurX = CurX + surface.GetTextSize(sText)

	end

end

-- ===========================================================================
-- Style "Epure" (13/12/2026) : les outils de dessin communs a tout ce qui
-- s'affiche a l'ecran en jeu (HUD, notifications, conteneur, grade, radio...).
-- Pas de boite ni de capsule : du texte avec un fin contour sombre et l'ombre
-- du HUD, un petit trait de couleur debout, des barres fines en rectangles.
-- Seules les touches du clavier gardent leur petit fond.
--   local E = Sunset.Epure
--   E.Texte, E.Largeur, E.Trait, E.Barre, E.Touche, E.Image, E.Pile
-- ===========================================================================
Sunset.Epure = Sunset.Epure or {}
local E = Sunset.Epure

E.cTexte  = Color(238, 240, 255)
E.cGris   = Color(204, 209, 232)   -- textes secondaires (plus clair qu'un gris de boite : il n'y a plus de fond)
E.cAmbre  = Color(255, 177, 85)
E.cOrange = Color(255, 122, 72)
E.cRouge  = Color(255, 93, 108)
E.cVert   = Color(46, 230, 168)
E.cBleu   = Color(77, 181, 255)
E.cOr     = Color(255, 213, 138)

-- Pixels pour un ecran de 1920 de large, arrondis
function E.U(v) return math.Round(v / 1920 * ScrW()) end
local U = E.U

function E.Largeur(sTexte, sPolice)
    surface.SetFont(sPolice)
    return surface.GetTextSize(sTexte)
end

-- Texte sans fond : contour fin (4 passes), ombre, puis le texte. Renvoie largeur, hauteur.
-- ax : gauche par defaut ; ay : centre par defaut (TEXT_ALIGN_TOP / TEXT_ALIGN_BOTTOM sinon).
-- fAlpha (0 a 1) : pour les fondus.
function E.Texte(sTexte, sPolice, x, y, c, ax, ay, fAlpha)
    fAlpha = fAlpha or 1
    surface.SetFont(sPolice)
    local tw, th = surface.GetTextSize(sTexte)
    if ax == TEXT_ALIGN_CENTER then x = x - tw / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - tw end
    if ay == TEXT_ALIGN_BOTTOM then y = y - th elseif ay ~= TEXT_ALIGN_TOP then y = y - th / 2 end
    x, y = math.ceil(x), math.ceil(y)
    local o1, o2 = math.max(1, U(1)), math.max(1, U(2))
    surface.SetTextColor(0, 0, 0, 160 * fAlpha)
    surface.SetTextPos(x - o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x + o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x, y - o1) surface.DrawText(sTexte)
    surface.SetTextPos(x, y + o1) surface.DrawText(sTexte)
    surface.SetTextColor(0, 0, 0, 215 * fAlpha)
    surface.SetTextPos(x + o1, y + o2) surface.DrawText(sTexte)
    surface.SetTextColor(c.r, c.g, c.b, (c.a or 255) * fAlpha)
    surface.SetTextPos(x, y) surface.DrawText(sTexte)
    return tw, th
end

-- Trait de couleur debout (piste sombre dessous) ; renvoie sa largeur
function E.Trait(x, y, h, c, fAlpha)
    fAlpha = fAlpha or 1
    local w = math.max(3, U(3))
    x, y, h = math.Round(x), math.Round(y), math.Round(h)
    surface.SetDrawColor(0, 0, 0, 150 * fAlpha)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(c.r, c.g, c.b, 255 * fAlpha)
    surface.DrawRect(x, y, w, h)
    return w
end

-- Barre fine : piste sombre, remplissage f (0 a 1) de la couleur c
function E.Barre(x, y, w, h, f, c, fAlpha)
    fAlpha = fAlpha or 1
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    surface.SetDrawColor(0, 0, 0, 170 * fAlpha)
    surface.DrawRect(x - 1, y - 1, w + 2, h + 2)
    local wPlein = math.Round(w * math.Clamp(f, 0, 1))
    if wPlein > 0 then
        surface.SetDrawColor(c.r, c.g, c.b, 255 * fAlpha)
        surface.DrawRect(x, y, wPlein, h)
    end
end

-- Touche du clavier (son petit fond), centree en hauteur sur cy ; renvoie sa largeur.
-- iTaille : taille du texte (15 par defaut).
local cToucheOmbre, cToucheBord, cToucheFond, cToucheTexte = Color(0, 0, 0, 120), Color(255, 255, 255, 30), Color(32, 37, 66), Color(238, 240, 255)
function E.LargeurTouche(sTexte, iTaille)
    iTaille = iTaille or 15
    return math.max((E.Largeur(sTexte, Sunset:CreateFont("Bold", iTaille))) + U(iTaille * 0.9), U(iTaille * 1.85))
end

function E.Touche(x, cy, sTexte, iTaille, fAlpha)
    iTaille, fAlpha = iTaille or 15, fAlpha or 1
    local w, h = E.LargeurTouche(sTexte, iTaille), U(iTaille * 1.75)
    local r = math.max(3, U(iTaille * 0.4))
    x = math.Round(x)
    local y = math.Round(cy - h / 2)
    cToucheOmbre.a, cToucheBord.a, cToucheFond.a, cToucheTexte.a = 120 * fAlpha, 30 * fAlpha, 255 * fAlpha, 255 * fAlpha
    draw.RoundedBox(r, x, y + math.max(1, U(2)), w, h, cToucheOmbre)
    draw.RoundedBox(r, x, y, w, h, cToucheBord)
    draw.RoundedBox(math.max(2, r - 1), x + 1, y + 1, w - 2, h - 3, cToucheFond)
    draw.SimpleText(sTexte, Sunset:CreateFont("Bold", iTaille), x + w / 2, y + (h - 2) / 2, cToucheTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w
end

-- Image (icone) avec son ombre ; c = teinte (blanc par defaut)
function E.Image(mat, x, y, w, h, c, fAlpha)
    fAlpha = fAlpha or 1
    x, y = math.Round(x), math.Round(y)
    surface.SetMaterial(mat)
    surface.SetDrawColor(0, 0, 0, 150 * fAlpha)
    surface.DrawTexturedRect(x + math.max(1, U(1)), y + math.max(1, U(2)), w, h)
    if c then surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * fAlpha) else surface.SetDrawColor(255, 255, 255, 255 * fAlpha) end
    surface.DrawTexturedRect(x, y, w, h)
end

-- Empilement : plusieurs addons affichent au meme endroit de l'ecran. Chacun
-- annonce sa hauteur a chaque image et recoit sa place ; ils se rangent par
-- ordre sans se chevaucher (un element absent ne prend pas de place).
--   zone "hg" : haut gauche, vers le bas   (x = E.U(25))
--   zone "hc" : haut centre, vers le bas   (sous la barre du haut du HUD)
--   zone "bc" : bas centre, vers le haut
--   zone "bd" : bas droite, vers le haut   (au-dessus des munitions ; bord droit = ScrW() - E.U(20))
-- Renvoie le y du haut de l'emplacement.
--   hg : 1 rappel des touches, 2 radio, 3 annonce de famille, 4 territoire,
--        5 recapitulatif du metier (journaliste, pompier, taxi, livreur, peche, cuisine),
--        6 journal en main, 9 notifications
--   hc : 1 annonce du serveur, 2 giveaway, 3 appel, 4 notifs du telephone, 5 braquage (police),
--        6 alerte de metier (pompier, taxi), 7 consigne de la peche
--   bc : 1 grade, 2 conteneur, 3 braquage, 4 examen du PPA, 5 mains du cuisinier
--   bd : 1 safezone, 2 poison
local tPiles = { hg = {}, hc = {}, bc = {}, bd = {} }

local function HautCentre()
    local y = math.floor(ScrH() * 0.075)
    if SHUD and SHUD.GetWantedHUDBottom then
        local bOk, iBas = pcall(SHUD.GetWantedHUDBottom, SHUD, LocalPlayer())
        if bOk and isnumber(iBas) and iBas > 0 then y = math.max(y, math.floor(iBas + ScrH() * 0.012)) end
    end
    return y
end

function E.Pile(sZone, sCle, iOrdre, h)
    local tZone = tPiles[sZone]
    local n = FrameNumber()
    local t = tZone[sCle]
    if not t then t = {} tZone[sCle] = t end
    t.o, t.h, t.f = iOrdre, h, n

    local iEcart, iPris = U(10), 0
    for _, v in pairs(tZone) do
        if v ~= t and v.o < iOrdre and n - v.f <= 1 then iPris = iPris + v.h + iEcart end
    end

    if sZone == "bc" then return ScrH() - U(35) - iPris - h end
    if sZone == "bd" then
        -- opti_sunset_hud publie la place des munitions a chaque image (SunsetHUDMunitions)
        local M = SunsetHUDMunitions
        local iBas = (M and M.frame and n - M.frame <= 2) and (M.haut - U(10)) or (ScrH() - U(20))
        return iBas - iPris - h
    end
    if sZone == "hc" then return HautCentre() + iPris end
    return U(17) + iPris
end

-- Action en cours (peche, reparation, controle d'un point de ronde...) : un titre,
-- sa valeur en couleur et une barre fine, juste sous le viseur. Renvoie le y du bas
-- (pour ajouter une consigne dessous).
function E.Action(sTitre, sValeur, f, c)
    c = c or E.cAmbre
    local sPolice = Sunset:CreateFont("Bold", 16)
    local w1 = E.Largeur(sTitre, sPolice)
    local w2 = sValeur and ((E.Largeur(sValeur, sPolice)) + U(8)) or 0
    local cy = math.floor(ScrH() * 0.62)
    local x = math.Round((ScrW() - w1 - w2) / 2)
    E.Texte(sTitre, sPolice, x, cy, E.cTexte)
    if sValeur then E.Texte(sValeur, sPolice, x + w1 + U(8), cy, c) end
    local bw, bh = U(240), math.max(3, U(4))
    E.Barre((ScrW() - bw) / 2, cy + U(15), bw, bh, f, c)
    return cy + U(15) + bh
end

