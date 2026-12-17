-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_roulette/cl_init.lua
--[[
    SunsetEasyRP Casino - Roulette
    Client-side Entity File - Style Stake Amélioré v4
]]--

include("shared.lua")

-- Variables locales
local Bets = {}
local TotalBets = {}
local History = {}
local Leaderboard = {}
local SelectedChip = 100
local LastResult = nil
local LastResultTime = 0

-- Ordre des numéros sur la roue européenne
local WHEEL_ORDER = {0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26}

-- Couleurs des jetons (plus foncées/pastel)
local CHIP_COLORS = {
    [100] = Color(140, 140, 150),     -- Gris foncé pastel
    [1000] = Color(190, 150, 50),     -- Jaune foncé pastel
    [10000] = Color(120, 70, 160),    -- Violet foncé pastel
}

-- Labels des jetons
local CHIP_LABELS = {
    [100] = "100",
    [1000] = "1K",
    [10000] = "10K",
}

-- Couleurs de la roulette (style Stake foncé)
local ROULETTE_RED = Color(180, 45, 60)
local ROULETTE_BLACK = Color(40, 45, 55)
local ROULETTE_GREEN = Color(45, 140, 70)

-- Fonts
surface.CreateFont("SunsetRoulette_Title", {
    font = "Roboto Bold",
    size = 22,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_Large", {
    font = "Roboto Bold",
    size = 48,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_Medium", {
    font = "Roboto",
    size = 16,
    weight = 500,
})

surface.CreateFont("SunsetRoulette_Small", {
    font = "Roboto",
    size = 13,
    weight = 400,
})

surface.CreateFont("SunsetRoulette_Tiny", {
    font = "Roboto",
    size = 11,
    weight = 400,
})

surface.CreateFont("SunsetRoulette_Number", {
    font = "Roboto Bold",
    size = 17,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_NumberSmall", {
    font = "Roboto Bold",
    size = 15,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_Chip", {
    font = "Roboto Bold",
    size = 10,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_ChipBet", {
    font = "Roboto Bold",
    size = 9,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_WheelNumber", {
    font = "Roboto Bold",
    size = 12,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_Result", {
    font = "Roboto Bold",
    size = 36,
    weight = 700,
})

surface.CreateFont("SunsetRoulette_BetLabel", {
    font = "Roboto",
    size = 13,
    weight = 500,
})

surface.CreateFont("SunsetRoulette_LeaderboardName", {
    font = "Roboto",
    size = 12,
    weight = 400,
})

surface.CreateFont("SunsetRoulette_HistoryNum", {
    font = "Roboto Bold",
    size = 14,
    weight = 700,
})

-- Réception des données
net.Receive("SunsetRoulette_UpdateBets", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        Bets[ent:EntIndex()] = net.ReadTable()
        TotalBets[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetRoulette_UpdateHistory", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        History[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetRoulette_UpdateLeaderboard", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        Leaderboard[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetRoulette_SpinResult", function()
    local ent = net.ReadEntity()
    local number = net.ReadInt(8)
    local color = net.ReadString()
    
    if IsValid(ent) then
        LastResult = {number = number, color = color, ent = ent}
        LastResultTime = CurTime()
    end
end)

net.Receive("SunsetRoulette_Notification", function()
    local message = net.ReadString()
    local notifType = net.ReadString()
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
    
    local w = SunsetCasino.Config.PanelWidth
    local h = SunsetCasino.Config.PanelHeight
    local scale = 0.13
    
    cam.Start3D2D(pos, panelAng, scale)
        self.Buttons = {}
        self:DrawPanel(w, h)
    cam.End3D2D()
end

-- SUNSET PERF 24/09/2026 : RENDERGROUP_BOTH sans DrawTranslucent -> le DrawTranslucent de
-- base_anim rappelait Draw() et tout le panneau 3D2D etait dessine 2 fois par frame.
function ENT:DrawTranslucent()
end

function ENT:DrawPanel(w, h)
    local colors = SunsetCasino.Config.Colors
    local state = self:GetGameState()
    
    -- Fond principal style Stake (bleu foncé)
    draw.RoundedBox(12, -w/2, -h/2, w, h, Color(20, 28, 45, 250))
    surface.SetDrawColor(40, 55, 75, 150)
    surface.DrawOutlinedRect(-w/2, -h/2, w, h, 2)
    
    local startX = -w/2
    local startY = -h/2
    
    -- Layout: Sidebar 24% (augmentée de 50%)
    local leftWidth = w * 0.24
    local rightWidth = w * 0.76
    
    -- Section gauche - Contrôles + Leaderboard
    self:DrawControlPanel(startX + 8, startY + 8, leftWidth - 12, h - 16, colors, state)
    
    -- Section droite - Roue + Grille + Historique
    self:DrawGamePanel(startX + leftWidth, startY + 8, rightWidth - 12, h - 16, colors, state)
    
    -- Gestion des clics
    self:HandleInput(w, h)
end

function ENT:DrawControlPanel(x, y, w, h, colors, state)
    local ply = LocalPlayer()
    local steamid = ply:SteamID()
    local myTotal = TotalBets[self:EntIndex()] and TotalBets[self:EntIndex()][steamid] or 0
    
    -- Panneau de contrôle (hauteur fixe plus grande)
    local controlPanelH = 220
    draw.RoundedBox(10, x, y, w, controlPanelH, Color(28, 38, 58, 255))
    
    -- Titre "Valeur du jeton" centré
    draw.SimpleText("Valeur du jeton", "SunsetRoulette_Small", x + w/2, y + 14, Color(140, 150, 170), TEXT_ALIGN_CENTER)
    
    -- Sélection des jetons centrés
    local chipY = y + 32
    local chipSize = 40
    local chips = {100, 1000, 10000}
    local chipLabels = {"100", "1K", "10K"}
    local totalChipsWidth = 3 * chipSize + 2 * 8
    local chipStartX = x + (w - totalChipsWidth) / 2
    
    for i, chipVal in ipairs(chips) do
        local chipX = chipStartX + (i-1) * (chipSize + 8)
        local isSelected = SelectedChip == chipVal
        local isHovered = self:IsButtonHovered(chipX, chipY, chipSize, chipSize)
        
        -- Bordure de sélection
        if isSelected then
            draw.RoundedBox(chipSize/2 + 2, chipX - 2, chipY - 2, chipSize + 4, chipSize + 4, Color(80, 160, 100))
        end
        
        -- Jeton
        local chipColor = CHIP_COLORS[chipVal]
        self:DrawChipButton(chipX, chipY, chipSize, chipColor, chipLabels[i], isHovered)
        self:RegisterButton("chip_" .. i, chipX, chipY, chipSize, chipSize)
    end
    
    -- Montant total
    local totalY = chipY + chipSize + 12
    draw.SimpleText("Mise totale", "SunsetRoulette_Small", x + w/2, totalY, Color(140, 150, 170), TEXT_ALIGN_CENTER)
    
    draw.RoundedBox(6, x + 10, totalY + 16, w - 20, 32, Color(35, 45, 65, 255))
    draw.SimpleText("$" .. string.Comma(myTotal), "SunsetRoulette_Medium", x + w/2, totalY + 32, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- État / Timer
    local playY = totalY + 54
    local playH = 36
    
    local playColor, playText
    if state == ROULETTE_STATE_BETTING then
        local endTime = self:GetStateEndTime()
        if endTime > 0 then
            local timeLeft = math.max(0, endTime - CurTime())
            playText = string.format("%.0fs", timeLeft)
            playColor = timeLeft < 5 and Color(180, 70, 70) or Color(60, 130, 85)
        else
            playText = "En attente..."
            playColor = Color(60, 130, 85)
        end
    elseif state == ROULETTE_STATE_SPINNING then
        playText = "Rotation..."
        playColor = Color(170, 130, 50)
    else
        playText = "Resultat!"
        playColor = Color(60, 130, 85)
    end
    
    draw.RoundedBox(6, x + 10, playY, w - 20, playH, playColor)
    draw.SimpleText(playText, "SunsetRoulette_Title", x + w/2, playY + playH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Bouton Effacer
    local clearY = playY + playH + 8
    local isClearHovered = self:IsButtonHovered(x + 10, clearY, w - 20, 30)
    draw.RoundedBox(6, x + 10, clearY, w - 20, 30, isClearHovered and Color(70, 80, 100) or Color(50, 60, 80))
    draw.SimpleText("Effacer", "SunsetRoulette_Small", x + w/2, clearY + 15, Color(180, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("clear", x + 10, clearY, w - 20, 30)
    
    -- Panneau Leaderboard bien en dessous avec espacement
    local lbPanelY = y + controlPanelH + 12
    local lbPanelH = h - controlPanelH - 20
    draw.RoundedBox(10, x, lbPanelY, w, lbPanelH, Color(28, 38, 58, 255))
    
    draw.SimpleText("GAGNANTS", "SunsetRoulette_Small", x + w/2, lbPanelY + 12, Color(140, 150, 170), TEXT_ALIGN_CENTER)
    
    local entLeaderboard = Leaderboard[self:EntIndex()] or {}
    local lbY = lbPanelY + 30
    
    for i, entry in ipairs(entLeaderboard) do
        if i > 8 then break end
        if lbY + 22 > lbPanelY + lbPanelH - 5 then break end
        
        if i % 2 == 0 then
            draw.RoundedBox(3, x + 5, lbY, w - 10, 22, Color(0, 0, 0, 30))
        end
        
        local name = string.sub(entry.name or "???", 1, 8)
        draw.SimpleText(name, "SunsetRoulette_LeaderboardName", x + 8, lbY + 11, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        local multiColor = (entry.multiplier or 1) >= 10 and Color(120, 200, 140) or Color(200, 180, 80)
        draw.SimpleText("x" .. (entry.multiplier or 1), "SunsetRoulette_LeaderboardName", x + w - 55, lbY + 11, multiColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("$" .. self:FormatMoney(entry.amount or 0), "SunsetRoulette_LeaderboardName", x + w - 8, lbY + 11, Color(120, 200, 140), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        lbY = lbY + 24
    end
end

function ENT:FormatMoney(amount)
    if amount >= 1000000 then
        return string.format("%.1fM", amount / 1000000)
    elseif amount >= 1000 then
        return string.format("%.0fK", amount / 1000)
    end
    return tostring(amount)
end

function ENT:DrawChipButton(x, y, size, color, label, isHovered)
    local radius = size / 2
    local cx = x + radius
    local cy = y + radius
    
    -- Ombre
    draw.NoTexture()
    surface.SetDrawColor(0, 0, 0, 60)
    local shadowVerts = {}
    for i = 0, 360, 15 do
        table.insert(shadowVerts, {
            x = cx + 2 + math.cos(math.rad(i)) * radius,
            y = cy + 2 + math.sin(math.rad(i)) * radius
        })
    end
    surface.DrawPoly(shadowVerts)
    
    -- Jeton principal
    local chipCol = isHovered and Color(color.r + 20, color.g + 20, color.b + 20) or color
    surface.SetDrawColor(chipCol)
    local verts = {}
    for i = 0, 360, 15 do
        table.insert(verts, {
            x = cx + math.cos(math.rad(i)) * radius,
            y = cy + math.sin(math.rad(i)) * radius
        })
    end
    surface.DrawPoly(verts)
    
    -- Cercle intérieur
    surface.SetDrawColor(color.r - 20, color.g - 20, color.b - 20)
    local innerVerts = {}
    for i = 0, 360, 15 do
        table.insert(innerVerts, {
            x = cx + math.cos(math.rad(i)) * (radius * 0.6),
            y = cy + math.sin(math.rad(i)) * (radius * 0.6)
        })
    end
    surface.DrawPoly(innerVerts)
    
    -- Texte en NOIR
    draw.SimpleText(label, "SunsetRoulette_Chip", cx, cy, Color(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawGamePanel(x, y, w, h, colors, state)
    local ply = LocalPlayer()
    local steamid = ply:SteamID()
    local myBets = Bets[self:EntIndex()] and Bets[self:EntIndex()][steamid] or {}
    
    -- Roue au centre en haut
    local wheelSize = 260
    local wheelX = x + w/2 + 20
    local wheelY = y + wheelSize/2 + 25
    
    self:DrawRouletteWheel(wheelX, wheelY, wheelSize/2, colors, state)
    
    -- Résultat à GAUCHE de la roue
    if state == ROULETTE_STATE_RESULT then
        local winNum = self:GetWinningNumber()
        local winColor = GetRouletteColor(winNum)
        
        local resultBgColor
        if winColor == "red" then
            resultBgColor = ROULETTE_RED
        elseif winColor == "black" then
            resultBgColor = ROULETTE_BLACK
        else
            resultBgColor = ROULETTE_GREEN
        end
        
        local resultX = wheelX - wheelSize/2 - 85
        local resultY = wheelY - 28
        
        draw.RoundedBox(8, resultX, resultY, 56, 56, resultBgColor)
        draw.SimpleText(tostring(winNum), "SunsetRoulette_Result", resultX + 28, resultY + 28, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Grille de paris en dessous de la roue
    local gridY = y + wheelSize + 45
    local gridH = h - wheelSize - 110
    
    self:DrawBettingGrid(x + 5, gridY, w - 10, gridH, colors, state, myBets)
    
    -- Historique en bas
    self:DrawHistory(x + 5, y + h - 52, w - 10, 48, colors)
end

function ENT:DrawBettingGrid(x, y, w, h, colors, state, myBets)
    -- Configuration de la grille
    local totalAvailableW = w - 10
    local numW = math.floor((totalAvailableW - 13 * 2) / 14)
    local numH = 38
    local spacing = 2
    
    -- Centrer la grille
    local gridTotalW = numW * 14 + spacing * 13
    local gridStartX = x + (w - gridTotalW) / 2
    
    -- Le 0 vert à gauche
    local zeroX = gridStartX
    local zeroY = y
    local zeroW = numW
    local zeroH = numH * 3 + spacing * 2
    
    local isZeroHovered = self:IsButtonHovered(zeroX, zeroY, zeroW, zeroH)
    local zeroColor = isZeroHovered and Color(55, 160, 85) or ROULETTE_GREEN
    
    draw.RoundedBox(3, zeroX, zeroY, zeroW, zeroH, zeroColor)
    draw.SimpleText("0", "SunsetRoulette_Number", zeroX + zeroW/2, zeroY + zeroH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("num_0", zeroX, zeroY, zeroW, zeroH)
    
    local zeroBet = self:GetBetAmount(myBets, ROULETTE_BET_NUMBER, 0)
    if zeroBet > 0 then
        self:DrawBetChip(zeroX + zeroW/2, zeroY + 18, zeroBet)
    end
    
    -- Grille 12x3 des numéros
    local numGridStartX = zeroX + zeroW + spacing
    
    for row = 0, 2 do
        for col = 0, 11 do
            local num = (col + 1) * 3 - row
            local numX = numGridStartX + col * (numW + spacing)
            local numY = zeroY + row * (numH + spacing)
            
            local numColor = GetRouletteColor(num)
            local bgColor
            if numColor == "red" then
                bgColor = ROULETTE_RED
            else
                bgColor = ROULETTE_BLACK
            end
            
            local isHovered = self:IsButtonHovered(numX, numY, numW, numH)
            if isHovered then
                bgColor = Color(bgColor.r + 25, bgColor.g + 25, bgColor.b + 25)
            end
            
            draw.RoundedBox(2, numX, numY, numW, numH, bgColor)
            draw.SimpleText(tostring(num), "SunsetRoulette_NumberSmall", numX + numW/2, numY + numH/2, 
                Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            self:RegisterButton("num_" .. num, numX, numY, numW, numH)
            
            local numBet = self:GetBetAmount(myBets, ROULETTE_BET_NUMBER, num)
            if numBet > 0 then
                self:DrawBetChip(numX + numW/2, numY + numH/2, numBet)
            end
        end
    end
    
    -- Colonnes 2:1 à droite
    local colX = numGridStartX + 12 * (numW + spacing)
    for row = 0, 2 do
        local colY = zeroY + row * (numH + spacing)
        local isHovered = self:IsButtonHovered(colX, colY, numW, numH)
        local colColor = isHovered and Color(55, 65, 85) or Color(40, 48, 65)
        
        draw.RoundedBox(2, colX, colY, numW, numH, colColor)
        draw.SimpleText("2:1", "SunsetRoulette_BetLabel", colX + numW/2, colY + numH/2, Color(160, 165, 175), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        local betType = ROULETTE_BET_COL1 + (2 - row)
        self:RegisterButton("col_" .. (3 - row), colX, colY, numW, numH)
        
        local colBet = self:GetBetAmount(myBets, betType, 0)
        if colBet > 0 then
            self:DrawBetChip(colX + numW/2, colY + numH/2, colBet)
        end
    end
    
    -- Largeur des douzaines/paris = zone des 12 numéros
    local dozTotalW = 12 * (numW + spacing) - spacing
    local dozStartX = numGridStartX
    
    -- Douzaines - HAUTEUR AUGMENTÉE
    local dozY = zeroY + 3 * (numH + spacing) + 5
    local dozW = dozTotalW / 3
    local dozH = 36  -- Augmenté de 28 à 36
    
    local dozLabels = {"1 a 12", "13 a 24", "25 a 36"}
    local dozBets = {ROULETTE_BET_FIRST12, ROULETTE_BET_SECOND12, ROULETTE_BET_THIRD12}
    
    for i = 1, 3 do
        local dozX = dozStartX + (i-1) * dozW
        local isHovered = self:IsButtonHovered(dozX, dozY, dozW - 2, dozH)
        local dozColor = isHovered and Color(55, 65, 85) or Color(40, 48, 65)
        
        draw.RoundedBox(3, dozX, dozY, dozW - 2, dozH, dozColor)
        draw.SimpleText(dozLabels[i], "SunsetRoulette_BetLabel", dozX + (dozW - 2)/2, dozY + dozH/2, Color(160, 165, 175), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        self:RegisterButton("doz_" .. i, dozX, dozY, dozW - 2, dozH)
        
        local dozBet = self:GetBetAmount(myBets, dozBets[i], 0)
        if dozBet > 0 then
            self:DrawBetChip(dozX + (dozW - 2)/2, dozY + dozH/2, dozBet)
        end
    end
    
    -- Paris simples - HAUTEUR AUGMENTÉE
    local simpleY = dozY + dozH + 5
    local simpleW = dozTotalW / 6
    local simpleH = 36  -- Augmenté de 28 à 36
    
    local simpleLabels = {"1 a 18", "Pair", "Rouge", "Noir", "Impair", "19 a 36"}
    local simpleBets = {ROULETTE_BET_LOW, ROULETTE_BET_EVEN, ROULETTE_BET_RED, ROULETTE_BET_BLACK, ROULETTE_BET_ODD, ROULETTE_BET_HIGH}
    
    for i = 1, 6 do
        local simpleX = dozStartX + (i-1) * simpleW
        local isHovered = self:IsButtonHovered(simpleX, simpleY, simpleW - 2, simpleH)
        
        local btnColor
        if i == 3 then -- Rouge
            btnColor = isHovered and Color(200, 65, 80) or ROULETTE_RED
        elseif i == 4 then -- Noir
            btnColor = isHovered and Color(60, 65, 75) or ROULETTE_BLACK
        else
            btnColor = isHovered and Color(55, 65, 85) or Color(40, 48, 65)
        end
        
        draw.RoundedBox(3, simpleX, simpleY, simpleW - 2, simpleH, btnColor)
        
        draw.SimpleText(simpleLabels[i], "SunsetRoulette_BetLabel", simpleX + (simpleW - 2)/2, simpleY + simpleH/2, 
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        self:RegisterButton("simple_" .. i, simpleX, simpleY, simpleW - 2, simpleH)
        
        local simpleBet = self:GetBetAmount(myBets, simpleBets[i], 0)
        if simpleBet > 0 then
            self:DrawBetChip(simpleX + (simpleW - 2)/2, simpleY + simpleH/2, simpleBet)
        end
    end
end

-- SUNSET PERF 24/09/2026 : la geometrie de la roue (cercles fixes + 37 segments) etait
-- reconstruite a chaque frame (~600 tables + cos/sin). Elle est maintenant calculee une
-- fois ; seule la rotation (wheelAngle) est appliquee par frame, en reutilisant les
-- memes tables de sommets. Formes, couleurs et positions identiques.
local WHEEL_SEG_BLACK = Color(35, 40, 50)
local WHEEL_TEXT_COLOR = Color(255, 255, 255)

local function BuildWheelCircle(cx, cy, r, step)
    local tVerts = {}
    for i = 0, 360, step do
        tVerts[#tVerts + 1] = {
            x = cx + math.cos(math.rad(i)) * r,
            y = cy + math.sin(math.rad(i)) * r
        }
    end
    return tVerts
end

function ENT:GetWheelCache(cx, cy, radius)
    local c = self.WheelCache
    if c and c.cx == cx and c.cy == cy and c.radius == radius then return c end

    c = { cx = cx, cy = cy, radius = radius }
    local innerRadius = radius * 0.58
    c.outer = BuildWheelCircle(cx, cy, radius + 18, 3)
    c.dark = BuildWheelCircle(cx, cy, innerRadius, 5)
    c.gold = BuildWheelCircle(cx, cy, radius * 0.30, 10)
    c.center = BuildWheelCircle(cx, cy, radius * 0.23, 15)
    c.point = BuildWheelCircle(cx, cy, 6, 30)

    local numSlots = #WHEEL_ORDER
    local slotAngle = 360 / numSlots
    c.segs = {}
    for i, num in ipairs(WHEEL_ORDER) do
        local startAngle = (i - 1) * slotAngle
        local endAngle = i * slotAngle

        local col = GetRouletteColor(num)
        local segColor
        if col == "red" then
            segColor = ROULETTE_RED
        elseif col == "black" then
            segColor = WHEEL_SEG_BLACK
        else
            segColor = ROULETTE_GREEN
        end

        -- Sommets a angle de roue nul : cos/sin unitaires + rayon, memes pas que l'original
        local seg = { color = segColor, text = tostring(num), cosA = {}, sinA = {}, rad = {}, verts = {} }
        for angle = startAngle, endAngle, 2 do
            local n = #seg.cosA + 1
            seg.cosA[n] = math.cos(math.rad(angle))
            seg.sinA[n] = math.sin(math.rad(angle))
            seg.rad[n] = radius
        end
        for angle = endAngle, startAngle, -2 do
            local n = #seg.cosA + 1
            seg.cosA[n] = math.cos(math.rad(angle))
            seg.sinA[n] = math.sin(math.rad(angle))
            seg.rad[n] = innerRadius
        end
        for n = 1, #seg.cosA do
            seg.verts[n] = { x = 0, y = 0 }
        end

        local midAngle = math.rad((startAngle + endAngle) / 2)
        seg.midCos = math.cos(midAngle)
        seg.midSin = math.sin(midAngle)
        c.segs[i] = seg
    end

    self.WheelCache = c
    return c
end

function ENT:DrawRouletteWheel(cx, cy, radius, colors, state)
    local wheelAngle = self:GetWheelAngle()
    local c = self:GetWheelCache(cx, cy, radius)

    -- Fond extérieur noir (rebord large)
    draw.NoTexture()
    surface.SetDrawColor(20, 25, 35)
    surface.DrawPoly(c.outer)

    -- Anneau de numéros (rotation appliquee aux sommets precalcules)
    local cw = math.cos(math.rad(wheelAngle))
    local sw = math.sin(math.rad(wheelAngle))
    local textRadius = radius - 15

    for i = 1, #c.segs do
        local seg = c.segs[i]
        local cosA, sinA, rad, verts = seg.cosA, seg.sinA, seg.rad, seg.verts

        draw.NoTexture()
        surface.SetDrawColor(seg.color)

        for n = 1, #verts do
            local ca, sa, r = cosA[n], sinA[n], rad[n]
            local v = verts[n]
            v.x = cx + (ca * cw - sa * sw) * r
            v.y = cy + (sa * cw + ca * sw) * r
        end

        if #verts >= 3 then
            surface.DrawPoly(verts)
        end

        -- Numéro
        local textX = cx + (seg.midCos * cw - seg.midSin * sw) * textRadius
        local textY = cy + (seg.midSin * cw + seg.midCos * sw) * textRadius

        draw.SimpleText(seg.text, "SunsetRoulette_WheelNumber", textX, textY, WHEEL_TEXT_COLOR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Cercle intérieur foncé
    surface.SetDrawColor(25, 32, 45)
    surface.DrawPoly(c.dark)

    -- Cercle doré
    surface.SetDrawColor(200, 160, 50)
    surface.DrawPoly(c.gold)

    -- Centre foncé
    surface.SetDrawColor(30, 38, 50)
    surface.DrawPoly(c.center)

    -- Aiguilles dorées au centre
    surface.SetDrawColor(220, 180, 50)
    local needleLen = radius * 0.18

    for angle = 0, 270, 90 do
        local rad = math.rad(angle + wheelAngle * 0.3)
        local x1 = cx + math.cos(rad) * 8
        local y1 = cy + math.sin(rad) * 8
        local x2 = cx + math.cos(rad) * needleLen
        local y2 = cy + math.sin(rad) * needleLen

        for offset = -1, 1 do
            surface.DrawLine(x1 + offset, y1, x2 + offset, y2)
            surface.DrawLine(x1, y1 + offset, x2, y2 + offset)
        end
    end

    -- Point central doré
    surface.SetDrawColor(240, 200, 60)
    surface.DrawPoly(c.point)

    -- FLÈCHE INDICATEUR (en haut, à 270 degrés)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255)
    local arrowVerts = {
        {x = cx, y = cy - radius - 8},
        {x = cx - 10, y = cy - radius - 24},
        {x = cx + 10, y = cy - radius - 24}
    }
    surface.DrawPoly(arrowVerts)
end

function ENT:DrawWheelSegment(cx, cy, outerRadius, innerRadius, startAngle, endAngle, color, number)
    draw.NoTexture()
    surface.SetDrawColor(color)
    
    local verts = {}
    
    for angle = startAngle, endAngle, 2 do
        table.insert(verts, {
            x = cx + math.cos(math.rad(angle)) * outerRadius,
            y = cy + math.sin(math.rad(angle)) * outerRadius
        })
    end
    
    for angle = endAngle, startAngle, -2 do
        table.insert(verts, {
            x = cx + math.cos(math.rad(angle)) * innerRadius,
            y = cy + math.sin(math.rad(angle)) * innerRadius
        })
    end
    
    if #verts >= 3 then
        surface.DrawPoly(verts)
    end
    
    -- Numéro
    local midAngle = (startAngle + endAngle) / 2
    local textRadius = outerRadius - 15
    local textX = cx + math.cos(math.rad(midAngle)) * textRadius
    local textY = cy + math.sin(math.rad(midAngle)) * textRadius
    
    draw.SimpleText(tostring(number), "SunsetRoulette_WheelNumber", textX, textY, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawHistory(x, y, w, h, colors)
    draw.RoundedBox(6, x, y, w, h, Color(28, 38, 58, 255))
    
    draw.SimpleText("Historique:", "SunsetRoulette_Small", x + 12, y + h/2, Color(120, 130, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    
    local entHistory = History[self:EntIndex()] or {}
    local histStartX = x + 95
    local histSize = 36
    
    for i, result in ipairs(entHistory) do
        if i > 12 then break end
        
        local squareX = histStartX + (i-1) * (histSize + 6)
        local squareY = y + (h - histSize) / 2
        local squareColor
        
        if result.color == "red" then
            squareColor = ROULETTE_RED
        elseif result.color == "black" then
            squareColor = ROULETTE_BLACK
        else
            squareColor = ROULETTE_GREEN
        end
        
        draw.RoundedBox(4, squareX, squareY, histSize, histSize, squareColor)
        draw.SimpleText(tostring(result.number), "SunsetRoulette_HistoryNum", squareX + histSize/2, squareY + histSize/2, 
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function ENT:DrawBetChip(x, y, amount)
    local chipColor, chipLabel
    if amount >= 10000 then
        chipColor = CHIP_COLORS[10000]
        chipLabel = "10K"
    elseif amount >= 1000 then
        chipColor = CHIP_COLORS[1000]
        chipLabel = "1K"
    else
        chipColor = CHIP_COLORS[100]
        chipLabel = "100"
    end
    
    if amount == 100 then chipLabel = "100"
    elseif amount == 200 then chipLabel = "200"
    elseif amount == 300 then chipLabel = "300"
    elseif amount == 1000 then chipLabel = "1K"
    elseif amount == 2000 then chipLabel = "2K"
    elseif amount == 10000 then chipLabel = "10K"
    elseif amount == 20000 then chipLabel = "20K"
    elseif amount >= 10000 then chipLabel = math.floor(amount / 1000) .. "K"
    elseif amount >= 1000 then chipLabel = math.floor(amount / 1000) .. "K"
    else chipLabel = tostring(amount)
    end
    
    draw.NoTexture()
    
    local radius = 12
    
    surface.SetDrawColor(0, 0, 0, 80)
    local shadowVerts = {}
    for i = 0, 360, 30 do
        table.insert(shadowVerts, {
            x = x + 1 + math.cos(math.rad(i)) * radius,
            y = y + 1 + math.sin(math.rad(i)) * radius
        })
    end
    surface.DrawPoly(shadowVerts)
    
    surface.SetDrawColor(chipColor)
    local verts = {}
    for i = 0, 360, 30 do
        table.insert(verts, {
            x = x + math.cos(math.rad(i)) * radius,
            y = y + math.sin(math.rad(i)) * radius
        })
    end
    surface.DrawPoly(verts)
    
    surface.SetDrawColor(chipColor.r - 25, chipColor.g - 25, chipColor.b - 25)
    local innerVerts = {}
    for i = 0, 360, 30 do
        table.insert(innerVerts, {
            x = x + math.cos(math.rad(i)) * (radius * 0.6),
            y = y + math.sin(math.rad(i)) * (radius * 0.6)
        })
    end
    surface.DrawPoly(innerVerts)
    
    draw.SimpleText(chipLabel, "SunsetRoulette_ChipBet", x, y + 1, Color(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:GetBetAmount(bets, betType, betValue)
    for _, bet in ipairs(bets or {}) do
        if bet.betType == betType and bet.betValue == betValue then
            return bet.amount
        end
    end
    return 0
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
    
    local scale = 0.13
    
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
                    if not self.Clicking and CurTime() - self.LastClickTime > 0.1 then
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
    local state = self:GetGameState()
    
    local chips = {100, 1000, 10000}
    for i, chipVal in ipairs(chips) do
        local btn = self.Buttons["chip_" .. i]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            SelectedChip = chipVal
            surface.PlaySound("buttons/button14.wav")
            return
        end
    end
    
    local clearBtn = self.Buttons["clear"]
    if clearBtn and self:IsButtonHovered(clearBtn.x, clearBtn.y, clearBtn.w, clearBtn.h) then
        net.Start("SunsetRoulette_ClearBets")
        net.WriteEntity(self)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
        return
    end
    
    if state ~= ROULETTE_STATE_BETTING then return end
    
    for num = 0, 36 do
        local btn = self.Buttons["num_" .. num]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            self:SendBet(ROULETTE_BET_NUMBER, num, SelectedChip)
            return
        end
    end
    
    for col = 1, 3 do
        local btn = self.Buttons["col_" .. col]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            local betType = ROULETTE_BET_COL1 + (col - 1)
            self:SendBet(betType, 0, SelectedChip)
            return
        end
    end
    
    local dozBets = {ROULETTE_BET_FIRST12, ROULETTE_BET_SECOND12, ROULETTE_BET_THIRD12}
    for i = 1, 3 do
        local btn = self.Buttons["doz_" .. i]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            self:SendBet(dozBets[i], 0, SelectedChip)
            return
        end
    end
    
    local simpleBets = {ROULETTE_BET_LOW, ROULETTE_BET_EVEN, ROULETTE_BET_RED, ROULETTE_BET_BLACK, ROULETTE_BET_ODD, ROULETTE_BET_HIGH}
    for i = 1, 6 do
        local btn = self.Buttons["simple_" .. i]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            self:SendBet(simpleBets[i], 0, SelectedChip)
            return
        end
    end
end

function ENT:SendBet(betType, betValue, amount)
    net.Start("SunsetRoulette_PlaceBet")
    net.WriteEntity(self)
    net.WriteInt(betType, 8)
    net.WriteInt(betValue, 8)
    net.WriteInt(amount, 32)
    net.SendToServer()
    
    surface.PlaySound("buttons/button14.wav")
end

