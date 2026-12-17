-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/shared/sh_functions.lua
--[[
    Sunset PlayerLoad - Fonctions partagées
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.DatasRegistered = SPL.DatasRegistered or {}

-- ============================================
-- GESTION DES MODÈLES
-- ============================================

-- Récupérer tous les modèles à charger
function SPL:GetModelsToLoad()
    local tAllModels = {}
    
    for _, fcGetModels in ipairs(self.Config.ModelsToLoad) do
        if isfunction(fcGetModels) then
            local tModels = fcGetModels()
            if istable(tModels) then
                for sModel, _ in pairs(tModels) do
                    if not tAllModels[sModel] then
                        tAllModels[sModel] = true
                    end
                end
            end
        end
    end
    
    -- Convertir en table indexée
    local tResult = {}
    for sModel, _ in pairs(tAllModels) do
        tResult[#tResult + 1] = sModel
    end
    
    return tResult
end

-- ============================================
-- GESTION DES DONNÉES
-- ============================================

-- Enregistrer une donnée à charger
function SPL:RegisterData(sName, fcCallback)
    if not isstring(sName) or not isfunction(fcCallback) then return false end
    if self:IsDataRegistered(sName) then return false end
    
    self.DatasRegistered[#self.DatasRegistered + 1] = {
        sName = sName,
        fcCallback = fcCallback
    }
    
    return true
end

-- Vérifier si une donnée est déjà enregistrée
function SPL:IsDataRegistered(sName)
    for _, tData in ipairs(self.DatasRegistered) do
        if tData.sName == sName then return true end
    end
    return false
end

-- Récupérer toutes les données
function SPL:GetAllDatas()
    return self.DatasRegistered
end

-- ============================================
-- ENREGISTREMENT DES DONNÉES PAR DÉFAUT
-- ============================================

-- On attend un peu que les autres addons soient chargés
timer.Simple(0, function()
    
    -- SBuy
    if SBuy then
        SPL:RegisterData("SBuy:PlayerSpawn", function(pPlayer)
            if not IsValid(pPlayer) then return end
            if SBuy.PlayerSpawnHook then SBuy:PlayerSpawnHook(pPlayer) end
        end)
        
        SPL:RegisterData("SBuy:PlayerLoadout", function(pPlayer)
            if not IsValid(pPlayer) then return end
            if SBuy.PlayerLoadoutHook then SBuy:PlayerLoadoutHook(pPlayer) end
        end)
    end
    
    -- SAdmin
    if SAdmin then
        SPL:RegisterData("SAdmin:Sync", function(pPlayer)
            if not IsValid(pPlayer) then return end
            if SAdmin.tTickets then
                net.Start("SAdmin:SyncInfos")
                    net.WriteUInt(1, 8)
                    net.WriteTable(SAdmin.tTickets)
                net.Send(pPlayer)
            end
        end)
    end
    
    -- SAFK
    if SAFK then
        SPL:RegisterData("SAFK:Sync", function(pPlayer)
            if not IsValid(pPlayer) then return end
            if SAFK.GetAFKCoins then
                pPlayer:SetNWInt("Sunset:AFKCoins", SAFK:GetAFKCoins(pPlayer))
            end
        end)
    end
    
    -- SLeadB
    if SLeadB then
        SPL:RegisterData("SLeadB:Init", function(pPlayer)
            if not IsValid(pPlayer) then return end
            
            if SLeadB.IsPlayerRegisted and SLeadB:IsPlayerRegisted(pPlayer) then
                if SLeadB.SetInfosPlayer then SLeadB:SetInfosPlayer(pPlayer) end
                if SLeadB.UpdateLeaderboardPlayer then SLeadB:UpdateLeaderboardPlayer(pPlayer) end
            else
                if SLeadB.PlayerInit then SLeadB:PlayerInit(pPlayer) end
                if SLeadB.UpdateLeaderboardPlayer then SLeadB:UpdateLeaderboardPlayer(pPlayer) end
            end
        end)
    end
    
end)

