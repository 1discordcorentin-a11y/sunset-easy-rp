-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/sunseteasy_random_lag_esp.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  "!lag" : VISUALISEUR D'ENTITÉS (superadmin uniquement).
--
--  Tape !lag en jeu -> tu vois les entités en surbrillance À TRAVERS LES
--  MURS, plus un repérage des ZONES les plus chargées de la map et le
--  classement des joueurs qui ont posé le plus d'entités.
--
--  POURQUOI CE N'EST PAS QU'UN SIMPLE WALLHACK CÔTÉ CLIENT : un client
--  ne connaît que les entités de son PVS (ce que le serveur lui envoie).
--  Un tas de 800 props à l'autre bout de la map n'existe tout simplement
--  pas dans son `ents.GetAll()`. Donc :
--    - le SERVEUR découpe la map en cellules et compte tout, puis envoie
--      les zones les plus chargées (position + nombre) -> c'est ça qui
--      permet de trouver le tas, même sans le voir ;
--    - le CLIENT dessine les entités proches en surbrillance (contour
--      + halo, sans test de profondeur = visible à travers les murs).
--
--  Le scan serveur ne tourne QUE quand au moins un admin regarde.
--
--  Fichier partagé (lua/autorun/) : la partie serveur et la partie
--  client sont séparées par SERVER / CLIENT plus bas.
-- =====================================================================

local CONFIG = {
    -- Ce qu'on tape dans le chat pour activer / désactiver.
    chatCommands = { ["!lag"] = true, ["/lag"] = true, ["!ent"] = true },

    -- --- Scan serveur ---
    cellSize     = 512, -- taille d'une cellule de la grille (units)
    maxCells     = 10,  -- nombre de zones envoyées (les plus chargées)
    minCellCount = 5,   -- on ignore les cellules en dessous de ce nombre
    maxOwners    = 8,   -- taille du classement des poseurs
    updateRate   = 1,   -- secondes entre deux scans

    -- --- Rendu client ---
    drawRadius = 4000, -- distance max d'affichage des entités (units)
    maxDrawn   = 500,  -- garde-fou : nombre max d'entités dessinées
    useHalo    = true, -- halo lumineux en plus du contour
    maxHalo    = 120,  -- le halo coûte cher : on le limite aux plus proches
    refreshRate = 0.3, -- secondes entre deux reconstructions de la liste

    -- Seuils de couleur d'une zone (nombre d'entités).
    warnAt   = 60,
    dangerAt = 150,
}

-- Classes ignorées dans le comptage : entités logiques de map, sans
-- existence physique. Sans ça, un `logic_auto` fait un faux point chaud.
local IGNORED_PREFIXES = {
    "info_", "logic_", "env_", "light", "path_", "filter_", "point_",
    "ambient_", "func_occluder", "shadow_control", "sky_camera", "water_lod",
    "gmod_hands", "predicted_viewmodel", "physgun_beam", "class C",
}

-- SUNSET PERF 24/09/2026 : resultat du filtre par CLASSE mis en cache (avant :
-- jusqu'a 16 string.sub par entite, a chaque scan de milliers d'entites).
local classCounted = {}

local function isClassCounted(class)
    local b = classCounted[class]
    if b ~= nil then return b end

    b = class ~= "worldspawn"
    if b then
        for i = 1, #IGNORED_PREFIXES do
            if string.sub(class, 1, #IGNORED_PREFIXES[i]) == IGNORED_PREFIXES[i] then
                b = false
                break
            end
        end
    end
    classCounted[class] = b
    return b
end

local function isCounted(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() then return false end

    if not isClassCounted(ent:GetClass() or "") then return false end

    -- Une arme tenue par un joueur n'est pas "posée sur la map".
    if ent:IsWeapon() and IsValid(ent:GetOwner()) then return false end

    return true
end

-- Propriétaire d'une entité en SteamID (FPP puis gProtect puis CPPI).
local function ownerSteamID(ent)
    if isstring(ent.FPPOwnerID) and ent.FPPOwnerID ~= "" then return ent.FPPOwnerID end
    if isstring(ent.gPOwner)    and ent.gPOwner    ~= "" then return ent.gPOwner end

    if isfunction(ent.CPPIGetOwner) then
        local owner = ent:CPPIGetOwner()
        if isstring(owner) and owner ~= "" then return owner end
        if IsValid(owner) and owner:IsPlayer() then return owner:SteamID() end
    end

    return nil
end

-- =====================================================================
--  SERVEUR : scan de la map et envoi aux admins qui regardent
-- =====================================================================

if SERVER then

util.AddNetworkString("sunseteasy_random_lag_esp")

local viewers = {} -- [joueur] = true

local function scan()
    local cells, cellList = {}, {}
    local owners = {}
    local total, owned = 0, 0

    local size = CONFIG.cellSize

    for _, ent in ipairs(ents.GetAll()) do
        if isCounted(ent) then
            total = total + 1

            local pos = ent:GetPos()
            -- Clé de cellule : la position arrondie à la grille.
            -- SUNSET PERF 24/09/2026 : cle NUMERIQUE (plus de concatenation de
            -- chaines par entite). Indices decales de 1024 (la map fait au plus
            -- ~128 cellules de large) puis combines en un entier exact < 2^33.
            local ix = math.floor(pos.x / size)
            local iy = math.floor(pos.y / size)
            local iz = math.floor(pos.z / size)
            local key = ((ix + 1024) * 2048 + (iy + 1024)) * 2048 + (iz + 1024)

            local cell = cells[key]
            if not cell then
                cell = {
                    pos = Vector(
                        (ix + 0.5) * size,
                        (iy + 0.5) * size,
                        (iz + 0.5) * size
                    ),
                    count = 0,
                    owned = 0,
                }
                cells[key] = cell
                cellList[#cellList + 1] = cell
            end

            cell.count = cell.count + 1

            local sid = ownerSteamID(ent)
            if sid then
                owned = owned + 1
                cell.owned = cell.owned + 1
                owners[sid] = (owners[sid] or 0) + 1
            end
        end
    end

    -- Zones les plus chargées.
    table.sort(cellList, function(a, b) return a.count > b.count end)

    -- Classement des poseurs.
    local ownerList = {}
    for sid, count in pairs(owners) do
        local ply = player.GetBySteamID(sid)
        ownerList[#ownerList + 1] = {
            label = IsValid(ply) and ply:Nick() or (sid .. " (hors ligne)"),
            count = count,
        }
    end
    table.sort(ownerList, function(a, b) return a.count > b.count end)

    return total, owned, cellList, ownerList
end

local function broadcast()
    -- On retire au passage ceux qui ont quitté ou perdu le grade.
    local targets = {}
    for ply in pairs(viewers) do
        if IsValid(ply) and ply:IsSuperAdmin() then
            targets[#targets + 1] = ply
        else
            viewers[ply] = nil
        end
    end

    if #targets == 0 then
        timer.Remove("sunseteasy_random_lag_esp")
        return
    end

    local total, owned, cellList, ownerList = scan()

    net.Start("sunseteasy_random_lag_esp")
        net.WriteBool(true)
        net.WriteUInt(total, 24)
        net.WriteUInt(owned, 24)

        local cellCount = math.min(#cellList, CONFIG.maxCells)
        -- On ne compte que les cellules au-dessus du seuil.
        while cellCount > 0 and cellList[cellCount].count < CONFIG.minCellCount do
            cellCount = cellCount - 1
        end

        net.WriteUInt(cellCount, 8)
        for i = 1, cellCount do
            net.WriteVector(cellList[i].pos)
            net.WriteUInt(cellList[i].count, 16)
            net.WriteUInt(cellList[i].owned, 16)
        end

        local ownerCount = math.min(#ownerList, CONFIG.maxOwners)
        net.WriteUInt(ownerCount, 8)
        for i = 1, ownerCount do
            net.WriteString(ownerList[i].label)
            net.WriteUInt(ownerList[i].count, 16)
        end
    net.Send(targets)
end

local function setViewing(ply, on)
    if on then
        viewers[ply] = true

        if not timer.Exists("sunseteasy_random_lag_esp") then
            timer.Create("sunseteasy_random_lag_esp", CONFIG.updateRate, 0, broadcast)
        end

        broadcast() -- premier envoi immédiat, sans attendre le tick
        ply:ChatPrint("[Sunset] Visualiseur d'entités ACTIVÉ (retape la commande pour couper).")
    else
        viewers[ply] = nil

        net.Start("sunseteasy_random_lag_esp")
            net.WriteBool(false)
        net.Send(ply)

        ply:ChatPrint("[Sunset] Visualiseur d'entités coupé.")
    end
end

local function toggle(ply)
    if not IsValid(ply) or not ply:IsSuperAdmin() then return end
    setViewing(ply, not viewers[ply])
end

hook.Add("PlayerSay", "sunseteasy_random_lag_esp", function(ply, text)
    if not CONFIG.chatCommands[string.lower(string.Trim(text))] then return end
    if not ply:IsSuperAdmin() then return end -- silencieux : les autres voient un message normal

    toggle(ply)
    return ""
end)

concommand.Add("sunset_lag", toggle)

hook.Add("PlayerDisconnected", "sunseteasy_random_lag_esp", function(ply)
    viewers[ply] = nil
end)

end -- SERVER

-- =====================================================================
--  CLIENT : rendu
-- =====================================================================

if CLIENT then

-- Palette Sunset (navy + orange/corail), cf. le reste des UI du serveur.
local THEME = {
    panel   = Color(16, 22, 38, 235),
    border  = Color(255, 138, 76, 200),
    text    = Color(235, 240, 250),
    dim     = Color(150, 162, 185),
    ok      = Color(90, 200, 130),
    warn    = Color(255, 176, 64),
    danger  = Color(255, 86, 86),
    entity  = Color(255, 138, 76, 190),
}

surface.CreateFont("SunsetLagTitle", { font = "Roboto", size = 19, weight = 700 })
surface.CreateFont("SunsetLagText",  { font = "Roboto", size = 16, weight = 500 })
surface.CreateFont("SunsetLagBig",   { font = "Roboto", size = 26, weight = 800 })

local active = false
local data   = { total = 0, owned = 0, cells = {}, owners = {} }
local drawn  = {} -- entités à contourer, reconstruit toutes les refreshRate

local function heatColor(count)
    if count >= CONFIG.dangerAt then return THEME.danger end
    if count >= CONFIG.warnAt   then return THEME.warn end
    return THEME.ok
end

net.Receive("sunseteasy_random_lag_esp", function()
    active = net.ReadBool()

    if not active then
        data  = { total = 0, owned = 0, cells = {}, owners = {} }
        drawn = {}
        return
    end

    local new = { cells = {}, owners = {} }
    new.total = net.ReadUInt(24)
    new.owned = net.ReadUInt(24)

    for i = 1, net.ReadUInt(8) do
        new.cells[i] = {
            pos   = net.ReadVector(),
            count = net.ReadUInt(16),
            owned = net.ReadUInt(16),
        }
    end

    for i = 1, net.ReadUInt(8) do
        new.owners[i] = {
            label = net.ReadString(),
            count = net.ReadUInt(16),
        }
    end

    data = new
end)

-- Reconstruction périodique de la liste à dessiner : on ne veut pas
-- refiltrer ents.GetAll() à chaque frame.
timer.Create("sunseteasy_random_lag_esp_refresh", CONFIG.refreshRate, 0, function()
    if not active then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local eyes = ply:EyePos()
    local maxDistSqr = CONFIG.drawRadius * CONFIG.drawRadius
    local list = {}

    for _, ent in ipairs(ents.GetAll()) do
        if isCounted(ent) and ent ~= ply then
            local d = eyes:DistToSqr(ent:GetPos())
            if d < maxDistSqr then
                list[#list + 1] = { ent = ent, dist = d }
            end
        end
    end

    -- On trie AVANT de couper : le garde-fou doit garder les plus proches,
    -- pas les premières rencontrées dans ents.GetAll().
    table.sort(list, function(a, b) return a.dist < b.dist end)
    for i = #list, CONFIG.maxDrawn + 1, -1 do list[i] = nil end

    drawn = list
end)

-- Contours + zones, dessinés SANS test de profondeur = à travers les murs.
hook.Add("PostDrawTranslucentRenderables", "sunseteasy_random_lag_esp", function(_, skybox)
    if not active or skybox then return end

    cam.IgnoreZ(true)

    for i = 1, #drawn do
        local ent = drawn[i].ent
        if IsValid(ent) then
            render.DrawWireframeBox(ent:GetPos(), ent:GetAngles(),
                ent:OBBMins(), ent:OBBMaxs(), THEME.entity, true)
        end
    end

    -- Le cube d'une zone chargée : gros repère visible de loin.
    local half = CONFIG.cellSize * 0.5
    local mins, maxs = Vector(-half, -half, -half), Vector(half, half, half)

    for i = 1, #data.cells do
        local cell = data.cells[i]
        render.DrawWireframeBox(cell.pos, angle_zero, mins, maxs,
            heatColor(cell.count), true)
    end

    cam.IgnoreZ(false)
end)

if CONFIG.useHalo then
    hook.Add("PreDrawHalos", "sunseteasy_random_lag_esp", function()
        if not active or #drawn == 0 then return end

        local list = {}
        for i = 1, math.min(#drawn, CONFIG.maxHalo) do
            if IsValid(drawn[i].ent) then list[#list + 1] = drawn[i].ent end
        end

        if #list == 0 then return end
        -- Dernier argument = ignoreZ : le halo traverse les murs.
        halo.Add(list, THEME.entity, 2, 2, 1, true, true)
    end)
end

-- Étiquette au-dessus de chaque zone + panneau récapitulatif.
hook.Add("HUDPaint", "sunseteasy_random_lag_esp", function()
    if not active then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local eyes = ply:EyePos()

    -- --- Étiquettes des zones, dans le monde ---
    for i = 1, #data.cells do
        local cell = data.cells[i]
        local screen = cell.pos:ToScreen()

        if screen.visible then
            local color = heatColor(cell.count)
            local dist  = math.floor(eyes:Distance(cell.pos))

            draw.SimpleTextOutlined(cell.count, "SunsetLagBig", screen.x, screen.y,
                color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
            draw.SimpleTextOutlined(dist .. "u  (" .. cell.owned .. " posées)",
                "SunsetLagText", screen.x, screen.y + 20,
                THEME.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        end
    end

    -- --- Panneau ---
    local x, y = 24, 140
    local w = 300
    local h = 120 + math.max(#data.cells, 1) * 20 + math.max(#data.owners, 1) * 20

    draw.RoundedBox(6, x, y, w, h, THEME.panel)
    surface.SetDrawColor(THEME.border)
    surface.DrawOutlinedRect(x, y, w, h, 1)

    local cy = y + 12
    draw.SimpleText("VISUALISEUR D'ENTITÉS", "SunsetLagTitle", x + 14, cy, THEME.border)
    cy = cy + 24

    draw.SimpleText(data.total .. " entités sur la map  ·  " .. data.owned .. " posées par des joueurs",
        "SunsetLagText", x + 14, cy, THEME.text)
    cy = cy + 26

    draw.SimpleText("ZONES LES PLUS CHARGÉES", "SunsetLagText", x + 14, cy, THEME.dim)
    cy = cy + 20

    if #data.cells == 0 then
        draw.SimpleText("aucune zone notable", "SunsetLagText", x + 22, cy, THEME.dim)
        cy = cy + 20
    end

    for i = 1, #data.cells do
        local cell = data.cells[i]
        draw.SimpleText(cell.count .. " entités", "SunsetLagText", x + 22, cy, heatColor(cell.count))
        draw.SimpleText(math.floor(eyes:Distance(cell.pos)) .. "u", "SunsetLagText",
            x + w - 14, cy, THEME.dim, TEXT_ALIGN_RIGHT)
        cy = cy + 20
    end

    cy = cy + 6
    draw.SimpleText("QUI A POSÉ LE PLUS", "SunsetLagText", x + 14, cy, THEME.dim)
    cy = cy + 20

    if #data.owners == 0 then
        draw.SimpleText("personne", "SunsetLagText", x + 22, cy, THEME.dim)
    end

    for i = 1, #data.owners do
        local owner = data.owners[i]
        draw.SimpleText(owner.label, "SunsetLagText", x + 22, cy, THEME.text)
        draw.SimpleText(owner.count, "SunsetLagText", x + w - 14, cy,
            heatColor(owner.count), TEXT_ALIGN_RIGHT)
        cy = cy + 20
    end
end)

end -- CLIENT

