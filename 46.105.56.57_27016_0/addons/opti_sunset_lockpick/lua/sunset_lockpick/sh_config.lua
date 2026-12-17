-- oink.industries
-- lua source: addons/opti_sunset_lockpick/lua/sunset_lockpick/sh_config.lua
SLP = SLP or {}
SLP.Config = SLP.Config or {}

-- Time before the number is hidden
SLP.Config.TimeBeforeHide = 2.5

-- Distance to hack the entity
SLP.Config.DistanceHack = 100 ^ 2

-- Time loose by successfull lockpick
SLP.Config.TimeLoose = 2

-- Speed the lockpick
SLP.Config.SpeedLock = 300

-- Time to lockpick a door
SLP.Config.LockTime = 20

-- [ANTI-EXPLOIT] Temps minimum (secondes) imposé CÔTÉ SERVEUR avant d'accepter
-- un crochetage réussi. Empêche le déverrouillage instantané par un client triché.
-- Doit rester sous le temps minimum réellement atteignable par un joueur légitime
-- (~9 s en jeu normal). 3 s laisse une grande marge sans jamais rejeter un vrai joueur.
-- Rejet SILENCIEUX (aucun message/print) pour ne pas révéler la sécurité au tricheur.
SLP.Config.MinServerLockTime = 3

-- [ANTI-SPAM] Délai minimum (secondes) entre deux paquets réseau de crochetage
-- traités par joueur. Bloque le flood du net message (DoS / spam de logs).
SLP.Config.NetCooldown = 0.5

-- Entity who can be lockpicked
SLP.Config.EntitiesLockpicked = {
    ["prop_door_rotating"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["func_door"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["func_door_rotating"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["prop_vehicle_jeep"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté ce véhicule !")

    end,
    ["player"] = function(eEntity, pPlayer)
    if not IsValid(eEntity) then return end

    local did = false

    -- Compat RHC (ton code d’origine)
    if eEntity.CleanUpRHC then
        eEntity:CleanUpRHC(true)
        did = true
    end
    if eEntity.RHC_IsArrested and eEntity:RHC_IsArrested() and eEntity.RHC_UnArrest then
        eEntity:RHC_UnArrest(pPlayer)
        did = true
    end

    -- APIs courantes d'autres menottes
    if not did and eEntity.Uncuff then local ok = pcall(eEntity.Uncuff, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.UnCuff then local ok = pcall(eEntity.UnCuff, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.RemoveHandcuffs then local ok = pcall(eEntity.RemoveHandcuffs, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.SetCuffed then local ok = pcall(eEntity.SetCuffed, eEntity, false); if ok then did = true end end

    -- Namespaces possibles
    if not did and GMSPolice and GMSPolice.Uncuff then local ok = pcall(GMSPolice.Uncuff, GMSPolice, eEntity, pPlayer); if ok then did = true end end
    if not did and GMS_Police and GMS_Police.Uncuff then local ok = pcall(GMS_Police.Uncuff, GMS_Police, eEntity, pPlayer); if ok then did = true end end
    if not did and GMPolice  and GMPolice.Uncuff  then local ok = pcall(GMPolice.Uncuff,  GMPolice,  eEntity, pPlayer); if ok then did = true end end

    -- Fallback : on descend les flags NW si aucune API n'a fonctionné
    if not did then
        if eEntity.SetNWBool then
            eEntity:SetNWBool("rhc_cuffed", false)
            eEntity:SetNWBool("weapon_rpt_cuffed", false)
            eEntity:SetNWBool("GMSPolice_Cuffed", false)
            eEntity:SetNWBool("handcuffed", false)
            eEntity:SetNWBool("Cuffed", false)
        end
        if eEntity.SetNWInt then
            eEntity:SetNWInt("weapon_rpt_cuffed", 0)
        end
        if eEntity.SetNWEntity then
            eEntity:SetNWEntity("GMS_CuffEntity", NULL)
            eEntity:SetNWEntity("CuffEntity", NULL)
            eEntity:SetNWEntity("HandcuffEntity", NULL)
        end
        did = true
    end

    if DarkRP and DarkRP.notify then
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté ces menottes !")
    end
    end,

    ["tbfy_pdr_lock"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        if eEntity:GetNWBool("Lockpicked", false) then return end

        eEntity:Unlock()
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté le cadenas !")

    end,
    ["tbfy_pdr_depositbox"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        if eEntity:GetNWBool("Lockpicked", false) then return end

        eEntity:OpenDepositbox()
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté le petit coffre !")

    end,
}
