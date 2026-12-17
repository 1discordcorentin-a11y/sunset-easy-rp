-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/shared/sh_functions.lua
-- Get a const from the table MKPoliceS.Constants
function MKPoliceS:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKPoliceS.Constants[sCategoryName] then
        return false, error("MKPoliceS.Constants[sCategory] is not a valid category")
    end

    return MKPoliceS.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKPoliceS.Utils
function MKPoliceS:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKPoliceS:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKPoliceS.Constants
function MKPoliceS:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKPoliceS.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKPoliceS.Constants
function MKPoliceS:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKPoliceS.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKPoliceS:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    local tWeaponsList = weapons.GetList()

    for i, t in ipairs(tWeaponsList) do

        if t.ClassName == sWeaponClass then
            return t
        end

    end

    local tWeaponInfos = weapons.Get(sWeaponClass)
    if istable(tWeaponInfos) then
        return tWeaponInfos
    end

    return false

end

-- Get the infos of a vehicle
function MKPoliceS:GetVehicleInfos(sVehicleClass)

    if not isstring(sVehicleClass) then
        return false, error("sVehicleClass is not valid string")
    end

    local tVehiclesList = list.Get("Vehicles")
    for s, t in pairs(tVehiclesList) do

        if s == sVehicleClass then
            return t
        end

    end

    return false

end


-- Find the nearest NPC Medic
function MKPoliceS:FindNearestEntity(pPlayer, sEntityClass)

    if not sEntityClass then return end

    local iDistance = 300 ^ 2
    local eFindedNPC = nil

    for i, eEntity in ipairs(ents.FindByClass(sEntityClass)) do

        if not IsValid(eEntity) then continue end
        local iDist = pPlayer:GetPos():DistToSqr(eEntity:GetPos())

        if iDist < iDistance then
            iDistance = iDist
            eFindedNPC = eEntity
        end

    end

    return eFindedNPC

end

-- Find a package by his unique id (uses a cached index built once for O(1) lookups)
-- Grade requis pour un véhicule de service gratuit (champ iGradeMin de la config,
-- grade du métier Policier dans opti_gms_police_rank). Le Chef de Police a accès
-- à tous ces véhicules, quel que soit son grade de chef (autre table de grades).
function MKPoliceS:HasVehicleGrade(pPlayer, tVehicle)

    local iMin = istable(tVehicle) and tonumber(tVehicle.iGradeMin) or nil
    if not iMin or iMin <= 1 then return true end
    if not IsValid(pPlayer) then return false end
    if TEAM_CHIEF and pPlayer:Team() == TEAM_CHIEF then return true end

    local iRank = isfunction(pPlayer.GetJobRank) and tonumber(pPlayer:GetJobRank()) or 1
    return (iRank or 1) >= iMin

end

function MKPoliceS:GetPackageByID(iUniqueId)

    if not isnumber(iUniqueId) then
        return false, error("iUniqueId is not valid number")
    end

    if not MKPoliceS._tPackageIndex then

        local tIndex = {}
        local tConfigs = {
            MKPoliceS.Config.WeaponsConfig,
            MKPoliceS.Config.ClothesConfig,
            MKPoliceS.Config.EquipsConfig,
            MKPoliceS.Config.VehiclesConfig
        }

        for _, tConfig in ipairs(tConfigs) do
            for _, t in ipairs(tConfig) do
                if t.iUniqueId then
                    -- on garde la première occurrence (même ordre de priorité que l'ancien scan)
                    tIndex[t.iUniqueId] = tIndex[t.iUniqueId] or t
                end
            end
        end

        MKPoliceS._tPackageIndex = tIndex

    end

    return MKPoliceS._tPackageIndex[iUniqueId] or false

end

-- Check if the player have a package
function MKPoliceS:HavePackageClient(iUniqueId, tPlayerData)

    if not isnumber(iUniqueId) then
        return false, error("iUniqueId is not valid number")
    end

    if not istable(tPlayerData) then
        return false, error("tPlayerData is not valid table")
    end

    for i, t in ipairs(tPlayerData) do

        if t.iUniqueId == iUniqueId then
            return true
        end

    end

    return false

end

-- Check all the config pos and return one with no vehicle in the area
function MKPoliceS:GetRandomSpawnPos()

    local tSpawnPos = MKPoliceS.Config.VehiclesSpawn
    local tVehicles = MKPoliceS.Config.VehiclesConfig

    for i, t in pairs(tSpawnPos) do

        local bIsFree = true
        for _, e in ipairs(ents.FindInSphere(t.vecPos, 200)) do

            if e:IsVehicle() then
                bIsFree = false
                break
            end

        end

        if bIsFree then
            return t
        end

    end

    return false

end
