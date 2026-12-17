-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/shared/sh_functions.lua
-- Get a const from the table MKBSeller.Constants
function MKBSeller:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKBSeller.Constants[sCategoryName] then
        return false, error("MKBSeller.Constants[sCategory] is not a valid category")
    end

    return MKBSeller.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKBSeller.Utils
function MKBSeller:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKBSeller:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKBSeller.Constants
function MKBSeller:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKBSeller.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKBSeller.Constants
function MKBSeller:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKBSeller.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKBSeller:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    -- weapons.Get() already does a direct class lookup, so iterating the whole
    -- weapons.GetList() (hundreds of entries on DarkRP) was redundant work.
    local tWeaponInfos = weapons.Get(sWeaponClass)
    if istable(tWeaponInfos) then
        return tWeaponInfos
    end

    return false

end

-- Find the nearest NPC Medic
function MKBSeller:FindNearestEntity(pPlayer, sEntityClass)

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
