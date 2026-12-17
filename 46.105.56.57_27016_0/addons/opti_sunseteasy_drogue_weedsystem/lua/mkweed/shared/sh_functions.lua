-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/mkweed/shared/sh_functions.lua
-- Get a const from the table MKWeed.Constants
function MKWeed:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKWeed.Constants[sCategoryName] then
        return false, error("MKWeed.Constants[sCategory] is not a valid category")
    end

    return MKWeed.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKWeed.Utils
function MKWeed:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKWeed:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKWeed.Constants
function MKWeed:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKWeed.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKWeed.Constants
function MKWeed:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKWeed.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKWeed:GetFormattedTime(iTime, iType)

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
function MKWeed:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = MKWeed.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end

function MKWeed:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKWeed.Config.DefaultMaxStock * iBoost)

end

function MKWeed:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKWeed.Config.TimeToProduce / iTime)

end

function MKWeed:CalculateValuesWeed(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iWeedAmount = math.Round(eEntity:GetWeedAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKWeed.Config.PriceWeed * iWeedAmount) * iBoost)

end

function MKWeed:CalculateValuesWeedPlayer(iResellBoost, iWeedAmount)

    iResellBoost = iResellBoost or 0
    iWeedAmount = iWeedAmount or 0

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKWeed.Config.PriceWeed * iWeedAmount) * iBoost)

end

-- Calculate the sound level of the entity
function MKWeed:CalculateSoundLevel(iBoostLevel)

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

function MKWeed:CalculateAmountWeed(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKWeed.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKWeed.Config.DefaultAmountProduce * iBoost) + (MKWeed.Config.DefaultAmountProduce * iAmountPerLevel))

end
