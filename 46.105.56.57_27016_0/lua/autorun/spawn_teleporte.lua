-- oink.industries
-- lua source: lua/autorun/spawn_teleporte.lua
-- ===============================
-- Config téléportations (OPTIMISÉE pour 100 joueurs)
-- ===============================
--
-- Sécurité : la téléportation est 100% SERVER-AUTHORITATIVE. Le serveur détecte
-- l'entrée en zone via ply:GetPos() (non falsifiable) et n'a AUCUN net.Receive :
-- un client ne peut donc pas déclencher une TP ni truquer sa position/zone.

TeleportZones = {
    {
        name = "Mairie", -- a supprimer
        pos = Vector(-6737.200684, 7260.974121, 4865.512207),
        radiusSqr = 10000, -- 100 * 100 pré-calculé
        dest = Vector(-3733.545410, -5426.817383, 198.162247),
    },
    {
        name = "Mairie",
        pos = Vector(-3945.773193, 6071.990234, 4864.031250),
        radiusSqr = 10000, -- 100 * 100 pré-calculé
        dest = Vector(-3733.545410, -5426.817383, 198.162247),
    },
    {
        name = "Tacos Bell", -- a supprimer
        pos = Vector(-6737.200684, 7600.980957, 4865.512207),
        radiusSqr = 10000,
        dest = Vector(-8.663260, 3016.495117, 608.031250),
    },
    {
        name = "Tacos Bell",
        pos = Vector(-3945.773193, 6411.024414, 4864.031250),
        radiusSqr = 10000,
        dest = Vector(-8.663260, 3016.495117, 608.031250),
    },
    {
        name = "Quartier Riche", -- a supprimer
        pos = Vector(-6737.200684, 7094.000488, 4865.512207),
        radiusSqr = 10000,
        dest = Vector(8643.526367, 3425.714355, 1608.031250),
    },
    {
        name = "Quartier Riche",
        pos = Vector(-3945.773193, 5903.454590, 4864.031250),
        radiusSqr = 10000,
        dest = Vector(8643.526367, 3425.714355, 1608.031250),
    },
    {
        name = "Concessionnaire", -- a supprimer
        pos = Vector(-6737.200684, 7437.915527, 4865.512207),
        radiusSqr = 10000,
        dest = Vector(-3796.571777, -838.862671, 64.031250),
    },
    {
        name = "Concessionnaire",
        pos = Vector(-3945.773193, 6242.627441, 4864.031250),
        radiusSqr = 10000,
        dest = Vector(-3796.571777, -838.862671, 64.031250),
    }
}

-- Validation de config au chargement : on ne RÉINDEXE pas (les index sont
-- partagés client/serveur pour la synchro des compteurs), on signale juste les
-- zones mal remplies pour éviter une erreur Lua silencieuse dans les hot paths.
for i = 1, #TeleportZones do
    local z = TeleportZones[i]
    if not (istable(z) and isvector(z.pos) and isvector(z.dest) and isnumber(z.radiusSqr)) then
        ErrorNoHalt(("[TP] Zone #%d mal configurée (pos/dest/radiusSqr manquant ou invalide)\n"):format(i))
    end
end

-- ===============================
-- SERVEUR : Téléportation sécurisée + compteur (OPTIMISÉ)
-- ===============================
if SERVER then
    -- Globales chaudes localisées (timer 4x/sec sur tous les joueurs)
    local IsValid = IsValid
    local CurTime = CurTime
    -- player.Iterator() réutilise une table interne (pas d'alloc par appel) ;
    -- fallback ipairs(player.GetAll()) pour les vieux builds.
    local PlayerIterator = player.Iterator or function() return ipairs(player.GetAll()) end

    util.AddNetworkString("TeleportZone_UpdateCount")
    util.AddNetworkString("TeleportZone_SyncAll")

    local TELEPORT_COOLDOWN = 2
    local CHECK_INTERVAL = 0.25 -- Vérification 4x/sec au lieu de 16x/sec/joueur
    local TELEPORT_HULL_MIN = Vector(-16, -16, 0)
    local TELEPORT_HULL_MAX = Vector(16, 16, 72)

    -- Clé EntIndex (int) plutôt que SteamID (string)
    -- SUNSET 28/10/2026 : gardes d'un lua refresh a l'autre (sinon compteurs
    -- "Utilise Nx fois" et delais remis a zero a chaque envoi du fichier)
    SunsetTPEtat = SunsetTPEtat or { lastTeleport = {}, TeleportUseCount = {} }
    local lastTeleport = SunsetTPEtat.lastTeleport
    local TeleportUseCount = SunsetTPEtat.TeleportUseCount

    local ZONE_COUNT = #TeleportZones

    -- Envoie TOUS les compteurs en UN SEUL message
    local function SendAllTeleportCounts(ply)
        net.Start("TeleportZone_SyncAll")
            net.WriteUInt(ZONE_COUNT, 8)
            for i = 1, ZONE_COUNT do
                net.WriteUInt(TeleportUseCount[i] or 0, 32)
            end
        if ply then
            net.Send(ply)
        else
            net.Broadcast()
        end
    end

    -- Broadcast un seul compteur (quand une TP se produit)
    local function BroadcastTeleportCount(idx)
        net.Start("TeleportZone_UpdateCount")
            net.WriteUInt(idx, 8)
            net.WriteUInt(TeleportUseCount[idx] or 0, 32)
        net.Broadcast()
    end

    hook.Add("PlayerInitialSpawn", "TeleportZones_SendCountsOnJoin", function(ply)
        timer.Simple(2, function()
            if IsValid(ply) then
                SendAllTeleportCounts(ply)
            end
        end)
    end)

    -- Nettoyage quand un joueur se déconnecte
    hook.Add("PlayerDisconnected", "TeleportZones_Cleanup", function(ply)
        if not IsValid(ply) then return end
        lastTeleport[ply:EntIndex()] = nil
    end)

    local function IsPositionSafe(pos)
        local tr = util.TraceHull({
            start = pos,
            endpos = pos,
            mins = TELEPORT_HULL_MIN,
            maxs = TELEPORT_HULL_MAX,
            mask = MASK_PLAYERSOLID_BRUSHONLY
        })
        return not tr.Hit
    end

    local function SafeTeleport(ply, zone, zoneIndex)
        if not IsValid(ply) or not ply:Alive() then return false end
        if ply:GetMoveType() == MOVETYPE_NOCLIP then return false end

        local dest = zone.dest
        local zoneName = zone.name or "zone"

        local veh = ply:GetVehicle()
        if IsValid(veh) then
            ply:ExitVehicle()
        end

        if not IsPositionSafe(dest) then
            ply:ChatPrint("[TP] Destination bloquée, téléportation annulée.")
            return false
        end

        -- Téléportation directe
        ply:SetPos(dest)
        ply:SetVelocity(Vector(0, 0, 0))

        ply:ChatPrint("Téléportation vers " .. zoneName .. " !")
        ply:EmitSound("buttons/button14.wav", 75, 100)

        TeleportUseCount[zoneIndex] = (TeleportUseCount[zoneIndex] or 0) + 1
        BroadcastTeleportCount(zoneIndex)

        return true
    end

    -- SUNSET PERF 28/10/2026 : ply:GetPos() creait un Vector par joueur et par
    -- passe (195 Vector/s dans la capture du 28/10 15h40, 49 joueurs), et chaque
    -- Vector allonge la phase atomique du ramasse-miettes (le gel qui ne se
    -- decoupe pas). La position vient maintenant de SunsetGCPos
    -- (addons/zz_fix_darkrp_perf/.../fix_gc_positions.lua) : lue une fois par
    -- tick et partagee avec l'anti-stuck, les zones et les gangs, qui passent
    -- dans le MEME tick (hook Tick tous les 4 ticks au lieu d'un timer). Le test
    -- de distance reste DistToSqr, sur un Vector reutilise : meme calcul.
    local vPos = Vector(0, 0, 0)
    local function getPos(ply)
        local P = SunsetGCPos
        if P then return P.Get(ply) end
        local v = ply:GetPos()
        return v.x, v.y, v.z
    end

    -- ⚡ Passe globale au lieu de PlayerTick par joueur
    -- 100 joueurs × 4 checks/sec = 400 checks/sec (au lieu de ~1600)
    local function CheckAll()
        local now = CurTime()

        for _, ply in PlayerIterator() do
            if not IsValid(ply) or not ply:Alive() then continue end

            local entIdx = ply:EntIndex()
            local lastTP = lastTeleport[entIdx]
            if lastTP and (now - lastTP) < TELEPORT_COOLDOWN then continue end

            vPos:SetUnpacked(getPos(ply))

            for i = 1, ZONE_COUNT do
                local zone = TeleportZones[i]
                if vPos:DistToSqr(zone.pos) <= zone.radiusSqr then
                    -- Cooldown posé sur TOUTE tentative (succès OU échec). Évite le
                    -- spam chat/log toutes les 0.25s si la destination est bloquée.
                    lastTeleport[entIdx] = now
                    SafeTeleport(ply, zone, i)
                    if SunsetGCPos then SunsetGCPos.Forget(ply) end -- deplace (TP, sortie de vehicule)
                    break
                end
            end
        end
    end

    -- Tous les 4 ticks (0,25 s a 16 tick). Une erreur reste isolee comme dans
    -- l'ancien timer (sinon elle sauterait les autres hooks Tick de ce tick).
    local iEvery = math.max(1, math.Round(CHECK_INTERVAL / engine.TickInterval()))
    timer.Remove("TeleportZones_CheckAll") -- avant le 28/10 (lua refresh)
    hook.Add("Tick", "TeleportZones_CheckAll", function()
        if engine.TickCount() % iEvery ~= 0 then return end
        local bOk, sErr = xpcall(CheckAll, debug.traceback)
        if not bOk then ErrorNoHalt(tostring(sErr) .. "\n") end
    end)

    -- Lua refresh (serveur deja lance) : les joueurs ont relu ce fichier, on
    -- leur renvoie les compteurs. Au demarrage, GAMEMODE n'existe pas encore.
    if GAMEMODE then
        timer.Simple(3, function() SendAllTeleportCounts() end)
    end
end

-- ===============================
-- CLIENT : Texte 3D2D optimisé avec distance check
-- ===============================
if CLIENT then
    local IsValid = IsValid
    local CurTime = CurTime

    SunsetTPCompteursCl = SunsetTPCompteursCl or {} -- garde au lua refresh
    local TeleportUseCount = SunsetTPCompteursCl
    local RENDER_DISTANCE_SQR = 1500 * 1500 -- Ne dessine qu'à 1500 unités max
    local ZONE_COUNT = #TeleportZones

    -- Réception de tous les compteurs en une fois
    net.Receive("TeleportZone_SyncAll", function()
        local count = net.ReadUInt(8)
        for i = 1, count do
            TeleportUseCount[i] = net.ReadUInt(32)
        end
    end)

    -- Réception d'un seul compteur (mise à jour)
    net.Receive("TeleportZone_UpdateCount", function()
        local idx = net.ReadUInt(8)
        local count = net.ReadUInt(32)
        TeleportUseCount[idx] = count
    end)

    -- Cache la position du joueur local (évite les appels répétés)
    local cachedLocalPos = Vector(0, 0, 0)
    local lastPosUpdate = 0

    hook.Add("PostDrawOpaqueRenderables", "TeleportZones_DrawNames", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        -- Mise à jour de la position cachée toutes les 0.1 sec
        local now = CurTime()
        if now - lastPosUpdate > 0.1 then
            cachedLocalPos = lp:GetPos()
            lastPosUpdate = now
        end

        for i = 1, ZONE_COUNT do
            local zone = TeleportZones[i]
            local zonePos = zone.pos

            -- ⚡ Ne dessine que si proche
            if cachedLocalPos:DistToSqr(zonePos) > RENDER_DISTANCE_SQR then
                continue
            end

            cam.Start3D2D(zonePos + Vector(0, 0, -40), Angle(0, -90, 90), 0.5)
                draw.SimpleTextOutlined(
                    zone.name or "Zone TP",
                    "DermaLarge",
                    0, 20,
                    Color(255, 255, 255),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                    1,
                    Color(0, 0, 0)
                )

                local count = TeleportUseCount[i] or 0
                draw.SimpleTextOutlined(
                    "Utilisé " .. count .. "x fois",
                    "DermaDefault",
                    0, 40,
                    Color(0, 179, 255),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                    1,
                    Color(0, 0, 0)
                )
            cam.End3D2D()
        end
    end)
end

