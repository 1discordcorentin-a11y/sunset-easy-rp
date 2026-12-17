-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/sunseteasy_marketplace/cl_menu_lua.lua
--[[
    SunsetEasyRP - Marketplace
    Menu en Lua pur (VGUI, clients 32 bits)

    Même menu que la version DHTML (cl_menu.lua), rendu avec le kit SunsetUI
    (opti_lib_sunsetlibrary). Choisi par Marketplace:OpenMenu quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Mêmes données (net "Marketplace:Data", JSON poussé par Marketplace:PushData),
    même polling (action 1 toutes les C.PollInterval s) et mêmes actions que le
    pont JS "gmod.*" : 2 = déposer une demande, 3 = acheter, 4 = annuler.
    Le rem de la page HTML vaut min(vh/52, vw/82) : identique au kit (K = 1).
]]--

Marketplace = Marketplace or {}

-- Kit résolu à l'ouverture (l'ordre de chargement des addons n'est pas garanti)
local SUI, C
local tEmpty = {}

-- Couleurs propres au marketplace (pré-mélangées sur leur fond, opaques)
local cTopBg      = Color(255, 255, 255, 4)   -- barre du haut : rgba(255,255,255,.015)
local cSideCard   = Color(20, 21, 38)         -- --card sur la barre latérale
local cSideLine   = Color(31, 32, 48)         -- --stroke sur la barre latérale
local cPill       = Color(45, 47, 62)         -- pastille d'onglet : rgba(255,255,255,.14)
local cPillOn     = Color(0, 0, 0, 56)        -- pastille sur le dégradé : rgba(0,0,0,.22)
local cChipCb     = Color(61, 64, 83)         -- compteur de filtre : rgba(255,255,255,.16)
local cMineBg     = Color(34, 28, 47)         -- ma demande : rgba(255,122,72,.07)
local cMineLine   = Color(100, 56, 54)        -- rgba(255,122,72,.35)
local cBadgeMine  = Color(64, 42, 53)         -- badge : rgba(255,122,72,.16)
local cBadgeStaff = Color(39, 43, 68)         -- badge staff : rgba(110,116,148,.18)
local cBuyLine    = Color(35, 128, 109)       -- bouton Acheter : rgba(46,230,168,.5)
local cBuyBgH     = Color(27, 55, 67)         -- survol : rgba(46,230,168,.14)
local cCancelLine = Color(128, 57, 76)        -- bouton Annuler : rgba(255,93,108,.45)
local cCancelBgH  = Color(56, 36, 58)         -- survol : rgba(255,93,108,.14)
local cModalCard  = Color(33, 38, 71)         -- --card sur un popup
local cModalLine  = Color(45, 50, 80)         -- --stroke sur un popup
local cInputBg    = Color(18, 22, 46)         -- champ : rgba(0,0,0,.28) sur un popup
local cStepNum    = Color(64, 49, 70)         -- numéro d'étape : rgba(255,122,72,.14)

-- Polices (peu de combinaisons : elles sont partagées avec le reste du kit)
local tFontDefs = {
    title  = { "Bold", 1.3 },       -- titres (barre du haut, popups)
    stat   = { "Bold", 1.25 },      -- soldes de la barre latérale
    h2     = { "Bold", 1.05 },      -- noms de produits, prix
    bodyb  = { "Bold", 0.9 },       -- noms des lignes, textes en gras
    body   = { "SemiBold", 0.84 },  -- textes courants
    btn    = { "Bold", 0.78 },      -- boutons, onglets
    smallb = { "Bold", 0.72 },      -- filtres, badges, compteurs
    small  = { "SemiBold", 0.74 },  -- sous-textes
    tiny   = { "Bold", 0.64 },      -- étiquettes, pastilles
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "Marketplace:LuaFonts", function()
    tFontCache = {}
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- 1234567 -> "1 234 567" (fmt du JS)
local function Fmt(n)
    n = math.Round(tonumber(n) or 0)
    local s = string.format("%.0f", math.abs(n))
    s = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    s = s:gsub("^ ", "")
    return (n < 0 and "-" or "") .. s
end

local function Money(n)
    return Fmt(n) .. " $"
end

-- Chiffres seulement (digits du JS) -> nombre
local function Digits(s)
    return tonumber((string.gsub(tostring(s or ""), "%D", ""))) or 0
end

-- Initiale d'un pseudo (hors Latin-1 : "?" plutôt qu'un carré vide)
local function Initial(s)
    s = string.Trim(tostring(s or "?"))
    local c = s:match(utf8.charpattern) or "?"
    if #c > 1 and not c:match("^[\194\195]") then c = "?" end
    return SUI.Upper(c)
end

-- Icône SVG du HTML -> icône du kit (mêmes noms Feather), "box" sinon
local function ProdIcon(sIcon)
    if isstring(sIcon) and sIcon ~= "" and SUI.IconMat(sIcon) then return sIcon end
    return "box"
end

local function Hover(v)
    v.fHover = SUI.Approach(v.fHover or 0, v:IsHovered() and 1 or 0, 14)
    return v.fHover
end

-- Mise en page immédiate (de haut en bas) : la position de défilement peut
-- être restaurée sans attendre la frame suivante
local function LayoutNow(v)
    v:InvalidateLayout(true)
    for _, vChild in ipairs(v:GetChildren()) do LayoutNow(vChild) end
end

-- Texte riche : segments { texte, police, couleur } -> mots placés ligne par
-- ligne pour une largeur donnée (calculé une fois, hors Paint). Un segment qui
-- commence sans espace reste collé au mot précédent ("l'" + "argent").
local function RichLayout(tSegs, iMaxW, iLineH)
    local tWords = {}
    local bPrevSpace = true
    for _, tSeg in ipairs(tSegs) do
        local s, sFont, c = tSeg[1], tSeg[2], tSeg[3]
        local bFirst = true
        for sSpace, sWord in string.gmatch(s, "(%s*)(%S+)") do
            local bGlue = bFirst and sSpace == "" and not bPrevSpace and #tWords > 0
            tWords[#tWords + 1] = { s = sWord, f = sFont, c = c, bGlue = bGlue }
            bFirst = false
        end
        bPrevSpace = string.find(s, "%s$") ~= nil
    end

    local tOut, x, y = {}, 0, 0
    local i = 1
    while i <= #tWords do
        -- groupe insécable : le mot + ceux qui lui sont collés
        local j = i
        while tWords[j + 1] and tWords[j + 1].bGlue do j = j + 1 end
        local iGroupW = 0
        for k = i, j do
            surface.SetFont(tWords[k].f)
            tWords[k].w = surface.GetTextSize(tWords[k].s)
            iGroupW = iGroupW + tWords[k].w
        end
        surface.SetFont(tWords[i].f)
        local iSpace = (x > 0) and surface.GetTextSize(" ") or 0
        if x > 0 and x + iSpace + iGroupW > iMaxW then
            x, y, iSpace = 0, y + iLineH, 0
        end
        x = x + iSpace
        for k = i, j do
            tOut[#tOut + 1] = { x = x, y = y, s = tWords[k].s, f = tWords[k].f, c = tWords[k].c }
            x = x + tWords[k].w
        end
        i = j + 1
    end
    return tOut, (#tWords > 0) and (y + iLineH) or 0
end

local function DrawRich(tOut, x, y, iLineH)
    for _, e in ipairs(tOut) do
        draw.SimpleText(e.s, e.f, x + e.x, y + e.y + iLineH / 2, e.c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- ---------------------------------------------------------------------------
-- Actions (mêmes messages que le pont JS "gmod.*" de cl_menu.lua)
-- ---------------------------------------------------------------------------
local function ReqData()
    net.Start("Marketplace:Action")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

local function ActCreate(sProductId, nPrice)
    net.Start("Marketplace:Action")
        net.WriteUInt(2, 8)
        net.WriteString(tostring(sProductId))
        net.WriteDouble(math.max(0, math.floor(tonumber(nPrice) or 0)))
    net.SendToServer()
end

local function ActBuy(sOid)
    net.Start("Marketplace:Action") net.WriteUInt(3, 8) net.WriteString(tostring(sOid)) net.SendToServer()
end

local function ActCancel(sOid)
    net.Start("Marketplace:Action") net.WriteUInt(4, 8) net.WriteString(tostring(sOid)) net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Petits éléments
-- ---------------------------------------------------------------------------

-- Onglet de la barre latérale (pastille neutre, affichée même à 0 comme le HTML)
local function SideTab(ctx, vParent, sKey, sLabel, sIcon, sPillKey)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    sLabel = SUI.Upper(sLabel)

    function v:Paint(w, h)
        local f = Hover(self)
        local r = SUI.R(0.7)
        local bOn = ctx.sTab == sKey
        if bOn then
            SUI.Accent(r, 0, 0, w, h)
        elseif f > 0 then
            draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f))
        end

        local cTxt = bOn and C.White or SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp)
        local iI = SUI.R(1.05)
        local x = SUI.R(0.9)
        SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + iI + SUI.R(0.8)

        local iRight = w - SUI.R(0.9)
        if sPillKey then
            local sCnt = ctx[sPillKey] or "0"
            local sF = F("tiny")
            local cw, ch = SUI.TextSize(sCnt, sF)
            local bw, bh = cw + SUI.R(1), ch + SUI.R(0.24)
            draw.RoundedBox(math.floor(bh / 2), iRight - bw, (h - bh) / 2, bw, bh, bOn and cPillOn or cPill)
            draw.SimpleText(sCnt, sF, iRight - bw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            iRight = iRight - bw - SUI.R(0.6)
        end
        draw.SimpleText(SUI.Ellipsis(sLabel, F("btn"), iRight - x), F("btn"), x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end

    function v:DoClick()
        if ctx.sTab == sKey and not ctx.sProduct then return end
        SUI.Sound("click")
        ctx.SetTab(sKey)
    end
    return v
end

-- Carte de solde (Mon argent / Mes SunCoins)
local function WalletCard(ctx, vParent, sLabel, sKey, cVal)
    local v = vParent:Add("DPanel")
    v:SetMouseInputEnabled(false)
    sLabel = SUI.Upper(sLabel)
    v:SetTall(SUI.R(0.85) * 2 + draw.GetFontHeight(F("tiny")) + SUI.R(0.2) + draw.GetFontHeight(F("stat")))
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, cSideCard, cSideLine)
        local x, y = SUI.R(0.9), SUI.R(0.85)
        draw.SimpleText(sLabel, F("tiny"), x, y, C.Muted2)
        y = y + draw.GetFontHeight(F("tiny")) + SUI.R(0.2)
        draw.SimpleText(SUI.Ellipsis(ctx[sKey] or "", F("stat"), w - x * 2), F("stat"), x, y, cVal)
    end
    return v
end

-- Pastille de filtre de catégorie (.chip : icône, nom, compteur)
local function Chip(ctx, vParent, sId, sName, sIcon, iCount)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp, v.cTmp2 = Color(0, 0, 0), Color(0, 0, 0)

    local sLabel = SUI.Upper(sName or "")
    local sCount = (tonumber(iCount) or 0) > 0 and tostring(iCount) or nil
    sIcon = ProdIcon(sIcon)

    local sF, sFC = F("smallb"), F("tiny")
    local iI, iGap = SUI.R(0.95), SUI.R(0.45)
    local tw = SUI.TextSize(sLabel, sF)
    local cw, ch = 0, 0
    if sCount then
        cw, ch = SUI.TextSize(sCount, sFC)
        cw = cw + SUI.R(0.84)
    end
    v:SetSize(SUI.R(0.9) * 2 + iI + iGap + tw + (sCount and (iGap + cw) or 0), SUI.R(2))

    function v:Paint(w, h)
        local f = Hover(self)
        local bOn = ctx.sCat == sId
        local r = SUI.R(0.6)
        local cTxt
        if bOn then
            SUI.Accent(r, 0, 0, w, h)
            cTxt = C.White
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmp))
            cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp2)
        end
        local x = SUI.R(0.9)
        SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + iI + iGap
        x = x + draw.SimpleText(sLabel, sF, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + iGap
        if sCount then
            local bh = ch + SUI.R(0.16)
            draw.RoundedBox(math.floor(bh / 2), x, (h - bh) / 2, cw, bh, bOn and cPillOn or cChipCb)
            draw.SimpleText(sCount, sFC, x + cw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return true
    end

    function v:DoClick()
        if ctx.sCat == sId then return end
        SUI.Sound("click")
        ctx.SetCat(sId)
    end
    return v
end

-- Barre des filtres : "Tous" + catégories (celles qui ont des demandes devant).
-- Hors du défilement : reste en haut comme le position:sticky du HTML.
local function CatBar(ctx, vParent)
    local vBar = vParent:Add("DIconLayout")
    vBar:Dock(TOP)
    vBar:SetSpaceX(SUI.R(0.5))
    vBar:SetSpaceY(SUI.R(0.5))
    vBar:SetStretchHeight(true)
    vBar:DockMargin(0, 0, 0, SUI.R(0.9) + SUI.R(0.5))

    local tCats = {}
    for i, c in ipairs(ctx.tData.categories) do tCats[#tCats + 1] = { c = c, i = i } end
    table.sort(tCats, function(a, b)
        local na, nb = ctx.tCatCount[a.c.id] or 0, ctx.tCatCount[b.c.id] or 0
        if na ~= nb then return na > nb end
        return a.i < b.i
    end)

    Chip(ctx, vBar, "all", "Tous", "all", #ctx.tData.offers)
    for _, t in ipairs(tCats) do
        Chip(ctx, vBar, t.c.id, t.c.name, t.c.icon, ctx.tCatCount[t.c.id] or 0)
    end
    return vBar
end

-- Titre de section (.secTitle)
local function SecTitle(vParent, sText)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(draw.GetFontHeight(F("tiny")))
    v:DockMargin(SUI.R(0.2), SUI.R(0.2), SUI.R(0.2), SUI.R(0.7))
    v:SetMouseInputEnabled(false)
    sText = SUI.Upper(sText)
    function v:Paint(w, h)
        draw.SimpleText(sText, F("tiny"), 0, 0, C.Muted2)
    end
    return v
end

-- État vide (.emptyBox : icône pâle + texte, "\n" = retour à la ligne)
local function EmptyBox(vParent, sIcon, sText)
    local tLines = string.Explode("\n", sText)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    local iI = SUI.R(2.4)
    local iLineH = draw.GetFontHeight(F("body"))
    v:SetTall(SUI.R(3) * 2 + iI + SUI.R(0.7) + #tLines * iLineH)
    function v:Paint(w, h)
        local y = SUI.R(3)
        SUI.DrawIcon(sIcon, (w - iI) / 2, y, iI, SUI.Alpha(C.Muted2, 102))
        y = y + iI + SUI.R(0.7)
        for i, s in ipairs(tLines) do
            draw.SimpleText(s, F("body"), w / 2, y + (i - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Badge (Votre demande / Indisponible / Staff)
local function Badge(vParent, sText, cBg, cTxt)
    local v = vParent:Add("DPanel")
    sText = SUI.Upper(sText)
    local tw, th = SUI.TextSize(sText, F("smallb"))
    v:SetSize(tw + SUI.R(0.75) * 2, th + SUI.R(0.4) * 2)
    function v:Paint(w, h)
        draw.RoundedBox(SUI.R(0.5), 0, 0, w, h, cBg)
        draw.SimpleText(sText, F("smallb"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return v
end

-- Bouton de ligne à liseré (.btnBuy / .btnCancel)
local function ActButton(vParent, sText, cLine, cBgH, cTxt)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    sText = SUI.Upper(sText)
    local tw, th = SUI.TextSize(sText, F("btn"))
    v:SetSize(tw + SUI.R(1.2) * 2, th + SUI.R(0.6) * 2)
    function v:Paint(w, h)
        local f = Hover(self)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, SUI.LerpColor(f, C.CardO, cBgH, self.cTmp), cLine)
        draw.SimpleText(sText, F("btn"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    return v
end

-- Ligne d'offre générique (.offer) : pastille ronde, titre/sous-titre, prix,
-- action à droite (badge ou bouton, ajoutée par l'appelant puis Finish())
--   t = { bMine, bGone, sIni | sAvIcon, sTitle, sSub, sPrice, sPriceSub }
local function OfferLine(vParent, t)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(4.05))
    v:DockMargin(0, 0, 0, SUI.R(0.55))
    v:DockPadding(SUI.R(1.1), 0, SUI.R(1.1), 0)
    if t.bGone then v:SetAlpha(153) end

    local sPriceSub = SUI.Upper(t.sPriceSub or "")
    local iPriceW = math.max(SUI.TextSize(t.sPrice, F("h2")), SUI.TextSize(sPriceSub, F("tiny")))

    function v:Finish(vAct)
        self.vAct = vAct
        local iM = math.floor((self:GetTall() - vAct:GetTall()) / 2)
        vAct:Dock(RIGHT)
        vAct:DockMargin(0, iM, 0, iM)
    end

    function v:Paint(w, h)
        local r = SUI.R(0.9)
        if t.bMine then
            SUI.BoxStroke(r, 0, 0, w, h, cMineBg, cMineLine)
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        end

        -- pastille ronde (dégradé du HTML -> accent uni, pas de stencil par ligne)
        local x = SUI.R(1.1)
        local iAv = SUI.R(2.3)
        draw.RoundedBox(math.floor(iAv / 2), x, math.floor((h - iAv) / 2), iAv, iAv, C.Acc2)
        if t.sAvIcon then
            local iI = SUI.R(1.1)
            SUI.DrawIcon(t.sAvIcon, x + (iAv - iI) / 2, (h - iI) / 2, iI, C.White)
        else
            draw.SimpleText(t.sIni or "?", F("bodyb"), x + iAv / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        x = x + iAv + SUI.R(1)

        -- prix aligné à droite, juste avant l'action
        local iRight = (IsValid(self.vAct) and self.vAct:GetX() or (w - SUI.R(1.1))) - SUI.R(1)
        draw.SimpleText(t.sPrice, F("h2"), iRight, h / 2 + SUI.R(0.05), C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sPriceSub, F("tiny"), iRight, h / 2 + SUI.R(0.1), C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        iRight = iRight - iPriceW - SUI.R(1)

        local iMax = math.max(0, iRight - x)
        draw.SimpleText(SUI.Ellipsis(t.sTitle, F("bodyb"), iMax), F("bodyb"), x, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(t.sSub, F("small"), iMax), F("small"), x, h / 2 + SUI.R(0.1), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return v
end

-- Offre (onglet Marketplace / vue produit) : bouton Acheter ou badge
local function OfferRow(ctx, vParent, o, p)
    local v = OfferLine(vParent, {
        bMine = o.mine == true,
        bGone = o.gone == true,
        sIni = Initial(o.owner),
        sTitle = tostring(o.owner or ""),
        sSub = "Demande : " .. tostring(o.productName or (p and p.name) or o.product or ""),
        sPrice = Money(o.price),
        sPriceSub = "à gagner",
    })

    local vAct
    if o.mine then
        vAct = Badge(v, "Votre demande", cBadgeMine, C.Acc2)
    elseif o.gone then
        vAct = Badge(v, "Indisponible", cBadgeMine, C.Acc2)
    elseif ctx.tData.you.canBuy == false then
        vAct = Badge(v, "Staff · achat bloqué", cBadgeStaff, C.Muted)
        vAct:SetTooltip("Le staff ne peut pas acheter avec des Suncoins.")
    else
        vAct = ActButton(v, "Acheter · " .. Fmt(o.coinPrice) .. " sunCoins", cBuyLine, cBuyBgH, C.Green)
        local sOid = o.oid
        function vAct:DoClick()
            SUI.Sound("click")
            ctx.OpenConfirm(sOid)
        end
    end
    v:Finish(vAct)
    return v
end

-- Ma demande (onglet Mes demandes) : bouton Annuler
local function MineRow(ctx, vParent, o, p)
    local v = OfferLine(vParent, {
        sAvIcon = ProdIcon(p and p.icon),
        sTitle = tostring(o.productName or (p and p.name) or o.product or ""),
        sSub = "Prix preneur : " .. Fmt(o.coinPrice) .. " sunCoins",
        sPrice = Money(o.price),
        sPriceSub = "séquestre",
    })
    local vAct = ActButton(v, "Annuler", cCancelLine, cCancelBgH, C.Red)
    local sOid = o.oid
    function vAct:DoClick()
        SUI.Sound("click")
        ActCancel(sOid)
    end
    v:Finish(vAct)
    return v
end

-- Carte produit du catalogue (.prod)
local function ProdCard(ctx, vParent, p)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmpLine = Color(0, 0, 0)

    local sIcon = ProdIcon(p.icon)
    local sName = tostring(p.name or "")
    local sDesc = tostring(p.desc or "")
    local sCost = Fmt(p.coinCost) .. " sunCoins"
    local iCount = ctx.tCount[p.id] or 0
    local sCount = tostring(iCount)
    local sCountTxt = " demande" .. (iCount > 1 and "s" or "") .. " en cours"
    local iPad = SUI.R(1.1)
    local iLift = SUI.R(0.25)

    -- Hauteur voulue pour une largeur donnée (nom et description : 2 lignes max).
    -- Appelée par la grille dans son PerformLayout, jamais dans Paint.
    function v:NeededHeight(w)
        local iInner = w - iPad * 2
        self.tName = SUI.Wrap(sName, F("h2"), iInner, 2)
        self.tDesc = (sDesc ~= "") and SUI.Wrap(sDesc, F("small"), iInner, 2) or {}
        return iLift + iPad + SUI.R(3) + SUI.R(0.8)
            + #self.tName * draw.GetFontHeight(F("h2")) + SUI.R(0.2)
            + #self.tDesc * draw.GetFontHeight(F("small"))
            + SUI.R(0.7) + draw.GetFontHeight(F("btn")) + SUI.R(0.5) + SUI.R(1.1) + iPad
    end

    function v:Paint(w, h)
        local f = Hover(self)
        local y0 = math.Round(iLift * (1 - f))   -- la carte monte au survol
        local hh = h - iLift
        local r = SUI.R(1)
        SUI.BoxStroke(r, 0, y0, w, hh, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Acc2, self.cTmpLine), f > 0.5 and 2 or 1)

        local x, y = iPad, y0 + iPad
        local iBox = SUI.R(3)
        SUI.BoxStroke(SUI.R(0.8), x, y, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.5)
        SUI.DrawIcon(sIcon, x + (iBox - iI) / 2, y + (iBox - iI) / 2, iI, C.Acc2)
        y = y + iBox + SUI.R(0.8)

        local iNameH = draw.GetFontHeight(F("h2"))
        for _, s in ipairs(self.tName or tEmpty) do
            draw.SimpleText(s, F("h2"), x, y, C.Txt)
            y = y + iNameH
        end
        y = y + SUI.R(0.2)
        local iDescH = draw.GetFontHeight(F("small"))
        for _, s in ipairs(self.tDesc or tEmpty) do
            draw.SimpleText(s, F("small"), x, y, C.Muted)
            y = y + iDescH
        end

        -- bas de carte (le flex:1 de la description pousse prix + compteur en bas)
        local iTicket = SUI.R(1.1)
        local yCnt = y0 + hh - iPad - iTicket
        SUI.DrawIcon("ticket", x, yCnt, iTicket, C.Muted2)
        local tx = x + iTicket + SUI.R(0.45)
        tx = tx + draw.SimpleText(sCount, F("smallb"), tx, yCnt + iTicket / 2, C.Acc2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sCountTxt, F("smallb"), tx, yCnt + iTicket / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sCost, F("btn"), x, yCnt - SUI.R(0.5), C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        return true
    end

    function v:DoClick()
        SUI.Sound("click")
        ctx.OpenProduct(p.id)
    end
    return v
end

-- Grille de 3 colonnes : chaque rangée prend la hauteur de sa plus grande carte
local function ProdGrid(ctx, vParent, tList)
    local vGrid = SUI.Container(vParent)
    vGrid:Dock(TOP)
    vGrid:DockMargin(0, 0, 0, SUI.R(1.1))
    for _, p in ipairs(tList) do ProdCard(ctx, vGrid, p) end

    function vGrid:PerformLayout(w, h)
        local iCols, iGap = 3, SUI.R(1)
        local iW = math.floor((w - iGap * (iCols - 1)) / iCols)
        local tKids = self:GetChildren()
        local y = 0
        for iRow = 0, math.ceil(#tKids / iCols) - 1 do
            local iH = 0
            for iCol = 1, iCols do
                local vCard = tKids[iRow * iCols + iCol]
                if vCard and vCard.NeededHeight then iH = math.max(iH, vCard:NeededHeight(iW)) end
            end
            for iCol = 1, iCols do
                local vCard = tKids[iRow * iCols + iCol]
                if vCard then
                    vCard:SetPos((iCol - 1) * (iW + iGap), y)
                    vCard:SetSize(iW, iH)
                end
            end
            y = y + iH + iGap
        end
        local iWant = math.max(0, y - iGap)
        if h ~= iWant then self:SetTall(iWant) end
    end
    return vGrid
end

-- En-tête de la vue produit (.bar) : icône, nom, prix, "Faire une demande"
local function ProductBar(ctx, vParent, p)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(2.4))
    v:DockMargin(0, 0, 0, SUI.R(1))

    local sIcon = ProdIcon(p.icon)
    local sName = tostring(p.name or "")
    local sSub = "Prix : " .. Fmt(p.coinCost) .. " sunCoins pour le preneur"

    local vNew = v:Add("SUI.Button")
    vNew:SetStyle("accent")
    vNew:SetIcon("star")
    vNew:SetLabel(SUI.Upper("Faire une demande"))
    vNew:SetFontSize(0.78)
    vNew:Dock(RIGHT)
    vNew:SetWide(vNew:GetContentWide() + SUI.R(0.4))
    local sId = p.id
    function vNew:DoClick() ctx.OpenOffer(sId) end

    function v:Paint(w, h)
        local iBox = SUI.R(2.4)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.1)
        SUI.DrawIcon(sIcon, (iBox - iI) / 2, (h - iI) / 2, iI, C.Acc2)
        local x = iBox + SUI.R(0.7)
        local iMax = vNew:GetX() - SUI.R(1) - x
        draw.SimpleText(SUI.Ellipsis(sName, F("h2"), iMax), F("h2"), x, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sSub, F("small"), iMax), F("small"), x, h / 2 + SUI.R(0.05), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return v
end

-- Deux boutons côte à côte (.row2) : Annuler (ghost) + action (accent)
local function ButtonRow(vParent, sCancel, sOk, fnCancel, fnOk)
    local vRow = SUI.Container(vParent)
    vRow:Dock(TOP)
    vRow:SetTall(SUI.R(2.6))
    local vCancel = vRow:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetLabel(SUI.Upper(sCancel))
    vCancel:SetFontSize(0.78)
    local vOk = vRow:Add("SUI.Button")
    vOk:SetStyle("accent")
    vOk:SetLabel(SUI.Upper(sOk))
    vOk:SetFontSize(0.78)
    function vRow:PerformLayout(w, h)
        local iGap = SUI.R(0.8)
        local iW = math.floor((w - iGap) / 2)
        vCancel:SetPos(0, 0) vCancel:SetSize(iW, h)
        vOk:SetPos(iW + iGap, 0) vOk:SetSize(w - iW - iGap, h)
    end
    function vCancel:DoClick() fnCancel() end
    function vOk:DoClick() fnOk() end
    return vRow, vOk
end

-- Boîte (.cfRow / #recap) : libellé à gauche, valeur à droite
local function ValueBox(vParent, sIcon, sLabel, sLabelFont, cLabel, sValueFont, cValue, iTall)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iTall)
    v:SetMouseInputEnabled(false)
    v.sValue = ""
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, cModalCard, cModalLine)
        local x = SUI.R(1)
        if sIcon then
            local iI = SUI.R(1)
            SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cLabel)
            x = x + iI + SUI.R(0.55)
        end
        draw.SimpleText(sLabel, sLabelFont, x, h / 2, cLabel, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self.sValue, sValueFont, w - SUI.R(1), h / 2, cValue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return v
end

-- En-tête centré des popups (icône optionnelle + titre, sous-titre sur n lignes)
local function ModalHead(vParent, sIcon, cIcon, sTitle, sSub, iInner, iGapAfter)
    local tTitle = SUI.Wrap(sTitle, F("title"), iInner - (sIcon and SUI.R(2) or 0), 2)
    local tSub = (sSub and sSub ~= "") and SUI.Wrap(sSub, F("body"), iInner, 3) or {}
    local iTitleLH, iBodyLH = draw.GetFontHeight(F("title")), draw.GetFontHeight(F("body"))

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(#tTitle * iTitleLH + (#tSub > 0 and (SUI.R(0.25) + #tSub * iBodyLH) or 0) + iGapAfter)
    function v:Paint(w, h)
        local y = 0
        for i, s in ipairs(tTitle) do
            if sIcon and i == 1 then
                -- icône collée au titre, l'ensemble centré
                local iI = SUI.R(1.35)
                local tw = SUI.TextSize(s, F("title"))
                local x = (w - (iI + SUI.R(0.55) + tw)) / 2
                SUI.DrawIcon(sIcon, x, y + (iTitleLH - iI) / 2, iI, cIcon)
                draw.SimpleText(s, F("title"), x + iI + SUI.R(0.55), y, C.Txt)
            else
                draw.SimpleText(s, F("title"), w / 2, y, C.Txt, TEXT_ALIGN_CENTER)
            end
            y = y + iTitleLH
        end
        if #tSub > 0 then
            y = y + SUI.R(0.25)
            for _, s in ipairs(tSub) do
                draw.SimpleText(s, F("body"), w / 2, y, C.Muted, TEXT_ALIGN_CENTER)
                y = y + iBodyLH
            end
        end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Pages (reconstruites à chaque changement ; renvoient leur défilement)
-- ---------------------------------------------------------------------------
local Pages = {}

local function NewScroll(vPage)
    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    return vScroll
end

local function ByCoinCost(a, b)
    return (tonumber(a.coinCost) or 0) < (tonumber(b.coinCost) or 0)
end

local function ByPriceDesc(a, b)
    return (tonumber(a.price) or 0) > (tonumber(b.price) or 0)
end

-- Boutique : catalogue groupé par catégorie, du moins cher au plus cher
function Pages.catalog(ctx, vPage)
    local d = ctx.tData
    CatBar(ctx, vPage)
    local vScroll = NewScroll(vPage)

    if #d.products == 0 then
        EmptyBox(vScroll, "box", "Aucun produit configuré")
        return vScroll
    end

    -- Catégorie précise : liste triée du moins cher au plus cher
    if ctx.sCat ~= "all" then
        local tList = {}
        for _, p in ipairs(d.products) do
            if p.category == ctx.sCat then tList[#tList + 1] = p end
        end
        table.sort(tList, ByCoinCost)
        if #tList == 0 then
            EmptyBox(vScroll, "box", "Aucun produit dans cette catégorie")
        else
            ProdGrid(ctx, vScroll, tList)
        end
        return vScroll
    end

    -- Tous : groupé par catégorie (lots), chaque lot du moins cher au plus cher
    local tUsed = {}
    for _, c in ipairs(d.categories) do
        local tList = {}
        for _, p in ipairs(d.products) do
            if p.category == c.id then tList[#tList + 1] = p end
        end
        if #tList > 0 then
            table.sort(tList, ByCoinCost)
            tUsed[c.id] = true
            SecTitle(vScroll, tostring(c.name or ""))
            ProdGrid(ctx, vScroll, tList)
        end
    end
    local tOrphans = {}
    for _, p in ipairs(d.products) do
        if not tUsed[p.category] then tOrphans[#tOrphans + 1] = p end
    end
    if #tOrphans > 0 then
        table.sort(tOrphans, ByCoinCost)
        SecTitle(vScroll, "Autres")
        ProdGrid(ctx, vScroll, tOrphans)
    end
    return vScroll
end

-- Marketplace : toutes les offres, de la plus chère à la moins chère
function Pages.market(ctx, vPage)
    local d = ctx.tData
    CatBar(ctx, vPage)
    local vScroll = NewScroll(vPage)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if ctx.sCat == "all" or o.category == ctx.sCat then tList[#tList + 1] = o end
    end
    table.sort(tList, ByPriceDesc)

    if #tList == 0 then
        EmptyBox(vScroll, "ticket", "Aucune offre" .. (ctx.sCat ~= "all" and " dans cette catégorie" or "") .. " pour le moment.")
        return vScroll
    end
    SecTitle(vScroll, #tList .. " offre" .. (#tList > 1 and "s" or "") .. " (de la plus chère à la moins chère)")
    for _, o in ipairs(tList) do OfferRow(ctx, vScroll, o, ctx.tById[o.product]) end
    return vScroll
end

-- Vue produit : "Faire une demande" + demandes du plus offrant au moins offrant
function Pages.product(ctx, vPage, p)
    local d = ctx.tData
    local vScroll = NewScroll(vPage)
    ProductBar(ctx, vScroll, p)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if o.product == p.id then tList[#tList + 1] = o end
    end
    table.sort(tList, ByPriceDesc)

    if #tList == 0 then
        EmptyBox(vScroll, "ticket", "Aucune demande pour ce produit.\nSois le premier à en publier une !")
        return vScroll
    end
    SecTitle(vScroll, #tList .. " demande" .. (#tList > 1 and "s" or "") .. " (du plus offrant au moins offrant)")
    for _, o in ipairs(tList) do OfferRow(ctx, vScroll, o, p) end
    return vScroll
end

-- Mes demandes : bouton Annuler
function Pages.mine(ctx, vPage)
    local d = ctx.tData
    local vScroll = NewScroll(vPage)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if o.mine then tList[#tList + 1] = o end
    end
    if #tList == 0 then
        EmptyBox(vScroll, "box", "Vous n'avez aucune demande en cours.")
        return vScroll
    end
    table.sort(tList, ByPriceDesc)
    for _, o in ipairs(tList) do MineRow(ctx, vScroll, o, ctx.tById[o.product]) end
    return vScroll
end

local tTitles = {
    catalog = { "Boutique", "Choisis un produit" },
    market  = { "Marketplace", "Toutes les offres" },
    mine    = { "Mes demandes", "" },
}

-- ---------------------------------------------------------------------------
-- Popups (nouvelle demande, confirmation d'achat, aide)
-- ---------------------------------------------------------------------------
local function OpenOfferModal(ctx, p)
    local iW, iPad = SUI.R(34), SUI.R(1.7)
    local iInner = iW - iPad * 2
    local sSub = string.Trim(tostring(p.desc or "") .. " (le preneur dépensera " .. Fmt(p.coinCost) .. " sunCoins)")

    -- Hauteur exacte (le titre et le sous-titre peuvent passer sur 2 lignes)
    local tFixed = { -- hauteurs fixes des blocs
        label = draw.GetFontHeight(F("tiny")) + SUI.R(0.45),
        input = SUI.R(2.7),
        hint  = SUI.R(0.35) + draw.GetFontHeight(F("small")) + SUI.R(1),
        recap = SUI.R(2.7) + SUI.R(1.1),
        err   = SUI.R(1.1) + SUI.R(0.6),
        btns  = SUI.R(2.6),
    }
    local tTitle = SUI.Wrap("Demande : " .. tostring(p.name or ""), F("title"), iInner, 2)
    local tSub = SUI.Wrap(sSub, F("body"), iInner, 3)
    local iHeadH = #tTitle * draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.3)
    local iH = iPad * 2 + iHeadH
    for _, iBloc in pairs(tFixed) do iH = iH + iBloc end

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, nil, nil, "Demande : " .. tostring(p.name or ""), sSub, iInner, SUI.R(1.3))

    local vLabel = vCard:Add("DPanel")
    vLabel:Dock(TOP)
    vLabel:SetTall(tFixed.label)
    vLabel:SetMouseInputEnabled(false)
    local sLabel = SUI.Upper("Montant proposé (argent DarkRP)")
    function vLabel:Paint(w, h)
        draw.SimpleText(sLabel, F("tiny"), 0, 0, C.Muted2)
    end

    local vEntry = vCard:Add("SUI.Entry")
    vEntry:Dock(TOP)
    vEntry:SetTall(tFixed.input)
    vEntry:SetFontSize(0.84)
    vEntry:SetPlaceholder("0")
    vEntry:SetMaxLength(15)
    vEntry:SetFilter(function(sChar) return string.find(sChar, "^%d$") ~= nil end)
    function vEntry:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, cInputBg, self.vEntry:HasFocus() and C.Acc2 or cModalLine)
    end

    local vHint = vCard:Add("DPanel")
    vHint:Dock(TOP)
    vHint:SetTall(tFixed.hint)
    vHint:SetMouseInputEnabled(false)
    local sHint = "Ton solde : " .. Money(tonumber(ctx.tData.you.money) or 0)
    function vHint:Paint(w, h)
        draw.SimpleText(sHint, F("small"), 0, SUI.R(0.35), C.Muted2)
    end

    local vRecap = ValueBox(vCard, nil, "Sera débité immédiatement", F("bodyb"), C.Txt, F("bodyb"), C.Green, SUI.R(2.7))
    vRecap:DockMargin(0, 0, 0, SUI.R(1.1))
    vRecap.sValue = Money(0)

    local vErr = vCard:Add("DPanel")
    vErr:Dock(TOP)
    vErr:SetTall(SUI.R(1.1))
    vErr:DockMargin(0, 0, 0, SUI.R(0.6))
    vErr:SetMouseInputEnabled(false)
    vErr.sText = ""
    function vErr:Paint(w, h)
        if self.sText ~= "" then
            draw.SimpleText(self.sText, F("btn"), w / 2, h / 2, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- recalc() du JS
    function vEntry:OnChange(sValue)
        vRecap.sValue = Money(Digits(sValue))
    end

    -- submitOffer() du JS : mêmes vérifications
    local function Submit()
        local iPrice = Digits(vEntry:GetValue())
        if iPrice <= 0 then vErr.sText = "Entre un montant valide." return end
        if iPrice > (tonumber(ctx.tData.you.money) or 0) then vErr.sText = "Tu n'as pas assez d'argent." return end
        ActCreate(p.id, iPrice)
        vOv:Close()
    end
    function vEntry:OnEnter() Submit() end

    ButtonRow(vCard, "Annuler", "Déposer la demande", function() vOv:Close() end, Submit)

    timer.Simple(0.06, function()
        if IsValid(vEntry) then vEntry:RequestFocus() end
    end)
end

local function OpenConfirmModal(ctx, o)
    local p = ctx.tById[o.product]
    local sName = tostring((p and p.name) or o.productName or o.product or "")
    local iW, iPad = SUI.R(32), SUI.R(1.7)
    local iInner = iW - iPad * 2
    local iRowH = SUI.R(3.05)

    local tSub = SUI.Wrap(sName, F("body"), iInner, 3)
    local iH = iPad * 2 + draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.3)
        + iRowH * 2 + SUI.R(0.6) + SUI.R(0.9)
        + draw.GetFontHeight(F("smallb")) + SUI.R(1.1) + SUI.R(2.6)

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, "alert", C.Acc2, "Confirmer l'achat", sName, iInner, SUI.R(1.3))

    local vSpend = ValueBox(vCard, "coin", "Vous dépensez", F("bodyb"), C.Muted, F("h2"), C.Gold, iRowH)
    vSpend:DockMargin(0, 0, 0, SUI.R(0.6))
    vSpend.sValue = "- " .. Fmt(o.coinPrice) .. " sunCoins"

    local vGain = ValueBox(vCard, "wallet", "Vous recevez", F("bodyb"), C.Muted, F("h2"), C.Green, iRowH)
    vGain:DockMargin(0, 0, 0, SUI.R(0.9))
    vGain.sValue = "+ " .. Money(o.price)

    local vWarn = vCard:Add("DPanel")
    vWarn:Dock(TOP)
    vWarn:SetTall(draw.GetFontHeight(F("smallb")))
    vWarn:DockMargin(0, 0, 0, SUI.R(1.1))
    vWarn:SetMouseInputEnabled(false)
    function vWarn:Paint(w, h)
        draw.SimpleText("Transaction immédiate et définitive.", F("smallb"), w / 2, 0, C.Muted2, TEXT_ALIGN_CENTER)
    end

    local sOid = o.oid
    ButtonRow(vCard, "Annuler", "Confirmer l'achat", function() vOv:Close() end, function()
        ActBuy(sOid)
        vOv:Close()
    end)
end

-- Étapes du "Comment ça marche ?" (mêmes textes que le HTML)
local function HelpSteps()
    local sB, sG = F("body"), F("bodyb")   -- normal / gras
    local cM, cT, cG, cO = C.Muted, C.Txt, C.Green, C.Gold
    return {
        {
            "Tu veux un produit boutique ?",
            {
                { "Choisis le produit de ton choix et ", sB, cM }, { "pose une offre", sG, cT },
                { " en indiquant le montant en ", sB, cM }, { "argent DarkRP", sG, cG },
                { " que tu es prêt à payer. Ton argent est mis de côté immédiatement.", sB, cM },
            },
        },
        {
            "Un acheteur boutique l'honore",
            {
                { "Un joueur qui possède des ", sB, cM }, { "Suncoins", sG, cO },
                { " voit ton offre, te livre le produit boutique, et récupère en échange l'", sB, cM },
                { "argent", sG, cG }, { " que tu avais proposé.", sB, cM },
            },
        },
        {
            "Toi, tu as des Suncoins ?",
            {
                { "Va dans l'onglet ", sB, cM }, { "Marketplace", sG, cT }, { ", clique sur ", sB, cM },
                { "Acheter", sG, cG }, { " : tes ", sB, cM }, { "Suncoins", sG, cO },
                { " livrent le produit au demandeur et tu encaisses son ", sB, cM },
                { "argent", sG, cG }, { " instantanément.", sB, cM },
            },
        },
    }
end

local function OpenHelpModal(ctx)
    local iW, iPad = SUI.R(39), SUI.R(1.8)
    local iInner = iW - iPad * 2
    local iStepPad = SUI.R(1)
    local iNum = SUI.R(2.3)
    local iTextW = iInner - iStepPad * 2 - iNum - SUI.R(0.9)
    local iLineH = math.Round(SUI.R(0.85) * 1.5)
    local iStepTitleH = draw.GetFontHeight(F("bodyb"))

    -- Mise en page des étapes (une fois)
    local tSteps = HelpSteps()
    local iStepsH = 0
    for _, t in ipairs(tSteps) do
        t.tRich, t.iRichH = RichLayout(t[2], iTextW, iLineH)
        t.iH = SUI.R(0.9) * 2 + iStepTitleH + SUI.R(0.2) + t.iRichH
        iStepsH = iStepsH + t.iH + SUI.R(0.7)
    end

    local sSub = "Échange ton argent DarkRP contre des produits de la boutique."
    local tSub = SUI.Wrap(sSub, F("body"), iInner, 3)
    local iHeadH = draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.4)
    local iFootH = SUI.R(1.3) + SUI.R(2.6)
    local iH = iPad * 2 + iHeadH + iStepsH + iFootH

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, "help", C.Acc1, "Comment ça marche ?", sSub, iInner, SUI.R(1.4))

    -- Bas : "Ne plus afficher" + "J'ai compris"
    local bAgain = false
    local vFoot = SUI.Container(vCard)
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(SUI.R(2.6))
    vFoot:DockMargin(0, SUI.R(1.3), 0, 0)

    local vClose = vFoot:Add("SUI.Button")
    vClose:SetStyle("accent")
    vClose:SetLabel(SUI.Upper("J'ai compris"))
    vClose:SetFontSize(0.78)
    vClose:Dock(RIGHT)
    vClose:SetWide(vClose:GetContentWide() + SUI.R(1.2))
    function vClose:DoClick()
        -- closeHelp() du JS : DismissHelp si la case est cochée
        if bAgain then file.Write("sunset_marketplace_help.txt", "1") end
        vOv:Close()
    end

    local sAgain = "Ne plus afficher ce message"
    local vAgain = vFoot:Add("DButton")
    vAgain:SetText("")
    vAgain:SetCursor("hand")
    vAgain:Dock(LEFT)
    vAgain:SetWide(SUI.R(1.15) + SUI.R(0.55) + SUI.TextSize(sAgain, F("btn")))
    vAgain.fHover = 0
    vAgain.cTmp = Color(0, 0, 0)
    function vAgain:Paint(w, h)
        local f = Hover(self)
        local iB = SUI.R(1.15)
        local y = math.floor((h - iB) / 2)
        if bAgain then
            draw.RoundedBox(SUI.R(0.32), 0, y, iB, iB, C.Acc2)
            local iI = SUI.R(0.82)
            SUI.DrawIcon("check", (iB - iI) / 2, y + (iB - iI) / 2, iI, C.White)
        else
            SUI.BoxStroke(SUI.R(0.32), 0, y, iB, iB, C.ModalB, C.Stroke2O, math.max(1, SUI.S(1.5)))
        end
        draw.SimpleText(sAgain, F("btn"), iB + SUI.R(0.55), h / 2, SUI.LerpColor(f, C.Muted2, C.Txt, self.cTmp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    function vAgain:DoClick()
        SUI.Sound("click")
        bAgain = not bAgain
    end

    -- Étapes (défilement si la fenêtre est trop petite)
    local vSteps = vCard:Add("SUI.Scroll")
    vSteps:Dock(FILL)
    for i, t in ipairs(tSteps) do
        local v = vSteps:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(t.iH)
        v:DockMargin(0, 0, 0, (i < #tSteps) and SUI.R(0.7) or 0)
        v:SetMouseInputEnabled(false)
        local sNum, sTitle = tostring(i), t[1]
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, cModalCard, cModalLine)
            local x, y = iStepPad, SUI.R(0.9)
            draw.RoundedBox(SUI.R(0.6), x, y, iNum, iNum, cStepNum)
            draw.SimpleText(sNum, F("h2"), x + iNum / 2, y + iNum / 2, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + iNum + SUI.R(0.9)
            draw.SimpleText(sTitle, F("bodyb"), x, y, C.Txt)
            y = y + iStepTitleH + SUI.R(0.2)
            DrawRich(t.tRich, x, y, iLineH)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Menu principal
-- ---------------------------------------------------------------------------

-- Index des données reçues (compteurs, textes formatés une fois)
local function IndexData(ctx)
    local d = ctx.tData
    d.products = istable(d.products) and d.products or {}
    d.categories = istable(d.categories) and d.categories or {}
    d.offers = istable(d.offers) and d.offers or {}
    d.you = istable(d.you) and d.you or {}

    local tById, tCount, tCatCount, iMine = {}, {}, {}, 0
    for _, p in ipairs(d.products) do tById[p.id] = p end
    for _, o in ipairs(d.offers) do
        tCount[o.product] = (tCount[o.product] or 0) + 1
        local sCat = o.category or ""
        tCatCount[sCat] = (tCatCount[sCat] or 0) + 1
        if o.mine then iMine = iMine + 1 end
    end
    ctx.tById, ctx.tCount, ctx.tCatCount = tById, tCount, tCatCount
    ctx.sPillMine = tostring(iMine)
    ctx.sPillMarket = tostring(#d.offers)
    ctx.sMoney = Money(tonumber(d.you.money) or 0)
    ctx.sCoins = Fmt(tonumber(d.you.coins) or 0) .. " SunCoins"
end

function Marketplace:OpenMenuLua()
    SUI = SunsetUI
    C = SUI and SUI.Col
    if not SUI then return end
    if IsValid(self.vMenuLua) then
        if not self.vMenuLua.bClosing then return end
        self.vMenuLua:Remove()
    end

    -- Pas de clic sur le fond pour fermer (le #dim du HTML n'en a pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 74, h = 47, bCloseOnDim = false })
    vMenu.bSUI = true
    self.vMenuLua = vMenu

    local ctx = {
        vMenu = vMenu,
        vWin = vWin,
        tData = {},
        sTab = "catalog",
        sProduct = nil,
        sCat = "all",
        sTitle = "",
        sSub = "",
    }
    vMenu.ctx = ctx
    IndexData(ctx)

    -- ----- Barre latérale -----
    local iR = vWin.iRadius or SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(16.5))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    -- Logo (config) ou repli : tuile dégradée + icône boutique
    local iLogoH = SUI.R(3.8)
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(0.2) + iLogoH + SUI.R(0.45) + draw.GetFontHeight(F("h2")) + SUI.R(0.9))
    local vLogo = vBrand:Add("SUI.Image")
    vLogo:SetURL(tostring(Marketplace.Config.LogoURL or ""), "cover")
    function vBrand:PerformLayout(w, h)
        vLogo:SetSize(math.min(SUI.R(12), w), iLogoH)
        vLogo:SetPos(math.floor((w - vLogo:GetWide()) / 2), SUI.R(0.2))
    end
    function vBrand:Paint(w, h)
        if not vLogo:HasImage() then
            local iT = SUI.R(3.2)
            local y = SUI.R(0.2) + math.floor((iLogoH - iT) / 2)
            SUI.Accent(SUI.R(0.9), math.floor((w - iT) / 2), y, iT, iT)
            local iI = SUI.R(1.7)
            SUI.DrawIcon("cart", (w - iI) / 2, y + (iT - iI) / 2, iI, C.White)
        end
        -- texte en dégradé du HTML -> accent uni
        draw.SimpleText("MARKETPLACE", F("h2"), w / 2, SUI.R(0.2) + iLogoH + SUI.R(0.45), C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetDrawColor(cSideLine)
        surface.DrawRect(0, h - 1, w, 1)
    end

    local iTabH = SUI.R(2.6)
    local vTabs = SUI.Container(vSide)
    vTabs:Dock(TOP)
    vTabs:DockMargin(0, SUI.R(1.1), 0, 0)
    vTabs:SetTall(iTabH * 2 + SUI.R(0.35))
    local vTabCat = SideTab(ctx, vTabs, "catalog", "Boutique", "cart")
    vTabCat:Dock(TOP)
    vTabCat:SetTall(iTabH)
    vTabCat:DockMargin(0, 0, 0, SUI.R(0.35))
    local vTabMarket = SideTab(ctx, vTabs, "market", "Marketplace", "list", "sPillMarket")
    vTabMarket:Dock(TOP)
    vTabMarket:SetTall(iTabH)

    -- Bas : soldes, "Mes demandes", Fermer
    local iGap = SUI.R(0.6)
    local vBottom = SUI.Container(vSide)
    vBottom:Dock(BOTTOM)
    vBottom:DockPadding(0, SUI.R(1), 0, 0)
    function vBottom:Paint(w, h)
        surface.SetDrawColor(cSideLine)
        surface.DrawRect(0, 0, w, 1)
    end

    local vWallet = WalletCard(ctx, vBottom, "Mon argent", "sMoney", C.Green)
    vWallet:Dock(TOP)
    vWallet:DockMargin(0, 0, 0, iGap)
    local vCoins = WalletCard(ctx, vBottom, "Mes SunCoins", "sCoins", C.Gold)
    vCoins:Dock(TOP)
    vCoins:DockMargin(0, 0, 0, iGap)
    local vTabMine = SideTab(ctx, vBottom, "mine", "Mes demandes", "check", "sPillMine")
    vTabMine:Dock(TOP)
    vTabMine:SetTall(iTabH)
    vTabMine:DockMargin(0, 0, 0, iGap)

    local vClose = vBottom:Add("SUI.Button")
    vClose:Dock(TOP)
    vClose:SetTall(SUI.R(2.6))
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel(SUI.Upper("Fermer"))
    vClose:SetFontSize(0.78)
    function vClose:DoClick() Marketplace:CloseMenu() end

    vBottom:SetTall(SUI.R(1) + vWallet:GetTall() + vCoins:GetTall() + iTabH + SUI.R(2.6) + iGap * 3)

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local iTopH = SUI.R(4.6)
    local iPadX = SUI.R(1.5)
    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(iTopH)
    vTop:DockPadding(iPadX, math.floor((iTopH - SUI.R(2.3)) / 2), iPadX, math.ceil((iTopH - SUI.R(2.3)) / 2))

    local vBack = vTop:Add("SUI.Button")
    vBack:SetStyle("icon")
    vBack:SetIcon("chevl")
    vBack:Dock(LEFT)
    vBack:SetWide(SUI.R(2.3))
    vBack:DockMargin(0, 0, SUI.R(1), 0)
    vBack:SetVisible(false)
    function vBack:DoClick() ctx.GoBack() end

    local vHelp = vTop:Add("SUI.Button")
    vHelp:SetStyle("icon")
    vHelp:SetIcon("help")
    vHelp:Dock(RIGHT)
    vHelp:SetWide(SUI.R(2.2))
    vHelp:DockMargin(SUI.R(1), SUI.R(0.05), 0, SUI.R(0.05))
    vHelp:SetTooltip("Comment ça marche ?")
    function vHelp:DoClick() OpenHelpModal(ctx) end

    function vTop:Paint(w, h)
        surface.SetDrawColor(cTopBg)
        surface.DrawRect(0, 0, w - 1, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)

        local x = vBack:IsVisible() and (vBack:GetX() + vBack:GetWide() + SUI.R(1)) or iPadX
        local iRight = vHelp:GetX() - SUI.R(1)
        local sw = 0
        if ctx.sSub ~= "" then
            sw = draw.SimpleText(ctx.sSub, F("smallb"), iRight, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) + SUI.R(1)
        end
        draw.SimpleText(SUI.Ellipsis(ctx.sTitle, F("title"), math.max(0, iRight - sw - x)), F("title"), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(iPadX, SUI.R(1.2), iPadX, SUI.R(1.2))

    -- ----- Rendu (render() du JS) -----
    -- bAnim = changement de vue (fondu, défilement en haut) ; sinon nouvelles
    -- données : on garde l'onglet, le filtre, la position et les popups ouverts
    function ctx.Render(bAnim)
        local fScroll = 0
        if not bAnim and IsValid(ctx.vScroll) then fScroll = ctx.vScroll:GetVBar():GetScroll() end

        local p = ctx.sProduct and ctx.tById[ctx.sProduct]
        if p then
            ctx.sTitle = SUI.Upper(tostring(p.name or "Produit"))
            ctx.sSub = SUI.Upper((ctx.tCount[p.id] or 0) .. " demande(s)")
        else
            ctx.sProduct = nil
            local tT = tTitles[ctx.sTab] or tTitles.catalog
            ctx.sTitle, ctx.sSub = SUI.Upper(tT[1]), SUI.Upper(tT[2])
        end
        vBack:SetVisible(p ~= nil)
        vTop:InvalidateLayout()

        vContent:Clear()
        local vPage = SUI.Container(vContent)
        vPage:Dock(FILL)
        if bAnim then
            vPage:SetAlpha(0)
            vPage:AlphaTo(255, 0.2)
        end

        local fnPage = p and Pages.product or Pages[ctx.sTab] or Pages.catalog
        local vScroll = fnPage(ctx, vPage, p)
        ctx.vScroll = vScroll

        if fScroll > 0 and IsValid(vScroll) then
            vContent:InvalidateLayout(true)
            LayoutNow(vPage)
            LayoutNow(vPage)
            vScroll:GetVBar():SetScroll(fScroll)
            -- filet : si la hauteur n'était pas encore connue, on réessaie après la frame
            timer.Simple(0, function()
                if IsValid(vScroll) and vScroll:GetVBar():GetScroll() < fScroll then
                    vScroll:GetVBar():SetScroll(fScroll)
                end
            end)
        end
    end

    function ctx.SetTab(sKey)
        ctx.sTab, ctx.sProduct = sKey, nil
        ctx.Render(true)
    end
    function ctx.SetCat(sId)
        ctx.sCat = sId
        ctx.Render(true)
    end
    function ctx.OpenProduct(sId)
        ctx.sProduct = sId
        ctx.Render(true)
    end
    function ctx.GoBack()
        ctx.sProduct = nil
        ctx.Render(true)
    end
    function ctx.OpenOffer(sId)
        local p = ctx.tById[sId]
        if p then OpenOfferModal(ctx, p) end
    end
    function ctx.OpenConfirm(sOid)
        for _, o in ipairs(ctx.tData.offers) do
            if o.oid == sOid then return OpenConfirmModal(ctx, o) end
        end
    end

    -- MPUpdate() du JS : nouvelles données, la vue courante est conservée
    function ctx.Update(tData)
        ctx.tData = tData
        IndexData(ctx)
        if ctx.sProduct and not ctx.tById[ctx.sProduct] then ctx.sProduct = nil end
        ctx.Render(false)
    end

    -- Polling (même cadence que le Think du cadre HTML) ; la 1re demande part
    -- tout de suite (gmod.Ready du HTML)
    function vMenu:OnThink()
        if self.bClosing then return end
        if (self.fNextReq or 0) > CurTime() then return end
        self.fNextReq = CurTime() + (Marketplace.Config.PollInterval or 3)
        ReqData()
    end

    function vMenu:OnClose()
        if Marketplace.vMenuLua == self then Marketplace.vMenuLua = nil end
    end
    function vMenu:OnRemoved()
        if Marketplace.vMenuLua == self then Marketplace.vMenuLua = nil end
    end

    -- Dernières données connues : le serveur ne renvoie rien si rien n'a changé
    -- depuis son dernier envoi (réouverture rapide), le menu ne reste pas vide
    local tLast = isstring(self.sDernierJsonLua) and util.JSONToTable(self.sDernierJsonLua)
    if istable(tLast) then
        ctx.sJson = self.sDernierJsonLua
        ctx.tData = tLast
        IndexData(ctx)
    end
    ctx.Render(true)

    -- Aide au premier lancement (SHOWHELP du HTML)
    if file.Read("sunset_marketplace_help.txt", "DATA") ~= "1" then
        OpenHelpModal(ctx)
    end
end

-- Données reçues (net "Marketplace:Data") : appelé par Marketplace:PushData.
-- Renvoie true si le menu Lua les a prises (la version HTML n'est alors pas ouverte).
function Marketplace:PushDataLua(sJson)
    if not isstring(sJson) then return false end
    self.sDernierJsonLua = sJson

    local vMenu = self.vMenuLua
    if not IsValid(vMenu) or vMenu.bClosing or not vMenu.ctx then return false end
    local ctx = vMenu.ctx
    if ctx.sJson == sJson then return true end   -- rien de neuf : pas de reconstruction

    local tData = util.JSONToTable(sJson)
    if not istable(tData) then return true end
    ctx.sJson = sJson
    ctx.Update(tData)
    return true
end

