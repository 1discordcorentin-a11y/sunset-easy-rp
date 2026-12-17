-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/client/cl_interfaces.lua
--[[---------------------------------------------------------------------------
    Menu staff (F7) : les pages (refonte du 12/12/2026, maquette « version A »)

    Administration : chiffres (connectés, staff en ligne, reports en attente),
    interrupteur du mode staff, Personnel, Reports, Joueurs, Véhicules, Staff
    en service. Les pages s'empilent (vFrame:OpenPage) : Effacer revient à la
    page d'avant, sur la ligne d'où on venait.

    Panneau à droite du menu : le report choisi (page Reports et page d'un
    report) ou la fiche du joueur (page d'un joueur), sans rien ouvrir.
    F7 ferme le menu ; rouvert dans les 5 minutes, il revient sur la même page
    et la même ligne. Un encadré en haut à droite de l'écran annonce chaque
    nouveau report au staff en service, même menu fermé.

    Points d'entrée gardés (appelés par cl_network.lua) :
      SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)
      SAdmin:ShowReportMenu(bIsAdmin, vFrame)     après la clôture d'un report
      SAdmin:ShowTicketMenu(bIsAdmin, vFrame, i)  après la prise d'un report
      SAdmin:OnTicketsUpdated(tOld)               nouvelle liste de reports
      SAdmin:OpenTicketMenu()                     fenêtre « Ouvrir un ticket »
---------------------------------------------------------------------------]]

SAdmin = SAdmin or {}
SAdmin.GlobalVars = SAdmin.GlobalVars or {}

-- Couleurs du composant (lues au dessin : il peut être chargé après ce fichier)
local function Col() return Sunset.GTAColors end

local tFonts = {}
local function Font(sWeight, iSize)
    local k = sWeight .. iSize
    if not tFonts[k] then tFonts[k] = Sunset:CreateFont(sWeight, iSize) or "DermaDefault" end
    return tFonts[k]
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "SAdmin:Polices", function() tFonts = {} end)

local function Upper(s)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(s) end
    return string.upper(s)
end

local cRedFull   = Color(229, 57, 76)
local cRedL      = Color(255, 93, 108, 46)
local cRedDark   = Color(159, 18, 57)
local cGreenL    = Color(46, 230, 168, 40)
local cGreenDark = Color(6, 95, 70)
local cOkBg      = Color(209, 250, 229)
local cGoldL     = Color(255, 177, 85, 46)
local cIdSel     = Color(194, 65, 12)
local cJailBg    = Color(253, 227, 214)
local cJailFg    = Color(154, 52, 18)
local cBanBg     = Color(252, 217, 221)
local cToastLine = Color(255, 93, 108, 115)
local cSoft      = Color(201, 205, 230)
local cKeyDark   = Color(10, 13, 28, 110)
local cCardBg    = Color(255, 255, 255, 12)

-- ---------------------------------------------------------------------------
-- Petits outils
-- ---------------------------------------------------------------------------
local function Initials(s)
    local t = {}
    for sWord in string.gmatch(s or "", "%S+") do
        local bOk, iCode = pcall(utf8.codepoint, sWord, 1)
        t[#t + 1] = (bOk and iCode) and utf8.char(iCode) or string.sub(sWord, 1, 1)
        if #t == 2 then break end
    end
    return Upper(table.concat(t))
end

local function Meters(fUnits)
    local m = fUnits * 0.01905
    if m < 1000 then return ("%i m"):format(math.Round(m)) end
    return ("%.1f km"):format(m / 1000)
end

-- 45 -> « < 1 min », 260 -> « 4 min », 4320 -> « 1 h 12 »
local function Ago(iSec)
    iSec = math.max(0, math.floor(tonumber(iSec) or 0))
    if iSec < 60 then return "< 1 min" end
    local m = math.floor(iSec / 60)
    if m < 60 then return m .. " min" end
    return ("%i h %02i"):format(math.floor(m / 60), m % 60)
end

-- Début du dernier caractère (UTF-8). utf8.offset de GMod plante quand le
-- texte finit par un accent (« initial position is a continuation byte »).
local function LastCharStart(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return i
end

-- Coupe un texte trop long avec « ... »
local function Fit(s, sFont, iMax)
    s = tostring(s or "")
    surface.SetFont(sFont)
    if surface.GetTextSize(s) <= iMax then return s end
    while s ~= "" and surface.GetTextSize(s .. "...") > iMax do
        s = string.sub(s, 1, LastCharStart(s) - 1)
    end
    return s .. "..."
end

-- Coupe un texte en lignes (au plus iMaxLines), résultat gardé en cache
local tWrap, iWrap = {}, 0
local function Wrap(sText, sFont, iWidth, iMaxLines)
    local k = sFont .. "|" .. iWidth .. "|" .. (iMaxLines or 0) .. "|" .. sText
    local t = tWrap[k]
    if t then return t end
    if iWrap > 100 then tWrap, iWrap = {}, 0 end
    surface.SetFont(sFont)
    t = {}
    local sLine = ""
    for sWord in string.gmatch(sText, "%S+") do
        local sTry = (sLine == "") and sWord or (sLine .. " " .. sWord)
        if surface.GetTextSize(sTry) > iWidth and sLine ~= "" then
            t[#t + 1] = sLine
            sLine = sWord
        else
            sLine = sTry
        end
    end
    if sLine ~= "" then t[#t + 1] = sLine end
    if iMaxLines and #t > iMaxLines then
        local sLast = t[iMaxLines] .. " " .. t[iMaxLines + 1]
        for i = #t, iMaxLines, -1 do t[i] = nil end
        t[iMaxLines] = Fit(sLast .. "...", sFont, iWidth)
    end
    for i, s in ipairs(t) do t[i] = Fit(s, sFont, iWidth) end
    tWrap[k] = t
    iWrap = iWrap + 1
    return t
end

local function Line(y, w)
    surface.SetDrawColor(Col().Line)
    surface.DrawRect(0, y, w, 1)
end

-- Pastille alignée à gauche (celle du composant s'aligne à droite)
local function PillLeft(sText, x, cy, cBg, cFg)
    local sFont = Font("Bold", 13)
    surface.SetFont(sFont)
    local pw = surface.GetTextSize(sText) + Sunset:RX(16)
    Sunset.GTAPill(sText, x + pw, cy, cBg, cFg, sFont)
    return pw
end

-- Touche dessinée dans un panneau (« Entrée »)
local function KeyBox(sKey, xRight, cy, cLine, cTxt)
    local sFont = Font("Bold", 13)
    surface.SetFont(sFont)
    local w, h = surface.GetTextSize(sKey) + Sunset:RX(10), Sunset:RY(22)
    surface.SetDrawColor(cLine)
    surface.DrawOutlinedRect(xRight - w, math.floor(cy - h / 2), w, h, 1)
    draw.SimpleText(sKey, sFont, xRight - w / 2, cy, cTxt, 1, 1)
    return w
end

local function IsStaff(p) return SAdmin.Config.AdminRanks[p:GetUserGroup()] and true or false end

local function PlayTime(p)
    return isfunction(p.sam_get_play_time) and p:sam_get_play_time() or 0
end

local function IsNew(p)
    if not SAdmin.Config.EnableNewPlayerTag then return false end
    if p:IsBot() then return true end
    return isfunction(p.sam_get_play_time) and PlayTime(p) < (SAdmin.Config.NewPlayerTime or 0)
end

local function SessionTime(p)
    if isfunction(p.sam_get_session_time) then return Ago(p:sam_get_session_time()) end
    return ""
end

local function TotalTime(p)
    if not isfunction(p.sam_get_play_time) then return "—" end
    local iSec = PlayTime(p)
    if iSec < 3600 then return Ago(iSec) end
    return math.floor(iSec / 3600) .. " h"
end

local function JobOf(p)
    local sJob = p.getDarkRPVar and p:getDarkRPVar("job") or nil
    if not sJob or sJob == "" then sJob = team.GetName(p:Team()) or "?" end
    return sJob, team.GetColor(p:Team()) or Col().Muted
end

local function MoneyOf(p)
    local m = p.getDarkRPVar and p:getDarkRPVar("money") or nil
    if not m then return "—" end
    return Sunset:FormatMoney(m)
end

local function GradeName(p)
    local sGroup = p:GetUserGroup() or "user"
    local t = SF5Menu and SF5Menu.Config and SF5Menu.Config.GradeNames
    if t and t[sGroup] then return t[sGroup] end
    return (sGroup:gsub("^%l", string.upper))
end

-- Le joueur est-il en salle admin ? (ancienne zone, ou une des salles du tribunal)
local function InAdminRoom(p)
    if p:IsInAdminZone() then return true end
    if SAdmin.SalleDePos and SAdmin.ListeSallesEnt then
        return SAdmin:SalleDePos(p:GetPos()) ~= nil
    end
    return false
end

local function Distance(p)
    return Meters(p:GetPos():Distance(LocalPlayer():GetPos()))
end

-- ---------------------------------------------------------------------------
-- Envois au serveur
-- ---------------------------------------------------------------------------
local function SendAdmin(iAction, pTarget)
    net.Start("SAdmin:ActionsAdmin")
        net.WriteUInt(iAction, 8)
        if pTarget ~= nil then net.WriteEntity(pTarget) end
    net.SendToServer()
end

local function SendReport(iAction, iIndex)
    net.Start("SAdmin:ActionsReport")
        net.WriteUInt(iAction, 8)
        net.WriteUInt(iIndex, 16)
    net.SendToServer()
end

local function Sam(...)
    RunConsoleCommand("sam", ...)
end

-- ---------------------------------------------------------------------------
-- Reports : on les suit par leur numéro unique (iTicketId), pas par leur
-- place dans la liste, qui change dès qu'un report est clôturé
-- ---------------------------------------------------------------------------
local function FindTicket(iUid)
    for i, t in ipairs(SAdmin:GetTicketsList()) do
        if t.iTicketId == iUid then return t, i end
    end
end

local function TicketVictim(t)
    local p = t and t.sVictimId and player.GetBySteamID64(t.sVictimId)
    return IsValid(p) and p or nil
end

-- Nombre de reports en attente et heure du plus ancien
local function Pending()
    local n, iOldest = 0, nil
    for _, t in ipairs(SAdmin:GetTicketsList()) do
        if not t.bTaken then
            n = n + 1
            if not iOldest or (t.iTime or 0) < iOldest then iOldest = t.iTime end
        end
    end
    return n, iOldest
end

local function TakerName(t)
    return IsValid(t.pAdmin) and t.pAdmin:Nick() or "un autre staff"
end

-- ---------------------------------------------------------------------------
-- Casier (sunseteasy_log) : demandé une fois, gardé une minute
-- ---------------------------------------------------------------------------
local tCasier = {}

local function CasierAvailable()
    return SunsetLog and SunsetLog.RequestPlayerCasier and true or false
end

local function GetCasier(sid64)
    if not sid64 or not CasierAvailable() then return nil end
    local c = tCasier[sid64]
    if not c then
        c = {}
        tCasier[sid64] = c
    end
    local fNow = CurTime()
    local bOld = not c.tData or fNow - (c.fGot or 0) > 60
    -- Le serveur ignore une demande trop rapprochée : on redemande au bout de 2 s
    if bOld and fNow - (c.fAsked or -99) > 2 then
        c.fAsked = fNow
        SunsetLog.RequestPlayerCasier(sid64, function(data)
            data = data or {}
            c.tData = { jails = data.jails or {}, bans = data.bans or {} }
            c.fGot = CurTime()
        end)
    end
    return c.tData
end

-- « 08/12/2026 à 14:03 » -> nombre qui se trie
local function DateKey(s)
    local d, m, y, hh, mm = string.match(tostring(s or ""), "(%d+)/(%d+)/(%d+)%D+(%d+):(%d+)")
    if not d then return 0 end
    return ((((tonumber(y) * 100 + tonumber(m)) * 100 + tonumber(d)) * 100 + tonumber(hh)) * 100 + tonumber(mm))
end

local function ShortDate(s)
    return string.match(tostring(s or ""), "^(%d+/%d+)") or tostring(s or "—")
end

local function Plural(n, sOne, sMany)
    return n .. " " .. (n > 1 and sMany or sOne)
end

-- ---------------------------------------------------------------------------
-- « Fait » en vert sur la ligne qui vient de servir
-- ---------------------------------------------------------------------------
local tDone = {}

local function Done(vRow, vFrame, sText)
    local k = IsValid(vRow) and vRow.tRow and vRow.tRow.key
    if k then tDone[k] = CurTime() + 3 end
    if IsValid(vFrame) then vFrame:Flash(sText or "Fait.", true) end
end

local function DonePill(vRow)
    local k = vRow.tRow and vRow.tRow.key
    if k and (tDone[k] or 0) > CurTime() then return "Fait" end
end
local function DonePillBg(vRow) return (vRow.iAlpha or 0) > 127 and cOkBg or cGreenL end
local function DonePillFg(vRow) return (vRow.iAlpha or 0) > 127 and cGreenDark or Col().Green end

-- Bouton d'action : pastille « Fait » après usage
local function Act(t)
    if not t.sPill then
        t.sPill, t.cPill, t.cPillTxt = DonePill, DonePillBg, DonePillFg
    end
    return t
end

-- Ligne qui ouvre une sous-page
local function PageRow(vFrame, t, sId, fcBuild)
    t.bChevron = true
    t.fcAction = function(_, v) v:OpenPage(sId, fcBuild) end
    return vFrame:AddRow(t)
end

-- Page d'un joueur : si le joueur part, on revient à la page d'avant
local function BackIfGone(p)
    return function(v)
        if IsValid(p) then return end
        v:Back()
        if IsValid(v) then v:Flash("Le joueur s'est déconnecté.", false) end
    end
end

-- ---------------------------------------------------------------------------
-- Petite case pour taper (recherche, raison d'un kick ou d'un ban)
-- ---------------------------------------------------------------------------
local function OpenTextBox(vFrame, sTitle, sPlaceholder, sDefault, fcChange, fcDone)

    if IsValid(SAdmin.vTextBox) then SAdmin.vTextBox:Remove() end
    local C = Col()

    local v = vgui.Create("EditablePanel")
    v:SetSize(Sunset:RX(340), Sunset:RY(100))
    v:SetPos(vFrame:GetX() + vFrame:GetWide() + Sunset:RX(14), vFrame:GetY() + Sunset:RY(40))
    v:MakePopup()
    v.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Block)
        surface.SetDrawColor(C.Acc2)
        surface.DrawRect(0, 0, w, math.max(2, Sunset:RY(2)))
        draw.SimpleText(Upper(sTitle), Font("Bold", 13), Sunset:RX(14), Sunset:RY(17), C.Muted, 0, 1)
        draw.SimpleText("Entrée pour valider", Font("Medium", 14), w - Sunset:RX(14), h - Sunset:RY(14), C.Muted, 2, 1)
    end
    -- Fermée avec le menu, ou par Échap (le menu du jeu s'ouvre)
    v.Think = function(pnl)
        if not IsValid(vFrame) or vFrame.bClosing or gui.IsGameUIVisible() then pnl:Remove() end
    end
    SAdmin.vTextBox = v

    local e = vgui.Create("DTextEntry", v)
    e:SetPos(Sunset:RX(14), Sunset:RY(30))
    e:SetSize(Sunset:RX(312), Sunset:RY(40))
    e:SetFont(Font("Medium", 18))
    e:SetText(sDefault or "")
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(pnl, w, h)
        draw.RoundedBox(4, 0, 0, w, h, C.Row)
        pnl:DrawTextEntryText(C.Txt, C.Acc2, C.Txt)
        if pnl:GetText() == "" then
            draw.SimpleText(sPlaceholder or "", pnl:GetFont(), Sunset:RX(4), h / 2, C.Muted, 0, 1)
        end
    end
    e.OnValueChange = function(pnl, s)
        if fcChange then fcChange(string.Trim(s or "")) end
    end
    e.OnEnter = function(pnl)
        local s = string.Trim(pnl:GetText() or "")
        v:Remove()
        if fcDone then fcDone(s) end
    end
    e:RequestFocus()
    e:SetCaretPos(utf8.len(sDefault or "") or #(sDefault or ""))

    return v

end

-- ---------------------------------------------------------------------------
-- Dessins partagés : un joueur (rond + nom), la fiche, un report
-- ---------------------------------------------------------------------------
local function PaintWho(p, x, y, w, sSub)
    local C = Col()
    local r = Sunset:RY(20)
    local cy = y + Sunset:RY(14) + r
    -- Photo Steam dans un liseré (initiales si le joueur n'est plus là)
    draw.RoundedBox(r, x, cy - r, r * 2, r * 2, C.Blue)
    local iIn = Sunset:RY(2)
    if not (p and Sunset.GTAAvatar and Sunset.GTAAvatar(p, x + iIn, cy - r + iIn, r * 2 - iIn * 2)) then
        draw.SimpleText(p and Initials(p:Nick()) or "?", Font("Bold", 15), x + r, cy, C.TxtSel, 1, 1)
    end
    local tx = x + r * 2 + Sunset:RX(12)
    local iMax = w - tx - Sunset:RX(16)
    draw.SimpleText(Fit(p and p:Nick() or "Joueur déconnecté", Font("Bold", 16), iMax), Font("Bold", 16), tx, cy - Sunset:RY(9), C.Txt, 0, 1)
    draw.SimpleText(Fit(sSub or "", Font("Medium", 14), iMax), Font("Medium", 14), tx, cy + Sunset:RY(10), C.Muted, 0, 1)
    return r * 2 + Sunset:RY(28)
end

local function PaintTicketSide(iUid, w, bList)

    local C = Col()
    local pad = Sunset:RX(16)
    local t = FindTicket(iUid)
    if not t then
        draw.SimpleText("Ce report n'existe plus.", Font("Medium", 15), pad, Sunset:RY(24), C.Muted, 0, 1)
        return Sunset:RY(48)
    end

    -- Bandeau
    local iTop = Sunset:RY(40)
    draw.RoundedBox(0, 0, 0, w, iTop, C.Bar)
    draw.SimpleText("REPORT #" .. iUid, Font("Bold", 15), pad, iTop / 2, C.Txt, 0, 1)
    local sAge = Ago(os.time() - (t.iTime or os.time()))
    if t.bTaken then
        draw.SimpleText("Pris · " .. sAge, Font("Medium", 14), w - pad, iTop / 2, C.Green, 2, 1)
    else
        draw.SimpleText("En attente · " .. sAge, Font("Medium", 14), w - pad, iTop / 2, C.Red, 2, 1)
    end
    local y = iTop

    -- Auteur
    local p = TicketVictim(t)
    local sSub = "Déconnecté"
    if p then
        sSub = ("ID %i · %s · à %s"):format(p:UserID(), (JobOf(p)), Distance(p))
    end
    y = y + PaintWho(p, pad, y, w, sSub)
    Line(y, w)

    -- Message
    y = y + Sunset:RY(12)
    draw.SimpleText("MESSAGE", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)
    y = y + Sunset:RY(20)
    for _, s in ipairs(Wrap(tostring(t.sReason or ""), Font("Medium", 15), w - pad * 2, 8)) do
        draw.SimpleText(s, Font("Medium", 15), pad, y, C.Txt, 0, 0)
        y = y + Sunset:RY(19)
    end
    if t.bTaken then
        y = y + Sunset:RY(6)
        draw.SimpleText(Fit("Pris en charge par " .. TakerName(t), Font("Medium", 14), w - pad * 2), Font("Medium", 14), pad, y, C.Green, 0, 0)
        y = y + Sunset:RY(18)
    end
    y = y + Sunset:RY(12)

    if not bList then return y + Sunset:RY(4) end

    -- Ce que font les touches sur cette ligne
    Line(y, w)
    y = y + Sunset:RY(12)
    draw.SimpleText("ACTIONS RAPIDES", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)
    y = y + Sunset:RY(20)
    for _, s in ipairs(Wrap("Flèche droite : TP, revive, soin, salle admin, copier ses infos, gérer le joueur.", Font("Medium", 14), w - pad * 2, 3)) do
        draw.SimpleText(s, Font("Medium", 14), pad, y, cSoft, 0, 0)
        y = y + Sunset:RY(18)
    end
    y = y + Sunset:RY(10)

    local bh = Sunset:RY(40)
    local cy = y + bh / 2
    if not t.bTaken then
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Acc2)
        draw.SimpleText("Prendre en charge", Font("Bold", 15), pad + Sunset:RX(14), cy, C.TxtSel, 0, 1)
        KeyBox("Entrée", w - pad - Sunset:RX(10), cy, cKeyDark, C.TxtSel)
    elseif t.pAdmin == LocalPlayer() then
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Green)
        draw.SimpleText("Ouvrir mon report", Font("Bold", 15), pad + Sunset:RX(14), cy, C.TxtSel, 0, 1)
        KeyBox("Entrée", w - pad - Sunset:RX(10), cy, cKeyDark, C.TxtSel)
    else
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Off)
        draw.SimpleText(Fit("Pris par " .. TakerName(t), Font("Bold", 15), w - pad * 4), Font("Bold", 15), pad + Sunset:RX(14), cy, C.Muted, 0, 1)
    end

    return y + bh + pad

end

local function PaintPlayerCard(p, w)

    local C = Col()
    if not IsValid(p) then return Sunset:RY(10) end
    local pad = Sunset:RX(16)

    -- Tête : rond, nom, SteamID
    local iTop = Sunset:RY(68)
    draw.RoundedBox(0, 0, 0, w, iTop, C.Bar)
    PaintWho(p, pad, 0, w, p:SteamID())
    local y = iTop

    -- 4 cases : métier, argent, session, temps total
    local tCells = {
        { "Métier", (JobOf(p)), C.Txt },
        { "Argent", MoneyOf(p), C.Green },
        { "Session", SessionTime(p), C.Txt },
        { "Temps total", TotalTime(p), C.Txt },
    }
    local cw, ch = math.floor(w / 2), Sunset:RY(48)
    for i, c in ipairs(tCells) do
        local cx = ((i - 1) % 2) * cw
        local cy = y + math.floor((i - 1) / 2) * ch
        draw.SimpleText(Upper(c[1]), Font("Bold", 13), cx + pad, cy + Sunset:RY(15), C.Muted, 0, 1)
        draw.SimpleText(Fit(c[2], Font("Medium", 15), cw - pad - Sunset:RX(8)), Font("Medium", 15), cx + pad, cy + Sunset:RY(33), c[3], 0, 1)
    end
    surface.SetDrawColor(C.Line)
    surface.DrawRect(cw, y, 1, ch * 2)
    surface.DrawRect(0, y + ch, w, 1)
    y = y + ch * 2
    Line(y, w)

    -- Dernières sanctions
    y = y + Sunset:RY(12)
    draw.SimpleText("DERNIÈRES SANCTIONS", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)

    if not CasierAvailable() then
        draw.SimpleText("Casier indisponible", Font("Medium", 14), pad, y + Sunset:RY(30), C.Muted, 0, 1)
        return y + Sunset:RY(30) + pad
    end

    local tData = GetCasier(p:SteamID64())
    if not tData then
        draw.SimpleText("Chargement du casier...", Font("Medium", 14), pad, y + Sunset:RY(30), C.Muted, 0, 1)
        return y + Sunset:RY(30) + pad
    end

    local nJ, nB = #tData.jails, #tData.bans
    draw.SimpleText(Plural(nJ, "jail", "jails") .. " · " .. Plural(nB, "ban", "bans"), Font("Medium", 14), w - pad, y + Sunset:RY(6), C.Muted, 2, 1)
    y = y + Sunset:RY(20)

    -- Les 3 plus récentes, jails et bans mélangés
    local tAll = {}
    for i = 1, math.min(nJ, 3) do tAll[#tAll + 1] = { e = tData.jails[i], bJail = true } end
    for i = 1, math.min(nB, 3) do tAll[#tAll + 1] = { e = tData.bans[i], bJail = false } end
    table.sort(tAll, function(a, b) return DateKey(a.e.date) > DateKey(b.e.date) end)

    if #tAll == 0 then
        draw.SimpleText("Aucune sanction", Font("Medium", 14), pad, y + Sunset:RY(10), C.Green, 0, 1)
        return y + Sunset:RY(20) + pad
    end

    for i = 1, math.min(#tAll, 3) do
        local s = tAll[i]
        local bh = Sunset:RY(44)
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, cCardBg)
        local x = pad + Sunset:RX(10)
        local cy = y + Sunset:RY(14)
        local pw = PillLeft(s.bJail and "JAIL" or "BAN", x, cy, s.bJail and cGoldL or cRedL, s.bJail and C.Acc1 or C.Red)
        draw.SimpleText(Fit(s.e.reason ~= "" and s.e.reason or "Sans raison", Font("Medium", 14), w - pad * 2 - pw - Sunset:RX(30)), Font("Medium", 14), x + pw + Sunset:RX(8), cy, C.Txt, 0, 1)
        local sInfo = ("%s · %s · %s"):format(ShortDate(s.e.date), tostring(s.e.admin or "?"), tostring((s.bJail and s.e.dur or s.e.len) or ""))
        draw.SimpleText(Fit(sInfo, Font("Medium", 14), w - pad * 2 - Sunset:RX(20)), Font("Medium", 14), x, y + Sunset:RY(32), C.Muted, 0, 1)
        y = y + bh + Sunset:RY(6)
    end

    return y + pad - Sunset:RY(6)

end

-- ---------------------------------------------------------------------------
-- Pages
-- ---------------------------------------------------------------------------
local BuildMain, BuildPersonnel, BuildReports, BuildTicket, BuildPlayers
local BuildPlayer, BuildVehicles, BuildStaffList, BuildCasier, BuildCasierList
local BuildKick, BuildBan

local function OpenPlayer(vFrame, p)
    if not IsValid(p) then return vFrame:Flash("Ce joueur s'est déconnecté.", false) end
    vFrame:OpenPage("joueur" .. p:UserID(), function(v) BuildPlayer(v, p) end)
end

local function OpenTicket(vFrame, iUid)
    vFrame:OpenPage("report" .. iUid, function(v) BuildTicket(v, iUid) end)
end

-- Entrée sur un report de la liste : le prendre, ou ouvrir le sien
local function TakeOrOpen(vFrame, iUid)
    local t, i = FindTicket(iUid)
    if not t then
        vFrame:Flash("Ce report n'existe plus.", false)
        return vFrame:RefreshPage()
    end
    if t.bTaken then
        if t.pAdmin == LocalPlayer() then return OpenTicket(vFrame, iUid) end
        return vFrame:Flash(("Ce report est déjà pris par %s."):format(TakerName(t)), false)
    end
    -- Le serveur répond en ouvrant le report (sans téléportation : « Salle admin » ou « S'y téléporter » ensuite)
    SendReport(1, i)
    vFrame:Flash("Prise en charge du report #" .. iUid .. "...", true)
end

-- Téléportations sur un joueur (page d'un joueur et page d'un report)
local function AddTeleportRows(vFrame, p)

    local C = Col()
    local sid = p:SteamID()

    if SAdmin.fMyTP and CurTime() - SAdmin.fMyTP < 900 then
        vFrame:AddRow(Act({
            key = "retour", sLabel = "Revenir à ma position", sIcon = "arrowl", cIcon = C.Acc1,
            sDesc = "Te ramène là où tu étais avant ta dernière téléportation.",
            fcAction = function(vRow, v)
                Sam("return")
                SAdmin.fMyTP = nil
                v:RefreshPage()
                v:Flash("Tu es revenu à ta position.", true)
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "goto", sLabel = "S'y téléporter",
        sDesc = "Tu apparais à côté du joueur. « Revenir à ma position » te ramène ensuite là où tu étais.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("goto", sid)
            SAdmin.fMyTP = CurTime()
            v:RefreshPage()
            Done(v:GetSelectedRow(), v, ("Tu es sur %s. « Revenir à ma position » te ramène là où tu étais."):format(p:Nick()))
        end,
    }))

    vFrame:AddRow(Act({
        key = "bring", sLabel = "Téléporter sur moi",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("bring", sid)
            p.fSAdminBrought = CurTime()
            v:RefreshPage()
            Done(v:GetSelectedRow(), v, ("%s est sur toi. « Le renvoyer à sa position » le ramène où il était."):format(p:Nick()))
        end,
    }))

    if p.fSAdminBrought and CurTime() - p.fSAdminBrought < 900 then
        vFrame:AddRow(Act({
            key = "renvoyer", sLabel = "Le renvoyer à sa position", sIcon = "arrowl", cIcon = C.Acc1,
            sDesc = "Ramène le joueur là où il était avant que tu le téléportes.",
            fcAction = function(vRow, v)
                if not IsValid(p) then return end
                Sam("return", sid)
                p.fSAdminBrought = nil
                v:RefreshPage()
                v:Flash(("%s est revenu à sa position."):format(p:Nick()), true)
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "salle", sLabel = "Salle admin",
        sHint = function() return (IsValid(p) and InAdminRoom(p)) and "Il y est : le sortir" or "Aller-retour" end,
        sDesc = "Envoie le joueur en salle admin et t'y emmène, derrière le pupitre. Une 2e fois, il revient là où il était, et toi aussi s'il n'y a plus personne dans la salle.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            local bIci = InAdminRoom(LocalPlayer())
            SendAdmin(9, p)
            Done(vRow, v, "Demande envoyée.")
            -- Emmené dans la salle : « Revenir à ma position » te ramène là où tu étais avant
            timer.Simple(0.8, function()
                if bIci or not InAdminRoom(LocalPlayer()) then return end
                SAdmin.fMyTP = CurTime()
                if IsValid(v) then v:RefreshPage() end
            end)
        end,
    }))

    vFrame:AddRow(Act({
        key = "vehicule", sLabel = "Se TP sur son véhicule",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(8, p)
            SAdmin.fMyTP = CurTime()
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow(Act({
        key = "centre", sLabel = "TP au centre-ville",
        sDesc = "Envoie le joueur au centre-ville (et le fait réapparaître s'il est mort).",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(7, p)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

end

-- Soins et infos (page d'un joueur et page d'un report)
local function AddCareRows(vFrame, p)

    vFrame:AddRow(Act({
        key = "revive", sLabel = "Revive",
        sDesc = "Fait réapparaître le joueur là où il est.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(6, p)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow(Act({
        key = "soin", sLabel = "Soigner",
        sDesc = "Remet le joueur à 100 points de vie.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("sethp", p:SteamID(), 100)
            Done(vRow, v, ("%s est soigné."):format(p:Nick()))
        end,
    }))

    vFrame:AddRow(Act({
        key = "copier", sLabel = "Copier ses informations",
        sDesc = "Pseudo Steam, nom RP, SteamID et SteamID64, à coller dans un ticket ou sur Discord.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            local sNick, sid, sid64 = p:Nick(), p:SteamID(), p:SteamID64()
            steamworks.RequestPlayerInfo(sid64, function(sSteamName)
                SetClipboardText(("Pseudo: %s - NomRP: %s - SteamID: %s - SteamID64: %s"):format(sSteamName or "?", sNick, sid, sid64))
            end)
            Done(vRow, v, ("Informations de %s copiées."):format(sNick))
        end,
    }))

end

-- ---------------------------------------------------------------------------
-- Administration (page d'accueil)
-- ---------------------------------------------------------------------------
BuildMain = function(vFrame)

    local C = Col()
    local bAdmin = vFrame.bIsAdmin
    -- Superadmin : tout le menu, même hors staffmod (14/12/2026)
    local bLibre = not bAdmin and LocalPlayer():IsAdminMenuFree()
    vFrame:SetPath({ "Administration" })

    -- Les chiffres, une seule fois en haut
    vFrame:AddBlock(Sunset:RY(58), function(pnl, w, h)
        local C2 = Col()
        local n = Pending()
        local tCols = {
            { "Connectés", player.GetCount(), C2.Txt },
            { "Staff en ligne", SAdmin:GetAdminsPlayers(), C2.Green },
            { "En attente", n, n > 0 and C2.Red or C2.Txt },
        }
        local cw = w / 3
        for i, c in ipairs(tCols) do
            local x = (i - 1) * cw
            if i > 1 then
                surface.SetDrawColor(C2.Line)
                surface.DrawRect(x, Sunset:RY(10), 1, h - Sunset:RY(20))
            end
            draw.SimpleText(Upper(c[1]), Font("Bold", 13), x + Sunset:RX(14), Sunset:RY(18), C2.Muted, 0, 1)
            draw.SimpleText(tostring(c[2]), Font("Bold", 18), x + Sunset:RX(14), Sunset:RY(39), c[3], 0, 1)
        end
    end)

    vFrame:AddRow({
        key = "mode", sType = "toggle", sLabel = "Mode staff", sIcon = "shield",
        cIcon = bAdmin and C.Green or nil, cOn = C.Green,
        sPill = bAdmin and "ACTIF" or nil, cPill = cGreenL, cPillTxt = function(vRow) return (vRow.iAlpha or 0) > 127 and cGreenDark or Col().Green end,
        sHint = bLibre and "Hors service" or nil,
        sDesc = bAdmin and "Couper le mode staff : tu redeviens un joueur comme les autres."
            or (bLibre and "Superadmin : tout le menu marche sans le mode staff. Active-le pour être en service (tenue staff, invincible, invisible en noclip, Suncoins staff).")
            or "Active le mode staff pour voir les reports et gérer les joueurs.",
        fcGet = function() return vFrame.bIsAdmin end,
        fcSet = function()
            if (SAdmin.fNextToggle or 0) > CurTime() then return end
            SAdmin.fNextToggle = CurTime() + 1
            SendAdmin(1)
        end,
    })

    if not bAdmin and not bLibre then return end

    vFrame:AddSeparator("Gestion")

    PageRow(vFrame, {
        key = "perso", sLabel = "Personnel", sIcon = "zap", sHint = "Noclip, noms, soin",
        sDesc = "Noclip, noms au-dessus des joueurs, te soigner, changer de couleur, revenir à ta position.",
    }, "perso", BuildPersonnel)

    PageRow(vFrame, {
        key = "reports", sLabel = "Reports", sIcon = "alert",
        sPill = function()
            local n = Pending()
            if n > 0 then return n .. " en attente" end
        end,
        cPill = cRedFull, cPillTxt = Col().White,
        sHint = function()
            if Pending() > 0 then return end
            local n = #SAdmin:GetTicketsList()
            return n > 0 and (n .. " en cours") or "Aucun"
        end,
        sDesc = function()
            local n, iOldest = Pending()
            if n == 0 then return "Aucun report n'attend de staff." end
            return ("%s %s un staff. Le plus ancien attend depuis %s."):format(Plural(n, "report", "reports"), n > 1 and "attendent" or "attend", Ago(os.time() - (iOldest or os.time())))
        end,
    }, "reports", BuildReports)

    PageRow(vFrame, {
        key = "joueurs", sLabel = "Joueurs", sIcon = "users",
        sHint = function() return tostring(player.GetCount()) end,
        sDesc = "Chercher un joueur par nom ou ID, le téléporter, le soigner, voir son casier.",
    }, "joueurs", BuildPlayers)

    PageRow(vFrame, {
        key = "vehicules", sLabel = "Véhicules", sIcon = "car", sHint = "Supprimer, réparer",
        sDesc = "Supprimer ou réparer le véhicule dans lequel tu es assis.",
    }, "vehicules", BuildVehicles)

    PageRow(vFrame, {
        key = "staff", sLabel = "Staff en service", sIcon = "crown",
        sHint = function() return tostring(SAdmin:GetAdminModPlayers()) end,
        sDesc = "Les membres du staff en service et hors service.",
    }, "staff", BuildStaffList)

end

-- ---------------------------------------------------------------------------
-- Personnel
-- ---------------------------------------------------------------------------
BuildPersonnel = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Personnel" })

    -- Superadmin hors staffmod (14/12/2026) : noms à part, coupés par défaut
    -- (sinon il les verrait tout le temps en jouant), pas de couleur staff
    local function HorsService() return not LocalPlayer():IsInAdminMod() end
    local GV = SAdmin.GlobalVars

    vFrame:AddRow({
        key = "noclip", sType = "toggle", sLabel = "Noclip",
        sDesc = function()
            if HorsService() then return "Voler et traverser les murs. Hors staffmod, les joueurs te voient voler." end
            return "Voler et traverser les murs."
        end,
        fcGet = function() return LocalPlayer():GetMoveType() == MOVETYPE_NOCLIP end,
        fcSet = function() SendAdmin(2) end,
    })

    vFrame:AddRow({
        key = "noms", sType = "toggle", sLabel = "Noms au-dessus des joueurs",
        sDesc = function()
            if HorsService() then return "Nom, ID et vie des joueurs proches, même à travers les murs. Hors staffmod, ce réglage est à part et coupé à chaque connexion." end
            return "Nom, ID et vie des joueurs proches, même à travers les murs."
        end,
        fcGet = function()
            if HorsService() then return GV.bShowNamesHS and true or false end
            return GV.bShowNames and true or false
        end,
        fcSet = function(b)
            if HorsService() then GV.bShowNamesHS = b else GV.bShowNames = b end
        end,
    })

    vFrame:AddRow(Act({
        key = "mesoigner", sLabel = "Me soigner",
        sDesc = "Te remet à 100 points de vie.",
        fcAction = function(vRow, v)
            Sam("sethp", LocalPlayer():SteamID(), 100)
            Done(vRow, v, "Tu es soigné.")
        end,
    }))

    if not HorsService() then
        vFrame:AddRow(Act({
            key = "couleur", sLabel = "Changer de couleur",
            sDesc = "Passe à la couleur suivante pour ton personnage en mode staff.",
            fcAction = function(vRow, v)
                SendAdmin(5)
                Done(vRow, v, "Couleur suivante.")
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "retourperso", sLabel = "Revenir à ma dernière position", sIcon = "arrowl", cIcon = C.Acc1,
        sDesc = "Après une téléportation (sur un joueur, sur un véhicule), te ramène là où tu étais.",
        fcAction = function(vRow, v)
            Sam("return")
            SAdmin.fMyTP = nil
            Done(vRow, v, "Tu es revenu à ta position.")
        end,
    }))

end

-- ---------------------------------------------------------------------------
-- Reports
-- ---------------------------------------------------------------------------
local function PaintTicketRow(iUid, vRow, w, h, bSel)

    local C = Col()
    local t = FindTicket(iUid)
    if not t then return end
    local cy = h / 2
    local x = Sunset:RX(14)

    -- Où il en est : « EN ATTENTE » en rouge, ou le staff qui l'a pris en vert
    local bWait = not t.bTaken
    local pw, ph = Sunset:RX(96), Sunset:RY(22)
    draw.RoundedBox(Sunset:RY(4), x, math.floor(cy - ph / 2), pw, ph, bWait and cRedFull or (bSel and cOkBg or cGreenL))
    local sStatus = bWait and "EN ATTENTE" or Upper(TakerName(t))
    draw.SimpleText(Fit(sStatus, Font("Bold", 13), pw - Sunset:RX(10)), Font("Bold", 13), x + pw / 2, cy, bWait and C.White or (bSel and cGreenDark or C.Green), 1, 1)
    x = x + pw + Sunset:RX(12)

    draw.SimpleText("#" .. iUid, Font("Bold", 15), x, cy, bSel and cIdSel or C.Acc1, 0, 1)
    surface.SetFont(Font("Bold", 15))
    x = x + math.max(surface.GetTextSize("#" .. iUid), Sunset:RX(36)) + Sunset:RX(10)

    -- Depuis combien de temps, à droite
    local xRight = w - Sunset:RX(14)
    local sAge = Ago(os.time() - (t.iTime or os.time()))
    surface.SetFont(Font("Medium", 14))
    local aw = surface.GetTextSize(sAge)
    draw.SimpleText(sAge, Font("Medium", 14), xRight, cy, bSel and C.MutedSel or C.Muted, 2, 1)
    xRight = xRight - aw - Sunset:RX(12)

    local p = TicketVictim(t)
    draw.SimpleText(Fit(p and p:Nick() or "Joueur déconnecté", Font("Medium", 18), xRight - x), Font("Medium", 18), x, cy - Sunset:RY(1), bSel and C.TxtSel or (p and C.Txt or C.Muted), 0, 1)

end

BuildReports = function(vFrame)

    vFrame:SetPath({ "Admin", "Reports" })

    vFrame:AddRow({
        key = "cacher", sType = "toggle", sLabel = "Cacher les reports pris en charge",
        fcGet = function() return SAdmin.GlobalVars.bHideTakenTickets and true or false end,
        fcSet = function(b, _, v)
            SAdmin.GlobalVars.bHideTakenTickets = b
            v:RefreshPage()
        end,
    })

    -- Le plus ancien en haut (ordre d'arrivée)
    local tList = {}
    for _, t in ipairs(SAdmin:GetTicketsList()) do
        if not (SAdmin.GlobalVars.bHideTakenTickets and t.bTaken) then tList[#tList + 1] = t end
    end

    vFrame:AddSeparator(#tList == 0 and "Aucun report" or Plural(#tList, "report", "reports"))

    for _, t in ipairs(tList) do
        local iUid = t.iTicketId
        vFrame:AddRow({
            key = "t" .. iUid, iTall = Sunset:RY(44),
            fcPaint = function(vRow, w, h, bSel) PaintTicketRow(iUid, vRow, w, h, bSel) end,
            fcSide = function(w, h) return PaintTicketSide(iUid, w, true) end,
            sEnterLabel = function()
                local t2 = FindTicket(iUid)
                if not t2 then return "Valider" end
                if not t2.bTaken then return "Prendre" end
                return t2.pAdmin == LocalPlayer() and "Ouvrir" or "Valider"
            end,
            sRightLabel = "Actions",
            sDesc = function()
                local t2 = FindTicket(iUid)
                if t2 and t2.bTaken and t2.pAdmin ~= LocalPlayer() then
                    return ("Pris par %s : tu peux voir ses actions avec la flèche droite."):format(TakerName(t2))
                end
                return "Le plus ancien est en haut. Entrée pour le prendre, flèche droite pour ses actions."
            end,
            fcAction = function(vRow, v) TakeOrOpen(v, iUid) end,
            fcRight = function(vRow, v) OpenTicket(v, iUid) end,
        })
    end

end

BuildTicket = function(vFrame, iUid)

    local C = Col()
    local t = FindTicket(iUid)
    local p = TicketVictim(t)
    vFrame:SetPath({ "Reports", "#" .. iUid .. (p and (" " .. p:Nick()) or "") })
    vFrame.fcSide = function(w, h) return PaintTicketSide(iUid, w, false) end

    -- Report clôturé (par toi ou un autre) : retour à la liste
    vFrame.fcPageThink = function(v)
        if FindTicket(iUid) then return end
        v:Back()
        if IsValid(v) then v:Flash("Le report #" .. iUid .. " est clôturé.", true) end
    end

    if not t then return end

    if not t.bTaken then
        vFrame:AddRow({
            key = "prendre", sLabel = "Prendre en charge ce report", cColor = C.Acc1,
            sDesc = "Le report passe à ton nom. Ensuite, « Salle admin » vous emmène tous les deux en salle admin.",
            fcAction = function(vRow, v)
                local _, i = FindTicket(iUid)
                if i then SendReport(1, i) end
            end,
        })
    elseif t.pAdmin == LocalPlayer() then
        vFrame:AddRow({
            key = "cloturer", sLabel = "Clôturer ce report", cColor = C.Green, bConfirm = true,
            sConfirm = "Appuie encore sur Entrée pour clôturer le report.",
            sDesc = "À faire une fois le problème réglé : le joueur est prévenu.",
            fcAction = function(vRow, v)
                local _, i = FindTicket(iUid)
                if i then SendReport(2, i) end
            end,
        })
    else
        vFrame:AddRow({ key = "pris", sType = "info", sLabel = "Pris en charge par", fcValue = TakerName(t), cValue = C.Green })
    end

    if not p then
        vFrame:AddRow({ key = "parti", sType = "info", sLabel = "L'auteur s'est déconnecté", cColor = C.Muted })
        return
    end

    vFrame:AddSeparator("Actions rapides")
    AddTeleportRows(vFrame, p)
    AddCareRows(vFrame, p)

    vFrame:AddSeparator("Plus")
    vFrame:AddRow({
        key = "gerer", sLabel = "Gérer le joueur", bChevron = true,
        sDesc = "Spectate, kick, ban et casier de " .. p:Nick() .. ".",
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })

end

-- ---------------------------------------------------------------------------
-- Joueurs
-- ---------------------------------------------------------------------------
local function MatchPlayer(p, q)
    if q == "" then return true end
    local ql = string.lower(q)
    if string.find(string.lower(p:Nick()), ql, 1, true) then return true end
    if string.sub(tostring(p:UserID()), 1, #q) == q then return true end
    if string.find(string.lower(p:SteamID()), ql, 1, true) then return true end
    return p:SteamID64() == q
end

local function PaintPlayerRow(p, w, h, bSel)

    local C = Col()
    local cy = h / 2
    if not IsValid(p) then
        draw.SimpleText("Joueur déconnecté", Font("Medium", 18), Sunset:RX(14), cy, C.Muted, 0, 1)
        return
    end

    local x = Sunset:RX(14)
    draw.SimpleText("#" .. p:UserID(), Font("Bold", 15), x, cy, bSel and cIdSel or C.Acc1, 0, 1)
    x = x + Sunset:RX(48)

    -- À droite : temps de session, pastilles
    local xRight = w - Sunset:RX(14)
    local sTime = SessionTime(p)
    if sTime ~= "" then
        surface.SetFont(Font("Medium", 14))
        local tw = surface.GetTextSize(sTime)
        draw.SimpleText(sTime, Font("Medium", 14), xRight, cy, bSel and C.MutedSel or C.Muted, 2, 1)
        xRight = xRight - tw - Sunset:RX(10)
    end
    if IsNew(p) then
        xRight = xRight - Sunset.GTAPill("NOUVEAU", xRight, cy, cGoldL, bSel and cIdSel or C.Acc1) - Sunset:RX(6)
    end
    if IsStaff(p) then
        xRight = xRight - Sunset.GTAPill(p:IsInAdminMod() and "STAFF" or "STAFF HS", xRight, cy, cRedL, bSel and cRedDark or C.Red) - Sunset:RX(6)
    end

    -- Nom, puis métier (avec sa couleur) et distance
    local iMax = xRight - x - Sunset:RX(4)
    draw.SimpleText(Fit(p:Nick(), Font("Medium", 18), iMax), Font("Medium", 18), x, cy - Sunset:RY(9), bSel and C.TxtSel or C.Txt, 0, 1)
    local sJob, cJob = JobOf(p)
    local r = Sunset:RY(4)
    local sy = cy + Sunset:RY(11)
    draw.RoundedBox(r, x, sy - r, r * 2, r * 2, cJob)
    local sSub = sJob
    if bSel and p ~= LocalPlayer() then sSub = sSub .. " · à " .. Distance(p) end
    draw.SimpleText(Fit(sSub, Font("Medium", 14), iMax - r * 2 - Sunset:RX(6)), Font("Medium", 14), x + r * 2 + Sunset:RX(6), sy, bSel and C.MutedSel or C.Muted, 0, 1)

end

local function AddPlayerRow(vFrame, p)
    return vFrame:AddRow({
        key = "p" .. p:UserID(), iTall = Sunset:RY(46),
        fcPaint = function(vRow, w, h, bSel) PaintPlayerRow(p, w, h, bSel) end,
        fcDisabled = function() return not IsValid(p) end,
        sDesc = function()
            if not IsValid(p) then return "Ce joueur s'est déconnecté." end
            return ("Entrée pour gérer %s."):format(p:Nick())
        end,
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })
end

BuildPlayers = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Joueurs" })
    local sQuery = SAdmin.sSearch or ""

    vFrame:AddRow({
        key = "chercher",
        sLabel = function()
            local q = SAdmin.sSearch or ""
            return q == "" and "Rechercher un joueur" or ("Recherche : " .. q)
        end,
        sIcon = "msg", cIcon = C.Acc1, sHint = "Nom ou ID", sEnterLabel = "Taper",
        sDesc = "Entrée ouvre une case pour taper un nom, un ID ou un SteamID. La liste se met à jour pendant que tu tapes.",
        fcAction = function(vRow, v)
            OpenTextBox(v, "Rechercher un joueur", "Nom, ID ou SteamID", SAdmin.sSearch,
                function(s)
                    SAdmin.sSearch = s
                    if IsValid(v) then v:RefreshPage() end
                end,
                function(s)
                    SAdmin.sSearch = s
                    if not IsValid(v) then return end
                    v:RefreshPage()
                    -- Entrée : on se place sur le premier joueur trouvé
                    if v.sFirstPlayerKey then v:SelectByKey(v.sFirstPlayerKey) end
                end)
        end,
    })

    if sQuery ~= "" then
        vFrame:AddRow({
            key = "effacer", sLabel = "Effacer la recherche",
            fcAction = function(vRow, v)
                SAdmin.sSearch = ""
                v:RefreshPage()
            end,
        })
    end

    vFrame:AddRow({
        key = "pres", sType = "toggle", sLabel = "Près de moi seulement",
        sDesc = "Seulement les joueurs à moins de " .. Meters(math.sqrt(SAdmin.Config.DistanceConfig["AdminMenu"]["playerzone"])) .. " de toi.",
        fcGet = function() return SAdmin.GlobalVars.bGetPlayersZone and true or false end,
        fcSet = function(b, _, v)
            SAdmin.GlobalVars.bGetPlayersZone = b
            v:RefreshPage()
        end,
    })

    vFrame:AddRow({
        key = "tri", sType = "choice", sLabel = "Trier par",
        tChoices = { { "ID", 1 }, { "Distance", 2 }, { "Nouveaux d'abord", 3 } },
        fcGet = function() return SAdmin.GlobalVars.iSortPlayers or 1 end,
        fcSet = function(i, _, v)
            SAdmin.GlobalVars.iSortPlayers = i
            v:RefreshPage()
        end,
    })

    -- Filtre et tri
    local vMe = LocalPlayer():GetPos()
    local fNear = SAdmin.Config.DistanceConfig["AdminMenu"]["playerzone"]
    local tList = {}
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and MatchPlayer(p, sQuery)
            and not (SAdmin.GlobalVars.bGetPlayersZone and p:GetPos():DistToSqr(vMe) > fNear) then
            tList[#tList + 1] = p
        end
    end

    local iSort = SAdmin.GlobalVars.iSortPlayers or 1
    if iSort == 2 then
        local tDist = {}
        for _, p in ipairs(tList) do tDist[p] = p:GetPos():DistToSqr(vMe) end
        table.sort(tList, function(a, b) return tDist[a] < tDist[b] end)
    elseif iSort == 3 then
        local tTime = {}
        for _, p in ipairs(tList) do tTime[p] = PlayTime(p) end
        table.sort(tList, function(a, b) return tTime[a] < tTime[b] end)
    else
        table.sort(tList, function(a, b) return a:UserID() < b:UserID() end)
    end

    local bFilter = sQuery ~= "" or SAdmin.GlobalVars.bGetPlayersZone
    vFrame:AddSeparator(bFilter and Plural(#tList, "joueur trouvé", "joueurs trouvés") or Plural(#tList, "joueur", "joueurs"))

    vFrame.sFirstPlayerKey = tList[1] and ("p" .. tList[1]:UserID()) or nil
    for _, p in ipairs(tList) do AddPlayerRow(vFrame, p) end

    if #tList == 0 then
        vFrame:AddRow({ key = "aucun", sType = "info", sLabel = "Aucun joueur ne correspond.", cColor = C.Muted })
    end

    -- Arrivées et départs : la liste se recharge seule
    local iCount = player.GetCount()
    vFrame.fcPageThink = function(v)
        if player.GetCount() ~= iCount then
            iCount = player.GetCount()
            v:RefreshPage()
        end
    end

end

-- ---------------------------------------------------------------------------
-- Un joueur
-- ---------------------------------------------------------------------------
BuildPlayer = function(vFrame, p)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end

    vFrame:SetPath({ "Joueurs", p:Nick() .. " #" .. p:UserID() })
    vFrame.fcSide = function(w, h) return PaintPlayerCard(p, w) end

    vFrame:AddSeparator("Téléportation")
    AddTeleportRows(vFrame, p)

    vFrame:AddSeparator("Modération")

    vFrame:AddRow({
        key = "spectate", sLabel = "Spectate",
        sDesc = "Regarder le joueur sans être vu.",
        fcAction = function(vRow, v)
            if IsValid(p) then RunConsoleCommand("fspectate", p:SteamID()) end
        end,
    })

    PageRow(vFrame, {
        key = "kick", sLabel = "Kick",
        sDesc = "Expulser le joueur du serveur, avec une raison.",
    }, "kick", (function()
        local tForm = { sReason = "" }
        return function(v) BuildKick(v, p, tForm) end
    end)())

    PageRow(vFrame, {
        key = "ban", sLabel = "Bannir", cColor = C.Red,
        sDesc = "Bannir le joueur : tu choisis la durée et la raison.",
    }, "ban", (function()
        local tForm = { sReason = "", sLen = "1d" }
        return function(v) BuildBan(v, p, tForm) end
    end)())

    local sid64, sNick = p:SteamID64(), p:Nick()
    PageRow(vFrame, {
        key = "casier", sLabel = "Casier admin",
        fcPills = function()
            local tData = GetCasier(sid64)
            if not tData then return end
            return {
                { Plural(#tData.jails, "jail", "jails"), cJailBg, cJailFg },
                { Plural(#tData.bans, "ban", "bans"), cBanBg, cRedDark },
            }
        end,
        sHint = function()
            if not CasierAvailable() then return "Indisponible" end
            if not GetCasier(sid64) then return "Chargement..." end
        end,
        sDesc = "Tous ses jails et bans, avec la raison, le staff et la durée.",
    }, "casier", function(v) BuildCasier(v, sid64, sNick) end)

    vFrame:AddSeparator("Personnage")
    AddCareRows(vFrame, p)

    if LocalPlayer():IsSuperAdmin() then
        vFrame:AddRow({
            key = "inventaire", sLabel = "Voir les inventaires",
            sDesc = "Ouvre le menu admin d'ItemStore.",
            fcAction = function() RunConsoleCommand("itemstore_admin") end,
        })
    end

end

-- Raison à taper (kick et ban)
local function ReasonRow(vFrame, tForm, sDesc)
    vFrame:AddRow({
        key = "raison",
        sLabel = function() return tForm.sReason == "" and "Raison : à écrire" or ("Raison : " .. tForm.sReason) end,
        cColor = function() return tForm.sReason == "" and Col().Acc1 or nil end,
        sEnterLabel = "Taper", sDesc = sDesc,
        fcAction = function(vRow, v)
            OpenTextBox(v, "Raison", "Ce qui s'est passé", tForm.sReason, nil, function(s)
                tForm.sReason = s
                if IsValid(v) then
                    v:RefreshPage()
                    v:MoveSelection(1)
                end
            end)
        end,
    })
end

BuildKick = function(vFrame, p, tForm)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end
    vFrame:SetPath({ p:Nick(), "Kick" })

    ReasonRow(vFrame, tForm, "Entrée ouvre une case pour écrire la raison. Le joueur la voit en étant expulsé.")

    vFrame:AddRow({
        key = "go", sLabel = "Expulser " .. p:Nick(), cColor = C.Red, bConfirm = true,
        sConfirm = "Appuie encore sur Entrée pour expulser " .. p:Nick() .. ".",
        fcDisabled = function() return tForm.sReason == "" end,
        sDesc = function() return tForm.sReason == "" and "Écris d'abord une raison." or "Expulse le joueur du serveur. Il peut revenir tout de suite." end,
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            RunConsoleCommand("sam", "kick", p:SteamID64(), tForm.sReason)
            v:Back()
            v:Flash("Kick envoyé.", true)
        end,
    })

end

BuildBan = function(vFrame, p, tForm)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end
    vFrame:SetPath({ p:Nick(), "Bannir" })

    local tLengths = {
        { "1 heure", "1h" }, { "6 heures", "6h" }, { "1 jour", "1d" }, { "3 jours", "3d" },
        { "1 semaine", "1w" }, { "1 mois", "1mo" }, { "Définitif", "0" },
    }
    local function LengthName()
        for _, c in ipairs(tLengths) do if c[2] == tForm.sLen then return c[1] end end
        return tForm.sLen
    end

    vFrame:AddRow({
        key = "duree", sType = "choice", sLabel = "Durée", tChoices = tLengths,
        sDesc = "Choisis la durée avec les flèches gauche et droite.",
        fcGet = function() return tForm.sLen end,
        fcSet = function(s) tForm.sLen = s end,
    })

    ReasonRow(vFrame, tForm, "Entrée ouvre une case pour écrire la raison. Elle est gardée dans son casier.")

    vFrame:AddRow({
        key = "go", sLabel = "Bannir " .. p:Nick(), cColor = C.Red, bConfirm = true,
        sConfirm = function() return ("Appuie encore sur Entrée pour bannir %s (%s)."):format(IsValid(p) and p:Nick() or "le joueur", string.lower(LengthName())) end,
        fcDisabled = function() return tForm.sReason == "" end,
        sDesc = function()
            if tForm.sReason == "" then return "Écris d'abord une raison." end
            return ("Bannit le joueur pour : %s."):format(string.lower(LengthName()))
        end,
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            RunConsoleCommand("sam", "ban", p:SteamID64(), tForm.sLen, tForm.sReason)
            v:Back()
            v:Flash("Ban envoyé.", true)
        end,
    })

end

-- ---------------------------------------------------------------------------
-- Casier admin
-- ---------------------------------------------------------------------------
BuildCasier = function(vFrame, sid64, sNick)

    local C = Col()
    vFrame:SetPath({ sNick, "Casier" })

    if not CasierAvailable() then
        vFrame:AddRow({ key = "indispo", sType = "info", sLabel = "Casier indisponible (sunseteasy_log absent)", cColor = C.Muted })
        return
    end

    local tData = GetCasier(sid64)
    if not tData then
        vFrame:AddRow({ key = "charge", sType = "info", sLabel = "Chargement du casier...", cColor = C.Muted })
        vFrame.fcPageThink = function(v)
            if GetCasier(sid64) then v:RefreshPage() end
        end
        return
    end

    PageRow(vFrame, {
        key = "jails", sLabel = "Jails", sPill = Plural(#tData.jails, "jail", "jails"), cPill = cJailBg, cPillTxt = cJailFg,
        sDesc = "La liste de ses jails, du plus récent au plus ancien.",
    }, "jails", function(v) BuildCasierList(v, sid64, sNick, true) end)

    PageRow(vFrame, {
        key = "bans", sLabel = "Bans", sPill = Plural(#tData.bans, "ban", "bans"), cPill = cBanBg, cPillTxt = cRedDark,
        sDesc = "La liste de ses bans, du plus récent au plus ancien.",
    }, "bans", function(v) BuildCasierList(v, sid64, sNick, false) end)

end

BuildCasierList = function(vFrame, sid64, sNick, bJail)

    local C = Col()
    local tData = GetCasier(sid64) or { jails = {}, bans = {} }
    local tList = (bJail and tData.jails or tData.bans) or {}
    vFrame:SetPath({ sNick, bJail and "Jails" or "Bans" })

    if #tList == 0 then
        vFrame:AddSeparator(bJail and "Aucun jail" or "Aucun ban")
        vFrame:AddRow({ key = "vide", sType = "info", sLabel = "Rien dans le casier", cColor = C.Green })
        return
    end

    vFrame:AddSeparator(bJail and Plural(#tList, "jail", "jails") or Plural(#tList, "ban", "bans"))

    for i, e in ipairs(tList) do
        local sReason = (e.reason and e.reason ~= "") and e.reason or "Sans raison"
        vFrame:AddRow({
            key = i, sType = "info", sLabel = sReason,
            sSub = ("%s · %s"):format(tostring(e.date or "—"), tostring(e.admin or "?")),
            fcValue = tostring((bJail and e.dur or e.len) or ""), cValue = C.Red,
            sDesc = "Raison : " .. sReason,
        })
    end

end

-- ---------------------------------------------------------------------------
-- Véhicules
-- ---------------------------------------------------------------------------
BuildVehicles = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Véhicules" })
    local function NoVehicle() return not LocalPlayer():InVehicle() end

    vFrame:AddRow(Act({
        key = "reparer", sLabel = "Réparer le véhicule",
        fcDisabled = NoVehicle,
        sDesc = function() return NoVehicle() and "Monte dans un véhicule pour le réparer." or "Remet à neuf le véhicule dans lequel tu es assis." end,
        fcAction = function(vRow, v)
            SendAdmin(4)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow({
        key = "supprimer", sLabel = "Supprimer le véhicule", cColor = C.Red, bConfirm = true,
        sConfirm = "Appuie encore sur Entrée pour supprimer ce véhicule.",
        fcDisabled = NoVehicle,
        sDesc = function() return NoVehicle() and "Monte dans un véhicule pour le supprimer." or "Supprime le véhicule dans lequel tu es assis." end,
        fcAction = function(vRow, v)
            SendAdmin(3)
            v:Flash("Demande envoyée.", true)
        end,
    })

end

-- ---------------------------------------------------------------------------
-- Staff en service
-- ---------------------------------------------------------------------------
local function AddStaffRow(vFrame, p)
    vFrame:AddRow({
        key = "s" .. p:UserID(), bChevron = true,
        sLabel = function() return IsValid(p) and p:Nick() or "Déconnecté" end,
        sSub = function() return IsValid(p) and GradeName(p) or "" end,
        sPill = function() return IsValid(p) and p:IsAdminModAFK() and "AFK" or nil end,
        cPill = cGoldL, cPillTxt = Col().Acc1,
        sHint = function() return (IsValid(p) and p ~= LocalPlayer()) and Distance(p) or nil end,
        fcDisabled = function() return not IsValid(p) end,
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })
end

BuildStaffList = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Staff en service" })

    local tOn, tOff = {}, {}
    for _, p in ipairs(SAdmin:GetAdminsPlayersList()) do
        if p:IsInAdminMod() then tOn[#tOn + 1] = p else tOff[#tOff + 1] = p end
    end

    vFrame:AddSeparator(("En service (%i)"):format(#tOn))
    for _, p in ipairs(tOn) do AddStaffRow(vFrame, p) end
    if #tOn == 0 then
        vFrame:AddRow({ key = "personne", sType = "info", sLabel = "Personne en service", cColor = C.Muted })
    end

    if #tOff > 0 then
        vFrame:AddSeparator(("Hors service (%i)"):format(#tOff))
        for _, p in ipairs(tOff) do AddStaffRow(vFrame, p) end
    end

    -- Un staff entre ou sort de service : la liste se recharge
    local iOn, iAll, fNext = #tOn, #tOn + #tOff, 0
    vFrame.fcPageThink = function(v)
        if CurTime() < fNext then return end
        fNext = CurTime() + 1
        local nOn, nAll = SAdmin:GetAdminModPlayers(), SAdmin:GetAdminsPlayers()
        if nOn ~= iOn or nAll ~= iAll then v:RefreshPage() end
    end

end

-- ---------------------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------------------

-- Gardé à la fermeture pour rouvrir au même endroit (pages du staff en service,
-- ou d'un superadmin, qui a tout le menu même hors staffmod)
local function SaveState(vFrame)
    if not vFrame.bIsAdmin and not LocalPlayer():IsAdminMenuFree() then
        SAdmin.tMenuState = nil
        return
    end
    local t = vFrame:GetState()
    if t then t.fTime = CurTime() end
    SAdmin.tMenuState = t
end

function SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)

    -- F7 sur le menu staff déjà ouvert : il se ferme (comme F6 pour le menu joueur)
    local vOld = Sunset.vGTAMenu
    if not bNoAnim and IsValid(vOld) and vOld.bStaffMenu then
        return vOld:CustomRemove()
    end

    -- L'ancien menu est retiré à la création du nouveau (et garde sa page)
    local vFrame = vgui.Create("Sunset:GTAMenu")
    vFrame.bStaffMenu = true
    vFrame.bIsAdmin = bIsAdmin and true or false
    vFrame:SetSize(Sunset:RX(480), Sunset:RY(400))
    vFrame:SetPos(Sunset:RX(50), Sunset:RY(50))
    if not bNoAnim then vFrame:ActiveOpenAnim(true, 0.3) end
    vFrame:ActiveCloseAnim(true)
    vFrame:SetCloseKey("F7")
    vFrame:SetChip("Staff", Col().Red)
    vFrame.fcOnRemove = SaveState

    -- Rouvert dans les 5 minutes : même page, même ligne
    local t = SAdmin.tMenuState
    if (vFrame.bIsAdmin or LocalPlayer():IsAdminMenuFree()) and t and t.tPage and (bNoAnim or CurTime() - (t.fTime or 0) < 300) then
        vFrame:SetState(t)
    else
        vFrame:SetPage("main", BuildMain)
    end

    Sunset.vGTAMenu = vFrame
    return vFrame

end

-- Menu staff ouvert : on repart de l'accueil, ligne « Reports »
local function GoReports(vFrame)
    local tFlash = vFrame.tFlash
    vFrame.bIsAdmin = LocalPlayer():IsInAdminMod()   -- un superadmin peut le faire hors staffmod
    vFrame.tStack = {}
    vFrame:SetPage("main", BuildMain)
    vFrame:SelectByKey("reports")
    vFrame:OpenPage("reports", BuildReports)
    vFrame.tFlash = tFlash
end

-- Après la clôture d'un report
function SAdmin:ShowReportMenu(bIsAdmin, vFrame)
    if not IsValid(vFrame) or not vFrame.bStaffMenu then return end
    GoReports(vFrame)
end

-- Après la prise d'un report (iIndex = sa place dans la liste du serveur)
function SAdmin:ShowTicketMenu(bIsAdmin, vFrame, iIndex)
    if not IsValid(vFrame) or not vFrame.bStaffMenu then return end
    local t = SAdmin:GetTicketsList()[iIndex]
    if not t then return end
    GoReports(vFrame)
    vFrame:SelectByKey("t" .. t.iTicketId)
    OpenTicket(vFrame, t.iTicketId)
end

-- ---------------------------------------------------------------------------
-- Nouvelle liste de reports : alerte et mise à jour du menu
-- ---------------------------------------------------------------------------
local tToast

function SAdmin:OnTicketsUpdated(tOld)

    -- Alerte pour les reports qu'on ne connaissait pas (pas à la 1re liste reçue)
    if SAdmin.bTicketsSynced then
        local tKnown = {}
        for _, t in ipairs(tOld or {}) do tKnown[t.iTicketId] = true end
        for _, t in ipairs(self:GetTicketsList()) do
            if not tKnown[t.iTicketId] and not t.bTaken then
                tToast = { iUid = t.iTicketId, sVictimId = t.sVictimId, sReason = tostring(t.sReason or ""), fStart = CurTime() }
            end
        end
    end
    SAdmin.bTicketsSynced = true

    -- Accueil, liste des reports ou page d'un report : on recharge (même ligne)
    local v = Sunset.vGTAMenu
    if IsValid(v) and v.bStaffMenu and v.tCurPage then
        local sId = v.tCurPage.sId
        if sId == "main" or string.sub(sId, 1, 6) == "report" then v:RefreshPage() end
    end

end

-- Encadré en haut à droite de l'écran (staff en service), 8 secondes
hook.Add("HUDPaint", "SAdmin:AlerteReport", function()

    if not tToast then return end
    local fAge = CurTime() - tToast.fStart
    if fAge > 8 then
        tToast = nil
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsInAdminMod() then return end
    local C = Col()
    if not C then return end

    surface.SetAlphaMultiplier(math.Clamp(math.min(fAge * 4, (8 - fAge) * 2), 0, 1))

    local w = Sunset:RX(360)
    local x, y = ScrW() - w - Sunset:RX(16), Sunset:RY(120)
    local pad, ic = Sunset:RX(14), Sunset:RY(34)
    local tx = x + pad * 2 + ic

    local p = player.GetBySteamID64(tToast.sVictimId)
    local sWho = IsValid(p) and p:Nick() or "Un joueur"
    local tLines = Wrap(sWho .. " : « " .. tToast.sReason .. " »", Font("Medium", 14), w - (tx - x) - pad, 2)
    local h = Sunset:RY(44) + #tLines * Sunset:RY(17) + Sunset:RY(24)

    draw.RoundedBox(0, x, y, w, h, C.Block)
    surface.SetDrawColor(cToastLine)
    surface.DrawOutlinedRect(x, y, w, h, 1)

    draw.RoundedBox(Sunset:RY(6), x + pad, y + pad, ic, ic, cRedL)
    if SunsetUI and SunsetUI.IconMat and SunsetUI.IconMat("alert") then
        SunsetUI.DrawIconC("alert", x + pad + ic / 2, y + pad + ic / 2, Sunset:RY(18), C.Red)
    end

    draw.SimpleText("Nouveau report #" .. tToast.iUid, Font("Bold", 15), tx, y + Sunset:RY(24), C.Txt, 0, 1)
    local ly = y + Sunset:RY(44)
    for _, s in ipairs(tLines) do
        draw.SimpleText(s, Font("Medium", 14), tx, ly, cSoft, 0, 1)
        ly = ly + Sunset:RY(17)
    end
    draw.SimpleText("F7 puis Reports pour le prendre", Font("Medium", 14), tx, ly + Sunset:RY(4), C.Muted, 0, 1)

    surface.SetAlphaMultiplier(1)

end)

-- ---------------------------------------------------------------------------
-- Fenêtre « Ouvrir un ticket » (joueurs : /report sans texte)
-- ---------------------------------------------------------------------------
function SAdmin:OpenTicketMenu()

    -- Même style que les menus F6 / F7 (Sunset:GTAPrompt, dans cl_gtamenu.lua).
    -- Ouverte par F6 › « Ouvrir un ticket » et par /report tout seul dans le chat.
    if not Sunset.GTAPrompt then return end

    Sunset:GTAPrompt({
        sTitle       = "Ouvrir un ticket",
        sQuestion    = "Explique ton problème en une phrase",
        sHelp        = "Un joueur, un bug, une question : un staff te répond.",
        sPlaceholder = "Ex. : on m'a tué sans raison au garage",
        sInfo        = "Un seul ticket à la fois. Tu seras prévenu quand un staff le prendra en charge.",
        sEmpty       = "Écris d'abord ton problème, puis appuie sur Entrée.",
        iMaxLen      = 100,
        fcDone = function(sText)
            -- Envoyé comme « /report message » dans le chat (le serveur crée le ticket).
            -- RunConsoleCommand : un « ; » dans le message ne lance pas d'autre commande.
            sText = string.gsub(sText, '"', "'")
            -- Le chat coupe vers 126 octets (accents = 2 octets) : on garde de la marge
            while #sText > 116 do sText = string.sub(sText, 1, LastCharStart(sText) - 1) end
            RunConsoleCommand("say", "/report " .. sText)
        end,
    })

end

