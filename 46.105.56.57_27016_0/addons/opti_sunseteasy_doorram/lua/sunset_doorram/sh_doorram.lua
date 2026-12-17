-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/sh_doorram.lua
-- Logique partagee du mini-jeu de belier (le client dessine, le serveur tranche)

SDR = SDR or {}

-- La porte est-elle une fading door geree par Billy's Keypads ?
function SDR:IsFadingDoor(eEntity)
    if not IsValid(eEntity) then return false end
    if not bKeypads or not bKeypads.FadingDoors then return false end

    return bKeypads.FadingDoors:IsFadingDoor(eEntity)
end

-- Position du curseur (0 = extreme gauche, 1 = extreme droite) a un instant donne.
-- Aller-retour continu : les deux realms utilisent la meme formule et la meme horloge,
-- c'est ce qui permet au serveur de verifier ce que le client annonce.
function SDR:GetCursorPos(fTime)
    local fPeriod = SDR.Config.SweepTime * 2
    local fPhase = (fTime % fPeriod) / fPeriod

    -- Le Clamp rattrape les arrondis flottants en bout de balayage
    return math.Clamp(fPhase < .5 and fPhase * 2 or 2 - fPhase * 2, 0, 1)
end

-- Zone touchee pour une position de curseur donnee
function SDR:GetZone(fPos)
    local fDistance = math.abs(fPos - .5)

    if fDistance <= SDR.Config.GreenSize then return SDR.ZONE_GREEN end
    if fDistance <= SDR.Config.OrangeSize then return SDR.ZONE_ORANGE end

    return SDR.ZONE_RED
end

-- Progression deja infligee a une porte (0 si elle a eu le temps de "recuperer")
function SDR:GetProgress(eEntity)
    if not IsValid(eEntity) then return 0 end

    local fLastHit = eEntity:GetNWFloat("SDR_LastHit", 0)
    if fLastHit <= 0 or CurTime() - fLastHit > SDR.Config.ProgressTimeout then return 0 end

    return eEntity:GetNWFloat("SDR_Progress", 0)
end

-- Reprise de la regle de DarkRP : on n'enfonce la porte d'un joueur que s'il est
-- recherche, mandate ou arrete (cf. door_ram/shared.lua)
function SDR:CanRamOwner(pOwner)
    if not SDR.Config.RequireWarrant then return true end
    if not IsValid(pOwner) or not pOwner:IsPlayer() then return false end

    return pOwner.warranted == true or pOwner:isWanted() or pOwner:isArrested()
end

-- Le joueur peut-il enfoncer cette porte ?
function SDR:CanRam(pPlayer, eEntity)
    if not IsValid(pPlayer) or not SDR:IsFadingDoor(eEntity) then return false end

    local pOwner = eEntity.CPPIGetOwner and eEntity:CPPIGetOwner() or nil

    return SDR:CanRamOwner(pOwner)
end

