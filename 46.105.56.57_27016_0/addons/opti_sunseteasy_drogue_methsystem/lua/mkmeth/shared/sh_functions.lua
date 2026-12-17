-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/mkmeth/shared/sh_functions.lua
-- Get a const from the table MKMeth.Constants
function MKMeth:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKMeth.Constants[sCategoryName] then
        return false, error("MKMeth.Constants[sCategory] is not a valid category")
    end

    return MKMeth.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKMeth.Utils
function MKMeth:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKMeth:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKMeth.Constants
function MKMeth:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKMeth.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKMeth.Constants
function MKMeth:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKMeth.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKMeth:GetFormattedTime(iTime, iType)

    iTime = iTime or 60
    iType = iType or 4

    local iHours = math.floor(iTime / 3600)
    local iMinutes = math.floor((iTime % 3600) / 60)
    local iRemainSeconds = iTime % 60

    local tTypes = {
        [1] = iHours,
        [2] = iMinutes,
        [3] = iRemainSeconds,
        [4] = iTime
    }

    return tTypes[iType]

end

-- Find a package by his unique id
function MKMeth:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = MKMeth.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end

function MKMeth:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKMeth.Config.DefaultMaxStock * iBoost)

end

function MKMeth:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKMeth.Config.TimeToProduce / iTime)

end

function MKMeth:CalculateValuesMeth(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iMethAmount = math.Round(eEntity:GetMethAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKMeth.Config.PriceMeth * iMethAmount) * iBoost)

end

function MKMeth:CalculateValuesMethPlayer(iResellBoost, iMethAmount)

    iResellBoost = iResellBoost or 0
    iMethAmount = iMethAmount or 0

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKMeth.Config.PriceMeth * iMethAmount) * iBoost)

end

-- Calculate the sound level of the entity
function MKMeth:CalculateSoundLevel(iBoostLevel)

    iBoostLevel = iBoostLevel or 0
    local tBoosts = {
        [0] = 70,
        [1] = 52.5,
        [2] = 35,
        [3] = 17.5,
        [4] = 0
    }

    return tBoosts[iBoostLevel]

end

function MKMeth:CalculateAmountMeth(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKMeth.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKMeth.Config.DefaultAmountProduce * iBoost) + (MKMeth.Config.DefaultAmountProduce * iAmountPerLevel))

end
