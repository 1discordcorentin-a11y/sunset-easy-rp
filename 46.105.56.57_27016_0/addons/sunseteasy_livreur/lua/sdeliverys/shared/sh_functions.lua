-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/shared/sh_functions.lua
-- Get a const from the table MKPoliceS.Constants
function SDeliverys:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not SDeliverys.Constants[sCategoryName] then
        return false, error("SDeliverys.Constants[sCategory] is not a valid category")
    end

    return SDeliverys.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table SDeliverys.Utils
function SDeliverys:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return SDeliverys:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table SDeliverys.Constants
function SDeliverys:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return SDeliverys.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table SDeliverys.Constants
function SDeliverys:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return SDeliverys.Constants["cColors"][sColorName]

end

-- Find the NPC of delivery
function SDeliverys:FindNPC()

    for _, eEnt in ipairs(ents.FindByClass("sdeliverys_npc")) do
        return eEnt
    end

    return false

end

-- Find a package by his unique id
function SDeliverys:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = SDeliverys.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end
