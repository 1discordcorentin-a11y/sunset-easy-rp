-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/client/cl_network.lua
SDR = SDR or {}

-- Etat des portes renvoye par le serveur : [porte] = { status = , time = }
SDR.Status = SDR.Status or setmetatable({}, { __mode = "k" })

-- Reponse complete du serveur sur cette porte (statut + proprietaire), nil si pas de reponse
function SDR:GetStatusData(eEntity)
    local tData = SDR.Status[eEntity]
    if not tData or CurTime() - tData.time > 5 then return nil end

    return tData
end

-- Etat connu de la porte visee. Renvoie nil tant que le serveur n'a pas repondu :
-- sans reponse, on n'affiche rien et le clic ne fait rien.
function SDR:GetStatus(eEntity)
    local tData = SDR.Status[eEntity]

    -- On redemande regulierement : un mandat peut tomber ou expirer pendant l'assaut
    if (not tData or CurTime() - tData.time > 1.5) and (SDR.NextQuery or 0) <= CurTime() then
        SDR.NextQuery = CurTime() + 1

        net.Start("SDR:Query")
            net.WriteEntity(eEntity)
        net.SendToServer()
    end

    -- Une reponse vieille de plus de 5 s n'est plus fiable
    if not tData or CurTime() - tData.time > 5 then return nil end

    return tData.status
end

-- Temps restant avant le prochain coup
function SDR:GetCooldown()
    return math.max((SDR.NextHit or 0) - CurTime(), 0)
end

-- Coup porte : on annonce au serveur l'instant exact ou le joueur a clique,
-- c'est ce qui determine la zone touchee (le serveur verifie la coherence).
function SDR:SendHit(eEntity)
    SDR.NextHit = CurTime() + SDR.Config.HitCooldown

    net.Start("SDR:Hit")
        net.WriteEntity(eEntity)
        net.WriteDouble(CurTime())
    net.SendToServer()

    -- Retour visuel immediat : on marque l'endroit ou le joueur a tape,
    -- la couleur definitive arrive avec la reponse du serveur.
    SDR.LastShot = {
        pos = SDR:GetCursorPos(CurTime()),
        time = CurTime()
    }
end

-- Le belier tape une fading door : DarkRP laisse la main au mini-jeu
hook.Add("canDoorRam", "SDR:FadingDoorMinigame", function(pPlayer, tTrace, eEntity)
    if pPlayer ~= LocalPlayer() then return end
    if not SDR:IsFadingDoor(eEntity) then return end
    if pPlayer:EyePos():DistToSqr(tTrace.HitPos) > SDR.Config.MaxDistance ^ 2 then return end

    -- Mandat manquant, porte deja enfoncee, ou coup precedent trop recent : le clic ne
    -- declenche rien (le serveur refuse de toute facon, et previent le joueur)
    local iStatus = SDR:GetStatus(eEntity)
    if iStatus ~= SDR.STATUS_OK then

        -- Faute de mandat, le clic sert a autre chose : demander ce mandat
        if iStatus == SDR.STATUS_NO_WARRANT and IsFirstTimePredicted() then
            SDR:OpenWarrantMenu(eEntity)
        end

        return false
    end
    if SDR:GetCooldown() > 0 then return false end

    if IsFirstTimePredicted() then
        SDR:SendHit(eEntity)
    end

    return true
end)

-- Etat d'une porte, calcule par le serveur
net.Receive("SDR:Query", function()
    local eEntity = net.ReadEntity()
    local iStatus = net.ReadUInt(2)
    local bOwner = net.ReadBool()

    local sOwnerName, sOwnerID
    if bOwner then
        sOwnerName = net.ReadString()
        sOwnerID = net.ReadString()
    end

    if not IsValid(eEntity) then return end

    SDR.Status[eEntity] = {
        status = iStatus,
        time = CurTime(),
        ownerName = sOwnerName,
        ownerID = sOwnerID
    }
end)

-- Resultat du coup, calcule par le serveur
net.Receive("SDR:HitResult", function()
    local iZone = net.ReadUInt(2)
    local bOpened = net.ReadBool()

    SDR.LastShot = SDR.LastShot or { pos = SDR:GetCursorPos(CurTime()) }
    SDR.LastShot.time = CurTime()
    SDR.LastShot.zone = iZone
    SDR.LastShot.opened = bOpened

    local sSound = SDR.Config.Sounds[iZone]
    if sSound then
        surface.PlaySound(sSound)
    end
end)

