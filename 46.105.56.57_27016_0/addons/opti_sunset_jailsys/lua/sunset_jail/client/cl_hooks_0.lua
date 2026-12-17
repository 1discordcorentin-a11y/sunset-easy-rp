-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/sunset_jail/client/cl_hooks.lua
--[[
    SunsetEasyRP - Jail System V2
    Client Hooks & UI - Version Complete avec Cookie Clicker
]]--

local blur = Material("pp/blurscreen")
local matGradientDown = Material("gui/gradient_down")

-- Materials du cookie clicker
local matBigCoin = Material("afk/cookie_cliker.png", "noclamp smooth")
local matSoundOn = Material("afk/son.png", "noclamp smooth")
local matSoundOff = Material("afk/nosound.png", "noclamp smooth")
local matBill = Material("afk/euro.png", "noclamp smooth")

-- Couleurs
local colors = {
    bg_deep = Color(15, 17, 22, 250),
    money_accent = Color(0, 255, 200),
    money_bg_grad = Color(0, 100, 80, 50),
    jail_accent = Color(255, 80, 80),
    jail_bg_grad = Color(100, 30, 30, 50),
    clicker_accent = Color(255, 100, 150),
    btn_upgrade_bg = Color(30, 30, 40),
    btn_upgrade_afford = Color(50, 200, 50),
    btn_upgrade_poor = Color(200, 50, 50),
    btn_levelup_bg = Color(100, 50, 200),
    text_main = Color(255, 255, 255),
    text_dim = Color(150, 160, 170),
    timer_color = Color(200, 220, 255),
    leaderboard_bg = Color(25, 25, 30, 200),
    leaderboard_rank1 = Color(255, 215, 0),
    leaderboard_rank2 = Color(192, 192, 192),
    leaderboard_rank3 = Color(205, 127, 50),
    ufo_body = Color(0, 255, 255),
    ufo_laser = Color(255, 255, 255)
}

-- Fonts
surface.CreateFont("SJail_BigTitle", { font = "Montserrat", size = 32, weight = 900, antialias = true })
surface.CreateFont("SJail_Val", { font = "Montserrat", size = 42, weight = 800, antialias = true })
surface.CreateFont("SJail_Timer", { font = "Roboto", size = 22, weight = 700, antialias = true })
surface.CreateFont("SJail_Label", { font = "Roboto", size = 18, weight = 500, antialias = true })
surface.CreateFont("SJail_Counter", { font = "Montserrat", size = 64, weight = 900, antialias = true })
surface.CreateFont("SJail_Upgrade", { font = "Roboto", size = 14, weight = 700, antialias = true })
surface.CreateFont("SJail_Leaderboard_Title", { font = "Montserrat", size = 24, weight = 800, antialias = true })
surface.CreateFont("SJail_Leaderboard_Entry", { font = "Roboto", size = 18, weight = 600, antialias = true })

-- Couts des niveaux
local levelCosts = {
    [1] = 100000,
    [2] = 500000,
    [3] = 1000000,
    [4] = 5000000
}

-- Variables
local clickData = {
    count = 0,
    currency = 0,
    multiplier = 1,
    autoRate = 0,
    level = 1,
    lastAutoTick = CurTime(),
    costMulti = 50,
    costAuto = 100,
    nextMoneyTime = 0
}

local leaderboardData = {}
local jailScreenOpen = false
local jailScreenPanel = nil

-- SUNSET PERF 24/09/2026 : vrai quand l'ecran jail (plein ecran, fond opaque a 98 %) est
-- affiche en entier : le monde 3D n'a alors pas besoin d'etre rendu dessous.
local function IsJailScreenCovering()
    return IsValid(jailScreenPanel) and jailScreenPanel:IsVisible() and jailScreenPanel:GetAlpha() >= 255
end
local clickParticles = {}
local laserBeams = {}
local fallingItems = {}
local fireworkParticles = {}

-- Fonctions utilitaires
local function DrawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)
    local scrW, scrH = ScrW(), ScrH()
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(blur)
    -- Optimisation : une seule passe de blur au lieu de 3 (l'ecran jail est
    -- affiche en permanence pour les joueurs jail = gain FPS constant).
    blur:SetFloat("$blur", amount or 6)
    blur:Recompute()
    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
end

-- Deserialisation manuelle du leaderboard (cf. SendLeaderboard serveur).
-- Remplace net.ReadTable (lourd) par une lecture typee.
local function ReadLeaderboard()
    local out = {}
    local count = net.ReadUInt(4)
    for i = 1, count do
        local nick = net.ReadString()
        local score = net.ReadUInt(32)
        local sid64 = net.ReadString()
        out[i] = { nick = nick, score = score, sid64 = (sid64 ~= "" and sid64) or nil }
    end
    return out
end

local function FormatNumber(n)
    n = math.floor(n)
    local formatted = tostring(n)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1 %2')
        if k == 0 then break end
    end
    return formatted
end

local function SpawnClickParticle(x, y, amount)
    table.insert(clickParticles, {
        x = x, y = y,
        amount = amount,
        alpha = 255,
        speedX = math.random(-50, 50)
    })
end

local function SpawnFallingItem(pnlW, pnlH)
    table.insert(fallingItems, {
        x = math.random(pnlW * 0.2, pnlW * 0.8),
        y = -50,
        w = 50, h = 50,
        speed = math.random(200, 400),
        rot = math.random(0, 360),
        rotSpeed = math.random(-100, 100),
        targetY = pnlH + 50,
        col = colors.money_accent
    })
end

local function SpawnFireworksBurst(x, y, intensity, specialColors)
    local baseColors = {Color(255, 50, 50), Color(50, 255, 50), Color(50, 50, 255), Color(255, 255, 0), Color(0, 255, 255), Color(255, 0, 255)}
    local useColors = specialColors or baseColors
    
    for i = 1, intensity do
        local angle = math.rad(math.random(0, 360))
        local speed = math.random(100, 500)
        local life = math.Rand(1.5, 3.0)
        
        table.insert(fireworkParticles, {
            x = x, y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            life = life, maxLife = life,
            col = useColors[math.random(#useColors)],
            size = math.random(4, 10),
            gravity = math.random(100, 300)
        })
    end
end

-- Reception des donnees serveur
net.Receive("SJail:SyncData", function()
    local oldScore = clickData.count or 0
    
    clickData.currency = net.ReadUInt(32)
    clickData.multiplier = net.ReadUInt(16)
    clickData.autoRate = net.ReadUInt(16)
    clickData.count = net.ReadUInt(32)
    clickData.level = net.ReadUInt(4) or 1
    clickData.nextMoneyTime = net.ReadFloat()
    
    clickData.costMulti = math.floor(50 * (1.4 ^ (clickData.multiplier - 1)))
    clickData.costAuto = math.floor(100 * (1.4 ^ clickData.autoRate))
    
    SJail:DebugPrint("[SJail Client] Sync recu - Currency: " .. clickData.currency .. " Multi: " .. clickData.multiplier .. " Auto: " .. clickData.autoRate)
    
    -- Milestones avec feux d'artifice
    local newScore = clickData.count
    local scrW, scrH = ScrW(), ScrH()
    
    local milestoneColors = {
        [1000] = {Color(200, 200, 200), Color(100, 100, 255)},
        [10000] = {Color(255, 215, 0), Color(255, 100, 0)},
        [100000] = {Color(255, 100, 255), Color(100, 50, 200)},
        [1000000] = {Color(0, 255, 255), Color(255, 255, 255), Color(255, 215, 0)}
    }
    
    for milestone, mcolors in pairs(milestoneColors) do
        if oldScore < milestone and newScore >= milestone then
            local intensity = math.Clamp(math.log10(milestone) * 30, 50, 200)
            SpawnFireworksBurst(scrW/2, scrH/3, intensity, mcolors)
            surface.PlaySound("garrysmod/save_load1.wav")
        end
    end
end)

net.Receive("SJail:UpdateLeaderboard", function()
    leaderboardData = ReadLeaderboard()
end)

net.Receive("SJail:LevelUpSuccess", function()
    local isMaxLevel = net.ReadBool()
    local scrW, scrH = ScrW(), ScrH()
    
    if isMaxLevel then
        SpawnFireworksBurst(scrW/2, scrH/2, 300, {Color(255, 0, 0), Color(255, 255, 255), Color(0, 0, 255)})
        SpawnFireworksBurst(scrW/2 - 200, scrH/2 + 100, 200, {Color(255, 215, 0)})
        SpawnFireworksBurst(scrW/2 + 200, scrH/2 + 100, 200, {Color(255, 215, 0)})
        surface.PlaySound("garrysmod/content_downloaded.wav")
    else
        SpawnFireworksBurst(scrW/2, scrH/2, 150, {Color(100, 255, 100), Color(255, 255, 0)})
        surface.PlaySound("garrysmod/save_load3.wav")
    end
end)

net.Receive("SJail:MoneyGenerated", function()
    local amount = net.ReadUInt(32)
    surface.PlaySound("garrysmod/save_load1.wav")
end)

-- =====================================================
-- MENU ADMIN (!sjail)
-- =====================================================
net.Receive("SJail:OpenMenu", function()
    net.Start("SJail:GetPlayerList")
    net.SendToServer()
end)

net.Receive("SJail:SendPlayerList", function()
    local players = net.ReadTable()

    local w, h = 700, 560

    -- Mise en page : header (40) + barre d'onglets (36) + zone de contenu
    local headerH = 40
    local tabY = 48
    local tabH = 36
    local contentY = tabY + tabH + 6
    local contentH = h - contentY - 10

    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)

    local selectedPlayer = nil
    local currentTab = "online"

    frame.Paint = function(s, pw, ph)
        DrawBlur(s, 6)
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, headerH, Color(40, 50, 70, 255))
        draw.SimpleText("PANNEAU DE JAIL - STAFF", "SJail_BigTitle", pw/2, 20, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 35, 5)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end

    -- =====================================================
    -- BARRE D'ONGLETS : "JAIL" (online) / "JAIL OFFLINE"
    -- =====================================================
    local onlineContainer, offlineContainer

    local function SelectTab(tab)
        currentTab = tab
        if IsValid(onlineContainer) then onlineContainer:SetVisible(tab == "online") end
        if IsValid(offlineContainer) then offlineContainer:SetVisible(tab == "offline") end
    end

    local tabW = (w - 20 - 10) / 2

    local tabOnlineBtn = vgui.Create("DButton", frame)
    tabOnlineBtn:SetPos(10, tabY)
    tabOnlineBtn:SetSize(tabW, tabH)
    tabOnlineBtn:SetText("")
    tabOnlineBtn.Paint = function(s, bw, bh)
        local active = currentTab == "online"
        local col = active and Color(60, 100, 60) or (s:IsHovered() and Color(50, 55, 70) or Color(35, 40, 50))
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        draw.SimpleText("JAIL", "SJail_Label", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    tabOnlineBtn.DoClick = function()
        SelectTab("online")
        surface.PlaySound("buttons/button14.wav")
    end

    local tabOfflineBtn = vgui.Create("DButton", frame)
    tabOfflineBtn:SetPos(10 + tabW + 10, tabY)
    tabOfflineBtn:SetSize(tabW, tabH)
    tabOfflineBtn:SetText("")
    tabOfflineBtn.Paint = function(s, bw, bh)
        local active = currentTab == "offline"
        local col = active and Color(120, 80, 40) or (s:IsHovered() and Color(50, 55, 70) or Color(35, 40, 50))
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        draw.SimpleText("JAIL OFFLINE", "SJail_Label", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    tabOfflineBtn.DoClick = function()
        SelectTab("offline")
        surface.PlaySound("buttons/button14.wav")
    end

    -- =====================================================
    -- ONGLET "JAIL" (joueurs connectes) - comportement existant
    -- =====================================================
    onlineContainer = vgui.Create("DPanel", frame)
    onlineContainer:SetPos(0, contentY)
    onlineContainer:SetSize(w, contentH)
    onlineContainer.Paint = function() end

    local leftPanel = vgui.Create("DPanel", onlineContainer)
    leftPanel:SetPos(10, 0)
    leftPanel:SetSize(w * 0.5 - 15, contentH)
    leftPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Joueurs connectes", "SJail_Label", pw/2, 15, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Barre de recherche : filtre la liste des joueurs connectes par nom.
    local searchEntry = vgui.Create("DTextEntry", leftPanel)
    searchEntry:SetPos(5, 35)
    searchEntry:SetSize(leftPanel:GetWide() - 10, 28)
    searchEntry:SetFont("SJail_Upgrade")
    searchEntry:SetUpdateOnType(true)
    searchEntry:SetPlaceholderText("Rechercher un joueur...")
    searchEntry.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local playerList = vgui.Create("DScrollPanel", leftPanel)
    playerList:SetPos(5, 70)
    playerList:SetSize(leftPanel:GetWide() - 10, leftPanel:GetTall() - 75)

    local sbar = playerList:GetVBar()
    sbar:SetWide(6)
    sbar.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(20, 20, 20)) end
    sbar.btnUp.Paint = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(80, 80, 80)) end

    -- Affiche quand le filtre ne retourne aucun joueur.
    local emptyLabel = vgui.Create("DLabel", leftPanel)
    emptyLabel:SetPos(5, 90)
    emptyLabel:SetSize(leftPanel:GetWide() - 10, 30)
    emptyLabel:SetText("Aucun joueur trouve")
    emptyLabel:SetFont("SJail_Upgrade")
    emptyLabel:SetTextColor(colors.text_dim)
    emptyLabel:SetContentAlignment(5)
    emptyLabel:SetVisible(false)

    -- (Re)construit la liste en ne gardant que les joueurs dont le nom contient
    -- le filtre (insensible a la casse). Appelee a l'ouverture et a chaque frappe.
    local function PopulatePlayerList(filter)
        playerList:Clear()
        filter = string.lower(string.Trim(filter or ""))

        local shown = 0
        for _, pData in ipairs(players) do
            if filter == "" or string.find(string.lower(pData.name or ""), filter, 1, true) then
                shown = shown + 1

                local btn = vgui.Create("DButton", playerList)
                btn:Dock(TOP)
                btn:DockMargin(0, 2, 0, 2)
                btn:SetTall(50)
                btn:SetText("")

                btn.Paint = function(s, bw, bh)
                    local isSelected = selectedPlayer and selectedPlayer.steamid == pData.steamid
                    local bgCol = Color(40, 45, 55)

                    if pData.isJailed then
                        bgCol = Color(80, 40, 40)
                    elseif isSelected then
                        bgCol = Color(60, 100, 60)
                    elseif s:IsHovered() then
                        bgCol = Color(50, 55, 70)
                    end

                    draw.RoundedBox(4, 0, 0, bw, bh, bgCol)
                    draw.SimpleText(pData.name, "SJail_Label", 10, 10, colors.text_main, TEXT_ALIGN_LEFT)
                    draw.SimpleText(pData.job, "SJail_Upgrade", 10, 30, colors.text_dim, TEXT_ALIGN_LEFT)

                    if pData.isJailed then
                        draw.SimpleText("[EN JAIL]", "SJail_Upgrade", bw - 10, bh/2, colors.jail_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end

                btn.DoClick = function()
                    if pData.isJailed then
                        surface.PlaySound("buttons/button10.wav")
                        return
                    end
                    selectedPlayer = pData
                    surface.PlaySound("buttons/button14.wav")
                end
            end
        end

        emptyLabel:SetVisible(shown == 0)
    end

    searchEntry.OnValueChange = function(s, val)
        PopulatePlayerList(val)
    end

    PopulatePlayerList("")

    local rightPanel = vgui.Create("DPanel", onlineContainer)
    rightPanel:SetPos(w * 0.5 + 5, 0)
    rightPanel:SetSize(w * 0.5 - 15, contentH)
    rightPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Configuration Jail", "SJail_Label", pw/2, 15, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local selText = selectedPlayer and selectedPlayer.name or "Aucun joueur"
        draw.SimpleText("Joueur:", "SJail_Upgrade", 15, 45, colors.text_dim)
        draw.SimpleText(selText, "SJail_Label", 15, 62, selectedPlayer and colors.money_accent or colors.text_dim)
    end

    local durationLabel = vgui.Create("DLabel", rightPanel)
    durationLabel:SetPos(15, 95)
    durationLabel:SetText("Duree (minutes):")
    durationLabel:SetFont("SJail_Upgrade")
    durationLabel:SetTextColor(colors.text_dim)
    durationLabel:SizeToContents()

    local durationInput = vgui.Create("DTextEntry", rightPanel)
    durationInput:SetPos(15, 115)
    durationInput:SetSize(rightPanel:GetWide() - 30, 35)
    durationInput:SetFont("SJail_Label")
    durationInput:SetNumeric(true)
    durationInput:SetPlaceholderText("Ex: 10")
    durationInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local reasonLabel = vgui.Create("DLabel", rightPanel)
    reasonLabel:SetPos(15, 160)
    reasonLabel:SetText("Raison de la jail:")
    reasonLabel:SetFont("SJail_Upgrade")
    reasonLabel:SetTextColor(colors.text_dim)
    reasonLabel:SizeToContents()

    local reasonInput = vgui.Create("DTextEntry", rightPanel)
    reasonInput:SetPos(15, 180)
    reasonInput:SetSize(rightPanel:GetWide() - 30, 80)
    reasonInput:SetFont("SJail_Upgrade")
    reasonInput:SetMultiline(true)
    reasonInput:SetPlaceholderText("Entrez la raison...")
    reasonInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local confirmBtn = vgui.Create("DButton", rightPanel)
    confirmBtn:SetPos(15, rightPanel:GetTall() - 60)
    confirmBtn:SetSize(rightPanel:GetWide() - 30, 45)
    confirmBtn:SetText("")

    confirmBtn.Paint = function(s, bw, bh)
        local canJail = selectedPlayer and durationInput:GetText() ~= "" and reasonInput:GetText() ~= ""
        local bgCol = canJail and (s:IsHovered() and Color(80, 180, 80) or Color(60, 140, 60)) or Color(60, 60, 60)
        draw.RoundedBox(6, 0, 0, bw, bh, bgCol)
        draw.SimpleText("METTRE EN JAIL", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    confirmBtn.DoClick = function()
        if not selectedPlayer then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        local duration = tonumber(durationInput:GetText())
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        local reason = reasonInput:GetText()
        if reason == "" then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        net.Start("SJail:JailPlayer")
        net.WriteString(selectedPlayer.steamid)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()

        surface.PlaySound("buttons/button14.wav")
        frame:Close()
    end

    -- =====================================================
    -- ONGLET "JAIL OFFLINE" (par SteamID, joueur deconnecte)
    -- =====================================================
    offlineContainer = vgui.Create("DPanel", frame)
    offlineContainer:SetPos(0, contentY)
    offlineContainer:SetSize(w, contentH)
    offlineContainer:SetVisible(false)
    offlineContainer.Paint = function() end

    local offPanel = vgui.Create("DPanel", offlineContainer)
    offPanel:SetPos(10, 0)
    offPanel:SetSize(w - 20, contentH)
    offPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Mettre en jail un joueur hors-ligne", "SJail_Label", pw/2, 18, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Le joueur sera mis en jail des sa prochaine connexion.", "SJail_Upgrade", pw/2, 42, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local innerW = offPanel:GetWide() - 50

    local steamLabel = vgui.Create("DLabel", offPanel)
    steamLabel:SetPos(25, 75)
    steamLabel:SetText("SteamID (STEAM_0:X:Y ou ID64) :")
    steamLabel:SetFont("SJail_Upgrade")
    steamLabel:SetTextColor(colors.text_dim)
    steamLabel:SizeToContents()

    local steamInput = vgui.Create("DTextEntry", offPanel)
    steamInput:SetPos(25, 95)
    steamInput:SetSize(innerW, 35)
    steamInput:SetFont("SJail_Label")
    steamInput:SetPlaceholderText("STEAM_0:1:12345678  ou  76561198XXXXXXXXX")
    steamInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offDurationLabel = vgui.Create("DLabel", offPanel)
    offDurationLabel:SetPos(25, 145)
    offDurationLabel:SetText("Duree (minutes):")
    offDurationLabel:SetFont("SJail_Upgrade")
    offDurationLabel:SetTextColor(colors.text_dim)
    offDurationLabel:SizeToContents()

    local offDurationInput = vgui.Create("DTextEntry", offPanel)
    offDurationInput:SetPos(25, 165)
    offDurationInput:SetSize(innerW, 35)
    offDurationInput:SetFont("SJail_Label")
    offDurationInput:SetNumeric(true)
    offDurationInput:SetPlaceholderText("Ex: 10")
    offDurationInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offReasonLabel = vgui.Create("DLabel", offPanel)
    offReasonLabel:SetPos(25, 215)
    offReasonLabel:SetText("Raison de la jail:")
    offReasonLabel:SetFont("SJail_Upgrade")
    offReasonLabel:SetTextColor(colors.text_dim)
    offReasonLabel:SizeToContents()

    local offReasonInput = vgui.Create("DTextEntry", offPanel)
    offReasonInput:SetPos(25, 235)
    offReasonInput:SetSize(innerW, 80)
    offReasonInput:SetFont("SJail_Upgrade")
    offReasonInput:SetMultiline(true)
    offReasonInput:SetPlaceholderText("Entrez la raison...")
    offReasonInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offConfirmBtn = vgui.Create("DButton", offPanel)
    offConfirmBtn:SetPos(25, offPanel:GetTall() - 60)
    offConfirmBtn:SetSize(innerW, 45)
    offConfirmBtn:SetText("")
    offConfirmBtn.Paint = function(s, bw, bh)
        local canJail = steamInput:GetText() ~= "" and offDurationInput:GetText() ~= "" and offReasonInput:GetText() ~= ""
        local bgCol = canJail and (s:IsHovered() and Color(200, 140, 60) or Color(160, 110, 50)) or Color(60, 60, 60)
        draw.RoundedBox(6, 0, 0, bw, bh, bgCol)
        draw.SimpleText("METTRE EN JAIL (OFFLINE)", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    offConfirmBtn.DoClick = function()
        local sid = string.Trim(steamInput:GetText() or "")
        if sid == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer un SteamID !", NOTIFY_ERROR, 3)
            return
        end

        local duration = tonumber(offDurationInput:GetText())
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une duree valide !", NOTIFY_ERROR, 3)
            return
        end

        local reason = offReasonInput:GetText()
        if reason == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une raison !", NOTIFY_ERROR, 3)
            return
        end

        net.Start("SJail:JailOfflinePlayer")
        net.WriteString(sid)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()

        surface.PlaySound("buttons/button14.wav")
        frame:Close()
    end

    SelectTab("online")
end)

-- =====================================================
-- ECRAN JAIL COMPLET
-- =====================================================

local function OpenJailScreen()
    if jailScreenOpen and IsValid(jailScreenPanel) then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    jailScreenOpen = true
    
    local scrW, scrH = ScrW(), ScrH()
    local sideWidth = scrW * 0.30
    local centerWidth = scrW * 0.40
    
    local soundEnabled = true
    local moneyVis, moneyTarget = 0, 0

    -- Compteur de temps lisse cote client (O3) : le serveur ne reseaute la
    -- NWVar que toutes les ~3s, on decompte donc localement entre deux maj
    -- et on resynchronise des que la valeur serveur change.
    local displayTime = ply:GetJailTime()
    local lastNetTime = displayTime

    local clickerCenterY = scrH * 0.25
    local btnSize = scrH * 0.30
    local orbitSpeed = 5
    local leaderboardStartY = scrH * 0.58
    local coinRotation = 0
    
    clickParticles = {}
    laserBeams = {}
    fallingItems = {}
    clickData.lastAutoTick = CurTime()
    
    local body = vgui.Create("DFrame")
    jailScreenPanel = body
    body:SetSize(scrW, scrH)
    body:Center()
    body:SetTitle("")
    body:MakePopup()
    body:ShowCloseButton(false)
    body:SetDraggable(false)
    body:SetAlpha(0)
    body:AlphaTo(255, 0.5)
    
    -- Gestion de la fermeture
    body.Close = function(self)
        if IsValid(ply) and ply:IsJailed() then
            return
        end
        jailScreenOpen = false
        jailScreenPanel = nil
        self:Remove()
    end
    
    local moneyTimerText = "- 00:00 -"
    
    body.Think = function()
        if not IsValid(ply) then
            jailScreenOpen = false
            jailScreenPanel = nil
            body:Remove()
            return
        end
        
        if not ply:IsJailed() then
            jailScreenOpen = false
            jailScreenPanel = nil
            body:Remove()
            return
        end
        
        moneyTarget = ply:GetJailMoney()

        -- Compteur de temps lisse : resync sur la valeur serveur si elle a
        -- change, sinon decompte local image par image.
        local nwTime = ply:GetJailTime()
        if nwTime ~= lastNetTime then
            lastNetTime = nwTime
            displayTime = nwTime
        end
        displayTime = math.max(0, displayTime - FrameTime())

        -- Timer argent
        local now = CurTime()
        if clickData.nextMoneyTime > now then
            local diff = clickData.nextMoneyTime - now
            local mins = math.floor(diff / 60)
            local secs = math.floor(diff % 60)
            moneyTimerText = string.format("- %02d:%02d -", mins, secs)
        else
            moneyTimerText = "- 00:00 -"
        end
        
        -- Auto clicker avec lasers
        if clickData.autoRate > 0 and now > clickData.lastAutoTick + (1 / clickData.autoRate) then
            local gain = (1 * clickData.multiplier) * clickData.level
            clickData.count = clickData.count + gain
            clickData.currency = clickData.currency + gain
            clickData.lastAutoTick = now
            
            net.Start("SJail:SendClick")
            net.SendToServer()
            
            if soundEnabled and math.random() > 0.7 then
                surface.PlaySound("garrysmod/ui_hover.wav")
            end
            
            local maxUFOs = 20
            local visibleUFOs = math.min(clickData.autoRate, maxUFOs)
            if visibleUFOs > 0 then
                local randomUFOIndex = math.random(1, visibleUFOs)
                local angle = (CurTime() * orbitSpeed + (randomUFOIndex * (360 / visibleUFOs))) % 360
                table.insert(laserBeams, { startTime = CurTime(), angle = angle })
            end
        end
    end
    
    body.Paint = function(s, w, h)
        -- SUNSET PERF 24/09/2026 : quand le monde n'est plus rendu (hook RenderScene plus bas),
        -- il n'y a plus rien a flouter : fond noir (vide par ce hook) + meme voile a 98 %.
        if not IsJailScreenCovering() then DrawBlur(s, 6) end
        surface.SetDrawColor(colors.bg_deep)
        surface.DrawRect(0, 0, w, h)
    end
    
    -- PANEL GAUCHE (Argent gagne)
    local leftPnl = vgui.Create("DPanel", body)
    leftPnl:SetSize(sideWidth, scrH)
    leftPnl:SetPos(0, 0)
    
    leftPnl.Paint = function(s, w, h)
        surface.SetDrawColor(colors.money_bg_grad)
        surface.SetMaterial(matGradientDown)
        surface.DrawTexturedRect(0, 0, w, h)
        
        -- Dessine les billets qui tombent
        for i = #fallingItems, 1, -1 do
            local item = fallingItems[i]
            item.y = item.y + item.speed * FrameTime()
            item.rot = item.rot + item.rotSpeed * FrameTime()
            
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(matBill)
            surface.DrawTexturedRectRotated(item.x, item.y, item.w, item.h, item.rot)
            
            if item.y > item.targetY then
                table.remove(fallingItems, i)
            end
        end
        
        draw.SimpleText("500$ GAGNES PAR MINUTE", "SJail_BigTitle", w/2, h/2 - 80, colors.money_accent, TEXT_ALIGN_CENTER)
        
        moneyVis = math.Approach(moneyVis, moneyTarget, FrameTime() * ((moneyTarget - moneyVis) + 50))
        draw.SimpleText(FormatNumber(math.Round(moneyVis)) .. " $", "SJail_Val", w/2, h/2 - 20, colors.text_main, TEXT_ALIGN_CENTER)
        draw.SimpleText("Gagnes cette session", "SJail_Label", w/2, h/2 + 25, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText(moneyTimerText, "SJail_Timer", w/2, h/2 + 55, colors.timer_color, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(0, w - 2, h * 0.1, 2, h * 0.8, Color(255, 255, 255, 20))
    end
    
    -- Quand l'argent est genere, spawn des billets
    local oldMoneyGenReceiver = net.Receivers["SJail:MoneyGenerated"]
    net.Receive("SJail:MoneyGenerated", function()
        local amount = net.ReadUInt(32)
        surface.PlaySound("garrysmod/save_load1.wav")
        for i = 1, 5 do
            SpawnFallingItem(sideWidth, scrH)
        end
    end)
    
    -- PANEL DROIT (Info jail)
    local rightPnl = vgui.Create("DPanel", body)
    rightPnl:SetSize(sideWidth, scrH)
    rightPnl:SetPos(scrW - sideWidth, 0)
    
    rightPnl.Paint = function(s, w, h)
        surface.SetDrawColor(colors.jail_bg_grad)
        surface.SetMaterial(matGradientDown)
        surface.DrawTexturedRect(0, 0, w, h)
        
        draw.SimpleText("VOUS ETES EN JAIL", "SJail_BigTitle", w/2, h/2 - 120, colors.jail_accent, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Raison:", "SJail_Label", w/2, h/2 - 80, colors.text_dim, TEXT_ALIGN_CENTER)
        local reason = ply:GetJailReason()
        if #reason > 35 then
            reason = reason:sub(1, 32) .. "..."
        end
        draw.SimpleText(reason, "SJail_Label", w/2, h/2 - 55, colors.text_main, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Temps restant:", "SJail_Label", w/2, h/2 - 15, colors.text_dim, TEXT_ALIGN_CENTER)
        local timeLeft = math.ceil(displayTime)
        local timeStr = SJail:FormatTime(timeLeft)
        draw.SimpleText(timeStr, "SJail_Val", w/2, h/2 + 25, colors.jail_accent, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Par: " .. ply:GetJailStaff(), "SJail_Upgrade", w/2, h/2 + 70, colors.text_dim, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(6, 20, h/2 + 100, w - 40, 80, Color(40, 30, 30, 200))
        draw.SimpleText("ATTENTION", "SJail_Upgrade", w/2, h/2 + 120, colors.jail_accent, TEXT_ALIGN_CENTER)
        draw.SimpleText("Si vous deconnectez, vous devrez", "SJail_Upgrade", w/2, h/2 + 140, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText("finir votre temps a la reconnexion", "SJail_Upgrade", w/2, h/2 + 158, colors.text_dim, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(0, 0, h * 0.1, 2, h * 0.8, Color(255, 255, 255, 20))
    end
    
    -- PANEL CENTRAL (Cookie Clicker)
    local centerPnl = vgui.Create("DPanel", body)
    centerPnl:SetSize(centerWidth, scrH)
    centerPnl:SetPos(sideWidth, 0)
    
    -- Avatars du leaderboard
    local activeLeaderboardElements = {}
    local sLastAvatarsKey
    local function RefreshLeaderboardAvatars()
        if not IsValid(centerPnl) then return end

        -- SUNSET PERF 24/09/2026 : le classement arrive toutes les 3 s ; les 10 AvatarImage
        -- n'etaient recrees que pour rien. On ne les refait que si les joueurs (ou l'ordre)
        -- du top 10 ont change.
        local tKey = {}
        for i, data in ipairs(leaderboardData) do
            if i > 10 then break end
            tKey[i] = data.sid64 or ""
        end
        local sKey = table.concat(tKey, ",")
        if sKey == sLastAvatarsKey then return end
        sLastAvatarsKey = sKey
        
        for _, pnl in pairs(activeLeaderboardElements) do
            if IsValid(pnl) then pnl:Remove() end
        end
        activeLeaderboardElements = {}
        
        local lbW = centerPnl:GetWide() * 0.8
        local lbX = centerPnl:GetWide() / 2 - lbW / 2
        local startY = leaderboardStartY + 60
        local itemHeight = 34
        
        for i, data in ipairs(leaderboardData) do
            if i > 10 then break end
            local yPos = startY + (i - 1) * itemHeight
            
            local avatar = vgui.Create("AvatarImage", centerPnl)
            local avatarSize = 24
            avatar:SetSize(avatarSize, avatarSize)
            avatar:SetPos(lbX + 60, yPos - avatarSize / 2 + 10)
            if data.sid64 then avatar:SetSteamID(data.sid64, 32) end
            table.insert(activeLeaderboardElements, avatar)
        end
    end
    
    -- Refresh quand le leaderboard change
    net.Receive("SJail:UpdateLeaderboard", function()
        leaderboardData = ReadLeaderboard()
        RefreshLeaderboardAvatars()
    end)
    RefreshLeaderboardAvatars()
    
    centerPnl.Paint = function(s, w, h)
        local orbitRadius = (btnSize / 2) + 5
        local centerX = w / 2
        local centerY = clickerCenterY + 50
        
        -- UFOs en orbite
        if clickData.autoRate > 0 then
            local maxVisualUFOs = 20
            local visibleCount = math.min(clickData.autoRate, maxVisualUFOs)
            
            for i = 1, visibleCount do
                local angle = (CurTime() * orbitSpeed + (i * (360 / visibleCount))) % 360
                local rad = math.rad(angle)
                local ufoX = centerX + math.cos(rad) * orbitRadius
                local ufoY = centerY + math.sin(rad) * orbitRadius
                
                draw.RoundedBox(4, ufoX - 6, ufoY - 6, 12, 12, colors.ufo_body)
                draw.RoundedBox(2, ufoX - 2, ufoY - 2, 4, 4, color_white)
            end
        end
        
        -- Lasers
        for i = #laserBeams, 1, -1 do
            local beam = laserBeams[i]
            local laserDuration = 0.2
            local timeAlive = CurTime() - beam.startTime
            local progress = timeAlive / laserDuration
            
            if progress <= 1 then
                local rad = math.rad(beam.angle)
                local startX = centerX + math.cos(rad) * orbitRadius
                local startY = centerY + math.sin(rad) * orbitRadius
                
                local headX = Lerp(progress, startX, centerX)
                local headY = Lerp(progress, startY, centerY)
                
                local tailProgress = math.max(0, progress - 0.2)
                local tailX = Lerp(tailProgress, startX, centerX)
                local tailY = Lerp(tailProgress, startY, centerY)
                
                surface.SetDrawColor(colors.ufo_laser)
                surface.DrawLine(tailX, tailY, headX, headY)
                surface.DrawLine(tailX + 1, tailY, headX + 1, headY)
                
                draw.RoundedBox(1, headX - 1, headY - 1, 3, 3, color_white)
            else
                table.remove(laserBeams, i)
            end
        end
        
        -- Texte
        draw.SimpleText("JAIL - COOKIE CLICKER", "SJail_Label", w/2, 30, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText(FormatNumber(clickData.currency), "SJail_Counter", w/2, clickerCenterY - 205, colors.clicker_accent, TEXT_ALIGN_CENTER)
        draw.SimpleText("Points a depenser", "SJail_Label", w/2, clickerCenterY - 150, colors.text_dim, TEXT_ALIGN_CENTER)
        
        -- Stats boxes
        local btnBottomY = clickerCenterY + btnSize / 2 + 70 + 50
        local statY = btnBottomY + 15
        
        local statsList = {
            { title = "NIVEAU", val = clickData.level .. " (x" .. clickData.level .. ")", col = colors.money_accent },
            { title = "MULTI", val = "x" .. clickData.multiplier, col = colors.clicker_accent },
            { title = "AUTO", val = clickData.autoRate .. "/s", col = colors.money_accent }
        }
        
        local boxW, boxH = 90, 45
        local gap = 10
        local totalW = (#statsList * boxW) + ((#statsList - 1) * gap)
        local startX = (w - totalW) / 2
        
        for k, v in ipairs(statsList) do
            local x = startX + (k - 1) * (boxW + gap)
            draw.RoundedBox(8, x, statY, boxW, boxH, Color(30, 30, 40, 200))
            draw.SimpleText(v.title, "SJail_Upgrade", x + boxW / 2, statY + 5, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(v.val, "SJail_Label", x + boxW / 2, statY + 22, v.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        
        -- Leaderboard
        local lbW = w * 0.8
        local lbH = h - leaderboardStartY - 50
        local lbX = w / 2 - lbW / 2
        
        draw.RoundedBox(12, lbX, leaderboardStartY, lbW, lbH, colors.leaderboard_bg)
        draw.SimpleText("TOP COOKIES (Jail)", "SJail_Leaderboard_Title", w/2, leaderboardStartY + 20, colors.text_main, TEXT_ALIGN_CENTER)
        
        local startY = leaderboardStartY + 60
        local itemHeight = 34
        
        if #leaderboardData == 0 then
            draw.SimpleText("En attente de donnees...", "SJail_Leaderboard_Entry", w/2, startY, colors.text_dim, TEXT_ALIGN_CENTER)
        else
            for i, data in ipairs(leaderboardData) do
                if i > 10 then break end
                local yPos = startY + (i - 1) * itemHeight
                local rankColor = colors.text_main
                if i == 1 then rankColor = colors.leaderboard_rank1
                elseif i == 2 then rankColor = colors.leaderboard_rank2
                elseif i == 3 then rankColor = colors.leaderboard_rank3 end
                
                draw.SimpleText("#" .. i, "SJail_Leaderboard_Entry", lbX + 20, yPos, rankColor, TEXT_ALIGN_LEFT)
                draw.SimpleText(data.nick or "???", "SJail_Leaderboard_Entry", lbX + 100, yPos, colors.text_main, TEXT_ALIGN_LEFT)
                draw.SimpleText(FormatNumber(data.score or 0) .. " Clicks", "SJail_Leaderboard_Entry", lbX + lbW - 30, yPos, colors.clicker_accent, TEXT_ALIGN_RIGHT)
                
                if i < #leaderboardData and i < 10 then
                    draw.RoundedBox(0, lbX + 20, yPos + 30, lbW - 40, 1, Color(255, 255, 255, 10))
                end
            end
        end
    end
    
    -- Particules et feux d'artifice
    centerPnl.PaintOver = function(s, w, h)
        -- Click particles
        for i = #clickParticles, 1, -1 do
            local p = clickParticles[i]
            p.y = p.y - FrameTime() * 100
            p.x = p.x + p.speedX * FrameTime()
            p.alpha = p.alpha - FrameTime() * 300
            
            if p.alpha > 0 then
                draw.SimpleText("+" .. p.amount, "SJail_Val", p.x, p.y, Color(colors.clicker_accent.r, colors.clicker_accent.g, colors.clicker_accent.b, p.alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                table.remove(clickParticles, i)
            end
        end
        
        -- Fireworks
        for i = #fireworkParticles, 1, -1 do
            local p = fireworkParticles[i]
            p.life = p.life - FrameTime()
            if p.life <= 0 then
                table.remove(fireworkParticles, i)
            else
                p.vy = p.vy + p.gravity * FrameTime()
                p.x = p.x + p.vx * FrameTime()
                p.y = p.y + p.vy * FrameTime()
                
                local alpha = (p.life / p.maxLife) * 255
                draw.RoundedBox(p.size / 2, p.x - p.size / 2, p.y - p.size / 2, p.size, p.size, Color(p.col.r, p.col.g, p.col.b, alpha))
            end
        end
    end
    
    -- Bouton cookie
    local bigBtn = vgui.Create("DButton", centerPnl)
    bigBtn:SetSize(btnSize, btnSize)
    bigBtn:SetPos(centerWidth / 2 - btnSize / 2, clickerCenterY - btnSize / 2 + 50)
    bigBtn:SetText("")
    
    bigBtn.Paint = function(s, w, h)
        coinRotation = coinRotation + FrameTime() * 10
        local scale = s:IsDown() and 0.85 or (s:IsHovered() and 1.0 or 0.9)
        local drawSize = w * scale
        
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matBigCoin)
        surface.DrawTexturedRectRotated(w / 2, h / 2, drawSize, drawSize, coinRotation)
    end
    
    bigBtn.DoClick = function()
        local gain = (1 * clickData.multiplier) * clickData.level
        clickData.count = clickData.count + gain
        clickData.currency = clickData.currency + gain
        
        net.Start("SJail:SendClick")
        net.SendToServer()
        
        if soundEnabled then
            surface.PlaySound("garrysmod/ui_click.wav")
        end
        
        local mx, my = centerPnl:ScreenToLocal(gui.MouseX(), gui.MouseY())
        SpawnClickParticle(mx, my, gain)
    end
    
    -- Boutons upgrades
    local upgradeY = clickerCenterY + btnSize / 2 + 70
    local btnGap = 5
    local sideBtnWidth = centerWidth * 0.28
    local midBtnWidth = centerWidth * 0.28
    local btnH = 50
    
    local xLeft = (centerWidth / 2) - (midBtnWidth / 2) - sideBtnWidth - (btnGap * 2)
    local xCenter = (centerWidth / 2) - (midBtnWidth / 2)
    local xRight = (centerWidth / 2) + (midBtnWidth / 2) + (btnGap * 2)
    
    -- Bouton Multiplicateur
    local multiBtn = vgui.Create("DButton", centerPnl)
    multiBtn:SetSize(sideBtnWidth, btnH)
    multiBtn:SetPos(xLeft, upgradeY)
    multiBtn:SetText("")
    
    multiBtn.Paint = function(s, w, h)
        local canAfford = clickData.currency >= clickData.costMulti
        local bgColor = canAfford and (s:IsHovered() and colors.btn_upgrade_afford or colors.btn_upgrade_bg) or colors.btn_upgrade_poor
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        draw.SimpleText("Multiplicateur (+1)", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Cout: " .. FormatNumber(clickData.costMulti), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    multiBtn.DoClick = function()
        if clickData.currency >= clickData.costMulti then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("multi")
            net.WriteUInt(clickData.costMulti, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("buttons/button14.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton Auto-Clicker
    local autoBtn = vgui.Create("DButton", centerPnl)
    autoBtn:SetSize(midBtnWidth, btnH)
    autoBtn:SetPos(xCenter, upgradeY)
    autoBtn:SetText("")
    
    autoBtn.Paint = function(s, w, h)
        local isMax = clickData.autoRate >= 20
        local canAfford = not isMax and (clickData.currency >= clickData.costAuto)
        
        local bgColor
        if isMax then
            bgColor = Color(100, 100, 100)
        elseif canAfford then
            bgColor = s:IsHovered() and colors.btn_upgrade_afford or colors.btn_upgrade_bg
        else
            bgColor = colors.btn_upgrade_poor
        end
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        
        if isMax then
            draw.SimpleText("AUTO CLICKER MAX", "SJail_Upgrade", w/2, h/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Auto-Clicker (+1/s)", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Cout: " .. FormatNumber(clickData.costAuto), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    autoBtn.DoClick = function()
        if clickData.autoRate >= 20 then return end
        
        if clickData.currency >= clickData.costAuto then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("auto")
            net.WriteUInt(clickData.costAuto, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("buttons/button14.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton Level Up / Reborn
    local rebornBtn = vgui.Create("DButton", centerPnl)
    rebornBtn:SetSize(sideBtnWidth, btnH)
    rebornBtn:SetPos(xRight, upgradeY)
    rebornBtn:SetText("")
    
    rebornBtn.Paint = function(s, w, h)
        local currentLvl = clickData.level
        local isMax = currentLvl >= 5
        local nextCost = levelCosts[currentLvl] or 0
        local canAfford = not isMax and (clickData.currency >= nextCost)
        
        local bgColor = colors.btn_upgrade_bg
        if isMax then
            bgColor = Color(100, 100, 100)
        elseif canAfford then
            bgColor = s:IsHovered() and colors.btn_levelup_bg or Color(80, 40, 160)
        else
            bgColor = colors.btn_upgrade_poor
        end
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        
        if isMax then
            draw.SimpleText("NIVEAU MAX", "SJail_Upgrade", w/2, h/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("EVOLUER NIVEAU +", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Cout: " .. FormatNumber(nextCost), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        if s:IsHovered() and not isMax then
            draw.SimpleText("Reset upgrades & score !", "SJail_Upgrade", w/2, h + 15, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    
    rebornBtn.DoClick = function()
        if clickData.level >= 5 then return end
        
        local cost = levelCosts[clickData.level]
        if clickData.currency >= cost then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("level")
            net.WriteUInt(cost, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("garrysmod/save_load1.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton mute son
    local muteBtn = vgui.Create("DButton", body)
    muteBtn:SetSize(50, 50)
    muteBtn:SetPos(scrW - 70, 20)
    muteBtn:SetText("")
    
    muteBtn.Paint = function(s, w, h)
        local bgColor = s:IsHovered() and Color(200, 200, 50, 255) or Color(20, 20, 20, 240)
        draw.RoundedBox(25, 0, 0, w, h, bgColor)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(soundEnabled and matSoundOn or matSoundOff)
        local iconSize = 24
        surface.DrawTexturedRect(w / 2 - iconSize / 2, h / 2 - iconSize / 2, iconSize, iconSize)
    end
    
    muteBtn.DoClick = function()
        soundEnabled = not soundEnabled
    end
end

-- Reception du message serveur
net.Receive("SJail:OpenJailScreen", function()
    OpenJailScreen()
end)

-- Verification automatique
hook.Add("Think", "SJail:AutoOpenScreen", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    if ply:IsJailed() and not jailScreenOpen then
        OpenJailScreen()
    end
    
    if not ply:IsJailed() and jailScreenOpen and IsValid(jailScreenPanel) then
        jailScreenOpen = false
        jailScreenPanel:Remove()
        jailScreenPanel = nil
    end
end)

-- SUNSET PERF 24/09/2026 : comme opti_sunset_playerload (cl_network.lua:69), on ne rend plus
-- le monde 3D sous l'ecran jail plein ecran quasi opaque. Pendant le fondu d'ouverture, le menu
-- Echap (panel cache) ou apres la sortie de jail, le rendu normal reprend tout seul.
hook.Add("RenderScene", "SJail:SkipWorldRender", function()
    if IsJailScreenCovering() then
        render.Clear(0, 0, 0, 255, true, true)
        return true
    end
end)

-- Gestion de la touche Escape - Cache l'ecran temporairement
hook.Add("OnPauseMenuShow", "SJail:HandleEscape", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsJailed() then return end
    
    -- Cache l'ecran jail temporairement
    if IsValid(jailScreenPanel) then
        jailScreenPanel:SetVisible(false)
    end
    
    -- Le remontre quand le menu pause se ferme
    timer.Create("SJail:CheckPauseMenu", 0.1, 0, function()
        if not IsValid(ply) or not ply:IsJailed() then
            timer.Remove("SJail:CheckPauseMenu")
            return
        end
        
        if not gui.IsGameUIVisible() then
            if IsValid(jailScreenPanel) then
                jailScreenPanel:SetVisible(true)
                jailScreenPanel:MakePopup()
            end
            timer.Remove("SJail:CheckPauseMenu")
        end
    end)
end)

-- =====================================================
-- MENU UNJAIL (!sunjail)
-- =====================================================

net.Receive("SJail:OpenUnjailMenu", function()
    net.Start("SJail:GetJailedList")
    net.SendToServer()
end)

net.Receive("SJail:SendJailedList", function()
    local jailedPlayers = net.ReadTable()
    
    local scrW, scrH = ScrW(), ScrH()
    local w, h = 600, 450
    
    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)
    
    frame.Paint = function(s, pw, ph)
        DrawBlur(s, 6)
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, 40, Color(80, 40, 40, 255))
        draw.SimpleText("LIBERATION DE JAIL - STAFF", "SJail_BigTitle", pw/2, 20, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 35, 5)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end
    
    -- Panel liste des joueurs en jail
    local listPanel = vgui.Create("DPanel", frame)
    listPanel:SetPos(10, 50)
    listPanel:SetSize(w - 20, h - 60)
    listPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        
        if #jailedPlayers == 0 then
            draw.SimpleText("Aucun joueur en jail actuellement", "SJail_Label", pw/2, ph/2, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    local scrollPanel = vgui.Create("DScrollPanel", listPanel)
    scrollPanel:SetPos(5, 5)
    scrollPanel:SetSize(listPanel:GetWide() - 10, listPanel:GetTall() - 10)
    
    local sbar = scrollPanel:GetVBar()
    sbar:SetWide(6)
    sbar.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(20, 20, 20)) end
    sbar.btnUp.Paint = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(80, 80, 80)) end
    
    for _, pData in ipairs(jailedPlayers) do
        local card = vgui.Create("DPanel", scrollPanel)
        card:Dock(TOP)
        card:DockMargin(0, 5, 0, 5)
        card:SetTall(90)
        
        card.Paint = function(s, cw, ch)
            draw.RoundedBox(6, 0, 0, cw, ch, Color(50, 35, 35, 200))
            
            -- Avatar
            -- Nom et infos
            draw.SimpleText(pData.name, "SJail_Label", 70, 10, colors.text_main, TEXT_ALIGN_LEFT)
            draw.SimpleText(pData.steamid, "SJail_Upgrade", 70, 28, colors.text_dim, TEXT_ALIGN_LEFT)
            
            -- Temps restant
            local timeStr = SJail:FormatTime(pData.timeLeft)
            draw.SimpleText("Temps restant: " .. timeStr, "SJail_Upgrade", 70, 48, colors.jail_accent, TEXT_ALIGN_LEFT)
            
            -- Raison
            local reason = pData.reason
            if #reason > 40 then reason = reason:sub(1, 37) .. "..." end
            draw.SimpleText("Raison: " .. reason, "SJail_Upgrade", 70, 65, colors.text_dim, TEXT_ALIGN_LEFT)
            
            -- Staff
            draw.SimpleText("Par: " .. pData.staff, "SJail_Upgrade", cw - 10, 10, colors.text_dim, TEXT_ALIGN_RIGHT)
        end
        
        -- Avatar du joueur
        local avatar = vgui.Create("AvatarImage", card)
        avatar:SetSize(50, 50)
        avatar:SetPos(10, 20)
        if pData.steamid64 then
            avatar:SetSteamID(pData.steamid64, 64)
        end
        
        -- Bouton liberer (positionne a droite)
        local releaseBtn = vgui.Create("DButton", card)
        releaseBtn:SetSize(100, 30)
        releaseBtn:SetPos(scrollPanel:GetWide() - 120, 30)
        releaseBtn:SetText("")
        
        releaseBtn.Paint = function(s, bw, bh)
            local col = s:IsHovered() and Color(80, 180, 80) or Color(50, 120, 50)
            draw.RoundedBox(4, 0, 0, bw, bh, col)
            draw.SimpleText("LIBERER", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        releaseBtn.DoClick = function()
            net.Start("SJail:UnjailPlayer")
            net.WriteString(pData.steamid)
            net.SendToServer()
            
            surface.PlaySound("buttons/button14.wav")
            frame:Close()
        end
    end
end)

print("[SJail] cl_hooks.lua charge")

