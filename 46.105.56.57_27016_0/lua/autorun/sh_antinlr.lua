-- oink.industries
-- lua source: lua/autorun/sh_antinlr.lua
--[[
    Anti-NLR complet (shared) - VERSION OPTIMISÉE POUR 100 JOUEURS
    - Bulle NLR visible avec compte à rebours (visible UNIQUEMENT pour le joueur concerné)
    - Empêche le joueur concerné de ré-entrer (repoussé)
    - 1 seule zone par joueur, remplacée à chaque mort
    - PAS de création de zone si la mort est trop proche des points protégés (spawn, commissariat)
    - Blocage des tirs/dégâts dans SA PROPRE zone NLR (joueurs, NPCs, props usuels)
    - Texte 3D2D GÉANT configurable
    - Compatible DarkRP & autres (pas de dépendance)

    Placez ce fichier dans: lua/autorun/sh_antinlr.lua

    Sécurité : tout est SERVER-AUTHORITATIVE. Le serveur ne fait que POUSSER les
    zones (net.Send/Broadcast) ; il n'existe AUCUN net.Receive serveur, donc un
    client ne peut rien falsifier (créer/déplacer/supprimer une zone).
    Note : les zones sont indexées par EntIndex() joueur (1..128) -> WriteUInt 8 bits.
--]]

NLR = NLR or {}
NLR.Config = NLR.Config or {
    Duration = 5 * 60,           -- 5 minutes
    Radius   = 600,              -- rayon de la bulle
    ShowToAll = false,           -- false => seul le joueur concerné voit sa zone
    MinDistanceFromProtected = 400, -- distance min à garder des points protégés (du CENTRE de la zone)
    ProtectedPoints = {
        Vector(-4679.247559, -5521.487305, 128.031250), -- Spawn
        Vector(-7334.945801, -4784.362793, 72.031250),   -- Commissariat
    },

    -- CLIENT (taille du texte/affichage)
    TextScale3D2D = 1.25,
    TextOffset    = 140,
    RenderDistance = 2500, -- Distance max de rendu des bulles
}

local ZERO = vector_origin or Vector(0, 0, 0)

-- =========================
-- ========= SERVER ========
-- =========================
if SERVER then
    -- Localisation des globales chaudes (évite un lookup _G par appel dans les
    -- hooks fréquents : Move, EntityTakeDamage, EntityFireBullets...).
    local CurTime  = CurTime
    local IsValid  = IsValid
    local Entity   = Entity
    local isvector = isvector

    util.AddNetworkString("NLR_SetZone")
    util.AddNetworkString("NLR_ClearZone")

    NLR.Zones = NLR.Zones or {} -- [entIndex] = {pos, expire, radius, radiusSqr, ply}
    NLR.LastDeath = NLR.LastDeath or {} -- [entIndex] = Vector

    -- Pré-calcul des distances protégées (au carré)
    local PROTECTED_DIST_SQR = {}
    local function nlr_RecalculateProtectedDistances()
        PROTECTED_DIST_SQR = {}
        local basePad = NLR.Config.MinDistanceFromProtected or 0
        local pad = math.max(0, basePad + (NLR.Config.Radius or 0))
        local padSqr = pad * pad
        for i, pt in ipairs(NLR.Config.ProtectedPoints or {}) do
            PROTECTED_DIST_SQR[i] = { pos = pt, distSqr = padSqr }
        end
    end
    nlr_RecalculateProtectedDistances()
    -- Exposé pour recalculer si tu modifies la config à chaud
    NLR.RecalculateProtectedDistances = nlr_RecalculateProtectedDistances

    local function nlr_IsNearProtected(pos)
        for i = 1, #PROTECTED_DIST_SQR do
            local data = PROTECTED_DIST_SQR[i]
            if pos:DistToSqr(data.pos) < data.distSqr then
                return true, data.pos
            end
        end
        return false, nil
    end

    -- ============ Envoi réseau (création / suppression) ============
    local function nlr_SendSet(ply, ownerIdx, zone)
        net.Start("NLR_SetZone")
            net.WriteUInt(ownerIdx, 8) -- EntIndex joueur (1..128) tient sur 8 bits
            net.WriteVector(zone.pos)
            net.WriteFloat(zone.expire)
            net.WriteUInt(zone.radius, 16)
        net.Send(ply)
    end

    local function nlr_BroadcastSet(ply, zone)
        local ownerIdx = ply:EntIndex()
        if NLR.Config.ShowToAll then
            net.Start("NLR_SetZone")
                net.WriteUInt(ownerIdx, 8)
                net.WriteVector(zone.pos)
                net.WriteFloat(zone.expire)
                net.WriteUInt(zone.radius, 16)
            net.Broadcast()
        else
            nlr_SendSet(ply, ownerIdx, zone) -- seulement au propriétaire
        end
    end

    -- Clear PAR INDEX : robuste même si l'entité propriétaire n'est plus valide
    -- (déconnexion brutale). En mode "propriétaire seul", on ne notifie le client
    -- que s'il est encore là ; en ShowToAll on broadcast à tout le monde.
    local function nlr_BroadcastClearIdx(ownerIdx)
        if NLR.Config.ShowToAll then
            net.Start("NLR_ClearZone")
                net.WriteUInt(ownerIdx, 8)
            net.Broadcast()
        else
            local owner = Entity(ownerIdx)
            if IsValid(owner) and owner:IsPlayer() then
                net.Start("NLR_ClearZone")
                    net.WriteUInt(ownerIdx, 8)
                net.Send(owner)
            end
        end
    end

    local function nlr_SendSetTo(ply)
        local now = CurTime()
        if NLR.Config.ShowToAll then
            for ownerIdx, zone in pairs(NLR.Zones) do
                if zone and zone.expire > now and IsValid(zone.ply) then
                    nlr_SendSet(ply, ownerIdx, zone)
                end
            end
        else
            local idx = ply:EntIndex()
            local zone = NLR.Zones[idx]
            if zone and zone.expire > now then
                nlr_SendSet(ply, idx, zone)
            end
        end
    end

    function NLR.CreateZone(ply, pos)
        if not IsValid(ply) then return end
        if not isvector(pos) then return end -- garde : refuse une position invalide
        local idx = ply:EntIndex()

        -- Supprime l'ancienne zone
        if NLR.Zones[idx] then
            NLR.Zones[idx] = nil
            nlr_BroadcastClearIdx(idx)
        end

        -- Vérification zone protégée (pas de zone si trop proche d'un point protégé)
        if nlr_IsNearProtected(pos) then
            if DarkRP and DarkRP.notify then
                DarkRP.notify(ply, 0, 4, "NLR : pas de zone (zone protégée à proximité).")
            else
                ply:ChatPrint("[NLR] Pas de zone créée : zone protégée trop proche.")
            end
            return
        end

        local radius = NLR.Config.Radius or 600
        local zone = {
            pos = pos,
            expire = CurTime() + (NLR.Config.Duration or 300),
            radius = radius,
            radiusSqr = radius * radius, -- Pré-calculé
            ply = ply
        }
        NLR.Zones[idx] = zone
        nlr_BroadcastSet(ply, zone)
    end

    function NLR.ClearZone(ply)
        if not IsValid(ply) then return end
        local idx = ply:EntIndex()
        if not NLR.Zones[idx] then return end
        NLR.Zones[idx] = nil
        nlr_BroadcastClearIdx(idx)
    end

    -- À la mort : mémorise la position (et nettoie une éventuelle ancienne zone)
    hook.Add("PlayerDeath", "NLR_TagDeathNoZone", function(victim)
        if not IsValid(victim) then return end
        NLR.ClearZone(victim)
        NLR.LastDeath[victim:EntIndex()] = victim:GetPos()
    end)

    -- Nettoyages
    hook.Add("PlayerDisconnected", "NLR_ClearOnDisconnect", function(ply)
        if not IsValid(ply) then return end
        NLR.ClearZone(ply)
        NLR.LastDeath[ply:EntIndex()] = nil -- évite une fuite mémoire
    end)

    hook.Add("PlayerInitialSpawn", "NLR_SyncZonesToJoiner", function(ply)
        timer.Simple(2, function()
            if IsValid(ply) then nlr_SendSetTo(ply) end
        end)
    end)

    -- Crée la zone au RESPAWN uniquement (skip si le médic a réanimé via NWBool)
    hook.Add("PlayerSpawn", "NLR_CreateOnRespawn", function(ply)
        if not IsValid(ply) then return end
        local idx = ply:EntIndex()

        if ply:GetNWBool("NLR_SkipNext", false) then
            ply:SetNWBool("NLR_SkipNext", false)
            NLR.LastDeath[idx] = nil
            return
        end

        local last = NLR.LastDeath[idx]
        if not last then return end

        NLR.CreateZone(ply, last)
        NLR.LastDeath[idx] = nil
    end)

    -- Expiration automatique
    timer.Create("NLR_ExpireThink", 1, 0, function()
        local now = CurTime()
        for idx, zone in pairs(NLR.Zones) do
            -- zone n'est jamais nil ici (les clés supprimées ne sont pas itérées)
            if zone.expire <= now or not IsValid(zone.ply) then
                NLR.Zones[idx] = nil
                nlr_BroadcastClearIdx(idx) -- par index : marche même si ply parti
            end
        end
    end)

    ------------------------------------------------------------------
    -- Blocage d'entrée dans sa propre zone (repousse)
    ------------------------------------------------------------------
    hook.Add("Move", "NLR_BlockEntry", function(ply, mv)
        local zone = NLR.Zones[ply:EntIndex()]
        if not zone then return end -- early exit : majorité des cas

        local now = CurTime()
        if zone.expire <= now then return end

        local pos = mv:GetOrigin()
        local d = pos - zone.pos
        local distSqr = d:LengthSqr() -- pas de racine carrée pour le simple test d'entrée

        if distSqr < zone.radiusSqr then
            local dist = math.sqrt(distSqr) -- racine seulement ici (normalisation)
            local dir = dist > 0 and d / dist or Vector(0, 0, 1)
            local pushPos = zone.pos + dir * (zone.radius + 2)
            mv:SetOrigin(pushPos)
            mv:SetVelocity(ZERO)

            if ply:InVehicle() then
                ply:ExitVehicle()
                ply:SetPos(pushPos)
            end

            -- Message anti-spam
            if (ply._nlrNextWarn or 0) < now then
                local left = math.max(0, math.ceil(zone.expire - now))
                local m, s = math.floor(left / 60), left % 60
                local msg = string.format("NLR : vous ne pouvez pas entrer ici (%d:%02d restantes).", m, s)
                if DarkRP and DarkRP.notify then
                    DarkRP.notify(ply, 1, 4, msg)
                else
                    ply:ChatPrint("[NLR] " .. msg)
                end
                ply._nlrNextWarn = now + 3
            end
        else
            ply._nlrLastSafePos = pos
        end
    end)

    ------------------------------------------------------------------
    -- Anti-tirs / anti-dégâts dans SA PROPRE zone NLR
    ------------------------------------------------------------------
    hook.Add("PlayerShouldTakeDamage", "NLR_BlockDamageToPlayersInsideZone", function(victim, attacker)
        if not IsValid(attacker) or not attacker:IsPlayer() then return end
        if not IsValid(victim) then return end

        local zone = NLR.Zones[attacker:EntIndex()]
        if not zone then return end
        local now = CurTime()
        if zone.expire <= now then return end

        if victim:GetPos():DistToSqr(zone.pos) <= zone.radiusSqr then
            if (attacker._nlrNextShotWarn or 0) < now then
                local left = math.max(0, math.ceil(zone.expire - now))
                local m, s = math.floor(left / 60), left % 60
                local msg = string.format("NLR : vous ne pouvez pas infliger de dégâts dans votre zone (%d:%02d).", m, s)
                if DarkRP and DarkRP.notify then
                    DarkRP.notify(attacker, 1, 4, msg)
                else
                    attacker:ChatPrint("[NLR] " .. msg)
                end
                attacker._nlrNextShotWarn = now + 2
            end
            return false
        end
    end)

    hook.Add("EntityTakeDamage", "NLR_BlockDamageToEntitiesInsideZone", function(ent, dmginfo)
        local attacker = dmginfo:GetAttacker()
        if not IsValid(attacker) or not attacker:IsPlayer() then return end -- early exit

        local zone = NLR.Zones[attacker:EntIndex()]
        if not zone or zone.expire <= CurTime() then return end

        if not IsValid(ent) then return end
        if ent:GetPos():DistToSqr(zone.pos) <= zone.radiusSqr then
            dmginfo:SetDamage(0)
            dmginfo:SetDamageForce(ZERO)
        end
    end)

    hook.Add("EntityFireBullets", "NLR_BulletCallbackBlockInsideZone", function(ent, data)
        if not IsValid(ent) or not ent:IsPlayer() then return end

        local zone = NLR.Zones[ent:EntIndex()]
        if not zone or zone.expire <= CurTime() then return end -- on n'enrobe que si zone active

        -- Garde anti-réentrance : "return true" peut re-déclencher ce hook ; sans
        -- ce drapeau on ré-enroberait le callback en boucle/chaîne.
        if data.NLR_Wrapped then return end
        data.NLR_Wrapped = true

        local old = data.Callback
        data.Callback = function(att, tr, dmginfo)
            if IsValid(att) and att:IsPlayer() then
                local z = NLR.Zones[att:EntIndex()]
                if z and z.expire > CurTime() and tr.HitPos:DistToSqr(z.pos) <= z.radiusSqr then
                    -- dmginfo est toujours fourni dans un callback de tir : on le
                    -- met à 0 ET on renvoie true (supprime l'impact par défaut).
                    if dmginfo then dmginfo:SetDamage(0) end
                    return true
                end
            end
            if old then
                return old(att, tr, dmginfo)
            end
        end

        return true -- on a modifié bulletData
    end)
end

-- =========================
-- ========= CLIENT ========
-- =========================
if CLIENT then
    local CurTime = CurTime
    local IsValid = IsValid

    surface.CreateFont("NLR_Huge", {
        font = "Coolvetica", size = 256, weight = 800, antialias = true
    })
    surface.CreateFont("NLR_Big", {
        font = "Coolvetica", size = 160, weight = 700, antialias = true
    })

    local zones = {} -- [entIndex] = {pos, expire, radius, radiusSqr}

    net.Receive("NLR_SetZone", function()
        local ownerIdx = net.ReadUInt(8)
        local pos      = net.ReadVector()
        local expire   = net.ReadFloat()
        local radius   = net.ReadUInt(16)
        zones[ownerIdx] = {
            pos = pos,
            expire = expire,
            radius = radius,
            radiusSqr = radius * radius
        }
    end)

    net.Receive("NLR_ClearZone", function()
        local ownerIdx = net.ReadUInt(8)
        zones[ownerIdx] = nil
    end)

    -- Couleurs mises en cache (pas de réallocation par frame)
    local bubbleColor = Color(255, 0, 0, 28)
    local ringColor   = Color(255, 80, 80, 120)
    local textColor   = Color(255, 255, 255, 255)
    local shadowColor = Color(0, 0, 0, 220)

    local RENDER_DIST_SQR = (NLR.Config.RenderDistance or 2500) ^ 2
    local SPHERE_SEGMENTS = 24 -- réduit de 32 à 24 (moins de triangles)

    local function timeLeftStr(expire)
        local left = math.max(0, math.ceil(expire - CurTime()))
        local m, s = math.floor(left / 60), left % 60
        return string.format("%d:%02d", m, s)
    end

    -- Cache position/index locaux (throttle 0.05s)
    local cachedLocalPos = Vector(0, 0, 0)
    local cachedLocalIdx = 0
    local lastPosUpdate = 0

    hook.Add("PreDrawTranslucentRenderables", "NLR_DrawBubbles", function(bDrawingDepth, bDrawingSkybox, bDraw3DSkybox)
        -- SUNSET PERF 24/09/2026 : bulle dessinee seulement dans la passe principale
        -- (pas en profondeur, ni skybox, ni reflets/refraction de l'eau).
        if bDrawingDepth or bDrawingSkybox or bDraw3DSkybox then return end
        local rt = render.GetRenderTarget()
        if rt and string.find(string.lower(rt:GetName()), "water", 1, true) then return end

        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local now = CurTime()
        if now - lastPosUpdate > 0.05 then
            cachedLocalPos = lp:GetPos()
            cachedLocalIdx = lp:EntIndex()
            lastPosUpdate = now
        end

        local showAll = NLR.Config.ShowToAll
        local scale  = NLR.Config.TextScale3D2D or 1.25
        local offset = NLR.Config.TextOffset or 140
        local yaw = lp:EyeAngles().y - 90

        for ownerIdx, z in pairs(zones) do
            -- Purge à la volée (supprimer la clé COURANTE pendant pairs() est sûr)
            if z.expire <= now then
                zones[ownerIdx] = nil
                continue
            end

            -- Afficher seulement si ShowToAll ou si c'est notre zone
            if not showAll and ownerIdx ~= cachedLocalIdx then continue end

            local pos, radius = z.pos, z.radius

            -- Cull de distance : on ne dessine pas les bulles trop lointaines
            if cachedLocalPos:DistToSqr(pos) > RENDER_DIST_SQR then continue end

            render.SetColorMaterial()
            render.DrawSphere(pos, radius, SPHERE_SEGMENTS, SPHERE_SEGMENTS, bubbleColor)
            render.DrawWireframeSphere(pos + Vector(0, 0, 2), radius, SPHERE_SEGMENTS, 6, ringColor, true)

            cam.Start3D2D(pos + Vector(0, 0, radius + offset), Angle(0, yaw, 90), scale)
                draw.SimpleTextOutlined("NLR", "NLR_Huge", 0, -180, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 8, shadowColor)
                draw.SimpleTextOutlined("INTERDIT D'ENTRER", "NLR_Big", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 6, shadowColor)
                draw.SimpleTextOutlined(timeLeftStr(z.expire), "NLR_Big", 0, 160, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 6, shadowColor)
            cam.End3D2D()
        end
    end)

    -- HUD de proximité (TA zone)
    hook.Add("HUDPaint", "NLR_ProximityHint", function()
        local me = LocalPlayer()
        if not IsValid(me) then return end

        local z = zones[me:EntIndex()]
        if not z or z.expire <= CurTime() then return end

        local edge = z.radius + 150
        if me:GetPos():DistToSqr(z.pos) < edge * edge then -- DistToSqr : pas de racine carrée
            draw.SimpleTextOutlined(
                ("[NLR] Zone proche : %s restante"):format(timeLeftStr(z.expire)),
                "Trebuchet24", ScrW() / 2, ScrH() * 0.82,
                Color(255, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 180)
            )
        end
    end)
end

