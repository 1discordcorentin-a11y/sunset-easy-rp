-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/shared/sh_functions.lua
-- Get a const from the table MKPoliceS.Constants
function MKFishs:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKFishs.Constants[sCategoryName] then
        return false, error("MKFishs.Constants[sCategory] is not a valid category")
    end

    return MKFishs.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKFishs.Utils
function MKFishs:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKFishs:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKFishs.Constants
function MKFishs:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKFishs.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKFishs.Constants
function MKFishs:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKFishs.Constants["cColors"][sColorName]

end

-- Check if a world-space AABB (eMins/eMaxs) overlaps a box defined by two arbitrary corners.
-- Corners are normalized with min/max so the zone works regardless of the order they were placed.
local function AABBOverlapsBox( eMins, eMaxs, vecA, vecB )

    local minX, maxX = math.min(vecA.x, vecB.x), math.max(vecA.x, vecB.x)
    local minY, maxY = math.min(vecA.y, vecB.y), math.max(vecA.y, vecB.y)
    local minZ, maxZ = math.min(vecA.z, vecB.z), math.max(vecA.z, vecB.z)

    return eMins.x <= maxX and eMaxs.x >= minX
       and eMins.y <= maxY and eMaxs.y >= minY
       and eMins.z <= maxZ and eMaxs.z >= minZ

end

-- Check if a player is in a box zone.
-- Same "the player's volume touches the zone" semantics as the old ents.FindInBox version,
-- but with pure vector math: no per-tick entity query, no disk access.
function MKFishs:CheckPlayerZone( pPlayer, tFishingZones )

    if not IsValid(pPlayer) then return false end
    if not tFishingZones then return false end

    local eMins, eMaxs = pPlayer:WorldSpaceAABB()

    for i = 1, #tFishingZones do

        local t = tFishingZones[i]
        if t.vecStartPos and t.vecEndPos and AABBOverlapsBox( eMins, eMaxs, t.vecStartPos, t.vecEndPos ) then
            return true
        end

    end

    return false

end

-- Resolve a fish type name to its index in the config (built lazily, cached).
-- Used to send inventories over the network as compact type indices instead of full tables.
function MKFishs:GetFishTypeIndex(sFishName)

    if not MKFishs.tFishIndexByName then

        MKFishs.tFishIndexByName = {}
        for i = 1, #MKFishs.Config.FishsTypes do
            MKFishs.tFishIndexByName[MKFishs.Config.FishsTypes[i].sFishName] = i
        end

    end

    return MKFishs.tFishIndexByName[sFishName] or 0

end

-- Give a random fish to a player (calculate the rarity by chance in the configuration)
function MKFishs:GiveRandomFish()

    -- Tirage pondéré par iFishChance : chaque poisson sort avec la probabilité
    -- de la config (l'ancien calcul "chance la plus proche" rendait le Requin impossible)
    local tFishs = MKFishs.Config.FishsTypes

    local iTotal = 0
    for i = 1, #tFishs do
        iTotal = iTotal + math.max(tFishs[i].iFishChance or 0, 0)
    end
    if iTotal <= 0 then return false end

    local iRoll = math.Rand(0, iTotal)
    for i = 1, #tFishs do
        iRoll = iRoll - math.max(tFishs[i].iFishChance or 0, 0)
        if iRoll <= 0 then return tFishs[i] end
    end

    return tFishs[#tFishs]

end

-- Check how much same fish in the player inventory
function MKFishs:CheckFishInInventory(tFishsTable, sFishName)

    if not istable(tFishsTable) then return false end
    if not isstring(sFishName) then return false end

    local iCount, iTotalAmount = 0, 0
    for i = 1, #tFishsTable do

        local tFish = tFishsTable[i]
        if tFish.sFishName == sFishName then
            iCount = iCount + 1
            iTotalAmount = iTotalAmount + tFish.iFishPrice
        end

    end

    return iCount, iTotalAmount

end
