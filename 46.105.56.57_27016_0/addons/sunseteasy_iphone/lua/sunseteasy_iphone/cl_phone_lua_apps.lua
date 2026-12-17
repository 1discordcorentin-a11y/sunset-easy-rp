-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_phone_lua_apps.lua
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : Store, Printers, Securite,
    Famille, Gouvernement, Police

    Memes donnees que la page HTML (LuaSP.store, .printers, .security,
    .family, .fammsg, .gov, .police, .policefile), memes actions (Bridge).
    Les ecrans qui se rafraichissent tout seuls dans la page le font ici
    par ctx.fcTick (cl_phone_lua.lua), seulement tant qu'ils sont ouverts.

    Non repris (en version 64 bits uniquement) : l'apercu plein ecran d'un
    fond du Store (il chargerait l'image web entiere en memoire).
]]--

local K = SunsetPhone.LuaKit
if not K or not K.AddCard then return end

local LP, S, SP, SCREENS, Bridge = K.LP, K.S, K.SP, K.SCREENS, K.Bridge
local COL, U, FNT, R, FontH, Circle = K.COL, K.U, K.FNT, K.R, K.FontH, K.Circle
local AddSpace, AddText, AddSection, AddList, AddListText, AddRow = K.AddSpace, K.AddText, K.AddSection, K.AddList, K.AddListText, K.AddRow
local AddButton, AddEmpty = K.AddButton, K.AddEmpty
local Header, Tabs, Scroll, MakeEntry, NoPaint, Trim = K.Header, K.Tabs, K.Scroll, K.MakeEntry, K.NoPaint, K.Trim
local Money, Ago, AddChips, AddFields, AddChatBar, AddBubble, AddCard, AddStats = K.Money, K.Ago, K.AddChips, K.AddFields, K.AddChatBar, K.AddBubble, K.AddCard, K.AddStats

local COL_ALARM = Color(214, 48, 38)
local COL_WARN = Color(232, 110, 30)
local COL_CALM = Color(38, 108, 222)
local COL_FAM = Color(124, 58, 237)
local COL_POL = Color(52, 76, 196)
local COL_GOLD = Color(255, 194, 75)

-- Duree longue, lisible : 2 j 4 h, 3 h 20 min, 45 s
local function LongDur(iSec)
    iSec = math.max(0, math.floor(tonumber(iSec) or 0))
    local d, h, m, s = math.floor(iSec / 86400), math.floor(iSec % 86400 / 3600), math.floor(iSec % 3600 / 60), iSec % 60
    if d > 0 then return d .. " j" .. (h > 0 and (" " .. h .. " h") or "") end
    if h > 0 then return h .. " h" .. (m > 0 and (" " .. m .. " min") or "") end
    if m > 0 then return m .. " min" .. (s > 0 and (" " .. s .. " s") or "") end
    return s .. " s"
end

local function Plural(n, sWord, sPlural) return n .. " " .. ((n > 1) and (sPlural or (sWord .. "s")) or sWord) end

-- =====================================================================
-- Store (Suncoins)

S.st = S.st or { list = nil, coins = 0, admin = false, ready = true, loaded = false, refetched = false,
    form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }, wanted = "06 " }
local ST = S.st

local function StoreLoad() Bridge.Store() end

local fcBaseStore = SP.store
function SP.store(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Achat impossible", text = tostring(d.error), cancel = false }) end
    if d.bought then LP.Alert({ title = "C'est fait", text = tostring(d.bought), cancel = false }) end
    if istable(d.list) then ST.list = d.list end
    if isnumber(d.coins) then ST.coins = d.coins end
    ST.admin = d.admin == true
    ST.ready = d.ready ~= false
    if d.number and d.number ~= "" then S.me.number = tostring(d.number) end
    ST.loaded = true
    -- le catalogue sert aussi aux fonds d'ecran (cl_phone_lua.lua)
    if fcBaseStore then fcBaseStore(d) end
    -- reconstruction : l'ecran Boutique contient un champ (il ne se remplit pas seul)
    if S.app == "store" then LP.Render(true) end
end

local function StByType(sType)
    local tOut = {}
    for _, it in ipairs(ST.list or {}) do if it.type == sType then tOut[#tOut + 1] = it end end
    return tOut
end

local function StPrice(p)
    p = tonumber(p) or 0
    return p > 0 and (p .. " Suncoin" .. (p > 1 and "s" or "")) or "Gratuit"
end

-- Saisie d'un numero a choisir : prefixe fixe, chiffres groupes par deux
local function TypeNumPrefix(s)
    local sPrefix = tostring(SunsetPhone.Config.NumberPrefix or "06")
    local sDigits = tostring(s or ""):gsub("%D", "")
    local iLen = K.NumLen()
    if #sDigits > iLen and sDigits:sub(1, #sPrefix * 2) == sPrefix .. sPrefix then sDigits = sDigits:sub(#sPrefix + 1) end
    if sDigits:sub(1, #sPrefix) == sPrefix then sDigits = sDigits:sub(#sPrefix + 1)
    elseif sDigits:sub(1, 1) == "0" then sDigits = sDigits:sub(2) end
    return K.FmtNum(sPrefix .. sDigits:sub(1, iLen - #sPrefix))
end

local function Buy(it, sArg)
    LP.Alert({ title = "Acheter ?", text = tostring(it.name) .. " pour " .. StPrice(it.price) .. ".", ok = "Acheter", cb = function()
        Bridge.StoreBuy(tostring(it.id), sArg or "")
    end })
end

local function FillShop(v)
    AddSpace(v, U.p2)
    AddCard(v, { bg = Color(150, 104, 20), icon = "coin", top = "Vos Suncoins", title = tostring(ST.coins), sub = "Monnaie de la boutique du serveur, pas l'argent du jeu." })
    if not ST.ready then AddText(v, "La boutique Suncoins ne répond pas. Les achats sont indisponibles.", FNT.M8, COL.Red, TEXT_ALIGN_LEFT, 0, U.p6, U.p2) end

    local tNums = StByType("number")
    if #tNums > 0 then
        local it = tNums[1]
        AddSection(v, "Mon numéro")
        AddText(v, "Choisissez vous-même votre numéro : " .. K.NumLen() .. " chiffres, il ne doit pas être déjà pris. " .. StPrice(it.price) .. ".", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p5, U.p2)
        local tEntries = AddFields(v, { { label = "Numéro", placeholder = "06 12 34 56 78", max = K.NumLen() + 4, value = ST.wanted } })
        local vNum = tEntries[1]
        vNum.OnChange = function(self, sValue)
            if self.bFormatting then return end
            local sFmt = TypeNumPrefix(sValue)
            ST.wanted = sFmt
            if sFmt ~= sValue then
                self.bFormatting = true
                self.vEntry:SetText(sFmt)
                self.vEntry:SetCaretPos(#sFmt)
                self.bFormatting = false
            end
        end
        AddSpace(v, U.p5)
        AddButton(v, "Acheter ce numéro", "blue", function()
            local sNum = K.CleanNum(ST.wanted)
            if #sNum ~= K.NumLen() then
                LP.Alert({ title = "Numéro incomplet", text = "Il faut " .. K.NumLen() .. " chiffres.", cancel = false })
                return
            end
            LP.Alert({ title = "Acheter ce numéro ?", text = K.FmtNum(sNum) .. " pour " .. StPrice(it.price) .. ".", ok = "Acheter", cb = function()
                Bridge.StoreBuy(tostring(it.id), sNum)
            end })
        end)
    end

    local tCerts = StByType("cert")
    if #tCerts > 0 then
        AddSection(v, "Certification")
        local vList = AddList(v)
        for _, it in ipairs(tCerts) do
            AddRow(vList, { mat = K.AppIconById(it.file == "snap" and "snap" or "x"), title = it.name, sub = StPrice(it.price),
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end })
        end
    end

    AddSection(v, "Fonds d'écran")
    local tWalls = StByType("wall")
    if #tWalls == 0 then AddText(v, "Aucun fond d'écran en vente.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, 0, U.p2) end
    if #tWalls > 0 then
        local vList = AddList(v)
        for _, it in ipairs(tWalls) do
            AddRow(vList, { icon = "image", iconBg = COL.Indigo, title = it.name, sub = StPrice(it.price),
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end })
        end
    end

    AddSection(v, "Sonneries")
    local tRings = StByType("ring")
    if #tRings == 0 then AddText(v, "Aucune sonnerie en vente.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, 0, U.p2) end
    if #tRings > 0 then
        local vList = AddList(v)
        for _, it in ipairs(tRings) do
            local sFile = it.file
            AddRow(vList, { icon = "soundon", iconBg = COL.Blue, title = it.name, sub = StPrice(it.price) .. " · appuyer pour écouter",
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end,
                onClick = function() Bridge.PlayRing(sFile or "") end })
        end
    end
    AddSpace(v, U.p10)
end

local function FillMine(v)
    local tSet = SunsetPhone.Settings
    local tCerts, tWalls, tRings = {}, {}, {}
    for _, it in ipairs(ST.list or {}) do
        if it.owned then
            if it.type == "cert" then tCerts[#tCerts + 1] = it
            elseif it.type == "wall" then tWalls[#tWalls + 1] = it
            elseif it.type == "ring" then tRings[#tRings + 1] = it end
        end
    end
    if #tCerts + #tWalls + #tRings == 0 then AddEmpty(v, "coin", "Aucun achat", "Ce que vous achetez apparaît ici.") return end
    if #tCerts > 0 then
        AddSection(v, "Certification")
        local vList = AddList(v)
        for _, it in ipairs(tCerts) do
            AddRow(vList, { mat = K.AppIconById(it.file == "snap" and "snap" or "x"), title = it.name, sub = "Visible sur votre profil", right = "Active", rightCol = COL.Green })
        end
    end
    if #tWalls > 0 then
        AddSection(v, "Fonds d'écran")
        local vList = AddList(v)
        for _, it in ipairs(tWalls) do
            local sId = "s" .. tostring(it.id)
            local bOn = tSet.wallpaper == sId
            AddRow(vList, { icon = "image", iconBg = COL.Indigo, title = it.name, right = bOn and "Actif" or nil, rightCol = COL.Green,
                action = (not bOn) and "Utiliser" or nil, onAction = function() K.SaveSettings({ wallpaper = sId }, true) end })
        end
    end
    if #tRings > 0 then
        AddSection(v, "Sonneries")
        local vList = AddList(v)
        local bDefault = (tSet.ringtone or "") == ""
        AddRow(vList, { icon = "soundon", iconBg = COL.Grey2, title = "Sonnerie d'origine", right = bDefault and "Active" or nil, rightCol = COL.Green,
            action = (not bDefault) and "Utiliser" or nil, onAction = function() K.SaveSettings({ ringtone = "", ringsecs = 0 }, true) end,
            onClick = function() Bridge.PlayRing("") end })
        for _, it in ipairs(tRings) do
            local sFile, iSecs = tostring(it.file or ""), tonumber(it.secs) or 0
            local bOn = tSet.ringtone == sFile
            AddRow(vList, { icon = "soundon", iconBg = COL.Blue, title = it.name, sub = "Appuyer pour écouter", right = bOn and "Active" or nil, rightCol = COL.Green,
                action = (not bOn) and "Utiliser" or nil, onAction = function() K.SaveSettings({ ringtone = sFile, ringsecs = iSecs }, true) end,
                onClick = function() Bridge.PlayRing(sFile) end })
        end
    end
    AddSpace(v, U.p10)
end

local ST_KIND = { number = "Numéro", wall = "Fond", ring = "Sonnerie", cert = "Certif" }

local function FillAdmin(v)
    local f = ST.form
    AddText(v, "Réservé aux superadmins. Un fond accepte un fichier de materials/sunseteasy_iphone/wallpapers/ ou un lien d'image (un lien Discord est recopié sur le salon du téléphone). Une sonnerie doit être un fichier déjà présent dans sound/, chemin compris.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p6, U.p2)
    AddSection(v, f.id > 0 and "Modifier l'article" or "Nouvel article")
    if f.id == 0 then
        AddChips(v, { { id = "wall", name = "Fond d'écran" }, { id = "ring", name = "Sonnerie" } }, f.type, function(sId)
            f.type = sId
            LP.Render(true)
        end)
    end
    local tFields = {
        { label = "Nom", placeholder = "Nom de l'article", max = 32, value = f.name, onChange = function(s) f.name = s end },
        { label = "Fichier", placeholder = f.type == "ring" and "sunseteasy_iphone/ring2.wav" or "fond.jpg ou lien", max = 512, value = f.file, onChange = function(s) f.file = s end },
        { label = "Prix", placeholder = "100", max = 7, value = f.price, digits = true, onChange = function(s) f.price = s end },
    }
    if f.type == "ring" then
        tFields[#tFields + 1] = { label = "Durée (s)", placeholder = "3", max = 3, value = f.secs, digits = true, onChange = function(s) f.secs = s end }
    end
    AddFields(v, tFields)
    AddSpace(v, U.p7)
    AddButton(v, f.id > 0 and "Enregistrer" or "Ajouter l'article", "blue", function()
        if Trim(f.name) == "" then LP.Alert({ title = "Nom manquant", text = "Donnez un nom à l'article.", cancel = false }) return end
        local sWhat = f.id > 0 and "edit" or "add"
        Bridge.StoreAdmin(sWhat, tostring(f.id), f.type, f.name, f.file, tostring(tonumber(f.price) or 0), tostring(tonumber(f.secs) or 0))
        if sWhat == "add" then ST.form = { id = 0, type = f.type, name = "", file = "", price = "100", secs = "" } end
    end)
    if f.id > 0 then
        AddSpace(v, U.p5)
        AddButton(v, "Annuler la modification", "grey", function()
            ST.form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }
            LP.Render(true)
        end)
        if f.type == "wall" or f.type == "ring" then
            local iId = f.id
            AddSpace(v, U.p5)
            AddButton(v, "Retirer cet article", "red", function()
                LP.Alert({ title = "Retirer cet article ?", text = "Il disparaît du catalogue et des achats des joueurs.", ok = "Retirer", danger = true, cb = function()
                    Bridge.StoreAdmin("del", tostring(iId), "", "", "", "0", "0")
                    ST.form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }
                end })
            end)
        end
    end
    AddSection(v, "Catalogue (" .. #(ST.list or {}) .. ")")
    local vList = AddList(v)
    for _, it in ipairs(ST.list or {}) do
        AddRow(vList, { title = it.name, sub = (ST_KIND[it.type] or tostring(it.type)) .. " · " .. tostring(it.price) .. " · " .. tostring(it.file or ""):gsub("%?.*$", ""),
            action = "Modifier", onAction = function()
                ST.form = { id = it.id, type = it.type, name = tostring(it.name or ""), file = tostring(it.file or ""), price = tostring(it.price or ""), secs = tostring(it.secs or "") }
                LP.Render(true)
            end })
    end
    AddSpace(v, U.p10)
end

SCREENS.store = function(ctx)
    local sTab = S.tab.store or "shop"
    if sTab == "admin" and not ST.admin then sTab = "shop" end
    local tTabs = { { id = "shop", name = "Boutique", icon = "coin" }, { id = "mine", name = "Mes achats", icon = "tag" } }
    if ST.admin then tTabs[#tTabs + 1] = { id = "admin", name = "Gérer", icon = "settings" } end

    -- le solde est relu a chaque ouverture (la boutique Suncoins charge parfois apres nous)
    if not ST.refetched then
        ST.refetched = true
        StoreLoad()
    end
    local sTitle = (sTab == "mine") and "Mes achats" or ((sTab == "admin") and "Gérer" or "Store")
    Header(ctx, sTitle, { icon = "refresh", onAction = StoreLoad })
    Tabs(ctx, tTabs, sTab)
    if sTab ~= "mine" then ctx.bNoRefill = true end
    Scroll(ctx, function(v)
        if not ST.loaded then AddEmpty(v, nil, "Chargement de la boutique...") return end
        if sTab == "mine" then FillMine(v) elseif sTab == "admin" then FillAdmin(v) else FillShop(v) end
    end)
end

-- Le solde peut changer entre deux ouvertures
local fcBaseClose = LP.OnClose
function LP.OnClose()
    ST.refetched = false
    fcBaseClose()
end

-- =====================================================================
-- Printers

S.pr = S.pr or { list = {}, total = "", loaded = false }

function SP.printers(d)
    if not istable(d) then return end
    S.pr.list = istable(d.list) and d.list or {}
    S.pr.total = tostring(d.totalStr or "")
    S.pr.loaded = true
    if S.app == "printers" then LP.Render() end
end

local PR_STATE = {
    printing = { "En marche", COL.Green }, full = { "Pleine", COL.Orange }, empty = { "Plus d'encre", COL.Orange },
    broken = { "Hors service", COL.Red }, exploding = { "Surchauffe", COL.Red },
}

local function PaintBar(x, y, w, h, f, cFill)
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, COL.Card2)
    local fw = math.floor(w * math.Clamp(f, 0, 1))
    if fw > 0 then draw.RoundedBox(math.floor(h / 2), x, y, math.max(fw, h), h, cFill) end
end

local function PaintPrinter(self, w, h)
    draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card)
    local x, y = U.p9, U.p8
    Circle(x + R(0.3), y + FontH("S1") / 2, R(0.3), self.cState)
    draw.SimpleText(self.sName, FNT.S1, x + R(0.9), y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(self.sMoney, FNT.B15, w - U.p9, y - U.p1, COL.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    y = y + FontH("B15") + U.p2
    local bw, bh = w - U.p9 * 2, R(0.4)
    if self.fFill then
        PaintBar(x, y, bw, bh, self.fFill, COL.Green)
        y = y + bh + U.p2
        draw.SimpleText(self.sFill, FNT.M7, x, y, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.sMax, FNT.M7, x + bw, y, COL.Grey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        y = y + FontH("M7") + U.p4
    end
    draw.SimpleText(self.sState, FNT.M8, x, y, self.cState, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    y = y + FontH("M8") + U.p2
    PaintBar(x, y, bw, bh, self.fWear, self.fWear <= 0.25 and COL.Red or COL.Blue)
    y = y + bh + U.p2
    draw.SimpleText(self.sWear, FNT.M7, x, y, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if self.sInk then draw.SimpleText(self.sInk, FNT.M7, x + bw, y, COL.Grey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
end

local function AddPrinter(v, p)
    local tState = PR_STATE[p.state] or PR_STATE.printing
    local pnl = v:Add("DPanel")
    pnl:Dock(TOP)
    pnl:DockMargin(0, 0, 0, U.p6)
    pnl:SetMouseInputEnabled(false)
    local iMax = tonumber(p.max) or 0
    pnl.cState = tState[2]
    pnl.sName = SunsetUI.Ellipsis(tostring(p.name or ""), FNT.S1, math.floor(U.contentW * 0.5))
    pnl.sMoney = tostring(p.moneyStr or Money(p.money))
    if iMax > 0 then
        pnl.fFill = (tonumber(p.money) or 0) / iMax
        pnl.sFill = math.Round(math.min(1, pnl.fFill) * 100) .. " % plein"
        pnl.sMax = tostring(p.maxStr or Money(iMax))
    end
    local iWear = math.Clamp(tonumber(p.dura) or 0, 0, 100)
    pnl.fWear = iWear / 100
    pnl.sWear = "État " .. iWear .. " %"
    pnl.sState = tState[1] .. " · " .. tostring(tonumber(p.dist) or 0) .. " m"
    if (tonumber(p.maxInk) or 0) > 0 then pnl.sInk = "Encre " .. tostring(p.ink) .. "/" .. tostring(p.maxInk) end
    local iH = U.p8 * 2 + FontH("B15") + U.p2 + FontH("M8") + U.p2 + R(0.4) + U.p2 + FontH("M7")
    if pnl.fFill then iH = iH + R(0.4) + U.p2 + FontH("M7") + U.p4 end
    pnl:SetTall(iH)
    pnl.Paint = PaintPrinter
end

SCREENS.printers = function(ctx)
    Header(ctx, "Printers", { icon = "refresh", onAction = function() Bridge.Printers() end })
    -- mise a jour automatique tant que l'ecran est affiche
    ctx.fTickEvery = tonumber(SunsetPhone.Config.PrinterRefresh) or 4
    ctx.fcTick = function() Bridge.Printers() end
    Scroll(ctx, function(v)
        if not S.pr.loaded then AddEmpty(v, nil, "Recherche de vos imprimantes...") return end
        if #S.pr.list == 0 then AddEmpty(v, "box", "Pas de printer", "Vous n'en possédez aucun pour le moment.") return end
        AddSpace(v, U.p2)
        AddCard(v, { bg = Color(28, 120, 70), icon = "dollar", top = "Total accumulé", title = S.pr.total })
        for _, p in ipairs(S.pr.list) do AddPrinter(v, p) end
        AddText(v, "Mise à jour automatique. Les montants sont ceux stockés dans chaque imprimante.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p4, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Securite du domicile

S.sc = S.sc or { list = {}, log = {}, alarm = 0, loaded = false }

function SP.security(d)
    if not istable(d) then return end
    S.sc.list = istable(d.list) and d.list or {}
    S.sc.log = istable(d.log) and d.log or {}
    S.sc.alarm = tonumber(d.alarm) or 0
    S.sc.loaded = true
    if S.app == "security" then LP.Render() end
end

local SC_LOG = { start = "Cracker posé", done = "Porte forcée", fail = "Tentative échouée", abort = "Cracker retiré" }

SCREENS.security = function(ctx)
    Header(ctx, "Sécurité", { icon = "refresh", onAction = function() Bridge.Security() end })
    ctx.fTickEvery = 5
    ctx.fcTick = function() Bridge.Security() end
    Scroll(ctx, function(v)
        local SC = S.sc
        if not SC.loaded then AddEmpty(v, nil, "Contrôle de vos accès...") return end
        if #SC.list == 0 then AddEmpty(v, "shield", "Aucun keypad", "Posez un keypad chez vous pour surveiller vos portes.") return end
        AddSpace(v, U.p2)
        local iForced = 0
        for _, k in ipairs(SC.list) do if k.hacked then iForced = iForced + 1 end end
        if SC.alarm > 0 then
            AddCard(v, { bg = COL_ALARM, icon = "alert", title = "Effraction en cours", sub = Plural(SC.alarm, "keypad") .. " sous attaque · rentrez vite" })
        elseif iForced > 0 then
            AddCard(v, { bg = COL_WARN, icon = "unlock", title = "Porte laissée ouverte", sub = Plural(iForced, "keypad") .. " cracké" .. (iForced > 1 and "s" or "") .. " · à réinitialiser" })
        else
            AddCard(v, { bg = COL_CALM, icon = "shieldok", title = "Domicile sécurisé", sub = Plural(#SC.list, "keypad") .. " surveillé" .. (#SC.list > 1 and "s" or "") })
        end
        AddSection(v, "Mes accès")
        local vList = AddList(v)
        for _, k in ipairs(SC.list) do
            local sTag, cTag, cIco = "Fermé", COL.Grey, COL.Blue
            if k.cracking then sTag, cTag, cIco = "Attaque", COL.Red, COL.Red
            elseif k.hacked then sTag, cTag, cIco = "Ouvert", COL.Orange, COL.Orange
            elseif k.safe then sTag, cTag = "Blindé", COL.Green end
            local iShield = tonumber(k.shield) or 0
            AddRow(vList, { icon = "lock", iconBg = cIco, title = k.name, sub = tostring(k.auth or "") .. " · " .. tostring(k.dist or 0) .. " m" .. (iShield > 0 and (" · blindage " .. iShield) or ""),
                right = sTag, rightCol = cTag })
        end
        AddSection(v, "Dernières tentatives")
        vList = AddList(v)
        if #SC.log == 0 then AddListText(vList, "Aucune tentative enregistrée.") end
        for _, l in ipairs(SC.log) do
            AddRow(vList, { title = l.who, sub = (SC_LOG[l.state] or SC_LOG.fail) .. ((l.name and l.name ~= "") and (" · " .. tostring(l.name)) or ""), right = "il y a " .. Ago(l.time) })
        end
        AddText(v, "Vous êtes prévenu dès qu'un cracker est posé sur une de vos portes, même téléphone rangé.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Famille

S.fa = S.fa or { data = nil, loaded = false, chat = {}, unread = 0, mySteam = nil, draft = "" }
local FA = S.fa

function SP.family(d)
    if not istable(d) then return end
    local bFirst = not FA.loaded
    FA.data = d.none and nil or d
    FA.chat = istable(d.chat) and d.chat or {}
    FA.mySteam = d.mySteam or FA.mySteam
    FA.loaded = true
    if S.app == "family" then LP.Render(bFirst) end
end

function SP.fammsg(d)
    if not istable(d) then return end
    FA.chat[#FA.chat + 1] = d
    while #FA.chat > 60 do table.remove(FA.chat, 1) end
    if S.app == "family" and (S.tab.family or "members") == "chat" then
        LP.Render()
    else
        FA.unread = (FA.unread or 0) + 1
    end
end

local FAM_TABS = {
    { id = "members", name = "Famille", icon = "users" },
    { id = "chat", name = "Chat", icon = "msg", badge = function() return (FA.unread or 0) > 0 and tostring(FA.unread) or nil end },
    { id = "terr", name = "Territoires", icon = "flag" },
}

SCREENS.family = function(ctx)
    if not FA.loaded then
        Header(ctx, "Famille")
        Bridge.Family()
        Scroll(ctx, function(v) AddEmpty(v, nil, "Chargement...") end)
        return
    end
    local f = FA.data
    if not f then
        Header(ctx, "Famille", { icon = "refresh", onAction = function() Bridge.Family() end })
        Scroll(ctx, function(v) AddEmpty(v, "users", "Aucune famille", "Rejoignez ou créez une famille en jeu pour la suivre ici.") end)
        return
    end
    local sTab = S.tab.family or "members"
    local fcRefresh = function() Bridge.Family() end

    if sTab == "chat" then
        FA.unread = 0
        Header(ctx, tostring(f.name or "Famille"), { icon = "refresh", onAction = fcRefresh })
        Tabs(ctx, FAM_TABS, sTab)
        local vEntry
        if f.canChat then
            vEntry = AddChatBar(ctx, { placeholder = "Message à la famille", max = 300, draft = FA.draft, above = true,
                onChange = function(s) FA.draft = s end,
                onSend = function(sText) Bridge.FamChat(sText) end })
        end
        ctx.bStickBottom = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            if #FA.chat == 0 then AddEmpty(v, nil, "Aucun message.", "Lancez la discussion avec votre famille.", R(2)) end
            for _, m in ipairs(FA.chat) do
                local bMine = m.id ~= nil and FA.mySteam ~= nil and m.id == FA.mySteam
                AddBubble(v, { text = m.text, mine = bMine, time = m.time, who = (not bMine) and tostring(m.who or "?") or nil, bg = bMine and COL_FAM or nil })
            end
            if not f.canChat then AddText(v, "Votre rang ne vous autorise pas à écrire dans le chat.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p6, U.p6, U.p6) end
            AddSpace(v, U.p8)
        end)
        ctx.vScroll.iWait = 2
        ctx.vScroll.bToBottom = true
        if vEntry then K.FocusLater(vEntry) end
        return
    end

    if sTab == "terr" then
        Header(ctx, "Territoires", { icon = "refresh", onAction = fcRefresh })
        Tabs(ctx, FAM_TABS, sTab)
        Scroll(ctx, function(v)
            local t = istable(f.territories) and f.territories or {}
            if #t == 0 then AddEmpty(v, "flag", "Aucun territoire", "Capturez une zone en groupe pour la voir ici.") return end
            AddText(v, "Vous êtes prévenu dès qu'une autre famille entre sur un de vos territoires.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for _, z in ipairs(t) do
                AddRow(vList, { icon = "flag", iconBg = COL_FAM, title = z.name, sub = (tonumber(z.since) or 0) > 0 and ("Tenu depuis " .. Ago(z.since)) or "Sous contrôle" })
            end
            AddSpace(v, U.p10)
        end)
        return
    end

    Header(ctx, "Famille", { icon = "refresh", onAction = fcRefresh })
    Tabs(ctx, FAM_TABS, sTab)
    Scroll(ctx, function(v)
        local iExp, iMax = tonumber(f.exp) or 0, tonumber(f.expMax) or 0
        local tMembers = istable(f.members) and f.members or {}
        local iOnline = 0
        for _, m in ipairs(tMembers) do if m.online then iOnline = iOnline + 1 end end
        AddSpace(v, U.p2)
        AddCard(v, { bg = COL_FAM, top = "Niveau " .. tostring(f.level or 0), title = tostring(f.name or ""), bar = iMax > 0 and (iExp / iMax) or 1,
            left = iExp .. " XP", right = iMax > 0 and (iMax .. " XP") or "niveau max" })
        AddStats(v, "Coffre", Money(f.money), "Membres", #tMembers .. " / " .. tostring(f.max or "?"))
        AddSection(v, "Membres · " .. iOnline .. " en ligne")
        local vList = AddList(v)
        for _, m in ipairs(tMembers) do
            local sSub
            if m.online then
                if f.web then sSub = (m.job and m.job ~= "") and tostring(m.job) or "En jeu"
                else sSub = tostring(m.job or "") .. ((tonumber(m.dist) or 0) > 0 and (" · " .. m.dist .. " m") or " · ici") end
            else
                sSub = "Hors ligne"
            end
            if m.me then sSub = "Vous · " .. sSub end
            AddRow(vList, { dot = m.online and COL.Green or COL.Grey2, avatar = m.name, avatarCol = m.online and COL_FAM or nil, title = m.name, sub = sSub,
                right = m.role, rightCol = m.owner and COL_GOLD or COL.Grey })
        end
        AddText(v, "La gestion de la famille reste dans le menu en jeu. Seul le chat est utilisable ici.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Gouvernement (mairie, lois, taxes, election)

S.gv = S.gv or { data = nil, loaded = false }

function SP.gov(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Élection", text = tostring(d.error), cancel = false }) return end
    S.gv.data = d
    S.gv.loaded = true
    if S.app == "gov" then LP.Render() end
end

local GOV_TABS = { { id = "city", name = "Mairie", icon = "landmark" }, { id = "laws", name = "Lois", icon = "book" }, { id = "tax", name = "Taxes", icon = "coin" } }

local function FillMairie(v, g)
    AddSpace(v, U.p2)
    if g.curfew then
        AddCard(v, { bg = COL_ALARM, icon = "alert", title = "Couvre-feu en vigueur", sub = "La ville est fermée. Restez chez vous." })
    else
        AddCard(v, { bg = COL_CALM, icon = "shieldok", title = "Ville ouverte", sub = "Aucun couvre-feu en ce moment." })
    end
    local vList = AddList(v)
    if istable(g.mayor) then
        AddRow(vList, { avatar = g.mayor.name, avatarCol = COL_GOLD, title = g.mayor.name, sub = "Maire · " .. tostring(g.mayor.job or "") .. " · " .. tostring(g.mayor.dist or 0) .. " m" })
    else
        AddRow(vList, { avatar = "?", title = "Pas de maire", sub = "Le siège est vacant." })
    end
    AddSpace(v, U.p8)
    if g.news and g.news ~= "" then
        AddSection(v, "Annonce de la mairie")
        local vNews = AddList(v)
        AddListText(vNews, tostring(g.news))
        AddSpace(v, U.p8)
    end
    local iWarrant = tonumber(g.warrant) or 0
    if iWarrant ~= 0 then
        AddCard(v, { bg = COL_WARN, icon = "shield", title = "Mandat de perquisition",
            sub = iWarrant > 0 and ("La police peut fouiller chez vous encore " .. math.ceil(iWarrant / 60) .. " min.") or "La police peut fouiller chez vous." })
    end
    if (tonumber(g.maxFunds) or 0) > 0 or (tonumber(g.funds) or 0) > 0 then
        AddStats(v, "Caisse de la ville", Money(g.funds), "Plafond", (tonumber(g.maxFunds) or 0) > 0 and Money(g.maxFunds) or "-")
    end

    local e = g.election
    if istable(e) then
        AddSection(v, "Élection")
        local tCands = istable(e.candidates) and e.candidates or {}
        local vEl = AddList(v)
        for i, c in ipairs(tCands) do
            local iIdx = c.idx
            AddRow(vEl, { glyph = "user", title = i .. ". " .. tostring(c.name) .. (c.me and " (vous)" or ""),
                right = e.running and (tostring(c.votes or 0) .. " voix") or "inscrit",
                action = (e.running and e.canVote and not c.me) and "Voter" or nil,
                onAction = function()
                    LP.Alert({ title = "Voter", text = "Un seul vote par élection, sans retour possible. Confirmer ?", ok = "Voter", cb = function() Bridge.GovVote(tostring(iIdx)) end })
                end })
        end
        local iMin = tonumber(e.min) or 0
        local iMiss = math.max(0, iMin - #tCands)
        local sLine
        if e.running then
            if #tCands == 0 then sLine = "Scrutin ouvert, aucun candidat."
            elseif e.voted then sLine = "Votre voix est enregistrée."
            elseif not e.canVote then sLine = "Les candidats ne votent pas." end
        elseif e.soon then sLine = "Le scrutin s'ouvre dans un instant."
        elseif e.canRun then sLine = nil
        elseif e.entered then sLine = "Vous êtes inscrit. " .. Plural(iMiss, "candidat") .. " de plus pour ouvrir le vote."
        elseif e.mayorBlocks then sLine = "Un maire est en place : pas d'élection."
        elseif (tonumber(e.wait) or 0) > 0 then sLine = "Prochaine élection dans " .. math.ceil(e.wait / 60) .. " min."
        elseif e.full then sLine = "Liste des candidats complète."
        else sLine = "Aucune élection en cours." end
        if sLine then AddListText(vEl, sLine) end
        if not e.running and not e.soon and e.canRun then
            AddSpace(v, U.p6)
            local iCost = tonumber(e.cost) or 0
            AddButton(v, istable(g.mayor) and "Me présenter contre le maire" or "Me présenter comme maire", "blue", function()
                LP.Alert({ title = "Se présenter", text = (iCost > 0 and ("L'inscription coûte " .. Money(iCost) .. ". ") or "") .. "Vous serez candidat à la mairie, visible de tous. Confirmer ?",
                    ok = "Me présenter", cb = function() Bridge.GovRun() end })
            end)
            AddText(v, (iCost > 0 and ("Frais d'inscription : " .. Money(iCost) .. ". ") or "") .. "Le vote s'ouvre dès que " .. iMin .. " candidats sont inscrits" .. (#tCands > 0 and (", il en manque " .. iMiss) or "") .. ".",
                FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p5, 0, U.p2)
        end
    end
    AddText(v, "Mise à jour automatique. Vous êtes prévenu dès qu'un couvre-feu commence ou se termine.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
end

SCREENS.gov = function(ctx)
    local sTab = S.tab.gov or "city"
    local fcLoad = function() Bridge.Gov() end
    ctx.fTickEvery = 6
    ctx.fcTick = fcLoad
    local sTitle = (sTab == "laws") and "Lois" or ((sTab == "tax") and "Taxes" or "Mairie")
    Header(ctx, sTitle, { icon = "refresh", onAction = fcLoad })
    Tabs(ctx, GOV_TABS, sTab)
    if not S.gv.loaded then fcLoad() end
    Scroll(ctx, function(v)
        local g = S.gv.data
        if not S.gv.loaded or not g then AddEmpty(v, nil, "Contact avec la mairie...") return end
        if sTab == "laws" then
            local tLaws = istable(g.laws) and g.laws or {}
            if #tLaws == 0 then AddEmpty(v, "book", "Aucune loi affichée", "Le maire n'en a encore publié aucune.") return end
            AddText(v, Plural(#tLaws, "loi") .. " en vigueur. Les ignorer est un motif d'arrestation.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for i, sLaw in ipairs(tLaws) do AddListText(vList, i .. ". " .. tostring(sLaw)) end
            AddSpace(v, U.p10)
        elseif sTab == "tax" then
            local tTax = istable(g.taxes) and g.taxes or {}
            if #tTax == 0 then AddEmpty(v, "coin", "Aucune taxe", "La mairie ne prélève rien pour le moment.") return end
            AddText(v, "Part du salaire prélevée par la mairie. Votre métier est en bleu.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for _, t in ipairs(tTax) do
                AddRow(vList, { title = t.job, titleCol = t.mine and COL.Blue or nil, right = tostring(t.tax or 0) .. " %", rightCol = t.mine and COL.Blue or COL.White })
            end
            AddSpace(v, U.p10)
        else
            FillMairie(v, g)
        end
    end)
end

-- =====================================================================
-- Police (reservee a la police : le serveur refuse de toute facon)

S.pl = S.pl or { data = nil, file = nil, loaded = false, q = "" }
local PL = S.pl

function SP.police(d)
    if not istable(d) then return end
    local bFirst = not PL.loaded
    PL.data = d
    PL.loaded = true
    if S.app == "police" then LP.Render(bFirst) end
end

function SP.policefile(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Fiche introuvable", text = tostring(d.error), cancel = false }) return end
    PL.file = d
    if S.app == "police" then LP.Render() end
end

local POL_TABS = { { id = "grade", name = "Grade", icon = "award" }, { id = "file", name = "Fichier", icon = "search" }, { id = "service", name = "Service", icon = "megaphone" } }

local function FillGrade(v, g)
    if not istable(g) then AddEmpty(v, "award", "Aucun grade", "Votre métier n'a pas d'échelle de grades.") return end
    AddSpace(v, U.p2)
    local fPct = 1
    local iFrom, iTo = tonumber(g.segFrom) or 0, tonumber(g.segTo) or 0
    if not g.top and iTo > iFrom then fPct = math.Clamp(((tonumber(g.played) or 0) - iFrom) / (iTo - iFrom), 0, 1) end
    local sLeft = g.top and "Grade le plus élevé" or (g.blocked and "Promotion sur décision" or ("Encore " .. LongDur(g.left)))
    AddCard(v, { bg = COL_POL, top = "Grade " .. tostring(g.rank) .. " sur " .. tostring(g.max), title = tostring(g.name or ""),
        sub = (g.prefix and g.prefix ~= "") and ("Préfixe " .. tostring(g.prefix)) or nil, bar = fPct, left = sLeft, right = LongDur(g.played) .. " de service" })
    AddStats(v, "Prime de grade", Money(g.bonus), "Droits", (g.canWant and "Recherche" or "-") .. (g.canWarr and " · Mandat" or ""))
    AddSection(v, "Échelle des grades")
    local vList = AddList(v)
    for _, r in ipairs(istable(g.ladder) and g.ladder or {}) do
        AddRow(vList, { title = tostring(r.n) .. ". " .. tostring(r.name), titleCol = r.current and COL.Blue or (r.reached and COL.Grey or nil),
            sub = (tonumber(r.req) or 0) > 0 and (LongDur(r.req) .. " de service") or "Grade de départ",
            right = r.current and "Actuel" or (r.reached and "Atteint" or nil), rightCol = r.current and COL.Blue or COL.Green })
    end
    AddSpace(v, U.p10)
end

local function FillService(v, d)
    local tWanted, tJailed, tBail, tOff = d.wanted or {}, d.jailed or {}, d.bail or {}, d.officers or {}
    if #tWanted > 0 then
        AddSection(v, "Recherchés · " .. #tWanted)
        local vList = AddList(v)
        for _, w in ipairs(tWanted) do AddRow(vList, { icon = "shield", iconBg = COL.Red, title = w.name, sub = w.reason }) end
    end
    if #tJailed > 0 then
        AddSection(v, "En cellule · " .. #tJailed)
        local vList = AddList(v)
        for _, j in ipairs(tJailed) do AddRow(vList, { icon = "lock", iconBg = COL.Grey2, title = j.name, sub = "Sortie dans " .. LongDur(j.left) }) end
    end
    if #tBail > 0 then
        AddSection(v, "Cautions en attente")
        local vList = AddList(v)
        for _, b in ipairs(tBail) do AddRow(vList, { icon = "coin", iconBg = COL.Orange, title = b.name, sub = (b.motif and b.motif ~= "") and tostring(b.motif) or "Sans motif", right = Money(b.price) }) end
    end
    AddSection(v, "En service · " .. #tOff)
    local vList = AddList(v)
    for _, o in ipairs(tOff) do
        AddRow(vList, { avatar = o.name, avatarCol = o.me and COL_POL or nil, title = tostring(o.name) .. (o.me and " (vous)" or ""),
            sub = tostring((o.rank and o.rank ~= "") and o.rank or (o.job or "")) .. " · " .. tostring(o.dist or 0) .. " m" })
    end
    if d.plate and d.plate ~= "" then AddText(v, "Votre plaque : " .. tostring(d.plate), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, 0, U.p2) end
    AddSpace(v, U.p10)
end

local function FillPeople(v, d)
    local sQ = string.lower(PL.q or "")
    local tPeople = {}
    for _, p in ipairs(d.people or {}) do
        if sQ == "" or string.find(string.lower(tostring(p.name or "")), sQ, 1, true) then tPeople[#tPeople + 1] = p end
    end
    if #tPeople == 0 then AddEmpty(v, nil, "Personne ne correspond.", nil, R(2)) return end
    AddText(v, Plural(#tPeople, "personne") .. " en ville. Touchez un nom pour ouvrir sa fiche.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p8, U.p2)
    local vList = AddList(v)
    for _, p in ipairs(tPeople) do
        local sId = tostring(p.id)
        AddRow(vList, { avatar = p.name, title = p.name, sub = p.job, chev = true, onClick = function()
            PL.file = nil
            S.sub = { name = "plfile", param = sId }
            Bridge.PoliceFile(sId)
            LP.Render()
        end })
    end
    AddSpace(v, U.p10)
end

local function FillFile(v)
    local f = PL.file
    if not f then AddEmpty(v, nil, "Chargement de la fiche...") return end
    AddSpace(v, U.p2)
    local tTags = {}
    if f.wanted and f.wanted ~= "" then tTags[#tTags + 1] = "Recherché" end
    if (tonumber(f.jail) or 0) > 0 then tTags[#tTags + 1] = "En cellule " .. LongDur(f.jail) end
    if f.cuffed then tTags[#tTags + 1] = "Menotté" end
    if (tonumber(f.fine) or 0) > 0 then tTags[#tTags + 1] = "Amende " .. Money(f.fine) end
    local bAlert = #tTags > 0
    if not bAlert then tTags[1] = "Rien à signaler" end
    AddCard(v, { bg = bAlert and COL_ALARM or COL_POL, icon = "user", title = tostring(f.name or ""),
        sub = tostring((f.rank and f.rank ~= "") and f.rank or (f.job or "")) .. ((f.plate and f.plate ~= "") and (" · plaque " .. tostring(f.plate)) or "") })
    AddText(v, table.concat(tTags, " · "), FNT.S1, bAlert and COL.Red or COL.Blue, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
    if f.wanted and f.wanted ~= "" then
        AddSection(v, "Motif de recherche")
        local vW = AddList(v)
        AddListText(vW, tostring(f.wanted))
    end
    local tRec, tRep = istable(f.record) and f.record or {}, istable(f.reports) and f.reports or {}
    AddSection(v, "Casier judiciaire · " .. #tRec)
    local vList = AddList(v)
    if #tRec == 0 then AddListText(vList, "Casier vierge.") end
    for _, r in ipairs(tRec) do AddRow(vList, { title = r.motif, sub = r.date }) end
    AddSection(v, "Rapports · " .. #tRep)
    vList = AddList(v)
    if #tRep == 0 then AddListText(vList, "Aucun rapport.") end
    for _, r in ipairs(tRep) do AddListText(vList, tostring(r.text) .. "\n" .. tostring(r.police) .. " · " .. tostring(r.date)) end
    AddText(v, "Consultation enregistrée dans les journaux du serveur.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
end

SCREENS.police = function(ctx)
    local fcLoad = function() Bridge.Police() end
    if S.sub and S.sub.name == "plfile" then
        Header(ctx, "Fiche", { back = "Fichier" })
        Scroll(ctx, FillFile)
        return
    end
    local sTab = S.tab.police or "grade"
    if not PL.loaded then
        Header(ctx, "Police")
        fcLoad()
        Scroll(ctx, function(v) AddEmpty(v, nil, "Connexion au commissariat...") end)
        return
    end
    local d = PL.data or {}
    if d.denied then
        Header(ctx, "Police")
        Scroll(ctx, function(v) AddEmpty(v, "lock", "Accès refusé", "Réservé à la police.") end)
        return
    end
    -- pas de rafraichissement pendant la lecture d'une fiche
    ctx.fTickEvery = 8
    ctx.fcTick = fcLoad
    local sTitle = (sTab == "file") and "Fichier" or ((sTab == "service") and "Service" or "Mon grade")
    Header(ctx, sTitle, { icon = "refresh", onAction = fcLoad })
    if sTab == "file" then
        local vBar = ctx.vApp:Add("DPanel")
        vBar:Dock(TOP)
        vBar:SetTall(R(3.4))
        vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
        vBar.Paint = NoPaint
        local vQ = MakeEntry(vBar, { placeholder = "Rechercher une personne", max = 32, value = PL.q, icon = "search", bg = COL.Card })
        vQ:Dock(FILL)
        vQ.OnChange = function(_, sValue)
            PL.q = sValue
            LP.Refill()
        end
    end
    Tabs(ctx, POL_TABS, sTab)
    Scroll(ctx, function(v)
        local dd = PL.data or {}
        if sTab == "file" then FillPeople(v, dd)
        elseif sTab == "service" then FillService(v, dd)
        else FillGrade(v, dd.grade) end
    end)
end

