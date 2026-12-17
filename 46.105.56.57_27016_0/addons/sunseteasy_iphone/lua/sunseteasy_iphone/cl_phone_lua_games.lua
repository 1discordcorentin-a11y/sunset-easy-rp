-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_phone_lua_games.lua
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : l'app Jeux

    Cinq jeux courts, tout en local (meme regles que la page HTML) : 2048,
    Demineur, Snake, Morpion contre le telephone (minimax), Memory. Rien ne
    part au serveur ; les records sont ranges dans les reglages du telephone
    (settings.scores, meme chemin SaveSettings que la page).

    Les plateaux se dessinent directement depuis l'etat (S.gm) : un coup ne
    reconstruit aucun panneau. Commandes : boutons flechees a l'ecran et
    glisser sur la grille du 2048 (le clavier reste au jeu, comme ailleurs
    dans le telephone Lua). Clic droit = drapeau au Demineur.
]]--

local K = SunsetPhone.LuaKit
if not K or not K.AddCard then return end

local LP, S, SCREENS = K.LP, K.S, K.SCREENS
local COL, U, FNT, R, FontH, Circle = K.COL, K.U, K.FNT, K.R, K.FontH, K.Circle
local AddSpace, AddText, AddList, AddRow, AddButton = K.AddSpace, K.AddText, K.AddList, K.AddRow, K.AddButton
local Header, Scroll, NoPaint = K.Header, K.Scroll, K.NoPaint

-- Textes des nombres, crees une seule fois (rien d'alloue dans les Paint)
local tNum = setmetatable({}, { __index = function(t, k)
    local s = tostring(k)
    t[k] = s
    return s
end })

local GAMES = {
    { id = "2048",    name = "2048",     sub = "Fusionnez les tuiles", color = Color(232, 163, 61),  icon = "grid",      best = "score" },
    { id = "mines",   name = "Démineur", sub = "8 par 8, 10 mines",    color = Color(77, 141, 246),  icon = "crosshair", best = "time" },
    { id = "snake",   name = "Snake",    sub = "Mangez, grandissez",   color = Color(29, 156, 74),   icon = "activity",  best = "score" },
    { id = "morpion", name = "Morpion",  sub = "Contre le téléphone",  color = Color(176, 108, 245), icon = "x",         best = "wins" },
    { id = "memory",  name = "Memory",   sub = "Retrouvez les paires", color = Color(255, 107, 107), icon = "star",      best = "moves" },
}
local GM_LABEL = {
    ["2048"] = { "Score", "Record" }, mines = { "Mines", "Record" }, snake = { "Score", "Record" },
    morpion = { "Victoires", "Vous" }, memory = { "Coups", "Record" },
}

local COL_TILE = {
    [0] = Color(58, 58, 62), [2] = Color(238, 228, 218), [4] = Color(237, 224, 200), [8] = Color(242, 177, 121),
    [16] = Color(245, 149, 99), [32] = Color(246, 124, 95), [64] = Color(246, 94, 59), [128] = Color(237, 207, 114),
    [256] = Color(237, 204, 97), [512] = Color(237, 200, 80), [1024] = Color(237, 197, 63), [2048] = Color(237, 194, 46),
}
local COL_TILE_BIG = Color(60, 58, 50)
local COL_TILE_DARK = Color(119, 110, 101)
local COL_WIN = Color(48, 209, 88, 70)
local COL_MEM_DONE = Color(30, 90, 50)
local COL_SNAKE_HEAD = Color(120, 230, 140)
local COL_MINE_N = {
    Color(80, 150, 255), Color(60, 200, 110), Color(255, 90, 80), Color(170, 110, 255),
    Color(255, 160, 50), Color(60, 210, 210), Color(230, 230, 230), Color(150, 150, 150),
}
local MEM_ICONS = { "heart", "award", "box", "tag", "flag", "shield", "users", "lock" }

-- ---------------------------------------------------------------------
-- Records

local function Scores()
    local t = SunsetPhone.Settings.scores
    return istable(t) and t or {}
end

local function Best(sId) return tonumber(Scores()[sId]) or 0 end

local function Record(sId, iValue, bLowerIsBetter)
    local tScores = table.Copy(Scores())
    local iCur = tonumber(tScores[sId]) or 0
    if iCur == 0 or (bLowerIsBetter and iValue < iCur) or (not bLowerIsBetter and iValue > iCur) then
        tScores[sId] = iValue
        K.SaveSettings({ scores = tScores })
    end
end

local function BestLabel(g)
    local v = Best(g.id)
    if v == 0 then return nil end
    if g.best == "time" then return "Record " .. v .. " s" end
    if g.best == "moves" then return "Record " .. v .. " coups" end
    if g.best == "wins" then return v .. " victoire" .. (v > 1 and "s" or "") end
    return "Record " .. v
end

-- Textes de la barre du jeu (recalcules apres chaque coup, jamais dans un Paint)
local function Say(sMsg, sKind)
    local gm = S.gm
    gm.sMsg = sMsg or ""
    gm.cMsg = (sKind == "win") and COL.Green or ((sKind == "lose") and COL.Red or COL.Grey)
end

local function Stats(v1, v2)
    S.gm.sS1 = tostring(v1)
    S.gm.sS2 = tostring(v2)
end

-- ---------------------------------------------------------------------
-- 2048

local G2 = {}

function G2.Add()
    local b, tFree = S.gm.b, {}
    for i = 1, 16 do if b[i] == 0 then tFree[#tFree + 1] = i end end
    if #tFree == 0 then return end
    b[tFree[math.random(#tFree)]] = (math.random() < 0.9) and 2 or 4
end

function G2.Stuck()
    local b = S.gm.b
    for i = 0, 15 do
        local v = b[i + 1]
        if v == 0 then return false end
        local r, c = math.floor(i / 4), i % 4
        if c < 3 and v == b[i + 2] then return false end
        if r < 3 and v == b[i + 5] then return false end
    end
    return true
end

function G2.Refresh()
    Stats(S.gm.score, Best("2048"))
    if S.gm.over then Say("Perdu ! Touchez Rejouer.", "lose") else Say("") end
end

function G2.New()
    S.gm = { game = "2048", b = {}, score = 0, over = false }
    for i = 1, 16 do S.gm.b[i] = 0 end
    G2.Add()
    G2.Add()
    G2.Refresh()
end

-- iDir : 0 haut, 1 droite, 2 bas, 3 gauche
function G2.Move(iDir)
    local gm = S.gm
    if gm.over then return end
    local b, bMoved = gm.b, false
    for k = 0, 3 do
        local tCells = {}
        for j = 0, 3 do
            local r, c
            if iDir == 3 then r, c = k, j
            elseif iDir == 1 then r, c = k, 3 - j
            elseif iDir == 0 then r, c = j, k
            else r, c = 3 - j, k end
            tCells[#tCells + 1] = r * 4 + c + 1
        end
        local tVals = {}
        for a = 1, 4 do if b[tCells[a]] ~= 0 then tVals[#tVals + 1] = b[tCells[a]] end end
        local tOut, v = {}, 1
        while v <= #tVals do
            if tVals[v] == tVals[v + 1] then
                tOut[#tOut + 1] = tVals[v] * 2
                gm.score = gm.score + tVals[v] * 2
                v = v + 2
            else
                tOut[#tOut + 1] = tVals[v]
                v = v + 1
            end
        end
        for o = 1, 4 do
            local iNew = tOut[o] or 0
            if b[tCells[o]] ~= iNew then bMoved = true end
            b[tCells[o]] = iNew
        end
    end
    if bMoved then G2.Add() end
    if G2.Stuck() then
        gm.over = true
        Record("2048", gm.score, false)
    end
    G2.Refresh()
end

function G2.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 5) / 4)
    local x0, y0 = math.floor((w - iSize) / 2), 0
    draw.RoundedBox(U.p8, x0, y0, iSize, iSize, COL.Card)
    for i = 0, 15 do
        local v = gm.b[i + 1]
        local x = x0 + iGap + (i % 4) * (iCell + iGap)
        local y = y0 + iGap + math.floor(i / 4) * (iCell + iGap)
        draw.RoundedBox(U.p5, x, y, iCell, iCell, COL_TILE[v] or COL_TILE_BIG)
        if v > 0 then
            local sFont = (v < 100) and FNT.M2 or FNT.B12
            draw.SimpleText(tNum[v], sFont, x + iCell / 2, y + iCell / 2, (v <= 4) and COL_TILE_DARK or COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- glisser du doigt (de la souris) sur la grille
function G2.Press(self)
    self.iSX, self.iSY = self:CursorPos()
end

function G2.Release(self)
    if not self.iSX then return end
    local x, y = self:CursorPos()
    local dx, dy = x - self.iSX, y - self.iSY
    self.iSX = nil
    if math.abs(dx) < 18 and math.abs(dy) < 18 then return end
    G2.Move(math.abs(dx) > math.abs(dy) and (dx > 0 and 1 or 3) or (dy > 0 and 2 or 0))
end

-- ---------------------------------------------------------------------
-- Demineur

local MN = { W = 8, N = 10 }

function MN.Refresh()
    local gm = S.gm
    Stats(gm.left, Best("mines") > 0 and (Best("mines") .. " s") or "-")
    if gm.over then Say(gm.win and "Gagné !" or "Boum ! Perdu.", gm.win and "win" or "lose") else Say(gm.flagMode and "Mode drapeau : touchez une case pour la marquer." or "") end
end

function MN.New()
    local gm = { game = "mines", mine = {}, open = {}, flag = {}, cnt = {}, over = false, win = false, flagMode = false, start = 0, left = MN.N }
    S.gm = gm
    local iCells = MN.W * MN.W
    for i = 1, iCells do gm.mine[i], gm.open[i], gm.flag[i] = false, false, false end
    local iPlaced = 0
    while iPlaced < MN.N do
        local k = math.random(iCells)
        if not gm.mine[k] then
            gm.mine[k] = true
            iPlaced = iPlaced + 1
        end
    end
    -- nombre de mines voisines, calcule une fois
    for i = 0, iCells - 1 do
        local r, c, n = math.floor(i / MN.W), i % MN.W, 0
        for dr = -1, 1 do
            for dc = -1, 1 do
                local rr, cc = r + dr, c + dc
                if (dr ~= 0 or dc ~= 0) and rr >= 0 and rr < MN.W and cc >= 0 and cc < MN.W and gm.mine[rr * MN.W + cc + 1] then n = n + 1 end
            end
        end
        gm.cnt[i + 1] = n
    end
    MN.Refresh()
end

function MN.Reveal(i)
    local gm = S.gm
    if gm.open[i] or gm.flag[i] then return end
    gm.open[i] = true
    if gm.cnt[i] > 0 then return end
    local r, c = math.floor((i - 1) / MN.W), (i - 1) % MN.W
    for dr = -1, 1 do
        for dc = -1, 1 do
            local rr, cc = r + dr, c + dc
            if rr >= 0 and rr < MN.W and cc >= 0 and cc < MN.W then MN.Reveal(rr * MN.W + cc + 1) end
        end
    end
end

function MN.Tap(i, bFlag)
    local gm = S.gm
    if gm.over then return end
    if gm.start == 0 then gm.start = RealTime() end
    if gm.flagMode or bFlag then
        if gm.open[i] then return end
        gm.flag[i] = not gm.flag[i]
        gm.left = gm.left + (gm.flag[i] and -1 or 1)
    elseif gm.mine[i] then
        gm.over = true
    else
        MN.Reveal(i)
    end
    local iHidden = 0
    for k = 1, MN.W * MN.W do if not gm.open[k] and not gm.mine[k] then iHidden = iHidden + 1 end end
    if iHidden == 0 and not gm.over then
        gm.over, gm.win = true, true
        Record("mines", math.max(1, math.Round(RealTime() - gm.start)), true)
    end
    MN.Refresh()
end

function MN.Paint(self, w, h)
    local gm = S.gm
    local iGap = math.max(1, R(0.15))
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * (MN.W - 1)) / MN.W)
    local x0 = math.floor((w - (iCell * MN.W + iGap * (MN.W - 1))) / 2)
    local iI = math.floor(iCell * 0.55)
    for i = 0, MN.W * MN.W - 1 do
        local k = i + 1
        local x = x0 + (i % MN.W) * (iCell + iGap)
        local y = math.floor(i / MN.W) * (iCell + iGap)
        local cx, cy = x + iCell / 2, y + iCell / 2
        if gm.over and gm.mine[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Red)
            SunsetUI.DrawIcon("alert", cx - iI / 2, cy - iI / 2, iI, COL.White)
        elseif gm.flag[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Card2)
            SunsetUI.DrawIcon("flag", cx - iI / 2, cy - iI / 2, iI, COL.Orange)
        elseif gm.open[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Card)
            local n = gm.cnt[k]
            if n > 0 then draw.SimpleText(tNum[n], FNT.S1, cx, cy, COL_MINE_N[n], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        else
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Grey2)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Snake

local SN = { W = 13 }

function SN.Refresh()
    Stats(S.gm.score, Best("snake"))
    if S.gm.over then Say("Perdu ! Touchez Rejouer.", "lose") else Say("") end
end

function SN.Food()
    local gm = S.gm
    local tBusy = {}
    for _, p in ipairs(gm.sn) do tBusy[p.y * SN.W + p.x] = true end
    local tFree = {}
    for y = 0, SN.W - 1 do
        for x = 0, SN.W - 1 do
            if not tBusy[y * SN.W + x] then tFree[#tFree + 1] = { x = x, y = y } end
        end
    end
    gm.food = (#tFree > 0) and tFree[math.random(#tFree)] or nil
end

function SN.New()
    S.gm = { game = "snake", sn = { { x = 6, y = 6 } }, dx = 1, dy = 0, ndx = 1, ndy = 0, food = nil, score = 0, over = false, tCells = {} }
    SN.Food()
    SN.Refresh()
end

function SN.Tick()
    local gm = S.gm
    if gm.game ~= "snake" or gm.over then return end
    gm.dx, gm.dy = gm.ndx, gm.ndy
    local hx, hy = gm.sn[1].x + gm.dx, gm.sn[1].y + gm.dy
    local bDead = hx < 0 or hy < 0 or hx >= SN.W or hy >= SN.W
    if not bDead then
        for i = 1, #gm.sn - 1 do
            if gm.sn[i].x == hx and gm.sn[i].y == hy then bDead = true break end
        end
    end
    if bDead then
        gm.over = true
        Record("snake", gm.score, false)
        SN.Refresh()
        return
    end
    table.insert(gm.sn, 1, { x = hx, y = hy })
    if gm.food and hx == gm.food.x and hy == gm.food.y then
        gm.score = gm.score + 10
        SN.Food()
        SN.Refresh()
    else
        table.remove(gm.sn)
    end
end

function SN.Turn(dx, dy)
    local gm = S.gm
    if gm.game ~= "snake" or gm.over then return end
    if gm.dx == -dx and gm.dy == -dy then return end
    gm.ndx, gm.ndy = dx, dy
end

function SN.Paint(self, w, h)
    local gm = S.gm
    local iSize = math.min(w, h)
    local iCell = math.floor(iSize / SN.W)
    local iBoard = iCell * SN.W
    local x0 = math.floor((w - iBoard) / 2)
    draw.RoundedBox(U.p5, x0, 0, iBoard, iBoard, COL.Card)
    if gm.food then
        Circle(x0 + gm.food.x * iCell + iCell / 2, gm.food.y * iCell + iCell / 2, iCell * 0.4, COL.Red)
    end
    local tSn = gm.sn
    for i = 1, #tSn do
        local p = tSn[i]
        draw.RoundedBox(math.floor(iCell * 0.25), x0 + p.x * iCell + 1, p.y * iCell + 1, iCell - 2, iCell - 2, (i == 1) and COL_SNAKE_HEAD or COL.Green)
    end
end

-- ---------------------------------------------------------------------
-- Morpion (minimax : neuf cases, autant jouer parfaitement)

local TT = { LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } } }

function TT.Winner(b)
    for _, l in ipairs(TT.LINES) do
        if b[l[1]] ~= "" and b[l[1]] == b[l[2]] and b[l[2]] == b[l[3]] then return { who = b[l[1]], line = l } end
    end
end

function TT.Full(b)
    for i = 1, 9 do if b[i] == "" then return false end end
    return true
end

function TT.Score(b, sMe, sTurn)
    local w = TT.Winner(b)
    if w then return (w.who == sMe) and 1 or -1 end
    if TT.Full(b) then return 0 end
    local iBest = (sTurn == sMe) and -2 or 2
    for i = 1, 9 do
        if b[i] == "" then
            b[i] = sTurn
            local iSc = TT.Score(b, sMe, (sTurn == "X") and "O" or "X")
            b[i] = ""
            if sTurn == sMe then
                if iSc > iBest then iBest = iSc end
            elseif iSc < iBest then
                iBest = iSc
            end
        end
    end
    return iBest
end

function TT.AI()
    local b = S.gm.b
    local iBest, iMove = -2, nil
    for i = 1, 9 do
        if b[i] == "" then
            b[i] = "O"
            local iSc = TT.Score(b, "O", "X")
            b[i] = ""
            if iSc > iBest then iBest, iMove = iSc, i end
        end
    end
    if iMove then b[iMove] = "O" end
end

function TT.Refresh()
    local gm = S.gm
    Stats(Best("morpion"), "X")
    local sKind = gm.win and ((gm.win.who == "X") and "win" or "lose") or nil
    Say(gm.msg, sKind)
end

function TT.New()
    S.gm = { game = "morpion", b = { "", "", "", "", "", "", "", "", "" }, over = false, win = nil, msg = "", tWin = {} }
    TT.Refresh()
end

function TT.Tap(i)
    local gm = S.gm
    if gm.over or gm.b[i] ~= "" then return end
    gm.b[i] = "X"
    local w = TT.Winner(gm.b)
    if not w and not TT.Full(gm.b) then
        TT.AI()
        w = TT.Winner(gm.b)
    end
    if w then
        gm.over, gm.win = true, w
        for _, k in ipairs(w.line) do gm.tWin[k] = true end
        if w.who == "X" then
            Record("morpion", Best("morpion") + 1, false)
            gm.msg = "Gagné !"
        else
            gm.msg = "Perdu."
        end
    elseif TT.Full(gm.b) then
        gm.over = true
        gm.msg = "Match nul."
    end
    TT.Refresh()
end

function TT.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 2) / 3)
    local x0 = math.floor((w - (iCell * 3 + iGap * 2)) / 2)
    for i = 1, 9 do
        local x = x0 + ((i - 1) % 3) * (iCell + iGap)
        local y = math.floor((i - 1) / 3) * (iCell + iGap)
        draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Card)
        if gm.tWin[i] then draw.RoundedBox(U.p8, x, y, iCell, iCell, COL_WIN) end
        local s = gm.b[i]
        if s ~= "" then
            draw.SimpleText(s, FNT.M44, x + iCell / 2, y + iCell / 2, (s == "X") and COL.Blue or COL.Orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Memory

local MEM = {}

function MEM.Refresh()
    local gm = S.gm
    Stats(gm.moves, Best("memory") > 0 and Best("memory") or "-")
    if gm.over then Say("Terminé en " .. gm.moves .. " coups !", "win") else Say("") end
end

function MEM.New()
    local tDeck = {}
    for i = 1, #MEM_ICONS do
        tDeck[#tDeck + 1] = i
        tDeck[#tDeck + 1] = i
    end
    for j = #tDeck, 2, -1 do
        local k = math.random(j)
        tDeck[j], tDeck[k] = tDeck[k], tDeck[j]
    end
    S.gm = { game = "memory", deck = tDeck, up = {}, done = {}, moves = 0, over = false, wait = false }
    MEM.Refresh()
end

function MEM.Tap(i)
    local gm = S.gm
    if gm.wait or gm.done[i] or gm.up[1] == i or gm.over then return end
    gm.up[#gm.up + 1] = i
    if #gm.up == 2 then
        gm.moves = gm.moves + 1
        local a, b = gm.up[1], gm.up[2]
        if gm.deck[a] == gm.deck[b] then
            gm.done[a], gm.done[b] = true, true
            gm.up = {}
            local iLeft = 0
            for k = 1, #gm.deck do if not gm.done[k] then iLeft = iLeft + 1 end end
            if iLeft == 0 then
                gm.over = true
                Record("memory", gm.moves, true)
            end
        else
            -- les deux cartes restent visibles un instant
            gm.wait = true
            timer.Simple(0.7, function()
                if S.gm ~= gm then return end
                gm.up = {}
                gm.wait = false
            end)
        end
    end
    MEM.Refresh()
end

function MEM.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 3) / 4)
    local x0 = math.floor((w - (iCell * 4 + iGap * 3)) / 2)
    local iI = math.floor(iCell * 0.5)
    for i = 1, #gm.deck do
        local x = x0 + ((i - 1) % 4) * (iCell + iGap)
        local y = math.floor((i - 1) / 4) * (iCell + iGap)
        local bShown = gm.done[i] or gm.up[1] == i or gm.up[2] == i
        if gm.done[i] then
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL_MEM_DONE)
        elseif bShown then
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Card2)
        else
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Blue)
        end
        if bShown then
            SunsetUI.DrawIcon(MEM_ICONS[gm.deck[i]], x + (iCell - iI) / 2, y + (iCell - iI) / 2, iI, COL.White)
        else
            draw.SimpleText("?", FNT.M2, x + iCell / 2, y + iCell / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Ecran

local START = { ["2048"] = G2.New, mines = MN.New, snake = SN.New, morpion = TT.New, memory = MEM.New }
local PAINT = { ["2048"] = G2.Paint, mines = MN.Paint, snake = SN.Paint, morpion = TT.Paint, memory = MEM.Paint }

-- Case touchee sur une grille carree (iCols colonnes), ou nil
local function CellAt(self, iCols)
    if not self.iCell then return end
    local x, y = self:CursorPos()
    local iStep = self.iCell + self.iGap
    local c, r = math.floor((x - self.x0) / iStep), math.floor(y / iStep)
    if c < 0 or r < 0 or c >= iCols or r >= iCols then return end
    if (x - self.x0) - c * iStep > self.iCell or y - r * iStep > self.iCell then return end
    return r * iCols + c + 1
end

local function GameById(sId)
    for _, g in ipairs(GAMES) do if g.id == sId then return g end end
end

local function PaintStatsBar(self, w, h)
    local gm = S.gm
    local lab = self.tLab
    local iGap = U.p6
    local iW = math.floor((w - iGap) / 2)
    for i = 1, 2 do
        local x = (i - 1) * (iW + iGap)
        draw.RoundedBox(U.listR, x, 0, iW, h, COL.Card)
        draw.SimpleText(lab[i], FNT.M7, x + iW / 2, U.p5, COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText((i == 1) and (gm.sS1 or "0") or (gm.sS2 or "0"), FNT.B12, x + iW / 2, h - U.p5, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end

local function PaintMsg(self, w, h)
    local gm = S.gm
    if gm.sMsg and gm.sMsg ~= "" then draw.SimpleText(gm.sMsg, FNT.S1, w / 2, h / 2, gm.cMsg or COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
end

local function PaintArrow(self, w, h)
    draw.RoundedBox(U.p8, 0, 0, w, h, self:IsDown() and COL.Card2 or COL.Card)
    local iI = math.floor(math.min(w, h) * 0.5)
    SunsetUI.DrawIcon(self.sIcon, (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

-- Croix de boutons fleches (haut, gauche, bas, droite)
local function AddPad(vParent, fcDir)
    local p = vParent:Add("DPanel")
    p:Dock(BOTTOM)
    p:DockMargin(0, U.p6, 0, 0)
    local iKey = R(3.2)
    p:SetTall(iKey * 2 + U.p4)
    p.Paint = NoPaint
    local tKeys = {}
    for _, t in ipairs({ { 0, "chevu" }, { 3, "chevl" }, { 2, "chev" }, { 1, "chevr" } }) do
        local b = p:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetSize(iKey, iKey)
        b.sIcon = t[2]
        b.DoClick = function() fcDir(t[1]) end
        b.Paint = PaintArrow
        tKeys[#tKeys + 1] = b
    end
    function p:PerformLayout(w)
        local cx = math.floor((w - iKey) / 2)
        tKeys[1]:SetPos(cx, 0)
        tKeys[2]:SetPos(cx - iKey - U.p4, iKey + U.p4)
        tKeys[3]:SetPos(cx, iKey + U.p4)
        tKeys[4]:SetPos(cx + iKey + U.p4, iKey + U.p4)
    end
    return p
end

local function BuildGame(ctx, g)
    local sId = g.id
    if not istable(S.gm) or S.gm.game ~= sId then START[sId]() end
    Header(ctx, g.name, { back = "Jeux", action = "Rejouer", onAction = function() START[sId]() end })

    local vBody = ctx.vApp:Add("DPanel")
    vBody:Dock(FILL)
    vBody:DockMargin(U.p10, U.p2, U.p10, U.homeZone)
    vBody.Paint = NoPaint

    local vStats = vBody:Add("DPanel")
    vStats:Dock(TOP)
    vStats:SetTall(FontH("M7") + FontH("B12") + U.p5 * 2 + U.p2)
    vStats.tLab = GM_LABEL[sId]
    vStats.Paint = PaintStatsBar

    local vMsg = vBody:Add("DPanel")
    vMsg:Dock(TOP)
    vMsg:SetTall(FontH("S1") + U.p8)
    vMsg.Paint = PaintMsg

    -- commandes sous la grille
    if sId == "2048" then
        AddPad(vBody, G2.Move)
    elseif sId == "snake" then
        AddPad(vBody, function(iDir)
            SN.Turn((iDir == 3) and -1 or ((iDir == 1) and 1 or 0), (iDir == 0) and -1 or ((iDir == 2) and 1 or 0))
        end)
        ctx.fTickEvery = 0.2
        ctx.fcTick = SN.Tick
    elseif sId == "mines" then
        local vFlag = vBody:Add("DPanel")
        vFlag:Dock(BOTTOM)
        vFlag:DockMargin(0, U.p6, 0, 0)
        vFlag:SetTall(U.btnH)
        vFlag.Paint = NoPaint
        local b = AddButton(vFlag, "", "grey", function()
            S.gm.flagMode = not S.gm.flagMode
            MN.Refresh()
        end)
        b:Dock(FILL)
        function b:Think()
            local bOn = S.gm.flagMode == true
            self.sStyle = bOn and "blue" or "grey"
            self.sLabel = bOn and "Mode drapeau activé" or "Poser un drapeau (ou clic droit)"
        end
    end

    local vBoard = vBody:Add("DPanel")
    vBoard:Dock(FILL)
    vBoard:SetCursor("hand")
    vBoard.Paint = PAINT[sId]
    function vBoard:OnMousePressed(iCode)
        LP.Blur()
        if sId == "2048" then G2.Press(self) return end
        if sId == "snake" then return end
        local iCols = (sId == "mines") and MN.W or ((sId == "morpion") and 3 or 4)
        local i = CellAt(self, iCols)
        if not i then return end
        if sId == "mines" then MN.Tap(i, iCode == MOUSE_RIGHT)
        elseif sId == "morpion" then TT.Tap(i)
        else MEM.Tap(i) end
    end
    function vBoard:OnMouseReleased()
        if sId == "2048" then G2.Release(self) end
    end
end

SCREENS.games = function(ctx)
    if S.sub and S.sub.name == "g" then
        local g = GameById(S.sub.param)
        if g then BuildGame(ctx, g) return end
        S.sub = nil
    end
    Header(ctx, "Jeux")
    Scroll(ctx, function(v)
        AddText(v, "Cinq jeux pour patienter. Les records restent sur votre téléphone.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
        local vList = AddList(v)
        for _, g in ipairs(GAMES) do
            local sId = g.id
            AddRow(vList, { icon = g.icon, iconBg = g.color, title = g.name, sub = g.sub, right = BestLabel(g), chev = true,
                onClick = function()
                    S.sub = { name = "g", param = sId }
                    LP.Render()
                end })
        end
        AddSpace(v, U.p10)
    end)
end

