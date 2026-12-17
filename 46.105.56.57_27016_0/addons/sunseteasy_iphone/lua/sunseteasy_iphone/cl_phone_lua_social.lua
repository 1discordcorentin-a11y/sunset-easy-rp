-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_phone_lua_social.lua
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : Photos, X, Snap, Annonces, Darknet

    S'appuie sur la boite a outils SunsetPhone.LuaKit (cl_phone_lua.lua) :
    les ecrans s'enregistrent dans SCREENS, les donnees du serveur arrivent
    dans LuaSP, les actions partent par SunsetPhone.Bridge (meme protocole
    que la page HTML des clients 64 bits).

    Images : en 32 bits, chaque photo chargee en texture (capture plein
    ecran) coute ~10 Mo qui ne sont jamais rendus. Les photos (pellicule,
    publications X, annonces, snaps) s'ouvrent donc dans le navigateur
    Steam (gui.OpenURL, hors du processus du jeu) au lieu d'etre affichees
    dans le telephone. Les avatars restent des initiales.

    Ajoute aussi a LuaKit les briques communes aux autres fichiers (argent,
    "il y a", pastilles de categories, champs de formulaire, barre de
    discussion, bulles, choix d'une photo).
]]--

local K = SunsetPhone.LuaKit
if not K then return end

local LP, S, SP, SCREENS, Bridge = K.LP, K.S, K.SP, K.SCREENS, K.Bridge
local COL, U, FNT, R, FontH = K.COL, K.U, K.FNT, K.R, K.FontH
local AddSpace, AddText, AddSection, AddList, AddListText, AddRow = K.AddSpace, K.AddText, K.AddSection, K.AddList, K.AddListText, K.AddRow
local AddButton, AddActions, AddEmpty, AddHero = K.AddButton, K.AddActions, K.AddEmpty, K.AddHero
local Header, Tabs, Scroll, MakeEntry, FocusLater = K.Header, K.Tabs, K.Scroll, K.MakeEntry, K.FocusLater
local Circle, WrapText, NoPaint, Trim = K.Circle, K.WrapText, K.NoPaint, K.Trim
local FmtClock, ShowNum, Initials, CleanNum = K.FmtClock, K.ShowNum, K.Initials, K.CleanNum

local COL_PINK = Color(249, 24, 128)
local COL_RT = Color(0, 186, 124)
local COL_DARK = Color(140, 20, 30)

-- =====================================================================
-- Briques communes (exportees dans LuaKit pour cl_phone_lua_apps.lua)

local MONTHS4 = { "janv", "févr", "mars", "avr", "mai", "juin", "juil", "août", "sept", "oct", "nov", "déc" }
local MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

-- Montant affiche comme dans le reste du jeu (devise de la config DarkRP)
local function Money(n)
    n = math.max(0, math.floor(tonumber(n) or 0))
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return s .. " $"
end

-- Duree ecoulee : 45 s, 3 min, 2 h, 4 j, puis la date
local function Ago(iTime)
    iTime = tonumber(iTime) or 0
    local d = math.max(0, math.floor(os.time() - iTime))
    if d < 60 then return d .. " s" end
    if d < 3600 then return math.floor(d / 60) .. " min" end
    if d < 86400 then return math.floor(d / 3600) .. " h" end
    if d < 604800 then return math.floor(d / 86400) .. " j" end
    local t = os.date("*t", iTime)
    return t.day .. " " .. MONTHS4[t.month]
end

local function FmtDate(iTime)
    iTime = tonumber(iTime) or 0
    local t = os.date("*t", iTime)
    return t.day .. " " .. MONTHS[t.month] .. " · " .. os.date("%H:%M", iTime)
end

local function IsHttp(s) return isstring(s) and s:find("^https?://") ~= nil end

-- Ouvre une image dans le navigateur Steam (hors du processus du jeu)
local function OpenImage(sUrl)
    if not IsHttp(sUrl) then
        LP.ShowBanner("photos", "Photo", "Photo indisponible.")
        return
    end
    gui.OpenURL(sUrl)
end

local function PaintChip(self, w, h)
    local bOn = self.fcOn and self.fcOn() or self.bOn
    draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, bOn and COL.Blue or (self:IsHovered() and COL.Card2 or COL.Card))
    draw.SimpleText(self.sLabel, FNT.M8, w / 2, h / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- Pastilles de choix (categories) qui passent a la ligne
-- tItems = { { id, name }, ... }
local function AddChips(v, tItems, sCur, fcPick)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p6)
    p.Paint = NoPaint
    local iH = R(1.9)
    local tBtns = {}
    for _, t in ipairs(tItems) do
        local b = p:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sLabel = t.name
        b.bOn = t.id == sCur
        b:SetSize(SunsetUI.TextSize(t.name, FNT.M8) + R(1.6), iH)
        b.DoClick = function() LP.Blur() fcPick(t.id) end
        b.Paint = PaintChip
        tBtns[#tBtns + 1] = b
    end
    p:SetTall(iH)
    function p:PerformLayout(w, h)
        local x, y = 0, 0
        for _, b in ipairs(tBtns) do
            if x > 0 and x + b:GetWide() > w then
                x = 0
                y = y + iH + U.p4
            end
            b:SetPos(x, y)
            x = x + b:GetWide() + U.p4
        end
        local iWant = y + iH
        if iWant ~= h then self:SetTall(iWant) end
    end
    return p
end

local function PaintFields(self, w, h)
    draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card)
    local iRowH = self.iRowH
    for i, sLabel in ipairs(self.tLabels) do
        local y = (i - 1) * iRowH
        draw.SimpleText(sLabel, FNT.M1, U.p9, y + iRowH / 2, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if i < #self.tLabels then
            surface.SetDrawColor(COL.Sep)
            surface.DrawRect(U.p9, y + iRowH - 1, w - U.p9, 1)
        end
    end
end

--[[ Carte de champs facon iOS (libelle a gauche, saisie a droite)
     tFields = { { label, placeholder, max, value, digits, onChange(s) }, ... }
     Renvoie les SUI.Entry dans l'ordre. ]]
local function AddFields(v, tFields, iLabelW)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p.iRowH = R(3)
    p.tLabels = {}
    p:SetTall(p.iRowH * #tFields)
    p.Paint = PaintFields
    local tEntries = {}
    iLabelW = iLabelW or R(5.2)
    for i, t in ipairs(tFields) do
        p.tLabels[i] = t.label
        local vE = MakeEntry(p, { placeholder = t.placeholder, max = t.max or 40, value = t.value or "" })
        vE.iRow = i
        if t.digits then
            vE:SetFilter(function(sChar) return sChar:find("^%d$") ~= nil end)
        end
        vE.OnChange = function(_, sValue) if t.onChange then t.onChange(sValue) end end
        tEntries[i] = vE
    end
    function p:PerformLayout(w)
        for i, vE in ipairs(tEntries) do
            vE:SetPos(iLabelW, (i - 1) * self.iRowH + U.p2)
            vE:SetSize(w - iLabelW - U.p4, self.iRowH - U.p4)
        end
    end
    return tEntries, p
end

-- Grand champ multi-ligne dans une carte
local function AddArea(v, sPlaceholder, iMax, sValue, iTall, fcChange)
    local vE = MakeEntry(v, { placeholder = sPlaceholder, max = iMax, value = sValue or "", multiline = true, bg = COL.Card, radius = U.listR })
    vE:Dock(TOP)
    vE:SetTall(iTall or R(6))
    vE.OnChange = function(_, sValue) if fcChange then fcChange(sValue) end end
    return vE
end

local function PaintSend(self, w, h)
    Circle(w / 2, h / 2, math.floor(math.min(w, h) / 2), self.bOn and COL.Blue or COL.Card2)
    local iI = R(1.1)
    SunsetUI.DrawIcon("send", (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

local function PaintChatBar(self, w, h)
    draw.RoundedBoxEx(U.screenR, 0, 0, w, h, COL.Compose, false, false, self.bRound, self.bRound)
end

--[[ Barre d'ecriture en bas d'un ecran
     t = { placeholder, max, draft (texte), onChange(s), onSend(s), above (true si des onglets dessous) } ]]
local function AddChatBar(ctx, t)
    local vBar = ctx.vApp:Add("DPanel")
    vBar:Dock(BOTTOM)
    local iBottom = t.above and U.p6 or R(1.5)
    vBar:SetTall(U.p6 + U.sendS + iBottom)
    vBar:DockPadding(U.p8, U.p6, U.p8, iBottom)
    vBar.bRound = not t.above
    vBar.Paint = PaintChatBar
    ctx.bBottom = true

    local vSend = vBar:Add("DButton")
    vSend:Dock(RIGHT)
    vSend:SetWide(U.sendS)
    vSend:DockMargin(U.p5, 0, 0, 0)
    vSend:SetText("")
    vSend:SetCursor("hand")
    vSend.Paint = PaintSend

    local vEntry = MakeEntry(vBar, { placeholder = t.placeholder, max = t.max or 300, value = t.draft or "", radius = math.floor(U.sendS / 2), line = COL.InputLine, bg = COL.Card })
    vEntry:Dock(FILL)
    vSend.bOn = Trim(t.draft) ~= ""

    local function Send()
        local sText = Trim(vEntry:GetValue())
        if sText == "" then return end
        vEntry:SetValue("")
        vSend.bOn = false
        if t.onChange then t.onChange("") end
        t.onSend(sText)
    end
    vEntry.OnChange = function(_, sValue)
        vSend.bOn = Trim(sValue) ~= ""
        if t.onChange then t.onChange(sValue) end
    end
    vEntry.OnEnter = function()
        Send()
        FocusLater(vEntry)
    end
    vSend.DoClick = function() LP.Blur() Send() end
    return vEntry, vBar
end

local function PaintBubble(self, w)
    local bMine = self.bMine
    local iW, iH = self.iBubW, self.iBubH
    local x = bMine and (w - iW) or 0
    local cBg = self.cBg or (bMine and COL.Blue or COL.Card2)
    draw.RoundedBox(U.bubR, x, 0, iW, iH, cBg)
    draw.RoundedBox(U.bubTail, bMine and (x + iW - U.bubR) or x, iH - U.bubR, U.bubR, U.bubR, cBg)
    if self.bClick and self:IsHovered() then draw.RoundedBox(U.bubR, x, 0, iW, iH, COL.Press) end
    local tx, ty = x + self.iPadX, self.iPadY
    if self.sWho then
        draw.SimpleText(self.sWho, FNT.B7, tx, ty, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        ty = ty + FontH("B7") + U.p1
    end
    if self.sIcon then
        local iI = FontH("M1")
        SunsetUI.DrawIcon(self.sIcon, tx, ty + (U.bubLineH - iI) / 2, iI, COL.White)
        tx = tx + iI + U.p4
    end
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], FNT.M1, tx, ty + (i - 1) * U.bubLineH, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    draw.SimpleText(self.sTime, FNT.M7, x + iW - self.iPadX, iH - self.iPadY + U.p2, COL.TimeTxt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    return true
end

--[[ Bulle de discussion
     t = { text, mine, time, who (nom au-dessus), icon, bg, onClick } ]]
local function AddBubble(v, t)
    local iMaxW = math.floor(U.contentW * 0.76)
    local iPadX, iPadY = U.p8, R(0.55)
    local iIconW = t.icon and (FontH("M1") + U.p4) or 0
    local tLines, iTextW = WrapText(tostring(t.text or ""), FNT.M1, iMaxW - iPadX * 2 - iIconW)
    local sTime = FmtClock(t.time)
    local iTopW = 0
    if t.who then iTopW = SunsetUI.TextSize(t.who, FNT.B7) end
    local iTimeW = SunsetUI.TextSize(sTime, FNT.M7)
    local iBubW = math.min(iMaxW, math.max(iTextW + iIconW, iTimeW, iTopW) + iPadX * 2)
    local iBubH = iPadY * 2 + #tLines * U.bubLineH + FontH("M7") + (t.who and (FontH("B7") + U.p1) or 0)

    local vRow = v:Add("DButton")
    vRow:Dock(TOP)
    vRow:SetTall(iBubH + R(0.28))
    vRow:SetText("")
    vRow.bMine, vRow.tLines, vRow.sTime, vRow.sWho, vRow.sIcon, vRow.cBg = t.mine, tLines, sTime, t.who, t.icon, t.bg
    vRow.iBubW, vRow.iBubH, vRow.iPadX, vRow.iPadY = iBubW, iBubH, iPadX, iPadY
    if t.onClick then
        vRow.bClick = true
        vRow:SetCursor("hand")
        vRow.DoClick = function() LP.Blur() t.onClick() end
    else
        vRow:SetCursor("arrow")
    end
    vRow.Paint = PaintBubble
    return vRow
end

-- Carte coloree (bandeau d'etat, grade, famille)
-- t = { bg, icon, title, sub, top (petit libelle), bar (0-1), left, right (textes sous la barre) }
local function PaintCard(self, w, h)
    local t = self.t
    draw.RoundedBox(R(1.1), 0, 0, w, h, t.bg or COL.Card)
    local x, y = U.p10, U.p9
    if t.icon then
        local iI = R(1.5)
        SunsetUI.DrawIcon(t.icon, x, (t.bar and y or (h - iI) / 2), iI, COL.White)
        x = x + iI + U.p8
    end
    if t.top then
        draw.SimpleText(self.sTop, FNT.B7, x, y, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + FontH("B7") + U.p2
    end
    if not t.bar and not t.top then y = (h - FontH("S1") - (t.sub and FontH("M8") or 0)) / 2 end
    draw.SimpleText(self.sTitle, t.bar and FNT.B12 or FNT.S1, x, y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    y = y + (t.bar and FontH("B12") or FontH("S1")) + U.p1
    if self.sSub then
        draw.SimpleText(self.sSub, FNT.M8, x, y, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + FontH("M8")
    end
    if t.bar then
        local by = y + U.p6
        local bw = w - x - U.p10
        draw.RoundedBox(R(0.2), x, by, bw, R(0.4), COL.BarBg)
        local fw = math.floor(bw * math.Clamp(t.bar, 0, 1))
        if fw > 0 then draw.RoundedBox(R(0.2), x, by, fw, R(0.4), COL.White) end
        by = by + R(0.4) + U.p4
        if t.left then draw.SimpleText(t.left, FNT.B7, x, by, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        if t.right then draw.SimpleText(t.right, FNT.B7, x + bw, by, COL.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
    end
end

local function AddCard(v, t)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p8)
    p:SetMouseInputEnabled(false)
    p.t = t
    local iTextW = U.contentW - U.p10 * 2 - (t.icon and (R(1.5) + U.p8) or 0)
    p.sTitle = SunsetUI.Ellipsis(tostring(t.title or ""), t.bar and FNT.B12 or FNT.S1, iTextW)
    p.sSub = t.sub and SunsetUI.Ellipsis(tostring(t.sub), FNT.M8, iTextW) or nil
    p.sTop = t.top and SunsetUI.Upper(t.top) or nil
    local iH = U.p9 * 2 + (t.bar and FontH("B12") or FontH("S1")) + U.p1 + (t.sub and FontH("M8") or 0)
    if t.top then iH = iH + FontH("B7") + U.p2 end
    if t.bar then iH = iH + U.p6 + R(0.4) + U.p4 + FontH("B7") end
    p:SetTall(math.max(iH, R(3.6)))
    p.Paint = PaintCard
    return p
end

local function PaintStats(self, w, h)
    local iGap = U.p6
    local iW = math.floor((w - iGap) / 2)
    for i = 1, 2 do
        local x = (i - 1) * (iW + iGap)
        draw.RoundedBox(U.listR, x, 0, iW, h, COL.Card)
        draw.SimpleText(self.tLabels[i], FNT.M7, x + U.p9, U.p7, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.tValues[i], FNT.S1, x + U.p9, h - U.p7, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end

-- Deux petites tuiles chiffrees cote a cote
local function AddStats(v, sL1, sV1, sL2, sV2)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p4)
    p:SetMouseInputEnabled(false)
    p:SetTall(U.p7 * 2 + FontH("M7") + FontH("S1") + U.p2)
    local iMax = math.floor((U.contentW - U.p6) / 2) - U.p9 * 2
    p.tLabels = { tostring(sL1), tostring(sL2) }
    p.tValues = { SunsetUI.Ellipsis(tostring(sV1), FNT.S1, iMax), SunsetUI.Ellipsis(tostring(sV2), FNT.S1, iMax) }
    p.Paint = PaintStats
    return p
end

-- ---------------------------------------------------------------------
-- Pellicule (partagee par Photos, X, Annonces, Darknet, Snap)

S.ph = S.ph or { list = {}, loaded = false, loading = false, uploading = false }

local function LoadPhotos(bForce)
    if S.ph.loading then return end
    if S.ph.loaded and not bForce then return end
    S.ph.loading = true
    Bridge.LoadPhotos()
end

local function PhotoById(iId)
    for _, p in ipairs(S.ph.list) do
        if tostring(p.id) == tostring(iId) then return p end
    end
end

local function OpenPhoto(iId)
    local p = PhotoById(iId)
    local sUrl = p and (IsHttp(p.remote) and p.remote or (IsHttp(p.url) and p.url or nil))
    if sUrl then gui.OpenURL(sUrl) return end
    -- pas de lien web en main : on le demande (cl_phone_lua.lua l'ouvrira)
    K.ACT.OpenPhoto(tostring(iId))
end

-- Choix d'une photo : une ligne par photo (aucune miniature chargee)
local function FillPhotoPick(v, fcPick, sNone)
    LoadPhotos(#S.ph.list == 0)
    AddSpace(v, U.p2)
    local vList = AddList(v)
    if sNone then AddRow(vList, { glyph = "x", title = sNone, onClick = function() fcPick(0) end }) end
    for _, p in ipairs(S.ph.list) do
        local iId = p.id
        AddRow(vList, { glyph = "image", title = "Photo du " .. FmtDate(p.taken), onClick = function() fcPick(iId) end })
    end
    if #S.ph.list == 0 then
        AddListText(vList, S.ph.loading and "Chargement..." or "Aucune photo. Prenez-en une avec l'app Caméra.")
    end
    AddSpace(v, U.p10)
end

-- Ligne "photo jointe" d'un formulaire : choisir / retirer
local function AddPhotoLine(v, iPhoto, fcPick, fcRemove)
    local vList = AddList(v)
    if (tonumber(iPhoto) or 0) > 0 then
        local p = PhotoById(iPhoto)
        AddRow(vList, { glyph = "image", title = p and ("Photo du " .. FmtDate(p.taken)) or "Photo jointe", sub = "Appuyez pour la voir",
            action = "Retirer", onAction = fcRemove, onClick = function() OpenPhoto(iPhoto) end })
    else
        AddRow(vList, { glyph = "image", title = "Ajouter une photo", titleCol = COL.Blue, chev = true, onClick = fcPick })
    end
    return vList
end

COL.TextSoft = COL.TextSoft or Color(255, 255, 255, 205)
COL.BarBg = COL.BarBg or Color(0, 0, 0, 80)

K.Money, K.Ago, K.FmtDate, K.IsHttp, K.OpenImage = Money, Ago, FmtDate, IsHttp, OpenImage
K.AddChips, K.AddFields, K.AddArea, K.AddChatBar, K.AddBubble = AddChips, AddFields, AddArea, AddChatBar, AddBubble
K.AddCard, K.AddStats = AddCard, AddStats
K.LoadPhotos, K.PhotoById, K.OpenPhoto, K.FillPhotoPick, K.AddPhotoLine = LoadPhotos, PhotoById, OpenPhoto, FillPhotoPick, AddPhotoLine

-- =====================================================================
-- App Photos

SCREENS.photos = function(ctx)
    LoadPhotos()
    local tSub = S.sub
    if tSub and tSub.name == "view" then
        local p = PhotoById(tSub.param)
        if not p then
            S.sub = nil
            LP.Render(true)
            return
        end
        local iId = p.id
        Header(ctx, FmtDate(p.taken), { back = "Photos" })
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            AddText(v, "En 32 bits, les photos s'ouvrent dans le navigateur Steam pour ménager la mémoire du jeu.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
            AddButton(v, "Voir la photo", "blue", function() OpenPhoto(iId) end)
            AddActions(v, {
                { icon = "send",  label = "Envoyer",   fc = function() S.sub = { name = "sendto", param = iId } LP.Render() end },
                { icon = "trash", label = "Supprimer", red = true, fc = function()
                    LP.Alert({ title = "Supprimer cette photo ?", text = "Elle sera aussi retirée du salon Discord.", ok = "Supprimer", danger = true, cb = function()
                        Bridge.DeletePhoto(tostring(iId))
                    end })
                end },
            })
        end)
        return
    end

    if tSub and tSub.name == "sendto" then
        local iId = tSub.param
        local function SendTo(sNum)
            Bridge.SendSMS(sNum, "[photo:" .. tostring(iId) .. "]")
            K.ACT.OpenConv(sNum)
        end
        Header(ctx, "Envoyer à...", { back = "Annuler", onBack = function() S.sub = { name = "view", param = iId } LP.Render() end })
        Scroll(ctx, function(v)
            AddSpace(v, U.p2)
            local vList = AddList(v)
            AddRow(vList, { glyph = "phone", title = "Saisir un numéro", titleCol = COL.Blue, onClick = function()
                LP.Alert({ title = "Envoyer à", text = "Numéro à " .. K.NumLen() .. " chiffres", input = "06 12 34 56 78", max = K.NumLen() + 4, phone = true, ok = "Envoyer", cb = SendTo })
            end })
            if #S.contacts > 0 then
                AddSection(v, "Contacts")
                vList = AddList(v)
                for _, c in ipairs(S.contacts) do
                    local sNum = c.number
                    AddRow(vList, { avatar = c.name, title = c.name, sub = ShowNum(sNum), onClick = function() SendTo(sNum) end })
                end
            end
            AddSpace(v, U.p10)
        end)
        return
    end

    Header(ctx, "Photos", { action = "Caméra", onAction = function() Bridge.Camera() end })
    Scroll(ctx, function(v)
        AddActions(v, {
            { icon = "image", label = "Photo",  fc = function() Bridge.Camera() end },
            { icon = "user",  label = "Selfie", fc = function() Bridge.Camera("1") end },
        })
        if S.ph.uploading then
            local vUp = AddList(v)
            AddRow(vUp, { glyph = "refresh", title = "Envoi de la photo...", titleCol = COL.Grey })
            AddSpace(v, U.p8)
        end
        if S.ph.loading and not S.ph.loaded then AddEmpty(v, nil, "Chargement...") return end
        if #S.ph.list == 0 then
            if not S.ph.uploading then AddEmpty(v, "image", "Aucune photo", "Prenez-en une avec les boutons ci-dessus.", R(1.5)) end
            return
        end
        AddSection(v, #S.ph.list .. " photo" .. (#S.ph.list > 1 and "s" or ""))
        local vList = AddList(v)
        for _, p in ipairs(S.ph.list) do
            local iId = p.id
            AddRow(vList, { glyph = "image", title = FmtDate(p.taken), chev = true, onClick = function() S.sub = { name = "view", param = iId } LP.Render() end })
        end
        AddSpace(v, U.p10)
    end)
end

function SP.photos(d)
    S.ph.list = (istable(d) and istable(d.list)) and d.list or {}
    S.ph.loaded, S.ph.loading = true, false
    LP.Render()
end

local fcBasePhoto = SP.photo
function SP.photo(d)
    S.ph.uploading = false
    if istable(d) and istable(d.photo) then table.insert(S.ph.list, 1, d.photo) end
    if fcBasePhoto then fcBasePhoto(d) end
    LP.Render()
end

local fcBaseUploading = SP.uploading
function SP.uploading(d)
    S.ph.uploading = istable(d) and d.on == true
    if fcBaseUploading then fcBaseUploading(d) end
    if S.app == "photos" then LP.Render() end
end

function SP.photoDeleted(d)
    if not istable(d) then return end
    for i = #S.ph.list, 1, -1 do
        if tostring(S.ph.list[i].id) == tostring(d.id) then table.remove(S.ph.list, i) end
    end
    if S.app == "photos" and S.sub and tostring(S.sub.param) == tostring(d.id) then S.sub = nil end
    LP.Render()
end

local fcBasePhotoUrl = SP.photoUrl
function SP.photoUrl(d)
    if istable(d) then
        local p = PhotoById(d.id)
        if p then
            p.url = d.url
            if d.remote then p.remote = d.remote end
        end
    end
    if fcBasePhotoUrl then fcBasePhotoUrl(d) end
end

-- =====================================================================
-- App X

S.x = S.x or { me = nil, mySteam = nil, staff = false, cert = false, view = "home", list = {}, trends = {}, notifs = {},
    thread = nil, target = nil, query = "", loading = false, draft = "", pickPhoto = 0, followed = false,
    setupHandle = "", setupName = "", setupPhoto = 0, asked = false, badge = 0, err = nil }
local X = S.x

-- Le serveur ignore une demande trop rapprochee : sans reponse en 1,5 s on redemande (3 fois)
local function XLoad(sView, vParam)
    X.loading = true
    local iTries = 0
    local function Send()
        if sView == "thread" then Bridge.XThread(tostring(vParam)) return end
        Bridge.XFeed(sView, vParam == nil and "" or tostring(vParam))
    end
    Send()
    timer.Create("SunsetPhone:LuaXRetry", 1.5, 3, function()
        iTries = iTries + 1
        if not X.loading or S.app ~= "x" then timer.Remove("SunsetPhone:LuaXRetry") return end
        Send()
    end)
end

local function XApplyToggle(p, d)
    if d.what == "like" then
        p.liked = d.on
        p.likes = (tonumber(p.likes) or 0) + (d.on and 1 or -1)
    else
        p.reposted = d.on
        p.reposts = (tonumber(p.reposts) or 0) + (d.on and 1 or -1)
    end
end

function SP.x(d)
    if not istable(d) then return end
    if d.kind == "profile" then
        X.cert = d.cert == true
        X.me = istable(d.user) and d.user or nil
        X.mySteam = d.steam or X.mySteam
        X.staff = d.staff == true
        X.loading = false
        if S.sub and S.sub.name == "xedit" then S.sub = nil end
        if S.app == "x" then LP.Render(true) end
        return
    end
    if d.kind == "modinfo" then
        local sSteam = tostring(d.steam or "")
        LP.Alert({
            title = "Auteur de la publication",
            text = "Joueur : " .. tostring(d.nick or "") .. "\nCompte X : @" .. tostring(d.handle or "") .. " · " .. tostring(d.name or "")
                .. "\nSteamID : " .. sSteam .. "\nMétier : " .. tostring(d.job or "") .. "\nPublié : " .. FmtDate(d.time),
            ok = "Copier le SteamID", cancelLabel = "Fermer",
            cb = function() K.ACT.Copy(sSteam) end,
        })
        return
    end
    if d.kind == "badge" then
        X.badge = tonumber(d.n) or 0
        LP.Render()
        return
    end
    if d.kind == "profile_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) return end
        X.err = tostring(d.error or "Impossible.")
        if S.app == "x" then LP.Render(true) end
        return
    end
    if d.kind == "feed" then
        X.loading = false
        X.list = istable(d.list) and d.list or {}
        if d.query ~= nil then X.query = tostring(d.query) end
        if d.target then X.target = d.target end
    elseif d.kind == "trends" then
        X.loading = false
        X.trends = istable(d.list) and d.list or {}
    elseif d.kind == "notifs" then
        X.loading = false
        X.notifs = istable(d.list) and d.list or {}
        X.badge = 0
        K.DropNotifs(function(t) return t.app == "x" end)
    elseif d.kind == "thread" then
        X.loading = false
        X.thread = { post = d.post, list = istable(d.list) and d.list or {} }
    elseif d.kind == "image" then
        local function Fix(p) if istable(p) and tostring(p.id) == tostring(d.id) then p.photo_url = d.url end end
        for _, p in ipairs(X.list) do Fix(p) end
        if X.thread then
            Fix(X.thread.post)
            for _, p in ipairs(X.thread.list) do Fix(p) end
        end
        return
    elseif d.kind == "posted" then
        X.draft, X.pickPhoto = "", 0
        LP.CloseAlert()
        if (tonumber(d.reply_to) or 0) > 0 and X.thread then
            S.sub = { name = "xthread" }
            XLoad("thread", X.thread.post.id)
        else
            S.sub = nil
            XLoad(X.view)
        end
        if S.app == "x" then LP.Render(true) end
        return
    elseif d.kind == "toggled" then
        for _, p in ipairs(X.list) do if p.id == d.id then XApplyToggle(p, d) end end
        if X.thread then
            if X.thread.post.id == d.id then XApplyToggle(X.thread.post, d) end
            for _, p in ipairs(X.thread.list) do if p.id == d.id then XApplyToggle(p, d) end end
        end
    elseif d.kind == "followed" then
        X.followed = d.on == true
    elseif d.kind == "deleted" then
        XLoad(X.view)
        return
    else
        return
    end
    if S.app == "x" then LP.Render() end
end

local function XOpen(iId)
    iId = tonumber(iId) or 0
    if iId <= 0 then return end
    X.thread = nil
    S.sub = { name = "xthread", param = iId }
    XLoad("thread", iId)
    LP.Render()
end

local function XMod(iId)
    LP.Alert({ title = "Modération", text = "Que voulez-vous faire ?", ok = "Voir l'auteur", cancelLabel = "Supprimer",
        cb = function() Bridge.XMod("info", tostring(iId)) end,
        onCancel = function()
            LP.Alert({ title = "Supprimer cette publication ?", text = "Action de modération, elle sera consignée.", ok = "Supprimer", danger = true,
                cb = function() Bridge.XMod("delete", tostring(iId)) end })
        end })
end

local function PaintXAct(self, w, h)
    local c = self.cOn and self.fcOn() and self.cOn or COL.Grey
    if self:IsHovered() and not (self.cOn and self.fcOn()) then c = COL.White end
    local iI = R(1)
    SunsetUI.DrawIcon(self.sIcon, 0, (h - iI) / 2, iI, c)
    if self.sText then draw.SimpleText(self.sText, FNT.M7, iI + U.p4, h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return true
end

local function PaintXPost(self, w, h)
    if self:IsHovered() then draw.RoundedBox(U.p8, 0, 0, w, h - 1, COL.RowHover) end
    surface.SetDrawColor(COL.Sep)
    surface.DrawRect(0, h - 1, w, 1)
    local r = U.avRow / 2
    Circle(U.p2 + r, U.p8 + r, r, COL.Avatar)
    draw.SimpleText(self.sIni, FNT.B1, U.p2 + r, U.p8 + r, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local x = U.p2 + U.avRow + U.p7
    local y = U.p8
    local iNameW = draw.SimpleText(self.sName, FNT.S1, x, y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if self.bCert then
        local iC = R(0.85)
        SunsetUI.DrawIcon("shieldok", x + iNameW + U.p2, y + (FontH("S1") - iC) / 2, iC, COL.Blue)
        iNameW = iNameW + iC + U.p2
    end
    draw.SimpleText(self.sMeta, FNT.M8, x + iNameW + U.p4, y + FontH("S1") / 2, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    y = y + FontH("S1") + U.p2
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], FNT.M1, x, y + (i - 1) * U.bubLineH, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return true
end

-- Une publication X : avatar, nom, texte, photo (ouverte dans Steam), actions
local function AddXPost(v, p)
    local iX = U.p2 + U.avRow + U.p7
    local iTextW = U.contentW - iX - U.p2
    local tLines = (p.text and p.text ~= "") and WrapText(tostring(p.text), FNT.M1, iTextW) or {}
    local bPhoto = IsHttp(p.photo_url)
    local iActH = R(2)
    local iH = U.p8 + FontH("S1") + U.p2 + #tLines * U.bubLineH + (bPhoto and (R(2.3) + U.p4) or 0) + U.p4 + iActH + U.p4

    local vPost = v:Add("DButton")
    vPost:Dock(TOP)
    vPost:SetTall(iH)
    vPost:SetText("")
    vPost:SetCursor("hand")
    vPost.sIni = Initials(p.name)
    vPost.bCert = p.cert == true
    local iNameMax = math.floor(iTextW * 0.55)
    vPost.sName = SunsetUI.Ellipsis(tostring(p.name or "?"), FNT.S1, iNameMax)
    local iNameW = SunsetUI.TextSize(vPost.sName, FNT.S1) + (vPost.bCert and (R(0.85) + U.p2) or 0)
    vPost.sMeta = SunsetUI.Ellipsis("@" .. tostring(p.handle or "") .. " · " .. Ago(p.time), FNT.M8, math.max(10, iTextW - iNameW - U.p4 - R(3)))
    vPost.tLines = tLines
    vPost.DoClick = function() LP.Blur() XOpen(p.id) end
    vPost.Paint = PaintXPost

    local y = U.p8 + FontH("S1") + U.p2 + #tLines * U.bubLineH + U.p4
    if bPhoto then
        local b = vPost:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(iX, y)
        b:SetSize(R(9), R(2.3))
        b.DoClick = function() OpenImage(p.photo_url) end
        function b:Paint(w, h)
            draw.RoundedBox(U.p8, 0, 0, w, h, self:IsHovered() and COL.Card2 or COL.Card)
            local iI = R(1.1)
            SunsetUI.DrawIcon("image", U.p7, (h - iI) / 2, iI, COL.Blue)
            draw.SimpleText("Voir la photo", FNT.M8, U.p7 + iI + U.p4, h / 2, COL.Blue, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        y = y + R(2.3) + U.p4
    end

    local function Act(sIcon, sText, x, fcClick, cOn, fcOn)
        local b = vPost:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(x, y)
        b:SetSize(R(4), iActH)
        b.sIcon, b.sText, b.cOn, b.fcOn = sIcon, sText, cOn, fcOn
        b.DoClick = function() LP.Blur() fcClick() end
        b.Paint = PaintXAct
        return b
    end
    local iId = p.id
    Act("msg", tostring(tonumber(p.replies) or 0), iX, function()
        X.draft = ""
        X.replyHandle = p.handle
        S.sub = { name = "xcompose", param = tonumber(iId) or 0 }
        LP.Render()
    end)
    Act("refresh", tostring(tonumber(p.reposts) or 0), iX + R(4.6), function() Bridge.XAction("repost", tostring(iId)) end, COL_RT, function() return p.reposted == true end)
    Act("heart", tostring(tonumber(p.likes) or 0), iX + R(9.2), function() Bridge.XAction("like", tostring(iId)) end, COL_PINK, function() return p.liked == true end)
    local xr = U.contentW - R(2)
    if p.author ~= nil and p.author == X.mySteam then
        Act("trash", nil, xr, function()
            LP.Alert({ title = "Supprimer cette publication ?", ok = "Supprimer", danger = true, cb = function() Bridge.XAction("delete", tostring(iId)) end })
        end):SetWide(R(1.6))
        xr = xr - R(2.2)
    end
    if X.staff then
        Act("shield", nil, xr, function() XMod(iId) end):SetWide(R(1.6))
    end
    return vPost
end

local XT = {
    { id = "home",   name = "Accueil",       icon = "home" },
    { id = "search", name = "Rechercher",    icon = "search" },
    { id = "notifs", name = "Notifications", icon = "bell", badge = function() return (X.badge or 0) > 0 and (X.badge > 9 and "9+" or tostring(X.badge)) or nil end },
    { id = "me",     name = "Profil",        icon = "user" },
}

local function XPickTab(sId)
    X.view = sId
    X.list = {}
    S.sub = nil
    if sId == "search" then
        X.query = ""
        XLoad("search", "")
    elseif sId == "notifs" then
        XLoad("notifs")
    elseif sId == "me" then
        X.target = nil
        XLoad("profile", "")
    else
        XLoad("home")
    end
    LP.Render(true)
end

-- Creation ou modification du compte (X ou Snap)
local function SetupForm(ctx, t)
    ctx.bNoRefill = true
    Scroll(ctx, function(v)
        AddHero(v, Trim(t.state.setupName) ~= "" and t.state.setupName or S.me.name, t.subtitle)
        local vList = AddList(v)
        local p = PhotoById(t.state.setupPhoto)
        AddRow(vList, { glyph = "image", title = (tonumber(t.state.setupPhoto) or 0) > 0 and ("Photo du " .. (p and FmtDate(p.taken) or "...")) or "Choisir une photo de profil",
            titleCol = COL.Blue, chev = true, onClick = t.onPickPhoto })
        AddSpace(v, U.p8)
        local tEntries = AddFields(v, {
            { label = "@", placeholder = t.handleHint, max = 15, value = t.state.setupHandle },
            { label = "Nom", placeholder = "Nom affiché", max = 24, value = t.state.setupName ~= "" and t.state.setupName or S.me.name },
        }, R(4))
        local vHandle, vName = tEntries[1], tEntries[2]
        -- identifiant : minuscules, chiffres et _ seulement
        vHandle.OnChange = function(self, sValue)
            if self.bFormatting then return end
            local sClean = string.lower(sValue):gsub("[^a-z0-9_]", "")
            t.state.setupHandle = sClean
            if sClean ~= sValue then
                self.bFormatting = true
                self.vEntry:SetText(sClean)
                self.vEntry:SetCaretPos(#sClean)
                self.bFormatting = false
            end
        end
        vName.OnChange = function(_, sValue) t.state.setupName = sValue end
        if t.state.err then AddText(v, t.state.err, FNT.M8, COL.Red, TEXT_ALIGN_LEFT, U.p5, 0, U.p9) end
        AddSpace(v, U.p8)
        AddButton(v, t.button, "blue", function()
            local sHandle = Trim(t.state.setupHandle)
            if #sHandle < 3 then
                t.state.err = t.shortError
                LP.Render(true)
                return
            end
            t.state.err = nil
            local sName = Trim(t.state.setupName)
            if sName == "" then sName = S.me.name end
            t.onSave(sHandle, sName, tostring(t.state.setupPhoto or 0))
        end)
        AddSpace(v, U.p10)
    end)
end

SCREENS.x = function(ctx)
    local tSub = S.sub
    if not X.me then
        if not X.loading and not X.asked then
            X.asked = true
            XLoad("home")
        end
        if tSub and tSub.name == "xavatar" then
            Header(ctx, "Photo de profil", { back = "Retour" })
            Scroll(ctx, function(v) FillPhotoPick(v, function(iId) X.setupPhoto = iId S.sub = nil LP.Render() end, "Aucune photo") end)
            return
        end
        Header(ctx, "X")
        SetupForm(ctx, { state = X, subtitle = "Bienvenue sur X", handleHint = "identifiant", button = "Créer mon compte",
            shortError = "L'identifiant fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "xavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.XProfile(h, n, ph) end })
        return
    end

    if tSub and (tSub.name == "xpick" or tSub.name == "xavatar") then
        local bAvatar = tSub.name == "xavatar"
        Header(ctx, bAvatar and "Photo de profil" or "Photo", { back = "Retour" })
        Scroll(ctx, function(v)
            FillPhotoPick(v, function(iId)
                if bAvatar then
                    X.setupPhoto = iId
                    S.sub = { name = "xedit" }
                else
                    X.pickPhoto = iId
                    S.sub = { name = "xcompose", param = X.composeReply or 0 }
                end
                LP.Render()
            end, bAvatar and "Aucune photo" or nil)
        end)
        return
    end

    if tSub and tSub.name == "xcompose" then
        local iReply = tonumber(tSub.param) or 0
        X.composeReply = iReply
        Header(ctx, iReply > 0 and "Répondre" or "Publier", { back = "Annuler" })
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p2)
            if iReply > 0 and X.replyHandle then AddText(v, "En réponse à @" .. tostring(X.replyHandle), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p4, U.p2) end
            local vText = AddArea(v, "Quoi de neuf ?", 280, X.draft, R(8), function(s) X.draft = s end)
            FocusLater(vText)
            AddSpace(v, U.p6)
            AddPhotoLine(v, X.pickPhoto, function() S.sub = { name = "xpick" } LP.Render() end, function() X.pickPhoto = 0 LP.Render(true) end)
            AddSpace(v, U.p8)
            AddButton(v, "Publier", "blue", function()
                local sText = Trim(X.draft)
                if sText == "" and (tonumber(X.pickPhoto) or 0) == 0 then return end
                Bridge.XPost(sText, tostring(X.pickPhoto or 0), tostring(iReply))
            end)
            AddText(v, "280 caractères au maximum. Votre identifiant est visible de tous.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p6, 0, U.p2)
        end)
        return
    end

    if tSub and tSub.name == "xedit" then
        Header(ctx, "Mon profil", { back = "Retour" })
        if X.setupHandle == "" then X.setupHandle = tostring(X.me.handle or "") end
        if X.setupName == "" then X.setupName = tostring(X.me.name or "") end
        SetupForm(ctx, { state = X, subtitle = "@" .. tostring(X.me.handle or ""), handleHint = "identifiant", button = "Enregistrer",
            shortError = "L'identifiant fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "xavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.XProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "xthread" then
        Header(ctx, "Publication", { back = "Retour" })
        Scroll(ctx, function(v)
            if not X.thread or not istable(X.thread.post) then AddEmpty(v, nil, "Chargement...") return end
            AddXPost(v, X.thread.post)
            AddSection(v, "Réponses")
            if #X.thread.list == 0 then AddEmpty(v, nil, "Aucune réponse", nil, R(1)) end
            for _, p in ipairs(X.thread.list) do AddXPost(v, p) end
            AddSpace(v, U.p10)
        end)
        return
    end

    local sView = X.view or "home"
    local sTab = (sView == "following") and "home" or sView
    if sView == "search" then
        Header(ctx, "Rechercher")
        local vBar = ctx.vApp:Add("DPanel")
        vBar:Dock(TOP)
        vBar:SetTall(R(3.4))
        vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
        vBar.Paint = NoPaint
        local vQ = MakeEntry(vBar, { placeholder = "Rechercher sur X (Entrée)", max = 40, value = X.query or "", icon = "search", bg = COL.Card })
        vQ:Dock(FILL)
        vQ.OnEnter = function(_, sValue)
            X.query = Trim(sValue)
            XLoad("search", X.query)
        end
    elseif sView == "notifs" then
        Header(ctx, "Notifications")
    elseif sView == "me" then
        Header(ctx, "Profil")
    else
        Header(ctx, "X", { icon = "plus", onAction = function()
            X.draft = ""
            S.sub = { name = "xcompose", param = 0 }
            LP.Render()
        end })
    end
    Tabs(ctx, XT, sTab, XPickTab)

    Scroll(ctx, function(v)
        if sView == "search" then
            if X.query ~= "" then
                if #X.list == 0 then AddEmpty(v, nil, X.loading and "Recherche..." or ("Aucun résultat pour « " .. X.query .. " »"), nil, R(2)) end
                for _, p in ipairs(X.list) do AddXPost(v, p) end
            else
                AddSection(v, "Tendances")
                if #X.trends == 0 then AddEmpty(v, nil, "Pas encore de tendance.", nil, R(1.5)) return end
                local vList = AddList(v)
                for _, t in ipairs(X.trends) do
                    local sTag = "#" .. tostring(t.tag)
                    local n = tonumber(t.n) or 0
                    AddRow(vList, { title = sTag, titleCol = COL.Blue, sub = n .. " publication" .. (n > 1 and "s" or ""), onClick = function()
                        X.query = sTag
                        XLoad("search", sTag)
                        LP.Render(true)
                    end })
                end
            end
        elseif sView == "notifs" then
            if #X.notifs == 0 then AddEmpty(v, "bell", X.loading and "Chargement..." or "Aucune notification") return end
            local tLabel = { like = "a aimé votre publication", repost = "a reposté votre publication", reply = "a répondu à votre publication", follow = "a commencé à vous suivre" }
            local tIcon = { like = "heart", repost = "refresh", reply = "msg", follow = "userplus" }
            local tCol = { like = COL_PINK, repost = COL_RT, reply = COL.Blue, follow = COL.Blue }
            AddSpace(v, U.p2)
            local vList = AddList(v)
            for _, n in ipairs(X.notifs) do
                local iPost = n.post
                AddRow(vList, { glyph = tIcon[n.kind] or "bell", glyphCol = tCol[n.kind] or COL.White,
                    title = tostring(n.name or "?") .. " " .. (tLabel[n.kind] or ""), sub = (n.text and n.text ~= "") and tostring(n.text) or Ago(n.time),
                    onClick = (tonumber(iPost) or 0) > 0 and function() XOpen(iPost) end or nil })
            end
        elseif sView == "me" then
            local bMe = not X.target or X.target == X.mySteam
            local tFirst = X.list[1]
            local sName = bMe and tostring(X.me.name or "") or tostring(tFirst and tFirst.name or "?")
            local sHandle = bMe and tostring(X.me.handle or "") or tostring(tFirst and tFirst.handle or "?")
            AddHero(v, sName, "@" .. sHandle .. ((bMe and X.cert) and " · certifié" or ""))
            if bMe then
                AddButton(v, "Modifier le profil", "grey", function()
                    X.setupHandle, X.setupName, X.setupPhoto = "", "", 0
                    S.sub = { name = "xedit" }
                    LP.Render()
                end)
            else
                local sTarget = X.target
                AddButton(v, X.followed and "Abonné" or "Suivre", X.followed and "grey" or "blue", function() Bridge.XAction("follow", tostring(sTarget)) end)
            end
            AddSpace(v, U.p8)
            if #X.list == 0 then AddEmpty(v, nil, X.loading and "Chargement..." or "Aucune publication", nil, R(1)) end
            for _, p in ipairs(X.list) do AddXPost(v, p) end
        else
            AddChips(v, { { id = "home", name = "Tout" }, { id = "following", name = "Suivi(e)s" } }, sView, function(sId)
                X.view = sId
                X.list = {}
                XLoad(sId)
                LP.Render(true)
            end)
            if #X.list == 0 then
                AddEmpty(v, nil, X.loading and "Chargement..." or (sView == "following" and "Suivez des comptes pour voir leurs publications." or "Aucune publication pour le moment."), nil, R(2))
            end
            for _, p in ipairs(X.list) do AddXPost(v, p) end
        end
        AddSpace(v, U.p10)
    end)
end

-- =====================================================================
-- App Snap

S.sn = S.sn or { me = nil, mySteam = nil, cert = false, friends = {}, requests = {}, chat = nil, target = nil, loaded = false,
    capturing = false, ready = false, pick = {}, setupHandle = "", setupName = "", setupPhoto = 0, listAt = 0, err = nil }
local N = S.sn

local function SnRestoreLeft(f) return math.floor((tonumber(f.restoreIn) or 0) - (RealTime() - (N.listAt or RealTime()))) end
local function SnCanRestore(f) return (tonumber(f.lost) or 0) > 0 and SnRestoreLeft(f) > 0 end
local function SnLeft(s)
    s = math.max(0, s or 0)
    local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
    return h > 0 and (h .. " h " .. string.format("%02d", m)) or (m .. " min")
end

local function SnFriend(sSteam)
    for _, f in ipairs(N.friends) do if f.steam == sSteam then return f end end
end

function SP.snap(d)
    if not istable(d) then return end
    if d.kind == "profile" then
        N.cert = d.cert == true
        N.me = istable(d.user) and d.user or nil
        N.mySteam = d.steam or N.mySteam
        if S.sub and S.sub.name == "snedit" then S.sub = nil end
        if S.app == "snap" then LP.Render(true) end
        return
    end
    if d.kind == "profile_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) return end
        N.err = tostring(d.error or "Impossible.")
        if S.app == "snap" then LP.Render(true) end
        return
    end
    if d.kind == "friend_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) else LP.Alert({ title = "Snap", text = tostring(d.error or ""), cancel = false }) end
        return
    end
    if d.kind == "restored" then
        LP.ShowBanner("snap", "Snap", "Flammes rallumées : " .. tostring(d.streak or 0) .. " jours")
        return
    end
    if d.kind == "list" then
        N.friends = istable(d.friends) and d.friends or {}
        N.requests = istable(d.requests) and d.requests or {}
        N.loaded = true
        N.listAt = RealTime()
        if IsValid(LP.vAlert) and LP.tAlert and LP.tAlert.bSnapAdd then LP.CloseAlert() end
    elseif d.kind == "chat" then
        N.chat = { target = d.target, list = istable(d.list) and d.list or {} }
        K.DropNotifs(function(t) return t.app == "snap" and istable(t.target) and istable(t.target.sub) and t.target.sub.param == d.target end)
    elseif d.kind == "captured" then
        N.capturing = false
        N.ready = true
        S.app = "snap"
        S.sub = { name = "snsend" }
    elseif d.kind == "capture_error" then
        N.capturing = false
        LP.Alert({ title = "Snap", text = tostring(d.error or "Envoi impossible."), cancel = false })
    elseif d.kind == "sent" then
        N.ready = false
        N.pick = {}
        if S.app == "snap" then S.sub = nil end
        local n = tonumber(d.n) or 0
        LP.ShowBanner("snap", "Snap", "Envoyé à " .. n .. " ami" .. (n > 1 and "s" or ""))
    elseif d.kind == "open" then
        -- un snap ne se regarde qu'une fois : il s'ouvre dans le navigateur Steam
        if not IsHttp(d.url) then
            LP.Alert({ title = "Snap", text = "Cette photo a déjà été vue.", cancel = false })
        else
            gui.OpenURL(d.url)
        end
        if N.chat and N.chat.target then
            local sTarget = N.chat.target
            timer.Simple(1, function() Bridge.SnapChat(sTarget) end)
        end
        return
    else
        return
    end
    if S.app == "snap" then LP.Render() end
end

function SP.snapCapturing()
    N.capturing = true
    if S.app == "snap" then LP.Render(true) end
end

-- Badge de l'accueil : demandes + messages non lus
local fcBaseBadges = LP.UpdateBadges
function LP.UpdateBadges()
    fcBaseBadges()
    local n = #N.requests
    for _, f in ipairs(N.friends) do n = n + (tonumber(f.unread) or 0) end
    LP.tBadges.snap = n > 0 and (n > 99 and "99+" or tostring(n)) or nil
    local nx = tonumber(X.badge) or 0
    LP.tBadges.x = nx > 0 and (nx > 99 and "99+" or tostring(nx)) or nil
end

local function SnChat(sSteam)
    N.target = sSteam
    N.chat = nil
    S.sub = { name = "snchat", param = sSteam }
    Bridge.SnapChat(sSteam)
    LP.Render()
end

SCREENS.snap = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "snavatar" then
        Header(ctx, "Photo de profil", { back = "Retour" })
        Scroll(ctx, function(v)
            FillPhotoPick(v, function(iId)
                N.setupPhoto = iId
                S.sub = N.me and { name = "snedit" } or nil
                LP.Render()
            end, "Aucune photo")
        end)
        return
    end

    if not N.me then
        if not N.loaded then
            N.loaded = true
            Bridge.SnapList()
        end
        Header(ctx, "Snap")
        SetupForm(ctx, { state = N, subtitle = "Bienvenue sur Snap", handleHint = "pseudo", button = "Créer mon compte",
            shortError = "Le pseudo fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "snavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.SnapProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "snedit" then
        Header(ctx, "Mon profil", { back = "Retour" })
        if N.setupHandle == "" then N.setupHandle = tostring(N.me.handle or "") end
        if N.setupName == "" then N.setupName = tostring(N.me.name or "") end
        SetupForm(ctx, { state = N, subtitle = "@" .. tostring(N.me.handle or ""), handleHint = "pseudo", button = "Enregistrer",
            shortError = "Le pseudo fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "snavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.SnapProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "snsend" then
        Header(ctx, "Envoyer à...", { back = "Annuler" })
        Scroll(ctx, function(v)
            AddText(v, "À qui envoyer ce snap ?", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            if #N.friends == 0 then AddEmpty(v, "users", "Aucun ami", "Ajoutez d'abord des amis.", R(1)) return end
            local vList = AddList(v)
            for _, f in ipairs(N.friends) do
                local sSteam = f.steam
                local iStreak = tonumber(f.streak) or 0
                AddRow(vList, { avatar = f.name, title = f.name, sub = "@" .. tostring(f.handle or "") .. (iStreak > 0 and (" · " .. iStreak .. " j de flammes") or ""),
                    switch = function() return N.pick[sSteam] == true end,
                    onClick = function() N.pick[sSteam] = (not N.pick[sSteam]) or nil end })
            end
            AddSpace(v, U.p8)
            AddButton(v, "Envoyer", "blue", function()
                local tIds = {}
                for sSteam in pairs(N.pick) do tIds[#tIds + 1] = sSteam end
                if #tIds == 0 then LP.Alert({ title = "Snap", text = "Choisissez au moins un ami.", cancel = false }) return end
                Bridge.SnapSend("snap", table.concat(tIds, ","), "")
            end)
            AddSpace(v, U.p10)
        end)
        return
    end

    if tSub and tSub.name == "snchat" then
        local sTarget = tostring(tSub.param or N.target or "")
        local f = SnFriend(sTarget)
        Header(ctx, f and f.name or "@?", { back = "Snap", icon = "image", onAction = function() Bridge.SnapCamera() end })
        local vEntry = AddChatBar(ctx, { placeholder = "Message", max = 200, onSend = function(sText)
            Bridge.SnapSend("text", sTarget, sText)
            timer.Simple(0.4, function() Bridge.SnapChat(sTarget) end)
        end })
        ctx.bStickBottom = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            local tList = (N.chat and N.chat.target == sTarget) and N.chat.list or {}
            if not N.chat then AddEmpty(v, nil, "Chargement...", nil, R(2)) return end
            if #tList == 0 then AddEmpty(v, "image", "Rien pour le moment", "Envoyez le premier snap.", R(2)) end
            for _, m in ipairs(tList) do
                if m.kind == "photo" then
                    local bDone = m.opened or m.mine
                    local sText = m.mine and (m.opened and "Ouvert" or "Envoyé") or (m.opened and "Ouvert" or "Appuyez pour voir")
                    local iId = m.id
                    AddBubble(v, { text = sText, mine = m.mine, time = m.time, icon = "image", bg = (not bDone) and COL.Red or nil,
                        onClick = (not bDone) and function() Bridge.SnapOpen(tostring(iId)) end or nil })
                else
                    AddBubble(v, { text = m.text, mine = m.mine, time = m.time })
                end
            end
            AddSpace(v, U.p10)
        end)
        ctx.vScroll.iWait = 2
        ctx.vScroll.bToBottom = true
        FocusLater(vEntry)
        return
    end

    if not N.loaded then
        N.loaded = true
        Bridge.SnapList()
    end
    Header(ctx, "Snap", { action = "+ Ami", onAction = function()
        LP.Alert({ title = "Ajouter un ami", text = "Entrez son pseudo Snap.", input = "pseudo", max = 15, ok = "Ajouter", keepOpen = true, bSnapAdd = true,
            validate = function(s) return #(tostring(s):gsub("[^%w_]", "")) < 3 and "Pseudo trop court." or nil end,
            cb = function(s) Bridge.SnapFriend("add", tostring(s)) timer.Simple(0.6, function() if LP.tAlert and LP.tAlert.bSnapAdd and not LP.sAlertErr then LP.CloseAlert() end end) end })
    end })
    local vBottom = ctx.vApp:Add("DPanel")
    vBottom:Dock(BOTTOM)
    vBottom:SetTall(U.btnH + U.p4 + U.homeZone)
    vBottom:DockPadding(U.p10, U.p4, U.p10, U.homeZone)
    vBottom.Paint = NoPaint
    ctx.bBottom = true
    AddButton(vBottom, N.capturing and "Envoi de la photo..." or "Prendre un snap", "blue", function() Bridge.SnapCamera() end)

    Scroll(ctx, function(v)
        AddSpace(v, U.p2)
        local vMe = AddList(v)
        AddRow(vMe, { avatar = N.me.name, avatarCol = COL.AvatarMe, title = tostring(N.me.name or "") .. (N.cert and " (certifié)" or ""), sub = "@" .. tostring(N.me.handle or "") .. " · modifier mon profil", chev = true,
            onClick = function()
                N.setupHandle, N.setupName, N.setupPhoto = "", "", 0
                S.sub = { name = "snedit" }
                LP.Render()
            end })

        if #N.requests > 0 then
            AddSection(v, "Demandes reçues")
            local vReq = AddList(v)
            for _, q in ipairs(N.requests) do
                local sSteam = q.steam
                AddRow(vReq, { avatar = q.name, title = q.name, sub = "@" .. tostring(q.handle or ""), action = "Accepter", onAction = function() Bridge.SnapFriend("accept", sSteam) end })
            end
        end

        if #N.friends == 0 then
            AddEmpty(v, "users", "Aucun ami pour l'instant", "Ajoutez vos amis avec « + Ami » et leur pseudo, puis envoyez-vous une photo chacun dans la journée : c'est comme ça que les flammes démarrent.", R(1.5))
            return
        end
        AddSection(v, "Mes amis (" .. #N.friends .. ")")
        local vList = AddList(v)
        for _, f in ipairs(N.friends) do
            local sSteam = f.steam
            local iUnread = tonumber(f.unread) or 0
            local iTexts = tonumber(f.utext) or 0
            local iPhotos = math.max(0, iUnread - iTexts)
            local sSub
            if iUnread > 0 then
                if iPhotos > 0 then
                    sSub = iPhotos .. " nouveau" .. (iPhotos > 1 and "x" or "") .. " snap" .. (iPhotos > 1 and "s" or "") .. (iTexts > 0 and (" · " .. iTexts .. " message" .. (iTexts > 1 and "s" or "")) or "")
                else
                    sSub = iTexts .. " nouveau" .. (iTexts > 1 and "x" or "") .. " message" .. (iTexts > 1 and "s" or "")
                end
            else
                sSub = (tonumber(f.last) or 0) > 0 and ("Vu il y a " .. Ago(f.last)) or ("@" .. tostring(f.handle or ""))
            end
            local iStreak = tonumber(f.streak) or 0
            local tRow = { avatar = f.name, title = f.name, sub = sSub, dot = iUnread > 0 and (iPhotos > 0 and COL.Red or COL.Blue) or false,
                onClick = function() SnChat(sSteam) end }
            if SnCanRestore(f) then
                tRow.action = "Rallumer"
                tRow.onAction = function()
                    local iLost, iPrice = tonumber(f.lost) or 0, tonumber(f.lostPrice) or 0
                    LP.Alert({ title = "Rallumer les flammes",
                        text = "Vos " .. iLost .. " jour" .. (iLost > 1 and "s" or "") .. " de flammes avec " .. tostring(f.name) .. " sont perdus. Rallumez-les pour vous deux contre "
                            .. iPrice .. " Suncoins. Il reste " .. SnLeft(SnRestoreLeft(f)) .. " pour le faire. Ensuite, envoyez-vous chacun un snap dans les 24 h.",
                        ok = "Payer " .. iPrice .. " Suncoins", cb = function() Bridge.SnapFriend("restore", sSteam) end })
                end
            elseif iStreak > 0 then
                tRow.right = iStreak .. " j"
                tRow.rightCol = COL.Orange
            end
            AddRow(vList, tRow)
        end
        AddText(v, "Les flammes : envoyez-vous un snap chacun dans la même journée pour faire monter le compteur.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Annonces et Darknet (meme moteur)

local AD_CATS = {
    { id = "tous", name = "Tout" }, { id = "vehicule", name = "Véhicules" }, { id = "arme", name = "Armes" },
    { id = "immo", name = "Immobilier" }, { id = "objet", name = "Objets" }, { id = "service", name = "Services" },
    { id = "autre", name = "Autre" },
}
local DK_CATS = {
    { id = "tous", name = "Tout" }, { id = "dark_arme", name = "Armes" }, { id = "dark_drogue", name = "Drogues" },
    { id = "dark_service", name = "Services" }, { id = "dark_objet", name = "Objets volés" }, { id = "dark_autre", name = "Autre" },
}

local function CatName(tCats, sId)
    for _, t in ipairs(tCats) do if t.id == sId then return t.name end end
    return "Autre"
end

S.ad = S.ad or { list = {}, cat = "tous", query = "", loaded = false, loading = false, pickPhoto = 0, staff = false,
    draft = { title = "", text = "", price = "", cat = "objet" } }
S.dk = S.dk or { list = {}, cat = "tous", query = "", loaded = false, loading = false, pickPhoto = 0, staff = false, handle = "", name = "",
    draft = { title = "", text = "", price = "", cat = "dark_arme" }, taps = 0, tapT = 0 }
local AD, DK = S.ad, S.dk

local function AdLoad()
    AD.loading = true
    Bridge.Ads(AD.cat, AD.query)
end

local function DkLoad()
    DK.loading = true
    Bridge.Dark(DK.cat, DK.query)
end

function SP.ads(d)
    if not istable(d) then return end
    if d.error then
        AD.loading = false
        LP.Alert({ title = "Annonce refusée", text = tostring(d.error), cancel = false })
        return
    end
    if d.posted then
        AD.draft = { title = "", text = "", price = "", cat = AD.draft.cat }
        AD.pickPhoto = 0
        if S.app == "ads" then S.sub = nil end
        AdLoad()
        LP.Render(true)
        return
    end
    if d.deleted then
        if S.app == "ads" then S.sub = nil end
        AdLoad()
        LP.Render(true)
        return
    end
    AD.list = istable(d.list) and d.list or {}
    AD.staff = d.staff == true
    AD.loaded, AD.loading = true, false
    if S.app == "ads" then LP.Render() end
end

function SP.dark(d)
    if not istable(d) then return end
    if d.error then
        DK.loading = false
        LP.Alert({ title = "Darknet", text = tostring(d.error), cancel = false })
        return
    end
    if d.contacted then
        LP.Alert({ title = "Message envoyé", text = "Votre SMS est parti vers " .. tostring(d.contacted) .. ". La suite se passe dans Messages.", cancel = false })
        return
    end
    -- premiere reponse : l'ecran peut basculer sur le choix du pseudo
    local bRebuild = not DK.loaded
    if d.handleSet then
        DK.handle = tostring(d.handleSet)
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if d.posted then
        DK.draft = { title = "", text = "", price = "", cat = DK.draft.cat }
        DK.pickPhoto = 0
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if d.deleted then
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if istable(d.list) then DK.list = d.list end
    if isstring(d.handle) then DK.handle = d.handle end
    DK.staff = d.staff == true
    DK.loaded, DK.loading = true, false
    if S.app == "darknet" then LP.Render(bRebuild) end
end

-- Liste commune : recherche, categories, annonces
local function AdBuildList(ctx, t)
    local vBar = ctx.vApp:Add("DPanel")
    vBar:Dock(TOP)
    vBar:SetTall(R(3.4))
    vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
    vBar.Paint = NoPaint
    local vQ = MakeEntry(vBar, { placeholder = t.searchHint, max = 40, value = t.state.query, icon = "search", bg = COL.Card })
    vQ:Dock(FILL)
    vQ.OnChange = function(_, sValue)
        t.state.query = sValue
        timer.Create("SunsetPhone:LuaAdSearch", 0.35, 1, t.load)
    end
    if t.bottom then t.bottom(ctx) end
    Scroll(ctx, function(v)
        AddChips(v, t.cats, t.state.cat, function(sId)
            t.state.cat = sId
            t.load()
            LP.Render()
        end)
        if not t.state.loaded then AddEmpty(v, nil, t.loadingText, nil, R(2)) return end
        if #t.state.list == 0 then
            AddEmpty(v, t.emptyIcon, t.emptyText, (t.state.query ~= "" or t.state.cat ~= "tous") and "Essayez une autre recherche." or "Publiez la première avec le +.", R(2))
            return
        end
        local vList = AddList(v)
        for _, a in ipairs(t.state.list) do
            local iId = a.id
            local iPrice = tonumber(a.price) or 0
            AddRow(vList, { glyph = t.glyph, glyphCol = t.glyphCol, title = a.title,
                sub = (iPrice > 0 and Money(iPrice) or "À débattre") .. " · " .. tostring(a.seller or "") .. " · " .. CatName(t.cats, a.cat) .. " · il y a " .. Ago(a.time),
                right = a.mine and "Mon annonce" or nil, rightCol = COL.Blue, chev = true,
                onClick = function() S.sub = { name = t.detailSub, param = iId } LP.Render() end })
        end
        AddSpace(v, U.p10)
    end)
end

local function AdFind(tList, vId)
    for _, a in ipairs(tList) do if tostring(a.id) == tostring(vId) then return a end end
end

-- Fiche d'une annonce (commune)
local function AdFillDetail(v, a, t)
    if not a then AddEmpty(v, nil, t.goneText) return end
    AddSpace(v, U.p4)
    local iPrice = tonumber(a.price) or 0
    AddText(v, iPrice > 0 and Money(iPrice) or "Prix à débattre", FNT.B15, COL.Green, TEXT_ALIGN_LEFT, 0, U.p2, U.p2)
    AddText(v, a.title, FNT.B12, COL.White, TEXT_ALIGN_LEFT, 0, U.p2, U.p2)
    AddText(v, CatName(t.cats, a.cat) .. " · publiée il y a " .. Ago(a.time), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
    if a.text and a.text ~= "" then AddText(v, a.text, FNT.M1, COL.White, TEXT_ALIGN_LEFT, 0, U.p6, U.p2) end
    if IsHttp(a.url) then
        local sUrl = a.url
        AddButton(v, "Voir la photo", "grey", function() OpenImage(sUrl) end)
    end
    AddSection(v, "Vendeur")
    local vList = AddList(v)
    t.sellerRow(vList, a)
    AddSpace(v, U.p9)
    t.buttons(v, a)
    AddSpace(v, U.p10)
end

-- Formulaire commun (titre, prix, categorie, description, photo)
local function AdFillForm(v, t)
    local tDraft = t.state.draft
    AddSpace(v, U.p2)
    AddFields(v, {
        { label = "Titre", placeholder = t.titleHint, max = 48, value = tDraft.title, onChange = function(s) tDraft.title = s end },
        { label = "Prix", placeholder = "0 pour à débattre", max = 12, value = tDraft.price, digits = true, onChange = function(s) tDraft.price = s end },
    })
    AddSection(v, "Catégorie")
    local tCats = {}
    for i = 2, #t.cats do tCats[#tCats + 1] = t.cats[i] end
    AddChips(v, tCats, tDraft.cat, function(sId)
        tDraft.cat = sId
        LP.Render(true)
    end)
    AddSection(v, "Description")
    AddArea(v, t.descHint, 240, tDraft.text, R(6), function(s) tDraft.text = s end)
    AddSpace(v, U.p7)
    AddPhotoLine(v, t.state.pickPhoto, function() S.sub = { name = t.pickSub } LP.Render() end, function() t.state.pickPhoto = 0 LP.Render(true) end)
    AddSpace(v, U.p9)
    AddButton(v, t.publishLabel, "blue", function()
        if Trim(tDraft.title) == "" then LP.Alert({ title = "Titre manquant", text = "Donnez un titre à votre annonce.", cancel = false }) return end
        t.publish(tDraft.title, tDraft.text, tostring(tonumber(tDraft.price) or 0), tDraft.cat, tostring(t.state.pickPhoto or 0))
    end)
    AddText(v, t.note, FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p7, U.p10, U.p2)
end

SCREENS.ads = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "ad" then
        Header(ctx, "Annonce", { back = "Annonces" })
        Scroll(ctx, function(v)
            AdFillDetail(v, AdFind(AD.list, tSub.param), {
                cats = AD_CATS, goneText = "Cette annonce n'existe plus.",
                sellerRow = function(vList, a) AddRow(vList, { avatar = a.seller, title = a.seller, sub = ShowNum(a.number) }) end,
                buttons = function(vB, a)
                    local sNum, iId = CleanNum(a.number), a.id
                    AddButton(vB, "Contacter par SMS", "blue", function() if sNum ~= "" then K.ACT.OpenConv(sNum) end end)
                    AddSpace(vB, U.p5)
                    AddButton(vB, "Appeler le vendeur", "", function() K.ACT.Call(sNum) end)
                    if a.mine or AD.staff then
                        AddSpace(vB, U.p5)
                        AddButton(vB, a.mine and "Retirer mon annonce" or "Retirer (modération)", "red", function()
                            LP.Alert({ title = "Retirer cette annonce ?", text = "Elle disparaîtra pour tout le monde.", ok = "Retirer", danger = true, cb = function() Bridge.AdDelete(tostring(iId)) end })
                        end)
                    end
                end,
            })
        end)
        return
    end
    if tSub and tSub.name == "adpick" then
        Header(ctx, "Photo", { back = "Retour", onBack = function() S.sub = { name = "adnew" } LP.Render() end })
        Scroll(ctx, function(v) FillPhotoPick(v, function(iId) AD.pickPhoto = iId S.sub = { name = "adnew" } LP.Render() end) end)
        return
    end
    if tSub and tSub.name == "adnew" then
        Header(ctx, "Nouvelle annonce", { back = "Annonces" })
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AdFillForm(v, { state = AD, cats = AD_CATS, titleHint = "Ce que vous vendez", descHint = "Décrivez votre article, où vous retrouver...",
                pickSub = "adpick", publishLabel = "Publier l'annonce",
                note = "Votre nom et votre numéro sont joints à l'annonce. 5 annonces maximum, retirées automatiquement au bout d'une semaine.",
                publish = Bridge.AdPost })
        end)
        return
    end
    Header(ctx, "Annonces", { icon = "plus", onAction = function() S.sub = { name = "adnew" } LP.Render() end })
    if not AD.loaded and not AD.loading then AdLoad() end
    AdBuildList(ctx, { state = AD, cats = AD_CATS, load = AdLoad, searchHint = "Rechercher une annonce", loadingText = "Chargement des annonces...",
        emptyIcon = "tag", emptyText = "Aucune annonce", glyph = "tag", detailSub = "ad" })
end

local function PaintDarkExit(self, w, h)
    draw.RoundedBox(U.btnR, 0, 0, w, h, self:IsHovered() and COL_DARK or COL.Card)
    draw.SimpleText("QUITTER LE RÉSEAU", FNT.B7, w / 2, h / 2, COL.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- Pied du Darknet : un tap ferme le reseau et ramene a l'accueil
local function DarkExit(ctx)
    local vBottom = ctx.vApp:Add("DPanel")
    vBottom:Dock(BOTTOM)
    vBottom:SetTall(R(2.4) + U.p4 + U.homeZone)
    vBottom:DockPadding(U.p10, U.p4, U.p10, U.homeZone)
    vBottom.Paint = NoPaint
    ctx.bBottom = true
    local b = vBottom:Add("DButton")
    b:Dock(FILL)
    b:SetText("")
    b:SetCursor("hand")
    b.DoClick = function() LP.Blur() LP.GoHome() end
    b.Paint = PaintDarkExit
end

SCREENS.darknet = function(ctx)
    local tSub = S.sub
    if not DK.loaded and not DK.loading then DkLoad() end
    local tBack = { back = "Retour" }

    if DK.loaded and DK.handle == "" then
        Header(ctx, "Darknet")
        DarkExit(ctx)
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AddEmpty(v, "skull", "DARKNET", "Ici personne ne porte son nom. Choisissez un pseudo : c'est lui qui signera vos annonces. Lettres, chiffres, _ et - seulement.", R(1.5))
            local tEntries = AddFields(v, { { label = "Pseudo", placeholder = "pseudo", max = 16, value = DK.name, onChange = function(s) DK.name = s end } })
            FocusLater(tEntries[1])
            AddSpace(v, U.p8)
            AddButton(v, "Entrer sur le réseau", "blue", function()
                local sName = Trim(DK.name)
                if #sName < 3 then LP.Alert({ title = "Darknet", text = "Au moins 3 caractères.", cancel = false }) return end
                Bridge.DarkHandle(sName)
            end)
            AddText(v, "Le staff voit qui se cache derrière chaque pseudo.", FNT.M8, COL.Grey, TEXT_ALIGN_CENTER, U.p8, 0, U.p2)
        end)
        return
    end

    if tSub and tSub.name == "dk" then
        Header(ctx, "Annonce", tBack)
        DarkExit(ctx)
        Scroll(ctx, function(v)
            AdFillDetail(v, AdFind(DK.list, tSub.param), {
                cats = DK_CATS, goneText = "Cette annonce a disparu du réseau.",
                sellerRow = function(vList, a)
                    local sSub = "pseudo · identité masquée"
                    if DK.staff and a.authorSteam then sSub = tostring(a.authorNick or "") .. " · " .. tostring(a.authorSteam) end
                    local sSteam = a.authorSteam
                    AddRow(vList, { icon = "skull", iconBg = COL.Card2, title = a.seller, sub = sSub,
                        onClick = (DK.staff and sSteam) and function() K.ACT.Copy(tostring(sSteam)) end or nil })
                end,
                buttons = function(vB, a)
                    local iId, sSeller = a.id, tostring(a.seller or "")
                    if not a.mine then
                        AddButton(vB, "Contacter le vendeur", "blue", function()
                            LP.Alert({ title = "Contacter " .. sSeller, text = "Un SMS sera envoyé au vendeur depuis votre numéro. Continuer ?", ok = "Écrire", cb = function() Bridge.DarkContact(tostring(iId)) end })
                        end)
                    end
                    if a.mine or DK.staff then
                        AddSpace(vB, U.p5)
                        AddButton(vB, a.mine and "Retirer mon annonce" or "Retirer (modération)", "red", function()
                            LP.Alert({ title = "Retirer cette annonce ?", text = "Elle disparaît du réseau.", ok = "Retirer", danger = true, cb = function() Bridge.DarkDelete(tostring(iId)) end })
                        end)
                    end
                end,
            })
        end)
        return
    end
    if tSub and tSub.name == "dkpick" then
        Header(ctx, "Photo", { back = "Retour", onBack = function() S.sub = { name = "dknew" } LP.Render() end })
        DarkExit(ctx)
        Scroll(ctx, function(v) FillPhotoPick(v, function(iId) DK.pickPhoto = iId S.sub = { name = "dknew" } LP.Render() end) end)
        return
    end
    if tSub and tSub.name == "dknew" then
        Header(ctx, "Publier", tBack)
        DarkExit(ctx)
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AdFillForm(v, { state = DK, cats = DK_CATS, titleHint = "Ce que vous proposez", descHint = "Détails, point de rendez-vous...",
                pickSub = "dkpick", publishLabel = "Publier sur le réseau",
                note = "Signée de votre pseudo, jamais de votre nom. 5 annonces maximum, retirées au bout d'une semaine.",
                publish = Bridge.DarkPost })
        end)
        return
    end

    Header(ctx, "Darknet", { icon = "plus", onAction = function() S.sub = { name = "dknew" } LP.Render() end })
    AdBuildList(ctx, { state = DK, cats = DK_CATS, load = DkLoad, searchHint = "Rechercher", loadingText = "Connexion au réseau...",
        emptyIcon = "skull", emptyText = "Rien sur le réseau", glyph = "skull", glyphCol = COL.Red, detailSub = "dk",
        bottom = function(c)
            DarkExit(c)
            local vWho = c.vApp:Add("DPanel")
            vWho:Dock(BOTTOM)
            vWho:SetTall(R(3.4))
            vWho:DockPadding(U.p10, 0, U.p10, U.p4)
            vWho.Paint = NoPaint
            local vList = AddList(vWho)
            AddRow(vList, { icon = "skull", iconBg = COL_DARK, title = "Connecté en tant que " .. DK.handle, action = "Changer", onAction = function()
                LP.Alert({ title = "Pseudo", text = "Nouveau pseudo. Vos annonces en cours le prendront aussi.", input = "pseudo", value = DK.handle, max = 16, ok = "Changer", cb = function(s)
                    s = Trim(s)
                    if #s >= 3 then Bridge.DarkHandle(s) end
                end })
            end })
        end })
end

-- Sept taps sur l'heure en moins de quatre secondes ouvrent le reseau (sans l'intro animee)
function LP.OnClockTap()
    local fNow = RealTime()
    if fNow - (DK.tapT or 0) > 4 then DK.taps = 0 end
    DK.tapT = fNow
    DK.taps = (DK.taps or 0) + 1
    if DK.taps < 7 then return end
    DK.taps = 0
    SunsetPhone:PlaySound("unlock")
    DK.loaded = false
    LP.OpenApp("darknet")
end

