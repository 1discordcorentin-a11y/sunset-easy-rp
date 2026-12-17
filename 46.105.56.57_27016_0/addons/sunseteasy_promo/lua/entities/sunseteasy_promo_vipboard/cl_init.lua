-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/entities/sunseteasy_promo_vipboard/cl_init.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Panneau comparatif des grades VIP (client) : tout le tableau est
    dessine en 3D2D, aucun modele n'est rendu.

    Le contenu (colonnes, lignes, prix, lien) vient de SunsetPromo.VipBoard
    dans sh_config.lua : le meme tableau que la page VIP de la boutique web.

    Dessin : depuis le hook PostDrawOpaqueRenderables, PAS depuis ENT:Draw.
    Le moteur decide d'appeler ENT:Draw d'apres le petit modele cache sous
    le panneau : il disparaissait selon l'angle de vue, puis plus du tout
    (10/12/2026, DEV : entite recue par le client, Draw jamais appele).
    Le hook ne depend d'aucun calcul de visibilite ; le tampon de profondeur
    cache toujours le panneau derriere un mur. Coupe au-dela de 15 m et
    quand le panneau est derriere la camera ; une seule face dessinee, celle
    tournee vers la camera.

    /!\ HDR : pas de blanc pur (auto-exposition), textes en blanc casse.
    /!\ Pas de caractere hors latin (polices passees en latin par
    aaa_sunset_fontopti) : coche et tiret sont dessines.
]]--

include("shared.lua")

local CLASS   = "sunseteasy_promo_vipboard"
local CFG_KEY = "VipBoard"

-- ---------------------------------------------------------------------
--  Polices (une version plus petite pour les textes qui ne tiennent pas)
-- ---------------------------------------------------------------------
local function police(sNom, nTaille, nGras)
    surface.CreateFont(sNom, { font = "Montserrat", size = nTaille, weight = nGras, antialias = true })
end
police("SunsetVip_Title",     52, 900)
police("SunsetVip_Top",       22, 800)
police("SunsetVip_ColName",   34, 900)
police("SunsetVip_ColNameS",  28, 900)
police("SunsetVip_Badge",     18, 800)
police("SunsetVip_BadgeS",    15, 800)
police("SunsetVip_Label",     25, 700)
police("SunsetVip_LabelS",    21, 700)
police("SunsetVip_Value",     27, 800)
police("SunsetVip_ValueS",    22, 800)
police("SunsetVip_Price",     46, 900)
police("SunsetVip_PriceS",    38, 900)
police("SunsetVip_Sub",       19, 600)
police("SunsetVip_Inc",       20, 700)
police("SunsetVip_IncS",      17, 700)
police("SunsetVip_Btn",       26, 900)
police("SunsetVip_Hint",      22, 700)

-- ---------------------------------------------------------------------
--  Couleurs (jamais de 255 pur : HDR)
-- ---------------------------------------------------------------------
local COL_BG     = Color(13, 16, 32, 252)
local COL_EDGE   = Color(250, 250, 250, 18)
local COL_ROWBG  = Color(250, 250, 250, 6)
local COL_COLBG  = Color(250, 250, 250, 5)
local COL_TX     = Color(224, 227, 238)
local COL_MUTED  = Color(152, 157, 188)
local COL_MUTED2 = Color(112, 117, 150)
local COL_GREEN  = Color(46, 230, 168)
local COL_GOLD   = Color(250, 200, 90)
local COL_ACC    = Color(250, 82, 150)   -- le "VIP" du titre
local COL_BTNTX  = Color(32, 22, 42)
local COL_LINE   = Color(250, 200, 90, 40)
local COL_PILL   = Color(0, 0, 0, 140)

-- ---------------------------------------------------------------------
--  Mise en page (px, origine en HAUT-GAUCHE du panneau ; OX/OY recentrent)
-- ---------------------------------------------------------------------
local W, H   = 1240, 1080              -- = ENT.BoardW / BoardH (shared.lua)
local OX, OY = -W * 0.5, -H * 0.5

local LABEL_X, LABEL_W = 52, 340        -- colonne des libelles
-- colonne grise "sans VIP" puis les 3 grades
local COL_X = { 478, 658, 878, 1098 }  -- centres
local COL_W = { 140, 216, 216, 216 }

local Y_TOP, Y_NAME, Y_BADGE = 118, 150, 184
local COLBG_Y0 = 96
local ROW_Y0, ROW_H = 208, 38
local INC_X = { 52, 452, 852 }          -- 3 colonnes d'avantages inclus

-- Coche verte dessinee (le caractere unicode ne passe pas dans les
-- polices latines). Deux traits en polygones explicites : les rects
-- pivotes (DrawTexturedRectRotated) sortaient dans le mauvais sens en 3D2D.
local function drawStroke(x1, y1, x2, y2, t)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len == 0 then return end
    local nx, ny = -dy / len * t * 0.5, dx / len * t * 0.5
    -- dessine les deux sens d'enroulement : DrawPoly cull les polygones
    -- anti-horaires, et le sens percu depend de la face 3D2D
    surface.DrawPoly({
        { x = x1 + nx, y = y1 + ny },
        { x = x2 + nx, y = y2 + ny },
        { x = x2 - nx, y = y2 - ny },
        { x = x1 - nx, y = y1 - ny },
    })
    surface.DrawPoly({
        { x = x1 - nx, y = y1 - ny },
        { x = x2 - nx, y = y2 - ny },
        { x = x2 + nx, y = y2 + ny },
        { x = x1 + nx, y = y1 + ny },
    })
end

local function drawCheck(cx, cy, k)
    k = k or 1
    draw.NoTexture()
    surface.SetDrawColor(COL_GREEN)
    -- petit trait descendant puis grand trait montant : V de validation
    drawStroke(cx - 11 * k, cy - 1 * k, cx - 3 * k, cy + 7 * k, 5 * k)
    drawStroke(cx - 3 * k, cy + 7 * k, cx + 12 * k, cy - 9 * k, 5 * k)
end

-- "rien" : petit tiret gris
local function drawDash(cx, cy)
    surface.SetDrawColor(COL_MUTED2)
    surface.DrawRect(cx - 9, cy - 1, 18, 3)
end

-- La police normale si le texte tient dans nMax px, sinon la petite.
local function fit(s, sFont, sFontS, nMax)
    surface.SetFont(sFont)
    if surface.GetTextSize(s) <= nMax then return sFont end
    return sFontS
end

local function text(s, sFont, x, y, col, alignX)
    draw.SimpleText(s, sFont, x, y, col, alignX or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Une valeur du tableau : true = coche, false/nil = tiret, sinon texte.
local function drawValue(v, cx, cy, col, nMax)
    if v == true then
        drawCheck(cx, cy)
    elseif not v then
        drawDash(cx, cy)
    else
        local s = tostring(v)
        text(s, fit(s, "SunsetVip_Value", "SunsetVip_ValueS", nMax), cx, cy, col)
    end
end

local function drawBoard(CFG)
    local yBonus  = ROW_Y0 + #CFG.Rows * ROW_H + 4
    local yPrix   = yBonus + 88
    local ySep    = yPrix + 82
    local yInc    = ySep + 22
    local nIncL   = math.ceil(#(CFG.Included or {}) / #INC_X)
    local yHint   = yInc + 34 + nIncL * 28 + 8
    local yBtn    = yHint + 18

    -- fond + liseret
    draw.RoundedBox(18, OX, OY, W, H, COL_BG)
    surface.SetDrawColor(COL_EDGE)
    surface.DrawOutlinedRect(OX + 4, OY + 4, W - 8, H - 8, 2)

    -- fond des colonnes, jusqu'aux prix (dessous : les avantages inclus
    -- prennent toute la largeur)
    surface.SetDrawColor(COL_COLBG)
    surface.DrawRect(OX + COL_X[1] - COL_W[1] * 0.5, OY + COLBG_Y0, COL_W[1], ySep - COLBG_Y0)
    for i, col in ipairs(CFG.Cols) do
        local c = col.color
        local x0 = OX + COL_X[i + 1] - COL_W[i + 1] * 0.5
        surface.SetDrawColor(c.r, c.g, c.b, 12)
        surface.DrawRect(x0, OY + COLBG_Y0, COL_W[i + 1], ySep - COLBG_Y0)
        if col.vedette then
            surface.SetDrawColor(c.r, c.g, c.b, 110)
            surface.DrawOutlinedRect(x0, OY + COLBG_Y0, COL_W[i + 1], ySep - COLBG_Y0, 2)
        end
    end

    -- ---- Titre (2 parties pour la couleur du "VIP") ----
    surface.SetFont("SunsetVip_Title")
    local w1 = surface.GetTextSize(CFG.Title .. " ")
    local w2 = surface.GetTextSize(CFG.TitleAcc)
    local x0 = -(w1 + w2) * 0.5
    draw.SimpleText(CFG.Title .. " ", "SunsetVip_Title", x0, OY + 22, COL_TX)
    draw.SimpleText(CFG.TitleAcc, "SunsetVip_Title", x0 + w1, OY + 22, COL_ACC)

    -- ---- Entetes de colonnes ----
    text("Avantages", "SunsetVip_Label", OX + LABEL_X, OY + Y_BADGE, COL_MUTED2, TEXT_ALIGN_LEFT)

    local base = CFG.Base or { top = "", name = "SANS VIP" }
    local cx1 = OX + COL_X[1]
    text(base.top or "", "SunsetVip_Top", cx1, OY + Y_TOP, COL_MUTED2)
    text(base.name, fit(base.name, "SunsetVip_ColNameS", "SunsetVip_Badge", COL_W[1] - 12), cx1, OY + Y_NAME, COL_MUTED)

    for i, col in ipairs(CFG.Cols) do
        local cx, nMax = OX + COL_X[i + 1], COL_W[i + 1] - 12
        text(col.top or "", "SunsetVip_Top", cx, OY + Y_TOP, col.color)
        text(col.name, fit(col.name, "SunsetVip_ColName", "SunsetVip_ColNameS", nMax), cx, OY + Y_NAME, col.color)
        if col.badge and col.badge ~= "" then
            local sFont = fit(col.badge, "SunsetVip_Badge", "SunsetVip_BadgeS", nMax - 20)
            surface.SetFont(sFont)
            local bw = surface.GetTextSize(col.badge)
            draw.RoundedBox(12, cx - bw * 0.5 - 10, OY + Y_BADGE - 14, bw + 20, 28, COL_PILL)
            text(col.badge, sFont, cx, OY + Y_BADGE, col.color)
        end
    end

    -- ---- Lignes ----
    for i, row in ipairs(CFG.Rows) do
        local y = OY + ROW_Y0 + (i - 1) * ROW_H
        if i % 2 == 1 then
            surface.SetDrawColor(COL_ROWBG)
            surface.DrawRect(OX + 28, y, W - 56, ROW_H)
        end
        local cy = y + ROW_H * 0.5
        text(row[1], fit(row[1], "SunsetVip_Label", "SunsetVip_LabelS", LABEL_W), OX + LABEL_X, cy, COL_MUTED, TEXT_ALIGN_LEFT)
        for c = 1, 4 do
            drawValue(row[c + 1], OX + COL_X[c], cy, c == 1 and COL_MUTED or COL_TX, COL_W[c] - 10)
        end
    end

    -- ---- Ligne cadeau (valeurs dorees) ----
    local B = CFG.Bonus
    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(OX + 28, OY + yBonus, W - 56, 2)
    local cyB = OY + yBonus + 26
    text(B[1], fit(B[1], "SunsetVip_Label", "SunsetVip_LabelS", LABEL_W), OX + LABEL_X, cyB, COL_GOLD, TEXT_ALIGN_LEFT)
    for c = 1, 4 do
        drawValue(B[c + 1], OX + COL_X[c], cyB, COL_GOLD, COL_W[c] - 10)
    end
    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(OX + 28, OY + yBonus + 52, W - 56, 2)

    -- ---- Prix ----
    text("Prix", "SunsetVip_Label", OX + LABEL_X, OY + yPrix, COL_MUTED, TEXT_ALIGN_LEFT)
    for c = 1, 4 do
        local p = CFG.Prices[c]
        if p then
            local cx, nMax = OX + COL_X[c], COL_W[c] - 12
            if c == 1 then
                text(p.main, fit(p.main, "SunsetVip_Value", "SunsetVip_ValueS", nMax), cx, OY + yPrix, COL_MUTED)
            else
                local col = CFG.Cols[c - 1].color
                text(p.main, fit(p.main, "SunsetVip_Price", "SunsetVip_PriceS", nMax), cx, OY + yPrix - 8, col)
                if p.sub then text(p.sub, "SunsetVip_Sub", cx, OY + yPrix + 26, COL_MUTED2) end
                if p.sub2 then text(p.sub2, "SunsetVip_Sub", cx, OY + yPrix + 48, COL_MUTED2) end
            end
        end
    end
    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(OX + 28, OY + ySep, W - 56, 2)

    -- ---- Inclus dans les trois grades ----
    if CFG.Included and #CFG.Included > 0 then
        text(CFG.IncludedTitle or "", "SunsetVip_Label", OX + LABEL_X, OY + yInc + 4, COL_GOLD, TEXT_ALIGN_LEFT)
        local nW = INC_X[2] - INC_X[1] - 40
        for i, s in ipairs(CFG.Included) do
            local k = (i - 1) % #INC_X + 1
            local ligne = math.floor((i - 1) / #INC_X)
            local x, cy = OX + INC_X[k], OY + yInc + 38 + ligne * 28
            drawCheck(x + 12, cy, 0.8)
            text(s, fit(s, "SunsetVip_Inc", "SunsetVip_IncS", nW), x + 32, cy, COL_TX, TEXT_ALIGN_LEFT)
        end
    end

    -- ---- Indication + boutons ----
    text(CFG.HintText, "SunsetVip_Hint", 0, OY + yHint, COL_MUTED)
    for i, col in ipairs(CFG.Cols) do
        local cx = OX + COL_X[i + 1]
        draw.RoundedBox(14, cx - 98, OY + yBtn, 196, 50, col.color)
        text(CFG.BtnText, "SunsetVip_Btn", cx, OY + yBtn + 25, COL_BTNTX)
    end
end

-- ---------------------------------------------------------------------
--  Rendu
-- ---------------------------------------------------------------------
local MAX_DIST_SQR = 1500 * 1500
-- demi-diagonale du panneau (~90 u) : derriere la camera au-dela de ca,
-- aucun bout du panneau n'est a l'ecran
local RAYON = 95

-- L'entite ne dessine rien elle-meme (ni le petit modele, ni le tableau).
function ENT:Draw() end
function ENT:DrawTranslucent() end

local function dessiner(ent, CFG)
    local pos = ent:GetPos()
    local yaw = ent:GetAngles().y
    local vVersCam = EyePos() - pos
    local nScale = ent.BoardScale or 0.11

    -- Seule la face tournee vers la camera (l'autre, vue de dos, serait
    -- invisible) : celle dont l'axe Up du 3D2D pointe vers la camera.
    for _, nSide in ipairs({ 90, -90 }) do
        local ang = Angle(0, yaw + nSide, 90)
        if ang:Up():Dot(vVersCam) >= 0 then
            cam.Start3D2D(pos, ang, nScale)
                drawBoard(CFG)
            cam.End3D2D()
            return
        end
    end
end

local tPanneaux, nProchaineListe = {}, 0
hook.Add("PostDrawOpaqueRenderables", "SunsetPromo_VipBoard", function(bDepth, bSkybox, b3DSky)
    if bDepth or bSkybox or b3DSky then return end
    local CFG = SunsetPromo and SunsetPromo[CFG_KEY]
    if not CFG or not CFG.Rows then return end

    local now = RealTime()
    if now >= nProchaineListe then
        tPanneaux = ents.FindByClass(CLASS)
        nProchaineListe = now + 1
    end
    if #tPanneaux == 0 then return end

    local eye, fwd = EyePos(), EyeVector()
    for _, ent in ipairs(tPanneaux) do
        if IsValid(ent) and not ent:IsDormant() and not ent:GetNoDraw() then
            local v = ent:GetPos() - eye
            if v:LengthSqr() <= MAX_DIST_SQR and fwd:Dot(v) > -RAYON then
                dessiner(ent, CFG)
            end
        end
    end
end)

