-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/cl_texte.lua
--[[
    Sunset Logs - outils du panel (client) : couleurs, polices, unités, texte enrichi

    Pour le panneau Lua (clients 32 bits : ils plantent à l'ouverture d'un Chromium).
    Polices et tailles du kit SunsetUI quand il est là (même rendu que les autres menus Sunset),
    sinon des polices de secours.
]]

SLogs = SLogs or {}
local S = SLogs
S.UI = S.UI or {}
local U = S.UI

-- --------------------------------------------------------------------------
-- Couleurs (palette des menus Sunset)
-- --------------------------------------------------------------------------
U.C = {
    Fond0 = Color(10, 13, 28), Fond1 = Color(15, 19, 38), Fond2 = Color(21, 26, 51),
    Haut = Color(20, 26, 54), Bas = Color(14, 16, 36), Cote = Color(11, 13, 30),
    Carte = Color(24, 27, 50), Carte2 = Color(33, 36, 57), Ligne = Color(26, 29, 51), Survol = Color(34, 37, 58),
    Trait = Color(35, 38, 59), Trait2 = Color(54, 57, 76),
    Txt = Color(238, 240, 255), Txt2 = Color(214, 218, 240), Gris = Color(154, 160, 195), Gris2 = Color(110, 116, 148),
    Acc1 = Color(255, 177, 85), Acc2 = Color(255, 122, 72), Acc3 = Color(255, 77, 109),
    Vert = Color(46, 230, 168), Rouge = Color(255, 93, 108), Or = Color(255, 194, 75), Bleu = Color(110, 170, 255),
    Noir = Color(0, 0, 0), Blanc = Color(255, 255, 255),
}
local C = U.C

function U.A(c, a) return Color(c.r, c.g, c.b, a) end

-- --------------------------------------------------------------------------
-- Unités et polices
-- --------------------------------------------------------------------------
function U.R(n)
    local SUI = SunsetUI
    if SUI and SUI.R then return SUI.R(n) end
    return math.Round(n * math.min(ScrH() / 52, ScrW() / 82))
end

local tPolices = {}
function U.F(sPoids, fRem)
    local SUI = SunsetUI
    if SUI and SUI.Font and Sunset and Sunset.CreateFont then return SUI.Font(sPoids, fRem) end
    local px = math.max(10, U.R(fRem))
    local k = sPoids .. px
    if not tPolices[k] then
        surface.CreateFont("SLogs_" .. k, {
            font = "Montserrat", extended = true, size = px,
            weight = (sPoids == "Bold" and 700) or (sPoids == "SemiBold" and 600) or 500,
        })
        tPolices[k] = true
    end
    return "SLogs_" .. k
end
hook.Add("OnScreenSizeChanged", "SLogs.Polices", function() tPolices = {} end)

function U.Texte(s, f, x, y, c, ax, ay)
    return draw.SimpleText(s, f, x, y, c, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function U.Taille(s, f)
    surface.SetFont(f)
    return surface.GetTextSize(s)
end

local tCoupe = {}
function U.Coupe(s, f, iMax)
    local k = f .. "\0" .. iMax .. "\0" .. s
    local r = tCoupe[k]
    if r then return r end
    surface.SetFont(f)
    if surface.GetTextSize(s) <= iMax then r = s
    else
        local n = #s
        while n > 0 do
            n = n - 1
            while n > 0 and bit.band(string.byte(s, n + 1) or 0, 0xC0) == 0x80 do n = n - 1 end
            if surface.GetTextSize(string.sub(s, 1, n) .. "…") <= iMax then break end
        end
        r = string.sub(s, 1, n) .. "…"
    end
    if table.Count(tCoupe) > 2000 then tCoupe = {} end
    tCoupe[k] = r
    return r
end

function U.Boite(r, x, y, w, h, c) draw.RoundedBox(r, x, y, w, h, c) end
function U.Cadre(r, x, y, w, h, cFond, cTrait)
    draw.RoundedBox(r, x, y, w, h, cTrait)
    draw.RoundedBox(math.max(r - 1, 0), x + 1, y + 1, w - 2, h - 2, cFond)
end

-- Fond de fenêtre : celui des menus Sunset (dégradé + liseré) si le kit est chargé
function U.Fenetre(r, x, y, w, h)
    local SUI = SunsetUI
    if SUI and SUI.DrawWindow then SUI.DrawWindow(r, x, y, w, h) return end
    draw.RoundedBox(r, x, y, w, h, C.Trait2)
    draw.RoundedBox(r, x + 1, y + 1, w - 2, h - 2, C.Bas)
end

-- Bandeau d'accent orange -> rose
local mGradR = Material("vgui/gradient-r")
function U.Accent(x, y, w, h)
    surface.SetDrawColor(C.Acc1)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
end

function U.Rond(cx, cy, r, c)
    draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, c)
end

-- --------------------------------------------------------------------------
-- Temps
-- --------------------------------------------------------------------------
function U.Heure(t)
    local sJour, sHier = os.date("%Y%m%d"), os.date("%Y%m%d", os.time() - 86400)
    local d = os.date("%Y%m%d", t)
    local s = os.date("%H:%M:%S", t)
    if d == sJour then return s end
    if d == sHier then return "hier " .. s end
    return os.date("%d/%m ", t) .. s
end

function U.Il(t)
    local n = math.max(0, os.time() - t)
    if n < 60 then return "à l'instant" end
    if n < 3600 then return "il y a " .. math.floor(n / 60) .. " min" end
    return "il y a " .. math.floor(n / 3600) .. " h " .. string.format("%02d", math.floor(n % 3600 / 60))
end

-- --------------------------------------------------------------------------
-- Texte enrichi (format décrit dans sv_base.lua)
--   segment = { type, texte, sid, metier }  type : 0 normal, 1 joueur, 4 en avant, 5 argent, 6 rouge
-- --------------------------------------------------------------------------
local tSegCache, nSegCache = {}, 0
function S.Segments(s)
    local r = tSegCache[s]
    if r then return r end
    r = {}
    local i, n = 1, #s
    while i <= n do
        local a = string.find(s, "[\1\4\5\6]", i)
        if not a then r[#r + 1] = { 0, string.sub(s, i) } break end
        if a > i then r[#r + 1] = { 0, string.sub(s, i, a - 1) } end
        local c = string.byte(s, a)
        local b = string.find(s, "\3", a + 1, true)
        if not b then r[#r + 1] = { 0, string.sub(s, a + 1) } break end
        local sIn = string.sub(s, a + 1, b - 1)
        if c == 1 then
            local sid, sReste = string.match(sIn, "^(%d*)\2(.*)$")
            local sNom, sJob = sReste or sIn, nil
            local p = sReste and string.find(sReste, "\2", 1, true)
            if p then sNom, sJob = string.sub(sReste, 1, p - 1), string.sub(sReste, p + 1) end
            r[#r + 1] = { 1, sNom, sid ~= "" and sid or nil, (sJob and sJob ~= "") and sJob or nil }
        else
            r[#r + 1] = { c, sIn }
        end
        i = b + 1
    end
    nSegCache = nSegCache + 1
    if nSegCache > 3000 then tSegCache, nSegCache = {}, 0 end
    tSegCache[s] = r
    return r
end

-- Texte brut (copie, recherche)
function S.Brut(s)
    local t = {}
    for _, g in ipairs(S.Segments(s)) do
        if g[1] == 1 then
            t[#t + 1] = g[2] .. (g[4] and (" (" .. g[4] .. ")") or "") .. (g[3] and (" [" .. g[3] .. "]") or "")
        else
            t[#t + 1] = g[2]
        end
    end
    return table.concat(t)
end

local tStyle = {
    [0] = { "Medium", "Txt2" }, [1] = { "Bold", "Txt" }, [4] = { "SemiBold", "Acc1" },
    [5] = { "Bold", "Vert" }, [6] = { "SemiBold", "Rouge" },
}

--[[
    Mise en page d'un texte enrichi sur une largeur donnée (mots coupés aux espaces).
    Renvoie { h = hauteur, l = { {x, y, texte, police, couleur, sid}, ... } }, mis en cache.
]]
local tMiseCache, nMiseCache = {}, 0
function U.MiseEnPage(s, iLarg, fRem, iMaxLignes)
    fRem = fRem or 0.72
    local k = s .. "\0" .. iLarg .. "\0" .. fRem .. "\0" .. (iMaxLignes or 0)
    local r = tMiseCache[k]
    if r then return r end
    local fLigne = U.R(fRem * 1.45)
    local tOut = {}
    local x, y, nLignes = 0, 0, 1
    local bCoupe = false
    local function Placer(sMot, sPolice, cCoul, sid, bJob)
        if bCoupe then return end
        surface.SetFont(sPolice)
        local w = surface.GetTextSize(sMot)
        if x + w > iLarg and x > 0 then
            if iMaxLignes and nLignes >= iMaxLignes then
                bCoupe = true
                tOut[#tOut + 1] = { x, y, "…", sPolice, C.Gris }
                return
            end
            x, y, nLignes = 0, y + fLigne, nLignes + 1
            sMot = string.gsub(sMot, "^%s+", "")
            w = surface.GetTextSize(sMot)
        end
        tOut[#tOut + 1] = { x, y, sMot, sPolice, cCoul, sid, w, bJob }
        x = x + w
    end
    for _, g in ipairs(S.Segments(s)) do
        local st = tStyle[g[1]] or tStyle[0]
        local sPolice, cCoul = U.F(st[1], fRem), C[st[2]]
        if g[1] == 1 then
            -- un nom de joueur ne se coupe pas
            Placer(g[2], sPolice, cCoul, g[3] or false)
            if g[4] then Placer(" (" .. g[4] .. ")", U.F("Medium", fRem * 0.92), C.Gris, nil, true) end
        else
            for sMot in string.gmatch(g[2], "%s*[^%s]+%s*") do
                Placer(sMot, sPolice, cCoul)
            end
            if not string.find(g[2], "[^%s]") and g[2] ~= "" then Placer(g[2], sPolice, cCoul) end
        end
    end
    r = { h = y + fLigne, l = tOut, fLigne = fLigne }
    nMiseCache = nMiseCache + 1
    if nMiseCache > 1500 then tMiseCache, nMiseCache = {}, 0 end
    tMiseCache[k] = r
    return r
end

-- Dessine une mise en page ; renvoie le SteamID survolé (ou nil). mx, my = souris dans le panel.
function U.Dessiner(mp, x0, y0, mx, my)
    local sSurvol
    for _, e in ipairs(mp.l) do
        local x, y, s, f, c, sid, w = e[1] + x0, e[2] + y0, e[3], e[4], e[5], e[6], e[7]
        if sid and mx and mx >= x and mx <= x + (w or 0) and my >= y and my <= y + mp.fLigne then
            sSurvol = sid
            surface.SetFont(f)
            surface.SetTextColor(C.Acc1)
            surface.SetTextPos(x, y)
            surface.DrawText(s)
            surface.SetDrawColor(C.Acc1)
            surface.DrawRect(x, y + mp.fLigne - U.R(0.28), w or 0, 1)
        else
            surface.SetFont(f)
            surface.SetTextColor(c)
            surface.SetTextPos(x, y)
            surface.DrawText(s)
        end
    end
    return sSurvol
end

-- --------------------------------------------------------------------------
-- Divers
-- --------------------------------------------------------------------------
function U.Copier(s, sMsg)
    SetClipboardText(s)
    notification.AddLegacy(sMsg or "Copié dans le presse-papiers", NOTIFY_GENERIC, 3)
    surface.PlaySound("buttons/button15.wav")
end

function U.Son(s) surface.PlaySound(s or "ui/buttonclick.wav") end

-- Menu clic droit sur un joueur
--   fnTous   : tous ses logs, toutes catégories (S.Menu.TousLogs)
--   fnFiltrer: ses logs dans les catégories choisies
--   fnAvec   : les logs entre lui et le joueur déjà filtré
function U.MenuJoueur(sid, sNom, fnTous, fnFiltrer, fnAvec)
    local m = DermaMenu()
    if fnTous then m:AddOption("Tous ses logs (toutes catégories)", function() fnTous(sid, sNom) end):SetIcon("icon16/report_magnify.png") end
    if fnFiltrer then m:AddOption("Ses logs dans les catégories choisies", function() fnFiltrer(sid, sNom) end):SetIcon("icon16/magnifier.png") end
    if fnAvec then m:AddOption("Logs entre lui et le joueur filtré", function() fnAvec(sid, sNom) end):SetIcon("icon16/group.png") end
    m:AddSpacer()
    m:AddOption("Copier le SteamID64", function() U.Copier(sid) end):SetIcon("icon16/page_copy.png")
    m:AddOption("Copier le SteamID", function() U.Copier(util.SteamIDFrom64(sid)) end):SetIcon("icon16/page_copy.png")
    if sNom then m:AddOption("Copier le nom", function() U.Copier(sNom) end):SetIcon("icon16/page_copy.png") end
    m:AddOption("Profil Steam", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. sid) end):SetIcon("icon16/world.png")
    m:Open()
end

-- Joueur connecté depuis un SteamID64
function U.JoueurDe(sid)
    for _, p in ipairs(player.GetAll()) do
        if p:SteamID64() == sid then return p end
    end
end

