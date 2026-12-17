-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_admin/cl_init.lua
--[[
    SunsetEasyRP Casino - Admin Panel
    Client-side Entity File
]]--

include("shared.lua")

-- Variables locales
local CurrentMenu = "main" -- main, plinko, roulette, crash
local CurrentSubMenu = "none" -- none, history, leaderboard
local HistoryData = {}
local LeaderboardData = {}
local ScrollOffset = 0
local MaxScroll = 0
local SelectedGame = ""

-- Fonts
surface.CreateFont("SunsetAdmin_Title", {
    font = "Roboto Bold",
    size = 32,
    weight = 700,
})

surface.CreateFont("SunsetAdmin_Subtitle", {
    font = "Roboto Bold",
    size = 24,
    weight = 600,
})

surface.CreateFont("SunsetAdmin_Medium", {
    font = "Roboto",
    size = 18,
    weight = 500,
})

surface.CreateFont("SunsetAdmin_Small", {
    font = "Roboto",
    size = 14,
    weight = 400,
})

surface.CreateFont("SunsetAdmin_Tiny", {
    font = "Roboto",
    size = 12,
    weight = 400,
})

surface.CreateFont("SunsetAdmin_Button", {
    font = "Roboto Bold",
    size = 18,
    weight = 600,
})

surface.CreateFont("SunsetAdmin_Denied", {
    font = "Roboto Bold",
    size = 28,
    weight = 700,
})

surface.CreateFont("SunsetAdmin_Icon", {
    font = "Roboto Bold",
    size = 40,
    weight = 700,
})

-- Réception des données
net.Receive("SunsetAdmin_SendHistory", function()
    local game = net.ReadString()
    HistoryData = net.ReadTable()
    ScrollOffset = 0
    MaxScroll = math.max(0, #HistoryData * 40 - 350)
end)

net.Receive("SunsetAdmin_SendLeaderboard", function()
    local game = net.ReadString()
    LeaderboardData = net.ReadTable()
    ScrollOffset = 0
    MaxScroll = math.max(0, #LeaderboardData * 45 - 350)
end)

function ENT:Initialize()
    self.Buttons = {}
    self.Clicking = false
    self.LastClickTime = 0
    self.LocalMouseX = nil
    self.LocalMouseY = nil
end

function ENT:Draw()
    self:DrawModel()
    
    local ply = LocalPlayer()
    local dist = ply:GetPos():DistToSqr(self:GetPos())
    local maxDist = SunsetCasino.Config.MaxInteractDistance ^ 2
    
    if dist > maxDist * 4 then return end
    
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    local panelAng = Angle(0, ang.y, 90)
    pos = pos + ang:Forward() * 2
    
    local w = 800
    local h = 600
    local scale = 0.12
    
    cam.Start3D2D(pos, panelAng, scale)
        self.Buttons = {}
        self:DrawPanel(w, h)
    cam.End3D2D()
end

function ENT:DrawPanel(w, h)
    local ply = LocalPlayer()
    
    -- Fond principal
    draw.RoundedBox(12, -w/2, -h/2, w, h, Color(15, 20, 35, 250))
    surface.SetDrawColor(60, 80, 120, 150)
    surface.DrawOutlinedRect(-w/2, -h/2, w, h, 3)
    
    local startX = -w/2
    local startY = -h/2
    
    -- Vérifier si superadmin
    if not ply:IsSuperAdmin() then
        self:DrawAccessDenied(startX, startY, w, h)
    else
        if CurrentMenu == "main" then
            self:DrawMainMenu(startX, startY, w, h)
        else
            if CurrentSubMenu == "none" then
                self:DrawGameMenu(startX, startY, w, h)
            elseif CurrentSubMenu == "history" then
                self:DrawHistory(startX, startY, w, h)
            elseif CurrentSubMenu == "leaderboard" then
                self:DrawLeaderboard(startX, startY, w, h)
            end
        end
    end
    
    self:HandleInput(w, h)
end

function ENT:DrawAccessDenied(x, y, w, h)
    -- Icône cadenas (carré avec X)
    draw.RoundedBox(8, x + w/2 - 40, y + h/2 - 100, 80, 80, Color(180, 60, 60, 200))
    draw.SimpleText("X", "SunsetAdmin_Icon", x + w/2, y + h/2 - 60, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Texte
    draw.SimpleText("Panneau de gestion", "SunsetAdmin_Denied", x + w/2, y + h/2 + 20, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Gerant Casino", "SunsetAdmin_Subtitle", x + w/2, y + h/2 + 55, Color(180, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    draw.SimpleText("Acces reserve aux SuperAdmins", "SunsetAdmin_Small", x + w/2, y + h/2 + 100, Color(120, 120, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawMainMenu(x, y, w, h)
    -- Titre
    draw.SimpleText("PANNEAU DE GESTION", "SunsetAdmin_Title", x + w/2, y + 40, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Gerant Casino", "SunsetAdmin_Medium", x + w/2, y + 75, Color(150, 160, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Ligne de séparation
    surface.SetDrawColor(60, 80, 120)
    surface.DrawRect(x + 50, y + 100, w - 100, 2)
    
    -- Boutons des jeux
    local games = {
        {id = "Plinko", name = "PLINKO", icon = "O", color = Color(80, 180, 120)},
        {id = "Roulette", name = "ROULETTE", icon = "R", color = Color(180, 60, 80)},
        {id = "Crash", name = "CRASH", icon = "C", color = Color(200, 150, 50)}
    }
    
    local btnW = 200
    local btnH = 120
    local btnSpacing = 40
    local totalWidth = #games * btnW + (#games - 1) * btnSpacing
    local startBtnX = x + (w - totalWidth) / 2
    local btnY = y + 180
    
    for i, game in ipairs(games) do
        local btnX = startBtnX + (i - 1) * (btnW + btnSpacing)
        local isHovered = self:IsButtonHovered(btnX, btnY, btnW, btnH)
        
        local bgColor = isHovered and Color(game.color.r + 30, game.color.g + 30, game.color.b + 30) or game.color
        draw.RoundedBox(10, btnX, btnY, btnW, btnH, bgColor)
        
        draw.SimpleText(game.icon, "SunsetAdmin_Icon", btnX + btnW/2, btnY + 45, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(game.name, "SunsetAdmin_Button", btnX + btnW/2, btnY + 90, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        self:RegisterButton("game_" .. game.id, btnX, btnY, btnW, btnH)
    end
    
    -- Info
    draw.SimpleText("Selectionnez un jeu pour voir les statistiques", "SunsetAdmin_Small", x + w/2, y + h - 50, Color(100, 110, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawGameMenu(x, y, w, h)
    -- Titre
    draw.SimpleText("STATISTIQUES - " .. string.upper(CurrentMenu), "SunsetAdmin_Title", x + w/2, y + 40, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Ligne de séparation
    surface.SetDrawColor(60, 80, 120)
    surface.DrawRect(x + 50, y + 80, w - 100, 2)
    
    -- Boutons
    local btnW = 300
    local btnH = 80
    local btnX = x + (w - btnW) / 2
    
    -- Bouton Historique
    local histY = y + 150
    local isHistHovered = self:IsButtonHovered(btnX, histY, btnW, btnH)
    draw.RoundedBox(8, btnX, histY, btnW, btnH, isHistHovered and Color(70, 100, 150) or Color(50, 70, 110))
    draw.SimpleText("Historique des gains", "SunsetAdmin_Button", btnX + btnW/2, histY + btnH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("history", btnX, histY, btnW, btnH)
    
    -- Bouton Leaderboard
    local lbY = y + 260
    local isLbHovered = self:IsButtonHovered(btnX, lbY, btnW, btnH)
    draw.RoundedBox(8, btnX, lbY, btnW, btnH, isLbHovered and Color(150, 130, 50) or Color(120, 100, 40))
    draw.SimpleText("Top gains (session)", "SunsetAdmin_Button", btnX + btnW/2, lbY + btnH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("leaderboard", btnX, lbY, btnW, btnH)
    
    -- Bouton Retour
    self:DrawBackButton(x, y, w, h)
end

function ENT:DrawHistory(x, y, w, h)
    -- Titre
    draw.SimpleText("HISTORIQUE - " .. string.upper(CurrentMenu), "SunsetAdmin_Subtitle", x + w/2, y + 30, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Zone de contenu
    local contentX = x + 20
    local contentY = y + 70
    local contentW = w - 40
    local contentH = h - 150
    
    draw.RoundedBox(8, contentX, contentY, contentW, contentH, Color(25, 35, 55))
    
    -- En-têtes
    local headerY = contentY + 12
    draw.SimpleText("Joueur", "SunsetAdmin_Small", contentX + 15, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("SteamID", "SunsetAdmin_Small", contentX + 140, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Gain", "SunsetAdmin_Small", contentX + 340, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Multi", "SunsetAdmin_Small", contentX + 440, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Mise", "SunsetAdmin_Small", contentX + 520, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Heure", "SunsetAdmin_Small", contentX + 620, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    
    surface.SetDrawColor(60, 80, 120)
    surface.DrawRect(contentX + 10, headerY + 12, contentW - 20, 1)
    
    -- Liste avec scroll (sans ScissorRect - on dessine seulement ce qui est visible)
    local listY = contentY + 35
    local listH = contentH - 45
    local itemH = 40
    local maxVisible = math.floor(listH / itemH)
    local startIndex = math.floor(ScrollOffset / itemH) + 1
    
    for i = startIndex, math.min(startIndex + maxVisible + 1, #HistoryData) do
        local entry = HistoryData[i]
        if not entry then break end
        
        local entryY = listY + (i - startIndex) * itemH - (ScrollOffset % itemH)
        
        -- Ne pas dessiner si hors zone
        if entryY >= listY - itemH and entryY <= listY + listH then
            -- Fond alterné
            if i % 2 == 0 then
                draw.RoundedBox(4, contentX + 5, entryY, contentW - 25, itemH - 4, Color(35, 45, 65))
            end
            
            local textY = entryY + itemH/2 - 2
            
            -- Nom
            local displayName = string.sub(entry.name or "???", 1, 10)
            draw.SimpleText(displayName, "SunsetAdmin_Small", contentX + 15, textY, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- SteamID (cliquable)
            local steamidText = entry.steamid or "???"
            local isHovered = self:IsButtonHovered(contentX + 140, entryY, 180, itemH)
            local steamColor = isHovered and Color(100, 180, 255) or Color(80, 150, 220)
            draw.SimpleText(steamidText, "SunsetAdmin_Tiny", contentX + 140, textY, steamColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            self:RegisterButton("steamid_" .. i, contentX + 140, entryY, 180, itemH)
            
            -- Gain
            local gainColor = (entry.amount or 0) > (entry.betAmount or 0) and Color(100, 200, 120) or Color(200, 100, 100)
            draw.SimpleText("$" .. string.Comma(entry.amount or 0), "SunsetAdmin_Small", contentX + 340, textY, gainColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Multiplicateur
            draw.SimpleText("x" .. (entry.multiplier or 1), "SunsetAdmin_Small", contentX + 440, textY, Color(255, 200, 80), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Mise
            draw.SimpleText("$" .. string.Comma(entry.betAmount or 0), "SunsetAdmin_Small", contentX + 520, textY, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Heure
            local timeStr = entry.time and os.date("%H:%M:%S", entry.time) or "??:??:??"
            draw.SimpleText(timeStr, "SunsetAdmin_Tiny", contentX + 620, textY, Color(120, 130, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Scrollbar
    if MaxScroll > 0 then
        local scrollTrackH = listH
        local scrollBarH = math.max(30, scrollTrackH * (scrollTrackH / (scrollTrackH + MaxScroll)))
        local scrollBarY = listY + (ScrollOffset / MaxScroll) * (scrollTrackH - scrollBarH)
        
        draw.RoundedBox(4, contentX + contentW - 15, listY, 8, scrollTrackH, Color(40, 50, 70))
        draw.RoundedBox(4, contentX + contentW - 15, scrollBarY, 8, scrollBarH, Color(80, 100, 140))
    end
    
    -- Info
    draw.SimpleText(#HistoryData .. " entrees - Scroll avec molette", "SunsetAdmin_Tiny", x + w/2, y + h - 70, Color(100, 110, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Bouton Retour
    self:DrawBackButton(x, y, w, h)
end

function ENT:DrawLeaderboard(x, y, w, h)
    -- Titre
    draw.SimpleText("TOP GAINS - " .. string.upper(CurrentMenu), "SunsetAdmin_Subtitle", x + w/2, y + 30, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Zone de contenu
    local contentX = x + 20
    local contentY = y + 70
    local contentW = w - 40
    local contentH = h - 150
    
    draw.RoundedBox(8, contentX, contentY, contentW, contentH, Color(25, 35, 55))
    
    -- En-têtes
    local headerY = contentY + 12
    draw.SimpleText("#", "SunsetAdmin_Small", contentX + 15, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Joueur", "SunsetAdmin_Small", contentX + 45, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("SteamID", "SunsetAdmin_Small", contentX + 160, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Total gagne", "SunsetAdmin_Small", contentX + 360, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Total mise", "SunsetAdmin_Small", contentX + 480, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Profit", "SunsetAdmin_Small", contentX + 600, headerY, Color(150, 160, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    
    surface.SetDrawColor(60, 80, 120)
    surface.DrawRect(contentX + 10, headerY + 12, contentW - 20, 1)
    
    -- Liste avec scroll
    local listY = contentY + 35
    local listH = contentH - 45
    local itemH = 45
    local maxVisible = math.floor(listH / itemH)
    local startIndex = math.floor(ScrollOffset / itemH) + 1
    
    for i = startIndex, math.min(startIndex + maxVisible + 1, #LeaderboardData) do
        local entry = LeaderboardData[i]
        if not entry then break end
        
        local entryY = listY + (i - startIndex) * itemH - (ScrollOffset % itemH)
        
        if entryY >= listY - itemH and entryY <= listY + listH then
            -- Fond avec couleur pour top 3
            local bgColor = Color(35, 45, 65)
            if i == 1 then bgColor = Color(80, 70, 30)
            elseif i == 2 then bgColor = Color(50, 55, 60)
            elseif i == 3 then bgColor = Color(60, 45, 35) end
            
            draw.RoundedBox(4, contentX + 5, entryY, contentW - 25, itemH - 4, bgColor)
            
            local textY = entryY + itemH/2 - 2
            
            -- Rang
            local rankColor = Color(255, 255, 255)
            if i == 1 then rankColor = Color(255, 215, 0)
            elseif i == 2 then rankColor = Color(192, 192, 192)
            elseif i == 3 then rankColor = Color(205, 127, 50) end
            draw.SimpleText("#" .. i, "SunsetAdmin_Small", contentX + 15, textY, rankColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Nom
            local displayName = string.sub(entry.name or "???", 1, 10)
            draw.SimpleText(displayName, "SunsetAdmin_Small", contentX + 45, textY, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- SteamID (cliquable)
            local isHovered = self:IsButtonHovered(contentX + 160, entryY, 180, itemH)
            local steamColor = isHovered and Color(100, 180, 255) or Color(80, 150, 220)
            draw.SimpleText(entry.steamid or "???", "SunsetAdmin_Tiny", contentX + 160, textY, steamColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            self:RegisterButton("lb_steamid_" .. i, contentX + 160, entryY, 180, itemH)
            
            -- Total gagné
            draw.SimpleText("$" .. string.Comma(entry.totalWon or 0), "SunsetAdmin_Small", contentX + 360, textY, Color(100, 200, 120), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Total misé
            draw.SimpleText("$" .. string.Comma(entry.totalBet or 0), "SunsetAdmin_Small", contentX + 480, textY, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Profit
            local profit = (entry.totalWon or 0) - (entry.totalBet or 0)
            local profitColor = profit >= 0 and Color(100, 200, 120) or Color(200, 100, 100)
            local profitStr = profit >= 0 and "+$" .. string.Comma(profit) or "-$" .. string.Comma(math.abs(profit))
            draw.SimpleText(profitStr, "SunsetAdmin_Small", contentX + 600, textY, profitColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Scrollbar
    if MaxScroll > 0 then
        local scrollTrackH = listH
        local scrollBarH = math.max(30, scrollTrackH * (scrollTrackH / (scrollTrackH + MaxScroll)))
        local scrollBarY = listY + (ScrollOffset / MaxScroll) * (scrollTrackH - scrollBarH)
        
        draw.RoundedBox(4, contentX + contentW - 15, listY, 8, scrollTrackH, Color(40, 50, 70))
        draw.RoundedBox(4, contentX + contentW - 15, scrollBarY, 8, scrollBarH, Color(80, 100, 140))
    end
    
    -- Info
    draw.SimpleText(#LeaderboardData .. " joueurs - Scroll avec molette", "SunsetAdmin_Tiny", x + w/2, y + h - 70, Color(100, 110, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Bouton Retour
    self:DrawBackButton(x, y, w, h)
end

function ENT:DrawBackButton(x, y, w, h)
    local btnW = 200
    local btnH = 40
    local btnX = x + (w - btnW) / 2
    local btnY = y + h - 55
    
    local isHovered = self:IsButtonHovered(btnX, btnY, btnW, btnH)
    draw.RoundedBox(6, btnX, btnY, btnW, btnH, isHovered and Color(100, 70, 70) or Color(80, 50, 50))
    draw.SimpleText("<- Retour", "SunsetAdmin_Button", btnX + btnW/2, btnY + btnH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("back", btnX, btnY, btnW, btnH)
end

function ENT:RegisterButton(id, x, y, w, h)
    self.Buttons[id] = {x = x, y = y, w = w, h = h}
end

function ENT:IsButtonHovered(bx, by, bw, bh)
    if not self.LocalMouseX or not self.LocalMouseY then return false end
    
    return self.LocalMouseX >= bx and self.LocalMouseX <= bx + bw and
           self.LocalMouseY >= by and self.LocalMouseY <= by + bh
end

function ENT:HandleInput(panelW, panelH)
    local ply = LocalPlayer()
    local eyePos = ply:EyePos()
    local eyeNormal = ply:GetAimVector()
    
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    local panelAng = Angle(0, ang.y, 90)
    pos = pos + ang:Forward() * 2
    
    local scale = 0.12
    
    local planeNormal = panelAng:Up()
    local denom = planeNormal:Dot(eyeNormal)
    
    if math.abs(denom) > 0.0001 then
        local t = (pos - eyePos):Dot(planeNormal) / denom
        
        if t > 0 and t < SunsetCasino.Config.MaxInteractDistance then
            local hitPos = eyePos + eyeNormal * t
            local localPos = WorldToLocal(hitPos, Angle(0,0,0), pos, panelAng)
            
            self.LocalMouseX = localPos.x / scale
            self.LocalMouseY = -localPos.y / scale
            
            if self.LocalMouseX >= -panelW/2 and self.LocalMouseX <= panelW/2 and
               self.LocalMouseY >= -panelH/2 and self.LocalMouseY <= panelH/2 then
                
                surface.SetDrawColor(255, 255, 255, 200)
                draw.RoundedBox(3, self.LocalMouseX - 4, self.LocalMouseY - 4, 8, 8, Color(255, 255, 255, 200))
                
                if input.IsMouseDown(MOUSE_LEFT) then
                    if not self.Clicking and CurTime() - self.LastClickTime > 0.15 then
                        self.Clicking = true
                        self.LastClickTime = CurTime()
                        self:OnClick()
                    end
                else
                    self.Clicking = false
                end
            else
                self.LocalMouseX = nil
                self.LocalMouseY = nil
            end
        else
            self.LocalMouseX = nil
            self.LocalMouseY = nil
        end
    end
end

function ENT:OnClick()
    local ply = LocalPlayer()
    if not ply:IsSuperAdmin() then return end
    
    -- Boutons de jeux (menu principal)
    for _, game in ipairs({"Plinko", "Roulette", "Crash"}) do
        local btn = self.Buttons["game_" .. game]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            CurrentMenu = game
            CurrentSubMenu = "none"
            SelectedGame = game
            surface.PlaySound("buttons/button14.wav")
            return
        end
    end
    
    -- Bouton Historique
    local histBtn = self.Buttons["history"]
    if histBtn and self:IsButtonHovered(histBtn.x, histBtn.y, histBtn.w, histBtn.h) then
        CurrentSubMenu = "history"
        ScrollOffset = 0
        HistoryData = {} -- Reset
        self:RequestData("history", CurrentMenu)
        surface.PlaySound("buttons/button14.wav")
        return
    end
    
    -- Bouton Leaderboard
    local lbBtn = self.Buttons["leaderboard"]
    if lbBtn and self:IsButtonHovered(lbBtn.x, lbBtn.y, lbBtn.w, lbBtn.h) then
        CurrentSubMenu = "leaderboard"
        ScrollOffset = 0
        LeaderboardData = {} -- Reset
        self:RequestData("leaderboard", CurrentMenu)
        surface.PlaySound("buttons/button14.wav")
        return
    end
    
    -- Bouton Retour
    local backBtn = self.Buttons["back"]
    if backBtn and self:IsButtonHovered(backBtn.x, backBtn.y, backBtn.w, backBtn.h) then
        if CurrentSubMenu ~= "none" then
            CurrentSubMenu = "none"
        else
            CurrentMenu = "main"
        end
        ScrollOffset = 0
        surface.PlaySound("buttons/button15.wav")
        return
    end
    
    -- Clic sur SteamID (copier dans le presse-papier)
    for id, btn in pairs(self.Buttons) do
        if string.StartWith(id, "steamid_") or string.StartWith(id, "lb_steamid_") then
            if self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
                local index = tonumber(string.match(id, "%d+"))
                local data = string.StartWith(id, "lb_") and LeaderboardData or HistoryData
                if data[index] and data[index].steamid then
                    SetClipboardText(data[index].steamid)
                    surface.PlaySound("buttons/button9.wav")
                    chat.AddText(Color(100, 200, 120), "[Casino Admin] ", Color(255, 255, 255), "SteamID copie: " .. data[index].steamid)
                end
                return
            end
        end
    end
end

function ENT:RequestData(dataType, game)
    net.Start("SunsetAdmin_RequestData")
    net.WriteString(dataType)
    net.WriteString(game)
    net.SendToServer()
end

-- Gestion du scroll avec la molette
-- SUNSET PERF 30/10/2026 : appele a chaque image chez tous les joueurs ; la trace de visee
-- (GetEyeTrace : table + vecteurs, 0,1 ms/image et 97 Ko/s de dechets au rapport client du
-- 28/10) etait faite avant de regarder la molette. Molette d'abord : meme resultat.
hook.Add("InputMouseApply", "SunsetAdmin_Scroll", function(cmd, x, y, ang)
    local wheel = cmd:GetMouseWheel()
    if wheel == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local tr = ply:GetEyeTrace()
    if not IsValid(tr.Entity) or tr.Entity:GetClass() ~= "sunseteasyrp_admin" then return end

    ScrollOffset = math.Clamp(ScrollOffset - wheel * 40, 0, MaxScroll)
end)

