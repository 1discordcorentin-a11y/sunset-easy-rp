-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/cl_book_lua.lua
--[[
    Sunset EasyRP - PlateUp
    Livre de recettes en Lua pur (clients 32 bits)

    Même livre que la version DHTML (cl_book.lua), rendu en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par PlateUp.OpenBookLocal quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Données : le même payload que le HTML (buildPayload de cl_book.lua).
    Achat d'une amélioration : même demande que le pont gmod.Buy
    (PlateUp_BuyUpgrade, 1 s minimum entre deux demandes) ; le résultat
    (PlateUp_BuyResult) arrive dans PlateUp.BookLuaBuyResult.
    R / Échap : ferment d'abord la fenêtre d'achat si elle est ouverte.

    Les icônes des plats sont des emoji dans le HTML : ici une tuile avec
    l'initiale du plat (couleur propre au plat, dégradé pour le plat du jour).

    SunsetUI est résolu à l'ouverture, jamais au chargement du fichier.
]]--

PlateUp = PlateUp or {}

local SUI, C -- kit SunsetUI (résolu à l'ouverture du livre)

local tUISounds = { click = "ui/buttonclick.wav", open = "ui/buttonclickrelease.wav" }

-- Couleurs propres au livre (créées une fois)
local cDarkTxt  = Color(26, 13, 5)          -- #1a0d05 (texte sur dégradé / pastille)
local cIcoBg    = Color(255, 255, 255, 18)  -- --card2 (tuile d'un plat)
local cCoinBg   = Color(52, 47, 53)         -- rgba(255,194,75,.12) sur la carte
local cCoinLine = Color(105, 85, 59)        -- rgba(255,194,75,.35)
local cUpHover  = Color(49, 52, 73)         -- rgba(255,255,255,.11)
local cUpLineH  = Color(133, 107, 65)       -- rgba(255,194,75,.45)
local cModalDim = Color(4, 6, 14, 158)      -- rgba(4,6,14,.62)
local cBtnBg    = Color(38, 42, 72)         -- .btn : --card2 sur le popup
local cBtnBgH   = Color(50, 53, 82)         -- rgba(255,255,255,.12)
local cBtnLine  = Color(59, 63, 90)         -- --stroke2 sur le popup

-- Couleur de l'initiale de chaque plat (remplace l'emoji du HTML)
local tDishColors = {
    steak = Color(232, 104, 92),     salad = Color(120, 214, 120),   pizza = Color(255, 184, 77),
    dumplings = Color(240, 214, 170), burger = Color(236, 150, 70),  sandwich = Color(240, 200, 110),
    turkey = Color(206, 140, 92),    pies = Color(226, 166, 96),     spaghetti = Color(255, 128, 96),
    fish = Color(110, 184, 244),     tacos = Color(250, 204, 70),    hotdogs = Color(240, 116, 84),
    fajitas = Color(232, 172, 104),  breakfast = Color(255, 218, 96), stirfry = Color(200, 132, 236),
}

-- Polices (peu de combinaisons : partagées avec le reste du kit)
local tFontDefs = {
    title  = { "Bold", 1.5 },     -- nom du plat, gros prix du popup, initiale de l'en-tête
    brand  = { "Bold", 1.15 },    -- "Livre de recettes"
    price  = { "Bold", 1.05 },    -- prix des améliorations, gains, titre du popup
    dish   = { "Bold", 0.9 },     -- liste des plats
    body   = { "Medium", 0.9 },   -- étapes de préparation
    smallb = { "Bold", 0.8 },     -- pastilles, touches, noms, boutons
    small  = { "Medium", 0.78 },  -- textes secondaires
    tiny   = { "Bold", 0.66 },    -- titres de section, étiquettes
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.small
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "PlateUp:BookLuaFonts", function()
    tFontCache = {}
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- Glyphes hors Latin-1 des textes de config -> ASCII (atlas des polices en 32 bits)
local tGlyphs = {
    ["→"] = "->", ["…"] = "...", ["’"] = "'", ["‘"] = "'", ["“"] = "\"", ["”"] = "\"",
    ["—"] = "-", ["–"] = "-", ["œ"] = "oe", ["Œ"] = "OE",
}
local function Clean(s)
    s = tostring(s or "")
    if not s:find("[\196-\244]") then return s end
    for sFrom, sTo in pairs(tGlyphs) do s = s:gsub(sFrom, sTo) end
    -- le reste (emoji, symboles) est retiré
    s = s:gsub("[\196-\244][\128-\191]+", "")
    return s
end

-- Nombre arrondi avec espaces de milliers
local function Spaced(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    sDigits = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.TrimLeft(sDigits)
end
local function Money(n) return Spaced(n) .. " $" end   -- money() du JS
local function Coins(n) return Spaced(n or 0) end      -- coins() du JS

local function HoverStep(v, bAllowed)
    v.fHover = SUI.Approach(v.fHover or 0, (bAllowed ~= false and v:IsHovered()) and 1 or 0, 14)
    return v.fHover
end

local function FindUp(DATA, sId)
    for _, u in ipairs(DATA.upgrades) do
        if u.id == sId then return u end
    end
end

local function FindDish(DATA, sId)
    for _, d in ipairs(DATA.dishes) do
        if d.id == sId then return d end
    end
end

-- Paragraphe riche (texte normal + <b>) découpé en lignes à la largeur iMaxW.
-- tRuns = { { "texte", bGras }, ... }. Calculé une fois, dessiné tel quel.
local function WrapRuns(tRuns, iMaxW, cBase, cBold)
    local tLines, tLine, x = {}, {}, 0
    local bSpace = false
    for _, r in ipairs(tRuns) do
        local s = Clean(r[1])
        local sFont = r[2] and F("smallb") or F("small")
        local c = r[2] and cBold or cBase
        local iSpace = SUI.TextSize(" ", sFont)
        for sGap, sWord in s:gmatch("(%s*)(%S+)") do
            if sGap ~= "" then bSpace = true end
            local iW = SUI.TextSize(sWord, sFont)
            local iLead = (bSpace and #tLine > 0) and iSpace or 0
            if #tLine > 0 and x + iLead + iW > iMaxW then
                tLines[#tLines + 1] = tLine
                tLine, x, iLead = {}, 0, 0
            end
            local sPart = (iLead > 0 and " " or "") .. sWord
            local tLast = tLine[#tLine]
            if tLast and tLast.sFont == sFont and tLast.c == c then
                tLast.s = tLast.s .. sPart
            else
                tLine[#tLine + 1] = { s = sPart, sFont = sFont, c = c, x = x }
            end
            x = x + iLead + iW
            bSpace = false
        end
        if s:find("%s$") then bSpace = true end
    end
    if #tLine > 0 then tLines[#tLines + 1] = tLine end
    return tLines
end

-- Demande d'achat : même contrôle que le pont gmod.Buy (tout est vérifié serveur)
local function Buy(sId)
    local CFG = PlateUp.Config
    if not isstring(sId) or #sId > 32 or not CFG.Upgrades[sId] then return end
    if (PlateUp.NextBuy or 0) > CurTime() then return end
    PlateUp.NextBuy = CurTime() + 1
    net.Start("PlateUp_BuyUpgrade")
    net.WriteString(sId)
    net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Fenêtre d'achat (popup interne)
-- tParts : { "h3", s } | { "p", tRuns, cCouleur } | { "big", s }
-- tBtns  : { { sLabel, bPrimary, fn(vBtn) }, ... } alignés à droite
-- ---------------------------------------------------------------------------
local function ModalButton(vParent, sLabel, bPrimary)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.sLabel = sLabel
    v.bPrimary = bPrimary
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    function v:SizeToLabel()
        self:SetSize(SUI.TextSize(self.sLabel, F("smallb")) + SUI.R(0.95) * 2 + 2, draw.GetFontHeight(F("smallb")) + SUI.R(1) + 2)
    end
    v:SizeToLabel()
    function v:Paint(w, h)
        local bOn = self:IsEnabled()
        local f = HoverStep(self, bOn)
        local r = SUI.R(0.6)
        local iA = bOn and 255 or 128
        if self.bPrimary then
            SUI.Accent(r, 0, 0, w, h, nil, iA)
            if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 20 * f)) end
            draw.SimpleText(self.sLabel, F("smallb"), w / 2, h / 2, SUI.Alpha(cDarkTxt, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cBtnBg, cBtnBgH, self.cTmp), cBtnLine)
            draw.SimpleText(self.sLabel, F("smallb"), w / 2, h / 2, SUI.Alpha(C.Txt, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return true
    end
    return v
end

local function CloseModal(ctx)
    if IsValid(ctx.vModal) then ctx.vModal:Close() end
end

local function ShowModal(ctx, tParts, tBtns)
    -- Un seul popup à la fois : le nouveau contenu remplace l'ancien sans fondu
    local bReplace = IsValid(ctx.vModal) and not ctx.vModal.bClosing
    if IsValid(ctx.vModal) then ctx.vModal:Remove() end
    ctx.vModal = nil

    local iW = SUI.R(27)
    local iPadX, iPadY = SUI.R(1.3), SUI.R(1.2)
    local iInner = iW - iPadX * 2

    -- Mise en page des blocs (marges verticales fusionnées comme en CSS)
    local tBlocks = {}
    local y, iPrevMB = iPadY, nil
    for _, t in ipairs(tParts) do
        local blk = { sKind = t[1] }
        local iMT, iMB, iH = 0, 0, 0
        if blk.sKind == "h3" then
            blk.tLines = SUI.Wrap(Clean(t[2]), F("price"), iInner)
            blk.iLine = draw.GetFontHeight(F("price"))
            iH = #blk.tLines * blk.iLine
            iMB = SUI.R(0.4)
        elseif blk.sKind == "big" then
            blk.s = Clean(t[2])
            iH = draw.GetFontHeight(F("title"))
            iMT, iMB = SUI.R(0.25), SUI.R(0.6)
        else
            blk.tLines = WrapRuns(t[2], iInner, t[3] or C.Muted, C.Txt)
            blk.iLine = math.Round(draw.GetFontHeight(F("small")) * 1.2)
            iH = #blk.tLines * blk.iLine
            iMB = SUI.R(0.45)
        end
        if iPrevMB then y = y + math.max(iPrevMB, iMT) end
        blk.y = y
        y = y + iH
        iPrevMB = iMB
        tBlocks[#tBlocks + 1] = blk
    end
    local iBtnH = draw.GetFontHeight(F("smallb")) + SUI.R(1) + 2
    local iBtnY = y + math.max(iPrevMB or 0, SUI.R(0.9))

    -- Pas de fermeture au clic à côté (comme le #modal du HTML)
    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iBtnY + iBtnH + iPadY, { bLocked = true })
    if bReplace then
        vOv:Stop()
        vOv:SetAlpha(255)
    end
    local iR = SUI.R(1.2)
    function vOv:Paint(w, h) draw.RoundedBox(iR, 0, 0, w, h, cModalDim) end
    function vOv:OnClose()
        if ctx.vModal == self then
            ctx.vModal = nil
            ctx.sPending = nil -- closeModal du JS
        end
    end
    vCard.iRadius = SUI.R(1)
    ctx.vModal = vOv

    local vBody = vCard:Add("DPanel")
    vBody:SetPos(0, 0)
    vBody:SetSize(vCard:GetWide(), iBtnY)
    vBody:SetMouseInputEnabled(false)
    function vBody:Paint()
        for _, blk in ipairs(tBlocks) do
            if blk.sKind == "h3" then
                for i, s in ipairs(blk.tLines) do
                    draw.SimpleText(s, F("price"), iPadX, blk.y + (i - 1) * blk.iLine, C.Txt)
                end
            elseif blk.sKind == "big" then
                draw.SimpleText(blk.s, F("title"), iPadX, blk.y, C.Gold)
            else
                for i, tLine in ipairs(blk.tLines) do
                    local ly = blk.y + (i - 1) * blk.iLine
                    for _, seg in ipairs(tLine) do
                        draw.SimpleText(seg.s, seg.sFont, iPadX + seg.x, ly, seg.c)
                    end
                end
            end
        end
    end

    -- Boutons alignés à droite (re-placés si un libellé change)
    local tBtnPanels = {}
    local function LayoutBtns()
        local x = vCard:GetWide() - iPadX
        for i = #tBtnPanels, 1, -1 do
            local v = tBtnPanels[i]
            v:SetPos(x - v:GetWide(), iBtnY)
            x = x - v:GetWide() - SUI.R(0.6)
        end
    end
    for i, t in ipairs(tBtns) do
        local v = ModalButton(vCard, t.sLabel, t.bPrimary)
        v.fnRelayout = LayoutBtns
        function v:DoClick() t.fn(self) end
        tBtnPanels[i] = v
    end
    LayoutBtns()
end

-- openBuy du JS : confirmation, ou "pas assez de Suncoins"
local function OpenBuy(ctx, sId)
    local DATA = ctx.DATA
    local u = FindUp(DATA, sId)
    if not u or u.owned then return end
    surface.PlaySound(tUISounds.click)

    local iHave = tonumber(DATA.coins) -- nil : boutique Suncoins absente
    local iPrice = tonumber(u.price) or 0
    local tParts = {
        { "h3", u.name },
        { "p", { { u.desc } } },
        { "big", Coins(iPrice) .. " Suncoins" },
    }

    if iHave and iHave < iPrice then
        tParts[#tParts + 1] = { "p", { { "Il vous manque " .. Coins(iPrice - iHave) .. " Suncoins", true }, { " (vous en avez " .. Coins(iHave) .. ")." } }, C.Red }
        tParts[#tParts + 1] = { "p", { { DATA.shopHelp } } }
        ShowModal(ctx, tParts, { { sLabel = "Compris", bPrimary = true, fn = function() CloseModal(ctx) end } })
        return
    end

    local tRuns = { { "En confirmant, " }, { Coins(iPrice) .. " Suncoins", true }, { " seront débités de votre compte" } }
    if iHave then
        tRuns[#tRuns + 1] = { " (solde actuel : " }
        tRuns[#tRuns + 1] = { Coins(iHave), true }
        tRuns[#tRuns + 1] = { ")" }
    end
    tRuns[#tRuns + 1] = { ". L'amélioration est définitive et conservée entre les sessions." }
    tParts[#tParts + 1] = { "p", tRuns }

    ShowModal(ctx, tParts, {
        { sLabel = "Annuler", fn = function() CloseModal(ctx) end },
        { sLabel = "Payer " .. Coins(iPrice) .. " Suncoins", bPrimary = true, fn = function(vBtn)
            -- confirmBuy du JS
            if not ctx.sPending then return end
            vBtn:SetEnabled(false)
            vBtn.sLabel = "Achat en cours..."
            vBtn:SizeToLabel()
            vBtn.fnRelayout()
            Buy(ctx.sPending)
        end },
    })
    ctx.sPending = sId
end

-- ---------------------------------------------------------------------------
-- Blocs du contenu (une carte ".sec" = titre + corps mesuré puis dessiné)
-- ---------------------------------------------------------------------------
local function Section(vParent, sTitle)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1.1))
    v.sTitle = SUI.Upper(Clean(sTitle))
    function v:PerformLayout(w)
        local iPadX, iPadY = SUI.R(1.1), SUI.R(1)
        local iHeadH = self.GetHeadH and self:GetHeadH() or draw.GetFontHeight(F("tiny"))
        self.iHeadH = iHeadH
        local iBodyY = iPadY + iHeadH + SUI.R(0.7)
        local iBodyH = self.LayoutBody and self:LayoutBody(iPadX, iBodyY, w - iPadX * 2) or 0
        local iTall = iBodyY + iBodyH + iPadY
        if self:GetTall() ~= iTall then
            self:SetTall(iTall)
            self:InvalidateParent()
        end
    end
    function v:Paint(w, h)
        if not self.iHeadH then return end
        SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, C.CardO, C.StrokeO)
        draw.SimpleText(self.sTitle, F("tiny"), SUI.R(1.1), SUI.R(1) + self.iHeadH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if self.PaintBody then self:PaintBody(w, h) end
    end
    return v
end

-- Pastilles appareils (orange) + ingrédients
local function ChipsBlock(vParent, d)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1.1))
    v:SetMouseInputEnabled(false)
    local tChips = {}
    for _, s in ipairs(d.appliances or {}) do tChips[#tChips + 1] = { s = Clean(s), bKey = true } end
    for _, s in ipairs(d.ingredients or {}) do tChips[#tChips + 1] = { s = Clean(s) } end

    function v:PerformLayout(w)
        local sF = F("smallb")
        local iPadX, iGap = SUI.R(0.6), SUI.R(0.4)
        local iH = draw.GetFontHeight(sF) + SUI.R(0.6) + 2
        local x, y = 0, 0
        for _, t in ipairs(tChips) do
            local cw = SUI.TextSize(t.s, sF) + iPadX * 2 + 2
            if x > 0 and x + cw > w then x, y = 0, y + iH + iGap end
            t.x, t.y, t.w = x, y, cw
            x = x + cw + iGap
        end
        self.iChipH = iH
        local iTall = (#tChips > 0) and (y + iH) or 0
        if self:GetTall() ~= iTall then
            self:SetTall(iTall)
            self:InvalidateParent()
        end
    end
    function v:Paint()
        if not self.iChipH then return end
        local sF = F("smallb")
        local iH = self.iChipH
        for _, t in ipairs(tChips) do
            SUI.BoxStroke(SUI.R(0.5), t.x, t.y, t.w, iH, C.Card2O, C.StrokeO)
            draw.SimpleText(t.s, sF, t.x + t.w / 2, t.y + iH / 2, t.bKey and C.Acc1 or C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- Préparation : étapes numérotées
local function StepsBlock(vParent, d)
    local v = Section(vParent, "Préparation")
    local tSteps = {}
    for i, s in ipairs(d.steps or {}) do tSteps[i] = { sNum = tostring(i), s = Clean(s) } end

    function v:LayoutBody(x, y, w)
        local iNum = SUI.R(1.6)
        local iLine = math.Round(draw.GetFontHeight(F("body")) * 1.15)
        local yy = y
        for _, t in ipairs(tSteps) do
            t.tLines = SUI.Wrap(t.s, F("body"), w - iNum - SUI.R(0.75))
            t.x, t.y = x, yy
            yy = yy + math.max(iNum, #t.tLines * iLine) + SUI.R(0.55)
        end
        self.iNum, self.iLine = iNum, iLine
        return (#tSteps > 0) and (yy - SUI.R(0.55) - y) or 0
    end
    function v:PaintBody()
        local iNum, iLine = self.iNum, self.iLine
        local iOff = math.max(0, math.floor((iNum - iLine) / 2)) -- 1re ligne centrée sur le numéro
        for _, t in ipairs(tSteps) do
            SUI.Accent(SUI.R(0.5), t.x, t.y, iNum, iNum)
            draw.SimpleText(t.sNum, F("smallb"), t.x + iNum / 2, t.y + iNum / 2, cDarkTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tx = t.x + iNum + SUI.R(0.75)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("body"), tx, t.y + iOff + (i - 1) * iLine, C.Txt)
            end
        end
    end
end

-- Variantes : grille 2 colonnes, hauteur de ligne = carte la plus haute
local function VariantsBlock(vParent, d)
    local sTitle = "Variantes"
    if (tonumber(d.extrasMax) or 0) ~= 0 then sTitle = sTitle .. " · jusqu'à " .. d.extrasMax .. " par commande" end
    local v = Section(vParent, sTitle)
    local tVars = {}
    for _, var in ipairs(d.variants) do
        local tSteps = {}
        for i, s in ipairs(var.steps or {}) do tSteps[i] = tostring(s) end
        tVars[#tVars + 1] = { sName = Clean(var.name), sText = Clean(table.concat(tSteps, "\n")) }
    end

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap) / 2)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iNameH = draw.GetFontHeight(F("smallb"))
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local yRow = y
        for i = 1, #tVars, 2 do
            local iRowH = 0
            for j = i, math.min(i + 1, #tVars) do
                local t = tVars[j]
                t.tLines = SUI.Wrap(t.sText, F("small"), iColW - iPadX * 2)
                iRowH = math.max(iRowH, iPadY * 2 + iNameH + SUI.R(0.35) + #t.tLines * iLine)
            end
            for j = i, math.min(i + 1, #tVars) do
                local t = tVars[j]
                t.x, t.y, t.w, t.h = x + ((j - i) == 1 and (iColW + iGap) or 0), yRow, iColW, iRowH
            end
            yRow = yRow + iRowH + iGap
        end
        self.iNameH, self.iLine = iNameH, iLine
        return (#tVars > 0) and (yRow - iGap - y) or 0
    end
    function v:PaintBody()
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        for _, t in ipairs(tVars) do
            SUI.BoxStroke(SUI.R(0.7), t.x, t.y, t.w, t.h, C.Card2O, C.StrokeO)
            draw.SimpleText(SUI.Ellipsis(t.sName, F("smallb"), t.w - iPadX * 2), F("smallb"), t.x + iPadX, t.y + iPadY, C.Acc1)
            local ly = t.y + iPadY + self.iNameH + SUI.R(0.35)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), t.x + iPadX, ly + (i - 1) * self.iLine, C.Muted)
            end
        end
    end
end

-- Améliorations : solde Suncoins, grille 2 colonnes cliquable, aide
local function UpgradesBlock(vParent, ctx)
    local DATA = ctx.DATA
    local v = Section(vParent, "Améliorations (boutique)")
    local sUnlocked, sCoinsLbl = SUI.Upper("débloquée"), SUI.Upper("Suncoins")
    local sHint = "Cliquez sur une amélioration pour l'acheter avec vos Suncoins. Les achats sont définitifs et conservés d'une session à l'autre."

    -- En-tête : la pastille du solde donne la hauteur de la ligne de titre
    local function PillH() return draw.GetFontHeight(F("smallb")) + SUI.R(0.5) + 2 end
    function v:GetHeadH()
        if ctx.sCoinBal then return PillH() end
        return draw.GetFontHeight(F("tiny"))
    end

    local tCards = {}
    for _, u in ipairs(DATA.upgrades) do
        local vUp = v:Add("DButton")
        vUp:SetText("")
        vUp.u = u
        vUp.sName = Clean(u.name)
        vUp.sDesc = Clean(u.desc)
        vUp.sPrice = Coins(u.price)
        vUp.fHover = 0
        vUp.cTmpBg, vUp.cTmpLine = Color(0, 0, 0), Color(0, 0, 0)
        vUp:SetCursor(u.owned and "arrow" or "hand")

        function vUp:Paint(w, h)
            if not self.tName then return true end
            local bOwned = self.u.owned
            local f = HoverStep(self, not bOwned)
            SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, SUI.LerpColor(f, C.Card2O, cUpHover, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, cUpLineH, self.cTmpLine))

            local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
            local iDot = SUI.R(0.7)
            local dx, dy = iPadX + iDot / 2, iPadY + SUI.R(0.3) + iDot / 2
            if bOwned then
                SUI.Disc(dx, dy, iDot, SUI.Alpha(C.Green, 45)) -- halo
                SUI.Disc(dx, dy, iDot / 2, C.Green)
            else
                SUI.Disc(dx, dy, iDot / 2, C.Muted2)
            end

            local tx = iPadX + iDot + SUI.R(0.7)
            local y = iPadY
            local iNameH = v.iNameH
            for _, s in ipairs(self.tName) do
                draw.SimpleText(s, F("smallb"), tx, y, C.Txt)
                y = y + iNameH
            end
            for _, s in ipairs(self.tDesc) do
                draw.SimpleText(s, F("small"), tx, y, C.Muted)
                y = y + v.iLine
            end

            -- Prix (ou coche "débloquée")
            local xR = w - iPadX
            local iPriceH = draw.GetFontHeight(F("price"))
            local cCol = bOwned and C.Green or C.Gold
            if bOwned then
                local iC = math.Round(iPriceH * 0.8)
                SUI.DrawIcon("check", xR - iC, iPadY + (iPriceH - iC) / 2, iC, cCol)
            else
                draw.SimpleText(self.sPrice, F("price"), xR, iPadY, cCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            end
            draw.SimpleText(bOwned and sUnlocked or sCoinsLbl, F("tiny"), xR, iPadY + iPriceH + SUI.R(0.15), bOwned and cCol or SUI.Alpha(cCol, 217), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            return true
        end
        function vUp:DoClick()
            if not self.u.owned then OpenBuy(ctx, self.u.id) end
        end
        tCards[#tCards + 1] = vUp
    end

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap) / 2)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iDot = SUI.R(0.7)
        local iNameH = draw.GetFontHeight(F("smallb"))
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local iPriceH = draw.GetFontHeight(F("price")) + SUI.R(0.15) + draw.GetFontHeight(F("tiny"))
        self.iNameH, self.iLine = iNameH, iLine

        local yRow = y
        for i = 1, #tCards, 2 do
            local iRowH = 0
            for j = i, math.min(i + 1, #tCards) do
                local c = tCards[j]
                local iPW
                if c.u.owned then
                    iPW = math.max(draw.GetFontHeight(F("price")), SUI.TextSize(sUnlocked, F("tiny")))
                else
                    iPW = math.max(SUI.TextSize(c.sPrice, F("price")), SUI.TextSize(sCoinsLbl, F("tiny")))
                end
                local iTxtW = iColW - iPadX * 2 - iDot - SUI.R(0.7) * 2 - SUI.R(0.5) - iPW
                c.tName = SUI.Wrap(c.sName, F("smallb"), iTxtW)
                c.tDesc = SUI.Wrap(c.sDesc, F("small"), iTxtW)
                iRowH = math.max(iRowH, iPadY * 2 + math.max(#c.tName * iNameH + #c.tDesc * iLine, iPriceH))
            end
            for j = i, math.min(i + 1, #tCards) do
                local c = tCards[j]
                c:SetPos(x + ((j - i) == 1 and (iColW + iGap) or 0), yRow)
                c:SetSize(iColW, iRowH)
            end
            yRow = yRow + iRowH + iGap
        end
        local iGridH = (#tCards > 0) and (yRow - iGap - y) or 0

        self.tHint = SUI.Wrap(sHint, F("small"), w)
        self.iHintX, self.iHintY = x, y + iGridH + SUI.R(0.6)
        return iGridH + SUI.R(0.6) + #self.tHint * iLine
    end
    function v:PaintBody(w)
        -- Pastille "Mes Suncoins : n" à droite du titre
        local sBal = ctx.sCoinBal
        if sBal then
            local iH = PillH()
            local bw = SUI.TextSize(sBal, F("smallb")) + SUI.R(0.6) * 2 + 2
            local bx, by = w - SUI.R(1.1) - bw, SUI.R(1)
            SUI.BoxStroke(SUI.R(0.5), bx, by, bw, iH, cCoinBg, cCoinLine)
            draw.SimpleText(sBal, F("smallb"), bx + bw / 2, by + iH / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if self.tHint then
            for i, s in ipairs(self.tHint) do
                draw.SimpleText(s, F("small"), self.iHintX, self.iHintY + (i - 1) * self.iLine, C.Muted2)
            end
        end
    end

    -- Après un achat : solde et "possédée" relus, cartes re-mesurées
    function v:Refresh()
        for _, c in ipairs(tCards) do c:SetCursor(c.u.owned and "arrow" or "hand") end
        self:InvalidateLayout()
    end
    return v
end

-- Rappels : touche + explication
local function ControlsBlock(vParent, DATA)
    local v = Section(vParent, "Rappels")
    local tRows = {}
    for _, c in ipairs(DATA.controls or {}) do
        tRows[#tRows + 1] = { sKey = Clean(c[1]), sText = Clean(c[2]) }
    end

    function v:LayoutBody(x, y, w)
        local iKbdH = draw.GetFontHeight(F("smallb")) + SUI.R(0.4) + 2
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local yy = y
        for _, t in ipairs(tRows) do
            t.iKbdW = math.max(SUI.R(8.5), SUI.TextSize(t.sKey, F("smallb")) + SUI.R(0.5) * 2 + 2)
            t.tLines = SUI.Wrap(t.sText, F("small"), w - t.iKbdW - SUI.R(0.8))
            t.x, t.y = x, yy
            yy = yy + math.max(iKbdH, #t.tLines * iLine) + SUI.R(0.5)
        end
        self.iKbdH, self.iLine = iKbdH, iLine
        return (#tRows > 0) and (yy - SUI.R(0.5) - y) or 0
    end
    function v:PaintBody()
        local iKbdH, iLine = self.iKbdH, self.iLine
        local iOff = math.max(0, math.floor((iKbdH - iLine) / 2))
        for _, t in ipairs(tRows) do
            SUI.BoxStroke(SUI.R(0.4), t.x, t.y, t.iKbdW, iKbdH, C.Card2O, C.Stroke2O)
            draw.SimpleText(t.sKey, F("smallb"), t.x + t.iKbdW / 2, t.y + iKbdH / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tx = t.x + t.iKbdW + SUI.R(0.8)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), tx, t.y + iOff + (i - 1) * iLine, C.Muted)
            end
        end
    end
end

-- Gains : 3 cartes de même hauteur
local function MoneyBlock(vParent, DATA)
    local v = Section(vParent, "Gains")
    local tMoney = istable(DATA.money) and DATA.money or {}
    local tCards = {
        { sVal = Money(tMoney.plate), sText = "par assiette servie (base)" },
        { sVal = "+" .. Money(tMoney.extra), sText = "par variante demandée" },
        { sVal = "× plat", sText = "chaque plat a son multiplicateur (raviolis, sauté... payent plus)" },
    }

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap * 2) / 3)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local iH = 0
        for i, t in ipairs(tCards) do
            t.tLines = SUI.Wrap(t.sText, F("small"), iColW - iPadX * 2)
            t.x, t.y, t.w = x + (i - 1) * (iColW + iGap), y, iColW
            iH = math.max(iH, iPadY * 2 + draw.GetFontHeight(F("price")) + #t.tLines * iLine)
        end
        self.iCardH, self.iLine = iH, iLine
        return iH
    end
    function v:PaintBody()
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iValH = draw.GetFontHeight(F("price"))
        for _, t in ipairs(tCards) do
            SUI.BoxStroke(SUI.R(0.7), t.x, t.y, t.w, self.iCardH, C.Card2O, C.StrokeO)
            draw.SimpleText(t.sVal, F("price"), t.x + iPadX, t.y + iPadY, C.Acc2)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), t.x + iPadX, t.y + iPadY + iValH + (i - 1) * self.iLine, C.Muted)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Livre
-- ---------------------------------------------------------------------------
function PlateUp.OpenBookLua(DATA)
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    if IsValid(PlateUp.BookFrame) then PlateUp.BookFrame:Remove() end

    DATA = istable(DATA) and DATA or {}
    DATA.dishes = istable(DATA.dishes) and DATA.dishes or {}
    DATA.upgrades = istable(DATA.upgrades) and DATA.upgrades or {}
    DATA.money = istable(DATA.money) and DATA.money or {}

    -- Chaînes et couleurs des plats (une fois)
    for _, d in ipairs(DATA.dishes) do
        d.sName = Clean(d.name)
        d.sInitial = SUI.Upper(d.sName:match(utf8.charpattern) or "?")
        d.cColor = tDishColors[d.id] or SUI.HashColor(d.id)
        d.extras = istable(d.extras) and d.extras or {}
        d.variants = istable(d.variants) and d.variants or {}
    end

    -- R referme (après relâchement de la touche qui a ouvert), pas de clic à côté
    local vMenu, vWin = SUI.CreateMenu({ w = 68, h = 44, iToggleKey = KEY_R, bCloseOnDim = false })
    vMenu.bSUI = true
    PlateUp.BookFrame = vMenu

    local ctx = { vMenu = vMenu, vWin = vWin, DATA = DATA, sCurrent = DATA.today }
    vMenu.ctx = ctx

    -- R / Échap : la fenêtre d'achat se ferme d'abord (CloseRequest du HTML)
    function vMenu:CanClose()
        if self.bForceClose then return true end
        if IsValid(ctx.vModal) and not ctx.vModal.bClosing then
            CloseModal(ctx)
            return false
        end
        return true
    end
    function vMenu:OnRemoved()
        if PlateUp.BookFrame == self then PlateUp.BookFrame = nil end
    end

    local function UpdateCoins()
        ctx.sCoinBal = (DATA.coins ~= nil) and ("Mes Suncoins : " .. Coins(DATA.coins)) or nil
    end
    UpdateCoins()

    -- ----- Barre latérale -----
    local iR = SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(17))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    local sBrandSub = SUI.Upper("Cuisine Sunset")
    local iBrandH = draw.GetFontHeight(F("brand"))
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(0.2) + iBrandH + SUI.R(0.2) + draw.GetFontHeight(F("tiny")) + SUI.R(0.9))
    vBrand:SetMouseInputEnabled(false)
    function vBrand:Paint()
        draw.SimpleText("Livre de recettes", F("brand"), SUI.R(0.4), SUI.R(0.2), C.Acc2)
        draw.SimpleText(sBrandSub, F("tiny"), SUI.R(0.4), SUI.R(0.2) + iBrandH + SUI.R(0.2), C.Muted)
    end

    -- Pied : "[Échap] ou [R] pour fermer" + plat du jour
    local iFootLine = math.Round(draw.GetFontHeight(F("small")) * 1.3)
    local vFoot = vSide:Add("DPanel")
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(SUI.R(0.8) + iFootLine * 2)
    vFoot:SetMouseInputEnabled(false)
    local function Kbd(s, x, cy)
        local kw = SUI.TextSize(s, F("tiny")) + SUI.R(0.3) * 2
        local kh = draw.GetFontHeight(F("tiny")) + 2
        SUI.BoxStroke(SUI.R(0.3), x, cy - kh / 2, kw, kh, C.Card2O, C.Stroke2O)
        draw.SimpleText(s, F("tiny"), x + kw / 2, cy, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return kw
    end
    function vFoot:Paint()
        local y = SUI.R(0.8)
        local cy = y + iFootLine / 2
        local x = 0
        x = x + Kbd("Échap", x, cy)
        x = x + draw.SimpleText(" ou ", F("small"), x, cy, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + Kbd("R", x, cy)
        draw.SimpleText(" pour fermer", F("small"), x, cy, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Un plat différent chaque jour", F("small"), 0, cy + iFootLine, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vList = vSide:Add("SUI.Scroll")
    vList:Dock(FILL)

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local iTile = SUI.R(3.6)
    local vHead = vMain:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(1.2) + iTile + SUI.R(1))
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("icon")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(2.4), SUI.R(2.4))
    function vClose:DoClick() PlateUp.CloseBook() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(1.5) - vClose:GetWide(), SUI.R(1.2) + math.floor((iTile - vClose:GetTall()) / 2))
    end
    function vHead:Paint(w, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)
        local d = ctx.tDish
        if not d then return end
        local x, y = SUI.R(1.5), SUI.R(1.2)
        SUI.Accent(SUI.R(1), x, y, iTile, iTile)
        draw.SimpleText(d.sInitial, F("title"), x + iTile / 2, y + iTile / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local tx = x + iTile + SUI.R(1)
        local iMax = vClose:GetX() - SUI.R(1) - tx
        local cy = y + iTile / 2
        draw.SimpleText(SUI.Ellipsis(d.sName, F("title"), iMax), F("title"), tx, cy + SUI.R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(ctx.sHeadSub or "", F("small"), iMax), F("small"), tx, cy + SUI.R(0.25), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.5), SUI.R(1.2), SUI.R(1.5), SUI.R(1.5))
    local vScroll = vContent:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    -- renderDish du JS : contenu reconstruit, défilement remis en haut
    local function RenderDish()
        local d = FindDish(DATA, ctx.sCurrent) or DATA.dishes[1]
        if not d then return end
        ctx.tDish = d

        local fMult = tonumber(d.priceMult) or 1
        ctx.sHeadSub = (d.id == DATA.today and "Plat du jour · " or "") .. Money((tonumber(DATA.money.plate) or 0) * fMult) .. " par assiette"
            .. ((#d.extras > 0) and (" + " .. Money((tonumber(DATA.money.extra) or 0) * fMult) .. " par variante") or "")

        vScroll:Clear()
        ctx.vUpgrades = nil
        ChipsBlock(vScroll, d)
        StepsBlock(vScroll, d)
        if #d.variants > 0 then VariantsBlock(vScroll, d) end
        if #DATA.upgrades > 0 then ctx.vUpgrades = UpgradesBlock(vScroll, ctx) end
        ControlsBlock(vScroll, DATA)
        MoneyBlock(vScroll, DATA)
        vScroll:GetVBar():SetScroll(0)
        vScroll:InvalidateLayout()
    end

    -- Après un résultat d'achat : seul le bloc améliorations change (défilement gardé)
    function ctx.RefreshUpgrades()
        UpdateCoins()
        if IsValid(ctx.vUpgrades) then ctx.vUpgrades:Refresh() end
    end

    -- Liste des plats
    local sToday = SUI.Upper("Aujourd'hui")
    for _, d in ipairs(DATA.dishes) do
        local v = vList:Add("DButton")
        v:Dock(TOP)
        v:SetTall(SUI.R(3.15))
        v:DockMargin(0, 0, 0, SUI.R(0.3))
        v:SetText("")
        v:SetCursor("hand")
        v.fHover = 0
        v.cTmp = Color(0, 0, 0)
        function v:Paint(w, h)
            local f = HoverStep(self)
            local bActive = ctx.sCurrent == d.id
            local bToday = d.id == DATA.today
            local r = SUI.R(0.7)
            if bActive then
                SUI.BoxStroke(r, 0, 0, w, h, C.Card2O, C.Stroke2O)
            elseif f > 0 then
                draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f))
            end
            local cTxt = bActive and C.Txt or SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp)

            -- Tuile : initiale du plat (dégradé pour le plat du jour)
            local iT = SUI.R(1.9)
            local x, y = SUI.R(0.75), (h - iT) / 2
            if bToday then
                SUI.Accent(SUI.R(0.55), x, y, iT, iT)
            else
                draw.RoundedBox(SUI.R(0.55), x, y, iT, iT, cIcoBg)
            end
            draw.SimpleText(d.sInitial, F("dish"), x + iT / 2, y + iT / 2, bToday and C.White or d.cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local tx = x + iT + SUI.R(0.7)
            local iRight = w - SUI.R(0.75)
            if bToday then
                local sF = F("tiny")
                local tw, th = SUI.TextSize(sToday, sF)
                local bw, bh = tw + SUI.R(0.4) * 2, th + SUI.R(0.3)
                draw.RoundedBox(SUI.R(0.4), iRight - bw, (h - bh) / 2, bw, bh, C.Acc1)
                draw.SimpleText(sToday, sF, iRight - bw / 2, h / 2, cDarkTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                iRight = iRight - bw - SUI.R(0.7)
            end
            draw.SimpleText(SUI.Ellipsis(d.sName, F("dish"), iRight - tx), F("dish"), tx, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        function v:DoClick()
            ctx.sCurrent = d.id
            RenderDish()
            surface.PlaySound(tUISounds.click)
        end
    end

    RenderDish()
    surface.PlaySound(tUISounds.open)
end

-- Résultat d'un achat (net PlateUp_BuyResult) pour le livre Lua ouvert
function PlateUp.BookLuaBuyResult(vMenu, r)
    if not IsValid(vMenu) or not vMenu.ctx or vMenu.bClosing then return end
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    local ctx = vMenu.ctx
    local DATA = ctx.DATA
    if istable(r.owned) then
        local tOwned = {}
        for _, sId in ipairs(r.owned) do tOwned[sId] = true end
        for _, u in ipairs(DATA.upgrades) do u.owned = tOwned[u.id] == true end
    end
    if r.have ~= nil then DATA.coins = r.have end

    local u = FindUp(DATA, r.id)
    local tParts = { { "h3", u and u.name or r.id } }
    local s = r.status
    if s == "ok" then
        tParts[2] = { "p", { { "Amélioration débloquée !", true } }, C.Green }
        tParts[3] = { "p", { { Coins(r.price) .. " Suncoins débités. Nouveau solde : " }, { Coins(r.have) .. " Suncoins", true }, { "." } } }
    elseif s == "poor" then
        tParts[2] = { "p", { { "Il vous manque " .. Coins((tonumber(r.price) or 0) - (tonumber(r.have) or 0)) .. " Suncoins", true }, { " (vous en avez " .. Coins(r.have) .. ")." } }, C.Red }
        tParts[3] = { "p", { { DATA.shopHelp } } }
    elseif s == "owned" then
        tParts[2] = { "p", { { "Vous possédez déjà cette amélioration." } }, C.Green }
    elseif s == "wait" then
        tParts[2] = { "p", { { "Vos améliorations sont en train de se charger. Réessayez dans quelques secondes." } } }
    elseif s == "unavailable" then
        tParts[2] = { "p", { { "La boutique Suncoins n'est pas disponible pour le moment. Aucun Suncoin n'a été débité." } }, C.Red }
    else
        tParts[2] = { "p", { { "L'achat n'a pas pu être enregistré. Aucun Suncoin n'a été débité, réessayez plus tard." } }, C.Red }
    end

    ctx.sPending = nil
    ctx.RefreshUpgrades()
    ShowModal(ctx, tParts, { { sLabel = "OK", bPrimary = true, fn = function() CloseModal(ctx) end } })
end

