-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_menu_lua.lua
--[[
    SunsetEasyRP - Zone GF
    Menu en Lua pur (clients 32 bits)

    Même menu que la version DHTML (cl_menu.lua), rendu en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par ZoneGF:OpenMenu quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Mêmes échanges que le pont JS :
      - ZoneGF:Net 1 toutes les 2 s tant que le menu est ouvert (données)
      - ZoneGF:Net 2 + pack (1/2/3) pour rejoindre, puis fermeture du menu
      - ZoneGF:Net 3 pour quitter
    Les données (net ZoneGF:Data) arrivent par ZoneGF:PushData ->
    ZoneGF:PushDataLua. Les panneaux se redessinent depuis ces données sans
    être reconstruits : l'onglet, le défilement et le popup restent en place.

    SunsetUI est résolu à l'ouverture, jamais au chargement du fichier.
]]--

ZoneGF = ZoneGF or {}

local SUI, C -- kit SunsetUI (résolu à l'ouverture du menu)

-- Couleurs propres au menu (créées une fois)
local cHeadTop   = Color(255, 255, 255, 4)    -- rgba(255,255,255,.015)
local cJoinLine  = Color(151, 79, 62)         -- rgba(255,122,72,.55) sur la carte
local cLeaveLine = Color(140, 60, 79)         -- rgba(255,93,108,.5)
local cLeaveBgH  = Color(61, 38, 59)          -- rgba(255,93,108,.16)
local cCancelH   = Color(116, 53, 73)         -- rgba(255,93,108,.4)
local cThBg      = Color(17, 21, 43)          -- #11152b (en-tête de tableau)
local cRowLine   = Color(255, 255, 255, 10)   -- rgba(255,255,255,.04)
local cRowHover  = Color(255, 255, 255, 8)    -- rgba(255,255,255,.03)
local cRowTop    = Color(255, 255, 255, 18)   -- --card2 (top 3)
local cRowTopH   = Color(255, 255, 255, 23)   -- rgba(255,255,255,.09)
local cRowMe     = Color(255, 122, 72, 26)    -- rgba(255,122,72,.10)
local cKitDim    = Color(5, 7, 16, 209)       -- rgba(5,7,16,.82)

-- Polices (peu de combinaisons : partagées avec le reste du kit)
local tFontDefs = {
    title = { "Bold", 1.3 },      -- titre de l'en-tête, titre du popup
    brand = { "Bold", 1.05 },     -- GUNFIGHT
    name  = { "Bold", 1 },        -- "Lobby Global"
    bodyb = { "Bold", 0.88 },     -- cellules, pseudos, compteur, armes des packs
    tab   = { "Bold", 0.78 },     -- onglets, boutons
    small = { "SemiBold", 0.78 }, -- sous-titres, textes d'état vide, K/D des joueurs
    tiny  = { "Bold", 0.68 },     -- titres de section, en-têtes de colonnes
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

hook.Add("OnScreenSizeChanged", "ZoneGF:LuaFonts", function()
    tFontCache = {}
end)

-- Onglets (icônes du kit les plus proches des SVG du HTML)
local tTabs = {
    { id = "lobbies", label = "Lobbies",           icon = "map",      title = "Lobbies disponibles", sub = "" },
    { id = "global",  label = "Classement Global", icon = "trophy",   title = "Classement Global",   sub = "Top 50 - Par nombre de kills" },
    { id = "kd",      label = "Classement K/D",    icon = "activity", title = "Classement K/D",      sub = "Top 50 - Par ratio kill/death" },
}

-- Packs d'armes (mêmes cartes que le HTML)
local tKits = {
    { sName = "Pack 1", tItems = { "USP", "UMP-45", "G36" }, sArmor = "+ 100 armure" },
    { sName = "Pack 2", tItems = { "Colt 1911", "P90", "TAR-21" }, sArmor = "+ 100 armure" },
    { sName = "Pack 3", tItems = { "Tes armes perms" }, sArmor = "Équipement inchangé", bMuted = true },
}

-- Médailles du top 3 (trophée pour le 1er, médaille pour les 2e / 3e)
local tMedals = { "trophy", "award", "award" }

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

local function ReqData()
    net.Start("ZoneGF:Net")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

-- Nombre arrondi avec espaces de milliers (fmt du JS)
local function Fmt(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    sDigits = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.TrimLeft(sDigits)
end

-- Ratio K/D (kd du JS) : entier tel quel, sinon une décimale
local function KD(iK, iD)
    local f = iD > 0 and iK / iD or iK
    if f % 1 == 0 then return Fmt(f) end
    return string.format("%.1f", math.floor(f * 10 + 0.5) / 10)
end

-- Équivalent du "x || défaut" du JS pour un nombre
local function NumOr(v, fDefault)
    v = tonumber(v)
    if not v or v == 0 then return fDefault end
    return v
end

local function HoverStep(v)
    v.fHover = SUI.Approach(v.fHover or 0, v:IsHovered() and 1 or 0, 14)
    return v.fHover
end

-- Bloc "vide" du HTML (.emptyBox) : icône estompée + texte
local function DrawEmptyBox(w, h, sIcon, sText)
    local iI = SUI.R(2.2)
    local sF = F("small")
    local iTotal = iI + SUI.R(0.6) + draw.GetFontHeight(sF)
    local y = (h - iTotal) / 2
    SUI.DrawIcon(sIcon, (w - iI) / 2, y, iI, SUI.Alpha(C.Muted2, 102))
    draw.SimpleText(sText, sF, w / 2, y + iI + SUI.R(0.6), C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Rejoindre avec un pack d'armes (pont gmod.JoinKit) : on arrive en zone
local function PickKit(iKit)
    SUI.Sound("click")
    iKit = math.Clamp(math.floor(tonumber(iKit) or 3), 1, 3)
    net.Start("ZoneGF:Net") net.WriteUInt(2, 8) net.WriteUInt(iKit, 8) net.SendToServer()
    ZoneGF:CloseMenu()
end

-- Quitter la zone (pont gmod.Leave)
local function Leave()
    net.Start("ZoneGF:Net") net.WriteUInt(3, 8) net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Popup "Choisis ton équipement"
-- ---------------------------------------------------------------------------
local function KitCard(vParent, iKit, k)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmpLine, v.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    local sName = SUI.Upper(k.sName)
    local sGo = SUI.Upper("Choisir")

    function v:Paint(w, h)
        local f = HoverStep(self)
        local iLift = SUI.R(0.25)
        local y0 = math.Round(iLift * (1 - f))
        local hh = h - iLift
        SUI.BoxStroke(SUI.R(1), 0, y0, w, hh, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Acc2, self.cTmpLine), f > 0.5 and 2 or 1)

        local iPad = SUI.R(1.1)
        local x, y = iPad, y0 + iPad
        draw.SimpleText(sName, F("tiny"), x, y, C.Muted2)
        y = y + draw.GetFontHeight(F("tiny")) + SUI.R(0.8)

        local iLine = draw.GetFontHeight(F("bodyb"))
        local iDot = SUI.R(0.5)
        for _, s in ipairs(k.tItems) do
            SUI.Disc(x + iDot / 2, y + iLine / 2, iDot / 2, C.Acc2)
            draw.SimpleText(s, F("bodyb"), x + iDot + SUI.R(0.6), y + iLine / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            y = y + iLine + SUI.R(0.5)
        end

        -- Bas de carte : bouton "Choisir" puis la ligne armure au-dessus
        local iGoH = SUI.R(2.1)
        local yGo = y0 + hh - iPad - iGoH
        local iGoW = w - iPad * 2
        local rGo = SUI.R(0.6)
        draw.RoundedBox(rGo, x, yGo, iGoW, iGoH, C.Card2O)
        if f > 0 then SUI.Accent(rGo, x, yGo, iGoW, iGoH, nil, 255 * f) end
        draw.SimpleText(sGo, F("tab"), w / 2, yGo + iGoH / 2, SUI.LerpColor(f, C.Muted, C.White, self.cTmpTxt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(k.sArmor, F("tab"), x, yGo - SUI.R(1), k.bMuted and C.Muted or C.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        return true
    end
    function v:DoClick() PickKit(iKit) end
    return v
end

local function OpenKit(ctx)
    if IsValid(ctx.vKit) and not ctx.vKit.bClosing then return end
    SUI.Sound("click")

    local iPad = SUI.R(1.7)
    local iTitleH = draw.GetFontHeight(F("title"))
    local iHeadH = iTitleH + SUI.R(0.3) + draw.GetFontHeight(F("small")) + SUI.R(1.3)
    local iLine = draw.GetFontHeight(F("bodyb"))
    -- hauteur d'une carte : marge de survol + pack + 3 armes + armure + bouton
    local iKitH = SUI.R(0.25) + SUI.R(1.1) * 2 + draw.GetFontHeight(F("tiny")) + SUI.R(0.8)
        + iLine * 3 + SUI.R(0.5) * 2 + SUI.R(1) + draw.GetFontHeight(F("tab")) + SUI.R(1) + SUI.R(2.1)
    local iFootH = SUI.R(2.15)

    local vCard, vOv = SUI.Modal(ctx.vWin, SUI.R(52), iPad * 2 + iHeadH + iKitH + SUI.R(1.3) + iFootH, { bLocked = true })
    local iR = SUI.R(1.2)
    function vOv:Paint(w, h) draw.RoundedBox(iR, 0, 0, w, h, cKitDim) end
    function vOv:OnClose() if ctx.vKit == self then ctx.vKit = nil end end
    ctx.vKit = vOv
    vCard.iRadius = SUI.R(1.2)
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    local vHead = vCard:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    vHead:SetMouseInputEnabled(false)
    function vHead:Paint(w, h)
        draw.SimpleText("Choisis ton équipement", F("title"), w / 2, 0, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Tu garderas ce pack à chaque respawn tant que tu restes en zone", F("small"), w / 2, iTitleH + SUI.R(0.3), C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Annuler (centré sous les cartes)
    local vFoot = SUI.Container(vCard)
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(iFootH)
    vFoot:DockMargin(0, SUI.R(1.3), 0, 0)
    local sCancel = SUI.Upper("Annuler")
    local vCancel = vFoot:Add("DButton")
    vCancel:SetText("")
    vCancel:SetCursor("hand")
    vCancel:SetSize(SUI.TextSize(sCancel, F("tab")) + SUI.R(1.8) * 2, iFootH)
    vCancel.fHover = 0
    vCancel.cTmpLine, vCancel.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    function vFoot:PerformLayout(w)
        vCancel:SetPos(math.floor((w - vCancel:GetWide()) / 2), 0)
    end
    function vCancel:Paint(w, h)
        local f = HoverStep(self)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.CardO, SUI.LerpColor(f, C.StrokeO, cCancelH, self.cTmpLine))
        draw.SimpleText(sCancel, F("tab"), w / 2, h / 2, SUI.LerpColor(f, C.Muted, C.Red, self.cTmpTxt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    function vCancel:DoClick()
        SUI.Sound("click")
        vOv:Close()
    end

    -- Les 3 packs, colonnes égales
    local vGrid = SUI.Container(vCard)
    vGrid:Dock(FILL)
    for i, k in ipairs(tKits) do KitCard(vGrid, i, k) end
    function vGrid:PerformLayout(w, h)
        local iGap = SUI.R(1)
        local iW = math.floor((w - iGap * 2) / 3)
        for i, v in ipairs(self:GetChildren()) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(iW, h)
        end
    end
end

-- Bouton Rejoindre / Quitter (toggleJoin du JS)
local function ToggleJoin(ctx)
    if ctx.you.inZone then
        SUI.Sound("click")
        Leave()
        return
    end
    if ctx.bFull then return end
    OpenKit(ctx)
end

-- ---------------------------------------------------------------------------
-- Pages (une fonction par onglet). Chaque page peut poser ctx.fnUpdate,
-- appelée à chaque réception de données pour se mettre à jour sur place.
-- ---------------------------------------------------------------------------
local Pages = {}

local function PlayerRow(vParent, p, iRowH)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iRowH)
    v:DockMargin(0, 0, 0, SUI.R(0.45))
    v.p = p

    local iAv = SUI.R(2)
    local vAv = SUI.Avatar(v, iAv, p.sid ~= nil and tostring(p.sid) or nil, p.sName)
    vAv:SetPos(SUI.R(0.7), math.floor((iRowH - iAv) / 2))

    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, C.CardO, C.StrokeO)
        local x = SUI.R(0.7) + iAv + SUI.R(0.7)
        local kw = draw.SimpleText(self.p.sKD, F("small"), w - SUI.R(0.7), h / 2, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local iMax = w - SUI.R(0.7) - kw - SUI.R(0.7) - x
        draw.SimpleText(SUI.Ellipsis(self.p.sName, F("bodyb"), iMax), F("bodyb"), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return v
end

function Pages.lobbies(vPage, ctx)
    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    -- Ligne "Lobby Global" : compteur + bouton redessinés depuis les données
    local iRowH = SUI.R(4.6)
    local vRow = vScroll:Add("DPanel")
    vRow:Dock(TOP)
    vRow:SetTall(iRowH)
    vRow:DockPadding(0, 0, SUI.R(1.1), 0)

    local iBtnH = SUI.R(2.3)
    local iBtnM = math.floor((iRowH - iBtnH) / 2)
    local vJoin = vRow:Add("DButton")
    vJoin:Dock(RIGHT)
    vJoin:DockMargin(SUI.R(1), iBtnM, 0, iRowH - iBtnH - iBtnM)
    vJoin:SetText("")
    vJoin.fHover = 0
    vJoin.cTmpBg, vJoin.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    function vJoin:Paint(w, h)
        local sState = self.sState
        local bOn = sState ~= "full"
        self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
        local f = self.fHover
        local r = SUI.R(0.65)
        local cTxt
        if sState == "join" then
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, cJoinLine)
            if f > 0 then SUI.Accent(r, 0, 0, w, h, nil, 255 * f) end
            cTxt = SUI.LerpColor(f, C.Acc2, C.White, self.cTmpTxt)
        elseif sState == "leave" then
            SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.CardO, cLeaveBgH, self.cTmpBg), cLeaveLine)
            cTxt = C.Red
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
            cTxt = C.Muted2
        end
        draw.SimpleText(self.sLabel or "", F("tab"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    function vJoin:DoClick() ToggleJoin(ctx) end

    local sLobbyName = "Lobby Global"
    local sLobbySub = "Lobby FFA ouvert à tous les joueurs"
    function vRow:Paint(w, h)
        SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
        local iBox = SUI.R(2.7)
        local x = SUI.R(1.1)
        SUI.BoxStroke(SUI.R(0.8), x, (h - iBox) / 2, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.3)
        SUI.DrawIcon("target", x + (iBox - iI) / 2, (h - iI) / 2, iI, C.Acc2)

        -- Compteur "n / max" (rouge quand c'est plein)
        local xR = vJoin:GetX() - SUI.R(1)
        local mw = draw.SimpleText(ctx.sMax, F("bodyb"), xR, h / 2, ctx.bFull and C.Red or C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local cw = draw.SimpleText(ctx.sCount, F("bodyb"), xR - mw - SUI.R(0.25), h / 2, ctx.bFull and C.Red or C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local iU = SUI.R(1)
        local ux = xR - mw - SUI.R(0.25) - cw - SUI.R(0.45) - iU
        SUI.DrawIcon("users", ux, (h - iU) / 2, iU, C.Muted)

        local tx = x + iBox + SUI.R(1)
        local iMax = ux - SUI.R(1) - tx
        draw.SimpleText(SUI.Ellipsis(sLobbyName, F("name"), iMax), F("name"), tx, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sLobbySub, F("small"), iMax), F("small"), tx, h / 2 + SUI.R(0.15), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Titre de section
    local sSec = SUI.Upper("Dans le lobby")
    local vSec = vScroll:Add("DPanel")
    vSec:Dock(TOP)
    vSec:DockMargin(SUI.R(0.2), SUI.R(1.3), SUI.R(0.2), SUI.R(0.6))
    vSec:SetTall(draw.GetFontHeight(F("tiny")))
    vSec:SetMouseInputEnabled(false)
    function vSec:Paint() draw.SimpleText(sSec, F("tiny"), 0, 0, C.Muted2) end

    -- Liste des joueurs : reconstruite seulement quand la composition change
    local vList = SUI.Container(vScroll)
    vList:Dock(TOP)
    vList.tRows = {}

    local iPlH, iGap, iEmptyH = SUI.R(3.1), SUI.R(0.45), SUI.R(8.3)
    local function BuildList(tLobby)
        vList:Clear()
        vList.tRows = {}
        if #tLobby == 0 then
            local vEmpty = vList:Add("DPanel")
            vEmpty:Dock(TOP)
            vEmpty:SetTall(iEmptyH)
            vEmpty:SetMouseInputEnabled(false)
            function vEmpty:Paint(w, h) DrawEmptyBox(w, h, "user", "Personne dans la zone pour le moment") end
            vList:SetTall(iEmptyH)
        else
            for i, p in ipairs(tLobby) do vList.tRows[i] = PlayerRow(vList, p, iPlH) end
            vList:SetTall(#tLobby * (iPlH + iGap) - iGap)
        end
        vScroll:InvalidateLayout()
    end

    local tLabels = { join = "REJOINDRE", leave = "QUITTER", full = "COMPLET" }
    ctx.fnUpdate = function()
        -- Bouton : libellé et largeur selon l'état
        local sState = ctx.you.inZone and "leave" or (ctx.bFull and "full" or "join")
        if vJoin.sState ~= sState then
            vJoin.sState = sState
            vJoin.sLabel = tLabels[sState]
            vJoin:SetWide(SUI.TextSize(vJoin.sLabel, F("tab")) + SUI.R(1.4) * 2)
            vJoin:SetCursor(sState == "full" and "no" or "hand")
        end

        -- Joueurs : même composition -> on met juste à jour kills / morts
        local tLobby = ctx.tLobby
        if ctx.sLobbySig ~= vList.sSig then
            vList.sSig = ctx.sLobbySig
            BuildList(tLobby)
        else
            for i, v in ipairs(vList.tRows) do
                if IsValid(v) and tLobby[i] then v.p = tLobby[i] end
            end
        end
    end
end

-- Tableau de classement (en-tête fixe, lignes dessinées depuis les données)
local function BoardPage(vPage, ctx, sBoard, tCols, sEmptyIcon)
    local vEmpty = vPage:Add("DPanel")
    vEmpty:Dock(TOP)
    vEmpty:SetTall(SUI.R(8.3))
    vEmpty:SetMouseInputEnabled(false)
    function vEmpty:Paint(w, h) DrawEmptyBox(w, h, sEmptyIcon, "Aucune stat enregistrée") end

    local vTable = SUI.Container(vPage)
    vTable:Dock(FILL)

    local iRowH = SUI.R(2.3)
    local vHead = vTable:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(2.05))

    local vScroll = vTable:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    local vRows = vScroll:Add("DPanel")
    vRows:Dock(TOP)
    vRows:SetTall(0)

    -- Colonnes : largeurs fixes en rem, la colonne "Joueur" prend le reste
    for _, col in ipairs(tCols) do col.sHead = SUI.Upper(col.sHead) end
    local function Layout(w)
        if tCols.iLayoutW == w then return end
        tCols.iLayoutW = w
        local iFixed = 0
        for _, col in ipairs(tCols) do
            if col.iW then iFixed = iFixed + SUI.R(col.iW) end
        end
        local x = 0
        for _, col in ipairs(tCols) do
            local iColW = col.iW and SUI.R(col.iW) or math.max(0, w - iFixed)
            col.x0, col.x1 = x, x + iColW
            x = x + iColW
        end
    end

    function vHead:Paint(w, h)
        local iW = vRows:GetWide()
        Layout(iW)
        surface.SetDrawColor(cThBg)
        surface.DrawRect(0, 0, iW, h)
        local iPad = SUI.R(0.8)
        for _, col in ipairs(tCols) do
            if col.bRight then
                draw.SimpleText(col.sHead, F("tiny"), col.x1 - iPad, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(col.sHead, F("tiny"), col.x0 + iPad, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    function vRows:Paint(w, h)
        Layout(w)
        local tRows = ctx.tBoards[sBoard]
        local n = #tRows
        if n == 0 then return end

        -- Seules les lignes visibles sont dessinées
        local iScroll = vScroll:GetVBar():GetScroll()
        local iFirst = math.max(1, math.floor(iScroll / iRowH) + 1)
        local iLast = math.min(n, math.ceil((iScroll + vScroll:GetTall()) / iRowH))
        local iHover = 0
        if self:IsHovered() then
            local _, my = self:CursorPos()
            iHover = math.floor(my / iRowH) + 1
        end

        local iPad = SUI.R(0.8)
        local iMedal = SUI.R(1.15)
        local c1, c2 = tCols[1], tCols[2]
        local iNameMax = math.min(c2.x1 - c2.x0 - iPad * 2, SUI.R(24))
        for i = iFirst, iLast do
            local r = tRows[i]
            local y = (i - 1) * iRowH
            local cy = y + iRowH / 2

            -- Fond : top 3, ma ligne, survol (même priorité que le CSS)
            local bHover = i == iHover
            local cBg
            if r.bTop and bHover then cBg = cRowTopH
            elseif r.bMe then cBg = cRowMe
            elseif r.bTop then cBg = cRowTop
            elseif bHover then cBg = cRowHover end
            if cBg then
                surface.SetDrawColor(cBg)
                surface.DrawRect(0, y, w, iRowH)
            end
            surface.SetDrawColor(cRowLine)
            surface.DrawRect(0, y, w, 1)

            -- Rang (or / argent / bronze) + médaille
            local cRank = ctx.tRankCols[r.iRank] or C.Muted
            local rw = draw.SimpleText(r.sRank, F("bodyb"), c1.x0 + iPad, cy, cRank, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sMedal = tMedals[r.iRank]
            if sMedal then
                SUI.DrawIcon(sMedal, c1.x0 + iPad + math.max(rw, SUI.R(1.9)) + SUI.R(0.45), cy - iMedal / 2, iMedal, cRank)
            end

            draw.SimpleText(SUI.Ellipsis(r.sName, F("bodyb"), iNameMax), F("bodyb"), c2.x0 + iPad, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            for j = 3, #tCols do
                local col = tCols[j]
                local xR = col.x1 - iPad
                if col.sSuffix then
                    local sw = draw.SimpleText(col.sSuffix, F("tiny"), xR, cy, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    xR = xR - sw - SUI.R(0.45)
                end
                draw.SimpleText(r[col.sKey], F("bodyb"), xR, cy, col.bAcc and C.Acc2 or C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    ctx.fnUpdate = function()
        local n = #ctx.tBoards[sBoard]
        vEmpty:SetVisible(n == 0)
        vTable:SetVisible(n > 0)
        local iH = n * iRowH
        if vRows:GetTall() ~= iH then
            vRows:SetTall(iH)
            vScroll:InvalidateLayout()
        end
        vPage:InvalidateLayout()
    end
end

function Pages.global(vPage, ctx)
    BoardPage(vPage, ctx, "kills", {
        { sHead = "#", iW = 5.2 },
        { sHead = "Joueur" },
        { sHead = "Kills", iW = 11, bRight = true, sKey = "sKills", bAcc = true, sSuffix = "KILLS" },
    }, "trophy")
end

function Pages.kd(vPage, ctx)
    BoardPage(vPage, ctx, "kd", {
        { sHead = "#", iW = 5.2 },
        { sHead = "Joueur" },
        { sHead = "K/D", iW = 7, bRight = true, sKey = "sKD", bAcc = true },
        { sHead = "Kills", iW = 7, bRight = true, sKey = "sKills" },
        { sHead = "Deaths", iW = 7, bRight = true, sKey = "sDeaths" },
    }, "activity")
end

-- ---------------------------------------------------------------------------
-- Données (même payload que window.ZGFUpdate du HTML)
-- Toutes les chaînes affichées sont construites ici, pas dans les Paint.
-- ---------------------------------------------------------------------------
local function ApplyData(ctx, d)
    d = istable(d) and d or {}
    ctx.d = d
    local you = istable(d.you) and d.you or {}
    ctx.you = you

    ctx.iCount = tonumber(d.count) or 0
    ctx.iMax = NumOr(d.max, 10)
    ctx.bFull = ctx.iCount >= ctx.iMax
    ctx.sCount = tostring(ctx.iCount)
    ctx.sMax = "/ " .. tostring(ctx.iMax)

    -- Joueurs en zone (+ signature pour savoir si la liste a changé)
    local tLobby, tSig = {}, {}
    for _, p in ipairs(istable(d.lobby) and d.lobby or {}) do
        if istable(p) then
            p.sName = tostring(p.name or "")
            p.sKD = tostring(tonumber(p.kills) or 0) .. " kills · " .. tostring(tonumber(p.deaths) or 0) .. " morts"
            tLobby[#tLobby + 1] = p
            tSig[#tSig + 1] = tostring(p.sid or "") .. "\1" .. p.sName
        end
    end
    ctx.tLobby = tLobby
    ctx.sLobbySig = table.concat(tSig, "\2")

    -- Classements
    local sMe = (isstring(you.name) and you.name ~= "") and you.name or nil
    local function Board(t)
        local tOut = {}
        for _, r in ipairs(istable(t) and t or {}) do
            if istable(r) then
                local iK, iD = tonumber(r.kills) or 0, tonumber(r.deaths) or 0
                local iRank = tonumber(r.rank) or (#tOut + 1)
                tOut[#tOut + 1] = {
                    iRank = iRank,
                    sRank = tostring(r.rank or iRank),
                    sName = tostring(r.name or ""),
                    sKills = Fmt(iK),
                    sDeaths = Fmt(iD),
                    sKD = KD(iK, iD),
                    bTop = iRank <= 3,
                    bMe = sMe ~= nil and r.name == sMe,
                }
            end
        end
        return tOut
    end
    ctx.tBoards = { kills = Board(d.boardKills), kd = Board(d.boardKD) }

    if ctx.fnUpdate then ctx.fnUpdate() end
end

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
function ZoneGF:OpenMenuLua()
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    if IsValid(self.vFrame) then self.vFrame:Remove() end

    -- Pas de fermeture au clic à côté (le #dim du HTML n'en a pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 72, h = 46, bCloseOnDim = false })
    vMenu.bSUI = true
    self.vFrame = vMenu
    self.vHTML = nil

    local ctx = { vMenu = vMenu, vWin = vWin, sTab = "lobbies", tRankCols = { C.Gold, C.Silver, C.Bronze } }
    vMenu.ctx = ctx
    ApplyData(ctx, {})

    -- Titres déjà en majuscules (text-transform du CSS)
    local tTitles = {}
    for _, t in ipairs(tTabs) do
        tTitles[t.id] = { SUI.Upper(t.title), SUI.Upper(t.sub) }
    end

    -- Poll du lobby toutes les 2 s tant que le menu est ouvert
    vMenu.fNextReq = 0
    function vMenu:OnThink()
        if self.bClosing or self.fNextReq > CurTime() then return end
        self.fNextReq = CurTime() + 2
        ReqData()
    end
    function vMenu:OnClose()
        if ZoneGF.vFrame == self then ZoneGF.vFrame = nil end
    end
    function vMenu:OnRemoved()
        if ZoneGF.vFrame == self then ZoneGF.vFrame = nil end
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

    -- Logo serveur (config) ; repli : tuile dégradée + viseur
    local iLogoY, iLogoH = SUI.R(0.2), SUI.R(3.8)
    local iBrandTxtY = iLogoY + iLogoH + SUI.R(0.45)
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(iBrandTxtY + draw.GetFontHeight(F("brand")) + SUI.R(0.9))
    local vLogo = vBrand:Add("SUI.Image")
    vLogo:SetURL(tostring(ZoneGF.Config and ZoneGF.Config.LogoURL or ""), "cover")
    function vBrand:PerformLayout(w)
        vLogo:SetSize(SUI.R(12), iLogoH)
        vLogo:SetPos(math.floor((w - SUI.R(12)) / 2), iLogoY)
    end
    function vBrand:Paint(w, h)
        if not vLogo:HasImage() then
            local iT = SUI.R(3.2)
            local y = iLogoY + (iLogoH - iT) / 2
            SUI.Accent(SUI.R(0.9), (w - iT) / 2, y, iT, iT)
            local iI = SUI.R(1.7)
            SUI.DrawIcon("crosshair", (w - iI) / 2, y + (iT - iI) / 2, iI, C.White)
        end
        draw.SimpleText("GUNFIGHT", F("brand"), w / 2, iBrandTxtY, C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Bouton Fermer (en bas)
    local vClose = vSide:Add("SUI.Button")
    vClose:Dock(BOTTOM)
    vClose:SetTall(SUI.R(2.6))
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel(SUI.Upper("Fermer"))
    vClose:SetFontSize(0.78)
    function vClose:DoClick() ZoneGF:CloseMenu() end

    local vTabs = SUI.Container(vSide)
    vTabs:Dock(TOP)
    vTabs:DockMargin(0, SUI.R(1.1), 0, 0)
    vTabs:SetTall(#tTabs * (SUI.R(2.65) + SUI.R(0.35)))

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(SUI.R(4.6))
    function vTop:Paint(w, h)
        draw.RoundedBoxEx(iR, 0, 1, w - 1, h - 2, cHeadTop, false, true, false, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)
        local t = tTitles[ctx.sTab]
        local iSubW = 0
        if t[2] ~= "" then
            iSubW = draw.SimpleText(t[2], F("tiny"), w - SUI.R(1.5), h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) + SUI.R(1)
        end
        local iMax = w - SUI.R(3) - iSubW
        draw.SimpleText(SUI.Ellipsis(t[1], F("title"), iMax), F("title"), SUI.R(1.5), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.5), SUI.R(1.2), SUI.R(1.5), SUI.R(1.2))

    local function RenderPage(bAnim)
        vContent:Clear()
        ctx.fnUpdate = nil
        local vPage = SUI.Container(vContent)
        vPage:Dock(FILL)
        if bAnim then
            vPage:SetAlpha(0)
            vPage:AlphaTo(255, 0.15)
        end
        local fnPage = Pages[ctx.sTab]
        if fnPage then fnPage(vPage, ctx) end
        if ctx.fnUpdate then ctx.fnUpdate() end
    end
    ctx.RenderPage = RenderPage

    local tTabButtons = {}
    for _, t in ipairs(tTabs) do
        local v = vTabs:Add("SUI.SideTab")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.65))
        v:DockMargin(0, 0, 0, SUI.R(0.35))
        v:SetFontSize(0.78)
        v:SetLabel(SUI.Upper(t.label))
        v:SetIcon(t.icon)
        v:SetActive(t.id == ctx.sTab)
        function v:DoClick()
            -- setTab du JS : rien si l'onglet est déjà actif (le son vient du SideTab)
            if ctx.sTab == t.id then return end
            ctx.sTab = t.id
            for sId, vBtn in pairs(tTabButtons) do
                if IsValid(vBtn) then vBtn:SetActive(sId == t.id) end
            end
            RenderPage(true)
        end
        tTabButtons[t.id] = v
    end

    RenderPage(true)
end

-- Données reçues (net ZoneGF:Data) pour le menu Lua ouvert
function ZoneGF:PushDataLua(sJson)
    local vMenu = self.vFrame
    if not IsValid(vMenu) or not vMenu.bSUI or not vMenu.ctx or vMenu.bClosing then return end
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col
    local d = util.JSONToTable(tostring(sJson or ""))
    if not istable(d) then return end
    ApplyData(vMenu.ctx, d)
end

