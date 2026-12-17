-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/mkfood/shared/sh_functions.lua
-- Get a const from the table MKFood.Constants
function MKFood:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKFood.Constants[sCategoryName] then
        return false, error("MKFood.Constants[sCategory] is not a valid category")
    end

    return MKFood.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKFood.Utils
function MKFood:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKFood:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKFood.Constants
function MKFood:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKFood.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKFood.Constants
function MKFood:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKFood.Constants["cColors"][sColorName]

end

-- Get the price of a item by the rank of a player
function MKFood:GetDiscountPrice(pPlayer, iAmount)
   
	if not IsValid(pPlayer) or not isnumber(iAmount) then return end
    -- La meilleure réduction entre le grade SAM et le VIP (à part depuis le 14/12/2026, addon sunseteasy_vip)
    local sGroup = SunsetVIP and SunsetVIP.MeilleureCle(pPlayer, MKFood.Config.RanksDiscount, true) or pPlayer:GetUserGroup()
    if not isnumber(MKFood.Config.RanksDiscount[sGroup]) then return iAmount end
    
    local iFinalPourcent = MKFood.Config.RanksDiscount[sGroup]
    return (iAmount * iFinalPourcent)
    
end
