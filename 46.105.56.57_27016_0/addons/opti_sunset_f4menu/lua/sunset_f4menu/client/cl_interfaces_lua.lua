-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/cl_interfaces_lua.lua
--[[
    Sunset - F4 Menu (version Lua, clients 32 bits)

    Même menu que la version DHTML (cl_interfaces.lua), rendu en VGUI avec le
    kit SunsetUI (opti_lib_sunsetlibrary). Choisie par SF4:OpenMainMenu quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Les données sont exactement celles du HTML : SF4.BuildPayload() (onglets
    cl_tabs.lua + tabs/*.lua), reconstruit à chaque changement d'onglet. Les
    actions (achat, métier, raccourcis, AFK...) reprennent celles du pont JS.
]]

SF4 = SF4 or {}

local SUI = SunsetUI
local C = SUI and SUI.Col

-- Méta des onglets (icône de repli, sous-titre, recherche)
local TABMETA = {
    welcome   = { icon = "home",      sub = "Vue d'ensemble du serveur" },
    commands  = { icon = "terminal",  sub = "Cliquez sur un raccourci pour l'exécuter", search = true },
    jobs      = { icon = "briefcase", sub = "Choisissez votre prochain métier", search = true },
    entities  = { icon = "box",       sub = "Achetez vos entités", search = true },
    shipments = { icon = "crosshair", sub = "Caisses d'armes disponibles", search = true },
    warns     = { icon = "shield",    sub = "Votre casier : jails et bans" },
}

-- Couleurs propres au F4 (créées une fois)
local cPromoA   = Color(255, 227, 110)    -- bandeau Zone AFK (#ffe36e)
local cPromoB   = Color(255, 200, 61)     -- (#ffc83d)
local cPromoTxt = Color(29, 23, 5)
local cPromoGo  = Color(255, 216, 77)
local cPromoIco = Color(29, 23, 5, 30)
local cBan      = Color(255, 51, 68)
local cVipLine  = Color(103, 86, 62)      -- rgba(255,194,75,.4) sur carte
local cNewLine  = Color(103, 52, 70)      -- rgba(255,93,108,.4) sur carte
local cVipA, cVipB = Color(255, 211, 75), Color(255, 157, 43)
local cVipTxt   = Color(58, 35, 0)
local cNewA, cNewB = Color(255, 93, 108), Color(255, 46, 99)
local cPerso, cPersoH = Color(216, 30, 44), Color(238, 47, 62)    -- bouton « Job perso »
local cPreview  = Color(48, 31, 40)       -- aperçu de commande
local cPreviewL = Color(88, 46, 44)

-- Polices (peu de combinaisons : elles sont partagées avec le reste du kit)
local tFontDefs = {
    title  = { "Bold", 1.25 },
    h2     = { "Bold", 1.12 },
    tab    = { "Bold", 0.92 },
    body   = { "Medium", 0.84 },
    bodyb  = { "Bold", 0.84 },
    small  = { "Medium", 0.74 },
    smallb = { "Bold", 0.74 },
    tiny   = { "Bold", 0.64 },
    stat   = { "Bold", 1 },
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

hook.Add("OnScreenSizeChanged", "SF4:LuaFonts", function()
    tFontCache = {}
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

local function FindJobByName(sName)
    for iJobId, tJob in pairs(RPExtraTeams or {}) do
        if tJob.name == sName then return iJobId, tJob end
    end
end

local function GetJobModel(tJob, iModel)
    local mModel = tJob.model
    if istable(mModel) then
        if #mModel == 0 then return end
        iModel = math.Clamp(math.Round(tonumber(iModel) or 1), 1, #mModel)
        return mModel[iModel]
    end
    return mModel
end

local function MatchSearch(tState, s)
    return tState.sSearch == "" or string.find(string.lower(tostring(s or "")), tState.sSearch, 1, true) ~= nil
end

local function LinkIcon(sName)
    sName = string.lower(sName or "")
    if sName:find("bout") or sName:find("shop") then return "cart" end
    if sName:find("work") then return "tool" end
    if sName:find("disc") then return "msg" end
    if sName:find("regl") or sName:find("règl") then return "book" end
    return "external"
end

local function CmdIcon(sKey)
    local tMap = { chat = "msg", drop = "box", gang = "users", doors = "home", action = "edit", letter = "book", money = "wallet" }
    if tMap[sKey] then return tMap[sKey] end
    if sKey and SUI.IconMat(sKey) then return sKey end
    return "zap"
end

-- Icône d'une catégorie de métiers ("illégal" contient "légal" : testé avant)
local function CatIcon(sName)
    sName = string.lower(tostring(sName or ""))
    if sName:find("illég") or sName:find("illeg") then return "alert" end
    if sName:find("police") or sName:find("gendarm") then return "shield" end
    if sName:find("mairie") or sName:find("gouv") then return "landmark" end
    if sName:find("service") or sName:find("public") then return "heart" end
    if sName:find("fun") or sName:find("vip") then return "star" end
    return "briefcase"
end

-- Exécute un raccourci (même règles que le pont JS RunCommand)
local function RunShortcut(sText, bConsole)
    if not isstring(sText) or sText == "" then return end
    sText = sText:gsub("[\r\n]+", " ")
    if #sText > 200 then sText = sText:sub(1, 200) end

    if bConsole then
        local tArgs = string.Explode(" ", sText)
        local sCmd = table.remove(tArgs, 1)
        if sCmd and sCmd ~= "" then RunConsoleCommand(sCmd, unpack(tArgs)) end
    else
        RunConsoleCommand("say", sText)
    end
end

-- Badge VIP / NOUVEAU (coin haut droit d'une zone ; bLeft = xEdge est le bord gauche)
local function DrawBadge(sText, xEdge, y, bVip, bLeft)
    local sF = F("tiny")
    local tw, th = SUI.TextSize(sText, sF)
    local bw, bh = tw + SUI.R(0.7), th + SUI.R(0.2)
    local x = bLeft and xEdge or (xEdge - bw)
    SUI.Gradient(SUI.R(0.35), x, y, bw, bh, bVip and cVipB or cNewB, bVip and cVipA or cNewA, nil)
    draw.SimpleText(sText, sF, x + bw / 2, y + bh / 2, bVip and cVipTxt or C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Carte "ligne" cliquable générique (hover = liseré plus clair)
local function MakeClickable(v)
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmpLine = Color(0, 0, 0)
    v.cTmpBg = Color(0, 0, 0)
end

local function HoverStep(v)
    v.fHover = SUI.Approach(v.fHover, v:IsHovered() and 1 or 0, 14)
    return v.fHover
end

-- ---------------------------------------------------------------------------
-- Construction des pages (une fonction par onglet)
-- vPage = conteneur docké FILL de la zone de contenu ; ctx = contexte du menu
-- ---------------------------------------------------------------------------
local Pages = {}

-- Accueil -------------------------------------------------------------------
local function StatTile(vParent, sIcon, sLabel, sValue)
    local v = vParent:Add("DPanel")
    sLabel = SUI.Upper(sLabel)
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
        local iBox = SUI.R(2.6)
        local x, y = SUI.R(1), (h - iBox) / 2
        SUI.Accent(SUI.R(0.8), x, y, iBox, iBox)
        local iI = SUI.R(1.2)
        SUI.DrawIcon(sIcon, x + (iBox - iI) / 2, y + (iBox - iI) / 2, iI, C.White)
        local tx = x + iBox + SUI.R(0.85)
        draw.SimpleText(sLabel, F("tiny"), tx, h / 2 - SUI.R(0.1), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sValue, F("stat"), w - tx - SUI.R(0.8)), F("stat"), tx, h / 2 - SUI.R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return v
end

local tRankCols
local function ListCard(vParent, sIcon, sTitle, sChip, tRows, sEmpty, fnRow)
    local vCard = vParent:Add("SUI.Card")
    vCard:SetHeader(sIcon, sTitle, sChip)
    vCard:DockPadding(SUI.R(0.7), SUI.R(2.9) + SUI.R(0.7), SUI.R(0.7), SUI.R(0.7))

    if #tRows == 0 then
        local vEmpty = vCard:Add("DPanel")
        vEmpty:Dock(TOP)
        vEmpty:SetTall(SUI.R(3))
        function vEmpty:Paint(w, h)
            draw.SimpleText(sEmpty, F("small"), w / 2, h / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return vCard
    end

    local vScroll = vCard:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    for i, t in ipairs(tRows) do
        local vRow = vScroll:Add("DPanel")
        vRow:Dock(TOP)
        vRow:SetTall(SUI.R(3.15))
        vRow:DockMargin(0, 0, 0, SUI.R(0.45))
        vRow:DockPadding(SUI.R(0.65), 0, SUI.R(0.65), 0)
        local sub, right, cRight = fnRow(t, i)
        local vAv = SUI.Avatar(vRow, SUI.R(2.15), t.id64, t.name)
        vAv:Dock(LEFT)
        vAv:DockMargin(0, (SUI.R(3.15) - SUI.R(2.15)) / 2, 0, (SUI.R(3.15) - SUI.R(2.15)) / 2)
        function vRow:Paint(w, h)
            draw.RoundedBox(SUI.R(0.7), 0, 0, w, h, C.RowO)
            local x = SUI.R(0.65) + SUI.R(2.15) + SUI.R(0.7)
            local iRight = w - SUI.R(0.65)
            if right == "dot" then
                local iD = SUI.R(0.28)
                SUI.Disc(iRight - iD, h / 2, iD, cRight)
                iRight = iRight - iD * 2 - SUI.R(0.5)
            elseif right then
                local rw = draw.SimpleText(right, F("smallb"), iRight, h / 2, cRight or C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                iRight = iRight - rw - SUI.R(0.5)
            end
            local iMax = iRight - x
            draw.SimpleText(SUI.Ellipsis(t.name, F("bodyb"), iMax), F("bodyb"), x, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(SUI.Ellipsis(sub, F("small"), iMax), F("small"), x, h / 2 + SUI.R(0.05), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    return vCard
end

function Pages.welcome(vPage, d, ctx)
    local p = d.player or {}
    tRankCols = tRankCols or { C.Gold, C.Silver, C.Bronze }

    -- 4 tuiles de stats
    local vStats = vPage:Add("SUI.Grid")
    vStats:Dock(TOP)
    vStats:SetColumns(4)
    vStats:SetGap(SUI.R(1))
    vStats:SetItemHeight(SUI.R(4.6))
    vStats:DockMargin(0, 0, 0, SUI.R(1.1))
    StatTile(vStats, "wallet", "Portefeuille", p.money or "0")
    StatTile(vStats, "briefcase", "Métier actuel", (p.job and p.job ~= "") and p.job or "-")
    StatTile(vStats, "coin", "Suncoins", p.suncoins or "0")
    StatTile(vStats, "zap", "AFKCoins", p.afkcoins or "0")

    -- Bandeau Zone AFK (en bas)
    local vPromo = vPage:Add("DButton")
    vPromo:Dock(BOTTOM)
    vPromo:SetTall(SUI.R(4.6))
    vPromo:DockMargin(0, SUI.R(1), 0, 0)
    vPromo:SetText("")
    MakeClickable(vPromo)
    function vPromo:Paint(w, h)
        local f = HoverStep(self)
        local r = SUI.R(1)
        SUI.Gradient(r, 0, 0, w, h, cPromoB, cPromoA, nil)
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 22 * f)) end

        -- Reflet qui passe (toutes les 4 s)
        local fT = (RealTime() % 4) / 4
        if fT > 0.62 then
            local fP = (fT - 0.62) / 0.38
            local bx = -w * 0.4 + fP * w * 1.7
            SUI.ClipBegin(r, 0, 0, w, h)
            surface.SetDrawColor(255, 255, 255, 110)
            surface.SetMaterial(SUI.Mat.GradR)
            surface.DrawTexturedRect(bx, 0, w * 0.14, h)
            surface.SetMaterial(SUI.Mat.GradL)
            surface.DrawTexturedRect(bx + w * 0.14, 0, w * 0.14, h)
            SUI.ClipEnd()
        end

        local iBox = SUI.R(2.6)
        local x = SUI.R(1.15)
        draw.RoundedBox(SUI.R(0.8), x, (h - iBox) / 2, iBox, iBox, cPromoIco)
        local iI = SUI.R(1.25)
        SUI.DrawIcon("moon", x + (iBox - iI) / 2, (h - iI) / 2, iI, cPromoTxt)

        -- Pastille "Y ALLER"
        local sGo = "Y ALLER"
        local sF = F("smallb")
        local tw = SUI.TextSize(sGo, sF)
        local iChev = SUI.R(0.95)
        local gw, gh = tw + iChev + SUI.R(0.35) + SUI.R(1.5) + f * SUI.R(0.2), SUI.R(2.4)
        local gx = w - SUI.R(1.15) - gw
        draw.RoundedBox(SUI.R(0.65), gx, (h - gh) / 2, gw, gh, cPromoTxt)
        draw.SimpleText(sGo, sF, gx + SUI.R(0.9), h / 2, cPromoGo, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        SUI.DrawIcon("chevr", gx + gw - SUI.R(0.6) - iChev, (h - iChev) / 2, iChev, cPromoGo)

        local tx = x + iBox + SUI.R(1)
        draw.SimpleText(SUI.Ellipsis("Reçois des Suncoins gratuitement en restant dans notre Zone AFK !", F("stat"), gx - tx - SUI.R(1)), F("stat"), tx, h / 2, cPromoTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    function vPromo:DoClick()
        SUI.Sound("click")
        ctx.GoAFK()
    end

    -- 3 colonnes de listes
    local vCols = vPage:Add("DPanel")
    vCols:Dock(FILL)
    vCols:SetPaintBackground(false)
    function vCols:Paint() end
    function vCols:PerformLayout(w, h)
        local iGap = SUI.R(1)
        local iW = math.floor((w - iGap * 2) / 3)
        for i, v in ipairs(self:GetChildren()) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(iW, h)
        end
    end

    local tStaff = d.staff or {}
    ListCard(vCols, "users", "Staff connecté", #tStaff, tStaff, "Aucun staff connecté", function(t)
        return t.rank or "", "dot", t.admin and C.Green or C.Red
    end)

    ListCard(vCols, "coin", "Les plus riches", "TOP 10", d.rich or {}, "Personne à afficher", function(t, i)
        return t.money or "", "#" .. i, tRankCols[i] or C.Muted2
    end)

    ListCard(vCols, "clock", "Actifs du mois", "TOP 3", d.active or {}, "Pas encore de classement", function(t, i)
        return t.time or "", "#" .. i, tRankCols[i] or C.Muted2
    end)
end

-- Raccourcis ----------------------------------------------------------------
function Pages.commands(vPage, d, ctx)
    local tShortcuts = d.shortcuts or {}
    local tItems = {}
    for _, c in ipairs(tShortcuts) do
        if MatchSearch(ctx.tState, c.name) or MatchSearch(ctx.tState, c.desc) then tItems[#tItems + 1] = c end
    end

    if #tItems == 0 then
        SUI.EmptyPanel(vPage, "search", "Aucun raccourci", "Essayez une autre recherche."):Dock(FILL)
        return
    end

    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    local vGrid = vScroll:Add("SUI.Grid")
    vGrid:Dock(TOP)
    vGrid:SetColumns(2)
    vGrid:SetGap(SUI.R(0.8))
    vGrid:SetItemHeight(SUI.R(4.4))

    for _, c in ipairs(tItems) do
        local bDirect = not (c.fields and #c.fields > 0)
        local sIcon = CmdIcon(c.icon)
        local sTag = bDirect and "DIRECT" or "SAISIE"
        local sTagIco = bDirect and "zap" or "edit"

        local v = vGrid:Add("DButton")
        v:SetText("")
        MakeClickable(v)
        function v:Paint(w, h)
            local f = HoverStep(self)
            local iLift = math.Round(SUI.R(0.1) * f)
            SUI.BoxStroke(SUI.R(0.9), 0, 2 - iLift, w, h - 2, SUI.LerpColor(f, C.CardO, C.Card2O, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine))
            local y0 = 2 - iLift
            local iBox = SUI.R(2.7)
            local x = SUI.R(1)
            SUI.Accent(SUI.R(0.7), x, y0 + (h - 2 - iBox) / 2, iBox, iBox)
            local iI = SUI.R(1.25)
            SUI.DrawIcon(sIcon, x + (iBox - iI) / 2, y0 + (h - 2 - iI) / 2, iI, C.White)

            -- Pastille Direct / Saisie
            local sF = F("tiny")
            local tw = SUI.TextSize(sTag, sF)
            local iTI = SUI.R(0.8)
            local bw, bh = tw + iTI + SUI.R(0.3) + SUI.R(1.1), SUI.R(1.6)
            local bx = w - SUI.R(1) - bw
            local by = y0 + (h - 2 - bh) / 2
            draw.RoundedBox(SUI.R(0.45), bx, by, bw, bh, C.RowO)
            SUI.DrawIcon(sTagIco, bx + SUI.R(0.55), by + (bh - iTI) / 2, iTI, C.Muted2)
            draw.SimpleText(sTag, sF, bx + SUI.R(0.55) + iTI + SUI.R(0.3), by + bh / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local tx = x + iBox + SUI.R(0.9)
            local iMax = bx - tx - SUI.R(0.6)
            local cy = y0 + (h - 2) / 2
            draw.SimpleText(SUI.Ellipsis(c.name, F("tab"), iMax), F("tab"), tx, cy + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(SUI.Ellipsis(c.desc, F("small"), iMax), F("small"), tx, cy + SUI.R(0.05), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            return true
        end
        function v:DoClick()
            SUI.Sound("click")
            ctx.OpenShortcut(c)
        end
    end
end

-- Job perso -----------------------------------------------------------------
-- Bouton rouge, écriture blanche
local function RedButton(vParent, sLabel, sIcon, fRadius)
    local v = vParent:Add("DButton")
    v:SetText("")
    MakeClickable(v)
    function v:Paint(w, h)
        draw.RoundedBox(SUI.R(fRadius), 0, 0, w, h, SUI.LerpColor(HoverStep(self), cPerso, cPersoH, self.cTmpBg))
        local sF = F("bodyb")
        local iI = sIcon and SUI.R(1) or 0
        local iGap = sIcon and SUI.R(0.5) or 0
        local x = math.Round((w - SUI.TextSize(sLabel, sF) - iI - iGap) / 2)
        if sIcon then SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, C.White) end
        draw.SimpleText(sLabel, sF, x + iI + iGap, h / 2, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    return v
end

-- Comment acheter son job perso, puis le lien de la boutique (p : tabs/cl_jobs.lua)
local function OpenPersoModal(ctx, p)
    local iPad, iW, iNum = SUI.R(1.4), SUI.R(31), SUI.R(1.6)
    local sFont = SUI.Font("Medium", 0.84)
    local iLine = draw.GetFontHeight(sFont)
    local tHint = SUI.Wrap(p.texte, sFont, iW - iPad * 2)
    local iHintH = #tHint * iLine
    local tSteps, iStepsH = {}, 0
    for i, s in ipairs(p.etapes or {}) do
        local tLines = SUI.Wrap(s, sFont, iW - iPad * 2 - iNum - SUI.R(0.75))
        tSteps[i] = { tLines = tLines, iH = math.max(iNum, #tLines * iLine) + SUI.R(0.6) }
        iStepsH = iStepsH + tSteps[i].iH
    end

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iPad * 2 + SUI.R(2.4) + SUI.R(0.35) + iHintH + SUI.R(1.1) + iStepsH + SUI.R(0.7) + SUI.R(3))
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    local vHead = vCard:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(2.4))
    function vHead:Paint(w, h)
        draw.SimpleText(p.titre, F("h2"), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:Dock(RIGHT)
    vClose:SetWide(SUI.R(2.35))
    function vClose:DoClick() vOv:Close() end

    local vText = vCard:Add("DPanel")
    vText:Dock(TOP)
    vText:SetTall(iHintH)
    vText:DockMargin(0, SUI.R(0.35), 0, SUI.R(1.1))
    function vText:Paint() SUI.DrawLines(tHint, sFont, 0, 0, C.Muted, TEXT_ALIGN_LEFT, 1) end

    local vSteps = vCard:Add("DPanel")
    vSteps:Dock(TOP)
    vSteps:SetTall(iStepsH)
    vSteps:DockMargin(0, 0, 0, SUI.R(0.7))
    function vSteps:Paint()
        local y = 0
        for i, t in ipairs(tSteps) do
            SUI.Disc(iNum / 2, y + iNum / 2, iNum / 2, C.Card2O)
            draw.SimpleText(i, F("smallb"), iNum / 2, y + iNum / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            SUI.DrawLines(t.tLines, sFont, iNum + SUI.R(0.75), y + math.max(0, (iNum - iLine) / 2), C.Txt, TEXT_ALIGN_LEFT, 1)
            y = y + t.iH
        end
    end

    local vCta = vCard:Add("DPanel")
    vCta:Dock(TOP)
    vCta:SetTall(SUI.R(3))
    function vCta:Paint() end
    local vCancel = vCta:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Fermer")
    local vGo = RedButton(vCta, p.bouton, nil, 0.7)
    function vCta:PerformLayout(w, h)
        local iGap = SUI.R(0.7)
        local iB = math.floor((w - iGap) / 2)
        vCancel:SetPos(0, 0) vCancel:SetSize(iB, h)
        vGo:SetPos(iB + iGap, 0) vGo:SetSize(w - iB - iGap, h)
    end
    function vCancel:DoClick() vOv:Close() end
    function vGo:DoClick()
        SUI.Sound("click")
        gui.OpenURL(p.lien)
    end
end

-- Métiers -------------------------------------------------------------------
local function JobTile(vParent, j, ctx)
    local v = vParent:Add("DButton")
    v:SetText("")
    MakeClickable(v)
    if j.icon and j.icon ~= "" then
        v.mIcon = SUI.WebMaterial(j.icon, function(m) if IsValid(v) then v.mIcon = m end end)
    end
    local sJobName = (isstring(j.name) and j.name ~= "") and j.name or "?"
    local sLetter = SUI.Upper(sJobName:match(utf8.charpattern) or "?")

    function v:Paint(w, h)
        local f = HoverStep(self)
        local iLift = math.Round(SUI.R(0.1) * f)
        local y0 = 2 - iLift
        local hh = h - 2
        local cLine = j.vip and cVipLine or (j.new and cNewLine or SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine))
        if f > 0 and (j.vip or j.new) then cLine = j.vip and C.Gold or C.Red end
        SUI.BoxStroke(SUI.R(0.85), 0, y0, w, hh, SUI.LerpColor(f, C.RowO, C.HoverO, self.cTmpBg), cLine)

        local iIco = SUI.R(2.7)
        local sF = F("smallb")
        if self.iWrapW ~= w then
            self.iWrapW = w
            self.tLines = SUI.Wrap(sJobName, sF, w - SUI.R(0.8), 2)
        end
        local tLines = self.tLines
        local iLineH = draw.GetFontHeight(sF)
        local iBlock = iIco + SUI.R(0.4) + #tLines * iLineH
        local y = y0 + (hh - iBlock) / 2
        local ix = (w - iIco) / 2

        if self.mIcon then
            SUI.DrawMaterialContain(self.mIcon, ix, y, iIco, iIco)
        else
            SUI.Accent(SUI.R(0.7), ix, y, iIco, iIco)
            draw.SimpleText(sLetter, F("h2"), w / 2, y + iIco / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        y = y + iIco + SUI.R(0.4)
        for _, sLine in ipairs(tLines) do
            draw.SimpleText(sLine, sF, w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iLineH
        end

        -- Les deux badges : VIP passe dans le coin gauche, NOUVEAU reste à droite
        if j.vip and j.new then
            DrawBadge("VIP", SUI.R(0.3), y0 + SUI.R(0.3), true, true)
            DrawBadge("NOUVEAU", w - SUI.R(0.3), y0 + SUI.R(0.3), false)
        elseif j.vip then
            DrawBadge("VIP", w - SUI.R(0.3), y0 + SUI.R(0.3), true)
        elseif j.new then
            DrawBadge("NOUVEAU", w - SUI.R(0.3), y0 + SUI.R(0.3), false)
        end
        return true
    end
    function v:DoClick()
        SUI.Sound("click")
        ctx.OpenJob(j)
    end
    return v
end

local function SectionTitle(vParent, sIcon, sTitle, iCount, bFirst)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(2))
    v:DockMargin(SUI.R(0.15), bFirst and 0 or SUI.R(1.2), 0, SUI.R(0.5))
    local sCount = tostring(iCount)
    function v:Paint(w, h)
        local iI = SUI.R(0.95)
        SUI.DrawIcon(sIcon, 0, (h - iI) / 2, iI, C.Acc2)
        local x = iI + SUI.R(0.5)
        local tw = draw.SimpleText(SUI.Upper(sTitle), F("smallb"), x, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + tw + SUI.R(0.5)
        local sF = F("tiny")
        local cw, ch = SUI.TextSize(sCount, sF)
        draw.RoundedBox(SUI.R(0.5), x, (h - ch - SUI.R(0.2)) / 2, cw + SUI.R(1.1), ch + SUI.R(0.2), C.Card2O)
        draw.SimpleText(sCount, sF, x + (cw + SUI.R(1.1)) / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return v
end

function Pages.jobs(vPage, d, ctx)
    local tCats = d.categories or {}
    if #tCats == 0 then
        SUI.EmptyPanel(vPage, "briefcase", "Aucun métier", "Aucune catégorie configurée."):Dock(FILL)
        return
    end

    local tState = ctx.tState
    local tByCat, iTotal = {}, 0
    for _, sCat in ipairs(tCats) do
        local tList = {}
        for _, j in ipairs(d.jobs or {}) do
            if j.cat == sCat and MatchSearch(tState, j.name) then tList[#tList + 1] = j end
        end
        tByCat[sCat] = tList
        iTotal = iTotal + #tList
    end
    if tState.sCatFilter and not tByCat[tState.sCatFilter] then tState.sCatFilter = nil end
    local sSel = tState.sCatFilter

    -- Colonne des catégories (hauteur = contenu, comme align-self:flex-start)
    local vColWrap = SUI.Container(vPage)
    vColWrap:Dock(LEFT)
    vColWrap:SetWide(SUI.R(12.6))
    vColWrap:DockMargin(0, 0, SUI.R(0.9), 0)
    local vCol = vColWrap:Add("DPanel")
    vCol:Dock(TOP)
    vCol:DockPadding(SUI.R(0.45), SUI.R(0.45), SUI.R(0.45), SUI.R(0.45))
    function vCol:Paint(w, h)
        SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
    end

    local function CatItem(sKey, sLabel, sIcon, iCount)
        local bOn = (sSel or "") == sKey
        local v = vCol:Add("DButton")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.5))
        v:DockMargin(0, 0, 0, SUI.R(0.25))
        v:SetText("")
        MakeClickable(v)
        local sCount = tostring(iCount)
        function v:Paint(w, h)
            local f = HoverStep(self)
            local r = SUI.R(0.65)
            if bOn then
                SUI.BoxStroke(r, 0, 0, w, h, C.Card2O, C.Stroke2O)
            elseif f > 0 then
                draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f))
            end
            local iA = (iCount == 0 and not bOn) and 102 or 255
            local cTxt = bOn and C.White or SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpLine)
            local iI = SUI.R(1)
            local x = SUI.R(0.6)
            SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, SUI.Alpha(bOn and C.Acc1 or cTxt, iA))

            local sF = F("tiny")
            local cw, ch = SUI.TextSize(sCount, sF)
            local bw, bh = cw + SUI.R(0.9), ch + SUI.R(0.24)
            local bx = w - SUI.R(0.6) - bw
            if bOn then
                SUI.Accent(SUI.R(0.45), bx, (h - bh) / 2, bw, bh)
            else
                draw.RoundedBox(SUI.R(0.45), bx, (h - bh) / 2, bw, bh, SUI.Alpha(C.Card2O, iA))
            end
            draw.SimpleText(sCount, sF, bx + bw / 2, h / 2, SUI.Alpha(bOn and C.White or C.Muted, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local tx = x + iI + SUI.R(0.55)
            draw.SimpleText(SUI.Ellipsis(sLabel, F("bodyb"), bx - tx - SUI.R(0.4)), F("bodyb"), tx, h / 2, SUI.Alpha(cTxt, iA), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        function v:DoClick()
            local sNew = (sKey ~= "") and sKey or nil
            if tState.sCatFilter == sNew then return end
            SUI.Sound("click")
            tState.sCatFilter = sNew
            ctx.RenderContent(false)
        end
    end

    CatItem("", "Tous", "grid", iTotal)
    local vSep = vCol:Add("DPanel")
    vSep:Dock(TOP)
    vSep:SetTall(1)
    vSep:DockMargin(SUI.R(0.35), SUI.R(0.2), SUI.R(0.35), SUI.R(0.45))
    function vSep:Paint(w, h) surface.SetDrawColor(C.StrokeO) surface.DrawRect(0, 0, w, h) end
    for _, sCat in ipairs(tCats) do CatItem(sCat, sCat, CatIcon(sCat), #tByCat[sCat]) end

    function vCol:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end

    -- Sous les catégories : le bouton « Job perso »
    if d.perso then
        local vPerso = RedButton(vColWrap, d.perso.nom, "star", 1)
        vPerso:Dock(TOP)
        vPerso:SetTall(SUI.R(2.75))
        vPerso:DockMargin(0, SUI.R(0.7), 0, 0)
        function vPerso:DoClick()
            SUI.Sound("click")
            OpenPersoModal(ctx, d.perso)
        end
    end

    -- Grille des métiers
    local vPane = vPage:Add("SUI.Scroll")
    vPane:Dock(FILL)

    local function Tiles(tJobs)
        local vGrid = vPane:Add("SUI.Grid")
        vGrid:Dock(TOP)
        vGrid:SetColumns(6)
        vGrid:SetGap(SUI.R(0.6))
        vGrid:SetSquare(true)
        for _, j in ipairs(tJobs) do JobTile(vGrid, j, ctx) end
    end

    if sSel then
        if #tByCat[sSel] > 0 then
            Tiles(tByCat[sSel])
        else
            vPane:Remove()
            SUI.EmptyPanel(vPage, "search", "Aucun métier ici", iTotal > 0 and "Essayez « Tous » ou une autre catégorie." or "Essayez une autre recherche."):Dock(FILL)
        end
        return
    end

    local bFirst = true
    for _, sCat in ipairs(tCats) do
        if #tByCat[sCat] > 0 then
            SectionTitle(vPane, CatIcon(sCat), sCat, #tByCat[sCat], bFirst)
            Tiles(tByCat[sCat])
            bFirst = false
        end
    end
    if bFirst then
        vPane:Remove()
        SUI.EmptyPanel(vPage, "search", "Aucun métier trouvé", "Essayez une autre recherche."):Dock(FILL)
    end
end

-- Entités / caisses d'armes -------------------------------------------------
local function FilterChips(vParent, tChips, fnIsOn, fnClick)
    local vLayout = vParent:Add("DIconLayout")
    vLayout:Dock(TOP)
    vLayout:SetSpaceX(SUI.R(0.5))
    vLayout:SetSpaceY(SUI.R(0.5))
    vLayout:SetStretchHeight(true)
    vLayout:DockMargin(0, 0, 0, SUI.R(1))
    for _, t in ipairs(tChips) do
        local v = vLayout:Add("SUI.Chip")
        v:SetData(t.label, t.count)
        v:SetActive(fnIsOn(t.key))
        function v:DoClick() fnClick(t.key) end
    end
    return vLayout
end

local function ShopPage(vPage, d, ctx, sIcon, bShip)
    local tState = ctx.tState
    local tCats = d.cats or {}

    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    -- Pastilles de filtre (au moins 2 catégories)
    if #tCats >= 2 then
        local tChips = {}
        for _, c in ipairs(tCats) do
            if #(c.items or {}) > 0 then tChips[#tChips + 1] = { key = c.name, label = c.name, count = #c.items } end
        end
        FilterChips(vScroll, tChips, function(k) return tState.sCatFilter == k end, function(k)
            tState.sCatFilter = (tState.sCatFilter == k) and nil or k
            ctx.RenderContent(false)
        end)
    end

    local bAny = false
    for _, c in ipairs(tCats) do
        if tState.sCatFilter and tState.sCatFilter ~= c.name then continue end
        local tItems = {}
        for _, it in ipairs(c.items or {}) do
            if MatchSearch(tState, it.name) then tItems[#tItems + 1] = it end
        end
        if #tItems == 0 then continue end
        bAny = true

        local vSec = vScroll:Add("SUI.Section")
        vSec:Dock(TOP)
        vSec:DockMargin(0, 0, 0, SUI.R(1))
        vSec:SetTitle(c.name, #tItems)

        local vGrid = vSec:GetBody():Add("SUI.Grid")
        vGrid:Dock(TOP)
        vGrid:SetColumns(2)
        vGrid:SetGap(SUI.R(0.7))
        vGrid:SetItemHeight(SUI.R(3.7))

        for _, it in ipairs(tItems) do
            local v = vGrid:Add("DButton")
            v:SetText("")
            MakeClickable(v)
            local sName = it.name .. (it.amount and (" x" .. it.amount) or "")
            function v:Paint(w, h)
                local f = HoverStep(self)
                local iLift = math.Round(SUI.R(0.1) * f)
                local y0 = 2 - iLift
                local hh = h - 2
                SUI.BoxStroke(SUI.R(0.8), 0, y0, w, hh, SUI.LerpColor(f, C.RowO, C.HoverO, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine))
                local iBox = SUI.R(2.4)
                local x = SUI.R(0.8)
                draw.RoundedBox(SUI.R(0.6), x, y0 + (hh - iBox) / 2, iBox, iBox, C.Card2O)
                local iI = SUI.R(1.1)
                SUI.DrawIcon(sIcon, x + (iBox - iI) / 2, y0 + (hh - iI) / 2, iI, C.Acc1)

                local pw = draw.SimpleText(it.price or "", F("bodyb"), w - SUI.R(0.8), y0 + hh / 2, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                local tx = x + iBox + SUI.R(0.8)
                local iMax = w - SUI.R(0.8) - pw - SUI.R(0.6) - tx
                draw.SimpleText(SUI.Ellipsis(sName, F("bodyb"), iMax), F("bodyb"), tx, y0 + hh / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                draw.SimpleText("Cliquez pour acheter", F("small"), tx, y0 + hh / 2 + SUI.R(0.05), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                return true
            end
            function v:DoClick()
                SUI.Sound("click")
                if not isstring(it.buy) or it.buy == "" then return end
                if bShip then
                    RunConsoleCommand("DarkRP", "buyshipment", it.buy)
                else
                    RunConsoleCommand("say", "/" .. it.buy)
                end
                ctx.Toast("Achat envoyé : " .. tostring(it.name))
            end
        end
    end

    if not bAny then
        vScroll:Remove()
        SUI.EmptyPanel(vPage, "search", "Aucun résultat", "Essayez une autre recherche."):Dock(FILL)
    end
end

function Pages.entities(vPage, d, ctx) ShopPage(vPage, d, ctx, "box", false) end
function Pages.shipments(vPage, d, ctx) ShopPage(vPage, d, ctx, "crosshair", true) end

-- Casier -------------------------------------------------------------------
local function WarnCard(vParent, sTitle, sDate, sReason, sAdmin, sLen, cBorder)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.6))
    local iPadX = SUI.R(1.1)
    sReason = tostring(sReason or "")
    function v:PerformLayout(w)
        local tLines = SUI.Wrap(sReason, F("body"), w - iPadX * 2 - SUI.R(0.3))
        self.tLines = tLines
        local iH = SUI.R(0.9) + draw.GetFontHeight(F("tab")) + SUI.R(0.25)
            + #tLines * math.Round(draw.GetFontHeight(F("body")) * 1.15) + SUI.R(0.6)
            + draw.GetFontHeight(F("small")) + SUI.R(0.9)
        if self:GetTall() ~= iH then self:SetTall(iH) end
    end
    function v:Paint(w, h)
        local r = SUI.R(0.8)
        SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        draw.RoundedBoxEx(r, 0, 0, SUI.R(0.28), h, cBorder, true, false, true, false)

        local x = iPadX + SUI.R(0.3)
        local y = SUI.R(0.9)
        draw.SimpleText(sTitle, F("tab"), x, y, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(sDate or "", F("small"), w - iPadX, y + draw.GetFontHeight(F("tab")) / 2, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        y = y + draw.GetFontHeight(F("tab")) + SUI.R(0.25)
        y = y + SUI.DrawLines(self.tLines or {}, F("body"), x, y, C.Txt) + SUI.R(0.6)

        local iI = SUI.R(0.85)
        local fh = draw.GetFontHeight(F("small"))
        SUI.DrawIcon("users", x, y + (fh - iI) / 2, iI, C.Muted)
        local mx = x + iI + SUI.R(0.35)
        mx = mx + draw.SimpleText("Par ", F("small"), mx, y, C.Muted)
        mx = mx + draw.SimpleText(sAdmin or "?", F("smallb"), mx, y, C.Txt) + SUI.R(1.2)
        SUI.DrawIcon("clock", mx, y + (fh - iI) / 2, iI, C.Red)
        draw.SimpleText(sLen or "", F("smallb"), mx + iI + SUI.R(0.35), y, C.Red)
    end
    return v
end

function Pages.warns(vPage, d, ctx)
    local tJails, tBans = d.jails or {}, d.bans or {}
    if #tJails == 0 and #tBans == 0 then
        SUI.EmptyPanel(vPage, "shieldok", "Casier vierge", "Aucune sanction à votre actif. Continuez comme ça !", true):Dock(FILL)
        return
    end

    local tState = ctx.tState
    local bFilter = #tJails > 0 and #tBans > 0
    local sF = bFilter and (tState.sCasFilter or "all") or "all"

    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    if bFilter then
        FilterChips(vScroll, {
            { key = "all", label = "Tout", count = #tJails + #tBans },
            { key = "bans", label = "Bans", count = #tBans },
            { key = "jails", label = "Jails", count = #tJails },
        }, function(k) return sF == k end, function(k)
            tState.sCasFilter = k
            ctx.RenderContent(false)
        end)
    end

    local bFirst = true
    if (sF == "all" or sF == "bans") and #tBans > 0 then
        SectionTitle(vScroll, "alert", "Bannissements", #tBans, bFirst)
        bFirst = false
        for i, b in ipairs(tBans) do
            WarnCard(vScroll, "Ban #" .. i, b.date, b.reason, b.admin, b.len, cBan)
        end
    end
    if (sF == "all" or sF == "jails") and #tJails > 0 then
        SectionTitle(vScroll, "lock", "Prisons (jail)", #tJails, bFirst)
        for i, j in ipairs(tJails) do
            WarnCard(vScroll, "Jail #" .. i, j.date, j.reason, j.admin, j.dur, C.Gold)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Popups (fiche métier, saisie de raccourci)
-- ---------------------------------------------------------------------------
local function OpenJobModal(ctx, j)
    local vWin = ctx.vWin
    local vCard, vOv = SUI.Modal(vWin, SUI.R(46), SUI.R(31))
    local iPad = SUI.R(1.3)
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    local _, tJob = FindJobByName(j.name)
    local iModels = math.max(1, tonumber(j.models) or 1)
    local iIdx = math.random(1, iModels)

    -- Colonne gauche : modèle 3D + navigation
    local vLeft = vCard:Add("DPanel")
    vLeft:Dock(LEFT)
    vLeft:SetWide(SUI.R(16.5))
    vLeft:DockMargin(0, 0, SUI.R(1.3), 0)
    vLeft:SetPaintBackground(false)
    function vLeft:Paint() end

    local vNav = vLeft:Add("DPanel")
    vNav:Dock(BOTTOM)
    vNav:SetTall(SUI.R(2.2))
    vNav:DockMargin(0, SUI.R(0.75), 0, 0)
    function vNav:Paint(w, h)
        if iModels > 1 then
            draw.SimpleText(iIdx .. " / " .. iModels, F("bodyb"), w / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local vArea = vLeft:Add("DPanel")
    vArea:Dock(FILL)
    function vArea:Paint(w, h)
        local r = SUI.R(0.9)
        SUI.Outline(r, 0, 0, w, h, C.Stroke2)
        SUI.Gradient(r, 1, h * 0.55, w - 2, h * 0.45 - 1, SUI.Alpha(C.Acc2, 18), nil, nil, { false, false, true, true })
    end

    local vModel = vArea:Add("DModelPanel")
    vModel:Dock(FILL)
    vModel:DockMargin(2, 2, 2, 2)
    vModel:SetMouseInputEnabled(false)
    vModel:SetFOV(18)
    function vModel:LayoutEntity(eEnt)
        eEnt:SetAngles(Angle(0, RealTime() * 25 % 360, 0))
    end
    local function SetModelIdx(i)
        iIdx = math.Clamp(i, 1, iModels)
        local sModel = tJob and GetJobModel(tJob, iIdx)
        if isstring(sModel) then
            vModel:SetModel(sModel)
            vModel:SetCamPos(Vector(300, 0, 45))
            vModel:SetLookAt(Vector(0, 0, 17))
        end
    end
    SetModelIdx(iIdx)

    if iModels > 1 then
        local iB = SUI.R(2.2)
        local vPrev = vNav:Add("SUI.Button")
        vPrev:SetStyle("icon")
        vPrev:SetIcon("chevl")
        vPrev:SetSize(iB, iB)
        local vNext = vNav:Add("SUI.Button")
        vNext:SetStyle("icon")
        vNext:SetIcon("chevr")
        vNext:SetSize(iB, iB)
        function vNav:PerformLayout(w, h)
            local iGap = SUI.R(4.2)
            vPrev:SetPos(w / 2 - iGap / 2 - iB, 0)
            vNext:SetPos(w / 2 + iGap / 2, 0)
        end
        function vPrev:DoClick() SetModelIdx(iIdx - 1) end
        function vNext:DoClick() SetModelIdx(iIdx + 1) end
    end

    -- Colonne droite : nom, infos, description, actions
    local vRight = vCard:Add("DPanel")
    vRight:Dock(FILL)
    vRight:SetPaintBackground(false)
    function vRight:Paint() end

    local vHead = vRight:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(2.6))
    function vHead:Paint(w, h)
        draw.SimpleText(SUI.Ellipsis(j.name, F("h2"), w - SUI.R(3)), F("h2"), 0, SUI.R(1.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local bx = 0
        if j.vip then DrawBadge("VIP", bx + SUI.TextSize("VIP", F("tiny")) + SUI.R(0.7), SUI.R(2.05), true) bx = bx + SUI.TextSize("VIP", F("tiny")) + SUI.R(1.1) end
        if j.new then DrawBadge("NOUVEAU", bx + SUI.TextSize("NOUVEAU", F("tiny")) + SUI.R(0.7), SUI.R(2.05), false) end
    end
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:Dock(RIGHT)
    vClose:SetWide(SUI.R(2.35))
    vClose:DockMargin(0, 0, 0, SUI.R(0.25))
    function vClose:DoClick() vOv:Close() end

    local vMeta = vRight:Add("SUI.Grid")
    vMeta:Dock(TOP)
    vMeta:DockMargin(0, SUI.R(1), 0, SUI.R(0.8))
    vMeta:SetColumns(2)
    vMeta:SetGap(SUI.R(0.6))
    vMeta:SetItemHeight(SUI.R(3.1))
    local sPlaces = tostring(j.count or 0) .. " / " .. (((tonumber(j.max) or 0) > 0) and tostring(j.max) or "Illimité")
    for _, t in ipairs({ { "Salaire", j.salary }, { "Places", sPlaces }, { "Catégorie", j.cat }, { "Apparences", iModels } }) do
        local vItem = vMeta:Add("DPanel")
        local sLabel, sVal = SUI.Upper(t[1]), tostring(t[2] or "")
        function vItem:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, C.CardO, C.StrokeO)
            draw.SimpleText(sLabel, F("tiny"), SUI.R(0.8), h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(SUI.Ellipsis(sVal, F("bodyb"), w - SUI.R(1.6)), F("bodyb"), SUI.R(0.8), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    local vCta = vRight:Add("DPanel")
    vCta:Dock(BOTTOM)
    vCta:SetTall(SUI.R(3))
    vCta:DockMargin(0, SUI.R(1), 0, 0)
    vCta:SetPaintBackground(false)
    function vCta:Paint() end
    local vCancel = vCta:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Fermer")
    local vGo = vCta:Add("SUI.Button")
    vGo:SetStyle("accent")
    vGo:SetLabel("Changer de métier")
    function vCta:PerformLayout(w, h)
        local iGap = SUI.R(0.7)
        local iW = math.floor((w - iGap) / 2)
        vCancel:SetPos(0, 0) vCancel:SetSize(iW, h)
        vGo:SetPos(iW + iGap, 0) vGo:SetSize(w - iW - iGap, h)
    end
    function vCancel:DoClick() vOv:Close() end
    function vGo:DoClick()
        ctx.Toast("Changement de métier demandé")
        net.Start("SF4:ActionsMenu")
            net.WriteUInt(1, 8)
            net.WriteString(j.name)
            net.WriteUInt(math.Clamp(iIdx, 1, 255), 8)
        net.SendToServer()
    end

    local vDesc = vRight:Add("SUI.Scroll")
    vDesc:Dock(FILL)
    local vText = SUI.Label(vDesc, (j.desc and j.desc ~= "") and j.desc or "Aucune description.", "Medium", 0.8, C.Muted, true)
    vText:Dock(TOP)
end

local function OpenShortcutModal(ctx, c)
    local vWin = ctx.vWin
    local tFields = c.fields or {}

    -- Hauteur selon les champs
    local iFieldsH = 0
    for _, f in ipairs(tFields) do
        iFieldsH = iFieldsH + SUI.R(1.3) + (f.area and SUI.R(5) or SUI.R(2.6)) + SUI.R(0.85)
    end
    local iPad = SUI.R(1.4)
    local sHintFont = SUI.Font("Medium", 0.82)
    local iHintLines = #SUI.Wrap(c.desc or "", sHintFont, SUI.R(31) - iPad * 2)
    local iHintH = iHintLines * draw.GetFontHeight(sHintFont) + SUI.R(0.35) + SUI.R(1.1)
    local iH = iPad * 2 + SUI.R(2.4) + iHintH + iFieldsH + SUI.R(2.6) + SUI.R(1) + SUI.R(3) + SUI.R(0.4)

    local vCard, vOv = SUI.Modal(vWin, SUI.R(31), iH)
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    local vHead = vCard:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(2.4))
    function vHead:Paint(w, h)
        draw.SimpleText(SUI.Ellipsis(c.name, F("h2"), w - SUI.R(3)), F("h2"), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:Dock(RIGHT)
    vClose:SetWide(SUI.R(2.35))
    function vClose:DoClick() vOv:Close() end

    local vHint = SUI.Label(vCard, c.desc or "", "Medium", 0.82, C.Muted, true)
    vHint:Dock(TOP)
    vHint:DockMargin(0, SUI.R(0.35), 0, SUI.R(1.1))

    local tEntries = {}
    local vPreview

    local function Values()
        local t = {}
        for i, e in ipairs(tEntries) do t[i] = string.Trim(e:GetValue()) end
        return t
    end
    local function BuildText(tVals)
        local tParts = { c.cmd }
        for _, s in ipairs(tVals) do if s ~= "" then tParts[#tParts + 1] = s end end
        return table.concat(tParts, " ")
    end
    local function DoSend()
        local tVals = Values()
        for k, f in ipairs(tFields) do
            if not f.optional and tVals[k] == "" then
                tEntries[k]:SetError(true)
                tEntries[k]:RequestFocus()
                ctx.Toast("Veuillez remplir : " .. tostring(f.label))
                return
            end
        end
        RunShortcut(BuildText(tVals), c.console == true)
        ctx.Close() -- une commande exécutée ferme le menu F4
    end

    for _, f in ipairs(tFields) do
        local vLab = vCard:Add("DPanel")
        vLab:Dock(TOP)
        vLab:SetTall(SUI.R(1.3))
        local sLabel = SUI.Upper(tostring(f.label or ""))
        function vLab:Paint(w, h)
            local tw = draw.SimpleText(sLabel, F("tiny"), 0, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if f.optional then
                draw.SimpleText("(optionnel)", F("small"), tw + SUI.R(0.35), h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        local e = vCard:Add("SUI.Entry")
        e:Dock(TOP)
        e:SetTall(f.area and SUI.R(5) or SUI.R(2.6))
        e:DockMargin(0, SUI.R(0.1), 0, SUI.R(0.85))
        e:SetPlaceholder(f.placeholder or "")
        if f.area then e:SetMultiline(true) end
        function e:OnChange()
            self:SetError(false)
            if IsValid(vPreview) then vPreview.sText = BuildText(Values()) end
        end
        function e:OnEnter()
            if not f.area then DoSend() end
        end
        tEntries[#tEntries + 1] = e
    end

    vPreview = vCard:Add("DPanel")
    vPreview:Dock(TOP)
    vPreview:SetTall(SUI.R(2.6))
    vPreview:DockMargin(0, 0, 0, SUI.R(1))
    vPreview.sText = BuildText({})
    function vPreview:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, cPreview, cPreviewL)
        local iI = SUI.R(0.9)
        SUI.DrawIcon("terminal", SUI.R(0.8), (h - iI) / 2, iI, C.Acc1)
        local x = SUI.R(0.8) + iI + SUI.R(0.5)
        draw.SimpleText(SUI.Ellipsis(self.sText, F("bodyb"), w - x - SUI.R(0.8)), F("bodyb"), x, h / 2, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vCta = vCard:Add("DPanel")
    vCta:Dock(TOP)
    vCta:SetTall(SUI.R(3))
    vCta:SetPaintBackground(false)
    function vCta:Paint() end
    local vCancel = vCta:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    local vSend = vCta:Add("SUI.Button")
    vSend:SetStyle("accent")
    vSend:SetLabel("Envoyer")
    function vCta:PerformLayout(w, h)
        local iGap = SUI.R(0.7)
        local iW = math.floor((w - iGap) / 2)
        vCancel:SetPos(0, 0) vCancel:SetSize(iW, h)
        vSend:SetPos(iW + iGap, 0) vSend:SetSize(w - iW - iGap, h)
    end
    function vCancel:DoClick() vOv:Close() end
    function vSend:DoClick() DoSend() end

    timer.Simple(0.06, function()
        if IsValid(tEntries[1]) then tEntries[1]:RequestFocus() end
    end)
end

-- ---------------------------------------------------------------------------
-- Menu principal
-- ---------------------------------------------------------------------------
function SF4:OpenMainMenuLua()

    if not SUI then return end
    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    local tData = SF4.BuildPayload and SF4.BuildPayload() or { tabs = {}, links = {} }
    local vMenu, vWin = SUI.CreateMenu({ w = 72, h = 46, iToggleKey = KEY_F4 })
    vMenu.bSUI = true
    self.vMainMenu = vMenu

    local ctx = {
        vMenu = vMenu,
        vWin = vWin,
        tState = { sTab = nil, sSearch = "", sCatFilter = nil, sCasFilter = nil },
    }

    function ctx.Close() SF4:CloseMainMenu() end
    function ctx.Toast(s) SUI.Toast(vWin, s) end

    -- Bandeau Zone AFK : même confirmation que le menu Échap / le PNJ
    function ctx.GoAFK()
        SF4:CloseMainMenu()
        timer.Simple(0.3, function()
            if sunsetAFK and isfunction(sunsetAFK.GenerateConfirmMenu) then
                sunsetAFK:GenerateConfirmMenu(
                    "Êtes-vous sûr de vouloir passer en mode AFK ?",
                    "En passant en mode AFK, vous pourriez gagner des\nSuncoins Boutique F1 et de l'argent.",
                    function() RunConsoleCommand("sunsetAFK_goAFK") end
                )
            else
                RunConsoleCommand("sunsetAFK_goAFK")
            end
        end)
    end

    function ctx.OpenJob(j) OpenJobModal(ctx, j) end
    function ctx.OpenShortcut(c)
        -- Pas de champ -> envoi direct (et fermeture du menu)
        if not c.fields or #c.fields == 0 then
            RunShortcut(c.cmd, c.console == true)
            ctx.Close()
            return
        end
        OpenShortcutModal(ctx, c)
    end

    local function TabData(sId)
        for _, t in ipairs(tData.tabs or {}) do
            if t.id == sId then return t end
        end
    end

    -- ----- Barre latérale -----
    local iR = SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(16.5))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    -- Logo (config) ou repli : tuile dégradée + soleil + nom
    local tBrand = tData.brand or {}
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(5.6))
    local vLogo = vBrand:Add("SUI.Image")
    vLogo:SetURL(tData.logo, "cover")
    function vBrand:PerformLayout(w, h)
        vLogo:SetSize(SUI.R(12), SUI.R(3.8))
        vLogo:SetPos((w - SUI.R(12)) / 2, SUI.R(0.2))
    end
    local sSub = SUI.Upper(tBrand.sub or "Menu F4")
    local sBrandName = tBrand.name or "Sunset EasyRP"
    function vBrand:Paint(w, h)
        if not vLogo:HasImage() then
            local iT = SUI.R(3.4)
            SUI.Accent(SUI.R(0.9), (w - iT) / 2, 0, iT, iT)
            local iI = SUI.R(1.8)
            SUI.DrawIcon("sun", (w - iI) / 2, (iT - iI) / 2, iI, C.White)
            draw.SimpleText(sBrandName, F("tab"), w / 2, iT + SUI.R(0.3), C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        draw.SimpleText(sSub, F("smallb"), w / 2, h, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end

    local vTabs = vSide:Add("DPanel")
    vTabs:Dock(TOP)
    vTabs:DockMargin(0, SUI.R(1.6), 0, 0)
    vTabs:SetPaintBackground(false)
    function vTabs:Paint() end
    function vTabs:PerformLayout() self:SizeToChildren(false, true) end

    local tTabButtons = {}

    -- Liens utiles (en bas)
    local tLinks = tData.links or {}
    local vLinks = vSide:Add("DPanel")
    vLinks:Dock(BOTTOM)
    vLinks:SetPaintBackground(false)
    function vLinks:Paint(w, h)
        draw.SimpleText("LIENS UTILES", F("tiny"), SUI.R(0.4), SUI.R(0.6), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    vLinks:DockPadding(0, SUI.R(1.5), 0, 0)
    for _, l in ipairs(tLinks) do
        local v = vLinks:Add("SUI.SideTab")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.3))
        v:DockMargin(0, 0, 0, SUI.R(0.2))
        v:SetFontSize(0.84)
        v:SetLabel(l.name)
        v:SetIcon(LinkIcon(l.name))
        v:SetIconURLs(l.iconOff, l.iconOn)
        v:SetTrailingIcon("external")
        function v:DoClick()
            if isstring(l.link) and l.link:find("^https?://") then gui.OpenURL(l.link) end
        end
    end
    vLinks:SetTall(SUI.R(1.5) + #tLinks * (SUI.R(2.3) + SUI.R(0.2)))

    -- ----- Zone principale -----
    local vMain = vWin:Add("DPanel")
    vMain:Dock(FILL)
    vMain:SetPaintBackground(false)
    function vMain:Paint() end

    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(SUI.R(4.8))
    vTop:DockPadding(SUI.R(1.4), SUI.R(1.2), SUI.R(1.4), SUI.R(1.2))
    function vTop:Paint(w, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)
        local tTab = TabData(ctx.tState.sTab)
        local tMeta = TABMETA[ctx.tState.sTab] or {}
        local iMax = (self.iTitleMax or w) - SUI.R(1.4)
        draw.SimpleText(SUI.Ellipsis(tTab and tTab.name or "", F("title"), iMax), F("title"), SUI.R(1.4), h / 2 + SUI.R(0.15), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(tMeta.sub or "", F("small"), iMax), F("small"), SUI.R(1.4), h / 2 + SUI.R(0.15), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vClose = vTop:Add("SUI.Button")
    vClose:Dock(RIGHT)
    vClose:SetWide(SUI.R(2.35))
    vClose:DockMargin(SUI.R(0.9), 0, 0, 0)
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    function vClose:DoClick() ctx.Close() end

    -- Argent (lu en direct, formaté seulement quand il change)
    local vMoney = vTop:Add("DPanel")
    vMoney:Dock(RIGHT)
    vMoney:DockMargin(SUI.R(0.9), 0, 0, 0)
    vMoney.iLast, vMoney.sText = nil, ""
    function vMoney:Think()
        local pLocal = LocalPlayer()
        local iMoney = IsValid(pLocal) and pLocal:getDarkRPVar("money") or 0
        if iMoney ~= self.iLast then
            self.iLast = iMoney
            self.sText = Sunset:FormatMoney(iMoney)
            self:SetWide(SUI.TextSize(self.sText, F("bodyb")) + SUI.R(1) + SUI.R(0.55) + SUI.R(0.95) * 2)
        end
    end
    function vMoney:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.65), 0, 0, w, h, C.CardO, C.StrokeO)
        local iI = SUI.R(1)
        SUI.DrawIcon("wallet", SUI.R(0.95), (h - iI) / 2, iI, C.Acc1)
        draw.SimpleText(self.sText, F("bodyb"), SUI.R(0.95) + iI + SUI.R(0.55), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    vMoney:Think()

    local vSearch = vTop:Add("SUI.Entry")
    vSearch:Dock(RIGHT)
    vSearch:SetWide(SUI.R(15))
    vSearch:SetIcon("search")
    vSearch:SetPlaceholder("Rechercher...")
    vSearch:SetVisible(false)
    function vTop:PerformLayout(w)
        -- place disponible pour le titre (à gauche des contrôles)
        local iX = w
        for _, v in ipairs({ vClose, vMoney, vSearch }) do
            if v:IsVisible() then iX = math.min(iX, v:GetX()) end
        end
        self.iTitleMax = iX
    end

    local vContent = vMain:Add("DPanel")
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.4), SUI.R(1.3), SUI.R(1.4), SUI.R(1.3))
    vContent:SetPaintBackground(false)
    function vContent:Paint() end

    function ctx.RenderContent(bAnim)
        vContent:Clear()
        local tTab = TabData(ctx.tState.sTab)
        local vPage = vContent:Add("DPanel")
        vPage:Dock(FILL)
        vPage:SetPaintBackground(false)
        function vPage:Paint() end
        if bAnim ~= false then
            vPage:SetAlpha(0)
            vPage:AlphaTo(255, 0.15)
        end
        if not tTab then return end
        local fnPage = Pages[tTab.id]
        if fnPage then
            fnPage(vPage, tTab.data or {}, ctx)
        else
            SUI.EmptyPanel(vPage, "star", tTab.name, "Rien à afficher."):Dock(FILL)
        end
    end

    function vSearch:OnChange(sValue)
        ctx.tState.sSearch = string.lower(sValue or "")
        ctx.RenderContent(false)
    end

    -- Compteur du casier dans la barre latérale
    local function UpdateWarnsCount()
        local tWarns = TabData("warns")
        if tWarns and IsValid(tTabButtons.warns) then
            local d = tWarns.data or {}
            tTabButtons.warns:SetCount(#(d.jails or {}) + #(d.bans or {}))
        end
    end

    -- Données fraîches sans changer d'onglet ni de filtre (casier reçu, etc.)
    function ctx.Refresh()
        if SF4.BuildPayload then tData = SF4.BuildPayload() end
        UpdateWarnsCount()
        ctx.RenderContent(false)
    end

    local function OpenTab(sId)
        -- Données fraîches à chaque onglet (comme RequestData côté HTML)
        if SF4.BuildPayload then tData = SF4.BuildPayload() end
        if not TabData(sId) and tData.tabs and tData.tabs[1] then sId = tData.tabs[1].id end

        local tState = ctx.tState
        tState.sTab, tState.sSearch, tState.sCatFilter, tState.sCasFilter = sId, "", nil, nil
        vSearch:SetValue("")
        vSearch:SetVisible((TABMETA[sId] or {}).search == true)
        vTop:InvalidateLayout()

        for sTabId, v in pairs(tTabButtons) do
            if IsValid(v) then v:SetActive(sTabId == sId) end
        end
        UpdateWarnsCount()
        ctx.RenderContent(true)
    end

    for _, t in ipairs(tData.tabs or {}) do
        local v = vTabs:Add("SUI.SideTab")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.75))
        v:DockMargin(0, 0, 0, SUI.R(0.35))
        v:SetLabel(t.name)
        v:SetIcon((TABMETA[t.id] or {}).icon or "star")
        v:SetIconURLs(t.iconOff, t.iconOn or t.iconOff)
        function v:DoClick()
            if ctx.tState.sTab ~= t.id then OpenTab(t.id) end
        end
        tTabButtons[t.id] = v
    end

    function vMenu:OnClose()
        if SF4.vMainMenu == self then SF4.vMainMenu = nil end
    end
    vMenu.ctx = ctx

    if tData.tabs and tData.tabs[1] then OpenTab(tData.tabs[1].id) end
end

-- Rafraîchit le F4 Lua ouvert (ex: casier reçu après l'ouverture)
function SF4:RefreshMainMenuLua()
    local vMenu = self.vMainMenu
    if not IsValid(vMenu) or not vMenu.bSUI or vMenu.bClosing or not vMenu.ctx then return end
    vMenu.ctx.Refresh()
end

