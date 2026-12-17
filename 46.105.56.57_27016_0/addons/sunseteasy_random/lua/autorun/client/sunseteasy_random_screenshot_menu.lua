-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/client/sunseteasy_random_screenshot_menu.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  "!screen" — partie CLIENT : le menu de sélection et la capture.
--
--  Deux rôles bien distincts dans ce fichier :
--    1) chez l'ADMIN : afficher la liste des joueurs et demander une
--       capture au serveur quand il clique sur l'un d'eux ;
--    2) chez la CIBLE : capturer l'écran et renvoyer l'image au serveur.
--
--  Tout le monde reçoit ce fichier (c'est obligatoire : n'importe qui
--  peut être la cible d'une capture). Il ne contient donc AUCUNE URL de
--  webhook ni aucun secret — l'envoi Discord se fait côté serveur.
--
--  POURQUOI LA CAPTURE PASSE PAR "PostRender" : render.Capture lit le
--  tampon d'image du moteur, il n'a de contenu qu'une fois la frame
--  dessinée. Appelé ailleurs, on récupère du noir.
--
--  POURQUOI ON DÉCOUPE : un net message est plafonné à 64 ko, et une
--  capture 1080p en fait ~150. On envoie donc l'image par morceaux,
--  espacés pour ne pas saturer le canal réseau du client.
-- =====================================================================

local CHUNK_SIZE = 20000 -- octets par net message (marge sous les 64 ko)
local CHUNK_DELAY = 0.05 -- secondes entre deux morceaux

-- Palette Sunset (navy + orange/corail), cohérente avec le reste des UI.
local THEME = {
    bg      = Color(16, 22, 38),
    panel   = Color(24, 32, 52),
    row     = Color(32, 42, 66),
    rowHover= Color(46, 60, 92),
    accent  = Color(255, 138, 76),
    text    = Color(235, 240, 250),
    dim     = Color(150, 162, 185),
}

surface.CreateFont("SunsetScreenTitle", { font = "Roboto", size = 21, weight = 700 })
surface.CreateFont("SunsetScreenName",  { font = "Roboto", size = 18, weight = 600 })
surface.CreateFont("SunsetScreenInfo",  { font = "Roboto", size = 14, weight = 500 })

-- =====================================================================
--  CIBLE : capture et envoi
-- =====================================================================

local function sendCapture(id, data)
    local total = math.ceil(#data / CHUNK_SIZE)
    local index = 0

    timer.Create("sunseteasy_screen_send_" .. id, CHUNK_DELAY, total, function()
        index = index + 1

        local part = string.sub(data, (index - 1) * CHUNK_SIZE + 1, index * CHUNK_SIZE)

        net.Start("sunseteasy_screen_chunk")
            net.WriteUInt(id, 16)
            net.WriteUInt(index, 16)
            net.WriteUInt(total, 16)
            net.WriteUInt(#part, 16)
            net.WriteData(part, #part)
        net.SendToServer()
    end)
end

net.Receive("sunseteasy_screen_capture", function()
    local id      = net.ReadUInt(16)
    local quality = net.ReadUInt(8)

    -- On capture à la toute fin de la frame suivante, puis on se retire.
    hook.Add("PostRender", "sunseteasy_screen_capture", function()
        hook.Remove("PostRender", "sunseteasy_screen_capture")

        local ok, data = pcall(render.Capture, {
            format  = "jpeg",
            quality = quality,
            x = 0, y = 0,
            w = ScrW(), h = ScrH(),
            alpha = false,
        })

        if ok and isstring(data) and data ~= "" then
            sendCapture(id, data)
        end
    end)
end)

-- =====================================================================
--  ADMIN : menu de sélection
-- =====================================================================

local function requestScreen(target)
    net.Start("sunseteasy_screen_request")
        net.WriteEntity(target)
    net.SendToServer()
end

-- Une ligne = un joueur. Clic gauche n'importe où = demande de capture.
local function buildRow(parent, ply, onPicked)
    local row = parent:Add("DButton")
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, 6)
    row:SetTall(52)
    row:SetText("")

    row.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and THEME.rowHover or THEME.row)

        if self:IsHovered() then
            surface.SetDrawColor(THEME.accent)
            surface.DrawRect(0, 0, 3, h)
        end

        if not IsValid(ply) then return end

        draw.SimpleText(ply:Nick(), "SunsetScreenName", 14, 10, THEME.text)
        draw.SimpleText(ply:SteamID() .. "  ·  " .. ply:GetUserGroup()
            .. "  ·  " .. (team.GetName(ply:Team()) or "?"),
            "SunsetScreenInfo", 14, 30, THEME.dim)

        draw.SimpleText("SCREEN", "SunsetScreenInfo", w - 14, h * 0.5,
            THEME.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    row.DoClick = function()
        if not IsValid(ply) then return end
        surface.PlaySound("buttons/button15.wav")
        requestScreen(ply)
        onPicked(ply)
    end

    return row
end

local function openMenu()
    local frame = vgui.Create("DFrame")
    frame:SetSize(520, 620)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    frame.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, THEME.bg)
        draw.RoundedBox(0, 0, 46, w, 2, THEME.accent)
        draw.SimpleText("SCREENSHOT JOUEUR", "SunsetScreenTitle", 18, 14, THEME.accent)
    end

    local close = frame:Add("DButton")
    close:SetSize(32, 32)
    close:SetPos(520 - 42, 8)
    close:SetText("")
    close.Paint = function(self, w, h)
        draw.SimpleText("✕", "SunsetScreenTitle", w * 0.5, h * 0.5,
            self:IsHovered() and THEME.accent or THEME.dim,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() frame:Close() end

    local status = frame:Add("DLabel")
    status:Dock(BOTTOM)
    status:DockMargin(18, 6, 18, 12)
    status:SetTall(20)
    status:SetFont("SunsetScreenInfo")
    status:SetTextColor(THEME.dim)
    status:SetText("Clique sur un joueur pour capturer son écran.")

    local search = frame:Add("DTextEntry")
    search:Dock(TOP)
    search:DockMargin(18, 58, 18, 8)
    search:SetTall(30)
    search:SetFont("SunsetScreenInfo")
    search:SetPlaceholderText("Rechercher un joueur…")

    local list = frame:Add("DScrollPanel")
    list:Dock(FILL)
    list:DockMargin(18, 0, 18, 0)

    local function refresh(filter)
        list:Clear()

        local players = player.GetHumans()
        table.sort(players, function(a, b)
            return string.lower(a:Nick()) < string.lower(b:Nick())
        end)

        filter = string.lower(filter or "")
        local shown = 0

        for _, ply in ipairs(players) do
            local haystack = string.lower(ply:Nick() .. " " .. ply:SteamID())

            if filter == "" or string.find(haystack, filter, 1, true) then
                shown = shown + 1
                buildRow(list, ply, function(picked)
                    status:SetText("Capture demandée à " .. picked:Nick() .. "… (réponse dans le chat)")
                    status:SetTextColor(THEME.accent)
                end)
            end
        end

        if shown == 0 then
            local empty = list:Add("DLabel")
            empty:Dock(TOP)
            empty:SetTall(40)
            empty:SetFont("SunsetScreenInfo")
            empty:SetTextColor(THEME.dim)
            empty:SetText("Aucun joueur ne correspond.")
        end
    end

    search.OnChange = function(self) refresh(self:GetValue()) end
    refresh("")

    -- La liste bouge (déco / reco) : on la reconstruit tant que le menu est ouvert.
    timer.Create("sunseteasy_screen_menu_refresh", 3, 0, function()
        if not IsValid(frame) then
            timer.Remove("sunseteasy_screen_menu_refresh")
            return
        end
        refresh(search:GetValue())
    end)

    frame.OnClose = function()
        timer.Remove("sunseteasy_screen_menu_refresh")
    end
end

net.Receive("sunseteasy_screen_open", openMenu)

