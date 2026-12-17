-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/shared/sh_meta.lua
local PLAYER = FindMetaTable("Player")

-- Get the current statut of the delivery mission
function PLAYER:IsOnDelivery()
    return self:GetLocalNWVar("SDeliverys:IsDelivering", false)
end

-- Get the current stage of the delivery mission
function PLAYER:GetDeliveryStage()
    return self:GetLocalNWVar("SDeliverys:DeliveryStage", 0)
end

-- Get the current point name of the delivery mission
function PLAYER:GetDeliveryPointName()
    return self:GetLocalNWVar("SDeliverys:DeliveryPointName", "Concesionnaire")
end

-- Get the current point position of the delivery mission
-- La position est réseautée en string ("x y z") car le type Vector n'est pas
-- supporté par toutes les versions de la lib LocalNWVar (conflit entre addons).
-- On reconvertit ici en Vector. Reste compatible si jamais c'est déjà un Vector.
function PLAYER:GetDeliveryPoint()

    local xValue = self:GetLocalNWVar("SDeliverys:DeliveryPoint", nil)

    if isvector(xValue) then return xValue end

    if isstring(xValue) then
        local x, y, z = xValue:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
        if x then return Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0) end
    end

    return Vector(0, 0, 0)

end

-- Get the current name of the package to deliver
function PLAYER:GetDeliveryPackage()
    return self:GetLocalNWVar("SDeliverys:DeliveryPackage", "Voiture")
end

-- Get the max missions a player can do
function PLAYER:GetMaxMissions()
    return self:GetLocalNWVar("SDeliverys:MaxMissions", 3)
end

-- Get the current amount of money the player win
function PLAYER:GetMissionWinning()
    return self:GetLocalNWVar("SDeliverys:MissionWinning", 0)
end

-- Get if the player can receive his money
function PLAYER:CanReceiveMoney()
    return self:GetLocalNWVar("SDeliverys:CanReceiveMoney", false)
end

if SERVER then
    
    -- Set the current statut of the delivery mission
    function PLAYER:SetOnDelivery(bValue)
        self:SetLocalNWVar("SDeliverys:IsDelivering", bValue)
    end

    -- Set the current stage of the delivery mission
    function PLAYER:SetDeliveryStage(iValue)
        self:SetLocalNWVar("SDeliverys:DeliveryStage", iValue)
    end

    -- Set the current point name of the delivery mission
    function PLAYER:SetDeliveryPointName(sValue)
        self:SetLocalNWVar("SDeliverys:DeliveryPointName", sValue)
    end

    function PLAYER:SetDeliveryPoint(vecValue)

        -- Les points sont stockés en JSON : une position peut revenir sous forme
        -- de string "[x y z]" ou de table. On la reconvertit en Vector si besoin.
        if isstring(vecValue) then
            local clean = vecValue:gsub("[%[%],]", " ")
            local x, y, z = clean:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
            if x then
                vecValue = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
            else
                vecValue = Vector(0, 0, 0)
            end
        elseif istable(vecValue) then
            local x = tonumber(vecValue.x or vecValue[1] or 0) or 0
            local y = tonumber(vecValue.y or vecValue[2] or 0) or 0
            local z = tonumber(vecValue.z or vecValue[3] or 0) or 0
            vecValue = Vector(x, y, z)
        end

        if not isvector(vecValue) then
            vecValue = Vector(0, 0, 0)
        end

        -- On réseau la position en STRING via LocalNWVar : le type Vector n'est PAS
        -- garanti d'exister dans la version active de la lib (selon l'ordre de
        -- chargement des addons => erreur "Vector is not an valid LocalNWVar type").
        -- Le type string est toujours supporté ; le getter la reconvertit en Vector.
        self:SetLocalNWVar("SDeliverys:DeliveryPoint", ("%.3f %.3f %.3f"):format(vecValue.x, vecValue.y, vecValue.z))
    end



    -- Set the current name of the package to deliver
    function PLAYER:SetDeliveryPackage(sValue)
        self:SetLocalNWVar("SDeliverys:DeliveryPackage", sValue)
    end

    -- Set the max missions a player can do
    function PLAYER:SetMaxMissions(iValue)
        self:SetLocalNWVar("SDeliverys:MaxMissions", iValue)
    end

    -- Set the current amount of money the player win
    function PLAYER:SetMissionWinning(iValue)
        self:SetLocalNWVar("SDeliverys:MissionWinning", iValue)
    end

    -- Set if the player can receive his money
    function PLAYER:SetCanReceiveMoney(bValue)
        self:SetLocalNWVar("SDeliverys:CanReceiveMoney", bValue)
    end

end
