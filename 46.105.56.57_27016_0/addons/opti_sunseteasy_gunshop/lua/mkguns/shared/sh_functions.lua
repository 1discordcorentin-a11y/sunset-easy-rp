-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/shared/sh_functions.lua
-- Get a const from the table MKGunS.Constants
function MKGunS:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKGunS.Constants[sCategoryName] then
        return false, error("MKGunS.Constants[sCategory] is not a valid category")
    end

    return MKGunS.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKGunS.Utils
function MKGunS:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKGunS:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKGunS.Constants
function MKGunS:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKGunS.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKGunS.Constants
function MKGunS:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKGunS.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKGunS:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    local tWeaponsList = weapons.GetList()

    for i, t in ipairs(tWeaponsList) do

        if t.ClassName == sWeaponClass then
            return t
        end

    end

    return false

end

-- Get the price of a item by the rank of a player
function MKGunS:GetDiscountPrice(pPlayer, iAmount)
   
	if not IsValid(pPlayer) or not isnumber(iAmount) then return end
    -- La meilleure réduction entre le grade SAM et le VIP (à part depuis le 14/12/2026, addon sunseteasy_vip)
    local sGroup = SunsetVIP and SunsetVIP.MeilleureCle(pPlayer, MKGunS.Config.RanksDiscount, true) or pPlayer:GetUserGroup()
    if not isnumber(MKGunS.Config.RanksDiscount[sGroup]) then return iAmount end
    
    local iFinalPourcent = MKGunS.Config.RanksDiscount[sGroup]
    return (iAmount * iFinalPourcent)
    
end
