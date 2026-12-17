-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/shared/sh_functions.lua
-- Get a const from the table MKEntreP.Constants
function MKEntreP:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKEntreP.Constants[sCategoryName] then
        return false, error("MKEntreP.Constants[sCategory] is not a valid category")
    end

    return MKEntreP.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKEntreP.Utils
function MKEntreP:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKEntreP:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKEntreP.Constants
function MKEntreP:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKEntreP.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKEntreP.Constants
function MKEntreP:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKEntreP.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKEntreP:GetFormattedTime(iTime, iType)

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
function MKEntreP:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    return MKEntreP.Config.ShopConfig[sConfigId] or false

end

function MKEntreP:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKEntreP.Config.DefaultMaxStock * iBoost)

end

function MKEntreP:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKEntreP.Config.TimeToProduce / iTime)

end

function MKEntreP:CalculateValuesCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]

	local iTabletChoice = eEntity:GetTabletChoice()
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iCocaineAmount = math.Round(eEntity:GetCocaineAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1
	local iDefaultPrice = MKEntreP.Config.PriceCocaine
    
    if iTabletChoice == 1 then
        return ((iDefaultPrice * iCocaineAmount) * iBoost)
    end

	return (((iDefaultPrice * MKEntreP.Config.MultiplicationIllegal) * iCocaineAmount) * iBoost)
    
end

function MKEntreP:CalculateValuesCocainePlayer(iResellBoost, iCocaineAmount, iTabletChoice)

    iResellBoost = iResellBoost or 0
    iCocaineAmount = iCocaineAmount or 0
    iTabletChoice = iTabletChoice or 1

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1
    local iDefaultPrice = MKEntreP.Config.PriceCocaine

    if iTabletChoice == 1 then
        return ((iDefaultPrice * iCocaineAmount) * iBoost)
    end

    return (((iDefaultPrice * MKEntreP.Config.MultiplicationIllegal) * iCocaineAmount) * iBoost)

end

-- Get the element of a stage
function MKEntreP:GetElementStage(iStage, iElement)

    iStage = iStage or 1
    iElement = iElement or 1

    return MKEntreP.Config.ElementsProduction[iStage][iElement]

end

-- Calculate the sound level of the entity
function MKEntreP:CalculateSoundLevel(iBoostLevel)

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

function MKEntreP:CalculateAmountCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKEntreP.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKEntreP.Config.DefaultAmountProduce * iBoost) + (MKEntreP.Config.DefaultAmountProduce * iAmountPerLevel))

end
