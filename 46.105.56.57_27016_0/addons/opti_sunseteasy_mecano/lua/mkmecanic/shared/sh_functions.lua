-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/mkmecanic/shared/sh_functions.lua
-- Get a const from the table MKMecanic.Constants
function MKMecanic:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKMecanic.Constants[sCategoryName] then
        return false, error("MKMecanic.Constants[sCategory] is not a valid category")
    end

    return MKMecanic.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKMecanic.Utils
function MKMecanic:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKMecanic:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKMecanic.Constants
function MKMecanic:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKMecanic.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKMecanic.Constants
function MKMecanic:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKMecanic.Constants["cColors"][sColorName]

end

-- Find all the vehicles around a player and a maxdistance
-- iMaxDistance is the SQUARED distance (see MKMecanic.Config.DistanceHealth)
function MKMecanic:FindVehiclesAroundPlayer(pPlayer, iMaxDistance)

    if not IsValid(pPlayer) then return {} end
    if not isnumber(iMaxDistance) then return {} end

    local tVehicles = {}

    -- ents.FindInSphere is implemented engine-side and only returns nearby
    -- entities, so we avoid iterating over the whole ents.GetAll() list.
    for i, e in ipairs(ents.FindInSphere(pPlayer:GetPos(), math.sqrt(iMaxDistance))) do

        if not IsValid(e) then continue end
        if not e:IsVehicle() then continue end

        tVehicles[#tVehicles + 1] = e

    end

    return tVehicles

end
