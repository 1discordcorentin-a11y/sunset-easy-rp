-- oink.industries
-- lua source: addons/sunseteasy_profiler/lua/sunseteasy_profiler/cl_menu_lua.lua
--[[
    SunsetEasyRP - Profiler serveur
    cl_menu_lua.lua : version Lua du panel (clients 32 bits)

    En 32 bits, le panel DHTML plein écran lance un navigateur Chromium qui
    épuise la mémoire du jeu -> crash. SProf:OpenMenu (cl_menu.lua) bascule
    ici quand SunsetUI.UseLua() est vrai (32 bits, ou "sunset_ui_lua 1"
    pour tester depuis un client 64 bits).

    Mêmes vues que le HTML : Par addon (clic -> détail hook par hook),
    Événements, Réseau, Client. Même protocole ("SProf:Action").
    Les données arrivent par cl_menu.lua, qui appelle sur le panel les
    équivalents du pont JS : SPUpdate, SPClientUpdate, SPState, SPExported.

    SunsetUI est résolu à l'ouverture (la lib peut se charger après ce
    fichier). Les textes sont préparés à la construction : rien n'est
    alloué dans les Paint.
]]--

SProf = SProf or {}

-- Mêmes valeurs que cl_menu.lua / sv_network.lua
local ACT_SYNC, ACT_START = 2, 3
local ACT_MEMOIRE = 5 -- recensement memoire du serveur (sv_memoire.lua)

local function sendAct(iAct, iArg)
    net.Start("SProf:Action")
        net.WriteUInt(iAct, 8)
        if iArg then net.WriteUInt(iArg, 16) end
    net.SendToServer()
end

local SUI, C -- résolus à l'ouverture du menu

-- ---------------------------------------------------------------------------
-- Polices (peu de combinaisons : partagées avec le reste du kit)
-- ---------------------------------------------------------------------------
local tFontDefs = {
    title  = { "Bold", 1.25 },
    h2     = { "Bold", 1.3 },
    brand  = { "Bold", 1 },
    name   = { "Bold", 0.9 },
    body   = { "Medium", 0.8 },
    small  = { "Medium", 0.68 },
    smallb = { "Bold", 0.68 },
    tiny   = { "Bold", 0.6 },
    stat   = { "Bold", 1.15 },
}
local tFonts = {}

local function F(sKey)
    local sFont = tFonts[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SunsetUI.Font(t[1], t[2])
    tFonts[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SProf:LuaFonts", function()
    tFonts = {}
end)

-- ---------------------------------------------------------------------------
-- Couleurs (pré-mélangées sur les cartes / la fenêtre, créées une fois)
-- ---------------------------------------------------------------------------
local cBlue     = Color(91, 140, 255)
local cPurple   = Color(176, 107, 255)
local cHintBg   = Color(22, 29, 57)       -- rgba(91,140,255,.08)
local cHintLine = Color(35, 50, 94)       -- rgba(91,140,255,.25)
local cBarBg    = Color(37, 40, 62)       -- rgba(255,255,255,.06) sur carte
local cTopBg    = Color(255, 255, 255, 4)
local cCapTrack = Color(255, 255, 255, 18)

-- Badges de type (même code couleur que le HTML)
local KIND = {
    hook  = { "HOOK",     Color(61, 42, 54), Color(255, 122, 72) },
    timer = { "TIMER",    Color(35, 45, 83), cBlue },
    net   = { "NET",      Color(27, 55, 67), Color(46, 230, 168) },
    ent   = { "ENTITÉ",   Color(48, 40, 83), cPurple },
    gm    = { "GAMEMODE", Color(61, 38, 59), Color(255, 93, 108) },
    cmd   = { "CMD",      Color(61, 54, 40), Color(255, 194, 75) },
    out   = { "HORS MESURE", Color(48, 40, 83), cPurple },
    -- Cause probable d'un gel (onglet Gels)
    zlua  = { "LUA",      Color(61, 38, 59), Color(255, 93, 108) },
    zgc   = { "GC",       Color(35, 45, 83), cBlue },
    zgcx  = { "GC",       Color(61, 38, 59), Color(255, 93, 108) }, -- passage du GC au-dessus du seuil
    zout  = { "HORS LUA", Color(48, 40, 83), cPurple },
}

-- Cause probable d'un gel. GC : la phase atomique du ramasse-miettes (le gel qui ne se
-- découpe pas) a eu lieu pendant ce tick ; son temps tombe sur l'appel qui tournait, d'où
-- le test en premier. LUA : le Lua en plus d'un tick normal (fLuaBase) couvre au moins la
-- moitié du dépassement (au-delà de fBase : budget du tick, ou image médiane). GC aussi :
-- le ramasse-miettes a fini un cycle. Sinon rien de mesurable côté Lua.
local function causeOf(f, fBase, fLuaBase)
    if f.atom then return "zgc" end
    local fMs, fLua = tonumber(f.ms) or 0, tonumber(f.lua) or 0
    local fExcess = math.max(fMs - (tonumber(fBase) or 0), 1)
    if fLua - (tonumber(fLuaBase) or 0) >= fExcess * 0.5 then return "zlua" end
    if f.gc then return "zgc" end
    return "zout"
end

-- ---------------------------------------------------------------------------
-- Formats (copie des fmtMs / fmtInt du JS)
-- ---------------------------------------------------------------------------
local function fmtMs(v)
    v = tonumber(v) or 0
    if v >= 10 then return string.format("%.1f", v) end
    if v >= 0.1 then return string.format("%.2f", v) end
    return string.format("%.3f", v)
end

local function fmtInt(v)
    local s = tostring(math.Round(tonumber(v) or 0))
    local sSign = ""
    if s:sub(1, 1) == "-" then sSign, s = "-", s:sub(2) end
    s = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    s = s:gsub("^ ", "")
    return sSign .. s
end

local function str(v, sDef)
    if v == nil then return sDef or "" end
    return tostring(v)
end

-- 300 -> "5 min", 15 -> "15s"
local function fmtDur(i)
    i = tonumber(i) or 0
    if i >= 60 and i % 60 == 0 then return (i / 60) .. " min" end
    return i .. "s"
end

-- secondes depuis le début de la capture -> "m:ss"
local function fmtT(t)
    t = math.floor(tonumber(t) or 0)
    return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

-- Infos en plus d'une entrée : appels lents, mémoire allouée, octets reçus
local function extraTxt(e)
    local s = ""
    local n20, n5 = tonumber(e.n20) or 0, tonumber(e.n5) or 0
    if n20 > 0 then
        s = s .. " · " .. fmtInt(n20) .. "× ≥ 20 ms"
    elseif n5 > 0 then
        s = s .. " · " .. fmtInt(n5) .. "× ≥ 5 ms"
    end
    if (tonumber(e.kbs) or 0) >= 1 then s = s .. " · alloc " .. fmtInt(e.kbs) .. " Ko/s" end
    if (tonumber(e.uds) or 0) >= 1 then s = s .. " · " .. fmtInt(e.uds) .. " Vector/s" end
    if e.kbIn ~= nil then s = s .. " · reçu " .. fmtInt(e.kbIn) .. " Ko" end
    return s
end

-- Largeur relative d'une barre (min 1 % comme le HTML)
local function barFrac(v, fTop)
    v, fTop = tonumber(v) or 0, tonumber(fTop) or 0
    if fTop <= 0 then return 0 end
    return math.Clamp(math.max(0.01, v / fTop), 0, 1)
end

-- ---------------------------------------------------------------------------
-- Blocs du contenu (ajoutés dockés en haut du défilement)
-- ---------------------------------------------------------------------------

-- Tuiles de stats : t = { libellé, valeur, suffixe ?, couleur ? }
local function addStats(vParent, tTiles, iCols)
    local vGrid = vParent:Add("SUI.Grid")
    vGrid:Dock(TOP)
    vGrid:DockMargin(0, 0, 0, SUI.R(1.1))
    vGrid:SetColumns(iCols)
    vGrid:SetGap(SUI.R(0.7))
    vGrid:SetItemHeight(SUI.R(3.4))

    for _, t in ipairs(tTiles) do
        local v = vGrid:Add("DPanel")
        local sK, sV, sEm, cV = SUI.Upper(t[1]), t[2], t[3], t[4] or C.Txt
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, C.CardO, C.StrokeO)
            local x = SUI.R(0.9)
            draw.SimpleText(SUI.Ellipsis(sK, F("tiny"), w - x * 2), F("tiny"), x, SUI.R(0.7), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local y = h - SUI.R(0.6)
            local tw = draw.SimpleText(sV, F("stat"), x, y, cV, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            if sEm then
                local iMax = w - x * 2 - tw - SUI.R(0.15)
                if iMax > SUI.R(1) then
                    draw.SimpleText(SUI.Ellipsis(sEm, F("smallb"), iMax), F("smallb"), x + tw + SUI.R(0.15), y - SUI.R(0.1), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                end
            end
        end
    end
    return vGrid
end

-- Encadré d'aide (icône info + texte enveloppé)
local function addHint(vParent, sText, bNoIcon)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1))
    v:SetTall(SUI.R(2.4))
    v:SetMouseInputEnabled(false)

    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F("small")
        self.iTx = bNoIcon and SUI.R(1) or SUI.R(2.7)
        self.tLines = SUI.Wrap(sText, sFont, w - self.iTx - SUI.R(1))
        self.iLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
        self.iTextH = #self.tLines * self.iLine
        local iH = math.max(SUI.R(2.4), self.iTextH + SUI.R(1.3))
        if h ~= iH then self:SetTall(iH) end
    end

    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, cHintBg, cHintLine)
        local tLines = self.tLines
        if not tLines then return end
        if not bNoIcon then
            local iI = SUI.R(1.1)
            SUI.DrawIcon("info", SUI.R(1), (h - iI) / 2, iI, cBlue)
        end
        local sFont = F("small")
        local y = math.floor((h - self.iTextH) / 2)
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], sFont, self.iTx, y + (i - 1) * self.iLine, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Titre de section (texte + filet)
local function addSect(vParent, sText)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, SUI.R(0.4), 0, SUI.R(0.7))
    v:SetTall(SUI.R(1.2))
    v:SetMouseInputEnabled(false)
    local s = SUI.Upper(sText)
    function v:Paint(w, h)
        local tw = draw.SimpleText(s, F("tiny"), 0, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x = tw + SUI.R(0.7)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(x, math.floor(h / 2), w - x, 1)
    end
    return v
end

--[[
    Ligne classée :
      t.sRank | t.sKind     rang (texte) ou badge de type
      t.sName, t.sSub       nom + sous-titre
      t.fBar                remplissage de la barre (0..1)
      t.sNum, t.sNumSub     valeurs à droite
      t.fnClick             ligne cliquable (chevron + survol)
]]
local function addRow(vParent, t)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.55))
    v:SetTall(SUI.R(3.5))
    v:SetCursor(t.fnClick and "hand" or "arrow")
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)

    local tKind = t.sKind and (KIND[t.sKind] or KIND.hook) or nil
    local fBar = t.fBar or 0
    local sName, sSub = str(t.sName), t.sSub
    local sNum, sNumSub = t.sNum or "", t.sNumSub or ""

    function v:DoClick()
        if not t.fnClick then return end
        SUI.Sound("click")
        t.fnClick()
    end

    function v:Paint(w, h)
        local r = SUI.R(0.9)
        local f = 0
        if t.fnClick then
            self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
            f = self.fHover
        end
        if f > 0.01 then
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Acc2, self.cTmp), 2)
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        end

        local cy = h / 2
        local x = SUI.R(1) + math.Round(SUI.R(0.2) * f)

        -- Rang ou badge
        if t.sRank then
            draw.SimpleText(t.sRank, F("name"), x + SUI.R(0.95), cy, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + SUI.R(1.9) + SUI.R(1)
        elseif tKind then
            local sF = F("tiny")
            local tw, th = SUI.TextSize(tKind[1], sF)
            local bw, bh = tw + SUI.R(1.1), th + SUI.R(0.5)
            draw.RoundedBox(SUI.R(0.45), x, math.Round(cy - bh / 2), bw, bh, tKind[2])
            draw.SimpleText(tKind[1], sF, x + bw / 2, cy, tKind[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + bw + SUI.R(1)
        end

        -- Chevron
        local iRight = w - SUI.R(1)
        if t.fnClick then
            local iC = SUI.R(1.1)
            SUI.DrawIcon("chevr", iRight - iC, cy - iC / 2, iC, C.Muted2)
            iRight = iRight - iC - SUI.R(1)
        end

        -- Valeurs
        local iNumsW = SUI.R(9.5)
        draw.SimpleText(sNum, F("name"), iRight, cy + SUI.R(0.05), C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sNumSub, F("small"), iNumsW + SUI.R(1)), F("small"), iRight, cy + SUI.R(0.15), C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        iRight = iRight - iNumsW - SUI.R(1)

        -- Barre
        local iBarW = math.min(SUI.R(16), math.max(SUI.R(4), iRight - x - SUI.R(8)))
        local iBarH = SUI.R(0.5)
        local iBarX = iRight - iBarW
        local iBarY = math.Round(cy - iBarH / 2)
        local rb = math.floor(iBarH / 2)
        draw.RoundedBox(rb, iBarX, iBarY, iBarW, iBarH, cBarBg)
        if fBar > 0 then
            draw.RoundedBox(rb, iBarX, iBarY, math.max(iBarH, math.Round(iBarW * fBar)), iBarH, C.Acc2)
        end
        iRight = iBarX - SUI.R(1)

        -- Nom + sous-titre
        local iInfoW = iRight - x
        if sSub then
            draw.SimpleText(SUI.Ellipsis(sName, F("name"), iInfoW), F("name"), x, cy + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(SUI.Ellipsis(sSub, F("small"), iInfoW), F("small"), x, cy + SUI.R(0.15), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        else
            draw.SimpleText(SUI.Ellipsis(sName, F("name"), iInfoW), F("name"), x, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return true
    end
    return v
end

-- Chronologie : une barre par seconde (pire tick ou image), rouge au-dessus du seuil,
-- jaune si le ramasse-miettes a fait sa phase atomique dans la seconde
local function addChart(vParent, F)
    local tTl, fThr = F.tl, tonumber(F.thr) or 0
    if not istable(tTl) or #tTl == 0 then return end
    local iAtom
    for i, sCol in ipairs(istable(F.tlCols) and F.tlCols or {}) do
        if sCol == "gcAtom" then iAtom = i end
    end
    local fTop = fThr * 2
    for _, r in ipairs(tTl) do fTop = math.max(fTop, tonumber(r[2]) or 0) end
    if fTop <= 0 then return end

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1))
    v:SetTall(SUI.R(6.5))
    v:SetMouseInputEnabled(false)
    local cBar = Color(91, 140, 255, 140)
    local n = #tTl

    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, C.CardO, C.StrokeO)
        local iPad = SUI.R(0.6)
        local iW, iH = w - iPad * 2, h - iPad * 2
        local fStep = iW / n
        local iBarW = math.max(1, math.floor(fStep) - (fStep >= 3 and 1 or 0))
        for i = 1, n do
            local fV = tonumber(tTl[i][2]) or 0
            local iBh = math.max(1, math.Round(fV / fTop * iH))
            local bGC = iAtom and (tonumber(tTl[i][iAtom]) or 0) > 0
            surface.SetDrawColor(bGC and C.Gold or (fV >= fThr and C.Red or cBar))
            surface.DrawRect(math.floor(iPad + (i - 1) * fStep), iPad + iH - iBh, iBarW, iBh)
        end
    end
    return v
end

-- État vide : pastille dégradée + titre + texte + bouton
local function addEmpty(vParent, sIcon, sTitle, sText, sBtn, fnBtn)
    local v = vParent:Add("DPanel")
    v:Dock(FILL)

    local vBtn = v:Add("SUI.Button")
    vBtn:SetStyle("accent")
    vBtn:SetLabel(SUI.Upper(sBtn))
    vBtn:SetTall(SUI.R(2.6))
    vBtn:SetWide(vBtn:GetContentWide() + SUI.R(1.4))
    function vBtn:DoClick() fnBtn() end

    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F("body")
        self.tLines = SUI.Wrap(sText, sFont, math.min(SUI.R(30), w - SUI.R(2)))
        self.iLine = math.Round(draw.GetFontHeight(sFont) * 1.6)
        local iTotal = SUI.R(5) + SUI.R(1) + draw.GetFontHeight(F("h2")) + SUI.R(0.8)
            + #self.tLines * self.iLine + SUI.R(1.2) + vBtn:GetTall()
        self.iY = math.floor((h - iTotal) / 2)
        vBtn:SetPos(math.floor((w - vBtn:GetWide()) / 2), self.iY + iTotal - vBtn:GetTall())
    end

    function v:Paint(w)
        local tLines = self.tLines
        if not tLines then return end
        local y = self.iY
        local iBox = SUI.R(5)
        SUI.Accent(SUI.R(1.4), math.floor((w - iBox) / 2), y, iBox, iBox)
        SUI.DrawIconC(sIcon, w / 2, y + iBox / 2, SUI.R(2.4), C.White)
        y = y + iBox + SUI.R(1)
        draw.SimpleText(sTitle, F("h2"), w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + draw.GetFontHeight(F("h2")) + SUI.R(0.8)
        local sFont = F("body")
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], sFont, w / 2, y + (i - 1) * self.iLine, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------------------
function SProf:OpenMenuLua()
    if IsValid(self.vFrame) then return end
    SUI = SunsetUI
    C = SUI.Col

    local tDurs = (SProf.Config and SProf.Config.Durations) or { 5, 15, 30, 60 }
    local iMaxDur = (SProf.Config and SProf.Config.MaxDuration) or 300
    -- fsel = { side = "sv" | "cl", i = rang du gel } (onglet Gels)
    local st = { view = "addons", sel = nil, csel = nil, fsel = nil, dur = 15 }
    if not table.HasValue(tDurs, st.dur) then st.dur = tDurs[math.min(2, #tDurs)] or 15 end

    local DATA, CDATA = nil, nil
    local CAP = { run = false, pct = 0, fShown = 0, sTxt = "En attente" }

    local vMenu, vWin = SUI.CreateMenu({ w = 74, h = 47, bCloseOnDim = false })
    self.vFrame = vMenu
    self.vLua = vMenu

    -- Échap / fermeture du SUI.Menu -> même chemin que le bouton Fermer
    function vMenu:OnClose()
        if SProf.vLua == self then SProf:CloseMenu() end
    end
    function vMenu:OnRemoved()
        if SProf.vLua == self then
            SProf.vLua = nil
            SProf.vFrame = nil
            sendAct(4) -- ACT_CLOSE
        end
    end

    local function startCapture()
        if CAP.run then return end
        sendAct(ACT_START, math.Clamp(math.floor(tonumber(st.dur) or 15), 2, iMaxDur))
    end

    local function startClientCapture()
        SProf:StartClientProfiling(math.Clamp(math.floor(tonumber(st.dur) or 15), 2, iMaxDur))
    end

    -- =====================================================================
    -- Barre latérale
    -- =====================================================================
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(16.5))
    local iPad = SUI.R(1.2)
    vSide:DockPadding(iPad, iPad, iPad, iPad)
    function vSide:Paint(w, h)
        local r = math.max(vWin.iRadius - 1, 0)
        draw.RoundedBoxEx(r, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    -- Logo
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(4.1))
    function vBrand:Paint(w, h)
        local iL = SUI.R(2.9)
        local x, y = SUI.R(0.2), SUI.R(0.2)
        SUI.Accent(SUI.R(0.85), x, y, iL, iL)
        SUI.DrawIconC("activity", x + iL / 2, y + iL / 2, SUI.R(1.5), C.White)
        local tx = x + iL + SUI.R(0.7)
        draw.SimpleText("PROFILER", F("brand"), tx, y + iL / 2 + SUI.R(0.1), C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("SUNSET GAMES", F("tiny"), tx, y + iL / 2 + SUI.R(0.1), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Onglets
    local tTabs = {}
    local tTabDefs = {
        { "addons", "Par addon", "grid" },
        { "freeze", "Gels", "zap" },
        { "events", "Événements", "activity" },
        { "net", "Réseau", "send" },
        { "client", "Client", "user" },
    }
    for i, d in ipairs(tTabDefs) do
        local vTab = vSide:Add("SUI.SideTab")
        vTab:Dock(TOP)
        vTab:DockMargin(0, i == 1 and SUI.R(1.1) or SUI.R(0.35), 0, 0)
        vTab:SetTall(SUI.R(2.6))
        vTab:SetLabel(SUI.Upper(d[2]))
        vTab:SetIcon(d[3])
        vTab:SetFontSize(0.8)
        vTab.sView = d[1]
        function vTab:DoClick()
            st.view = self.sView
            st.sel, st.csel, st.fsel = nil, nil, nil
            vMenu:Render()
        end
        tTabs[#tTabs + 1] = vTab
    end

    -- Bloc capture (bas de la barre)
    local vCap = vSide:Add("DPanel")
    vCap:Dock(BOTTOM)
    vCap:DockPadding(0, SUI.R(1), 0, 0)
    function vCap:Paint(w)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, 0, w, 1)
    end
    function vCap:PerformLayout()
        self:SizeToChildren(false, true)
    end

    local vDurLab = vCap:Add("DPanel")
    vDurLab:Dock(TOP)
    vDurLab:SetTall(SUI.R(1))
    local sDurLab = SUI.Upper("Durée d'analyse")
    function vDurLab:Paint(w, h)
        draw.SimpleText(sDurLab, F("tiny"), 0, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vDurs = vCap:Add("SUI.Grid")
    vDurs:Dock(TOP)
    vDurs:DockMargin(0, SUI.R(0.6), 0, 0)
    vDurs:SetColumns(math.min(#tDurs, 4))
    vDurs:SetGap(SUI.R(0.4))
    vDurs:SetItemHeight(SUI.R(1.9))
    local tDurChips = {}
    for _, iDur in ipairs(tDurs) do
        local vChip = vDurs:Add("SUI.Chip")
        vChip:SetData(fmtDur(iDur))
        vChip:SetActive(iDur == st.dur)
        vChip.iDur = iDur
        function vChip:DoClick()
            st.dur = self.iDur
            for _, vC in ipairs(tDurChips) do vC:SetActive(vC == self) end
            -- les boutons des états vides affichent la durée
            if not DATA or (st.view == "client" and not CDATA) then vMenu:Render() end
        end
        tDurChips[#tDurChips + 1] = vChip
    end

    local vGo = vCap:Add("SUI.Button")
    vGo:Dock(TOP)
    vGo:DockMargin(0, SUI.R(0.6), 0, 0)
    vGo:SetTall(SUI.R(2.5))
    vGo:SetStyle("accent")
    vGo:SetIcon("play")
    vGo:SetFontSize(0.8)
    vGo:SetLabel(SUI.Upper("Analyser serveur"))
    function vGo:DoClick() startCapture() end

    local vGoC = vCap:Add("SUI.Button")
    vGoC:Dock(TOP)
    vGoC:DockMargin(0, SUI.R(0.6), 0, 0)
    vGoC:SetTall(SUI.R(2.5))
    vGoC:SetStyle("success")
    vGoC:SetIcon("user")
    vGoC:SetFontSize(0.8)
    vGoC:SetLabel(SUI.Upper("Analyser client"))
    function vGoC:DoClick() startClientCapture() end

    -- État de la capture (point + texte + barre de progression)
    local vState = vCap:Add("DPanel")
    vState:Dock(TOP)
    vState:DockMargin(0, SUI.R(0.6), 0, 0)
    vState:SetTall(SUI.R(3))
    function vState:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, C.CardO, C.StrokeO)
        local x = SUI.R(0.9)
        local cy = CAP.run and SUI.R(1.1) or h / 2
        local iDot = SUI.R(0.28)
        local cDot = C.Muted2
        if CAP.run then
            cDot = SUI.Alpha(C.Red, (math.sin(RealTime() * 6) > 0) and 255 or 90)
        end
        SUI.Disc(x + iDot, cy, iDot, cDot)
        draw.SimpleText(SUI.Ellipsis(CAP.sTxt, F("smallb"), w - x * 2 - SUI.R(1)), F("smallb"), x + iDot * 2 + SUI.R(0.5), cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if CAP.run then
            CAP.fShown = SUI.Approach(CAP.fShown, CAP.pct, 6)
            local iBarH = SUI.R(0.45)
            local iBarY = h - SUI.R(0.8) - iBarH
            local iBarW = w - x * 2
            draw.RoundedBox(math.floor(iBarH / 2), x, iBarY, iBarW, iBarH, cCapTrack)
            local iFill = math.Round(iBarW * math.Clamp(CAP.fShown, 0, 1))
            if iFill >= iBarH then SUI.Accent(math.floor(iBarH / 2), x, iBarY, iFill, iBarH) end
        end
    end

    -- Autres analyses : memoire Lua du serveur, entites recues par ce client.
    -- Le panel se ferme pour laisser voir le chat (progression et resultat),
    -- le rapport JSON s'enregistre tout seul.
    local vMore = vCap:Add("SUI.Grid")
    vMore:Dock(TOP)
    vMore:DockMargin(0, SUI.R(0.6), 0, 0)
    vMore:SetColumns(2)
    vMore:SetGap(SUI.R(0.4))
    vMore:SetItemHeight(SUI.R(2.2))

    local vMem = vMore:Add("SUI.Button")
    vMem:SetStyle("ghost")
    vMem:SetIcon("search")
    vMem:SetFontSize(0.7)
    vMem:SetLabel(SUI.Upper("Mémoire"))
    function vMem:DoClick()
        SProf:CloseMenu()
        sendAct(ACT_MEMOIRE)
    end

    local vEnt = vMore:Add("SUI.Button")
    vEnt:SetStyle("ghost")
    vEnt:SetIcon("activity")
    vEnt:SetFontSize(0.7)
    vEnt:SetLabel(SUI.Upper("Entités"))
    function vEnt:DoClick()
        SProf:CloseMenu()
        if SProf.StartEntNet then SProf.StartEntNet(60) end
    end

    -- Memoire Lua de CE jeu (cl_menu.lua) : photo, ou comparaison a N minutes
    -- d'ecart (duree choisie au-dessus, 1 min minimum). Re-clic : arret.
    local vMemCl = vMore:Add("SUI.Button")
    vMemCl:SetStyle("ghost")
    vMemCl:SetIcon("user")
    vMemCl:SetFontSize(0.7)
    vMemCl:SetLabel(SUI.Upper("Mém. jeu"))
    function vMemCl:DoClick()
        SProf:CloseMenu()
        if SProf.MemoireJeu then SProf.MemoireJeu("photo") end
    end

    local vFuite = vMore:Add("SUI.Button")
    vFuite:SetStyle("ghost")
    vFuite:SetIcon("refresh")
    vFuite:SetFontSize(0.7)
    vFuite:SetLabel(SUI.Upper("Fuite jeu"))
    function vFuite:DoClick()
        SProf:CloseMenu()
        if SProf.MemoireJeu then SProf.MemoireJeu("comparer", (tonumber(st.dur) or 300) / 60) end
    end

    local vExp = vCap:Add("SUI.Button")
    vExp:Dock(TOP)
    vExp:DockMargin(0, SUI.R(0.6), 0, 0)
    vExp:SetTall(SUI.R(2.4))
    vExp:SetStyle("ghost")
    vExp:SetIcon("download")
    vExp:SetFontSize(0.8)
    vExp:SetLabel(SUI.Upper("Exporter"))
    vExp:SetEnabled(false)
    function vExp:DoClick()
        if not DATA and not CDATA then return end
        SProf:ExportReport()
    end
    function vExp:Think()
        if self.fRevert and RealTime() > self.fRevert then
            self.fRevert = nil
            self:SetLabel(SUI.Upper("Exporter"))
            self:SetIcon("download")
            self:SetStyle("ghost")
        end
    end

    local vClose = vCap:Add("SUI.Button")
    vClose:Dock(TOP)
    vClose:DockMargin(0, SUI.R(0.6), 0, 0)
    vClose:SetTall(SUI.R(2.4))
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetFontSize(0.8)
    vClose:SetLabel(SUI.Upper("Fermer"))
    function vClose:DoClick() SProf:CloseMenu() end

    -- =====================================================================
    -- Zone principale : barre du haut + contenu
    -- =====================================================================
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(SUI.R(4.6))
    vMenu.sTitle, vMenu.sSub = SUI.Upper("Par addon"), ""

    local vBack = vTop:Add("SUI.Button")
    vBack:SetStyle("icon")
    vBack:SetIcon("chevl")
    vBack:SetSize(SUI.R(2.3), SUI.R(2.3))
    vBack:SetVisible(false)
    function vBack:DoClick()
        st.sel, st.csel, st.fsel = nil, nil, nil
        vMenu:Render()
    end

    function vTop:PerformLayout(w, h)
        vBack:SetPos(SUI.R(1.5), math.floor((h - vBack:GetTall()) / 2))
    end
    function vTop:Paint(w, h)
        surface.SetDrawColor(cTopBg)
        surface.DrawRect(0, 1, w - 1, h - 1)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
        local x = SUI.R(1.5)
        if vBack:IsVisible() then x = x + vBack:GetWide() + SUI.R(1) end
        local iSubW = 0
        if vMenu.sSub ~= "" then
            iSubW = draw.SimpleText(vMenu.sSub, F("smallb"), w - SUI.R(1.5), h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText(SUI.Ellipsis(vMenu.sTitle, F("title"), w - x - SUI.R(2.5) - iSubW), F("title"), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.5), SUI.R(1.2), SUI.R(1), SUI.R(1.2))

    local vScroll = vContent:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    local vEmpty

    local function clear()
        vScroll:Clear()
        if IsValid(vEmpty) then vEmpty:Remove() end
        vEmpty = nil
        vScroll:SetVisible(true)
        vScroll:GetVBar():SetScroll(0)
    end

    local function showEmpty(sIcon, sTitle, sText, sBtn, fnBtn)
        vScroll:SetVisible(false)
        vEmpty = addEmpty(vContent, sIcon, sTitle, sText, sBtn, fnBtn)
    end

    -- =====================================================================
    -- Vues (portage des render* du JS)
    -- =====================================================================
    local function statsServer()
        local m = DATA.meta
        local fTick = tonumber(m.tickMs) or 0
        -- luaTop (v2) : temps Lua réel ; luaTick compte deux fois les hooks imbriqués
        local fLua = tonumber(m.luaTop or m.luaTick) or 0
        local fFrame = tonumber(m.frameAvg) or 0
        local cLua = (fLua > fTick * 0.6) and C.Red or ((fLua > fTick * 0.3) and C.Gold or C.Green)
        local cFr = (fFrame > fTick * 1.05) and C.Red or C.Green
        addStats(vScroll, {
            { "Lua / tick", fmtMs(fLua), "ms", cLua },
            { "Frame moyen", fmtMs(fFrame), "ms", cFr },
            { "Pic frame", fmtMs(m.frameMax), "ms" },
            { "Budget tick", fmtMs(fTick), "ms · " .. str(m.tickrate, "0") .. " tick/s" },
            { "Capture", str(m.dur, "0"), "s · " .. fmtInt(m.ticks) .. " ticks" },
            { "Joueurs", str(m.players, "0") },
        }, 6)
    end

    local function addonRows(tList, sUnit, sPctLabel, fnSel)
        local fTop = tList[1] and tList[1].ms or 0
        for i, a in ipairs(tList) do
            local n = tonumber(a.n) or 0
            addRow(vScroll, {
                sRank = tostring(i),
                sName = str(a.name),
                sSub = n .. " source" .. (n > 1 and "s" or "") .. " · " .. fmtInt(a.calls) .. " appels",
                fBar = barFrac(a.ms, fTop),
                sNum = fmtMs(a.ms) .. " " .. sUnit,
                sNumSub = str(a.pct, "0") .. "% " .. sPctLabel,
                fnClick = function() fnSel(i) end,
            })
        end
    end

    local function entryRows(tList, sUnit)
        local fTop = tList[1] and tList[1].ms or 0
        for _, e in ipairs(tList) do
            local sDetail = str(e.detail)
            addRow(vScroll, {
                sKind = str(e.kind, "hook"),
                sName = str(e.label),
                sSub = (sDetail ~= "" and (sDetail .. " · ") or "") .. str(e.src) .. extraTxt(e),
                fBar = barFrac(e.ms, fTop),
                sNum = fmtMs(e.ms) .. " " .. sUnit,
                sNumSub = fmtInt(e.calls) .. " appels · moy " .. fmtMs(e.avg) .. " · max " .. fmtMs(e.max) .. " ms",
            })
        end
    end

    local function renderAddons()
        statsServer()
        addHint(vScroll, "ms/tick = coût Lua moyen par tick serveur. Clique sur un addon pour voir le détail hook par hook.")
        addonRows(DATA.addons or {}, "ms/tick", "du Lua", function(i)
            st.sel = i
            vMenu:Render()
        end)
    end

    local function renderDetail(a)
        addHint(vScroll, str(a.name) .. " · " .. fmtMs(a.ms) .. " ms/tick (" .. str(a.pct, "0")
            .. "% du Lua mesuré). \"max\" = le pire appel de la capture (pic de lag).")
        entryRows(a.entries or {}, "ms/tick")
    end

    local function renderEvents()
        statsServer()
        addHint(vScroll, "Coût total de chaque événement (tous addons + gamemode confondus).")
        local tList = DATA.events or {}
        local fTop = tList[1] and tList[1].ms or 0
        for i, e in ipairs(tList) do
            addRow(vScroll, {
                sRank = tostring(i),
                sName = str(e.name),
                sSub = fmtInt(e.calls) .. " appels · pic " .. fmtMs(e.max) .. " ms",
                fBar = barFrac(e.ms, fTop),
                sNum = fmtMs(e.ms) .. " ms/tick",
                sNumSub = str(e.pct, "0") .. "% du Lua",
            })
        end
    end

    local function renderNet()
        local n = DATA.net
        if not istable(n) then
            addHint(vScroll, "Ce rapport vient d'une version précédente du profiler : relance une analyse serveur pour obtenir les données réseau.")
            return
        end

        local tMsgs = n.msgs or {}
        local fKbs, iMsg = 0, 0
        for _, msg in ipairs(tMsgs) do
            fKbs = fKbs + (tonumber(msg.kbs) or 0)
            iMsg = iMsg + (tonumber(msg.count) or 0)
        end
        local iEnt, iEntMax = tonumber(n.entTotal) or 0, tonumber(n.entMax) or 0
        local iEntPct = iEntMax > 0 and math.Round(iEnt / iEntMax * 100) or 0
        local cEnt = (iEntPct > 75) and C.Red or ((iEntPct > 50) and C.Gold or C.Green)

        addStats(vScroll, {
            { "Entités serveur", fmtInt(iEnt), "/ " .. fmtInt(iEntMax) .. " (" .. iEntPct .. "%)", cEnt },
            { "Débit sortant Lua", string.format("%.1f", fKbs), "Ko/s" },
            { "Messages envoyés", fmtInt(iMsg), "en " .. str(DATA.meta.dur, "0") .. "s" },
            { "Joueurs", str(DATA.meta.players, "0") },
        }, 4)
        addHint(vScroll, "Trafic net.* mesuré côté Lua (les snapshots moteur, positions et entités, s'y ajoutent). Ko = octets réellement envoyés (taille x destinataires).")

        addSect(vScroll, "Messages sortants")
        local fTop = tMsgs[1] and tMsgs[1].kb or 0
        for _, msg in ipairs(tMsgs) do
            addRow(vScroll, {
                sKind = "net",
                sName = str(msg.name),
                sSub = str(msg.addon) .. " · " .. str(msg.src) .. " · " .. fmtInt(msg.count) .. " envois",
                fBar = barFrac(msg.kb, fTop),
                sNum = string.format("%.2f", tonumber(msg.kbs) or 0) .. " Ko/s",
                sNumSub = fmtInt(msg.kb) .. " Ko · moy " .. fmtInt(msg.avg) .. " o · max " .. fmtInt(msg.max) .. " o",
            })
        end
        if #tMsgs == 0 then addHint(vScroll, "Aucun message net.* envoyé pendant la capture.", true) end

        local tIn = n.msgsIn or {}
        if #tIn > 0 then
            addSect(vScroll, "Messages reçus (joueurs → serveur)")
            local fTopI = tIn[1].calls or 0
            for _, r in ipairs(tIn) do
                addRow(vScroll, {
                    sKind = "net",
                    sName = str(r.label),
                    sSub = str(r.addon) .. " · " .. str(r.src) .. (r.top and (" · surtout " .. str(r.top) .. " (" .. fmtInt(r.topN) .. ")") or ""),
                    fBar = barFrac(r.calls, fTopI),
                    sNum = fmtInt(r.calls) .. " reçus",
                    sNumSub = fmtMs(r.ms) .. " ms/tick · " .. fmtInt(r.kbIn) .. " Ko · max " .. fmtMs(r.max) .. " ms",
                })
            end
        end

        addSect(vScroll, "Entités par classe")
        local tCls = n.classes or {}
        local fTopC = tCls[1] and tCls[1].n or 0
        for i, cl in ipairs(tCls) do
            addRow(vScroll, {
                sRank = tostring(i),
                sName = str(cl.name),
                fBar = barFrac(cl.n, fTopC),
                sNum = fmtInt(cl.n),
                sNumSub = "entités",
            })
        end

        local tChurn = n.churn or {}
        if #tChurn > 0 then
            addSect(vScroll, "Entités créées / supprimées pendant la capture")
            local fTopH = (tonumber(tChurn[1].add) or 0) + (tonumber(tChurn[1].del) or 0)
            for i, q in ipairs(tChurn) do
                local iAdd, iDel = tonumber(q.add) or 0, tonumber(q.del) or 0
                addRow(vScroll, {
                    sRank = tostring(i),
                    sName = str(q.name),
                    fBar = barFrac(iAdd + iDel, fTopH),
                    sNum = "+" .. fmtInt(iAdd) .. " / −" .. fmtInt(iDel),
                    sNumSub = "créées / supprimées",
                })
            end
        end
    end

    -- =====================================================================
    -- Gels (journal des ticks / images lents)
    -- =====================================================================
    local function selFreeze()
        if not st.fsel then return nil end
        local F = (st.fsel.side == "cl") and (CDATA and CDATA.freezes) or (DATA and DATA.freezes)
        local f = istable(F) and (F.list or {})[st.fsel.i]
        if not f then return nil end
        return F, f
    end

    local function gcTiles(g)
        g = g or {}
        local tCyc
        if g.atomN ~= nil then
            tCyc = { "Passages GC", fmtInt(g.atomN), (tonumber(g.atomN) or 0) > 0 and ("pire " .. fmtMs(g.atomMax) .. " ms") or nil }
        else
            tCyc = (tonumber(g.cycles) or -1) >= 0
                and { "Ramasse-miettes", fmtInt(g.cycles), str(g.perMin, "0") .. " cycles/min" }
                or { "Ramasse-miettes", "n/d" }
        end
        local tAl = g.alloc and { "Alloc Lua", fmtMs(g.allocMBs), "Mo/s · " .. str(g.heap1, "0") .. " Mo" }
            or { "Alloc Lua", "off" }
        return tCyc, tAl
    end

    -- Appel pendant lequel la phase atomique du GC a eu lieu (nil : hors des gros appels)
    local function gcCall(f)
        for _, k in ipairs(f.calls or {}) do
            if k.g then return k end
        end
    end

    -- SUNSET PERF 30/10/2026 : contexte moteur d'une image lente (client, f.ctx ; voir ctxImage, cl_menu.lua)
    local function ctxTxt(f)
        local x = f.ctx
        if not istable(x) then return "" end
        local function n(v) return tonumber(v) or 0 end
        local function pl(i, s1, sN) return i > 1 and sN or s1 end
        local t = ""
        if x.veh then t = t .. " · en véhicule " .. str(x.kmh, "0") .. " km/h" end
        if n(x.mdl) > 0 then t = t .. " · " .. x.mdl .. pl(n(x.mdl), " modèle jamais vu", " modèles jamais vus") end
        if n(x.snd) > 0 then t = t .. " · " .. x.snd .. pl(n(x.snd), " son jamais joué", " sons jamais joués") end
        if n(x.pvs) > 0 then t = t .. " · " .. x.pvs .. pl(n(x.pvs), " entrée en vue", " entrées en vue") end
        if n(x.ec) > 0 then t = t .. " · " .. x.ec .. pl(n(x.ec), " créée", " créées") end
        return t
    end

    local function freezeRows(F, sSide, sUnit)
        local tList = F.list or {}
        local fTop = tList[1] and tList[1].ms or 0
        local fBase = (sSide == "cl") and (F.p and F.p.p50 or 0) or (DATA and DATA.meta.tickMs or 0)
        local fLuaBase = F.luaP and F.luaP.p50 or 0
        for i, f in ipairs(tList) do
            local c0 = (f.calls or {})[1]
            local sKind = causeOf(f, fBase, fLuaBase)
            local sName
            if f.atom then
                local kG = gcCall(f)
                local sD = kG and str(kG.d) or ""
                sName = "Ramasse-miettes (phase atomique)" .. (kG and (" · pendant " .. str(kG.l) .. (sD ~= "" and (" · " .. sD) or "")) or "")
            elseif c0 then
                sName = str(c0.l) .. ((c0.d and c0.d ~= "") and (" · " .. str(c0.d)) or "") .. " (" .. fmtMs(c0.ms) .. " ms)"
            elseif sKind == "zgc" then
                sName = "Ramasse-miettes Lua"
            else
                sName = "Aucun appel Lua de plus de " .. fmtMs(F.bigMs) .. " ms"
            end
            local sSub = "à " .. fmtT(f.t) .. " · Lua " .. fmtMs(f.lua) .. " ms sur " .. fmtMs(f.ms) .. " ms"
            if (tonumber(f.nb) or 0) > 1 then sSub = sSub .. " · " .. f.nb .. " gros appels" end
            if f.atom then
                sSub = sSub .. " · mémoire " .. str(f.heap, "0") .. " Mo"
            elseif f.gc then
                sSub = sSub .. " · fin de cycle GC"
            end
            if f.join then sSub = sSub .. " · arrivée d'un joueur" end
            if f.leave then sSub = sSub .. " · départ d'un joueur" end
            sSub = sSub .. ctxTxt(f)
            addRow(vScroll, {
                sKind = sKind,
                sName = sName,
                sSub = sSub,
                fBar = barFrac(f.ms, fTop),
                sNum = fmtMs(f.ms) .. " ms",
                sNumSub = sUnit .. (f.ply and (" · " .. f.ply .. " joueurs") or ""),
                fnClick = function()
                    st.fsel = { side = sSide, i = i }
                    vMenu:Render()
                end,
            })
        end
        if #tList == 0 then addHint(vScroll, "Aucun gel au-dessus du seuil pendant la capture.", true) end
    end

    local function histRows(tHist)
        local fTop = 0
        for _, b in ipairs(tHist or {}) do fTop = math.max(fTop, tonumber(b.n) or 0) end
        for _, b in ipairs(tHist or {}) do
            addRow(vScroll, {
                sName = str(b.label),
                fBar = barFrac(b.n, fTop),
                sNum = fmtInt(b.n),
                sNumSub = str(b.pct, "0") .. " %",
            })
        end
    end

    -- sMode : "max" (pire appel), "alloc" (Ko/s alloues) ou "ud" (Vector / Angle crees par s)
    local function topRows(tList, sMode)
        tList = tList or {}
        local function val(e)
            if sMode == "alloc" then return e.kbs end
            if sMode == "ud" then return e.uds end
            return e.max
        end
        local fTop = tList[1] and val(tList[1]) or 0
        for _, e in ipairs(tList) do
            local sDetail = str(e.detail)
            local sNum, sNumSub
            if sMode == "alloc" then
                sNum = fmtInt(e.kbs) .. " Ko/s"
                sNumSub = fmtInt(e.calls) .. " appels" .. (((tonumber(e.gcIn) or 0) > 0) and (" · GC pendant " .. fmtInt(e.gcIn)) or "")
            elseif sMode == "ud" then
                sNum = fmtInt(e.uds) .. " /s"
                sNumSub = ((tonumber(e.calls) or 0) > 0) and (fmtInt(e.calls) .. " appels · alloc " .. fmtInt(e.kbs) .. " Ko/s") or "Vector / Angle"
            else
                sNum = fmtMs(e.max) .. " ms"
                sNumSub = fmtInt(e.calls) .. " appels · " .. fmtInt(e.n20) .. "× ≥ 20 · " .. fmtInt(e.n5) .. "× ≥ 5 ms"
            end
            addRow(vScroll, {
                sKind = str(e.kind, "hook"),
                sName = str(e.label),
                sSub = str(e.addon) .. " · " .. (sDetail ~= "" and (sDetail .. " · ") or "") .. str(e.src),
                fBar = barFrac(val(e), fTop),
                sNum = sNum,
                sNumSub = sNumSub,
            })
        end
    end

    -- Ramasse-miettes : chaque phase atomique (le gel incompressible du GC) de la capture
    local function gcSect(F, bSv)
        local g = F.gc or {}
        if g.atomN == nil then return end
        local tAt = g.atoms or {}
        local sU = bSv and "tick" or "image"
        local fThr = tonumber(F.thr) or 0
        addSect(vScroll, "Ramasse-miettes · phase atomique (" .. fmtInt(g.atomN) .. ")")
        addStats(vScroll, {
            { "Passages", fmtInt(g.atomN), g.atomEvery and ("toutes les " .. fmtMs(g.atomEvery) .. " s") or nil },
            { "Pire " .. sU .. " GC", fmtMs(g.atomMax), "ms", (tonumber(g.atomMax) or 0) >= fThr and C.Red or C.Green },
            { sU .. " GC moyen", fmtMs(g.atomAvg), "ms" },
            { "Mémoire au sommet", fmtMs(g.atomHeap), "Mo" },
            g.uds and { "Vector / Angle", fmtInt(g.uds), "créés /s" } or { "Cycles finis", fmtInt(g.cycles), str(g.perMin, "0") .. " /min" },
            { "Réglage GC", g.pause and str(g.pause) or "n/d", g.stepmul and ("pause · stepmul " .. str(g.stepmul)) or "pause" },
        }, 6)
        addHint(vScroll, "La phase atomique est la seule étape du ramasse-miettes qui ne se découpe pas : le " .. sU .. " est figé le temps qu'elle finisse. "
            .. "Son temps tombe sur l'appel qui tournait à ce moment-là (souvent une fonction anodine), pas sur son code. "
            .. "Elle dure d'autant plus longtemps que des Vector / Angle ont été créés depuis le passage précédent (voir plus bas).")
        if #tAt == 0 then
            addHint(vScroll, "Aucune phase atomique pendant la capture.", true)
            return
        end
        local fTop = 0
        for _, a in ipairs(tAt) do fTop = math.max(fTop, tonumber(a.ms) or 0) end
        for i = 1, math.min(#tAt, 60) do
            local a = tAt[i]
            local sD = str(a.d)
            addRow(vScroll, {
                sKind = (tonumber(a.ms) or 0) >= fThr and "zgcx" or "zgc",
                sName = a.l and ("pendant " .. str(a.l) .. (sD ~= "" and (" · " .. sD) or "")) or "hors des appels Lua mesurés",
                sSub = "à " .. fmtT(a.t) .. " · mémoire " .. str(a.heap, "0") .. " Mo"
                    .. (a.cms and (" · cet appel " .. fmtMs(a.cms) .. " ms") or "") .. (a.a and (" · " .. str(a.a)) or ""),
                fBar = barFrac(a.ms, fTop),
                sNum = fmtMs(a.ms) .. " ms",
                sNumSub = sU .. (a.ply and (" · " .. a.ply .. " joueurs") or ""),
            })
        end
        if #tAt > 60 then addHint(vScroll, (#tAt - 60) .. " autres passages dans le rapport exporté.", true) end
    end

    -- Vector / Angle crees : par fonction mesuree, et par fonction C qui les cree
    local function udSect(F)
        if istable(F.udTop) and #F.udTop > 0 then
            addSect(vScroll, "Vector / Angle créés (ce qui allonge la phase atomique du GC)")
            addHint(vScroll, "Chaque création est comptée sur l'appel mesuré le plus interne qui tournait. Un addon qui a mis la fonction en local avant la capture "
                .. "(local Vector = Vector) n'est pas compté : ces chiffres sont un minimum.")
            topRows(F.udTop, "ud")
        end
        local tOut = istable(F.udOut) and F.udOut or {}
        if #tOut > 0 then
            addSect(vScroll, "Vector / Angle créés hors appel mesuré : code qui les crée")
            addHint(vScroll, "Échantillon (1 création sur 32) des créations faites en dehors des hooks, timers, net et fonctions d'entité mesurés. "
                .. "Chaque ligne donne la fonction qui crée les Vector, puis son point d'entrée : la première fonction Lua que le moteur a appelée.")
            local fTop = tonumber(tOut[1].ns) or 0
            for i, o in ipairs(tOut) do
                local sRoot = str(o.root)
                addRow(vScroll, {
                    sRank = tostring(i),
                    sName = str(o.caller),
                    sSub = str(o.a) .. ((sRoot ~= str(o.caller)) and (" · point d'entrée " .. sRoot) or ""),
                    fBar = barFrac(o.ns, fTop),
                    sNum = "≈ " .. fmtInt(o.ns) .. " /s",
                    sNumSub = str(o.pct, "0") .. " % du hors mesure",
                })
            end
        end
        local tSrc = istable(F.udSrc) and F.udSrc or {}
        if #tSrc > 0 then
            addSect(vScroll, "Fonctions qui les créent")
            local fTop = tonumber(tSrc[1].ns) or 0
            for i, c in ipairs(tSrc) do
                addRow(vScroll, {
                    sRank = tostring(i),
                    sName = str(c.name),
                    fBar = barFrac(c.ns, fTop),
                    sNum = fmtInt(c.ns) .. " /s",
                    sNumSub = str(c.pct, "0") .. " % des créations",
                })
            end
        end
    end

    local function renderFreeze()
        local F = DATA and DATA.freezes
        local CF = CDATA and CDATA.freezes
        if not istable(F) and not istable(CF) then
            addHint(vScroll, "Pas encore de journal des gels : lance une analyse serveur ou client avec cette version du profiler. "
                .. "Une capture de 5 ou 10 min en pleine heure attrape les gels rares (connexions, déconnexions, actions staff).")
            return
        end

        if istable(F) then
            local m = DATA.meta
            local iN, fPct = tonumber(F.n) or 0, tonumber(F.pct) or 0
            local cN = (iN == 0) and C.Green or ((fPct > 1) and C.Red or C.Gold)
            local p, pl = F.p or {}, F.luaP or {}
            local tCyc, tAl = gcTiles(F.gc)
            addSect(vScroll, "Serveur · " .. str(m.players, "0") .. " joueurs · " .. str(m.dur, "0") .. " s · "
                .. fmtInt(F.joins) .. " arrivées · " .. fmtInt(F.leaves) .. " départs")
            addStats(vScroll, {
                { "Ticks lents", fmtInt(iN), str(F.pct, "0") .. " % · > " .. fmtMs(F.thr) .. " ms", cN },
                { "Tick p99", fmtMs(p.p99), "ms · p99,9 " .. fmtMs(p.p999) },
                { "Pire tick", fmtMs(p.max), "ms" },
                { "Lua p99", fmtMs(pl.p99), "ms/tick" },
                tCyc, tAl,
            }, 6)
            addHint(vScroll, "Une barre = le pire tick de chaque seconde (rouge : au-dessus du seuil, jaune : passage du ramasse-miettes). Badge GC : la phase atomique du ramasse-miettes Lua, "
                .. "le gel qui ne se découpe pas, a eu lieu pendant ce tick (ou il a fini un cycle). LUA : le Lua de ce tick, au-delà d'un tick normal, explique au moins la moitié du dépassement. "
                .. "HORS LUA : moteur (physique, réseau, entités), ou CPU de l'hébergeur. Clique sur un gel pour voir ses appels.")
            addChart(vScroll, F)
            addSect(vScroll, "Pires ticks (sur " .. fmtInt(iN) .. ")")
            freezeRows(F, "sv", "tick")
            gcSect(F, true)
            udSect(F)
            addSect(vScroll, "Répartition des ticks")
            histRows(F.hist)
            addSect(vScroll, "Pires appels de la capture")
            topRows(F.spikes, "max")
            if istable(F.allocTop) and #F.allocTop > 0 then
                addSect(vScroll, "Mémoire allouée (ce qui fait tourner le ramasse-miettes)")
                topRows(F.allocTop, "alloc")
            end
            local iAwake, iProps = 0, 0
            for _, r in ipairs(F.phys or {}) do
                if (tonumber(r[3]) or 0) > iAwake then iAwake, iProps = tonumber(r[3]), tonumber(r[2]) or 0 end
            end
            if istable(F.phys) and #F.phys > 0 then
                addHint(vScroll, "Physique : jusqu'à " .. fmtInt(iAwake) .. " props réveillés sur " .. fmtInt(iProps) .. " (prop_physics) pendant la capture.")
            end
        end

        if istable(CF) then
            local m = CDATA.meta
            local iN, fPct = tonumber(CF.n) or 0, tonumber(CF.pct) or 0
            local cN = (iN == 0) and C.Green or ((fPct > 1) and C.Red or C.Gold)
            local p = CF.p or {}
            local tCyc, tAl = gcTiles(CF.gc)
            addSect(vScroll, "Client (ton jeu) · " .. str(m.dur, "0") .. " s · " .. str(m.fps, "0") .. " FPS moyen")
            addStats(vScroll, {
                { "1 % low", fmtMs(CF.low1), "FPS" },
                { "0,1 % low", fmtMs(CF.low01), "FPS" },
                { "Images lentes", fmtInt(iN), str(CF.pct, "0") .. " % · > " .. fmtMs(CF.thr) .. " ms", cN },
                { "Pire image", fmtMs(p.max), "ms" },
                tCyc, tAl,
            }, 6)
            addChart(vScroll, CF)
            addSect(vScroll, "Pires images (sur " .. fmtInt(iN) .. ")")
            freezeRows(CF, "cl", "image")
            gcSect(CF, false)
            addSect(vScroll, "Répartition des images")
            histRows(CF.hist)
            addSect(vScroll, "Pires appels client")
            topRows(CF.spikes, "max")
            if istable(CF.allocTop) and #CF.allocTop > 0 then
                addSect(vScroll, "Mémoire allouée côté client")
                topRows(CF.allocTop, "alloc")
            end
        end
    end

    local function renderFreezeDetail(F, f)
        local bSv = st.fsel.side ~= "cl"
        if istable(f.ctx) then -- SUNSET PERF 30/10/2026 : contexte moteur (voir ctxImage, cl_menu.lua)
            local x = f.ctx
            addHint(vScroll, "Autour de cette image (elle et la précédente)"
                .. (x.veh and (", en véhicule à " .. str(x.kmh, "0") .. " km/h") or "") .. " : "
                .. str(x.ec, "0") .. " entités créées, " .. str(x.pvs, "0") .. " entrées en vue, "
                .. str(x.mdl, "0") .. " modèles jamais vus (lus sur le disque), " .. str(x.snd, "0")
                .. " sons jamais joués · " .. str(x.ents, "0") .. " entités en tout"
                .. (istable(x.ex) and ("\nModèles : " .. table.concat(x.ex, ", ")) or "")
                .. (istable(x.sx) and ("\nSons : " .. table.concat(x.sx, ", ")) or ""))
        end
        local fDk = tonumber(f.dk) or 0
        addHint(vScroll, (bSv and "Tick" or "Image") .. " de " .. fmtMs(f.ms) .. " ms à " .. fmtT(f.t)
            .. " (seuil " .. fmtMs(F.thr) .. " ms) · Lua mesuré " .. fmtMs(f.lua) .. " ms · mémoire Lua "
            .. str(f.heap, "0") .. " Mo (" .. (fDk >= 0 and "+" or "") .. fDk .. " Mo)"
            .. (f.atom and " · phase atomique du ramasse-miettes" or "")
            .. (f.gc and " · le ramasse-miettes a fini un cycle" or "")
            .. (f.ply and (" · " .. f.ply .. " joueurs") or "")
            .. (f.join and " · un joueur arrive" or "") .. (f.leave and " · un joueur part" or "") .. ".")
        if f.atom then
            local kG = gcCall(f)
            addHint(vScroll, "Le ramasse-miettes Lua a fait sa phase atomique pendant " .. (bSv and "ce tick" or "cette image")
                .. (kG and (", au milieu de " .. str(kG.l) .. " (ligne marquée GC) : ce temps est surtout celui du ramasse-miettes, pas du code de cet appel.")
                    or ", hors des gros appels Lua listés.")
                .. " Pour l'écourter : créer moins de Vector / Angle (voir la section du même nom dans l'onglet Gels).")
        end

        local tCalls = f.calls or {}
        for _, k in ipairs(tCalls) do
            local iN = tonumber(k.n) or 0
            local sD = str(k.d)
            addRow(vScroll, {
                sKind = str(k.k, "hook"),
                sName = str(k.l),
                sSub = (k.g and "phase atomique du GC pendant cet appel · " or "")
                    .. (sD ~= "" and (sD .. " · ") or "") .. str(k.s) .. " · " .. str(k.a)
                    .. (iN > 0 and (" · appelé dans un autre appel (niveau " .. iN .. ")") or ""),
                fBar = barFrac(k.ms, f.ms),
                sNum = fmtMs(k.ms) .. " ms",
                sNumSub = math.Round((tonumber(k.ms) or 0) / math.max(tonumber(f.ms) or 0, 0.001) * 100) .. " % " .. (bSv and "du tick" or "de l'image"),
            })
        end
        if (tonumber(f.nb) or 0) > #tCalls then
            addHint(vScroll, f.nb .. " appels de plus de " .. fmtMs(F.bigMs) .. " ms dans " .. (bSv and "ce tick" or "cette image")
                .. " : " .. (#tCalls == 1 and "le plus long est listé." or ("les " .. #tCalls .. " plus longs sont listés.")), true)
        end
        if #tCalls == 0 then
            addHint(vScroll, "Aucun appel Lua de plus de " .. fmtMs(F.bigMs) .. " ms : le temps est passé hors du Lua mesuré"
                .. (f.atom and " (phase atomique du ramasse-miettes)."
                    or (f.gc and " (le ramasse-miettes a tourné : piste la plus probable)." or " (moteur, physique, réseau, ou CPU de l'hébergeur).")))
        end
    end

    local function statsClient()
        local m = CDATA.meta
        local fFps = tonumber(m.fps) or 0
        -- luaTop (v2) : temps Lua réel ; luaFrame compte deux fois les hooks imbriqués
        local fLua = tonumber(m.luaTop or m.luaFrame) or 0
        local cFps = (fFps < 40) and C.Red or ((fFps < 75) and C.Gold or C.Green)
        local cLua = (fLua > 4) and C.Red or ((fLua > 1.5) and C.Gold or C.Green)
        addStats(vScroll, {
            { "FPS moyen", str(m.fps, "0"), nil, cFps },
            { "Frame moyen", fmtMs(m.msFrame), "ms" },
            { "Pire frame", fmtMs(m.frameMax), "ms" },
            { "Lua / frame", fmtMs(fLua), "ms", cLua },
            { "Frames", fmtInt(m.frames) },
            { "Capture", str(m.dur, "0"), "s" },
        }, 6)
    end

    local function renderClient()
        if not CDATA then
            showEmpty("user", "Analyse ton propre client",
                "Le panel se replie pendant la capture : balade-toi sur la map pour exposer le HUD, les armes et les entités affichées. À la fin, le panel se rouvre avec le coût de chaque addon en ms par frame.",
                "Analyser mon client " .. fmtDur(st.dur), startClientCapture)
            return
        end
        statsClient()
        addHint(vScroll, "ms/frame = coût Lua CLIENT par image. À 100 FPS, 1 ms/frame représente environ 10 % de ton temps de rendu. Clique sur un addon pour le détail.")
        addonRows(CDATA.addons or {}, "ms/frame", "du Lua client", function(i)
            st.csel = i
            vMenu:Render()
        end)
    end

    local function renderClientDetail(a)
        addHint(vScroll, str(a.name) .. " · " .. fmtMs(a.ms) .. " ms/frame (" .. str(a.pct, "0")
            .. "% du Lua client). \"max\" = la pire frame de la capture.")
        entryRows(a.entries or {}, "ms/frame")
    end

    local function renderEmpty()
        showEmpty("activity", "Aucune capture pour le moment",
            "Lance une analyse : le serveur va chronométrer chaque hook, timer, message réseau et Think d'entité pendant la durée choisie, puis afficher ici ce que chaque addon coûte en ms par tick.",
            "Analyser " .. fmtDur(st.dur), startCapture)
    end

    function vMenu:Render()
        clear()

        -- sélections devenues invalides (nouveau rapport plus court)
        if st.sel and not (DATA and (DATA.addons or {})[st.sel]) then st.sel = nil end
        if st.csel and not (CDATA and (CDATA.addons or {})[st.csel]) then st.csel = nil end
        if st.fsel and not selFreeze() then st.fsel = nil end

        if st.view == "client" or (st.fsel and st.fsel.side == "cl") then
            self.sSub = CDATA and SUI.Upper("Client · " .. str(CDATA.meta.stamp)) or "CLIENT"
        else
            self.sSub = DATA and SUI.Upper(str(DATA.meta.stamp) .. " · " .. str(DATA.meta.map)) or ""
        end

        local sTitle
        if st.view == "freeze" then
            if st.fsel then
                local F, f = selFreeze()
                sTitle = "Gel à " .. fmtT(f.t)
                renderFreezeDetail(F, f)
            else
                sTitle = "Gels"
                renderFreeze()
            end
        elseif st.view == "client" then
            if st.csel then
                local a = CDATA.addons[st.csel]
                sTitle = str(a.name)
                renderClientDetail(a)
            else
                sTitle = "Client"
                renderClient()
            end
        elseif not DATA then
            sTitle = "Profiler"
            renderEmpty()
        elseif st.sel then
            local a = DATA.addons[st.sel]
            sTitle = str(a.name)
            renderDetail(a)
        elseif st.view == "events" then
            sTitle = "Événements"
            renderEvents()
        elseif st.view == "net" then
            sTitle = "Réseau"
            renderNet()
        else
            sTitle = "Par addon"
            renderAddons()
        end
        self.sTitle = SUI.Upper(sTitle)

        local bDetail = (st.sel ~= nil or st.csel ~= nil or st.fsel ~= nil)
        vBack:SetVisible(bDetail)
        for _, vTab in ipairs(tTabs) do
            vTab:SetActive(vTab.sView == st.view and not bDetail)
        end
    end

    -- Texte d'état + boutons dépendants (renderCap du JS)
    function vMenu:RenderCap()
        if CAP.run then
            CAP.sTxt = "Capture... " .. math.Round(CAP.pct * 100) .. "%"
        elseif DATA then
            CAP.sTxt = "Dernière : " .. str(DATA.meta.stamp)
        else
            CAP.sTxt = "En attente"
        end
        vGo:SetEnabled(not CAP.run)
        vExp:SetEnabled(DATA ~= nil or CDATA ~= nil)
    end

    -- =====================================================================
    -- Équivalents du pont Lua -> JS (appelés par cl_menu.lua)
    -- =====================================================================
    function vMenu:SPUpdate(d)
        if not istable(d) then return end
        d.meta = istable(d.meta) and d.meta or {}
        DATA = d
        self:RenderCap()
        self:Render()
    end

    function vMenu:SPState(bRun, fPct)
        local bWasRun = CAP.run
        CAP.run = bRun and true or false
        CAP.pct = tonumber(fPct) or 0
        if CAP.run and not bWasRun then CAP.fShown = 0 end
        self:RenderCap()
    end

    function vMenu:SPClientUpdate(d, bKeep)
        if not istable(d) then return end
        d.meta = istable(d.meta) and d.meta or {}
        CDATA = d
        if not bKeep then
            st.view = "client"
            st.sel, st.csel, st.fsel = nil, nil, nil
        end
        self:RenderCap()
        self:Render()
    end

    function vMenu:SPExported()
        vExp:SetLabel(SUI.Upper("Enregistré"))
        vExp:SetIcon("check")
        vExp:SetStyle("success")
        vExp.fRevert = RealTime() + 2.5
    end

    self.vLua:RenderCap()
    self.vLua:Render()

    -- Équivalent de gmod.Ready : état + dernier rapport serveur, puis le
    -- rapport client gardé en mémoire (onglet Client ouvert après une capture)
    sendAct(ACT_SYNC)
    if SProf.sLastClientReport then
        vMenu:SPClientUpdate(util.JSONToTable(SProf.sLastClientReport), not SProf.bOpenClientTab)
        SProf.bOpenClientTab = nil
    end
end

