-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/shared/sh_gang_system.lua
-- Coût XP pour ATTEINDRE le niveau L (depuis L-1). Courbe voulue :
--   niveaux 1->10 : rampe douce (100 au niv1 ... 1000 au niv10)
--   niveaux 10->50 : montée 1000 -> 10 000
--   niveaux 50->100 : montée 10 000 -> 100 000
local function GangLevelCost( L )
    if( L <= 0 ) then return 0 end
    if( L <= 10 ) then
        return 100 * L
    elseif( L <= 50 ) then
        return 1000 * (10 ^ ((L - 10) / 40))
    else
        return 10000 * (10 ^ ((L - 50) / 50))
    end
end

-- XP cumulée pour passer du niveau `from` au niveau `to`.
function BRICKS_SERVER.Func.GetGangExpToLevel( from, to )
    local total = 0
    for L = (from or 0) + 1, (to or 0) do
        total = total + GangLevelCost( L )
    end
    return total
end

-- Niveau atteint pour un total d'XP donné (même courbe).
function BRICKS_SERVER.Func.GangLevelFromExp( exp )
    exp = exp or 0
    local maxL = (BRICKS_SERVER.CONFIG.GANGS or {})["Max Level"] or 100
    local total, lvl = 0, 0
    for L = 1, maxL do
        total = total + GangLevelCost( L )
        if( total <= exp ) then lvl = L else break end
    end
    return lvl
end

function BRICKS_SERVER.Func.GetGangCurLevelExp( gangID )
    local gangTable = (BRICKS_SERVER_GANGS or {})[gangID or 0]

    if( not gangTable ) then
        return 0
    end

    return (gangTable.Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, gangTable.Level or 0 )
end

function BRICKS_SERVER.Func.GangGetLevel( gangID )
    local gangTable = (BRICKS_SERVER_GANGS or {})[gangID or 0]

    if( not gangTable ) then
        return 0
    end

    return gangTable.Level or 0
end

function BRICKS_SERVER.Func.FormatGangEXP( number )
	local finalString = number
	
	if( finalString > 1000000 ) then
		finalString = math.Round( finalString/1000000, 1 ) .. "M"
	elseif( finalString > 1000 ) then
		finalString = math.Round( finalString/1000, 1 ) .. "K"
	else
		finalString = math.Round( finalString )
	end

	return finalString
end

-- Améliorations achetables (onglet "Améliorations") : niveau stocké dans Upgrades[StoreKey].
function BRICKS_SERVER.Func.GangGetShopUpgradeLevel( gangID, key, newGangTable )
    local cfg = (BRICKS_SERVER.DEVCONFIG.GangShopUpgrades or {})[key]
    if( not cfg ) then return 0 end

    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})
    return ((gangTable.Upgrades or {})[cfg.StoreKey]) or 0
end

-- Valeur effective d'une amélioration = Base + niveau*Step, plafonnée à Max.
function BRICKS_SERVER.Func.GangGetShopUpgradeValue( gangID, key, newGangTable )
    local cfg = (BRICKS_SERVER.DEVCONFIG.GangShopUpgrades or {})[key]
    if( not cfg ) then return 0 end

    local level = BRICKS_SERVER.Func.GangGetShopUpgradeLevel( gangID, key, newGangTable )
    return math.Clamp( (cfg.Base or 0)+level*(cfg.Step or 0), (cfg.Base or 0), (cfg.Max or 0) )
end

-- Craft d'armes : les déblocages sont stockés dans Upgrades.CraftUnlocks = { [class] = true } (persisté en JSON).
function BRICKS_SERVER.Func.GangGetCraftUnlocks( gangID, newGangTable )
    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})
    return (gangTable.Upgrades or {}).CraftUnlocks or {}
end

function BRICKS_SERVER.Func.GangHasCraftUnlock( gangID, class, newGangTable )
    if( not isstring( class ) ) then return false end
    return BRICKS_SERVER.Func.GangGetCraftUnlocks( gangID, newGangTable )[class] and true or false
end

-- Coût de déblocage (Suncoins) d'une arme : surcharge par arme (UnlockSunCoins) sinon valeur globale.
function BRICKS_SERVER.Func.GangGetCraftUnlockCost( weaponCfg )
    return math.max( 0, math.floor( (weaponCfg and weaponCfg.UnlockSunCoins) or BRICKS_SERVER.DEVCONFIG.GangCraftUnlockSunCoins or 1000 ) )
end

-- Prix de fabrication (argent banque famille) d'une arme : surcharge par arme (Price) sinon valeur globale.
function BRICKS_SERVER.Func.GangGetCraftPrice( weaponCfg )
    return math.max( 0, math.floor( (weaponCfg and weaponCfg.Price) or BRICKS_SERVER.DEVCONFIG.GangCraftPrice or 100000 ) )
end

-- Voitures : mêmes principes que le craft, déblocages stockés dans Upgrades.CarUnlocks = { [class] = true }.
function BRICKS_SERVER.Func.GangGetCarUnlocks( gangID, newGangTable )
    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})
    return (gangTable.Upgrades or {}).CarUnlocks or {}
end

function BRICKS_SERVER.Func.GangHasCarUnlock( gangID, class, newGangTable )
    if( not isstring( class ) ) then return false end
    return BRICKS_SERVER.Func.GangGetCarUnlocks( gangID, newGangTable )[class] and true or false
end

function BRICKS_SERVER.Func.GangGetCarUnlockCost( carCfg )
    return math.max( 0, math.floor( (carCfg and carCfg.UnlockSunCoins) or BRICKS_SERVER.DEVCONFIG.GangCarUnlockSunCoins or 2000 ) )
end

function BRICKS_SERVER.Func.GangGetCarSpawnPrice( carCfg )
    return math.max( 0, math.floor( (carCfg and carCfg.Price) or BRICKS_SERVER.DEVCONFIG.GangCarSpawnPrice or 250000 ) )
end

-- Retrouve la config d'une voiture par sa classe (source de vérité partagée).
function BRICKS_SERVER.Func.GangFindCar( class )
    if( not isstring( class ) or class == "" ) then return nil end
    for _, c in ipairs( BRICKS_SERVER.DEVCONFIG.GangCars or {} ) do
        if( c.Class == class ) then return c end
    end
    return nil
end

-- Boost famille (x2 XP / territoires) : expiration stockée dans Upgrades.BoostUntil (epoch os.time).
function BRICKS_SERVER.Func.GangBoostActive( gangID, newGangTable )
    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})
    return ((gangTable.Upgrades or {}).BoostUntil or 0) > os.time()
end

function BRICKS_SERVER.Func.GangBoostRemaining( gangID, newGangTable )
    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})
    return math.max( 0, ((gangTable.Upgrades or {}).BoostUntil or 0) - os.time() )
end

-- Banque max = amélioration "Bank" (remplace l'ancien upgrade MaxBalance partout).
function BRICKS_SERVER.Func.GangGetMaxBalance( gangID, newGangTable )
    return BRICKS_SERVER.Func.GangGetShopUpgradeValue( gangID, "Bank", newGangTable )
end

-- Nombre max de rangs = amélioration "Ranks" (base 2 : Chef + Membre, +1 par rang acheté, plafond GangRankLimit).
function BRICKS_SERVER.Func.GangGetMaxRanks( gangID, newGangTable )
    return BRICKS_SERVER.Func.GangGetShopUpgradeValue( gangID, "Ranks", newGangTable )
end

-- Compte les associations d'un gang d'un type donné ("Allies" / "War"), dans les deux sens de stockage.
function BRICKS_SERVER.Func.GangCountAssociations( gangID, assocType )
    local count = 0

    for k, v in pairs( BRS_GANG_ASSOCIATIONS or {} ) do
        if( not istable( v ) ) then continue end

        if( k == gangID ) then
            for k2, t in pairs( v ) do
                if( t == assocType ) then count = count+1 end
            end
        elseif( v[gangID] == assocType ) then
            count = count+1
        end
    end

    return count
end

-- Nombre max de membres = places de base (gratuites) + places achetées en Suncoins, plafonné.
-- Les places achetées sont stockées dans gangTable.Upgrades.MemberSlots (persisté).
function BRICKS_SERVER.Func.GangGetMaxMembers( gangID, newGangTable )
    local gangTable = newGangTable or ((BRICKS_SERVER_GANGS or {})[gangID] or {})

    local base = BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots or 5
    local maxCap = BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots or 20

    local bought = ((gangTable.Upgrades or {}).MemberSlots) or 0

    return math.Clamp( base+bought, base, maxCap )
end

function BRICKS_SERVER.Func.GangGetUpgradeInfo( gangID, key, newGangTable )
    local gangTable = (not newGangTable and ((BRICKS_SERVER_GANGS or {})[gangID] or {})) or newGangTable

    local upgradesConfig = (BRICKS_SERVER.CONFIG.GANGS.Upgrades or {})[key] or {}
    local upgradesConfigTiers = upgradesConfig.Tiers or {}

    if( not gangTable or not gangTable.Upgrades or not gangTable.Upgrades[key] ) then
        return upgradesConfig.Default or {}
    end
    
    local upgrade = math.Clamp( (gangTable.Upgrades[key] or 1), 0, #upgradesConfigTiers )

    local reqInfo, devConfigReqInfo = (upgradesConfigTiers[upgrade] or {}).ReqInfo, (BRICKS_SERVER.DEVCONFIG.GangUpgrades[key] or {}).ReqInfo or {}
    if( reqInfo and #reqInfo >= #devConfigReqInfo ) then
        return reqInfo
    else
        local reqInfoDefault = {}
        for k, v in pairs( devConfigReqInfo ) do
            if( v[2] == "integer" ) then
                reqInfoDefault[k] = 0
            elseif( v[2] == "table" ) then
                reqInfoDefault[k] = {}
            else
                reqInfoDefault[k] = ""
            end
        end

        return reqInfoDefault
    end
end

function BRICKS_SERVER.Func.GangGetUpgradeBought( gangID, key )
    local gangTable = (BRICKS_SERVER_GANGS or {})[gangID] or {}

    if( gangTable and gangTable.Upgrades and gangTable.Upgrades[key] and gangTable.Upgrades[key] > 0 ) then
        return true
    end

    return false
end

function BRICKS_SERVER.Func.GangGetInboxReqInfo( receiverKey, inboxKey )
    if( BRS_GANG_INBOXES and BRS_GANG_INBOXES[receiverKey] and BRS_GANG_INBOXES[receiverKey][inboxKey] and BRS_GANG_INBOXES[receiverKey][inboxKey].ReqInfo ) then 
        return BRS_GANG_INBOXES[receiverKey][inboxKey].ReqInfo
    end

    return false
end

function BRICKS_SERVER.Func.CheckGangName( name )
	local nameLen = string.len( name )
	if( nameLen > BRICKS_SERVER.DEVCONFIG.GangNameCharMax or nameLen < BRICKS_SERVER.DEVCONFIG.GangNameCharMin ) then return false end

	if( string.match( string.Replace( name, " ", "" ), "[%W]" ) ) then return false end

    return true
end

function BRICKS_SERVER.Func.CheckGangIconURL( url )
    if( not string.StartWith( url, "http" ) ) then
        for k, v in ipairs( BRICKS_SERVER.DEVCONFIG.PresetGangIcons ) do
            if( url == v ) then return true end
        end

        return false
    end

    if( string.len( url ) > BRICKS_SERVER.DEVCONFIG.GangIconCharLimit ) then return false end 

    local validImageEndings = { ".png", ".jpg", ".jpeg" }
    local foundValidEnding = false
    for k, v in ipairs( validImageEndings ) do
        if( not string.EndsWith( url, v ) ) then continue end

        foundValidEnding = true
        break
    end

    if( not foundValidEnding ) then return false end

    for k, v in ipairs( BRICKS_SERVER.DEVCONFIG.GangURLWhitelist ) do
        if( string.StartWith( url, v ) ) then return true end
    end

    return false
end
