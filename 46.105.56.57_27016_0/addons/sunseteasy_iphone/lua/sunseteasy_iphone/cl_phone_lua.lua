-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_phone_lua.lua
--[[
    SunsetEasyRP - iPhone
    Client : telephone en Lua pur (VGUI + surface), pour les clients 32 bits

    En 32 bits, chaque page DHTML lance un navigateur Chromium dans un espace
    memoire (~4 Go) que le contenu du serveur remplit deja presque : ouvrir le
    telephone faisait planter le jeu. Quand SunsetUI.UseLua() repond true
    (client 32 bits, ou convar sunset_ui_lua 1 pour tester en 64 bits), le
    telephone est dessine ici, sans aucune page web. Les clients 64 bits
    gardent la page HTML (cl_html_*.lua), inchangee.

    Meme protocole que la page :
      - les donnees du serveur arrivent par SunsetPhone:Push(fonction, table),
        qui appelle SunsetPhone.LuaSP[fonction] (le pendant des SP.* du JS) ;
      - les actions passent par SunsetPhone.Bridge (les memes fonctions que
        les gmod.* appelees par la page, cf. cl_phone.lua).

    Apps completes : Telephone, Messages, Reglages, Services, Notes,
    Calculatrice, Appareil photo. Les autres affichent un ecran
    "disponible en 64 bits".

    Regles 32 bits : polices via SunsetUI.Font uniquement (atlas de glyphes),
    aucune allocation dans les Paint (couleurs et textes prepares a la
    construction), aucun caractere hors Latin-1 dans nos textes.
]]--

SunsetPhone = SunsetPhone or {}
local C = SunsetPhone.Config

local LP = SunsetPhone.LuaPhone or {}
SunsetPhone.LuaPhone = LP

local SP = SunsetPhone.LuaSP or {}
SunsetPhone.LuaSP = SP

local Bridge = SunsetPhone.Bridge or {}
SunsetPhone.Bridge = Bridge

-- SunsetUI (opti_lib_sunsetlibrary) peut se charger apres nous : relu a la construction
local SUI = SunsetUI

local ACT = {}       -- actions declenchees par l'interface
local SCREENS = {}   -- une fonction de construction par app

-- =====================================================================
-- Couleurs (style iPhone de cl_html_style.lua), creees une seule fois

local COL = {
    White     = Color(255, 255, 255),
    Black     = Color(0, 0, 0),
    Dark      = Color(17, 17, 17),
    Blue      = Color(10, 132, 255),
    BlueDown  = Color(10, 132, 255, 140),
    BlueSel   = Color(10, 132, 255, 110),
    Green     = Color(48, 209, 88),
    Red       = Color(255, 69, 58),
    Orange    = Color(255, 159, 10),
    Yellow    = Color(255, 214, 10),
    Purple    = Color(106, 92, 255),
    Indigo    = Color(94, 92, 230),
    Grey      = Color(142, 142, 147),
    Grey2     = Color(99, 99, 102),
    Card      = Color(28, 28, 30),
    Card2     = Color(44, 44, 46),
    RowHover  = Color(36, 36, 38),
    Sep       = Color(255, 255, 255, 23),
    Sep2      = Color(255, 255, 255, 31),
    Glass     = Color(255, 255, 255, 41),
    Press     = Color(255, 255, 255, 30),
    Shadow    = Color(0, 0, 0, 110),
    BodyRing  = Color(70, 70, 76),
    BodyTop   = Color(59, 59, 64),
    BodyBot   = Color(21, 21, 23),
    SideBtn   = Color(43, 43, 47),
    WallDim   = Color(11, 12, 28),
    HomeDim   = Color(0, 0, 0, 46),
    DotOff    = Color(255, 255, 255, 102),
    BatLine   = Color(255, 255, 255, 140),
    Lens      = Color(28, 38, 66),
    KeyDown   = Color(90, 90, 94),
    KeyLetter = Color(255, 255, 255, 178),
    CalcKey   = Color(51, 51, 54),
    CalcGrey  = Color(165, 165, 165),
    SwOff     = Color(57, 57, 61),
    TabBg     = Color(18, 18, 20, 245),
    TabLine   = Color(255, 255, 255, 20),
    Compose   = Color(0, 0, 0, 225),
    InputLine = Color(255, 255, 255, 31),
    AlertIn   = Color(24, 24, 28),
    AlertTxt  = Color(255, 255, 255, 191),
    Banner    = Color(44, 44, 48, 248),
    AlertBg   = Color(40, 40, 44, 250),
    AlertDim  = Color(0, 0, 0, 115),
    CallBg    = Color(10, 10, 14, 238),
    CallSt    = Color(255, 255, 255, 191),
    CircOff   = Color(255, 255, 255, 46),
    IconOff   = Color(255, 255, 255, 178),
    Avatar    = Color(108, 108, 112),
    AvatarMe  = Color(255, 122, 92),
    TimeTxt   = Color(255, 255, 255, 153),
    Badge     = Color(255, 59, 48),
    LockNotif = Color(60, 60, 66, 225),
}

-- =====================================================================
-- Unites et polices
--
-- 1 rem du telephone = largeur / 24.4 (le html{font-size} du CSS), pour
-- reprendre telles quelles les mesures de cl_html_style.lua.

local fR, fSuiRem = 16, 20
local function R(n) return math.Round(n * fR) end
local U, FNT = {}, {}

-- Peu de couples (graisse, taille) : SunsetUI.Font les ramene sur son echelle
local tFontDefs = {
    S1  = { "SemiBold", 1 },      -- heure, lignes, boutons
    M1  = { "Medium", 1 },        -- liens, bulles, champs
    M8  = { "Medium", 0.8 },      -- sous-titres, notes
    B8  = { "Bold", 0.86 },       -- titres de notification
    M7  = { "Medium", 0.7 },      -- noms d'apps, onglets
    B7  = { "Bold", 0.72 },       -- pastilles, sections, "5G"
    B1  = { "Bold", 1.05 },       -- initiales, titres de fenetre
    B12 = { "Bold", 1.2 },        -- titres d'ecran
    B15 = { "Bold", 1.5 },        -- fiche contact
    B2  = { "Bold", 2 },          -- grand avatar, appel
    M2  = { "Medium", 2.1 },      -- clavier, numero compose
    M29 = { "Medium", 2.9 },      -- calculatrice (long)
    M44 = { "Medium", 4.4 },      -- calculatrice
    B6  = { "Bold", 6.2 },        -- heure de l'ecran verrouille
    S11 = { "SemiBold", 1.15 },   -- date de l'ecran verrouille
}

local function FontH(sKey) return draw.GetFontHeight(FNT[sKey]) end

local function BuildUnits(iW, iH)
    fR = iW / 24.4
    fSuiRem = math.min(ScrH() / 52, ScrW() / 82)
    for sKey, t in pairs(tFontDefs) do
        FNT[sKey] = SUI.Font(t[1], math.Round(t[2] * fR / fSuiRem, 2))
    end

    -- chassis
    U.bodyX, U.bodyR, U.bodyW, U.bodyH = R(0.35), R(3.6), iW - R(0.35) * 2, iH
    U.ring = math.max(1, R(0.12))
    U.sideW, U.sideR = R(0.3), R(0.22)
    U.vol1Y, U.vol1H, U.vol2Y, U.vol3Y, U.volH = R(9), R(1.6), R(11.6), R(15.2), R(3)
    U.powerY, U.powerH = R(11.5), R(5.4)

    -- ecran
    U.screenX, U.screenY = R(0.9), R(0.55)
    U.screenW, U.screenH = iW - U.screenX * 2, iH - U.screenY * 2
    U.screenR = R(3.05)

    -- espacements
    U.p1, U.p2, U.p4, U.p5, U.p6, U.p7, U.p8, U.p9, U.p10 = R(0.1), R(0.2), R(0.4), R(0.5), R(0.6), R(0.7), R(0.8), R(0.9), R(1)
    U.barW = SUI.R(0.75)
    U.contentW = U.screenW - U.p10 * 2 - U.barW
    U.homeZone = R(1.4)

    -- listes et lignes
    U.listR, U.rowMin, U.rowPadY, U.rowGap = R(1), R(3.1), R(0.72), R(0.75)
    U.dotRow, U.avRow, U.icoRow, U.icoRowR, U.icoIn, U.glyphRow = R(0.62), R(2.6), R(2.1), R(0.55), R(1.15), R(1.15)
    U.swW, U.swH, U.swPad, U.swKnob = R(3.1), R(1.9), R(0.15), R(1.6)
    U.chevS = R(0.85)
    U.btnR, U.btnH = R(0.9), R(2.9)
    U.actH, U.actIco, U.actGap = R(4.2), R(1.35), R(0.35)
    U.avBig, U.emptyIco = R(5.6), R(2.6)

    -- en-tete, onglets
    U.headH, U.headPadB, U.headBtnH, U.headBtnW, U.chevB, U.headActIco = R(6.1), R(0.65), R(2.2), R(5.6), R(1.2), R(1.5)
    U.titleMaxW = U.screenW - (U.headBtnW + U.p7) * 2
    U.tabsH, U.tabsPadB, U.tabIco = R(5.5), R(1.5), R(1.55)

    -- barre d'etat, ilot
    U.statusH, U.stLeft, U.stRight = R(3.4), R(2.1), R(1.9)
    U.islandY, U.islandW, U.islandH, U.lensS = R(0.72), R(6.4), R(2.2), R(0.85)
    U.batW, U.batH, U.batT, U.batPad = R(1.7), R(0.86), math.max(1, R(0.12)), math.max(1, R(0.09))
    U.sigW, U.sigGap, U.sigH = math.max(2, R(0.21)), math.max(1, R(0.12)), R(0.82)
    U.netW = SUI.TextSize("5G", FNT.B7)

    -- accueil
    U.iconS, U.iconR, U.tileTop = R(3.75), R(1.07), R(0.45)
    U.dotS, U.dotGap = R(0.42), R(0.42)
    U.dotsY = U.screenH - R(7.9) - U.dotS
    U.dockX, U.dockB, U.dockH, U.dockR = R(0.85), R(1.05), R(6.1), R(2.3)

    -- ecran verrouille, notifications
    U.lockDateY = R(5.3)
    U.lockTimeY = U.lockDateY + FontH("S11") + R(0.25)
    U.lockNotifY = U.lockTimeY + FontH("B6") + R(1.2)
    U.notifH, U.notifR, U.notifIco = R(3.7), R(1.25), R(2.3)
    U.circS = R(3.3)
    U.bannerY, U.bannerH = R(0.55), R(3.7)

    -- fenetre (alerte)
    U.alertIn, U.alertBtnH = R(2.3), R(2.9)

    -- appel
    U.callAvY, U.callAvR = R(7.2), R(2.8)
    U.callNameY = U.callAvY + R(5.6) + U.p10
    U.callStY = U.callNameY + FontH("B2") + R(0.35)
    U.miniS = R(3.6)
    U.miniY = U.callStY + FontH("M1") + R(2.4)
    U.cbtnS = R(4.4)

    -- messages
    U.sendS = R(2.35)
    U.bubR, U.bubTail = R(1.15), R(0.3)
    U.bubLineH = FontH("M1") + R(0.15)

    -- clavier
    U.keyS, U.keyGapX, U.keyGapY = R(4.7), R(1.35), R(0.85)
end

-- =====================================================================
-- Etat (equivalent de l'objet S du JS), garde au rechargement du fichier

local S = LP.S or {
    apps = {}, wallpapers = {}, services = {}, store = nil,
    me = { name = "", number = "" }, carrier = "", version = "",
    contacts = {}, directory = {}, blocked = {}, convs = {}, names = {}, unread = {},
    notifs = {}, recents = {},
    call = nil, callSince = 0, callEnd = nil, callOpt = { mute = false, speaker = false },
    locked = true, app = nil, sub = nil, tab = {},
    dial = "", calc = nil, smsDraft = {}, photoUrls = {}, photoWant = nil,
    noteSaved = true,
    wt = { list = {}, loaded = false, loading = false, at = 0 },
}
LP.S = S
LP.tBadges = LP.tBadges or {}
LP.sClock, LP.sDate = LP.sClock or "--:--", LP.sDate or ""

-- =====================================================================
-- Petites fonctions

local FR_DAYS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local FR_MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

local function Trim(s) return string.Trim(tostring(s or "")) end

local function NumLen()
    return #tostring(C.NumberPrefix or "06") + (tonumber(C.NumberDigits) or 8)
end

local function CleanNum(s)
    return (tostring(s or ""):gsub("%D", "")):sub(1, NumLen())
end

local function FmtNum(s) return SunsetPhone:FormatNumber(s) end

-- Numero tel qu'on l'affiche : masque en mode streamer (point median, Latin-1)
local function ShowNum(s)
    local sNum = CleanNum(s)
    if sNum == "" then return "" end
    if SunsetPhone.Settings.streamer then return sNum:sub(1, 2) .. " ·· ·· ·· ··" end
    return FmtNum(sNum)
end

local function NumError(s)
    local sNum, iLen = CleanNum(s), NumLen()
    if #sNum == 0 then return "Entrez un numéro." end
    if #sNum < iLen then
        local iMiss = iLen - #sNum
        return "Il manque " .. iMiss .. " chiffre" .. (iMiss > 1 and "s" or "") .. "."
    end
end

local function NameOf(sNum)
    sNum = tostring(sNum or "")
    if S.names[sNum] then return tostring(S.names[sNum]) end
    for _, t in ipairs(S.contacts) do if t.number == sNum then return tostring(t.name) end end
    for _, t in ipairs(S.directory) do if t.number == sNum then return tostring(t.name) end end
    return ShowNum(sNum)
end

local function IsBlocked(sNum)
    for _, t in ipairs(S.blocked) do if t.number == sNum then return true end end
    return false
end

local function IsKnown(sNum)
    for _, t in ipairs(S.contacts) do if t.number == sNum then return true end end
    return false
end

local function NotifOn(sId)
    local tNotifs = SunsetPhone.Settings.notifs
    return not (istable(tNotifs) and tNotifs[sId] == false)
end

local function AppById(sId)
    for _, t in ipairs(S.apps) do if t.id == sId then return t end end
end

local function FirstChar(s) return s:match("^[%z\1-\127\194-\244][\128-\191]*") or "" end

local function Initials(sName)
    local tWords = {}
    for sWord in tostring(sName or "?"):gmatch("%S+") do
        if sWord:find("[%w\195]") then
            tWords[#tWords + 1] = sWord
            if #tWords == 2 then break end
        end
    end
    if #tWords == 0 then return "?" end
    local s = FirstChar(tWords[1]) .. (tWords[2] and FirstChar(tWords[2]) or "")
    if s:find("^%d") then return "#" end
    return SUI.Upper(s)
end

local function IsToday(iTime) return os.date("%Y%m%d", iTime) == os.date("%Y%m%d") end

local function FmtWhen(iTime)
    iTime = tonumber(iTime) or 0
    if IsToday(iTime) then return os.date("%H:%M", iTime) end
    return os.date("%d/%m", iTime)
end

local function FmtClock(iTime) return os.date("%H:%M", tonumber(iTime) or 0) end

local function FmtDur(iSecs)
    iSecs = math.max(0, math.floor(iSecs))
    return string.format("%02d:%02d", math.floor(iSecs / 60), iSecs % 60)
end

local function DayLabel(iTime)
    if IsToday(iTime) then return "Aujourd'hui" end
    local t = os.date("*t", iTime)
    return FR_DAYS[t.wday] .. " " .. t.day .. " " .. FR_MONTHS[t.month]
end

-- un SMS "[photo:ID]" designe une photo de la pellicule
local function PhotoToken(sText) return tostring(sText or ""):match("^%s*%[photo:(%d+)%]%s*$") end
local function SmsDisplayText(sText) return PhotoToken(sText) and "Photo" or tostring(sText or "") end

-- Coupe un texte en lignes (un mot trop long est coupe au caractere).
-- Appelee a la construction ou dans PerformLayout, jamais dans un Paint.
local function WrapText(sText, sFont, iMaxW)
    surface.SetFont(sFont)
    local tLines, iWidest = {}, 0
    for sPara in (tostring(sText or "") .. "\n"):gmatch("([^\n]*)\n") do
        local sCur = ""
        for sWord in sPara:gmatch("%S+") do
            local sTry = (sCur == "") and sWord or (sCur .. " " .. sWord)
            if surface.GetTextSize(sTry) <= iMaxW then
                sCur = sTry
            else
                if sCur ~= "" then tLines[#tLines + 1] = sCur end
                sCur = sWord
                if surface.GetTextSize(sWord) > iMaxW then
                    local sPart = ""
                    for sChar in sWord:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
                        if sPart ~= "" and surface.GetTextSize(sPart .. sChar) > iMaxW then
                            tLines[#tLines + 1] = sPart
                            sPart = sChar
                        else
                            sPart = sPart .. sChar
                        end
                    end
                    sCur = sPart
                end
            end
        end
        tLines[#tLines + 1] = sCur
    end
    for _, sLine in ipairs(tLines) do
        local iW = surface.GetTextSize(sLine)
        if iW > iWidest then iWidest = iW end
    end
    return tLines, iWidest
end

-- =====================================================================
-- Materiaux

local tAppMats = {}
local function AppMat(sFile)
    sFile = tostring(sFile or "")
    local m = tAppMats[sFile]
    if m == nil then
        m = false
        if sFile:find("^[%w_%-]+%.png$") then
            local mLoad = Material("sunseteasy_iphone/apps/" .. sFile, "smooth mips")
            if not mLoad:IsError() then m = mLoad end
        end
        tAppMats[sFile] = m
    end
    return m or nil
end

local function AppIcon(tApp) return AppMat(tApp and tApp.icon or "") end
local function AppIconById(sId) return AppMat(tostring(sId or "settings") .. ".png") end

local tWallMats = {}
local function WallMat(sFile, fcReady)
    sFile = tostring(sFile or "")
    -- fond achete au Store : lien web (png/jpg)
    if sFile:find("^https?://") then return SUI.WebMaterial(sFile, fcReady) end
    if not sFile:find("^[%w_%-]+%.%w+$") then return end
    local m = tWallMats[sFile]
    if m == nil then
        local mLoad = Material("sunseteasy_iphone/wallpapers/" .. sFile, "smooth")
        m = (not mLoad:IsError()) and mLoad or false
        tWallMats[sFile] = m
    end
    return m or nil
end

-- Fonds livres avec l'addon + ceux achetes au Store
local function AllWalls()
    local tList = {}
    for _, tWall in ipairs(S.wallpapers) do tList[#tList + 1] = tWall end
    for _, tItem in ipairs(S.store or {}) do
        if istable(tItem) and tItem.type == "wall" and tItem.owned then
            tList[#tList + 1] = { id = "s" .. tostring(tItem.id), name = tostring(tItem.name or ""), file = tostring(tItem.file or ""), store = true }
        end
    end
    return tList
end

local function CurrentWall(tList)
    tList = tList or AllWalls()
    local sId = SunsetPhone.Settings.wallpaper
    for _, tWall in ipairs(tList) do
        if tWall.id == sId then return tWall, true end
    end
    return tList[1], false
end

function LP.AskStore()
    if LP.bStoreAsked or S.store ~= nil then return end
    LP.bStoreAsked = true
    if Bridge.Store then Bridge.Store() end
end

function LP.RefreshWall()
    if not SUI then return end
    local tWall, bFound = CurrentWall()
    local sFile = tWall and tWall.file or ""
    LP.sWallFile = sFile
    LP.mWall = WallMat(sFile, function(m)
        if LP.sWallFile == sFile then LP.mWall = m end
    end)
    -- fond inconnu : sans doute un fond du Store, le catalogue n'est demande qu'a ce moment
    if not bFound and S.store == nil then LP.AskStore() end
end

-- =====================================================================
-- Dessin

local function Circle(cx, cy, r, c)
    r = math.floor(r)
    if r <= 0 then return end
    draw.RoundedBox(r, math.Round(cx - r), math.Round(cy - r), r * 2, r * 2, c)
end

local function ShadowText(s, sFont, x, y, c, iAX, iAY)
    draw.SimpleText(s, sFont, x + 1, y + 1, COL.Shadow, iAX, iAY)
    return draw.SimpleText(s, sFont, x, y, c, iAX, iAY)
end

-- Icone tournee (combine raccroche)
local function DrawIconRot(sName, cx, cy, iSize, c, fAng)
    local m = SUI.IconMat(sName)
    if not m then return end
    local iFull = iSize * 64 / 56
    surface.SetMaterial(m)
    surface.SetDrawColor(c)
    surface.DrawTexturedRectRotated(cx, cy, iFull, iFull, fAng)
end

-- Masques du fond d'ecran et du chassis (fonctions uniques : rien d'alloue par image)
local function MaskScreen() draw.RoundedBox(U.screenR, 0, 0, U.screenW, U.screenH, color_white) end
local function DrawWall()
    surface.SetDrawColor(COL.WallDim)
    surface.DrawRect(0, 0, U.screenW, U.screenH)
    if LP.mWall then SUI.DrawMaterialCover(LP.mWall, 0, 0, U.screenW, U.screenH) end
end
local function MaskBody()
    draw.RoundedBox(U.bodyR - U.ring, U.bodyX + U.ring, U.ring, U.bodyW - U.ring * 2, U.bodyH - U.ring * 2, color_white)
end
local function DrawBody()
    surface.SetDrawColor(COL.BodyBot)
    surface.DrawRect(U.bodyX, 0, U.bodyW, U.bodyH)
    if SUI.Mat and SUI.Mat.GradU then
        surface.SetMaterial(SUI.Mat.GradU) -- opaque en haut
        surface.SetDrawColor(COL.BodyTop)
        surface.DrawTexturedRect(U.bodyX, 0, U.bodyW, U.bodyH)
    end
end

-- =====================================================================
-- Clavier : il ne va au telephone que tant qu'un champ a le focus
-- (la touche "parler" et les deplacements restent au jeu le reste du temps)

function LP.NeedsKeyboard()
    if IsValid(LP.vFocus) then return true end
    local v = vgui.GetKeyboardFocus()
    return IsValid(v) and v.bSunsetPhone == true
end

function LP.Blur()
    local v = LP.vFocus
    LP.vFocus = nil
    if IsValid(v) then v:KillFocus() end
end

-- Le clavier vient d'etre rendu au popup : le champ actif reprend le focus
function LP.KeepFocus()
    local v = LP.vFocus
    if IsValid(v) and vgui.GetKeyboardFocus() ~= v then v:RequestFocus() end
end

local function FocusLater(vEntry)
    timer.Simple(0, function()
        if not IsValid(vEntry) or not SunsetPhone:IsOpen() then return end
        LP.vFocus = vEntry.vEntry
        SunsetPhone:WantKeyboard(true)
        vEntry.vEntry:RequestFocus()
    end)
end

-- Champ de texte : SUI.Entry habille aux couleurs du telephone
-- t = { placeholder, max, value, multiline, phone, icon, bg, line, radius, fontRem }
local function MakeEntry(vParent, t)
    local vE = vParent:Add("SUI.Entry")
    vE.bSunsetPhone = true
    vE:SetFontSize(math.Round((t.fontRem or 0.95) * fR / fSuiRem, 2))
    if t.placeholder then vE:SetPlaceholder(t.placeholder) end
    if t.max then vE:SetMaxLength(t.max) end
    if t.multiline then vE:SetMultiline(true) end
    vE:DockPadding(U.p9 + (t.icon and R(1.5) or 0), t.multiline and U.p4 or 0, U.p9, t.multiline and U.p4 or 0)
    vE:SetValue(t.value or "")

    vE.cBg = t.bg
    vE.cLine = t.line
    vE.iRad = t.radius or R(0.75)
    vE.sIconName = t.icon
    function vE:Paint(w, h)
        local cLine = self.bError and COL.Red or self.cLine
        if cLine then
            draw.RoundedBox(self.iRad, 0, 0, w, h, cLine)
            draw.RoundedBox(math.max(self.iRad - 1, 0), 1, 1, w - 2, h - 2, self.cBg or COL.Card)
        elseif self.cBg then
            draw.RoundedBox(self.iRad, 0, 0, w, h, self.cBg)
        end
        if self.sIconName then
            local iI = R(0.95)
            SUI.DrawIcon(self.sIconName, U.p8, (h - iI) / 2, iI, COL.Grey)
        end
    end

    local e = vE.vEntry
    e.bSunsetPhone = true
    e:SetCursorColor(COL.Blue)
    e:SetHighlightColor(COL.BlueSel)
    if t.multiline then e:SetVerticalScrollbarEnabled(true) end
    function e:Paint()
        if self:GetText() == "" and vE.sPlaceholder then
            self:SetText(vE.sPlaceholder)
            self:DrawTextEntryText(COL.Grey2, COL.BlueSel, COL.Blue)
            self:SetText("")
        else
            self:DrawTextEntryText(COL.White, COL.BlueSel, COL.Blue)
        end
    end

    local fcGet, fcLose = e.OnGetFocus, e.OnLoseFocus
    function e:OnGetFocus()
        if fcGet then fcGet(self) end
        LP.vFocus = self
        timer.Remove("SunsetPhone:LuaKeyboardOff")
        SunsetPhone:WantKeyboard(true)
    end
    function e:OnLoseFocus()
        if fcLose then fcLose(self) end
        if LP.vFocus == self then LP.vFocus = nil end
        -- rendu differe puis verifie : un redessin detruit et recree parfois le champ
        timer.Create("SunsetPhone:LuaKeyboardOff", 0.25, 1, function()
            if not LP.NeedsKeyboard() then SunsetPhone:WantKeyboard(false) end
        end)
    end

    -- Saisie d'un numero : chiffres seulement, groupes par deux
    if t.phone then
        vE:SetFilter(function(sChar) return sChar:find("^[%d ]$") ~= nil end)
        function vE:OnChange(sValue)
            if self.bFormatting then return end
            local sFmt = FmtNum(CleanNum(sValue))
            if sFmt ~= sValue then
                self.bFormatting = true
                self.vEntry:SetText(sFmt)
                self.vEntry:SetCaretPos(#sFmt)
                self.bFormatting = false
            end
        end
    end
    return vE
end

-- =====================================================================
-- Briques d'interface (construites une fois par ecran, rien n'est calcule dans les Paint)

local function NoPaint() end

local function AddSpace(v, iH)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:SetTall(math.max(0, iH))
    p:SetMouseInputEnabled(false)
    p.Paint = NoPaint
    return p
end

local function LayoutText(self, w, h)
    if w <= 4 or self.iWrapW == w then return end
    self.iWrapW = w
    self.tLines = WrapText(self.sText, self.sFont, w)
    local iH = #self.tLines * self.iLineH
    if iH ~= h then self:SetTall(iH) end
end

local function PaintText(self, w)
    local x = (self.iAlign == TEXT_ALIGN_CENTER) and w / 2 or 0
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], self.sFont, x, (i - 1) * self.iLineH, self.cCol, self.iAlign, TEXT_ALIGN_TOP)
    end
end

-- Texte multi-ligne (hauteur calculee a la largeur)
local function AddText(v, sText, sFont, cCol, iAlign, iTop, iBottom, iSide)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(iSide or 0, iTop or 0, iSide or 0, iBottom or 0)
    p:SetMouseInputEnabled(false)
    p.sText, p.sFont, p.cCol, p.iAlign = tostring(sText or ""), sFont, cCol or COL.Grey, iAlign or TEXT_ALIGN_LEFT
    p.iLineH = draw.GetFontHeight(sFont) + U.p1
    p.tLines = {}
    p:SetTall(p.iLineH)
    p.PerformLayout = LayoutText
    p.Paint = PaintText
    return p
end

local function AddSection(v, sText)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:SetMouseInputEnabled(false)
    p:SetTall(R(1.1) + FontH("B7") + R(0.45))
    p.sText = SUI.Upper(sText)
    function p:Paint(w, h)
        draw.SimpleText(self.sText, FNT.B7, U.p9, h - R(0.45), COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
    return p
end

local function PaintList(self, w, h) draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card) end

local function LayoutList(self, w, h)
    local tKids = self:GetChildren()
    local iH = 0
    for i, vKid in ipairs(tKids) do
        vKid.bFirst = (i == 1)
        vKid.bLast = (i == #tKids)
        iH = iH + vKid:GetTall()
    end
    if iH ~= h then self:SetTall(iH) end
end

local function AddList(v)
    local vList = v:Add("DPanel")
    vList:Dock(TOP)
    vList.Paint = PaintList
    vList.PerformLayout = LayoutList
    return vList
end

-- Texte gris dans une liste (liste vide)
local function AddListText(vList, sText)
    local p = vList:Add("DPanel")
    p:Dock(TOP)
    p:SetMouseInputEnabled(false)
    p.sText, p.sFont, p.cCol, p.iAlign = tostring(sText), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT
    p.iLineH = FontH("M8") + U.p1
    p.tLines = {}
    p:SetTall(p.iLineH + U.rowPadY * 2)
    function p:PerformLayout(w, h)
        local iW = w - U.p9 * 2
        if iW <= 4 or self.iWrapW == iW then return end
        self.iWrapW = iW
        self.tLines = WrapText(self.sText, self.sFont, iW)
        local iH = #self.tLines * self.iLineH + U.rowPadY * 2
        if iH ~= h then self:SetTall(iH) vList:InvalidateLayout() end
    end
    function p:Paint()
        local tLines = self.tLines
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], self.sFont, U.p9, U.rowPadY + (i - 1) * self.iLineH, self.cCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    vList:InvalidateLayout()
    return p
end

local function PaintRow(self, w, h)
    local t = self.t
    if t.onClick and self:IsHovered() then
        draw.RoundedBoxEx(U.listR, 0, 0, w, h, self:IsDown() and COL.Card2 or COL.RowHover, self.bFirst, self.bFirst, self.bLast, self.bLast)
    end
    if not self.bLast then
        surface.SetDrawColor(COL.Sep)
        surface.DrawRect(U.p9, h - 1, w - U.p9, 1)
    end

    local x, cy = U.p9, h / 2
    if t.dot ~= nil then
        if t.dot then Circle(x + U.dotRow / 2, cy, U.dotRow / 2, t.dot) end
        x = x + U.dotRow + U.p7
    end
    if t.avatar then
        local r = U.avRow / 2
        Circle(x + r, cy, r, t.avatarCol or COL.Avatar)
        draw.SimpleText(self.sIni, FNT.B1, x + r, cy, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        x = x + U.avRow + U.rowGap
    elseif t.icon then
        draw.RoundedBox(U.icoRowR, x, cy - U.icoRow / 2, U.icoRow, U.icoRow, t.iconBg or COL.Grey2)
        SUI.DrawIcon(t.icon, x + (U.icoRow - U.icoIn) / 2, cy - U.icoIn / 2, U.icoIn, COL.White)
        x = x + U.icoRow + U.rowGap
    elseif t.mat then
        surface.SetMaterial(t.mat)
        surface.SetDrawColor(COL.White)
        surface.DrawTexturedRect(x, cy - U.icoRow / 2, U.icoRow, U.icoRow)
        x = x + U.icoRow + U.rowGap
    elseif t.glyph then
        SUI.DrawIcon(t.glyph, x, cy - U.glyphRow / 2, U.glyphRow, t.glyphCol or COL.White)
        x = x + U.glyphRow + U.rowGap
    end

    local cTitle = t.titleCol or COL.White
    if self.sSubE then
        draw.SimpleText(self.sTitleE or "", FNT.S1, x, self.iTitleY or 0, cTitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.sSubE, FNT.M8, x, self.iSubY or 0, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    else
        draw.SimpleText(self.sTitleE or "", FNT.S1, x, cy, cTitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local xr = w - U.p9
    if t.action then xr = xr - (self.iActionW or 0) - U.p7 end
    if t.switch then
        self.fSw = SUI.Approach(self.fSw, t.switch() and 1 or 0, 16)
        local sx, sy = xr - U.swW, cy - U.swH / 2
        draw.RoundedBox(math.floor(U.swH / 2), sx, sy, U.swW, U.swH, SUI.LerpColor(self.fSw, COL.SwOff, COL.Green, self.cSw))
        local kx = sx + U.swPad + (U.swW - U.swPad * 2 - U.swKnob) * self.fSw
        Circle(kx + U.swKnob / 2, cy, U.swKnob / 2, COL.White)
        xr = sx - U.p7
    end
    if t.chev then
        SUI.DrawIcon("chevr", xr - U.chevS, cy - U.chevS / 2, U.chevS, COL.Grey2)
        xr = xr - U.chevS - U.p7
    end
    if self.sRight then
        draw.SimpleText(self.sRight, FNT.M8, xr, cy, t.rightCol or COL.Grey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return true
end

local function PaintRowAction(self, w, h)
    draw.SimpleText(self.sLabel, FNT.S1, w, h / 2, self:IsDown() and COL.BlueDown or COL.Blue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    return true
end

--[[ Ligne de liste facon iOS
     t = { title, sub, titleCol, right, rightCol, chev, dot (Color|false), avatar (nom),
           avatarCol, icon (icone), iconBg, mat (Material), glyph (icone sans fond),
           switch (fonction -> bool), action (texte bleu a droite), onAction, onClick } ]]
local function AddRow(vList, t)
    local v = vList:Add("DButton")
    v:Dock(TOP)
    v:SetText("")
    v.t = t
    v.sTitle = tostring(t.title or "")
    v.sSub = t.sub and tostring(t.sub) or nil
    if t.avatar then v.sIni = Initials(t.avatar) end
    v.fSw = (t.switch and t.switch()) and 1 or 0
    v.cSw = Color(0, 0, 0)

    local iLead = 0
    if t.dot ~= nil then iLead = iLead + U.dotRow + U.p7 end
    if t.avatar then iLead = iLead + U.avRow + U.rowGap
    elseif t.icon or t.mat then iLead = iLead + U.icoRow + U.rowGap
    elseif t.glyph then iLead = iLead + U.glyphRow + U.rowGap end
    v.iLead = iLead

    local iTrail = 0
    if t.switch then iTrail = iTrail + U.swW + U.p7 end
    if t.chev then iTrail = iTrail + U.chevS + U.p7 end
    if t.right then
        v.sRight = tostring(t.right)
        iTrail = iTrail + SUI.TextSize(v.sRight, FNT.M8) + U.p7
    end
    if t.action then
        v.iActionW = SUI.TextSize(t.action, FNT.S1) + U.p4
        iTrail = iTrail + v.iActionW + U.p7
    end
    v.iTrail = iTrail

    local iTitleH, iSubH = FontH("S1"), FontH("M8")
    local iText = iTitleH + (v.sSub and (iSubH + U.p1) or 0)
    local iBlock = math.max(iText, t.avatar and U.avRow or ((t.icon or t.mat) and U.icoRow or 0))
    v:SetTall(math.max(U.rowMin, iBlock + U.rowPadY * 2))

    if t.onClick then
        v:SetCursor("hand")
        v.DoClick = function() LP.Blur() t.onClick(v) end
    else
        v:SetCursor("arrow")
    end

    if t.action then
        local b = v:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sLabel = t.action
        b.DoClick = function() LP.Blur() t.onAction() end
        b.Paint = PaintRowAction
        v.vAction = b
    end

    function v:PerformLayout(w, h)
        local iMax = math.max(10, w - U.p9 * 2 - self.iLead - self.iTrail)
        self.sTitleE = SUI.Ellipsis(self.sTitle, FNT.S1, iMax)
        self.sSubE = self.sSub and SUI.Ellipsis(self.sSub, FNT.M8, iMax) or nil
        local iTop = (h - iText) / 2
        self.iTitleY = math.Round(iTop)
        self.iSubY = math.Round(iTop + iTitleH + U.p1)
        if IsValid(self.vAction) then
            self.vAction:SetSize(self.iActionW, h)
            self.vAction:SetPos(w - U.p9 - self.iActionW, 0)
        end
    end

    v.Paint = PaintRow
    vList:InvalidateLayout()
    return v
end

local function PaintButton(self, w, h)
    local s = self.sStyle
    draw.RoundedBox(U.btnR, 0, 0, w, h, (s == "blue") and COL.Blue or ((s == "green") and COL.Green or COL.Card))
    if self:IsDown() then draw.RoundedBox(U.btnR, 0, 0, w, h, COL.Press) end
    local cTxt = (s == "red") and COL.Red or ((s == "grey") and COL.Blue or COL.White)
    draw.SimpleText(self.sLabel, FNT.S1, w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

local function AddButton(v, sLabel, sStyle, fcClick)
    local b = v:Add("DButton")
    b:Dock(TOP)
    b:SetTall(U.btnH)
    b:SetText("")
    b:SetCursor("hand")
    b.sLabel, b.sStyle = sLabel, sStyle
    b.DoClick = function() LP.Blur() fcClick() end
    b.Paint = PaintButton
    return b
end

local function PaintActionBtn(self, w, h)
    draw.RoundedBox(U.btnR, 0, 0, w, h, self:IsDown() and COL.Card2 or COL.Card)
    local c = self.tB.red and COL.Red or COL.Blue
    local iI = U.actIco
    local y = (h - (iI + U.actGap + FontH("M7"))) / 2
    SUI.DrawIcon(self.tB.icon, (w - iI) / 2, y, iI, c)
    draw.SimpleText(self.tB.label, FNT.M7, w / 2, y + iI + U.actGap, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    return true
end

-- Rangee de gros boutons (Appeler / Message / Copier)
local function AddActions(v, tBtns)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, U.p10, 0, U.p10)
    p:SetTall(U.actH)
    p.Paint = NoPaint
    local tKids = {}
    for _, tB in ipairs(tBtns) do
        local b = p:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.tB = tB
        b.DoClick = function() LP.Blur() tB.fc() end
        b.Paint = PaintActionBtn
        tKids[#tKids + 1] = b
    end
    function p:PerformLayout(w, h)
        local n = #tKids
        local iW = math.floor((w - U.p7 * (n - 1)) / n)
        for i, b in ipairs(tKids) do
            b:SetPos((i - 1) * (iW + U.p7), 0)
            b:SetSize(iW, h)
        end
    end
    return p
end

-- Etat vide : icone grise + texte centre
local function AddEmpty(v, sIcon, sText, sSub, iTop)
    AddSpace(v, iTop or R(3.4))
    if sIcon then
        local p = v:Add("DPanel")
        p:Dock(TOP)
        p:SetTall(U.emptyIco + U.p6)
        p:SetMouseInputEnabled(false)
        p.sIcon = sIcon
        function p:Paint(w)
            SUI.DrawIcon(self.sIcon, (w - U.emptyIco) / 2, 0, U.emptyIco, COL.Grey2)
        end
    end
    AddText(v, sText, FNT.M1, COL.Grey, TEXT_ALIGN_CENTER, 0, 0, U.p10)
    if sSub then AddText(v, sSub, FNT.M8, COL.Grey, TEXT_ALIGN_CENTER, U.p2, 0, U.p10) end
    AddSpace(v, R(2))
end

-- Fiche : grand avatar, nom, sous-titre
local function AddHero(v, sName, sSub)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:SetMouseInputEnabled(false)
    p.sIni = Initials(sName)
    p.sName = SUI.Ellipsis(tostring(sName or ""), FNT.B15, U.contentW)
    p.sSub = tostring(sSub or "")
    local iNameH = FontH("B15")
    p:SetTall(U.p6 + U.avBig + U.p6 + iNameH + U.p4 + FontH("M1") + U.p10)
    function p:Paint(w)
        local r = U.avBig / 2
        Circle(w / 2, U.p6 + r, r, COL.Avatar)
        draw.SimpleText(self.sIni, FNT.B2, w / 2, U.p6 + r, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local y = U.p6 + U.avBig + U.p6
        draw.SimpleText(self.sName, FNT.B15, w / 2, y, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(self.sSub, FNT.M1, w / 2, y + iNameH + U.p4, COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    return p
end

-- =====================================================================
-- Cadre d'une app : en-tete, onglets, zone defilante

local function PaintHeader(self, w, h)
    local s = self.fcTitle and self.fcTitle() or self.sTitle
    draw.SimpleText(SUI.Ellipsis(s, FNT.B12, U.titleMaxW), FNT.B12, w / 2, h - U.headPadB - U.headBtnH / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintBack(self, w, h)
    local c = self:IsDown() and COL.BlueDown or COL.Blue
    SUI.DrawIcon("chevl", 0, (h - U.chevB) / 2, U.chevB, c)
    draw.SimpleText(self.sLabel, FNT.M1, U.chevB + U.p1, h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return true
end

local function PaintHeadAction(self, w, h)
    local c = self.bRed and COL.Red or COL.Blue
    if self:IsDown() then c = self.bRed and COL.Red or COL.BlueDown end
    if self.sIcon then
        SUI.DrawIcon(self.sIcon, w - U.headActIco, (h - U.headActIco) / 2, U.headActIco, c)
    else
        draw.SimpleText(self.sLabel, FNT.S1, w, h / 2, c, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return true
end

-- t = { back (libelle), onBack, action (libelle), icon, actionRed, onAction, fcTitle }
local function Header(ctx, sTitle, t)
    t = t or {}
    local vHead = ctx.vApp:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(U.headH)
    vHead.sTitle = tostring(sTitle or "")
    vHead.fcTitle = t.fcTitle
    function vHead:SetTitle(s) self.sTitle = tostring(s or "") end
    vHead.Paint = PaintHeader

    local yBtn = U.headH - U.headPadB - U.headBtnH
    local vBack = vHead:Add("DButton")
    vBack:SetText("")
    vBack:SetCursor("hand")
    vBack:SetSize(U.headBtnW, U.headBtnH)
    vBack:SetPos(U.p7, yBtn)
    vBack.sLabel = t.back or (S.sub ~= nil and "" or "Accueil")
    local fcBack = t.onBack or LP.Back
    vBack.DoClick = function()
        LP.Blur()
        fcBack()
    end
    vBack.Paint = PaintBack

    if t.action or t.icon then
        local vAct = vHead:Add("DButton")
        vAct:SetText("")
        vAct:SetCursor("hand")
        vAct:SetSize(U.headBtnW, U.headBtnH)
        vAct:SetPos(U.screenW - U.p10 - U.headBtnW, yBtn)
        vAct.sLabel, vAct.sIcon, vAct.bRed = t.action, t.icon, t.actionRed
        vAct.DoClick = function() LP.Blur() if t.onAction then t.onAction() end end
        vAct.Paint = PaintHeadAction
    end
    ctx.vHead = vHead
    return vHead
end

local function PaintTabs(self, w, h)
    draw.RoundedBoxEx(U.screenR, 0, 0, w, h, COL.TabBg, false, false, true, true)
    surface.SetDrawColor(COL.TabLine)
    surface.DrawRect(0, 0, w, 1)
end

local function PaintTab(self, w, h)
    local c = self.bOn and COL.Blue or COL.Grey
    if self.fcBadge then
        local sBadge = self.fcBadge()
        if sBadge then
            local iBH = R(1.1)
            local iBW = math.max(iBH, SUI.TextSize(sBadge, FNT.B7) + R(0.6))
            local bx = math.floor(w / 2 + R(0.35))
            draw.RoundedBox(math.floor(iBH / 2), bx, U.p2, iBW, iBH, COL.Badge)
            draw.SimpleText(sBadge, FNT.B7, bx + iBW / 2, U.p2 + iBH / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    SUI.DrawIcon(self.sIcon, (w - U.tabIco) / 2, U.p5, U.tabIco, c)
    draw.SimpleText(self.sName, FNT.M7, w / 2, U.p5 + U.tabIco + R(0.28), c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    return true
end

-- Barre d'onglets (en bas, comme l'app Telephone d'iOS)
-- fcPick(id) : remplace le comportement par defaut (onglet memorise dans S.tab)
local function Tabs(ctx, tTabs, sCur, fcPick)
    local vTabs = ctx.vApp:Add("DPanel")
    vTabs:Dock(BOTTOM)
    vTabs:SetTall(U.tabsH)
    vTabs.Paint = PaintTabs
    local tBtns = {}
    for _, tTab in ipairs(tTabs) do
        local b = vTabs:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.bOn = tTab.id == sCur
        b.sIcon, b.sName, b.fcBadge = tTab.icon, tTab.name, tTab.badge
        b.DoClick = function()
            LP.Blur()
            if fcPick then fcPick(tTab.id) return end
            S.tab[S.app] = tTab.id
            S.tab.q = ""
            LP.Render()
        end
        b.Paint = PaintTab
        tBtns[#tBtns + 1] = b
    end
    function vTabs:PerformLayout(w, h)
        local iW = math.floor((w - U.p8) / #tBtns)
        for i, b in ipairs(tBtns) do
            b:SetPos(U.p4 + (i - 1) * iW, 0)
            b:SetSize(iW, h - U.tabsPadB)
        end
    end
    ctx.bBottom = true
    return vTabs
end

local function MakeScroll(vParent)
    local v = vParent:Add("SUI.Scroll")
    v:Dock(FILL)
    v:GetCanvas():DockPadding(U.p10, 0, U.p10, 0)
    local fcThink = v.Think
    -- position remise apres la mise en page (deux images plus tard)
    function v:Think()
        if fcThink then fcThink(self) end
        if self.iWait then
            self.iWait = self.iWait - 1
            if self.iWait <= 0 then
                self.iWait = nil
                local vBar = self:GetVBar()
                vBar:SetScroll(self.bToBottom and (vBar.CanvasSize or 0) or (self.iRestore or 0))
                self.bToBottom = nil
            end
        end
    end
    return v
end

-- Zone defilante : fcFill(vScroll) la remplit, et la remplit de nouveau quand les donnees changent
local function Scroll(ctx, fcFill)
    local v = MakeScroll(ctx.vApp)
    if not ctx.bBottom then v:DockMargin(0, 0, 0, U.homeZone) end
    ctx.vScroll = v
    ctx.fcFill = fcFill
    fcFill(v)
    return v
end

-- =====================================================================
-- Navigation

function LP.UpdateBadges()
    local n = 0
    for _, i in pairs(S.unread) do n = n + (tonumber(i) or 0) end
    LP.tBadges.sms = (n > 0) and (n > 99 and "99+" or tostring(n)) or nil
end

local function UpdateDial()
    local d = S.dial
    S.sDialDisp = (d ~= "") and FmtNum(d) or nil
    local sName = NameOf(d)
    S.sDialName = (#d >= 10 and sName ~= ShowNum(d)) and sName or ""
end

local function DropNotifs(fcMatch)
    local tKeep = {}
    for _, t in ipairs(S.notifs) do
        if not fcMatch(t) then tKeep[#tKeep + 1] = t end
    end
    if #tKeep ~= #S.notifs then
        S.notifs = tKeep
        LP.RefreshLock()
    end
end

local function Placeholder(ctx, tApp)
    Header(ctx, tostring(tApp.name or tApp.id))
    local p = ctx.vApp:Add("DPanel")
    p:Dock(FILL)
    p:DockMargin(U.p10, 0, U.p10, U.homeZone)
    p:SetMouseInputEnabled(false)
    p.mIcon = AppIcon(tApp)
    p.sName = tostring(tApp.name or tApp.id)
    p.tLines, p.tSub = {}, {}
    local iIco = R(5)
    function p:PerformLayout(w)
        if self.iWrapW == w then return end
        self.iWrapW = w
        self.tLines = WrapText("Cette application est disponible en 64 bits.", FNT.M1, w - U.p10 * 2)
        self.tSub = WrapText("Passez Garry's Mod sur la branche x86-64 (Steam > Propriétés > Bêtas) pour en profiter.", FNT.M8, w - U.p10 * 2)
    end
    function p:Paint(w)
        local y = R(5)
        if self.mIcon then
            surface.SetMaterial(self.mIcon)
            surface.SetDrawColor(COL.White)
            surface.DrawTexturedRect((w - iIco) / 2, y, iIco, iIco)
        end
        y = y + iIco + U.p10
        draw.SimpleText(self.sName, FNT.B15, w / 2, y, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + FontH("B15") + U.p6
        local iLH = FontH("M1") + U.p1
        for i = 1, #self.tLines do
            draw.SimpleText(self.tLines[i], FNT.M1, w / 2, y, COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iLH
        end
        y = y + U.p6
        local iSH = FontH("M8") + U.p1
        for i = 1, #self.tSub do
            draw.SimpleText(self.tSub[i], FNT.M8, w / 2, y, COL.Grey2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iSH
        end
    end
end

-- Redessine l'ecran courant. Meme ecran qu'avant : seule la zone defilante est
-- refaite (champs de saisie et position de defilement conserves).
function LP.Render(bForce)
    if not IsValid(LP.vPhone) then return end
    LP.UpdateBadges()
    local bApp = (not S.locked) and S.app ~= nil
    LP.vLock:SetVisible(S.locked)
    LP.vHome:SetVisible(not S.locked and not bApp)
    LP.vApp:SetVisible(bApp)
    LP.vHomeBar:SetVisible(not S.locked)
    if not bApp then
        LP.sKey, LP.ctx = nil, nil
        if IsValid(LP.vApp) then LP.vApp:Clear() end
        if not S.locked and LP.bHomeDirty then LP.BuildHome() end
        return
    end

    local tApp = AppById(S.app)
    if not tApp then
        S.app, S.sub = nil, nil
        LP.Render()
        return
    end

    local sKey = S.app .. "|" .. (S.sub and (tostring(S.sub.name) .. ":" .. tostring(S.sub.param or "")) or "") .. "|" .. tostring(S.tab[S.app] or "")
    if not bForce and sKey == LP.sKey and LP.ctx then
        LP.Refill()
        return
    end

    LP.sKey = sKey
    LP.vApp:Clear()
    local ctx = { vApp = LP.vApp, tApp = tApp }
    LP.ctx = ctx
    local fcScreen = SCREENS[S.app]
    if tApp.kind == "soon" or not fcScreen then Placeholder(ctx, tApp) else fcScreen(ctx) end
    if LP.ctx == ctx then
        LP.vApp:SetAlpha(0)
        LP.vApp:AlphaTo(255, 0.12)
    end
end

function LP.Refill()
    local ctx = LP.ctx
    if not ctx then return end
    if ctx.fcUpdate then ctx.fcUpdate() end
    -- formulaire : pas de reconstruction (le texte en cours de frappe et le focus survivent)
    if ctx.bNoRefill then return end
    local vScroll = ctx.vScroll
    if not IsValid(vScroll) or not ctx.fcFill then return end
    local iOld = vScroll:GetVBar():GetScroll()
    vScroll:Clear()
    ctx.fcFill(vScroll)
    vScroll.iWait = 2
    if ctx.bStickBottom then vScroll.bToBottom = true else vScroll.iRestore = iOld end
end

function LP.GoHome()
    S.app, S.sub = nil, nil
    LP.Render()
end

function LP.Back()
    if not S.sub then LP.GoHome() return end
    S.sub = nil
    LP.Render()
end

function LP.Unlock()
    if not S.locked then return end
    S.locked = false
    SunsetPhone:PlaySound("unlock")
    LP.GoHome()
end

function LP.Lock()
    LP.CloseAlert()
    S.locked = true
    S.app, S.sub = nil, nil
    LP.Render()
end

function LP.OpenApp(sId, tSub)
    local tApp = AppById(sId)
    if not tApp then return end
    if tApp.kind == "command" then Bridge.RunApp(sId) return end
    -- la camera n'a pas d'ecran : le telephone s'efface, le viseur prend la main
    if tApp.kind == "camera" then Bridge.Camera() return end
    S.app = sId
    S.sub = istable(tSub) and tSub or nil
    LP.Render()
end

-- =====================================================================
-- Notifications : banniere en haut de l'ecran + liste de l'ecran verrouille

-- Ce qui merite de rester sur l'ecran verrouille (comme le JS)
local KEEP = { phone = true, sms = true, snap = true, x = true, services = true, contacts = true }

function LP.ShowBanner(sApp, sTitle, sText, tNotif)
    LP.tBanner = { app = tostring(sApp or "settings"), title = tostring(sTitle or ""), text = tostring(sText or ""), notif = tNotif }
    LP.fBannerUntil = RealTime() + 6
    if IsValid(LP.vBanner) then LP.vBanner:SetVisible(true) end
end

function LP.PushNotif(sApp, sTitle, sText, tTarget)
    if not KEEP[sApp] then
        LP.ShowBanner(sApp, sTitle, sText, nil)
        return
    end
    local tNotif = { app = sApp, title = tostring(sTitle or ""), text = tostring(sText or ""), time = os.time(), target = tTarget, sTime = os.date("%H:%M") }
    table.insert(S.notifs, 1, tNotif)
    if #S.notifs > 8 then table.remove(S.notifs) end
    LP.ShowBanner(sApp, sTitle, sText, tNotif)
    LP.RefreshLock()
end

function LP.OpenNotif(tNotif)
    LP.fBannerUntil = 0
    for i, t in ipairs(S.notifs) do
        if t == tNotif then table.remove(S.notifs, i) break end
    end
    LP.RefreshLock()
    if S.locked then
        S.locked = false
        SunsetPhone:PlaySound("unlock")
        S.app, S.sub = nil, nil
    end
    local tTarget = tNotif and tNotif.target
    if istable(tTarget) and tTarget.app then
        LP.OpenApp(tTarget.app, tTarget.sub)
    else
        LP.Render()
    end
end

local function PaintNotifCard(self, w, h, cBg)
    draw.RoundedBox(U.notifR, 0, 0, w, h, cBg)
    local t = self.tNotif
    local x = U.p8
    local m = AppIconById(t.app)
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(COL.White)
        surface.DrawTexturedRect(x, (h - U.notifIco) / 2, U.notifIco, U.notifIco)
    end
    x = x + U.notifIco + U.p7
    local sTime = self.sTime or ""
    local iTimeW = SUI.TextSize(sTime, FNT.M7)
    local iMax = w - x - U.p8 - iTimeW - U.p4
    draw.SimpleText(SUI.Ellipsis(t.title, FNT.B8, iMax), FNT.B8, x, h / 2 - U.p1, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(SUI.Ellipsis(t.text, FNT.M8, w - x - U.p8), FNT.M8, x, h / 2 + U.p1, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(sTime, FNT.M7, w - U.p8, U.p6, COL.TimeTxt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

local function PaintLockNotif(self, w, h) PaintNotifCard(self, w, h, COL.LockNotif) return true end

function LP.RefreshLock()
    local vLock = LP.vLock
    if not IsValid(vLock) then return end
    if IsValid(LP.vLockList) then LP.vLockList:Remove() end
    -- La liste ne fait que la hauteur des notifications affichées (vide =
    -- cachée) : sinon ce DPanel avalait le tap de déverrouillage au milieu de
    -- l'écran. Un clic entre deux cartes déverrouille aussi.
    local iCount = math.min(#S.notifs, 4)
    local vList = vLock:Add("DPanel")
    vList:SetPos(U.p9, U.lockNotifY)
    vList:SetSize(U.screenW - U.p9 * 2, math.max(1, iCount * (U.notifH + U.p5)))
    vList:SetVisible(iCount > 0)
    vList.Paint = NoPaint
    vList.OnMousePressed = function() if SunsetPhone:IsOpen() then LP.Unlock() end end
    for i = 1, iCount do
        local tNotif = S.notifs[i]
        local b = vList:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(0, (i - 1) * (U.notifH + U.p5))
        b:SetSize(vList:GetWide(), U.notifH)
        b.tNotif = tNotif
        b.sTime = tNotif.sTime
        b.DoClick = function() if SunsetPhone:IsOpen() then LP.OpenNotif(tNotif) end end
        b.Paint = PaintLockNotif
    end
    LP.vLockList = vList
end

-- =====================================================================
-- Fenetre (alerte / saisie) au-dessus de l'ecran

function LP.CloseAlert()
    if IsValid(LP.vAlert) then
        if IsValid(LP.vAlertEntry) and LP.vFocus == LP.vAlertEntry.vEntry then LP.Blur() end
        LP.vAlert:Remove()
    end
    LP.vAlert, LP.vAlertEntry, LP.tAlert, LP.sAlertErr = nil, nil, nil, nil
end

function LP.AlertError(sMsg)
    if not IsValid(LP.vAlert) then return end
    LP.sAlertErr = sMsg and tostring(sMsg) or nil
    if IsValid(LP.vAlertEntry) then LP.vAlertEntry.bError = LP.sAlertErr ~= nil end
end

function LP.AlertOk()
    local t = LP.tAlert
    if not t then return end
    local sVal = IsValid(LP.vAlertEntry) and LP.vAlertEntry:GetValue() or ""
    if t.phone then
        local sErr = NumError(sVal)
        if sErr then LP.AlertError(sErr) return end
    end
    if t.validate then
        local sErr = t.validate(sVal)
        if sErr then LP.AlertError(sErr) return end
    end
    local fcCb = t.cb
    if not t.keepOpen then LP.CloseAlert() end
    if fcCb then fcCb(t.phone and CleanNum(sVal) or sVal) end
end

local function PaintAlertBtn(self, w, h)
    if self:IsDown() then surface.SetDrawColor(COL.Press) surface.DrawRect(0, 0, w, h) end
    draw.SimpleText(self.sLabel, self.bOk and FNT.B1 or FNT.M1, w / 2, h / 2, self.bDanger and COL.Red or COL.Blue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

--[[ t = { title, text, input (exemple), value, max, phone, validate(v) -> erreur,
          ok, cancel (false = pas de bouton Annuler), cancelLabel, onCancel, danger,
          keepOpen, closeOnContacts, cb(v) } ]]
function LP.Alert(t)
    if not IsValid(LP.vScreen) then return end
    LP.CloseAlert()
    LP.tAlert = t

    local iSW, iSH = U.screenW, U.screenH
    local vOv = LP.vScreen:Add("DPanel")
    vOv:SetPos(0, 0)
    vOv:SetSize(iSW, iSH)
    vOv:SetZPos(90)
    function vOv:Paint(w, h) draw.RoundedBox(U.screenR, 0, 0, w, h, COL.AlertDim) end
    LP.vAlert = vOv

    local iBoxW = math.min(R(16.5), iSW - R(2))
    local iPad = U.p10
    local iInW = iBoxW - iPad * 2
    local tTitle = WrapText(t.title or "", FNT.B1, iInW)
    local tText = (t.text and t.text ~= "") and WrapText(t.text, FNT.M8, iInW) or {}
    local iTLH, iXLH = FontH("B1") + U.p1, FontH("M8") + U.p1

    local y = R(1.2)
    local iTitleY = y
    y = y + #tTitle * iTLH
    local iTextY = y + R(0.35)
    if #tText > 0 then y = iTextY + #tText * iXLH end
    local iInY, iErrY
    if t.input then
        iInY = y + U.p8
        y = iInY + U.alertIn
        iErrY = y + U.p4
        y = iErrY + FontH("M7")
    end
    y = y + U.p9
    local iBtnY = y
    local iBoxH = y + U.alertBtnH
    local iRad = R(1.2)

    local vBox = vOv:Add("DPanel")
    vBox:SetSize(iBoxW, iBoxH)
    vBox:SetPos(math.floor((iSW - iBoxW) / 2), math.floor((iSH - iBoxH) / 2.2))
    function vBox:Paint(w, h)
        draw.RoundedBox(iRad, 0, 0, w, h, COL.AlertBg)
        for i = 1, #tTitle do
            draw.SimpleText(tTitle[i], FNT.B1, w / 2, iTitleY + (i - 1) * iTLH, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        for i = 1, #tText do
            draw.SimpleText(tText[i], FNT.M8, w / 2, iTextY + (i - 1) * iXLH, COL.AlertTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        if LP.sAlertErr and iErrY then
            draw.SimpleText(SUI.Ellipsis(LP.sAlertErr, FNT.M7, iInW), FNT.M7, w / 2, iErrY, COL.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        surface.SetDrawColor(COL.Sep2)
        surface.DrawRect(0, iBtnY, w, 1)
        if self.bTwo then surface.DrawRect(math.floor(w / 2), iBtnY, 1, h - iBtnY) end
    end

    if t.input then
        local vIn = MakeEntry(vBox, { placeholder = t.input, max = t.max or 40, value = t.value or "", phone = t.phone, bg = COL.AlertIn, line = COL.InputLine, radius = R(0.55) })
        vIn:SetPos(iPad, iInY)
        vIn:SetSize(iInW, U.alertIn)
        vIn.OnEnter = function() LP.AlertOk() end
        local fcChange = vIn.OnChange
        vIn.OnChange = function(self, sValue)
            if fcChange then fcChange(self, sValue) end
            LP.AlertError(nil)
        end
        LP.vAlertEntry = vIn
        FocusLater(vIn)
    end

    local bCancel = t.cancel ~= false
    vBox.bTwo = bCancel
    local function Btn(sLabel, bOk, bDanger, x, w, fcClick)
        local b = vBox:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(x, iBtnY + 1)
        b:SetSize(w, U.alertBtnH - 1)
        b.sLabel, b.bOk, b.bDanger = sLabel, bOk, bDanger
        b.DoClick = function() fcClick() end
        b.Paint = PaintAlertBtn
    end
    local iHalf = math.floor(iBoxW / 2)
    -- onCancel : action du bouton de gauche (fenetre a deux choix)
    local fcCancel = LP.CloseAlert
    if t.onCancel then
        fcCancel = function()
            LP.CloseAlert()
            t.onCancel()
        end
    end
    if bCancel then Btn(t.cancelLabel or "Annuler", false, false, 0, iHalf, fcCancel) end
    Btn(t.ok or "OK", true, t.danger, bCancel and (iHalf + 1) or 0, bCancel and (iBoxW - iHalf - 1) or iBoxW, LP.AlertOk)
end

-- =====================================================================
-- Actions (equivalent de l'objet ACT du JS)

local function SaveSettings(tChanges, bRefill)
    local tCopy = table.Copy(SunsetPhone.Settings or {})
    for k, v in pairs(tChanges) do tCopy[k] = v end
    -- meme chemin que la page : nettoyage, fichier, mode avion, copie en base
    Bridge.SaveSettings(util.TableToJSON(tCopy))
    LP.RefreshWall()
    if bRefill then LP.Render() end
end

local function SaveNotes()
    Bridge.SaveNotes(util.TableToJSON(istable(SunsetPhone.Notes) and SunsetPhone.Notes or {}))
end

function ACT.Copy(sValue)
    sValue = tostring(sValue or "")
    Bridge.CopyText(sValue)
    LP.ShowBanner("settings", "Copié", (#sValue > 22) and (sValue:sub(1, 22) .. "...") or sValue)
end

function ACT.Call(sNum)
    local sClean = CleanNum(sNum)
    if #sClean < NumLen() then
        LP.Alert({ title = "Numéro incomplet", text = "Composez un numéro à " .. NumLen() .. " chiffres.", cancel = false })
        return
    end
    if S.call then LP.Alert({ title = "Déjà en appel", cancel = false }) return end
    Bridge.Call(sClean)
end

function ACT.OpenConv(sNum)
    local sClean = CleanNum(sNum)
    S.app = "sms"
    S.sub = { name = "conv", param = sClean }
    S.convs[sClean] = S.convs[sClean] or {}
    LP.Render()
end

function ACT.OpenContact(sNum)
    S.sub = { name = "contact", param = sNum }
    LP.Render()
end

function ACT.ContactFromConv(sNum)
    S.app = "phone"
    S.tab.phone = "contacts"
    S.sub = { name = "contact", param = sNum }
    LP.Render()
end

-- Nommer un contact : la fenetre ne se ferme qu'une fois le serveur d'accord
local function AskContactName(sNum, sDefault, sTitle)
    LP.Alert({
        title = sTitle or "Nom du contact", text = FmtNum(sNum),
        input = "Nom", max = 32, value = sDefault or "", ok = "Enregistrer",
        keepOpen = true, closeOnContacts = true,
        validate = function(s) return Trim(s) == "" and "Donnez un nom à ce contact." or nil end,
        cb = function(sName) Bridge.AddContact(sNum, Trim(sName)) end,
    })
end

function ACT.NewContact()
    LP.Alert({
        title = "Nouveau contact", text = "Numéro à " .. NumLen() .. " chiffres",
        input = "06 12 34 56 78", max = NumLen() + 4, phone = true, ok = "Suivant",
        cb = function(sNum) timer.Simple(0.05, function() AskContactName(sNum, "") end) end,
    })
end

function ACT.AddContact(sNum, sName)
    sName = tostring(sName or "")
    AskContactName(sNum, sName:find("^[%d ]+$") and "" or sName)
end

function ACT.RenameContact(sNum) AskContactName(sNum, NameOf(sNum), "Renommer") end

function ACT.DelContact(sNum)
    LP.Alert({ title = "Supprimer ce contact ?", text = NameOf(sNum), ok = "Supprimer", danger = true, cb = function()
        Bridge.RemoveContact(sNum)
        S.sub = nil
        LP.Render()
    end })
end

function ACT.BlockNum(sNum)
    if IsBlocked(sNum) then Bridge.Block(sNum, "0") return end
    LP.Alert({ title = "Bloquer ce numéro ?", text = ShowNum(sNum) .. " ne pourra plus vous appeler ni vous écrire.", ok = "Bloquer", danger = true, cb = function()
        Bridge.Block(sNum, "1")
    end })
end

function ACT.Toggle(sKey)
    local tSet = SunsetPhone.Settings
    local bOn
    if sKey == "sounds" or sKey == "blur" then bOn = tSet[sKey] ~= false else bOn = tSet[sKey] == true end
    SaveSettings({ [sKey] = not bOn }, sKey == "streamer")
end

-- Photo jointe a un SMS : ouverte dans le navigateur Steam (aucun Chromium dans le jeu)
function ACT.OpenPhoto(sId)
    sId = tostring(sId)
    S.photoWant = sId
    LP.ShowBanner("photos", "Photo", "Ouverture de la photo...")
    -- photo en cache local : on force un lien Discord frais, le cache ne donne qu'un fichier
    local iId = tonumber(sId)
    Bridge.PhotoUrl(sId, (iId and SunsetPhone:HasPhoto(iId)) and "1" or "0")
end

function ACT.NewNote()
    if not istable(SunsetPhone.Notes) then SunsetPhone.Notes = {} end
    table.insert(SunsetPhone.Notes, 1, { text = "", time = os.time() })
    SaveNotes()
    S.noteSaved = true
    S.sub = { name = "edit", param = 1 }
    LP.Render()
end

function ACT.DelNote(iIdx)
    LP.Alert({ title = "Supprimer la note ?", ok = "Supprimer", danger = true, cb = function()
        if istable(SunsetPhone.Notes) and SunsetPhone.Notes[iIdx] then table.remove(SunsetPhone.Notes, iIdx) end
        SaveNotes()
        S.sub = nil
        LP.Render()
    end })
end

-- =====================================================================
-- App Telephone

local PHONE_TABS = {
    { id = "recents",  name = "Récents",  icon = "clock" },
    { id = "contacts", name = "Contacts", icon = "user" },
    { id = "keypad",   name = "Clavier",  icon = "grid" },
}

local function ContactRow(vList, t, fcClick)
    local sSub = ShowNum(t.number) .. ((t.job and t.job ~= "") and (" · " .. tostring(t.job)) or "")
    AddRow(vList, { avatar = t.name, title = t.name, sub = sSub, chev = true, onClick = function() fcClick(t.number) end })
end

local function FilterList(tList, sQ)
    if sQ == "" then return tList end
    sQ = string.lower(sQ)
    local tOut = {}
    for _, t in ipairs(tList) do
        if string.find(string.lower(tostring(t.name or "") .. " " .. tostring(t.number or "")), sQ, 1, true) then tOut[#tOut + 1] = t end
    end
    return tOut
end

local function FillRecents(v)
    if #S.recents == 0 then AddEmpty(v, "clock", "Aucun appel récent") return end
    AddSpace(v, U.p2)
    local vList = AddList(v)
    for _, r in ipairs(S.recents) do
        local bMissed = r.type == "missed"
        local sSub = bMissed and "Appel manqué" or (r.type == "out" and "Appel sortant" or "Appel entrant")
        AddRow(vList, {
            glyph = (r.type == "out") and "arrowr" or "arrowl",
            title = r.name or ShowNum(r.number), titleCol = bMissed and COL.Red or nil,
            sub = sSub, right = FmtWhen(r.time),
            onClick = function() ACT.Call(r.number) end,
        })
    end
    AddSpace(v, U.p10)
end

local function FillContacts(v)
    local sQ = S.tab.q or ""
    local tMine = FilterList(S.contacts, sQ)
    AddSection(v, "Mes contacts (" .. #S.contacts .. ")")
    local vList = AddList(v)
    if #S.contacts == 0 then
        AddListText(vList, "Aucun contact. Demandez son numéro en jeu, puis ajoutez-le avec « + ».")
    elseif #tMine == 0 then
        AddListText(vList, "Aucun résultat.")
    else
        for _, t in ipairs(tMine) do ContactRow(vList, t, ACT.OpenContact) end
    end
    if #S.directory > 0 then
        AddSection(v, "Annuaire · joueurs connectés (" .. #S.directory .. ")")
        local tDir = FilterList(S.directory, sQ)
        vList = AddList(v)
        if #tDir == 0 then AddListText(vList, "Aucun résultat.") end
        for _, t in ipairs(tDir) do ContactRow(vList, t, ACT.OpenContact) end
    end
    AddSpace(v, U.p10)
end

local function FillContact(v, sNum)
    local sName = NameOf(sNum)
    AddHero(v, sName, ShowNum(sNum))
    AddActions(v, {
        { icon = "phone", label = "Appeler", fc = function() ACT.Call(sNum) end },
        { icon = "msg",   label = "Message", fc = function() ACT.OpenConv(sNum) end },
        { icon = "copy",  label = "Copier",  fc = function() ACT.Copy(sNum) end },
    })
    local bBlk = IsBlocked(sNum)
    local vList = AddList(v)
    AddRow(vList, { title = bBlk and "Débloquer ce numéro" or "Bloquer ce numéro", titleCol = bBlk and COL.Blue or COL.Red, onClick = function() ACT.BlockNum(sNum) end })
    AddSpace(v, U.p8)
    vList = AddList(v)
    if IsKnown(sNum) then
        AddRow(vList, { title = "Renommer", chev = true, onClick = function() ACT.RenameContact(sNum) end })
        AddRow(vList, { title = "Supprimer le contact", titleCol = COL.Red, onClick = function() ACT.DelContact(sNum) end })
    else
        AddRow(vList, { title = "Ajouter aux contacts", titleCol = COL.Blue, onClick = function() ACT.AddContact(sNum, sName) end })
    end
    AddSpace(v, U.p10)
end

local KEYS = {
    { "1", "" }, { "2", "ABC" }, { "3", "DEF" }, { "4", "GHI" }, { "5", "JKL" }, { "6", "MNO" },
    { "7", "PQRS" }, { "8", "TUV" }, { "9", "WXYZ" }, { "*", "" }, { "0", "+" }, { "#", "" },
}

local function PaintKey(self, w, h)
    local r = math.floor(math.min(w, h) / 2)
    local cx, cy = w / 2, h / 2
    if self.sKind == "digit" then
        Circle(cx, cy, r, self:IsDown() and COL.KeyDown or COL.Card2)
        if self.sLetters ~= "" then
            draw.SimpleText(self.sDigit, FNT.M2, cx, cy - R(0.3), COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(self.sLetters, FNT.B7, cx, cy + R(1.05), COL.KeyLetter, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText(self.sDigit, FNT.M2, cx, cy, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif self.sKind == "call" then
        Circle(cx, cy, r, self:IsDown() and COL.KeyDown or COL.Green)
        local iI = R(2)
        SUI.DrawIcon("phone", cx - iI / 2, cy - iI / 2, iI, COL.White)
    elseif self.sKind == "del" and S.dial ~= "" then
        local iI = R(1.9)
        SUI.DrawIcon("back", cx - iI / 2, cy - iI / 2, iI, self:IsDown() and COL.White or COL.Grey)
    end
    return true
end

local function BuildKeypad(ctx)
    UpdateDial()
    local vBody = ctx.vApp:Add("DPanel")
    vBody:Dock(FILL)
    vBody.Paint = NoPaint

    local vDisp = vBody:Add("DPanel")
    vDisp:Dock(TOP)
    vDisp:DockMargin(U.p10, U.p5, U.p10, U.p2)
    vDisp:SetTall(R(4.2))
    function vDisp:Paint(w, h)
        if S.sDialDisp then
            draw.SimpleText(S.sDialDisp, FNT.M2, w / 2, h / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Composez un numéro", FNT.S1, w / 2, h / 2, COL.Grey2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local vName = vBody:Add("DPanel")
    vName:Dock(TOP)
    vName:DockMargin(U.p10, 0, U.p10, U.p6)
    vName:SetTall(FontH("S1"))
    function vName:Paint(w, h)
        if S.sDialName ~= "" then draw.SimpleText(S.sDialName or "", FNT.S1, w / 2, h / 2, COL.Blue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    end

    local vPad = vBody:Add("DPanel")
    vPad:Dock(TOP)
    vPad:SetTall(U.keyS * 5 + U.keyGapY * 4)
    vPad.Paint = NoPaint
    local tKeys = {}
    local function Key(sKind, sDigit, sLetters, fcClick)
        local b = vPad:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sKind, b.sDigit, b.sLetters = sKind, sDigit, sLetters
        b.DoClick = function() LP.Blur() fcClick() end
        b.Paint = PaintKey
        tKeys[#tKeys + 1] = b
        return b
    end
    for _, tK in ipairs(KEYS) do
        Key("digit", tK[1], tK[2], function()
            if #S.dial >= 14 then return end
            S.dial = S.dial .. tK[1]
            SunsetPhone:PlaySound("tap")
            UpdateDial()
        end)
    end
    Key("blank", "", "", function() end):SetCursor("arrow")
    Key("call", "", "", function() ACT.Call(S.dial) end)
    Key("del", "", "", function()
        if S.dial == "" then return end
        S.dial = S.dial:sub(1, -2)
        SunsetPhone:PlaySound("tap")
        UpdateDial()
    end)
    function vPad:PerformLayout(w)
        local iTotal = U.keyS * 3 + U.keyGapX * 2
        local x0 = math.floor((w - iTotal) / 2)
        for i, b in ipairs(tKeys) do
            local iCol, iRow = (i - 1) % 3, math.floor((i - 1) / 3)
            b:SetPos(x0 + iCol * (U.keyS + U.keyGapX), iRow * (U.keyS + U.keyGapY))
            b:SetSize(U.keyS, U.keyS)
        end
    end
    ctx.fcUpdate = UpdateDial
end

SCREENS.phone = function(ctx)
    local sTab = S.tab.phone or "keypad"
    if S.sub and S.sub.name == "contact" then
        local sNum = tostring(S.sub.param or "")
        Header(ctx, NameOf(sNum), { back = "Retour" })
        ctx.fcUpdate = function() ctx.vHead:SetTitle(NameOf(sNum)) end
        Scroll(ctx, function(v) FillContact(v, sNum) end)
        return
    end
    if sTab == "recents" then
        Header(ctx, "Récents")
        Tabs(ctx, PHONE_TABS, sTab)
        Scroll(ctx, FillRecents)
    elseif sTab == "contacts" then
        Header(ctx, "Contacts", { icon = "plus", onAction = ACT.NewContact })
        local vBar = ctx.vApp:Add("DPanel")
        vBar:Dock(TOP)
        vBar:SetTall(R(2.4) + R(1))
        vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
        vBar.Paint = NoPaint
        local vSearch = MakeEntry(vBar, { placeholder = "Rechercher", max = 32, value = S.tab.q or "", icon = "search", bg = COL.Card, radius = R(0.75) })
        vSearch:Dock(FILL)
        vSearch.OnChange = function(_, sValue)
            S.tab.q = sValue
            LP.Refill()
        end
        Tabs(ctx, PHONE_TABS, sTab)
        Scroll(ctx, FillContacts)
    else
        Header(ctx, "Clavier")
        Tabs(ctx, PHONE_TABS, sTab)
        BuildKeypad(ctx)
    end
end

-- =====================================================================
-- App Messages

local function PaintDayLine(self, w, h)
    draw.SimpleText(self.sText, FNT.B7, w / 2, h / 2, COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintBubble(self, w)
    local bMine = self.bMine
    local iW, iH = self.iBubW, self.iBubH
    local x = bMine and (w - iW) or 0
    local cBg = bMine and COL.Blue or COL.Card2
    draw.RoundedBox(U.bubR, x, 0, iW, iH, cBg)
    -- coin de la "queue" presque carre (comme iMessage)
    draw.RoundedBox(U.bubTail, bMine and (x + iW - U.bubR) or x, iH - U.bubR, U.bubR, U.bubR, cBg)
    if self.bPhoto and self:IsHovered() then draw.RoundedBox(U.bubR, x, 0, iW, iH, COL.Press) end

    local tx = x + self.iPadX
    local ty = self.iPadY
    if self.bPhoto then
        local iI = FontH("M1")
        SUI.DrawIcon("image", tx, ty + (U.bubLineH - iI) / 2, iI, COL.White)
        tx = tx + iI + U.p4
    end
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], FNT.M1, tx, ty + (i - 1) * U.bubLineH, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    draw.SimpleText(self.sTime, FNT.M7, x + iW - self.iPadX, iH - self.iPadY + U.p2, COL.TimeTxt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    return true
end

local function AddBubble(v, m, bMine)
    local sToken = PhotoToken(m.text)
    local sText, bPhoto = tostring(m.text or ""), false
    if sToken then
        if S.photoUrls[sToken] == "" then sText = "Photo indisponible" else sText = "Photo"; bPhoto = true end
    end
    local iMaxW = math.floor(U.contentW * 0.76)
    local iPadX, iPadY = U.p8, R(0.55)
    local iIconW = bPhoto and (FontH("M1") + U.p4) or 0
    local tLines, iTextW = WrapText(sText, FNT.M1, iMaxW - iPadX * 2 - iIconW)
    local sTime = FmtClock(m.time)
    local iTimeW = SUI.TextSize(sTime, FNT.M7)
    local iBubW = math.min(iMaxW, math.max(iTextW + iIconW, iTimeW) + iPadX * 2)
    local iBubH = iPadY * 2 + #tLines * U.bubLineH + FontH("M7")

    local vRow = v:Add("DButton")
    vRow:Dock(TOP)
    vRow:SetTall(iBubH + R(0.28))
    vRow:SetText("")
    vRow.bMine, vRow.bPhoto = bMine, bPhoto
    vRow.tLines, vRow.sTime = tLines, sTime
    vRow.iBubW, vRow.iBubH, vRow.iPadX, vRow.iPadY = iBubW, iBubH, iPadX, iPadY
    if bPhoto then
        vRow:SetCursor("hand")
        vRow.DoClick = function() LP.Blur() ACT.OpenPhoto(sToken) end
    else
        vRow:SetCursor("arrow")
    end
    vRow.Paint = PaintBubble
end

local function FillConv(v, sNum)
    AddSpace(v, U.p6)
    local tMsgs = S.convs[sNum] or {}
    local sLastDay
    for _, m in ipairs(tMsgs) do
        if istable(m) then
            local iTime = tonumber(m.time) or 0
            local sDay = os.date("%Y%m%d", iTime)
            if sDay ~= sLastDay then
                sLastDay = sDay
                local p = v:Add("DPanel")
                p:Dock(TOP)
                p:SetTall(FontH("B7") + R(0.9))
                p:SetMouseInputEnabled(false)
                p.sText = DayLabel(iTime)
                p.Paint = PaintDayLine
            end
            AddBubble(v, m, m.from == S.me.number)
        end
    end
    if #tMsgs == 0 then AddEmpty(v, nil, "Aucun message. Dites bonjour !", nil, R(2)) end
    AddSpace(v, U.p10)
end

local function PaintCompose(self, w, h)
    draw.RoundedBoxEx(U.screenR, 0, 0, w, h, COL.Compose, false, false, true, true)
end

local function PaintSend(self, w, h)
    local r = math.floor(math.min(w, h) / 2)
    Circle(w / 2, h / 2, r, self.bOn and COL.Blue or COL.Card2)
    local iI = R(1.1)
    SUI.DrawIcon("send", (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

-- Barre de saisie d'une conversation (le brouillon survit aux redessins)
local function Compose(ctx, sNum)
    local vBar = ctx.vApp:Add("DPanel")
    vBar:Dock(BOTTOM)
    vBar:SetTall(U.p6 + U.sendS + R(1.5))
    vBar:DockPadding(U.p8, U.p6, U.p8, R(1.5))
    vBar.Paint = PaintCompose
    ctx.bBottom = true

    local vSend = vBar:Add("DButton")
    vSend:Dock(RIGHT)
    vSend:SetWide(U.sendS)
    vSend:DockMargin(U.p5, 0, 0, 0)
    vSend:SetText("")
    vSend:SetCursor("hand")
    vSend.Paint = PaintSend

    local vEntry = MakeEntry(vBar, { placeholder = "Message", max = math.min(tonumber(C.MaxSMSLength) or 300, 300), value = S.smsDraft[sNum] or "", radius = math.floor(U.sendS / 2), line = COL.InputLine, bg = COL.Card })
    vEntry:Dock(FILL)
    vSend.bOn = Trim(S.smsDraft[sNum]) ~= ""

    local function Send()
        local sText = Trim(vEntry:GetValue())
        if sText == "" then return end
        -- on vide AVANT d'envoyer : l'echo du serveur redessine la conversation
        vEntry:SetValue("")
        S.smsDraft[sNum] = ""
        vSend.bOn = false
        Bridge.SendSMS(sNum, sText)
    end
    vEntry.OnChange = function(_, sValue)
        S.smsDraft[sNum] = sValue
        vSend.bOn = Trim(sValue) ~= ""
    end
    vEntry.OnEnter = function()
        Send()
        FocusLater(vEntry)
    end
    vSend.DoClick = function() LP.Blur() Send() end
    return vEntry
end

local function FillNewTo(v)
    local tAll = {}
    for _, t in ipairs(S.contacts) do tAll[#tAll + 1] = t end
    for _, t in ipairs(S.directory) do if not IsKnown(t.number) then tAll[#tAll + 1] = t end end
    if #tAll > 0 then
        local vList = AddList(v)
        for _, t in ipairs(tAll) do ContactRow(vList, t, ACT.OpenConv) end
    end
    AddSpace(v, U.p10)
end

local function FillConvList(v)
    local tArr = {}
    for sNum, tConv in pairs(S.convs) do
        if istable(tConv) and #tConv > 0 then tArr[#tArr + 1] = { number = tostring(sNum), last = tConv[#tConv] } end
    end
    table.sort(tArr, function(a, b) return (tonumber(a.last.time) or 0) > (tonumber(b.last.time) or 0) end)
    if #tArr == 0 then
        AddEmpty(v, "msg", "Aucune conversation", "Appuyez sur « Nouveau » pour écrire un message.")
        return
    end
    AddSpace(v, U.p2)
    local vList = AddList(v)
    for _, o in ipairs(tArr) do
        local iUnread = tonumber(S.unread[o.number]) or 0
        local bMine = o.last.from == S.me.number
        local sName = NameOf(o.number)
        AddRow(vList, {
            dot = (iUnread > 0) and COL.Blue or false,
            avatar = sName, title = sName,
            sub = (bMine and "Vous : " or "") .. SmsDisplayText(o.last.text),
            right = FmtWhen(o.last.time),
            onClick = function() ACT.OpenConv(o.number) end,
        })
    end
    AddSpace(v, U.p10)
end

SCREENS.sms = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "conv" then
        local sNum = tostring(tSub.param or "")
        Header(ctx, NameOf(sNum), { back = "Messages", icon = "info", onAction = function() ACT.ContactFromConv(sNum) end })
        -- conversation ouverte : lue, ses notifications n'ont plus lieu d'etre
        ctx.fcUpdate = function()
            S.unread[sNum] = 0
            LP.UpdateBadges()
            DropNotifs(function(t) return t.app == "sms" and istable(t.target) and istable(t.target.sub) and t.target.sub.param == sNum end)
            if IsValid(ctx.vHead) then ctx.vHead:SetTitle(NameOf(sNum)) end
        end
        ctx.fcUpdate()
        local vEntry = Compose(ctx, sNum)
        ctx.bStickBottom = true
        Scroll(ctx, function(v) FillConv(v, sNum) end)
        ctx.vScroll.iWait = 2
        ctx.vScroll.bToBottom = true
        FocusLater(vEntry)
        return
    end

    if tSub and tSub.name == "new" then
        Header(ctx, "Nouveau message", { back = "Annuler" })
        local vTop = ctx.vApp:Add("DPanel")
        vTop:Dock(TOP)
        vTop:DockPadding(U.p10, 0, U.p10, 0)
        vTop.Paint = NoPaint
        local vField = vTop:Add("DPanel")
        vField:Dock(TOP)
        vField:SetTall(R(3))
        vField:DockPadding(R(3), U.p2, U.p4, U.p2)
        function vField:Paint(w, h)
            draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card)
            draw.SimpleText("À :", FNT.M1, U.p9, h / 2, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local vTo = MakeEntry(vField, { placeholder = "Numéro (06 12 34 56 78)", max = NumLen() + 4, value = FmtNum(tSub.param or ""), phone = true })
        vTo:Dock(FILL)
        local vNote = AddText(vTop, "Ou choisissez un contact :", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p5, U.p6, U.p9)
        vTop:SetTall(R(3) + U.p5 + vNote.iLineH + U.p6)

        local vBottom = ctx.vApp:Add("DPanel")
        vBottom:Dock(BOTTOM)
        vBottom:SetTall(U.btnH + U.p4 + U.homeZone)
        vBottom:DockPadding(U.p10, U.p4, U.p10, U.homeZone)
        vBottom.Paint = NoPaint
        ctx.bBottom = true
        AddButton(vBottom, "Écrire le message", "blue", function()
            local sNum = CleanNum(vTo:GetValue())
            if #sNum ~= NumLen() then
                LP.Alert({ title = "Numéro invalide", text = "Un numéro fait " .. NumLen() .. " chiffres.", cancel = false })
                return
            end
            ACT.OpenConv(sNum)
        end)

        Scroll(ctx, FillNewTo)
        FocusLater(vTo)
        return
    end

    Header(ctx, "Messages", { action = "Nouveau", onAction = function() S.sub = { name = "new" }; LP.Render() end })
    Scroll(ctx, FillConvList)
end

-- =====================================================================
-- App Reglages

local function OpenSub(sName)
    S.sub = { name = sName }
    LP.Render()
end

local function FillSettings(v)
    AddSpace(v, U.p2)
    local vList = AddList(v)
    local sNum = ShowNum(S.me.number)
    if sNum == "" then sNum = "Numéro en attente..." end
    AddRow(vList, { avatar = S.me.name, avatarCol = COL.AvatarMe, title = S.me.name, sub = sNum .. " · appuyer pour copier", chev = true, onClick = function() ACT.Copy(S.me.number) end })

    AddSection(v, "Fond d'écran")
    vList = AddList(v)
    local tWalls = AllWalls()
    local tCur = CurrentWall(tWalls)
    AddRow(vList, { icon = "image", iconBg = COL.Purple, title = "Fond d'écran", sub = (tCur and tCur.name or "") .. " · " .. #tWalls .. " disponible" .. (#tWalls > 1 and "s" or ""), chev = true, onClick = function() OpenSub("walls") end })
    AddRow(vList, { icon = "moon", iconBg = COL.Indigo, title = "Flou d'accueil", sub = "Adoucit le fond derrière les icônes", switch = function() return SunsetPhone.Settings.blur ~= false end, onClick = function() ACT.Toggle("blur") end })

    AddSection(v, "Réseau")
    vList = AddList(v)
    AddRow(vList, { icon = "send", iconBg = COL.Orange, title = "Mode avion", sub = "Coupe appels, messages et notifications", switch = function() return SunsetPhone.Settings.airplane == true end, onClick = function() ACT.Toggle("airplane") end })
    AddRow(vList, { icon = "bell", iconBg = COL.Red, title = "Notifications", sub = "Choisir les applications autorisées", chev = true, onClick = function() OpenSub("notifs") end })
    AddRow(vList, { icon = "lock", iconBg = COL.Grey, title = "Numéros bloqués", sub = #S.blocked .. " numéro" .. (#S.blocked > 1 and "s" or ""), chev = true, onClick = function() OpenSub("blocked") end })

    AddSection(v, "Sons")
    vList = AddList(v)
    AddRow(vList, { icon = "soundoff", iconBg = COL.Red, title = "Mode silencieux", sub = "Sonnerie et SMS coupés", switch = function() return SunsetPhone.Settings.silent == true end, onClick = function() ACT.Toggle("silent") end })
    AddRow(vList, { icon = "soundon", iconBg = COL.Blue, title = "Sons de l'interface", sub = "Clics, déverrouillage", switch = function() return SunsetPhone.Settings.sounds ~= false end, onClick = function() ACT.Toggle("sounds") end })
    AddRow(vList, { icon = "shield", iconBg = COL.Grey2, title = "Mode streamer", sub = "Masque les numéros à l'écran", switch = function() return SunsetPhone.Settings.streamer == true end, onClick = function() ACT.Toggle("streamer") end })

    AddSection(v, "À propos")
    vList = AddList(v)
    AddRow(vList, { title = "Opérateur", right = S.carrier })
    AddRow(vList, { title = "Version", right = "SunsetPhone " .. S.version })
    AddRow(vList, { title = "Verrouiller l'écran", titleCol = COL.Blue, onClick = function() LP.Lock() end })
    AddSpace(v, U.p10)
end

local function FillNotifs(v)
    AddText(v, "Les applications décochées n'afficheront plus de notification.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p8, U.p2)
    local tApps = {}
    for _, tApp in ipairs(S.apps) do if not tApp.hidden then tApps[#tApps + 1] = tApp end end
    table.sort(tApps, function(a, b) return tostring(a.name) < tostring(b.name) end)
    local vList = AddList(v)
    for _, tApp in ipairs(tApps) do
        local sId = tApp.id
        AddRow(vList, { mat = AppIcon(tApp), icon = (not AppIcon(tApp)) and "bell" or nil, title = tApp.name, switch = function() return NotifOn(sId) end, onClick = function()
            local tNotifs = table.Copy(istable(SunsetPhone.Settings.notifs) and SunsetPhone.Settings.notifs or {})
            if NotifOn(sId) then tNotifs[sId] = false else tNotifs[sId] = nil end
            SaveSettings({ notifs = tNotifs })
        end })
    end
    AddSpace(v, U.p10)
end

local function FillBlocked(v)
    if #S.blocked == 0 then
        AddEmpty(v, "lock", "Aucun numéro bloqué", "Bloquez depuis une fiche de contact.")
        return
    end
    AddText(v, "Ces numéros ne peuvent ni vous appeler ni vous écrire.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p8, U.p2)
    local vList = AddList(v)
    for _, t in ipairs(S.blocked) do
        local sNum = t.number
        AddRow(vList, { avatar = t.name, title = t.name, sub = ShowNum(sNum), action = "Débloquer", onAction = function() Bridge.Block(sNum, "0") end })
    end
    AddSpace(v, U.p10)
end

local function PaintWallTile(self, w, h)
    local iB = R(0.18)
    local iRad = R(0.9)
    if self.bOn then draw.RoundedBox(iRad, 0, 0, w, h, COL.Blue) end
    local m = self.mThumb or (self.tWall.file == LP.sWallFile and LP.mWall) or nil
    if m then
        self.mDraw = m
        Sunset:DrawStencilMask(self.fcMask, self.fcDraw)
    else
        draw.RoundedBox(iRad - iB, iB, iB, w - iB * 2, h - iB * 2, COL.Card2)
        local iI = R(1.6)
        SUI.DrawIcon("image", (w - iI) / 2, (h - iI) / 2, iI, COL.Grey)
    end
    if self.tWall.store then
        local sTag = "STORE"
        local iTW = SUI.TextSize(sTag, FNT.B7) + U.p5
        draw.RoundedBox(R(0.35), U.p5, U.p5, iTW, FontH("B7") + U.p1, COL.Shadow)
        draw.SimpleText(sTag, FNT.B7, U.p5 + iTW / 2, U.p5, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    if self.bOn then
        local iC = R(1.3)
        Circle(w - U.p5 - iC / 2, U.p5 + iC / 2, iC / 2, COL.Blue)
        local iI = R(0.75)
        SUI.DrawIcon("check", w - U.p5 - iC / 2 - iI / 2, U.p5 + iC / 2 - iI / 2, iI, COL.White)
    end
    ShadowText(self.sName, FNT.B7, w / 2, h - U.p5, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    return true
end

local function FillWalls(v)
    AddSpace(v, U.p2)
    local tWalls = AllWalls()
    local tCur = CurrentWall(tWalls)
    local iCols, iGap, iTileH = 3, U.p6, R(10.4)
    local iRows = math.ceil(#tWalls / iCols)
    local vGrid = v:Add("DPanel")
    vGrid:Dock(TOP)
    vGrid:SetTall(math.max(0, iRows * iTileH + (iRows - 1) * iGap))
    vGrid.Paint = NoPaint
    local tTiles = {}
    for _, tWall in ipairs(tWalls) do
        local b = vGrid:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.tWall = tWall
        b.bOn = tCur ~= nil and tCur.id == tWall.id
        b.sName = SUI.Ellipsis(tWall.name, FNT.B7, math.floor(U.contentW / 3) - U.p4)
        -- miniature : seulement les fonds livres (un fond web n'est charge que s'il est actif)
        if not tostring(tWall.file):find("^https?://") then b.mThumb = WallMat(tWall.file) end
        local iB, iRad = R(0.18), R(0.9)
        b.fcMask = function()
            draw.RoundedBox(iRad - iB, iB, iB, b:GetWide() - iB * 2, b:GetTall() - iB * 2, color_white)
        end
        b.fcDraw = function()
            SUI.DrawMaterialCover(b.mDraw, iB, iB, b:GetWide() - iB * 2, b:GetTall() - iB * 2)
        end
        b.DoClick = function()
            LP.Blur()
            SaveSettings({ wallpaper = tWall.id }, true)
        end
        b.Paint = PaintWallTile
        tTiles[#tTiles + 1] = b
    end
    function vGrid:PerformLayout(w)
        local iW = math.floor((w - iGap * (iCols - 1)) / iCols)
        for i, b in ipairs(tTiles) do
            local iCol, iRow = (i - 1) % iCols, math.floor((i - 1) / iCols)
            b:SetPos(iCol * (iW + iGap), iRow * (iTileH + iGap))
            b:SetSize(iW, iTileH)
        end
    end
    AddText(v, "D'autres fonds sont en vente dans le Store, en Suncoins.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p6, U.p10, U.p2)
end

SCREENS.settings = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "notifs" then Header(ctx, "Notifications", { back = "Réglages" }) Scroll(ctx, FillNotifs) return end
    if tSub and tSub.name == "blocked" then Header(ctx, "Numéros bloqués", { back = "Réglages" }) Scroll(ctx, FillBlocked) return end
    if tSub and tSub.name == "walls" then
        Header(ctx, "Fond d'écran", { back = "Réglages" })
        LP.AskStore()
        Scroll(ctx, FillWalls)
        return
    end
    Header(ctx, "Réglages")
    Scroll(ctx, FillSettings)
end

-- =====================================================================
-- App Services (addon 911)

local SERVICE_TABS = {
    { id = "call",   name = "Appeler",    icon = "megaphone" },
    { id = "wanted", name = "Recherchés", icon = "shield" },
}

-- Chaque service a sa couleur et son pictogramme, reconnus sur le nom
local function ServiceLook(sId)
    local s = string.lower(tostring(sId or ""))
    if s:find("polic", 1, true) or s:find("pd", 1, true) then return COL.Blue, "shield" end
    if s:find("medec", 1, true) or s:find("méde", 1, true) or s:find("secour", 1, true) or s:find("ems", 1, true) or s:find("samu", 1, true) then return COL.Red, "heart" end
    if s:find("meca", 1, true) or s:find("méca", 1, true) or s:find("garag", 1, true) then return COL.Orange, "tool" end
    if s:find("taxi", 1, true) then return COL.Yellow, "car" end
    if s:find("pompi", 1, true) or s:find("feu", 1, true) then return COL.Orange, "warn" end
    return COL.Green, "megaphone"
end

local function WtLoad()
    S.wt.loading = true
    Bridge.Wanted()
end

local function FillServices(v)
    if #S.services == 0 then AddEmpty(v, "megaphone", "Aucun service disponible") return end
    AddText(v, "Appelez un service : votre position est transmise aux agents en service.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
    local vList = AddList(v)
    for _, tSvc in ipairs(S.services) do
        local sId = tostring(tSvc.id)
        local cCol, sIcon = ServiceLook(sId)
        local iPrice = tonumber(tSvc.price) or 0
        AddRow(vList, {
            icon = sIcon, iconBg = cCol, title = tSvc.name or sId,
            sub = tostring(tSvc.desc or "") .. (iPrice > 0 and (" · " .. iPrice .. " $") or ""),
            chev = true,
            onClick = function()
                LP.Alert({ title = "Appeler : " .. sId, text = "Message pour les agents (facultatif)", input = "Ex : agression rue principale", max = 80, ok = "Appeler", cb = function(sMsg)
                    Bridge.ServiceCall(sId, sMsg or "")
                    LP.PushNotif("services", "Services", "Appel envoyé : " .. sId)
                end })
            end,
        })
    end
    AddSpace(v, U.p10)
end

local function FillWanted(v)
    -- liste volatile : au-dela de 10 s on la redemande
    if not S.wt.loading and (not S.wt.loaded or RealTime() - S.wt.at > 10) then WtLoad() end
    if not S.wt.loaded then AddEmpty(v, nil, "Consultation du fichier...") return end
    if #S.wt.list == 0 then AddEmpty(v, "shield", "Aucun avis de recherche", "Personne n'est recherché en ce moment.") return end
    local n = #S.wt.list
    AddText(v, n .. " personne" .. (n > 1 and "s" or "") .. " recherchée" .. (n > 1 and "s" or "") .. ". Liste publique, mise à jour à chaque ouverture.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
    local vList = AddList(v)
    for _, t in ipairs(S.wt.list) do
        local bJail = t.jailed == true
        AddRow(vList, { icon = "shield", iconBg = bJail and COL.Grey2 or COL.Red, title = t.name, sub = t.reason, right = bJail and "En prison" or "Recherché", rightCol = bJail and COL.Grey or COL.Red })
    end
    AddSpace(v, U.p10)
end

SCREENS.services = function(ctx)
    local sTab = S.tab.services or "call"
    if sTab == "wanted" then
        Header(ctx, "Recherchés", { icon = "refresh", onAction = WtLoad })
        Tabs(ctx, SERVICE_TABS, sTab)
        Scroll(ctx, FillWanted)
        return
    end
    Header(ctx, "Services")
    Tabs(ctx, SERVICE_TABS, sTab)
    Scroll(ctx, FillServices)
end

-- =====================================================================
-- App Notes

local function NoteTitle() return S.noteSaved and "Enregistré" or "Enregistrement..." end

local function FillNotes(v)
    local tNotes = istable(SunsetPhone.Notes) and SunsetPhone.Notes or {}
    if #tNotes == 0 then AddEmpty(v, "edit", "Aucune note") return end
    AddSpace(v, U.p2)
    local vList = AddList(v)
    for i, tNote in ipairs(tNotes) do
        local sText = tostring(istable(tNote) and tNote.text or "")
        local s1, s2 = sText:match("^([^\n]*)\n?([^\n]*)")
        AddRow(vList, {
            title = (s1 and s1 ~= "") and s1 or "Nouvelle note",
            sub = FmtWhen(istable(tNote) and tNote.time) .. ((s2 and s2 ~= "") and (" · " .. s2) or ""),
            chev = true,
            onClick = function() S.sub = { name = "edit", param = i }; LP.Render() end,
        })
    end
    AddSpace(v, U.p10)
end

SCREENS.notes = function(ctx)
    if S.sub and S.sub.name == "edit" then
        local iIdx = tonumber(S.sub.param) or 0
        local tNote = istable(SunsetPhone.Notes) and SunsetPhone.Notes[iIdx]
        if not istable(tNote) then
            S.sub = nil
            LP.Render(true)
            return
        end
        Header(ctx, "", { back = "Notes", fcTitle = NoteTitle, action = "Supprimer", actionRed = true, onAction = function() ACT.DelNote(iIdx) end })
        AddText(ctx.vApp, FmtWhen(tNote.time), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p4, U.p10)
        local vEd = MakeEntry(ctx.vApp, { placeholder = "Écrivez votre note...", max = 4000, value = tostring(tNote.text or ""), multiline = true, fontRem = 1 })
        vEd:Dock(FILL)
        vEd:DockMargin(U.p2, 0, U.p2, U.homeZone)
        vEd.OnChange = function(_, sValue)
            local tList = SunsetPhone.Notes
            if not istable(tList) or not istable(tList[iIdx]) then return end
            tList[iIdx].text = sValue
            tList[iIdx].time = os.time()
            S.noteSaved = false
            timer.Create("SunsetPhone:LuaNotes", 0.6, 1, function()
                SaveNotes()
                S.noteSaved = true
            end)
        end
        FocusLater(vEd)
        return
    end
    Header(ctx, "Notes", { action = "Nouvelle", onAction = ACT.NewNote })
    Scroll(ctx, FillNotes)
end

-- =====================================================================
-- App Calculatrice (meme logique que le JS)

local function CalcInit()
    if not S.calc then S.calc = { disp = "0", acc = nil, op = nil, fresh = true } end
    return S.calc
end

local function CalcNum(s) return tonumber((tostring(s):gsub(",", "."))) or 0 end

local function CalcFmt(v)
    if v ~= v or v == math.huge or v == -math.huge then return "Erreur" end
    local fRound = math.Round(v * 1e10) / 1e10
    if fRound ~= fRound or fRound == math.huge or fRound == -math.huge then fRound = v end
    local s = tostring(fRound)
    if #s > 12 then
        s = string.format("%.9g", v)
        if s:find("%.") and not s:find("e") then s = s:gsub("0+$", ""):gsub("%.$", "") end
    end
    return (s:gsub("%.", ","))
end

local function CalcApply(c)
    local a, b = c.acc, CalcNum(c.disp)
    if c.op == "+" then return a + b end
    if c.op == "-" then return a - b end
    if c.op == "*" then return a * b end
    if c.op == "/" then return (b == 0) and (0 / 0) or (a / b) end
    return b
end

local function CalcKey(k)
    local c = CalcInit()
    if k == "AC" then
        S.calc = nil
        CalcInit()
    elseif k == "+-" then
        if c.disp:sub(1, 1) == "-" then c.disp = c.disp:sub(2) else c.disp = (c.disp == "0") and "0" or ("-" .. c.disp) end
    elseif k == "%" then
        c.disp = CalcFmt(CalcNum(c.disp) / 100)
    elseif k == "=" then
        if c.op and c.acc then
            c.disp = CalcFmt(CalcApply(c))
            c.acc, c.op = nil, nil
        end
        c.fresh = true
    elseif k == "+" or k == "-" or k == "*" or k == "/" then
        if c.op and c.acc and not c.fresh then c.disp = CalcFmt(CalcApply(c)) end
        c.acc = CalcNum(c.disp)
        c.op = k
        c.fresh = true
    elseif k == "," then
        if c.fresh then
            c.disp = "0,"
            c.fresh = false
        elseif not c.disp:find(",", 1, true) then
            c.disp = c.disp .. ","
        end
    else
        if c.fresh or c.disp == "0" then
            c.disp = k
            c.fresh = false
        elseif #(c.disp:gsub("[-,]", "")) < 12 then
            c.disp = c.disp .. k
        end
    end
end

local CALC_KEYS = {
    { "AC", "g" }, { "+-", "g", "±" }, { "%", "g" }, { "/", "o", "÷" },
    { "7" }, { "8" }, { "9" }, { "*", "o", "×" },
    { "4" }, { "5" }, { "6" }, { "-", "o", "-" },
    { "1" }, { "2" }, { "3" }, { "+", "o" },
    { "0", "z" }, { ",", "" }, { "=", "o" },
}

local function PaintCalcKey(self, w, h)
    local sKind = self.sKind
    local c = S.calc
    local bOn = sKind == "o" and c and c.op == self.sKey and c.fresh
    local cBg, cTxt = COL.CalcKey, COL.White
    if sKind == "g" then cBg, cTxt = COL.CalcGrey, COL.Black
    elseif sKind == "o" then cBg = COL.Orange end
    if bOn then cBg, cTxt = COL.White, COL.Orange end
    local r = math.floor(h / 2)
    draw.RoundedBox(r, 0, 0, w, h, cBg)
    if self:IsDown() then draw.RoundedBox(r, 0, 0, w, h, COL.Press) end
    if sKind == "z" then
        draw.SimpleText(self.sLabel, FNT.M2, r, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(self.sLabel, FNT.M2, w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return true
end

SCREENS.calculator = function(ctx)
    CalcInit()
    Header(ctx, "Calculatrice")
    local vBody = ctx.vApp:Add("DPanel")
    vBody:Dock(FILL)
    vBody:DockMargin(U.p10, 0, U.p10, U.homeZone)
    vBody.iGridTop = 0
    function vBody:Paint(w)
        local c = S.calc
        if not c then return end
        local sFont = (#c.disp > 8) and FNT.M29 or FNT.M44
        draw.SimpleText(c.disp, sFont, w - U.p6, self.iGridTop - U.p5, COL.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
    local tKeys = {}
    for _, tK in ipairs(CALC_KEYS) do
        local b = vBody:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sKey, b.sKind, b.sLabel = tK[1], tK[2] or "", tK[3] or tK[1]
        b.DoClick = function() LP.Blur() CalcKey(tK[1]) end
        b.Paint = PaintCalcKey
        tKeys[#tKeys + 1] = b
    end
    function vBody:PerformLayout(w, h)
        local iGap = R(0.62)
        local iKey = math.floor((w - iGap * 3) / 4)
        local iRows = 5
        local iTop = h - (iKey * iRows + iGap * (iRows - 1))
        self.iGridTop = iTop
        local iSlot = 0
        for _, b in ipairs(tKeys) do
            local iCol, iRow = iSlot % 4, math.floor(iSlot / 4)
            local iSpan = (b.sKind == "z") and 2 or 1
            b:SetPos(iCol * (iKey + iGap), iTop + iRow * (iKey + iGap))
            b:SetSize(iKey * iSpan + iGap * (iSpan - 1), iKey)
            iSlot = iSlot + iSpan
        end
    end
end

-- =====================================================================
-- Accueil

local function PaintHome(self, w)
    if SunsetPhone.Settings.blur ~= false then draw.RoundedBox(U.screenR, 0, 0, w, U.screenH, COL.HomeDim) end
    local iD = U.dotS
    local x = math.floor(w / 2 - iD - U.dotGap / 2)
    Circle(x + iD / 2, U.dotsY + iD / 2, iD / 2, COL.White)
    Circle(x + iD + U.dotGap + iD / 2, U.dotsY + iD / 2, iD / 2, COL.DotOff)
end

local function PaintDock(self, w, h)
    draw.RoundedBox(U.dockR, 0, 0, w, h, COL.Glass)
end

local function PaintTile(self, w)
    local iS = U.iconS
    local x, y = math.floor((w - iS) / 2), self.iTop
    if self:IsDown() then
        iS = math.Round(U.iconS * 0.9)
        x = math.floor((w - iS) / 2)
        y = self.iTop + math.floor((U.iconS - iS) / 2)
    end
    if self.mIcon then
        surface.SetMaterial(self.mIcon)
        surface.SetDrawColor(COL.White)
        surface.DrawTexturedRect(x, y, iS, iS)
    else
        draw.RoundedBox(U.iconR, x, y, iS, iS, COL.Grey2)
        draw.SimpleText(self.sLetter, FNT.B15, x + iS / 2, y + iS / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local sBadge = LP.tBadges[self.sId]
    if sBadge then
        local iBH = R(1.35)
        local iBW = math.max(iBH, SUI.TextSize(sBadge, FNT.B7) + R(0.76))
        local bx = math.floor((w + U.iconS) / 2) + R(0.4) - iBW
        draw.RoundedBox(math.floor(iBH / 2), bx, self.iTop - R(0.4), iBW, iBH, COL.Badge)
        draw.SimpleText(sBadge, FNT.B7, bx + iBW / 2, self.iTop - R(0.4) + iBH / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if self.sLabel then
        ShadowText(self.sLabel, FNT.M7, w / 2, self.iTop + U.iconS + U.p4, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    return true
end

local function AppTile(vParent, tApp, bLabel, iTop)
    local b = vParent:Add("DButton")
    b:SetText("")
    b:SetCursor("hand")
    b.sId = tApp.id
    b.mIcon = AppIcon(tApp)
    b.sLetter = FirstChar(tostring(tApp.name or "?"))
    b.iTop = iTop
    b.DoClick = function() LP.Blur() LP.OpenApp(tApp.id) end
    b.Paint = PaintTile
    if bLabel then b.sRawLabel = tostring(tApp.name or tApp.id) end
    return b
end

function LP.BuildHome()
    LP.bHomeDirty = false
    local vHome = LP.vHome
    vHome:Clear()

    local tGrid, tDock = {}, {}
    for _, tApp in ipairs(S.apps) do
        if not tApp.hidden then
            local iDock = tonumber(tApp.dock)
            if iDock and iDock >= 1 and iDock <= 6 then tDock[#tDock + 1] = tApp else tGrid[#tGrid + 1] = tApp end
        end
    end
    table.sort(tDock, function(a, b) return (tonumber(a.dock) or 0) < (tonumber(b.dock) or 0) end)

    -- grille (defilante s'il y a beaucoup d'apps)
    local iTop = R(5.4) - U.tileTop
    local iBottom = U.dotsY - U.p8
    local vGrid = vHome:Add("SUI.Scroll")
    vGrid:SetPos(R(1.1), iTop)
    vGrid:SetSize(U.screenW - R(2.2), iBottom - iTop)
    vGrid:GetVBar():SetWide(0)

    local iCols, iGapX, iGapY = 4, U.p5, R(1.35)
    local iCellW = math.floor((vGrid:GetWide() - iGapX * (iCols - 1)) / iCols)
    local iTileH = U.tileTop + U.iconS + U.p4 + FontH("M7") + U.p2
    local iRows = math.ceil(#tGrid / iCols)
    local vCont = vGrid:Add("DPanel")
    vCont:Dock(TOP)
    vCont:SetTall(math.max(1, iRows * iTileH + math.max(0, iRows - 1) * (iGapY - U.tileTop)))
    vCont.Paint = NoPaint
    for i, tApp in ipairs(tGrid) do
        local iCol, iRow = (i - 1) % iCols, math.floor((i - 1) / iCols)
        local vTile = AppTile(vCont, tApp, true, U.tileTop)
        vTile:SetPos(iCol * (iCellW + iGapX), iRow * (iTileH + iGapY - U.tileTop))
        vTile:SetSize(iCellW, iTileH)
        vTile.sLabel = SUI.Ellipsis(vTile.sRawLabel, FNT.M7, iCellW)
    end

    -- dock
    local vDock = vHome:Add("DPanel")
    local iDockW = U.screenW - U.dockX * 2
    vDock:SetPos(U.dockX, U.screenH - U.dockB - U.dockH)
    vDock:SetSize(iDockW, U.dockH)
    vDock.Paint = PaintDock
    local n = #tDock
    if n > 0 then
        local iAvail = iDockW - U.p7 * 2
        local iSlot = iAvail / n
        local iTileW = U.iconS + U.p8
        local iDockTop = math.floor((U.dockH - U.iconS) / 2)
        for i, tApp in ipairs(tDock) do
            local vTile = AppTile(vDock, tApp, false, iDockTop)
            vTile:SetPos(math.floor(U.p7 + iSlot * (i - 0.5) - iTileW / 2), 0)
            vTile:SetSize(iTileW, U.dockH)
        end
    end
end

-- =====================================================================
-- Ecran verrouille, barre d'etat, appel, banniere

function LP.UpdateClock()
    LP.iClockMin = math.floor(os.time() / 60)
    LP.sClock = os.date("%H:%M")
    local t = os.date("*t")
    local s = FR_DAYS[t.wday] .. " " .. t.day .. " " .. FR_MONTHS[t.month]
    LP.sDate = string.upper(s:sub(1, 1)) .. s:sub(2)
end

local function PaintLock(self, w, h)
    ShadowText(LP.sDate, FNT.S11, w / 2, U.lockDateY, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    ShadowText(LP.sClock, FNT.B6, w / 2, U.lockTimeY, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    if SunsetPhone:IsOpen() then
        local f = 0.45 + 0.5 * (0.5 + 0.5 * math.sin(RealTime() * 2.6))
        draw.SimpleText("Appuyez pour déverrouiller", FNT.M7, w / 2, h - R(1.35), SUI.Alpha(COL.White, 255 * f), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
    return true
end

local function PaintCirc(self, w, h)
    Circle(w / 2, h / 2, w / 2, self:IsDown() and COL.Sep2 or COL.Glass)
    local iI = R(1.4)
    SUI.DrawIcon(self.sIcon, (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

local function PaintStatus(self, w, h)
    local cy = U.statusH / 2 + R(0.075)
    draw.SimpleText(LP.sClock, FNT.S1, U.stLeft, cy, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- droite : batterie, reseau, barres
    local x = w - U.stRight - U.batW - R(0.18)
    local by = math.floor(cy - U.batH / 2)
    draw.RoundedBox(R(0.3), x, by, U.batW, U.batH, COL.BatLine)
    local iIn = U.batT + U.batPad
    draw.RoundedBox(R(0.12), x + iIn, by + iIn, U.batW - iIn * 2, U.batH - iIn * 2, COL.White)
    draw.RoundedBoxEx(R(0.08), x + U.batW + R(0.04), by + R(0.27), R(0.14), R(0.32), COL.BatLine, false, true, false, true)
    x = x - R(0.42)

    if SunsetPhone.Settings.airplane then
        local iI = R(0.95)
        SUI.DrawIcon("send", x - iI, cy - iI / 2, iI, COL.White)
    else
        draw.SimpleText("5G", FNT.B7, x, cy, COL.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        x = x - U.netW - R(0.42)
        local iBottom = math.floor(cy + U.sigH / 2)
        for i = 4, 1, -1 do
            local iBarH = math.max(2, math.Round(U.sigH * (0.05 + 0.25 * i)))
            surface.SetDrawColor(COL.White)
            surface.DrawRect(x - U.sigW, iBottom - iBarH, U.sigW, iBarH)
            x = x - U.sigW - U.sigGap
        end
    end

    -- Dynamic Island (point vert pendant un appel)
    local ix = math.floor((w - U.islandW) / 2)
    draw.RoundedBox(math.floor(U.islandH / 2), ix, U.islandY, U.islandW, U.islandH, COL.Black)
    Circle(ix + U.islandW - R(0.7) - U.lensS / 2, U.islandY + U.islandH / 2, U.lensS / 2, COL.Lens)
    if S.call then
        local iD = R(0.55)
        local cDot = (math.sin(RealTime() * 5.7) > -0.3) and COL.Green or COL.Card2
        Circle(ix + R(0.8) + iD / 2, U.islandY + U.islandH / 2, iD / 2, cDot)
    end
end

-- Micro (bouton "muet") : demi-anneau en quadrilateres precalcules
local function BuildMic(b, s)
    local cx, cy = s / 2, s / 2
    local cy0 = cy - s * 0.06
    local fOut, fIn = s * 0.27, s * 0.21
    local tPolys = {}
    local n = 10
    for i = 0, n - 1 do
        local a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
        tPolys[#tPolys + 1] = {
            { x = cx + math.cos(a0) * fOut, y = cy0 + math.sin(a0) * fOut },
            { x = cx + math.cos(a1) * fOut, y = cy0 + math.sin(a1) * fOut },
            { x = cx + math.cos(a1) * fIn,  y = cy0 + math.sin(a1) * fIn },
            { x = cx + math.cos(a0) * fIn,  y = cy0 + math.sin(a0) * fIn },
        }
    end
    b.tMic = {
        polys = tPolys,
        capX = math.Round(cx - s * 0.15), capY = math.Round(cy - s * 0.4), capW = math.Round(s * 0.3), capH = math.Round(s * 0.46),
        stemX = math.Round(cx - s * 0.03), stemY = math.Round(cy0 + fOut), stemW = math.max(2, math.Round(s * 0.06)), stemH = math.Round(s * 0.1),
        baseX = math.Round(cx - s * 0.15), baseW = math.Round(s * 0.3),
    }
end

local function PaintMini(self, w, h)
    local bOn = S.callOpt[self.sWhat] == true
    local bActive = S.call ~= nil and S.call.state == "active"
    Circle(w / 2, h / 2, w / 2, bOn and COL.White or COL.CircOff)
    local c = bOn and COL.Dark or (bActive and COL.White or COL.IconOff)
    if self.sWhat == "mute" then
        local t = self.tMic
        if t then
            draw.RoundedBox(math.floor(t.capW / 2), t.capX, t.capY, t.capW, t.capH, c)
            draw.NoTexture()
            surface.SetDrawColor(c)
            for i = 1, #t.polys do surface.DrawPoly(t.polys[i]) end
            surface.DrawRect(t.stemX, t.stemY, t.stemW, t.stemH)
            surface.DrawRect(t.baseX, t.stemY + t.stemH, t.baseW, t.stemW)
        end
    else
        local iI = math.Round(w * 0.42)
        SUI.DrawIcon("soundon", (w - iI) / 2, (h - iI) / 2, iI, c)
    end
    return true
end

local function PaintCallBtn(self, w, h)
    local r = U.cbtnS / 2
    if self.bGreen then r = r * (1 + 0.04 * (1 + math.sin(RealTime() * 5.2))) end
    local cx, cy = w / 2, U.cbtnS / 2
    Circle(cx, cy, r, self.bGreen and COL.Green or COL.Red)
    if self:IsDown() then Circle(cx, cy, r, COL.Press) end
    local iI = R(2.1)
    if self.bGreen then
        SUI.DrawIcon("phone", cx - iI / 2, cy - iI / 2, iI, COL.White)
    else
        DrawIconRot("phone", cx, cy, iI, COL.White, -135)
    end
    draw.SimpleText(self.sLabel, FNT.M7, cx, U.cbtnS + U.p6, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    return true
end

local function PaintCall(self, w, h)
    draw.RoundedBox(U.screenR, 0, 0, w, h, COL.CallBg)
    local cx = w / 2
    Circle(cx, U.callAvY + U.callAvR, U.callAvR, COL.Avatar)
    draw.SimpleText(self.sIni or "", FNT.B2, cx, U.callAvY + U.callAvR, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.sNameE or "", FNT.B2, cx, U.callNameY, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(LP.sCallSt or "", FNT.M1, cx, U.callStY, COL.CallSt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function UpdateCallStatus()
    local tCall = S.call
    if tCall then
        if tCall.state == "incoming" then LP.sCallSt = "Appel entrant..."
        elseif tCall.state == "outgoing" then LP.sCallSt = "Appel en cours..."
        else
            LP.iCallSec = math.floor(RealTime() - S.callSince)
            LP.sCallSt = FmtDur(LP.iCallSec)
        end
    elseif S.callEnd then
        LP.sCallSt = S.callEnd.text
    end
end

function LP.RefreshCall()
    local vCall = LP.vCall
    if not IsValid(vCall) then return end
    local tShow = S.call or S.callEnd
    vCall:SetVisible(tShow ~= nil)
    if not tShow then return end
    local sName = tShow.name and tostring(tShow.name) or ShowNum(tShow.number)
    vCall.sIni = Initials(sName)
    vCall.sNameE = SUI.Ellipsis(sName, FNT.B2, U.screenW - R(2))
    UpdateCallStatus()

    local vBtns = LP.vCallBtns
    vBtns:Clear()
    local sState = S.call and S.call.state or "ended"
    local tDefs = {}
    if sState == "incoming" then
        tDefs = { { "Refuser", false, Bridge.Hangup }, { "Accepter", true, Bridge.Answer } }
    elseif sState ~= "ended" then
        tDefs = { { "Raccrocher", false, Bridge.Hangup } }
    end
    local iAvail = U.screenW - R(4.8)
    local iSlot = iAvail / math.max(1, #tDefs)
    local iBtnW = U.cbtnS + R(2)
    for i, tDef in ipairs(tDefs) do
        local b = vBtns:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sLabel, b.bGreen = tDef[1], tDef[2]
        b.DoClick = function() tDef[3]() end
        b.Paint = PaintCallBtn
        b:SetSize(iBtnW, vBtns:GetTall())
        b:SetPos(math.floor(R(2.4) + iSlot * (i - 0.5) - iBtnW / 2), 0)
    end
end

local function PaintBanner(self, w, h)
    local t = LP.tBanner
    if not t then return true end
    draw.RoundedBox(U.notifR, 0, 0, w, h, COL.Banner)
    local x = U.p8
    local m = AppIconById(t.app)
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(COL.White)
        surface.DrawTexturedRect(x, (h - U.notifIco) / 2, U.notifIco, U.notifIco)
    end
    x = x + U.notifIco + U.p7
    local iTimeW = SUI.TextSize("maintenant", FNT.M7)
    draw.SimpleText(SUI.Ellipsis(t.title, FNT.B8, w - x - U.p8 - iTimeW - U.p4), FNT.B8, x, h / 2 - U.p1, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(SUI.Ellipsis(t.text, FNT.M8, w - x - U.p8), FNT.M8, x, h / 2 + U.p1, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("maintenant", FNT.M7, w - U.p8, U.p6, COL.TimeTxt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    return true
end

local function PaintChassis(self, w, h)
    local xL = U.bodyX - U.sideW
    draw.RoundedBoxEx(U.sideR, xL, U.vol1Y, U.sideW, U.vol1H, COL.SideBtn, true, false, true, false)
    draw.RoundedBoxEx(U.sideR, xL, U.vol2Y, U.sideW, U.volH, COL.SideBtn, true, false, true, false)
    draw.RoundedBoxEx(U.sideR, xL, U.vol3Y, U.sideW, U.volH, COL.SideBtn, true, false, true, false)
    draw.RoundedBoxEx(U.sideR, w - U.bodyX, U.powerY, U.sideW, U.powerH, COL.SideBtn, false, true, false, true)
    draw.RoundedBox(U.bodyR, U.bodyX, 0, U.bodyW, h, COL.BodyRing)
    Sunset:DrawStencilMask(MaskBody, DrawBody)
end

local function PaintScreen()
    Sunset:DrawStencilMask(MaskScreen, DrawWall)
end

local function Layer(vParent, sClass, iZ)
    local v = vParent:Add(sClass)
    v:SetPos(0, 0)
    v:SetSize(U.screenW, U.screenH)
    v:SetZPos(iZ)
    if sClass == "DButton" then v:SetText("") end
    return v
end

-- vFrame : le popup d'ouverture. Le telephone est cree DIRECTEMENT dedans
-- (comme les menus du kit, qui recoivent bien les clics) : plus de support
-- sans entree ni de deplacement de panneau, qui empechaient tout clic en jeu.
function LP.Build(vFrame)
    SUI = SunsetUI
    local iW, iH = SunsetPhone:GetScreenSize()
    BuildUnits(iW, iH)
    LP.UpdateClock()

    LP.vHolder = nil
    local vPhone = vgui.Create("DPanel", vFrame)
    vPhone:SetSize(iW, iH)
    vPhone:SetPos(SunsetPhone:GetScreenX(), ScrH() + 8)
    vPhone.Paint = PaintChassis
    -- bouton lateral droit : ranger le telephone
    function vPhone:OnMousePressed()
        local x, y = self:CursorPos()
        if x >= iW - U.bodyX and y >= U.powerY and y <= U.powerY + U.powerH then SunsetPhone:Close() end
    end
    LP.vPhone = vPhone
    SunsetPhone.fY = ScrH() + 8

    local vScreen = vPhone:Add("DPanel")
    vScreen:SetPos(U.screenX, U.screenY)
    vScreen:SetSize(U.screenW, U.screenH)
    vScreen.Paint = PaintScreen
    LP.vScreen = vScreen

    -- Accueil
    LP.vHome = Layer(vScreen, "DPanel", 20)
    LP.vHome.Paint = PaintHome

    -- App ouverte
    LP.vApp = Layer(vScreen, "DPanel", 25)
    function LP.vApp:Paint(w, h) draw.RoundedBox(U.screenR, 0, 0, w, h, COL.Black) end
    -- Rafraichissement periodique de l'ecran courant (ctx.fcTick toutes les ctx.fTickEvery s)
    function LP.vApp:Think()
        local ctx = LP.ctx
        if not ctx or not ctx.fcTick or not SunsetPhone:IsOpen() then return end
        local fNow = RealTime()
        if (ctx.fTickNext or 0) > fNow then return end
        ctx.fTickNext = fNow + (ctx.fTickEvery or 1)
        ctx.fcTick(ctx)
    end
    LP.vApp:SetVisible(false)

    -- Ecran verrouille (un tap deverrouille)
    local vLock = Layer(vScreen, "DButton", 30)
    vLock:SetCursor("hand")
    vLock.Paint = PaintLock
    -- Deverrouillage des l'appui (sans attendre le relache) : plus robuste
    vLock.OnMousePressed = function(self, iCode)
        if iCode == MOUSE_LEFT and SunsetPhone:IsOpen() then LP.Unlock() end
    end
    vLock.DoClick = function() if SunsetPhone:IsOpen() then LP.Unlock() end end
    LP.vLock = vLock
    local function Circ(sIcon, x, fcClick)
        local b = vLock:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetSize(U.circS, U.circS)
        b:SetPos(x, U.screenH - R(2.9) - U.circS)
        b.sIcon = sIcon
        b.DoClick = function() if SunsetPhone:IsOpen() then fcClick() end end
        b.Paint = PaintCirc
    end
    Circ("bulb", R(2.9), function() Bridge.Flashlight() end)
    Circ("image", U.screenW - R(2.9) - U.circS, function() Bridge.Camera() end)

    -- Appel
    local vCall = Layer(vScreen, "DPanel", 55)
    vCall.Paint = PaintCall
    function vCall:Think()
        if not S.call and S.callEnd and RealTime() > S.callEnd.fUntil then
            S.callEnd = nil
            LP.RefreshCall()
            return
        end
        if S.call and S.call.state == "active" and math.floor(RealTime() - S.callSince) ~= LP.iCallSec then
            UpdateCallStatus()
        end
    end
    LP.vCall = vCall
    local iMiniX = math.floor((U.screenW - U.miniS * 2 - R(1.6)) / 2)
    for i, sWhat in ipairs({ "mute", "speaker" }) do
        local b = vCall:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetSize(U.miniS, U.miniS)
        b:SetPos(iMiniX + (i - 1) * (U.miniS + R(1.6)), U.miniY)
        b.sWhat = sWhat
        if sWhat == "mute" then BuildMic(b, U.miniS) end
        -- muet / haut-parleur : seulement en ligne, remis a zero a chaque appel
        b.DoClick = function()
            if not S.call or S.call.state ~= "active" then return end
            S.callOpt[sWhat] = not S.callOpt[sWhat]
            Bridge.CallOpt(sWhat, S.callOpt[sWhat] and "1" or "0")
        end
        b.Paint = PaintMini
    end
    local vBtns = vCall:Add("DPanel")
    local iBtnsH = U.cbtnS + U.p6 + FontH("M7") + U.p2
    vBtns:SetPos(0, U.screenH - R(4.2) - iBtnsH)
    vBtns:SetSize(U.screenW, iBtnsH)
    vBtns.Paint = NoPaint
    LP.vCallBtns = vBtns

    -- Barre d'etat (ne capte pas la souris)
    local vStatus = vScreen:Add("DPanel")
    vStatus:SetPos(0, 0)
    vStatus:SetSize(U.screenW, U.statusH)
    vStatus:SetZPos(60)
    vStatus:SetMouseInputEnabled(false)
    vStatus.Paint = PaintStatus
    function vStatus:Think()
        if math.floor(os.time() / 60) ~= LP.iClockMin then LP.UpdateClock() end
    end
    LP.vStatus = vStatus

    -- Zone de l'heure : sept taps ouvrent l'app cachee (Darknet, cl_phone_lua_social.lua)
    local vClock = vScreen:Add("DButton")
    vClock:SetText("")
    vClock:SetPos(U.stLeft - U.p5, U.p4)
    vClock:SetSize(R(4.6), U.statusH - U.p6)
    vClock:SetZPos(61)
    vClock:SetCursor("arrow")
    vClock.Paint = NoPaint
    vClock.DoClick = function() if LP.OnClockTap and not S.locked then LP.OnClockTap() end end

    -- Barre d'accueil
    local vHomeBar = vScreen:Add("DButton")
    vHomeBar:SetText("")
    vHomeBar:SetCursor("hand")
    vHomeBar:SetSize(R(12), R(1.7))
    vHomeBar:SetPos(math.floor((U.screenW - R(12)) / 2), U.screenH - R(1.7))
    vHomeBar:SetZPos(65)
    function vHomeBar:Paint(w, h)
        local iBW, iBH = R(8.6), math.max(2, R(0.34))
        draw.RoundedBox(math.floor(iBH / 2), math.floor((w - iBW) / 2), h - R(0.55) - iBH, iBW, iBH, COL.White)
        return true
    end
    vHomeBar.DoClick = function()
        LP.Blur()
        if S.app then LP.GoHome() end
    end
    LP.vHomeBar = vHomeBar

    -- Banniere de notification
    local vBanner = vScreen:Add("DButton")
    vBanner:SetText("")
    vBanner:SetCursor("hand")
    vBanner:SetSize(U.screenW - U.p7 * 2, U.bannerH)
    vBanner:SetPos(U.p7, -U.bannerH - U.p6)
    vBanner:SetZPos(75)
    vBanner.fShow = 0
    vBanner.Paint = PaintBanner
    function vBanner:Think()
        local bWant = RealTime() < (LP.fBannerUntil or 0)
        self.fShow = SUI.Approach(self.fShow, bWant and 1 or 0, 10)
        self:SetPos(U.p7, math.Round(Lerp(self.fShow, -U.bannerH - U.p6, U.bannerY)))
        if not bWant and self.fShow <= 0 then self:SetVisible(false) end
    end
    vBanner.DoClick = function()
        local t = LP.tBanner
        LP.fBannerUntil = 0
        if t and t.notif then LP.OpenNotif(t.notif) end
    end
    vBanner:SetVisible(RealTime() < (LP.fBannerUntil or 0))
    LP.vBanner = vBanner

    LP.InitData()
    LP.bHomeDirty = true
    LP.RefreshLock()
    LP.RefreshCall()
    LP.Render(true)
end

-- =====================================================================
-- Cycle de vie (appele par cl_phone.lua)

function LP.InitData()
    SP.init(SunsetPhone:GetInitData())
end

-- Le kit est-il pret ? (le telephone n'est construit qu'a l'ouverture)
function LP.Ensure()
    SUI = SunsetUI
    return SUI and true or nil
end

-- Panneau a faire glisser : il n'existe que telephone ouvert
function LP.GetPanel()
    return IsValid(LP.vPhone) and LP.vPhone or nil
end

function LP.SetHidden(bHidden)
    local v = LP.vPhone
    if IsValid(v) and v:IsVisible() == bHidden then v:SetVisible(not bHidden) end
end

-- Ouverture : le telephone passe dans le popup et devient cliquable
-- Ouverture : telephone neuf, construit directement dans le popup
function LP.Attach(vFrame)
    LP.Destroy()
    if not LP.Ensure() then return end
    LP.Build(vFrame)
    SunsetPhone.fY = ScrH() + 8 -- monte depuis le bas
    LP.vPhone:SetPos(SunsetPhone:GetScreenX(), SunsetPhone.fY)
end

-- Fermeture : le telephone disparait avec son popup
function LP.Detach()
    LP.Blur()
    timer.Remove("SunsetPhone:LuaKeyboardOff")
    LP.OnClose()
    LP.Destroy()
end

-- Ouvert sur l'ecran verrouille (comme la page) : un tap deverrouille
function LP.OnOpen()
    LP.InitData()
    S.locked = true
    LP.Render(true)
end

function LP.OnClose()
    LP.CloseAlert()
    S.locked = true
    S.app, S.sub = nil, nil
    LP.fBannerUntil = 0
    LP.Render()
end

function LP.Destroy()
    LP.Blur()
    LP.CloseAlert()
    if IsValid(LP.vPhone) then LP.vPhone:Remove() end
    if IsValid(LP.vHolder) then LP.vHolder:Remove() end
    LP.vPhone, LP.vHolder, LP.vScreen = nil, nil, nil
    LP.ctx, LP.sKey = nil, nil
    LP.bHomeDirty = true
end

-- Echap : ferme la fenetre ouverte, sinon rend le clavier, sinon range le telephone
function LP.Escape()
    if IsValid(LP.vAlert) then LP.CloseAlert() return end
    if LP.NeedsKeyboard() then
        LP.Blur()
        SunsetPhone:WantKeyboard(false)
        return
    end
    SunsetPhone:Close()
end

-- Un clic ailleurs dans le telephone fait perdre le focus au champ (comme un navigateur)
hook.Add("VGUIMousePressed", "SunsetPhone:LuaBlur", function(vPanel)
    if not IsValid(LP.vFocus) or not IsValid(vPanel) or not IsValid(LP.vPhone) then return end
    if vPanel.bSunsetPhone then return end
    if vPanel == LP.vPhone or vPanel:HasParent(LP.vPhone) then LP.Blur() end
end)

-- =====================================================================
-- Donnees du serveur : pendants Lua des fonctions SP.* du JS
-- (SunsetPhone:Push les appelle en mode Lua ; les autres sont ignorees)

function SP.init(d)
    if not istable(d) then return end
    if istable(d.apps) then S.apps = d.apps end
    S.wallpapers = istable(d.wallpapers) and d.wallpapers or {}
    S.services = istable(d.services) and d.services or {}
    S.carrier = tostring(d.carrier or "")
    S.version = tostring(d.version or "")
    if istable(d.me) then
        S.me.name = tostring(d.me.name or "")
        if tostring(d.me.number or "") ~= "" then S.me.number = tostring(d.me.number) end
    end
    LP.bHomeDirty = true
    LP.RefreshWall()
end

function SP.sync(d)
    if not istable(d) then return end
    if istable(d.me) then
        S.me.name = tostring(d.me.name or S.me.name)
        if tostring(d.me.number or "") ~= "" then S.me.number = tostring(d.me.number) end
    end
    if tostring(d.number or "") ~= "" then S.me.number = tostring(d.number) end
    S.contacts = istable(d.contacts) and d.contacts or {}
    S.directory = istable(d.directory) and d.directory or {}
    if istable(d.blocked) then S.blocked = d.blocked end
    if istable(d.convs) then
        S.convs = istable(d.convs.list) and d.convs.list or {}
        if istable(d.convs.names) then
            for k, v in pairs(d.convs.names) do S.names[tostring(k)] = tostring(v) end
        end
    else
        S.convs = {}
    end
    if istable(d.call) then SP.call(d.call) end
    UpdateDial()
    LP.Render()
end

-- Reglages venus du telephone web : deja adoptes par cl_phone.lua, on repeint
function SP.prefs()
    LP.RefreshWall()
    LP.Render()
end

function SP.contacts(d)
    if not istable(d) then return end
    S.contacts = istable(d.contacts) and d.contacts or {}
    -- erreur : la fenetre d'ajout reste ouverte et l'affiche
    if d.error then LP.AlertError(d.error) return end
    if LP.tAlert and LP.tAlert.closeOnContacts then LP.CloseAlert() end
    UpdateDial()
    LP.Render()
end

function SP.blocked(d)
    S.blocked = (istable(d) and istable(d.list)) and d.list or {}
    LP.Render()
end

function SP.apps(d)
    if not istable(d) or not istable(d.apps) then return end
    S.apps = d.apps
    LP.bHomeDirty = true
    -- l'app ouverte vient peut-etre de disparaitre avec le changement de metier
    if S.app and not AppById(S.app) then S.app, S.sub = nil, nil end
    LP.Render()
end

function SP.sms(d)
    if not istable(d) or not istable(d.msg) then return end
    local m = d.msg
    local sOther = tostring(d.other or ((m.from == S.me.number) and m.to or m.from) or "")
    if d.name then S.names[sOther] = tostring(d.name) end
    S.convs[sOther] = S.convs[sOther] or {}
    local tConv = S.convs[sOther]
    tConv[#tConv + 1] = m
    if #tConv > 80 then table.remove(tConv, 1) end
    local bMine = m.from == S.me.number
    local bViewing = S.app == "sms" and S.sub and S.sub.name == "conv" and S.sub.param == sOther
    if not bMine and not bViewing then
        S.unread[sOther] = (S.unread[sOther] or 0) + 1
        LP.PushNotif("sms", NameOf(sOther), SmsDisplayText(m.text), { app = "sms", sub = { name = "conv", param = sOther } })
    end
    LP.Render()
end

local tEndReasons = {
    hangup = "Appel terminé", declined = "Appel refusé", noanswer = "Pas de réponse", busy = "Occupé",
    unreachable = "Injoignable · pas en jeu", disconnected = "Injoignable · a quitté la partie", dead = "Appel terminé",
}

function SP.call(d)
    if not istable(d) then return end
    local tPrev = S.call
    if d.state == "ended" then
        if tPrev then
            local sType = "out"
            if tPrev.state == "incoming" then sType = (d.reason == "declined") and "in" or "missed"
            elseif tPrev.state == "active" and tPrev.dir == "in" then sType = "in" end
            table.insert(S.recents, 1, { number = tPrev.number, name = tPrev.name, type = sType, time = os.time() })
            if #S.recents > 30 then table.remove(S.recents) end
            if sType == "missed" then LP.PushNotif("phone", "Appel manqué", tPrev.name or FmtNum(tPrev.number), { app = "phone" }) end
        end
        S.callEnd = {
            number = d.number or (tPrev and tPrev.number), name = d.name or (tPrev and tPrev.name),
            text = tEndReasons[d.reason] or "Appel terminé", fUntil = RealTime() + 1.8,
        }
        S.call = nil
        LP.RefreshCall()
        LP.Render()
        return
    end

    local tCall = { state = d.state, number = d.number, name = d.name }
    tCall.dir = (d.state == "incoming") and "in" or ((tPrev and tPrev.dir) or "out")
    S.call = tCall
    S.callEnd = nil
    if d.state == "active" then
        S.callSince = RealTime() - (tonumber(d.duration) or 0)
    else
        S.callOpt.mute, S.callOpt.speaker = false, false
    end
    if S.locked then
        S.locked = false
        S.app, S.sub = nil, nil
    end
    LP.RefreshCall()
    LP.Render()
end

function SP.notify(d)
    if not istable(d) then return end
    local tExtra = istable(d.extra) and d.extra or {}
    LP.PushNotif(tostring(d.app or "settings"), d.title or "", d.text or "", tExtra.app and { app = tExtra.app, sub = tExtra.sub } or nil)
end

function SP.wanted(d)
    S.wt.list = (istable(d) and istable(d.list)) and d.list or {}
    S.wt.loaded, S.wt.loading, S.wt.at = true, false, RealTime()
    if S.app == "services" and (S.tab.services or "call") == "wanted" then LP.Render() end
end

function SP.store(d)
    if not istable(d) then return end
    if istable(d.list) then S.store = d.list end
    LP.RefreshWall()
    if S.app == "settings" then LP.Render() end
end

function SP.photoUrl(d)
    if not istable(d) or d.id == nil then return end
    local sId = tostring(d.id)
    local sUrl = tostring(d.url or "")
    S.photoUrls[sId] = sUrl
    if S.photoWant == sId then
        S.photoWant = nil
        local sRemote = isstring(d.remote) and d.remote or ""
        local sOpen = sRemote:find("^https?://") and sRemote or (sUrl:find("^https?://") and sUrl or nil)
        if sOpen then
            LP.fBannerUntil = 0
            gui.OpenURL(sOpen)
        else
            LP.ShowBanner("photos", "Photo", "Photo indisponible.")
        end
    end
    if sUrl == "" then LP.Render() end
end

function SP.photo(d)
    if istable(d) and istable(d.photo) then LP.ShowBanner("photos", "Photo enregistrée", "Ajoutée à vos photos") end
end

function SP.uploading(d)
    if istable(d) and d.on then LP.ShowBanner("camera", "Photo", "Envoi de la photo...") end
end

-- Retour du mode photo : l'app visee n'existe qu'en 64 bits, on reste sur l'accueil
function SP.openApp(d)
    if not istable(d) then return end
    if S.locked then
        S.locked = false
        SunsetPhone:PlaySound("unlock")
        S.app, S.sub = nil, nil
    end
    local sApp = tostring(d.app or "")
    if SCREENS[sApp] then LP.OpenApp(sApp, d.sub) else LP.Render() end
end

-- =====================================================================
-- Boite a outils partagee avec les autres fichiers du telephone Lua
-- (cl_phone_lua_social.lua, cl_phone_lua_apps.lua, cl_phone_lua_games.lua) :
-- ils enregistrent leurs ecrans dans SCREENS et leurs donnees dans LuaSP.

SunsetPhone.LuaKit = {
    LP = LP, S = S, SP = SP, ACT = ACT, SCREENS = SCREENS, Bridge = Bridge,
    COL = COL, U = U, FNT = FNT, R = R, FontH = FontH,
    -- briques
    NoPaint = NoPaint, AddSpace = AddSpace, AddText = AddText, AddSection = AddSection,
    AddList = AddList, AddListText = AddListText, AddRow = AddRow, AddButton = AddButton,
    AddActions = AddActions, AddEmpty = AddEmpty, AddHero = AddHero,
    Header = Header, Tabs = Tabs, Scroll = Scroll, MakeScroll = MakeScroll,
    MakeEntry = MakeEntry, FocusLater = FocusLater, Placeholder = Placeholder,
    -- dessin
    Circle = Circle, ShadowText = ShadowText, DrawIconRot = DrawIconRot, WrapText = WrapText,
    -- textes et numeros
    Trim = Trim, NumLen = NumLen, CleanNum = CleanNum, FmtNum = FmtNum, ShowNum = ShowNum,
    NumError = NumError, NameOf = NameOf, Initials = Initials, FirstChar = FirstChar,
    FmtWhen = FmtWhen, FmtClock = FmtClock, FmtDur = FmtDur, DayLabel = DayLabel,
    PhotoToken = PhotoToken,
    -- materiaux, reglages
    AppMat = AppMat, AppIcon = AppIcon, AppIconById = AppIconById, AllWalls = AllWalls,
    SaveSettings = SaveSettings, DropNotifs = DropNotifs, AppById = AppById,
}

-- Diagnostic : taper sunset_phone_debug, fermer la console, ouvrir le
-- telephone et cliquer dessus pendant 20 s : chaque clic recu est affiche.
local function DebugChain(v)
    local i = 0
    while IsValid(v) and i < 12 do
        print(("  %s  souris:%s visible:%s popup:%s"):format(tostring(v), tostring(v:IsMouseInputEnabled()), tostring(v:IsVisible()), tostring(v:IsPopup())))
        v = v:GetParent()
        i = i + 1
    end
end

concommand.Add("sunset_phone_debug", function()
    print("[SunsetPhone] diagnostic 20 s : ouvert:", SunsetPhone:IsOpen(), "lua:", SunsetPhone:UseLuaPhone())
    hook.Add("VGUIMousePressed", "SunsetPhone:Debug", function(vPanel, iCode)
        print("[SunsetPhone] clic recu par :")
        DebugChain(vPanel)
    end)
    timer.Create("SunsetPhone:Debug", 20, 1, function()
        hook.Remove("VGUIMousePressed", "SunsetPhone:Debug")
        print("[SunsetPhone] fin du diagnostic")
    end)
end)

