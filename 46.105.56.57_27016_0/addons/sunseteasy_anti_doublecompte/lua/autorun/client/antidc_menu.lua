-- oink.industries
-- lua source: addons/sunseteasy_anti_doublecompte/lua/autorun/client/antidc_menu.lua
-- =====================================================================
--  Sunset EasyRP — Anti Double-Compte (antidc) — INTERFACE ADMIN
--  Client (téléchargé automatiquement depuis lua/autorun/client).
--
--  Le menu ne fait qu'AFFICHER des données envoyées par le serveur et
--  RENVOYER des actions ; toute la sécurité (superadmin, SQL, identifiants)
--  est côté serveur. Ouverture via la commande chat !antidc.
--
--  Deux onglets : "Profils" (recherche + détail + liens) et "Logs bans"
--  (journal des bans miroir double-compte, avec IP communes pour valider).
-- =====================================================================

local THEME = {
    Bg     = Color(26, 24, 16),
    Bg2    = Color(43, 39, 28),
    Bg3    = Color(33, 30, 21),
    Line   = Color(255, 255, 255, 18),
    Orange = Color(231, 121, 7),
    OrangeH= Color(233, 139, 25),
    Gold   = Color(246, 184, 46),
    Good   = Color(50, 203, 113),
    Red    = Color(230, 77, 62),
    Text   = Color(231, 240, 241),
    Muted  = Color(231, 240, 241, 130),
}
local ROUND = 8
local FONT_T, FONT_B, FONT_S = "DermaLarge", "DermaDefaultBold", "DermaDefault"

-- État courant (pour rafraîchir avec les mêmes paramètres).
local activeFrame
local curSearch, curFilter, curSid = "", "online", nil
local curPage = "profils"
local fillList, fillDetail, fillLogs, fillWhitelist -- définis dans OpenMenu

-- ---------------------------------------------------------------------
-- Réseau
-- ---------------------------------------------------------------------
local function readTable()
    local len = net.ReadUInt(32)
    local data = net.ReadData(len)
    local json = util.Decompress(data or "")
    return (json and util.JSONToTable(json)) or {}
end

local function requestList()
    net.Start("antidc_req_list")
    net.WriteString(curSearch or "")
    net.WriteString(curFilter or "all")
    net.SendToServer()
end

local function requestDetail(sid)
    curSid = sid
    net.Start("antidc_req_detail")
    net.WriteString(sid or "")
    net.SendToServer()
end

local function requestBanlogs()
    net.Start("antidc_req_banlogs")
    net.SendToServer()
end

local function requestWhitelist()
    net.Start("antidc_req_whitelist")
    net.SendToServer()
end

local function actFlag(sid, val)
    net.Start("antidc_action")
    net.WriteString("flag")
    net.WriteString(sid)
    net.WriteBool(val)
    net.SendToServer()
end

local function actNote(sid, note)
    net.Start("antidc_action")
    net.WriteString("note")
    net.WriteString(sid)
    net.WriteString(note)
    net.SendToServer()
end

local function actReview(a, b, kind, status)
    net.Start("antidc_action")
    net.WriteString("review")
    net.WriteString(a)
    net.WriteString(b)
    net.WriteString(kind)
    net.WriteString(status)
    net.SendToServer()
end

local function actUnban(logId, altSid)
    net.Start("antidc_action")
    net.WriteString("unban")
    net.WriteString(tostring(logId))
    net.WriteString(altSid)
    net.SendToServer()
end

local function actWLAdd(a, b, reason)
    net.Start("antidc_action")
    net.WriteString("wl_add")
    net.WriteString(a or "")
    net.WriteString(b or "")
    net.WriteString(reason or "")
    net.SendToServer()
end

local function actWLRemove(a, b)
    net.Start("antidc_action")
    net.WriteString("wl_remove")
    net.WriteString(a or "")
    net.WriteString(b or "")
    net.SendToServer()
end

-- Rafraîchit la page Profils après une action (le serveur n'accuse pas).
local function refreshSoon()
    timer.Simple(0.3, function()
        if not IsValid(activeFrame) then return end
        requestList()
        if curSid then requestDetail(curSid) end
    end)
end

-- ---------------------------------------------------------------------
-- Helpers UI
-- ---------------------------------------------------------------------
local function fmtTime(s)
    s = tonumber(s) or 0
    local h = math.floor(s / 3600)
    local m = math.floor((s % 3600) / 60)
    return string.format("%dh%02d", h, m)
end

local function fmtBanDate(u)
    u = tonumber(u) or 0
    if u == 0 then return "permanent" end
    return os.date("%Y-%m-%d %H:%M", u)
end

local function isFlagged(v) return tostring(v) == "1" end

-- Vide le contenu d'un DScrollPanel sans détruire son canvas ni sa barre.
local function clearScroll(s) s:GetCanvas():Clear() end

-- Bouton themé.
local function makeButton(parent, text, col, colH)
    local b = vgui.Create("DButton", parent)
    b:SetText(text)
    b:SetFont(FONT_B)
    b:SetTextColor(THEME.Text)
    b.Paint = function(self, w, h)
        local c = self:IsHovered() and (colH or THEME.OrangeH) or (col or THEME.Bg2)
        draw.RoundedBox(6, 0, 0, w, h, c)
    end
    return b
end

-- Ligne clé/valeur dans le détail.
local function addInfoRow(parent, key, value)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, 4)
    row:SetTall(22)
    row.Paint = nil
    local k = vgui.Create("DLabel", row)
    k:Dock(LEFT)
    k:SetWide(150)
    k:SetFont(FONT_S)
    k:SetTextColor(THEME.Muted)
    k:SetText(key)
    local v = vgui.Create("DLabel", row)
    v:Dock(FILL)
    v:SetFont(FONT_B)
    v:SetTextColor(THEME.Text)
    v:SetText(tostring(value == nil and "—" or value))
    return row
end

local function addHeader(parent, text)
    local h = vgui.Create("DLabel", parent)
    h:Dock(TOP)
    h:DockMargin(0, 10, 0, 4)
    h:SetTall(20)
    h:SetFont(FONT_B)
    h:SetTextColor(THEME.Gold)
    h:SetText(text)
    return h
end

local STATUS_COL = {
    open      = THEME.Muted,
    reviewed  = THEME.Gold,
    confirmed = THEME.Red,
    ignored   = THEME.Good,
}

-- ---------------------------------------------------------------------
-- Construction du menu
-- ---------------------------------------------------------------------
local function OpenMenu()
    if IsValid(activeFrame) then activeFrame:Remove() end

    local showPage -- forward (utilisé par les onglets et les cartes de logs)

    local W = math.min(1040, ScrW() * 0.85)
    local H = math.min(680, ScrH() * 0.85)

    local frame = vgui.Create("DFrame")
    activeFrame = frame
    frame:SetSize(W, H)
    frame:Center()
    frame:SetTitle("")
    frame:MakePopup()
    frame:ShowCloseButton(false)
    frame.Paint = function(_, w, h)
        draw.RoundedBox(ROUND, 0, 0, w, h, THEME.Bg)
        draw.RoundedBoxEx(ROUND, 0, 0, w, 44, THEME.Bg2, true, true, false, false)
        draw.SimpleText("Anti Double-Compte", FONT_B, 16, 22, THEME.Orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = makeButton(frame, "✕", THEME.Bg2, THEME.Red)
    close:SetSize(28, 28)
    close:SetPos(W - 36, 8)
    close.DoClick = function() frame:Remove() end

    -- ===== Onglets (Profils / Logs bans) =====
    local function makeTab(text, page, x, w)
        local b = vgui.Create("DButton", frame)
        b:SetText("")
        b:SetSize(w, 26)
        b:SetPos(x, 9)
        b.Paint = function(self, bw, bh)
            local on = (curPage == page)
            draw.RoundedBox(6, 0, 0, bw, bh, on and THEME.Orange or (self:IsHovered() and THEME.Bg3 or THEME.Bg))
            draw.SimpleText(text, FONT_B, bw / 2, bh / 2, on and color_white or THEME.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() showPage(page) end
        return b
    end
    makeTab("Profils", "profils", 230, 100)
    makeTab("Whitelist", "whitelist", 336, 110)
    makeTab("Logs bans", "logs", 452, 110)

    -- ===== Corps (contient les deux pages) =====
    local body = vgui.Create("DPanel", frame)
    body:Dock(FILL)
    body:DockMargin(10, 50, 10, 10)
    body.Paint = nil

    -- =================================================================
    -- PAGE PROFILS
    -- =================================================================
    local pageProfiles = vgui.Create("DPanel", body)
    pageProfiles:Dock(FILL)
    pageProfiles.Paint = nil

    -- Barre d'outils
    local bar = vgui.Create("DPanel", pageProfiles)
    bar:Dock(TOP)
    bar:DockMargin(0, 0, 0, 6)
    bar:SetTall(34)
    bar.Paint = nil

    local btnRefresh = makeButton(bar, "Actualiser", THEME.Orange, THEME.OrangeH)
    btnRefresh:Dock(RIGHT)
    btnRefresh:SetWide(100)

    local combo = vgui.Create("DComboBox", bar)
    combo:Dock(RIGHT)
    combo:SetWide(160)
    combo:DockMargin(6, 0, 6, 0)
    combo:SetFont(FONT_S)
    combo:AddChoice("Connectés", "online", true)
    combo:AddChoice("Tous (récents)", "all")
    combo:AddChoice("Marqués (flag)", "flagged")
    combo:AddChoice("Comptes liés", "linked")
    combo.OnSelect = function(_, _, _, data)
        curFilter = data or "online"
        requestList()
    end

    local search = vgui.Create("DTextEntry", bar)
    search:Dock(FILL)
    search:DockMargin(0, 0, 6, 0)
    search:SetFont(FONT_S)
    search:SetPlaceholderText("Rechercher un pseudo ou un SteamID (déconnectés inclus)…")
    search:SetUpdateOnType(false)
    search.OnEnter = function(self)
        curSearch = self:GetValue() or ""
        requestList()
    end

    btnRefresh.DoClick = function()
        curSearch = search:GetValue() or ""
        requestList()
    end

    -- Liste + détail
    local content = vgui.Create("DPanel", pageProfiles)
    content:Dock(FILL)
    content.Paint = nil

    local listWrap = vgui.Create("DPanel", content)
    listWrap:Dock(LEFT)
    listWrap:SetWide(360)
    listWrap:DockMargin(0, 0, 8, 0)
    listWrap.Paint = function(_, w, h) draw.RoundedBox(ROUND, 0, 0, w, h, THEME.Bg3) end

    local list = vgui.Create("DScrollPanel", listWrap)
    list:Dock(FILL)
    list:DockMargin(6, 6, 6, 6)

    local detailWrap = vgui.Create("DPanel", content)
    detailWrap:Dock(FILL)
    detailWrap.Paint = function(_, w, h) draw.RoundedBox(ROUND, 0, 0, w, h, THEME.Bg3) end

    local detail = vgui.Create("DScrollPanel", detailWrap)
    detail:Dock(FILL)
    detail:DockMargin(12, 12, 12, 12)

    local function showPlaceholder(text)
        clearScroll(detail)
        local l = vgui.Create("DLabel", detail)
        l:Dock(TOP)
        l:DockMargin(0, 24, 0, 0)
        l:SetTall(40)
        l:SetFont(FONT_B)
        l:SetTextColor(THEME.Muted)
        l:SetContentAlignment(5)
        l:SetText(text)
    end
    showPlaceholder("Sélectionne un profil à gauche.")

    fillList = function(rows)
        clearScroll(list)
        -- Ensemble des joueurs actuellement connectés (pour le point "en ligne").
        local online = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then online[p:SteamID64() or ""] = true end
        end
        if #rows == 0 then
            local l = vgui.Create("DLabel", list)
            l:Dock(TOP)
            l:DockMargin(4, 8, 4, 0)
            l:SetFont(FONT_S)
            l:SetTextColor(THEME.Muted)
            l:SetText((curSearch ~= "" and "Aucun résultat.")
                   or (curFilter == "online" and "Aucun joueur connecté.")
                   or "Aucun profil.")
            return
        end
        for _, r in ipairs(rows) do
            local sid = tostring(r.steamid64 or "")
            local item = vgui.Create("DButton", list)
            item:Dock(TOP)
            item:DockMargin(0, 0, 0, 4)
            item:SetTall(48)
            item:SetText("")
            item.Paint = function(self, w, h)
                local sel = (curSid == sid)
                draw.RoundedBox(6, 0, 0, w, h, sel and THEME.Orange or (self:IsHovered() and THEME.Bg2 or THEME.Bg))
                local txtCol = sel and color_white or THEME.Text
                draw.SimpleText(r.last_name or "?", FONT_B, 10, 9, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(sid, FONT_S, 10, 30, sel and color_white or THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local info = ("%s • %s cnx"):format(r.usergroup or "user", r.connections or 0)
                draw.SimpleText(info, FONT_S, w - 10, 30, sel and color_white or THEME.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                -- Pastilles haut-droite : vert = connecté, rouge = marqué (flag).
                if online[sid] then
                    draw.RoundedBox(3, w - 22, 11, 6, 6, THEME.Good)
                end
                if isFlagged(r.flagged) then
                    draw.RoundedBox(3, w - 12, 11, 6, 6, THEME.Red)
                end
            end
            item.DoClick = function() requestDetail(sid) end
        end
    end

    fillDetail = function(data)
        clearScroll(detail)
        local p = data.profile
        if not p then
            showPlaceholder("Aucun profil pour ce compte.")
            return
        end
        local sid = tostring(data.sid or p.steamid64 or "")

        local head = vgui.Create("DLabel", detail)
        head:Dock(TOP)
        head:SetTall(30)
        head:SetFont(FONT_T)
        head:SetTextColor(THEME.Text)
        head:SetText(p.last_name or "?")

        local sub = vgui.Create("DLabel", detail)
        sub:Dock(TOP)
        sub:DockMargin(0, 0, 0, 8)
        sub:SetTall(20)
        sub:SetFont(FONT_S)
        sub:SetTextColor(THEME.Muted)
        sub:SetText(sid .. "   (" .. (p.steamid32 or "?") .. ")")

        addInfoRow(detail, "Rank", p.usergroup)
        addInfoRow(detail, "Job DarkRP", p.darkrp_job)
        addInfoRow(detail, "IP actuelle", p.last_ip)
        addInfoRow(detail, "Première IP", p.first_ip)
        addInfoRow(detail, "Pays", p.last_country)
        addInfoRow(detail, "Connexions", p.connections)
        addInfoRow(detail, "Temps de jeu", fmtTime(p.playtime))
        addInfoRow(detail, "Dernier serveur", p.last_server)
        addInfoRow(detail, "Empreinte machine", p.last_token and (string.sub(p.last_token, 1, 12) .. "…") or "—")
        addInfoRow(detail, "Whitelist IP", tonumber(p.wl_compte) == 1 and "OUI (ce compte seul)" or "non")
        addInfoRow(detail, "Vu en premier", p.first_seen)
        addInfoRow(detail, "Vu en dernier", p.last_seen)

        local flagRow = vgui.Create("DPanel", detail)
        flagRow:Dock(TOP)
        flagRow:DockMargin(0, 8, 0, 0)
        flagRow:SetTall(30)
        flagRow.Paint = nil
        local flagged = isFlagged(p.flagged)
        local btnFlag = makeButton(flagRow, flagged and "✓ Marqué multi-compte (cliquer pour retirer)" or "Marquer comme multi-compte",
            flagged and THEME.Red or THEME.Bg2, flagged and THEME.Red or THEME.OrangeH)
        btnFlag:Dock(FILL)
        btnFlag.DoClick = function()
            actFlag(sid, not flagged)
            refreshSoon()
        end

        addHeader(detail, "Notes")
        local note = vgui.Create("DTextEntry", detail)
        note:Dock(TOP)
        note:SetTall(56)
        note:SetMultiline(true)
        note:SetFont(FONT_S)
        note:SetText(p.notes or "")
        local btnNote = makeButton(detail, "Enregistrer la note", THEME.Orange, THEME.OrangeH)
        btnNote:Dock(TOP)
        btnNote:DockMargin(0, 4, 0, 0)
        btnNote:SetTall(26)
        btnNote.DoClick = function()
            actNote(sid, note:GetValue() or "")
            surface.PlaySound("buttons/button14.wav")
        end

        local links = data.links or {}
        local nMachine = 0
        for _, lk in ipairs(links) do
            if (lk.kind or "ip") == "machine" then nMachine = nMachine + 1 end
        end
        addHeader(detail, ("Comptes liés — %d  (dont %d même machine)"):format(#links, nMachine))
        if #links == 0 then
            local l = vgui.Create("DLabel", detail)
            l:Dock(TOP)
            l:SetFont(FONT_S)
            l:SetTextColor(THEME.Muted)
            l:SetText("Aucun lien détecté.")
        end
        for _, lk in ipairs(links) do
            local otherSid  = (tostring(lk.steamid64_a) == sid) and tostring(lk.steamid64_b) or tostring(lk.steamid64_a)
            local otherName = (tostring(lk.steamid64_a) == sid) and (lk.name_b or "?") or (lk.name_a or "?")
            local status = lk.status or "open"
            local kind   = lk.kind or "ip"
            local machine = (kind == "machine")
            local wl     = (tonumber(lk.wl) == 1)        -- lien IP whitelisté
            local accent = wl and THEME.Good or (machine and THEME.Red or THEME.Orange)

            local card = vgui.Create("DPanel", detail)
            card:Dock(TOP)
            card:DockMargin(0, 0, 0, 6)
            card:SetTall(68)
            card.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, THEME.Bg)
                draw.RoundedBox(6, 0, 0, 4, h, accent)
                draw.SimpleText(otherName, FONT_B, 14, 9, THEME.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(otherSid, FONT_S, 14, 28, THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local ev = machine and ("Empreinte machine identique • vu %sx"):format(lk.times_seen or 1)
                                    or  ("IP %s • vu %sx"):format(lk.evidence or "?", lk.times_seen or 1)
                draw.SimpleText(ev, FONT_S, 14, 47, machine and THEME.Red or THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(machine and "⚠ MÊME MACHINE" or "IP partagée", FONT_B, w - 10, 11, accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(wl and "✓ WHITELIST" or string.upper(status), FONT_S, w - 10, 30,
                    wl and THEME.Good or (STATUS_COL[status] or THEME.Muted), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local bView = makeButton(card, "Voir", THEME.Bg2, THEME.OrangeH)
            bView:SetSize(54, 22)
            local bConf = makeButton(card, "Confirmer", THEME.Red, THEME.Red)
            bConf:SetSize(78, 22)
            local bIgn = makeButton(card, "Ignorer", THEME.Good, THEME.Good)
            bIgn:SetSize(64, 22)
            -- Bouton whitelist : seulement pour les liens IP (jamais machine).
            local bWL
            if not machine then
                bWL = makeButton(card, wl and "Retirer WL" or "Whitelist",
                    wl and THEME.Bg2 or THEME.Good, wl and THEME.Red or THEME.Good)
                bWL:SetSize(96, 22)
            end

            card.PerformLayout = function(_, w, h)
                local y, pad = h - 28, 8
                local x = w - pad
                if bWL then x = x - 96; bWL:SetPos(x, y) end
                x = x - (bWL and pad or 0) - 64; bIgn:SetPos(x, y)
                x = x - pad - 78; bConf:SetPos(x, y)
                x = x - pad - 54; bView:SetPos(x, y)
            end

            bView.DoClick = function() requestDetail(otherSid) end
            bConf.DoClick = function() actReview(sid, otherSid, kind, "confirmed") refreshSoon() end
            bIgn.DoClick  = function() actReview(sid, otherSid, kind, "ignored")  refreshSoon() end
            if bWL then
                bWL.DoClick = function()
                    if wl then actWLRemove(sid, otherSid) else actWLAdd(sid, otherSid, "") end
                    refreshSoon()
                end
            end
        end

        addHeader(detail, "Historique des IP — " .. #(data.ips or {}))
        for _, ipr in ipairs(data.ips or {}) do
            addInfoRow(detail, ipr.ip or "?", ("%sx • %s"):format(ipr.times_seen or 1, ipr.last_seen or "?"))
        end

        addHeader(detail, "Pseudos connus — " .. #(data.names or {}))
        for _, nm in ipairs(data.names or {}) do
            addInfoRow(detail, nm.name or "?", (nm.times_seen or 1) .. "x")
        end
    end

    -- =================================================================
    -- PAGE LOGS BANS
    -- =================================================================
    local pageLogs = vgui.Create("DPanel", body)
    pageLogs:Dock(FILL)
    pageLogs.Paint = nil

    local logsTop = vgui.Create("DPanel", pageLogs)
    logsTop:Dock(TOP)
    logsTop:DockMargin(0, 0, 0, 6)
    logsTop:SetTall(26)
    logsTop.Paint = nil
    local logsTitle = vgui.Create("DLabel", logsTop)
    logsTitle:Dock(FILL)
    logsTitle:SetFont(FONT_B)
    logsTitle:SetTextColor(THEME.Gold)
    logsTitle:SetText("Journal des bans miroir (double compte) — IP communes pour validation")
    local logsRefresh = makeButton(logsTop, "Actualiser", THEME.Orange, THEME.OrangeH)
    logsRefresh:Dock(RIGHT)
    logsRefresh:SetWide(100)
    logsRefresh.DoClick = function() requestBanlogs() end

    local logsWrap = vgui.Create("DPanel", pageLogs)
    logsWrap:Dock(FILL)
    logsWrap.Paint = function(_, w, h) draw.RoundedBox(ROUND, 0, 0, w, h, THEME.Bg3) end

    local logsScroll = vgui.Create("DScrollPanel", logsWrap)
    logsScroll:Dock(FILL)
    logsScroll:DockMargin(8, 8, 8, 8)

    fillLogs = function(logs)
        clearScroll(logsScroll)
        if #logs == 0 then
            local l = vgui.Create("DLabel", logsScroll)
            l:Dock(TOP)
            l:DockMargin(4, 8, 4, 0)
            l:SetFont(FONT_S)
            l:SetTextColor(THEME.Muted)
            l:SetText("Aucun ban miroir enregistré.")
            return
        end
        for _, lg in ipairs(logs) do
            local reverted = (lg.status == "reverted")
            local hasIP = lg.shared_ips and lg.shared_ips ~= ""

            local card = vgui.Create("DPanel", logsScroll)
            card:Dock(TOP)
            card:DockMargin(0, 0, 0, 8)
            card:SetTall(132)
            card.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, THEME.Bg)
                draw.RoundedBox(6, 0, 0, 4, h, reverted and THEME.Muted or THEME.Red)
                local via = (lg.method == "ip") and "MÊME IP" or "MÊME MACHINE"
                local title = (reverted and "BAN ANNULÉ" or "⚠ DOUBLE COMPTE BANNI") .. "  •  " .. via .. "  •  " .. (lg.created_at or "?")
                draw.SimpleText(title, FONT_B, 14, 12, reverted and THEME.Muted or THEME.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Banni : " .. (lg.alt_name or "?") .. "  (" .. (lg.alt_steamid64 or "?") .. ")", FONT_S, 14, 34, THEME.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Origine : " .. (lg.origin_name or "?") .. "  (" .. (lg.origin_steamid64 or "?") .. ")", FONT_S, 14, 52, THEME.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("IP communes : " .. (hasIP and lg.shared_ips or "AUCUNE — à vérifier !"), FONT_S, 14, 70, hasIP and THEME.Good or THEME.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Raison origine : " .. (lg.ban_reason or "?") .. "   •   fin : " .. fmtBanDate(lg.unban_date), FONT_S, 14, 88, THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local bAlt = makeButton(card, "Voir le profil banni", THEME.Bg2, THEME.OrangeH)
            bAlt:SetSize(160, 22)
            local bOrig = makeButton(card, "Voir l'origine", THEME.Bg2, THEME.OrangeH)
            bOrig:SetSize(120, 22)
            local bUnban
            if not reverted then
                bUnban = makeButton(card, "Annuler le ban", THEME.Good, THEME.Good)
                bUnban:SetSize(130, 22)
            end
            card.PerformLayout = function(_, w, h)
                bAlt:SetPos(14, h - 30)
                bOrig:SetPos(14 + 160 + 8, h - 30)
                if bUnban then bUnban:SetPos(w - 130 - 10, h - 30) end
            end

            bAlt.DoClick  = function() showPage("profils") requestDetail(tostring(lg.alt_steamid64)) end
            bOrig.DoClick = function() showPage("profils") requestDetail(tostring(lg.origin_steamid64)) end
            if bUnban then
                bUnban.DoClick = function()
                    actUnban(lg.id, tostring(lg.alt_steamid64))
                    timer.Simple(0.3, function() if IsValid(activeFrame) then requestBanlogs() end end)
                end
            end
        end
    end

    -- =================================================================
    -- PAGE WHITELIST (paires — coupe les alertes IP uniquement)
    -- =================================================================
    local pageWhitelist = vgui.Create("DPanel", body)
    pageWhitelist:Dock(FILL)
    pageWhitelist.Paint = nil

    -- Barre d'ajout : SteamID64 #1, #2, raison, bouton.
    local wlBar = vgui.Create("DPanel", pageWhitelist)
    wlBar:Dock(TOP)
    wlBar:DockMargin(0, 0, 0, 6)
    wlBar:SetTall(34)
    wlBar.Paint = nil

    local wlAddBtn = makeButton(wlBar, "Ajouter", THEME.Good, THEME.Good)
    wlAddBtn:Dock(RIGHT)
    wlAddBtn:SetWide(100)

    local wlReason = vgui.Create("DTextEntry", wlBar)
    wlReason:Dock(RIGHT)
    wlReason:SetWide(190)
    wlReason:DockMargin(6, 0, 6, 0)
    wlReason:SetFont(FONT_S)
    wlReason:SetPlaceholderText("Raison (ex : frères)")

    local wlEntryB = vgui.Create("DTextEntry", wlBar)
    wlEntryB:Dock(RIGHT)
    wlEntryB:SetWide(180)
    wlEntryB:DockMargin(6, 0, 0, 0)
    wlEntryB:SetFont(FONT_S)
    wlEntryB:SetPlaceholderText("SteamID64 #2")

    local wlEntryA = vgui.Create("DTextEntry", wlBar)
    wlEntryA:Dock(FILL)
    wlEntryA:SetFont(FONT_S)
    wlEntryA:SetPlaceholderText("SteamID64 #1")

    wlAddBtn.DoClick = function()
        local a = string.Trim(wlEntryA:GetValue() or "")
        local b = string.Trim(wlEntryB:GetValue() or "")
        if a == "" or b == "" then
            surface.PlaySound("buttons/button10.wav")
            return
        end
        actWLAdd(a, b, wlReason:GetValue() or "")
        wlEntryA:SetText("") wlEntryB:SetText("") wlReason:SetText("")
        surface.PlaySound("buttons/button14.wav")
        timer.Simple(0.3, function() if IsValid(activeFrame) then requestWhitelist() end end)
    end

    local wlWrap = vgui.Create("DPanel", pageWhitelist)
    wlWrap:Dock(FILL)
    wlWrap.Paint = function(_, w, h) draw.RoundedBox(ROUND, 0, 0, w, h, THEME.Bg3) end

    local wlScroll = vgui.Create("DScrollPanel", wlWrap)
    wlScroll:Dock(FILL)
    wlScroll:DockMargin(8, 8, 8, 8)

    fillWhitelist = function(rows)
        clearScroll(wlScroll)

        -- Rappel du fonctionnement (important pour éviter les malentendus).
        local hint = vgui.Create("DLabel", wlScroll)
        hint:Dock(TOP)
        hint:DockMargin(2, 0, 2, 8)
        hint:SetTall(34)
        hint:SetWrap(true)
        hint:SetAutoStretchVertical(true)
        hint:SetFont(FONT_S)
        hint:SetTextColor(THEME.Gold)
        hint:SetText("Une paire whitelistée ne déclenche plus d'alerte « IP partagée ». ⚠ La MÊME MACHINE reste toujours détectée et bannie, même whitelistée. Un NOUVEAU compte sur la même IP reste détecté (la whitelist est par paire).")

        if #rows == 0 then
            local l = vgui.Create("DLabel", wlScroll)
            l:Dock(TOP)
            l:DockMargin(4, 4, 4, 0)
            l:SetFont(FONT_S)
            l:SetTextColor(THEME.Muted)
            l:SetText("Aucune paire whitelistée.")
            return
        end

        for _, e in ipairs(rows) do
            local a, b = tostring(e.steamid64_a or ""), tostring(e.steamid64_b or "")
            local reason = (e.reason ~= nil and e.reason ~= "") and e.reason or "—"

            local card = vgui.Create("DPanel", wlScroll)
            card:Dock(TOP)
            card:DockMargin(0, 0, 0, 6)
            card:SetTall(72)
            card.Paint = function(_, cw, ch)
                draw.RoundedBox(6, 0, 0, cw, ch, THEME.Bg)
                draw.RoundedBox(6, 0, 0, 4, ch, THEME.Good)
                draw.SimpleText((e.name_a or "?") .. "   ⇄   " .. (e.name_b or "?"), FONT_B, 14, 12, THEME.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(a .. "   ⇄   " .. b, FONT_S, 14, 32, THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Raison : " .. reason .. "   •   ajouté le " .. (e.created_at or "?"), FONT_S, 14, 52, THEME.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local bSeeA = makeButton(card, "Profil #1", THEME.Bg2, THEME.OrangeH)
            bSeeA:SetSize(90, 22)
            local bSeeB = makeButton(card, "Profil #2", THEME.Bg2, THEME.OrangeH)
            bSeeB:SetSize(90, 22)
            local bDel = makeButton(card, "Retirer", THEME.Red, THEME.Red)
            bDel:SetSize(90, 24)

            card.PerformLayout = function(_, cw, ch)
                local y, pad = (ch - 24) / 2, 8
                local x = cw - pad
                x = x - 90; bDel:SetPos(x, y)
                x = x - pad - 90; bSeeB:SetPos(x, y + 1)
                x = x - pad - 90; bSeeA:SetPos(x, y + 1)
            end

            bSeeA.DoClick = function() showPage("profils") requestDetail(a) end
            bSeeB.DoClick = function() showPage("profils") requestDetail(b) end
            bDel.DoClick = function()
                actWLRemove(a, b)
                timer.Simple(0.3, function() if IsValid(activeFrame) then requestWhitelist() end end)
            end
        end
    end

    -- ===== Bascule entre les pages =====
    showPage = function(name)
        curPage = name
        pageProfiles:SetVisible(name == "profils")
        pageWhitelist:SetVisible(name == "whitelist")
        pageLogs:SetVisible(name == "logs")
        body:InvalidateLayout(true)
        if name == "logs" then
            requestBanlogs()
        elseif name == "whitelist" then
            requestWhitelist()
        else
            requestList()
        end
    end

    showPage("profils")
end

-- ---------------------------------------------------------------------
-- Réception réseau
-- ---------------------------------------------------------------------
net.Receive("antidc_open", function() OpenMenu() end)

net.Receive("antidc_list", function()
    local rows = readTable()
    if IsValid(activeFrame) and fillList then fillList(rows) end
end)

net.Receive("antidc_detail", function()
    local data = readTable()
    if IsValid(activeFrame) and fillDetail then fillDetail(data) end
end)

net.Receive("antidc_banlogs", function()
    local logs = readTable()
    if IsValid(activeFrame) and fillLogs then fillLogs(logs) end
end)

net.Receive("antidc_whitelist", function()
    local rows = readTable()
    if IsValid(activeFrame) and fillWhitelist then fillWhitelist(rows) end
end)

