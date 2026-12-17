-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_crash/cl_init.lua
--[[
    SunsetEasyRP Casino - Crash Game
    Client-side Entity File - 3D2D Panel Rendering
]]--

include("shared.lua")

-- Variables locales pour le rendu
local Bets = {}
local History = {}
local Leaderboard = {}
local CurrentBetAmount = 0
local Notifications = {}
local GraphPoints = {}
local LastMultiplier = 1

-- Fonts
surface.CreateFont("SunsetCrash_Title", {
    font = "Roboto Bold",
    size = 48,
    weight = 700,
})

surface.CreateFont("SunsetCrash_Large", {
    font = "Roboto Bold",
    size = 120,
    weight = 700,
})

surface.CreateFont("SunsetCrash_Medium", {
    font = "Roboto",
    size = 30,
    weight = 500,
})

surface.CreateFont("SunsetCrash_Small", {
    font = "Roboto",
    size = 24,
    weight = 400,
})

surface.CreateFont("SunsetCrash_Tiny", {
    font = "Roboto",
    size = 18,
    weight = 400,
})

surface.CreateFont("SunsetCrash_Button", {
    font = "Roboto Bold",
    size = 22,
    weight = 600,
})

surface.CreateFont("SunsetCrash_ButtonSmall", {
    font = "Roboto Bold",
    size = 18,
    weight = 600,
})

surface.CreateFont("SunsetCrash_CashOut", {
    font = "Roboto Bold",
    size = 38,
    weight = 700,
})

surface.CreateFont("SunsetCrash_HistoryBubble", {
    font = "Roboto Bold",
    size = 20,
    weight = 700,
})

-- Réception des données réseau
net.Receive("SunsetCrash_UpdateBets", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        Bets[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetCrash_UpdateHistory", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        History[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetCrash_UpdateLeaderboard", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        Leaderboard[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetCrash_Notification", function()
    local message = net.ReadString()
    local notifType = net.ReadString()
    
    -- Seulement afficher les notifications importantes (gains/pertes)
    if notifType == "win" or notifType == "lose" then
        table.insert(Notifications, {
            message = message,
            type = notifType,
            time = CurTime(),
            alpha = 255
        })
        
        -- Limiter les notifications
        if #Notifications > 3 then
            table.remove(Notifications, 1)
        end
    end
end)

function ENT:Initialize()
    self.HoveredButton = nil
    self.Clicking = false
    self.LastClickTime = 0
    self.EntBets = {}
    self.EntHistory = {}
    self.EntLeaderboard = {}
    self.GraphPoints = {}
    self.LastState = CRASH_STATE_WAITING
    self.Buttons = {}
end

function ENT:Draw()
    self:DrawModel()
    
    local ply = LocalPlayer()
    local dist = ply:GetPos():DistToSqr(self:GetPos())
    local maxDist = SunsetCasino.Config.MaxInteractDistance ^ 2
    
    if dist > maxDist * 4 then return end
    
    -- Position et angle du panel 3D2D
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    -- Le panneau est face au joueur, perpendiculaire au props
    local panelAng = Angle(0, ang.y, 90)
    
    -- Position devant le props (le props est maintenant vertical)
    pos = pos + ang:Forward() * 2
    
    local w = SunsetCasino.Config.PanelWidth
    local h = SunsetCasino.Config.PanelHeight
    local scale = 0.13
    
    cam.Start3D2D(pos, panelAng, scale)
        -- Reset buttons chaque frame
        self.Buttons = {}
        -- Fond principal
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
    local multiplier = self:GetCurrentMultiplier() / 100
    
    -- Reset graph points quand un nouveau round commence
    if state == CRASH_STATE_PLAYING and self.LastState ~= CRASH_STATE_PLAYING then
        self.GraphPoints = {}
    end
    self.LastState = state
    
    -- Ajouter des points au graphique
    if state == CRASH_STATE_PLAYING then
        if #self.GraphPoints == 0 or self.GraphPoints[#self.GraphPoints].multi ~= multiplier then
            table.insert(self.GraphPoints, {
                time = CurTime(),
                multi = multiplier
            })
        end
    end
    
    -- Fond principal avec bordure arrondie
    draw.RoundedBox(16, -w/2, -h/2, w, h, colors.Background)
    
    -- Bordure subtile
    surface.SetDrawColor(60, 75, 100, 150)
    --surface.DrawOutlinedRect(-w/2, -h/2, w, h, 2)
    
    -- Layout: Gauche (mise + leaderboard) | Centre/Droite (graphique + historique en haut)
    local leftWidth = w * 0.26
    local graphWidth = w * 0.74
    
    local startX = -w/2
    local startY = -h/2
    
    -- ========== SECTION GAUCHE (Mise et Leaderboard) ==========
    self:DrawLeftPanel(startX + 18, startY + 18, leftWidth - 25, h - 36, colors)
    
    -- ========== SECTION DROITE (Graphique avec historique en bulles) ==========
    self:DrawGraphPanel(startX + leftWidth, startY + 18, graphWidth - 25, h - 36, colors, state, multiplier)
    
    -- Gestion des clics
    self:HandleInput(w, h)
end

function ENT:DrawLeftPanel(x, y, w, h, colors)
    local ply = LocalPlayer()
    local steamid = ply:SteamID()
    local entBets = Bets[self:EntIndex()] or {}
    local myBet = entBets[steamid]
    local state = self:GetGameState()
    
    -- Panneau de mise avec bordure subtile
    draw.RoundedBox(12, x, y, w, 260, colors.Panel)
    surface.SetDrawColor(60, 75, 100, 100)
    --surface.DrawOutlinedRect(x, y, w, 260, 1)
    
    -- Titre
    draw.SimpleText("MISE", "SunsetCrash_Medium", x + w/2, y + 15, colors.Text, TEXT_ALIGN_CENTER)
    
    -- Affichage de la mise actuelle - style moderne
    draw.RoundedBox(8, x + 15, y + 55, w - 30, 50, colors.PanelLight)
    local betDisplay = myBet and ("$" .. string.Comma(myBet.amount)) or "$0"
    draw.SimpleText(betDisplay, "SunsetCrash_Medium", x + w/2, y + 80, colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Boutons de mise rapide - Design moderne
    local btnY = y + 115
    local btnW = (w - 45) / 3
    local btnH = 42
    local btnSpacing = 7
    
    for i, amount in ipairs(SunsetCasino.Config.QuickBets) do
        local btnX = x + 15 + (i-1) * (btnW + btnSpacing)
        local isHovered = self:IsButtonHovered(btnX, btnY, btnW, btnH)
        
        local btnColor, textColor
        if state ~= CRASH_STATE_WAITING then
            btnColor = colors.PanelLight
            textColor = colors.TextSecondary
        elseif isHovered then
            btnColor = colors.AccentHover
            textColor = colors.TextDark
        else
            btnColor = colors.Accent
            textColor = colors.TextDark
        end
        
        -- Bouton avec effet de profondeur
        draw.RoundedBox(8, btnX, btnY + 2, btnW, btnH, Color(0, 0, 0, 50))
        draw.RoundedBox(8, btnX, btnY, btnW, btnH, btnColor)
        
        draw.SimpleText("+" .. self:FormatMoney(amount), "SunsetCrash_Button", btnX + btnW/2, btnY + btnH/2, 
            textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        self:RegisterButton("bet_" .. i, btnX, btnY, btnW, btnH)
    end
    
    -- Bouton MAX - sous les boutons de mise
    local maxY = y + 165
    local maxW = w - 30
    local maxH = 38
    local isMaxHovered = self:IsButtonHovered(x + 15, maxY, maxW, maxH)
    
    local maxColor, maxTextColor
    if state ~= CRASH_STATE_WAITING then
        maxColor = colors.PanelLight
        maxTextColor = colors.TextSecondary
    elseif isMaxHovered then
        maxColor = colors.ButtonMaxHover
        maxTextColor = colors.TextDark
    else
        maxColor = colors.ButtonMax
        maxTextColor = colors.TextDark
    end
    
    draw.RoundedBox(8, x + 15, maxY + 2, maxW, maxH, Color(0, 0, 0, 40))
    draw.RoundedBox(8, x + 15, maxY, maxW, maxH, maxColor)
    draw.SimpleText("MAX $" .. string.Comma(SunsetCasino.Config.MaxBet), "SunsetCrash_ButtonSmall", x + 15 + maxW/2, maxY + maxH/2, maxTextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("bet_max", x + 15, maxY, maxW, maxH)
    
    -- Bouton Effacer la mise - GRIS moderne
    local clearY = y + 210
    local clearW = w - 30
    local clearH = 40
    local isClearHovered = self:IsButtonHovered(x + 15, clearY, clearW, clearH)
    
    local clearColor = isClearHovered and colors.ButtonGrayHover or colors.ButtonGray
    
    draw.RoundedBox(8, x + 15, clearY + 2, clearW, clearH, Color(0, 0, 0, 40))
    draw.RoundedBox(8, x + 15, clearY, clearW, clearH, clearColor)
    draw.SimpleText(SunsetCasino.GetText("Clear"), "SunsetCrash_ButtonSmall", x + 15 + clearW/2, clearY + clearH/2, colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("clear", x + 15, clearY, clearW, clearH)
    
    -- Séparateur élégant
    local sepY = y + 275
    draw.RoundedBox(2, x + 25, sepY, w - 50, 2, colors.PanelLight)
    
    -- Leaderboard - Gagnants avec détails
    draw.SimpleText("GAGNANTS", "SunsetCrash_Small", x + w/2, sepY + 15, colors.TextSecondary, TEXT_ALIGN_CENTER)
    
    local entLeaderboard = Leaderboard[self:EntIndex()] or {}
    local lbY = sepY + 55
    
    for i, entry in ipairs(entLeaderboard) do
        if i > 8 then break end
        
        -- Alternance de fond subtile
        if i % 2 == 0 then
            draw.RoundedBox(4, x + 10, lbY - 2, w - 20, 30, Color(0, 0, 0, 30))
        end
        
        -- Nom RP (tronqué)
        local name = string.sub(entry.rpName or entry.name or "???", 1, 9)
        draw.SimpleText(name, "SunsetCrash_Tiny", x + 18, lbY + 12, colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Multiplicateur avec couleur
        local multiColor = entry.multiplier >= 2 and colors.Accent or colors.Warning
        draw.SimpleText(string.format("%.2fx", entry.multiplier or 1), "SunsetCrash_Tiny", x + w - 85, lbY + 12, multiColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        -- Gain
        draw.SimpleText("$" .. self:FormatMoney(entry.winAmount or 0), "SunsetCrash_Tiny", x + w - 15, lbY + 12, colors.Accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        lbY = lbY + 32
    end
    
    -- Nombre de joueurs en bas
    local playerCount = table.Count(entBets)
    draw.SimpleText("Joueurs: " .. playerCount, "SunsetCrash_Tiny", x + w/2, y + h - 18, colors.TextSecondary, TEXT_ALIGN_CENTER)
end

function ENT:DrawGraphPanel(x, y, w, h, colors, state, multiplier)
    -- Zone du graphique avec bordure subtile
    draw.RoundedBox(12, x, y, w, h, colors.GraphBg)
    surface.SetDrawColor(60, 75, 100, 100)
    --surface.DrawOutlinedRect(x, y, w, h, 1)
    
    -- ========== HISTORIQUE EN BULLES EN HAUT - Couleurs moins flashy ==========
    local entHistory = History[self:EntIndex()] or {}
    local bubbleY = y + 22
    local bubbleStartX = x + w - 30
    local bubbleW = 70
    local bubbleH = 35
    local bubbleSpacing = 12
    
    for i, crashValue in ipairs(entHistory) do
        if i > SunsetCasino.Config.HistorySize then break end
        
        local bubbleX = bubbleStartX - (i-1) * (bubbleW + bubbleSpacing) - bubbleW
        local bubbleColor
        
        -- Couleurs MOINS flashy, plus pastel
        if crashValue < 1.5 then
            bubbleColor = Color(180, 70, 70, 255) -- Rouge pastel
        elseif crashValue < 2 then
            bubbleColor = Color(180, 150, 50, 255) -- Jaune/orange pastel
        else
            bubbleColor = Color(70, 160, 100, 255) -- Vert pastel
        end
        
        draw.RoundedBox(17, bubbleX, bubbleY, bubbleW, bubbleH, bubbleColor)
        -- Texte en NOIR pour meilleure lisibilité
        draw.SimpleText(string.format("%.2fx", crashValue), "SunsetCrash_HistoryBubble", bubbleX + bubbleW/2, bubbleY + bubbleH/2, Color(0, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Titre état en haut à gauche
    local stateText = ""
    local stateColor = colors.Text
    
    if state == CRASH_STATE_WAITING then
        local nextTime = self:GetNextRoundTime()
        if nextTime > 0 then
            local timeLeft = math.max(0, nextTime - CurTime())
            stateText = "Prochain round dans " .. string.format("%.0f", timeLeft) .. "s"
        else
            stateText = "En attente de mises..."
        end
        stateColor = colors.TextSecondary
    elseif state == CRASH_STATE_CRASHED then
        stateText = "CRASHED!"
        stateColor = colors.Danger
    end
    
    if stateText ~= "" then
        draw.SimpleText(stateText, "SunsetCrash_Small", x + 25, y + 35, stateColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Zone du graphique (sous l'historique)
    local graphX = x + 60
    local graphY = y + 80
    local graphW = w - 90
    local graphH = h - 200
    
    -- Dessiner le graphique (SANS le fond coloré)
    self:DrawGraph(graphX, graphY, graphW, graphH, colors, state)
    
    -- Axes du graphique
    surface.SetDrawColor(colors.PanelLight)
    -- Axe X
    surface.DrawLine(graphX, graphY + graphH, graphX + graphW, graphY + graphH)
    -- Axe Y
    surface.DrawLine(graphX, graphY, graphX, graphY + graphH)
    
    -- Labels axes
    draw.SimpleText("1.0x", "SunsetCrash_Tiny", graphX - 35, graphY + graphH - 5, colors.TextSecondary)
    draw.SimpleText("2.0x", "SunsetCrash_Tiny", graphX - 35, graphY + graphH/2, colors.TextSecondary)
    
    -- Multiplicateur principal - GROS AU CENTRE
    local multiText = string.format("%.2fx", multiplier)
    local multiColor = colors.Graph
    
    if state == CRASH_STATE_CRASHED then
        -- Le serveur fige CurrentMultiplier sur la valeur exacte du crash
        multiText = string.format("%.2fx", self:GetCurrentMultiplier() / 100)
        multiColor = colors.Danger
    elseif state == CRASH_STATE_WAITING then
        multiText = "1.00x"
        multiColor = colors.TextSecondary
    end
    
    draw.SimpleText(multiText, "SunsetCrash_Large", graphX + graphW/2, graphY + graphH/2 - 10, multiColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- ========== BOUTON CASH OUT EN GRAND EN BAS ==========
    local ply = LocalPlayer()
    local steamid = ply:SteamID()
    local entBets = Bets[self:EntIndex()] or {}
    local myBet = entBets[steamid]
    
    local cashOutY = y + h - 95
    local cashOutW = w - 60
    local cashOutH = 70
    local cashOutX = x + 30
    
    if state == CRASH_STATE_PLAYING and myBet and not myBet.cashedOut then
        -- Bouton Cash Out ACTIF - GROS ET VERT (pastel)
        local isCashOutHovered = self:IsButtonHovered(cashOutX, cashOutY, cashOutW, cashOutH)
        local cashOutColor = isCashOutHovered and Color(90, 190, 120, 255) or Color(100, 180, 130, 255)
        
        -- Ombre
        draw.RoundedBox(14, cashOutX, cashOutY + 4, cashOutW, cashOutH, Color(0, 0, 0, 60))
        draw.RoundedBox(14, cashOutX, cashOutY, cashOutW, cashOutH, cashOutColor)
        
        -- Calculer gain potentiel
        local potentialWin = math.floor(myBet.amount * multiplier)
        draw.SimpleText("RETIRER - $" .. string.Comma(potentialWin), "SunsetCrash_CashOut", cashOutX + cashOutW/2, cashOutY + cashOutH/2 - 10, colors.TextDark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.format("%.2fx", multiplier), "SunsetCrash_Button", cashOutX + cashOutW/2, cashOutY + cashOutH/2 + 20, Color(40, 80, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        self:RegisterButton("cashout", cashOutX, cashOutY, cashOutW, cashOutH)
    elseif state == CRASH_STATE_PLAYING and myBet and myBet.cashedOut then
        -- Déjà retiré
        draw.RoundedBox(14, cashOutX, cashOutY, cashOutW, cashOutH, Color(50, 60, 70, 220))
        draw.SimpleText("RETIRE A " .. string.format("%.2fx", myBet.cashOutMultiplier), "SunsetCrash_CashOut", cashOutX + cashOutW/2, cashOutY + cashOutH/2, colors.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif state == CRASH_STATE_WAITING then
        -- En attente
        draw.RoundedBox(14, cashOutX, cashOutY, cashOutW, cashOutH, Color(40, 50, 65, 220))
        if myBet then
            draw.SimpleText("MISE: $" .. string.Comma(myBet.amount), "SunsetCrash_CashOut", cashOutX + cashOutW/2, cashOutY + cashOutH/2, colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("PLACEZ UNE MISE", "SunsetCrash_CashOut", cashOutX + cashOutW/2, cashOutY + cashOutH/2, colors.TextSecondary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif state == CRASH_STATE_CRASHED then
        -- Crashed
        draw.RoundedBox(14, cashOutX, cashOutY, cashOutW, cashOutH, Color(100, 40, 40, 220))
        draw.SimpleText("CRASHED!", "SunsetCrash_CashOut", cashOutX + cashOutW/2, cashOutY + cashOutH/2, colors.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function ENT:DrawGraph(x, y, w, h, colors, state)
    if state ~= CRASH_STATE_PLAYING or #self.GraphPoints < 2 then
        -- Dessiner une ligne de base simple
        surface.SetDrawColor(colors.Graph.r, colors.Graph.g, colors.Graph.b, 80)
        surface.DrawLine(x, y + h, x + w * 0.05, y + h)
        return
    end
    
    -- Dessiner la courbe du multiplicateur
    local maxMulti = 2.5
    for _, pt in ipairs(self.GraphPoints) do
        if pt.multi > maxMulti then maxMulti = pt.multi + 0.5 end
    end
    
    local startTime = self.GraphPoints[1].time
    local currentTime = CurTime()
    local duration = currentTime - startTime
    if duration < 0.1 then duration = 0.1 end
    
    -- PAS DE REMPLISSAGE - Juste la ligne
    
    -- Dessiner la ligne jaune
    surface.SetDrawColor(colors.Graph)
    local prevX, prevY = nil, nil
    
    -- SUNSET PERF 24/09/2026 : un point est ajoute a chaque changement du multiplicateur
    -- (~20/s), soit jusqu'a ~1800 DrawLine par frame en fin de round. On ne trace qu'au
    -- plus ~150 segments (1 point sur N) sur la meme courbe exponentielle, en gardant
    -- toujours le premier et le dernier point (le point lumineux reste au meme endroit).
    local tPoints = self.GraphPoints
    local nPoints = #tPoints
    local iStep = math.max(1, math.ceil(nPoints / 150))
    local i = 1
    while i <= nPoints do
        local pt = tPoints[i]
        local progress = (pt.time - startTime) / duration
        local multiProgress = (pt.multi - 1) / (maxMulti - 1)
        
        local px = x + progress * w
        local py = y + h - (multiProgress * h)
        
        if prevX and prevY then
            -- Ligne plus épaisse
            surface.DrawLine(prevX, prevY, px, py)
            surface.DrawLine(prevX + 1, prevY, px + 1, py)
            surface.DrawLine(prevX, prevY + 1, px, py + 1)
        end
        
        prevX, prevY = px, py

        if i == nPoints then break end
        i = math.min(i + iStep, nPoints)
    end
    
    -- Point final lumineux
    if prevX and prevY then
        -- Glow effect
        for r = 14, 4, -3 do
            local alpha = (17 - r) * 16
            surface.SetDrawColor(colors.Graph.r, colors.Graph.g, colors.Graph.b, alpha)
            draw.NoTexture()
            
            local circleVerts = {}
            for i = 0, 360, 20 do
                table.insert(circleVerts, {
                    x = prevX + math.cos(math.rad(i)) * r,
                    y = prevY + math.sin(math.rad(i)) * r
                })
            end
            surface.DrawPoly(circleVerts)
        end
        
        -- Point central blanc
        surface.SetDrawColor(255, 255, 255, 255)
        draw.NoTexture()
        local centerVerts = {}
        for i = 0, 360, 30 do
            table.insert(centerVerts, {
                x = prevX + math.cos(math.rad(i)) * 5,
                y = prevY + math.sin(math.rad(i)) * 5
            })
        end
        surface.DrawPoly(centerVerts)
    end
end

-- Système de boutons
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
    
    -- Calculer la position de la souris en 3D2D
    local eyePos = ply:EyePos()
    local eyeNormal = ply:GetAimVector()
    
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    -- Même transformation que dans Draw()
    local panelAng = Angle(0, ang.y, 90)
    pos = pos + ang:Forward() * 2
    
    local scale = 0.13
    
    -- Intersection avec le plan
    local planeNormal = panelAng:Up()
    local denom = planeNormal:Dot(eyeNormal)
    
    if math.abs(denom) > 0.0001 then
        local t = (pos - eyePos):Dot(planeNormal) / denom
        
        if t > 0 and t < SunsetCasino.Config.MaxInteractDistance then
            local hitPos = eyePos + eyeNormal * t
            local localPos = WorldToLocal(hitPos, Angle(0,0,0), pos, panelAng)
            
            self.LocalMouseX = localPos.x / scale
            self.LocalMouseY = -localPos.y / scale
            
            -- Vérifier si dans les limites du panel
            if self.LocalMouseX >= -panelW/2 and self.LocalMouseX <= panelW/2 and
               self.LocalMouseY >= -panelH/2 and self.LocalMouseY <= panelH/2 then
                
                -- Dessiner le curseur
                surface.SetDrawColor(255, 255, 255, 220)
                draw.RoundedBox(4, self.LocalMouseX - 5, self.LocalMouseY - 5, 10, 10, Color(255, 255, 255, 220))
                
                -- Gérer les clics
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
    
    -- Vérifier les boutons de mise
    for i, amount in ipairs(SunsetCasino.Config.QuickBets) do
        local btn = self.Buttons["bet_" .. i]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            if state == CRASH_STATE_WAITING then
                self:SendBet(amount)
                if SunsetCasino.Config.EnableSounds then
                    surface.PlaySound("buttons/button14.wav")
                end
            end
            return
        end
    end
    
    -- Bouton MAX
    local maxBtn = self.Buttons["bet_max"]
    if maxBtn and self:IsButtonHovered(maxBtn.x, maxBtn.y, maxBtn.w, maxBtn.h) then
        if state == CRASH_STATE_WAITING then
            self:SendMaxBet()
            if SunsetCasino.Config.EnableSounds then
                surface.PlaySound("buttons/button14.wav")
            end
        end
        return
    end
    
    -- Bouton Clear
    local clearBtn = self.Buttons["clear"]
    if clearBtn and self:IsButtonHovered(clearBtn.x, clearBtn.y, clearBtn.w, clearBtn.h) then
        if state == CRASH_STATE_WAITING then
            self:SendClear()
            if SunsetCasino.Config.EnableSounds then
                surface.PlaySound("buttons/button15.wav")
            end
        end
        return
    end
    
    -- Bouton Cash Out
    local cashoutBtn = self.Buttons["cashout"]
    if cashoutBtn and self:IsButtonHovered(cashoutBtn.x, cashoutBtn.y, cashoutBtn.w, cashoutBtn.h) then
        if state == CRASH_STATE_PLAYING then
            self:SendCashOut()
            if SunsetCasino.Config.EnableSounds then
                surface.PlaySound("buttons/button9.wav")
            end
        end
        return
    end
end

function ENT:SendBet(amount)
    net.Start("SunsetCrash_PlaceBet")
    net.WriteEntity(self)
    net.WriteInt(amount, 32)
    net.SendToServer()
end

function ENT:SendMaxBet()
    net.Start("SunsetCrash_PlaceBet")
    net.WriteEntity(self)
    net.WriteInt(-1, 32) -- -1 signifie MAX BET
    net.SendToServer()
end

function ENT:SendCashOut()
    net.Start("SunsetCrash_CashOut")
    net.WriteEntity(self)
    net.SendToServer()
end

function ENT:SendClear()
    net.Start("SunsetCrash_ClearBet")
    net.WriteEntity(self)
    net.SendToServer()
end

function ENT:FormatMoney(amount)
    if amount >= 1000000 then
        return string.format("%.1fM", amount / 1000000)
    elseif amount >= 1000 then
        return string.format("%.0fK", amount / 1000)
    end
    return tostring(amount)
end

-- PAS DE HUD pour les notifications de mise (retiré)

