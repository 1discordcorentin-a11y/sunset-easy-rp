-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_ui_menu.lua
-- Sunset Famille UI - logique client (payload + bridge + ouverture)
-- Remplace le menu VGUI "bricks_server_gangmenu" par une interface DHTML (template dans cl_gang_ui_html.lua).
-- Toutes les actions passent par les net messages d'origine : aucun changement serveur.
-- Clients 32 bits : même menu en Lua pur (cl_gang_ui_menu_lua.lua), mêmes données (BuildPayload)
-- et mêmes actions (SG.Actions, partagées avec le pont JS).

local SG = BRICKS_SERVER.SGANG or {}
BRICKS_SERVER.SGANG = SG

SG.assocSearch = SG.assocSearch or ""

local tUISounds = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav"
}

--[[ ---------------------------------------------------------------- helpers ]]--

local function ColorCSS( c )
    if( not istable( c ) and not IsColor( c ) ) then return "#9aa0c3" end
    return string.format( "rgb(%d,%d,%d)", math.floor( c.r or 255 ), math.floor( c.g or 255 ), math.floor( c.b or 255 ) )
end

local function IconURL( icon )
    if( not isstring( icon ) or icon == "" ) then return "" end
    if( string.StartWith( icon, "http" ) ) then return icon end
    if( string.find( icon, "/", 1, true ) ) then
        return "asset://garrysmod/materials/" .. icon
    end
    return "asset://garrysmod/materials/bricks_server/" .. icon
end

local function SafeL( key, ... )
    local ok, res = pcall( BRICKS_SERVER.Func.L, key, ... )
    return (ok and res) or key
end

local function WordTime( seconds )
    local ok, res = pcall( BRICKS_SERVER.Func.FormatWordTime, math.max( 0, math.floor( seconds or 0 ) ) )
    return (ok and res) or (math.floor( seconds or 0 ) .. "s")
end

local function TimeInPlace( t )
    local ok, res = pcall( BRICKS_SERVER.Func.FormatTimeInPlace, t )
    return (ok and res) or ""
end

local function GetMenuHTML()
    if( IsValid( SG.vFrame ) and IsValid( SG.vFrame.vHTML ) ) then
        return SG.vFrame.vHTML
    end
    return false
end

-- Menu ouvert (HTML 64 bits ou Lua 32 bits) ?
local function IsMenuOpen()
    if( GetMenuHTML() ) then return true end
    return (SG.IsLuaOpen and SG:IsLuaOpen()) and true or false
end

-- Envoie une table JSON au JS de facon chunkee (limite QueueJavascript)
local function PushJSON( jsFunc, tbl )
    local vHTML = GetMenuHTML()
    if( not vHTML ) then return end

    local sJson = util.TableToJSON( tbl or {} ) or "{}"

    vHTML:QueueJavascript( "window.__sgbuf = '';" )

    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        local sPart = sJson:sub( i, i+iChunk-1 ):gsub( "\\", "\\\\" ):gsub( "'", "\\'" )
        vHTML:QueueJavascript( "window.__sgbuf += '" .. sPart .. "';" )
    end

    vHTML:QueueJavascript( "window." .. jsFunc .. " && " .. jsFunc .. "(JSON.parse(window.__sgbuf));" )
end

-- Envoie une mise à jour au menu ouvert : fonction JS du DHTML, ou même nom côté menu Lua
local function Push( jsFunc, tbl )
    PushJSON( jsFunc, tbl )
    if( SG.LuaReceive ) then SG:LuaReceive( jsFunc, tbl ) end
end

--[[ ---------------------------------------------------------------- payload ]]--

local function BuildMemberList( gangID, gangTable )
    local members = {}
    local roles = gangTable.Roles or {}

    for sid, v in pairs( gangTable.Members or {} ) do
        local ply = player.GetBySteamID( sid )
        local rankID = v[2] or 1
        local role = roles[rankID] or {}

        members[#members+1] = {
            sid = sid,
            name = (IsValid( ply ) and ply:Nick()) or v[1] or "NIL",
            rankId = rankID,
            rankName = role[1] or "?",
            rankCss = ColorCSS( role[2] ),
            online = IsValid( ply ) and true or false,
            isOwner = (gangTable.Owner or "") == sid
        }
    end

    return members
end

local function BuildRoleList( gangTable )
    local roles = {}
    for k, v in ipairs( gangTable.Roles or {} ) do
        local c = v[2] or {}
        roles[#roles+1] = {
            id = k,
            name = v[1] or "?",
            color = { r = math.floor( c.r or 189 ), g = math.floor( c.g or 195 ), b = math.floor( c.b or 199 ) },
            css = ColorCSS( v[2] ),
            perms = v[3] or {}
        }
    end
    return roles
end

local function BuildChat( gangID, gangTable )
    local chat = {}
    if( not BRS_GANG_CHATS or not BRS_GANG_CHATS[gangID] ) then return chat end

    local sorted = table.Copy( BRS_GANG_CHATS[gangID] )
    table.SortByMember( sorted, 1, true )

    local roles = gangTable.Roles or {}
    for _, v in ipairs( sorted ) do
        local memberTable = (gangTable.Members or {})[v[3]] or {}
        local groupData = roles[memberTable[2] or 0] or {}

        chat[#chat+1] = {
            name = memberTable[1] or "NIL",
            color = ColorCSS( groupData[2] ),
            msg = v[2] or "",
            timeAgo = TimeInPlace( v[1] )
        }
    end

    return chat
end

local function BuildInbox()
    local inbox = {}
    local me = LocalPlayer()

    local sorted = BRICKS_SERVER.Func.GangGenerateInbox() or {}
    table.SortByMember( sorted, "Time", false )

    for _, v in ipairs( sorted ) do
        local devCfg = BRICKS_SERVER.DEVCONFIG.GangNotifications[v.Type]
        if( not devCfg ) then continue end

        local header = devCfg.Name or v.Type
        if( devCfg.FormatHeader ) then
            local ok, res = pcall( devCfg.FormatHeader, v.ReqInfo )
            if( ok and res ) then header = res end
        end

        local desc = ""
        if( devCfg.FormatDescription ) then
            local ok, res = pcall( devCfg.FormatDescription, v.ReqInfo )
            if( ok and res ) then desc = res end
        end

        local canEdit = (v.ReceiverKey or "") == me:SteamID() or me:GangHasPermission( "EditInbox" )

        inbox[#inbox+1] = {
            rk = tostring( v.ReceiverKey ),
            key = v.Key,
            header = header,
            desc = desc,
            timeAgo = SafeL( "gangTimeAgo", WordTime( os.time()-(v.Time or os.time()) ) ),
            canAccept = (canEdit and devCfg.AcceptFunc) and true or false,
            canDecline = canEdit and true or false
        }
    end

    return inbox
end

local function BuildRewardChips( rewards )
    local chips = {}
    for key, val in pairs( rewards or {} ) do
        local devCfg = BRICKS_SERVER.DEVCONFIG.GangRewards[key]
        if( not devCfg ) then continue end

        local ok, text = pcall( devCfg.FormatDescription, val )
        if( not ok or not text ) then continue end

        chips[#chips+1] = { text = text, color = ColorCSS( devCfg.Color ) }
    end
    return chips
end

-- Succès affichés par CHAÎNE (Type) avec un seul palier actif à la fois :
-- on complète un palier -> le suivant se révèle, jusqu'au palier final (affichage progressif).
local function BuildAchievements( gangID, gangTable )
    local chains = {}
    if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then return chains end

    -- Regrouper les paliers par Type
    local byType = {}
    for k, v in pairs( BRICKS_SERVER.CONFIG.GANGS.Achievements or {} ) do
        local devCfg = (BRICKS_SERVER.DEVCONFIG.GangAchievements or {})[v.Type]
        if( not devCfg ) then continue end

        byType[v.Type] = byType[v.Type] or {}
        table.insert( byType[v.Type], { key = k, cfg = v } )
    end

    for typeKey, tiers in pairs( byType ) do
        local devCfg = BRICKS_SERVER.DEVCONFIG.GangAchievements[typeKey]

        -- Trier les paliers par seuil croissant
        table.sort( tiers, function( a, b )
            local ga = (isfunction( devCfg.GetGoal ) and devCfg.GetGoal( a.cfg.ReqInfo )) or 0
            local gb = (isfunction( devCfg.GetGoal ) and devCfg.GetGoal( b.cfg.ReqInfo )) or 0
            return ga < gb
        end )

        -- Progression courante de la chaîne (gangID nécessaire aux types calculés : territoires, alliances...)
        local progress = 0
        if( isfunction( devCfg.GetProgress ) ) then
            local ok, res = pcall( devCfg.GetProgress, gangTable, gangID )
            if( ok ) then progress = res or 0 end
        end

        -- Palier actif = 1er non complété ; compter les complétés
        local doneCount, activeTier, activeIndex = 0, nil, 0
        for i, t in ipairs( tiers ) do
            if( BRICKS_SERVER.Func.GangGetAchievementCompleted( gangID, t.key ) ) then
                doneCount = doneCount+1
            elseif( not activeTier ) then
                activeTier = t
                activeIndex = i
            end
        end

        local chain = {
            type = typeKey,
            name = devCfg.Name or typeKey,
            total = #tiers,
            done = doneCount,
            allDone = doneCount >= #tiers
        }

        if( activeTier ) then
            local goal = (isfunction( devCfg.GetGoal ) and devCfg.GetGoal( activeTier.cfg.ReqInfo )) or 0

            local progressText = math.floor( progress ) .. "/" .. math.floor( goal )
            if( isfunction( devCfg.Format ) ) then
                local ok, res = pcall( devCfg.Format, progress, goal )
                if( ok and res ) then progressText = res end
            end

            chain.tierIndex = activeIndex
            chain.tierName = activeTier.cfg.Name or ""
            chain.desc = activeTier.cfg.Description or ""
            chain.icon = IconURL( activeTier.cfg.Icon )
            chain.pct = math.floor( math.Clamp( 100*(progress/math.max( 1, goal )), 0, 100 ) )
            chain.progressText = progressText
            chain.rewards = BuildRewardChips( activeTier.cfg.Rewards )
        else
            local last = tiers[#tiers]
            chain.icon = IconURL( last and last.cfg.Icon )
            chain.desc = "Tous les paliers de cette chaîne sont débloqués !"
        end

        chains[#chains+1] = chain
    end

    table.sort( chains, function( a, b ) return a.name < b.name end )

    return chains
end

local function BuildLeaderboards()
    local list = {}
    if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then return list end

    local needGangs = false
    for k, v in SortedPairs( BRICKS_SERVER.CONFIG.GANGS.Leaderboards or {} ) do
        -- type retire (ex: StorageItems) : on ignore l'entree
        local devCfg = (BRICKS_SERVER.DEVCONFIG.GangLeaderboards or {})[v.Type]
        if( not devCfg ) then continue end

        -- BRS_GANG_LEADERBOARDS[k] = top N trie { [rang] = { GangID, SortValue } }
        local entries = (BRS_GANG_LEADERBOARDS or {})[k] or {}

        local rows = {}
        for rank, entry in ipairs( entries ) do
            local valueText = tostring( entry.SortValue or 0 )
            if( isfunction( devCfg.FormatDescription ) ) then
                local ok, res = pcall( devCfg.FormatDescription, entry.SortValue or 0 )
                if( ok and res ) then valueText = res end
            end

            local gangName, gangIcon
            local gTable = (BRICKS_SERVER_GANGS or {})[entry.GangID]
            if( gTable ) then
                gangName, gangIcon = gTable.Name, IconURL( gTable.Icon )
            else
                needGangs = true
            end

            rows[#rows+1] = {
                rank = rank,
                gangId = entry.GangID or 0,
                gangName = gangName,
                gangIcon = gangIcon,
                valueText = valueText,
                isMine = (entry.GangID == LocalPlayer():GetGangID()) and true or false
            }
        end

        list[#list+1] = {
            name = v.Name or "?",
            color = ColorCSS( v.Color ),
            rows = rows
        }
    end

    if( needGangs ) then
        BRICKS_SERVER.Func.RequestLeaderboardGangs()
    end

    return list
end

local function BuildTerritories()
    local list = {}
    if( not BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then return list end

    -- Source de vérité = les zones (table MySQL), avec nom/couleur propres. Récompenses = défaut config.
    local defRewards = BRICKS_SERVER.DEVCONFIG.GangZoneDefaultRewards or {}
    local defRewardTime = BRICKS_SERVER.DEVCONFIG.GangZoneRewardTime

    local needGangs = false
    for k, z in SortedPairs( BRS_GANG_ZONES or {} ) do
        local col = istable( z.color ) and { r = z.color[1] or 255, g = z.color[2] or 255, b = z.color[3] or 255 } or nil

        local tTable = (BRS_GANG_TERRITORIES or {})[k] or {}
        local claimed = tTable.Claimed and true or false

        local gangName, gangIcon
        if( claimed and tTable.GangID ) then
            local gTable = (BRICKS_SERVER_GANGS or {})[tTable.GangID]
            if( gTable ) then
                gangName, gangIcon = gTable.Name, IconURL( gTable.Icon )
            else
                needGangs = true
            end
        end

        list[#list+1] = {
            name = z.name or "?",
            color = ColorCSS( col ),
            claimed = claimed,
            claimedAgo = claimed and SafeL( "gangTimeAgo", WordTime( os.time()-(tTable.ClaimedAt or 0) ) ) or "",
            gangName = gangName,
            gangIcon = gangIcon,
            rewards = BuildRewardChips( defRewards ),
            rewardEvery = (defRewardTime and WordTime( defRewardTime )) or false
        }
    end

    if( needGangs ) then
        BRICKS_SERVER.Func.RequestTerritoryGangs()
    end

    return list
end

local function FormatUpgradeValue( cfg, value )
    if( (cfg.Type or "number") == "money" ) then
        return DarkRP.formatMoney( value )
    end
    return string.Comma( value ) .. (cfg.Suffix or "")
end

local function BuildShopUpgrades( gangID, gangTable, me, perms, myMoney, mySunCoins, sunCoinsAvailable )
    local list = {}

    for key, cfg in pairs( BRICKS_SERVER.DEVCONFIG.GangShopUpgrades or {} ) do
        local level = BRICKS_SERVER.Func.GangGetShopUpgradeLevel( gangID, key, gangTable )
        local cur = BRICKS_SERVER.Func.GangGetShopUpgradeValue( gangID, key, gangTable )
        local isMax = cur >= (cfg.Max or 0)
        local nextVal = math.min( (cfg.Max or 0), cur+(cfg.Step or 0) )

        local priceMoney = (cfg.Price or {}).Money or 0
        local priceSun = (cfg.Price or {}).SunCoins or 0

        local moneyEnabled = priceMoney > 0
        local sunEnabled = priceSun > 0 and sunCoinsAvailable

        list[#list+1] = {
            key = key,
            order = cfg.Order or 99,
            name = cfg.Name or key,
            desc = cfg.Description or "",
            icon = IconURL( cfg.Icon ),
            level = level,
            curFmt = FormatUpgradeValue( cfg, cur ),
            nextFmt = FormatUpgradeValue( cfg, nextVal ),
            stepFmt = FormatUpgradeValue( cfg, cfg.Step or 0 ),
            maxFmt = FormatUpgradeValue( cfg, cfg.Max or 0 ),
            isMax = isMax,
            moneyEnabled = moneyEnabled,
            sunEnabled = sunEnabled,
            priceMoneyFmt = DarkRP.formatMoney( priceMoney ),
            priceSunFmt = string.Comma( priceSun ),
            canBuy = perms.PurchaseUpgrades and not isMax,
            canAffordMoney = (perms.PurchaseUpgrades and not isMax and moneyEnabled and myMoney >= priceMoney) and true or false,
            canAffordSun = (perms.PurchaseUpgrades and not isMax and sunEnabled and mySunCoins >= priceSun) and true or false
        }
    end

    table.sort( list, function( a, b )
        if( a.order ~= b.order ) then return a.order < b.order end
        return a.name < b.name
    end )

    return list
end

local function BuildCraftWeapons( gangID, gangTable, perms, mySunCoins, sunCoinsAvailable )
    local list = {}
    local gangMoney = gangTable.Money or 0

    for i, w in ipairs( BRICKS_SERVER.DEVCONFIG.GangCraftWeapons or {} ) do
        local price = BRICKS_SERVER.Func.GangGetCraftPrice( w )
        local unlockCost = BRICKS_SERVER.Func.GangGetCraftUnlockCost( w )
        local unlocked = BRICKS_SERVER.Func.GangHasCraftUnlock( gangID, w.Class or "", gangTable )

        list[#list+1] = {
            class = w.Class or "",
            name = w.Name or w.Class or "?",
            category = w.Category or "",
            damage = w.Damage,
            unlocked = unlocked,
            unlockCost = unlockCost,
            unlockCostFmt = string.Comma( unlockCost ),
            price = price,
            priceFmt = DarkRP.formatMoney( price ),
            -- déblocage (Suncoins) : dispo si l'addon boutique est là, arme non débloquée
            canUnlock = (perms.CraftWeapons and sunCoinsAvailable and not unlocked) and true or false,
            canAffordUnlock = (perms.CraftWeapons and sunCoinsAvailable and not unlocked and mySunCoins >= unlockCost) and true or false,
            -- fabrication (banque famille) : uniquement une fois débloquée
            canCraft = (perms.CraftWeapons and unlocked) and true or false,
            canAfford = (perms.CraftWeapons and unlocked and gangMoney >= price) and true or false
        }
    end

    return list
end

local function BuildCars( gangID, gangTable, perms, mySunCoins, sunCoinsAvailable )
    local list = {}

    for i, c in ipairs( BRICKS_SERVER.DEVCONFIG.GangCars or {} ) do
        local unlockCost = BRICKS_SERVER.Func.GangGetCarUnlockCost( c )
        local spawnPrice = BRICKS_SERVER.Func.GangGetCarSpawnPrice( c )
        local unlocked = BRICKS_SERVER.Func.GangHasCarUnlock( gangID, c.Class or "", gangTable )

        list[#list+1] = {
            class = c.Class or "",
            name = c.Name or c.Class or "?",
            category = c.Category or "",
            unlocked = unlocked,
            unlockCost = unlockCost,
            unlockCostFmt = string.Comma( unlockCost ),
            spawnPriceFmt = DarkRP.formatMoney( spawnPrice ),
            canUnlock = (perms.SpawnCars and sunCoinsAvailable and not unlocked) and true or false,
            canAffordUnlock = (perms.SpawnCars and sunCoinsAvailable and not unlocked and mySunCoins >= unlockCost) and true or false
        }
    end

    return list
end

local function BuildPermDefs()
    local defs = {}
    for key, v in pairs( BRICKS_SERVER.DEVCONFIG.GangPermissions or {} ) do
        defs[#defs+1] = { key = key, label = v[1] or key, cat = v[2] or "?" }
    end
    table.sort( defs, function( a, b )
        if( a.cat != b.cat ) then return a.cat < b.cat end
        return a.label < b.label
    end )
    return defs
end

local function BuildPayload()
    local me = LocalPlayer()
    local gangID = me:GetGangID()
    local gangTable = (BRICKS_SERVER_GANGS or {})[gangID]

    local isAdmin = BRICKS_SERVER.Func.HasAdminAccess( me )

    -- permissions du joueur local
    local perms = {}
    if( gangTable ) then
        for key, _ in pairs( BRICKS_SERVER.DEVCONFIG.GangPermissions or {} ) do
            if( me:GangHasPermission( key ) ) then perms[key] = true end
        end
    end

    -- onglets (memes conditions que l'ancien menu)
    local tabs = {}
    if( gangTable ) then
        tabs[#tabs+1] = { id = "home", name = SafeL( "gangDashboard" ) }
        tabs[#tabs+1] = { id = "members", name = SafeL( "gangMembers" ) }

        if( table.Count( BRICKS_SERVER.DEVCONFIG.GangShopUpgrades or {} ) > 0 ) then
            tabs[#tabs+1] = { id = "upgrades", name = "Améliorations" }
        end

        if( table.Count( BRICKS_SERVER.DEVCONFIG.GangCraftWeapons or {} ) > 0 ) then
            tabs[#tabs+1] = { id = "craft", name = "Craft d'armes" }
        end

        if( table.Count( BRICKS_SERVER.DEVCONFIG.GangCars or {} ) > 0 ) then
            tabs[#tabs+1] = { id = "cars", name = "Voitures" }
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then
            tabs[#tabs+1] = { id = "achievements", name = SafeL( "gangAchievements" ) }
        end
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
            tabs[#tabs+1] = { id = "associations", name = "Guerres" }
        end
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then
            tabs[#tabs+1] = { id = "leaderboards", name = SafeL( "gangLeaderboards" ) }
        end
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then
            tabs[#tabs+1] = { id = "territories", name = SafeL( "gangTerritories" ) }
        end
        if( perms.EditRoles ) then
            tabs[#tabs+1] = { id = "ranks", name = SafeL( "gangRanks" ) }
        end
    else
        tabs[#tabs+1] = { id = "create", name = SafeL( "gangCreate" ) }
    end
    if( isAdmin ) then
        tabs[#tabs+1] = { id = "admin", name = SafeL( "admin" ) }
    end

    -- joueurs invitables (en ligne, pas encore membres, pas de bots)
    local playersOnline = {}
    if( gangTable ) then
        for _, ply in ipairs( player.GetAll() ) do
            if( ply:IsBot() ) then continue end
            if( (gangTable.Members or {})[ply:SteamID()] ) then continue end

            playersOnline[#playersOnline+1] = { sid = ply:SteamID(), name = ply:Nick() }
        end
    end

    local creationFee = BRICKS_SERVER.CONFIG.GANGS["Creation Fee"] or 0
    local myMoney = me:getDarkRPVar( "money" ) or 0

    -- Suncoins (SBuy / opti_sunset_f1menu). Dispo seulement si l'addon boutique est chargé.
    local sunCoinsAvailable = isfunction( me.GetSunCoins )
    local sunCoinsCost = BRICKS_SERVER.DEVCONFIG.GangCreationSunCoins or 500
    local mySunCoins = (sunCoinsAvailable and (me:GetSunCoins() or 0)) or 0

    local payload = {
        hasGang = gangTable and true or false,
        gangId = gangID,
        menuLogo = BRICKS_SERVER.DEVCONFIG.GangMenuLogo or "",
        tabs = tabs,
        permDefs = BuildPermDefs(),
        playersOnline = playersOnline,
        me = {
            sid = me:SteamID(),
            name = me:Nick(),
            moneyFmt = DarkRP.formatMoney( myMoney ),
            isOwner = (gangTable and gangTable.Owner == me:SteamID()) and true or false,
            isAdmin = isAdmin,
            perms = perms
        },
        config = {
            nameMin = BRICKS_SERVER.DEVCONFIG.GangNameCharMin or 5,
            nameMax = BRICKS_SERVER.DEVCONFIG.GangNameCharMax or 20,
            rankLimit = BRICKS_SERVER.DEVCONFIG.GangRankLimit or 15,
            minDeposit = BRICKS_SERVER.CONFIG.GANGS["Minimum Deposit"] or 1000,
            minDepositFmt = DarkRP.formatMoney( BRICKS_SERVER.CONFIG.GANGS["Minimum Deposit"] or 1000 ),
            minWithdraw = BRICKS_SERVER.CONFIG.GANGS["Minimum Withdraw"] or 1000,
            minWithdrawFmt = DarkRP.formatMoney( BRICKS_SERVER.CONFIG.GANGS["Minimum Withdraw"] or 1000 ),
            chatDisabled = BRICKS_SERVER.CONFIG.GANGS["Disable Gang Chat"] and true or false,
            logDays = BRICKS_SERVER.DEVCONFIG.GangLogRetentionDays or 15,
            shopURL = BRICKS_SERVER.DEVCONFIG.GangShopSuncoinsURL or "",
            subs = {
                achievements = BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) and true or false,
                associations = BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) and true or false,
                leaderboards = BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) and true or false,
                territories = BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) and true or false
            }
        },
        create = {
            fee = creationFee,
            feeFmt = DarkRP.formatMoney( creationFee ),
            canAfford = myMoney >= creationFee,
            sunCoinsEnabled = sunCoinsAvailable,
            sunCoinsCost = sunCoinsCost,
            sunCoinsFmt = string.Comma( sunCoinsCost ),
            mySunCoins = mySunCoins,
            mySunCoinsFmt = string.Comma( mySunCoins ),
            canAffordSunCoins = sunCoinsAvailable and mySunCoins >= sunCoinsCost
        },
        inbox = BuildInbox(),
        assoc = {
            canRequest = (gangTable and perms.RequestAssociations) and true or false,
            canAccept = (gangTable and perms.AcceptAssociations) and true or false,
            gangs = {}
        },
        leaderboards = BuildLeaderboards(),
        territories = BuildTerritories(),
        achievements = {},
        chat = {}
    }

    if( gangTable ) then
        local currentXP = math.max( 0, (gangTable.Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, (gangTable.Level or 0) ) )
        local goalXP = math.max( 0, BRICKS_SERVER.Func.GetGangExpToLevel( (gangTable.Level or 0), (gangTable.Level or 0)+1 ) )

        local maxBalance = BRICKS_SERVER.Func.GangGetMaxBalance( gangID, gangTable )

        local maxMembers = BRICKS_SERVER.Func.GangGetMaxMembers( gangID, gangTable )
        local memberCap = BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots or 20
        local slotPrice = BRICKS_SERVER.DEVCONFIG.GangMemberSlotPrice or 250

        local maxRanks = BRICKS_SERVER.Func.GangGetMaxRanks( gangID, gangTable )
        local rankCap = BRICKS_SERVER.DEVCONFIG.GangRankLimit or 15
        local rankPrice = BRICKS_SERVER.DEVCONFIG.GangRankSlotPrice or 250

        payload.gang = {
            name = gangTable.Name or "NIL",
            icon = IconURL( gangTable.Icon ),
            level = gangTable.Level or 0,
            money = gangTable.Money or 0,
            moneyFmt = DarkRP.formatMoney( gangTable.Money or 0 ),
            maxBalance = maxBalance,
            maxBalanceFmt = DarkRP.formatMoney( maxBalance ),
            maxMembers = maxMembers,
            memberBase = BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots or 5,
            memberCap = memberCap,
            slotPrice = slotPrice,
            slotPriceFmt = string.Comma( slotPrice ),
            mySunCoins = mySunCoins,
            mySunCoinsFmt = string.Comma( mySunCoins ),
            canBuySlot = (perms.PurchaseUpgrades and sunCoinsAvailable and maxMembers < memberCap) and true or false,
            canAffordSlot = (perms.PurchaseUpgrades and sunCoinsAvailable and maxMembers < memberCap and mySunCoins >= slotPrice) and true or false,
            maxRanks = maxRanks,
            rankCap = rankCap,
            rankPrice = rankPrice,
            rankPriceFmt = string.Comma( rankPrice ),
            canBuyRank = (perms.PurchaseUpgrades and sunCoinsAvailable and maxRanks < rankCap) and true or false,
            canAffordRank = (perms.PurchaseUpgrades and sunCoinsAvailable and maxRanks < rankCap and mySunCoins >= rankPrice) and true or false,
            xp = {
                cur = math.floor( currentXP ),
                goal = math.floor( goalXP ),
                pct = math.floor( math.Clamp( 100*(currentXP/math.max( 1, goalXP )), 0, 100 ) ),
                curFmt = string.Comma( math.floor( currentXP ) ),
                goalFmt = string.Comma( math.floor( goalXP ) )
            },
            members = BuildMemberList( gangID, gangTable ),
            roles = BuildRoleList( gangTable )
        }

        payload.chat = BuildChat( gangID, gangTable )
        payload.achievements = BuildAchievements( gangID, gangTable )
        payload.upgrades = BuildShopUpgrades( gangID, gangTable, me, perms, myMoney, mySunCoins, sunCoinsAvailable )
        payload.craft = BuildCraftWeapons( gangID, gangTable, perms, mySunCoins, sunCoinsAvailable )
        payload.cars = BuildCars( gangID, gangTable, perms, mySunCoins, sunCoinsAvailable )

        local boostCfg = BRICKS_SERVER.DEVCONFIG.GangBoost or {}
        local boostRemaining = BRICKS_SERVER.Func.GangBoostRemaining( gangID, gangTable )
        local boostPrice = boostCfg.Price or 200
        payload.boost = {
            active = boostRemaining > 0,
            remaining = boostRemaining,
            price = boostPrice,
            priceFmt = string.Comma( boostPrice ),
            durationH = math.floor( (boostCfg.Duration or 86400) / 3600 ),
            xpMult = boostCfg.XPMult or 2,
            terrMult = boostCfg.TerritoryMult or 2,
            canBuy = (perms.PurchaseUpgrades and sunCoinsAvailable) and true or false,
            canAfford = (perms.PurchaseUpgrades and sunCoinsAvailable and mySunCoins >= boostPrice) and true or false,
            sunAvailable = sunCoinsAvailable
        }
    end

    return payload
end

-- Exposé au menu Lua (mêmes données que le HTML)
SG.BuildPayload = BuildPayload

function SG:PushPayload()
    Push( "SG_Update", BuildPayload() )
end

-- Regroupe les rafraichissements successifs en un seul push
function SG:QueuePush()
    if( not IsMenuOpen() ) then return end

    timer.Create( "SGANG_QueuePush", 0.1, 1, function()
        if( IsMenuOpen() ) then
            SG:PushPayload()
        end
    end )
end

--[[ ------------------------------------------------------- listes async (admin/alliances) ]]--

local function PushAssocGangs( gangTables )
    local me = LocalPlayer()
    local myGangID = me:GetGangID()

    local list = {}
    for k, v in SortedPairs( gangTables or {} ) do
        list[#list+1] = {
            id = k,
            name = v.Name or "NIL",
            icon = IconURL( v.Icon ),
            status = BRICKS_SERVER.Func.GangsGetAssociation( myGangID, k ) or false
        }
    end

    Push( "SG_AssocGangs", list )
end

local function PushAdminGangs( gangTables )
    local list = {}
    for k, v in SortedPairs( gangTables or {} ) do
        list[#list+1] = {
            id = k,
            name = v.Name or "NIL",
            icon = IconURL( v.Icon ),
            memberCount = v.MemberCount or 0,
            memberMax = v.MemberMax or 0
        }
    end

    Push( "SG_AdminGangs", list )
end

local function PushAdminGangData( gangID, gangTable )
    if( not gangTable ) then return end

    local currentXP = math.max( 0, (gangTable.Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, (gangTable.Level or 0) ) )
    local goalXP = math.max( 0, BRICKS_SERVER.Func.GetGangExpToLevel( (gangTable.Level or 0), (gangTable.Level or 0)+1 ) )

    Push( "SG_AdminGangData", {
        id = gangID,
        name = gangTable.Name or "NIL",
        icon = IconURL( gangTable.Icon ),
        memberCount = table.Count( gangTable.Members or {} ),
        memberMax = BRICKS_SERVER.Func.GangGetMaxMembers( gangID, gangTable ),
        moneyFmt = DarkRP.formatMoney( gangTable.Money or 0 ),
        level = gangTable.Level or 0,
        xpFmt = BRICKS_SERVER.Func.FormatGangEXP( gangTable.Experience or 0 ),
        xpPct = math.floor( math.Clamp( 100*(currentXP/math.max( 1, goalXP )), 0, 100 ) ),
        members = BuildMemberList( gangID, gangTable ),
        roles = BuildRoleList( gangTable )
    } )
end

--[[ ---------------------------------------------------------------- actions (pont JS + menu Lua) ]]--
-- Corps des handlers du pont JS, partagés tels quels avec le menu Lua (cl_gang_ui_menu_lua.lua) :
-- mêmes validations, mêmes net messages -> protocole strictement identique.

SG.Actions = SG.Actions or {}
local Act = SG.Actions

-- Ouvre la boutique Suncoins (URL serveur, jamais fournie par l'interface) via l'overlay Steam.
function Act.OpenSuncoinShop()
    local url = BRICKS_SERVER.DEVCONFIG.GangShopSuncoinsURL
    if( isstring( url ) and url ~= "" ) then
        gui.OpenURL( url )
    end
end

-- ------ accueil / argent ------
function Act.Deposit( nAmount )
    nAmount = math.floor( tonumber( nAmount ) or 0 )
    if( nAmount <= 0 or nAmount >= 4294967295 ) then return end
    if( not LocalPlayer():GangHasPermission( "DepositMoney" ) ) then return end

    net.Start( "BRS.Net.GangDepositMoney" )
        net.WriteUInt( nAmount, 32 )
    net.SendToServer()
end

function Act.Withdraw( nAmount )
    nAmount = math.floor( tonumber( nAmount ) or 0 )
    if( nAmount <= 0 or nAmount >= 4294967295 ) then return end
    if( not LocalPlayer():GangHasPermission( "WithdrawMoney" ) ) then return end

    net.Start( "BRS.Net.GangWithdrawMoney" )
        net.WriteUInt( nAmount, 32 )
    net.SendToServer()
end

function Act.Invite( sSteamID )
    if( not isstring( sSteamID ) or sSteamID == "" ) then return end
    if( not LocalPlayer():GangHasPermission( "InvitePlayers" ) ) then return end

    net.Start( "BRS.Net.GangInvite" )
        net.WriteString( sSteamID )
    net.SendToServer()
end

function Act.SetRank( sSteamID, nRank )
    nRank = math.floor( tonumber( nRank ) or 0 )
    if( not isstring( sSteamID ) or nRank <= 0 ) then return end

    net.Start( "BRS.Net.GangSetRank" )
        net.WriteString( sSteamID )
        net.WriteUInt( nRank, 16 )
    net.SendToServer()
end

function Act.Kick( sSteamID )
    if( not isstring( sSteamID ) or sSteamID == "" ) then return end

    net.Start( "BRS.Net.GangKick" )
        net.WriteString( sSteamID )
    net.SendToServer()
end

function Act.Transfer( sSteamID )
    if( not isstring( sSteamID ) or sSteamID == "" ) then return end

    net.Start( "BRS.Net.GangTransfer" )
        net.WriteString( sSteamID )
    net.SendToServer()
end

function Act.Disband()
    net.Start( "BRS.Net.GangDisband" )
    net.SendToServer()
end

function Act.Leave()
    net.Start( "BRS.Net.GangLeave" )
    net.SendToServer()
end

function Act.SendChat( sMsg )
    if( not isstring( sMsg ) ) then return end
    sMsg = string.Trim( sMsg )
    if( sMsg == "" or string.len( sMsg ) >= 500 ) then return end
    if( BRICKS_SERVER.CONFIG.GANGS["Disable Gang Chat"] ) then return end
    if( not LocalPlayer():GangHasPermission( "SendMessages" ) ) then return end

    net.Start( "BRS.Net.GangSendMessage" )
        net.WriteString( sMsg )
    net.SendToServer()
end

-- ------ inbox ------
function Act.InboxAccept( sReceiverKey, nKey )
    nKey = math.floor( tonumber( nKey ) or 0 )

    local receiverKey = sReceiverKey
    if( isnumber( tonumber( receiverKey ) ) ) then receiverKey = tonumber( receiverKey ) end

    local entry = ((BRS_GANG_INBOXES or {})[receiverKey] or {})[nKey]
    if( not entry ) then return end

    local devCfg = BRICKS_SERVER.DEVCONFIG.GangNotifications[entry.Type]
    if( not devCfg or not devCfg.AcceptFunc ) then return end

    devCfg.AcceptFunc( entry.ReqInfo, nKey )
end

function Act.InboxDecline( sReceiverKey, nKey )
    nKey = math.floor( tonumber( nKey ) or 0 )
    if( not isstring( sReceiverKey ) or sReceiverKey == "" ) then return end

    net.Start( "BRS.Net.DeleteGangInboxEntry" )
        net.WriteString( sReceiverKey )
        net.WriteUInt( nKey, 16 )
    net.SendToServer()
end

-- ------ rangs ------
-- newRoles : chaîne JSON (pont JS) ou table (menu Lua), même format
-- { { name = "", color = { r, g, b }, perms = { [clef] = true } }, ... }
function Act.SaveRoles( newRoles )
    if( not LocalPlayer():GangHasPermission( "EditRoles" ) ) then return end

    if( isstring( newRoles ) ) then newRoles = util.JSONToTable( newRoles ) end
    if( not istable( newRoles ) ) then return end

    -- format d'origine : { [i] = { nom, couleur, permissions } }
    local rolesTable = {}
    for k, v in ipairs( newRoles ) do
        if( not istable( v ) ) then continue end

        local name = string.sub( tostring( v.name or "?" ), 1, 30 )
        local c = istable( v.color ) and v.color or {}

        local perms = {}
        for permKey, _ in pairs( v.perms or {} ) do
            if( BRICKS_SERVER.DEVCONFIG.GangPermissions[permKey] ) then
                perms[permKey] = true
            end
        end

        rolesTable[#rolesTable+1] = {
            [1] = name,
            [2] = {
                r = math.Clamp( math.floor( tonumber( c.r ) or 189 ), 0, 255 ),
                g = math.Clamp( math.floor( tonumber( c.g ) or 195 ), 0, 255 ),
                b = math.Clamp( math.floor( tonumber( c.b ) or 199 ), 0, 255 ),
                a = 255
            },
            [3] = perms
        }
    end

    if( #rolesTable <= 0 or #rolesTable > (BRICKS_SERVER.DEVCONFIG.GangRankLimit or 15) ) then return end

    local rolesData = util.Compress( util.TableToJSON( rolesTable ) )
    net.Start( "BRS.Net.SaveGangRoles" )
        net.WriteData( rolesData, string.len( rolesData ) )
    net.SendToServer()
end

-- ------ parametres / creation ------
function Act.SaveSettings( sName )
    if( not isstring( sName ) ) then return end
    sName = string.Trim( sName )
    if( not BRICKS_SERVER.Func.CheckGangName( sName ) ) then return end

    net.Start( "BRS.Net.SaveGangSettings" )
        net.WriteString( sName )
    net.SendToServer()
end

function Act.CreateGang( sName )
    if( not isstring( sName ) ) then return end
    sName = string.Trim( sName )
    if( not BRICKS_SERVER.Func.CheckGangName( sName ) ) then return end

    net.Start( "BRS.Net.CreateGang" )
        net.WriteString( sName )
    net.SendToServer()
end

function Act.CreateGangSunCoins( sName )
    if( not isstring( sName ) ) then return end
    sName = string.Trim( sName )
    if( not BRICKS_SERVER.Func.CheckGangName( sName ) ) then return end
    if( not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.CreateGangSunCoins" )
        net.WriteString( sName )
    net.SendToServer()
end

function Act.BuyMemberSlot()
    if( not LocalPlayer():GangHasPermission( "PurchaseUpgrades" ) ) then return end
    if( not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.GangBuyMemberSlot" )
    net.SendToServer()
end

function Act.BuyBoost()
    if( not LocalPlayer():GangHasPermission( "PurchaseUpgrades" ) ) then return end
    if( not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.GangBuyBoost" )
    net.SendToServer()
end

function Act.BuyShopUpgrade( sKey, nMethod )
    if( not isstring( sKey ) ) then return end
    nMethod = math.Clamp( math.floor( tonumber( nMethod ) or 0 ), 0, 1 )
    if( not LocalPlayer():GangHasPermission( "PurchaseUpgrades" ) ) then return end
    if( nMethod == 1 and not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.GangBuyShopUpgrade" )
        net.WriteString( sKey )
        net.WriteUInt( nMethod, 2 )
    net.SendToServer()
end

function Act.CraftUnlock( sClass )
    if( not isstring( sClass ) or sClass == "" ) then return end
    if( not LocalPlayer():GangHasPermission( "CraftWeapons" ) ) then return end
    if( not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.GangCraftUnlock" )
        net.WriteString( sClass )
    net.SendToServer()
end

function Act.CraftWeapon( sClass )
    if( not isstring( sClass ) or sClass == "" ) then return end
    if( not LocalPlayer():GangHasPermission( "CraftWeapons" ) ) then return end

    net.Start( "BRS.Net.GangCraftWeapon" )
        net.WriteString( sClass )
    net.SendToServer()
end

function Act.CarUnlock( sClass )
    if( not isstring( sClass ) or sClass == "" ) then return end
    if( not LocalPlayer():GangHasPermission( "SpawnCars" ) ) then return end
    if( not isfunction( LocalPlayer().GetSunCoins ) ) then return end

    net.Start( "BRS.Net.GangCarUnlock" )
        net.WriteString( sClass )
    net.SendToServer()
end

-- ------ alliances ------
function Act.AssocSearch( sSearch )
    SG.assocSearch = isstring( sSearch ) and sSearch or ""
    BRICKS_SERVER.Func.RequestAssociationGangs( SG.assocSearch )
end

function Act.AssocRequest( sType, nGangID )
    nGangID = math.floor( tonumber( nGangID ) or 0 )
    if( not isstring( sType ) or nGangID <= 0 ) then return end
    if( not BRICKS_SERVER.DEVCONFIG.GangAssociationTypes or not BRICKS_SERVER.DEVCONFIG.GangAssociationTypes[sType] ) then return end

    net.Start( "BRS.Net.RequestGangAssociation" )
        net.WriteString( sType )
        net.WriteUInt( nGangID, 16 )
    net.SendToServer()
end

function Act.AssocDissolve( nGangID )
    nGangID = math.floor( tonumber( nGangID ) or 0 )
    if( nGangID <= 0 ) then return end

    net.Start( "BRS.Net.DissolveGangAssociation" )
        net.WriteUInt( nGangID, 16 )
    net.SendToServer()
end

-- ------ classements ------
function Act.RefreshLeaderboards()
    BRICKS_SERVER.Func.RequestGangLeaderboards()
end

-- ------ journal des actions ------
function Act.RequestGangLogs()
    if( not LocalPlayer():HasGang() ) then return end
    net.Start( "BRS.Net.RequestGangLogs" )
    net.SendToServer()
end

-- ------ annonces ------
function Act.GangAnnounce( sMsg )
    if( not isstring( sMsg ) ) then return end
    sMsg = string.Trim( sMsg )
    if( sMsg == "" ) then return end
    if( not LocalPlayer():GangHasPermission( "SendAnnouncements" ) ) then return end

    net.Start( "BRS.Net.GangAnnounce" )
        net.WriteString( sMsg )
    net.SendToServer()
end

-- ------ admin ------
function Act.AdminSearch( sSearch )
    sSearch = isstring( sSearch ) and sSearch or ""

    local canRequest, _, waitTime = BRICKS_SERVER.Func.RequestAdminGangs( sSearch )
    if( canRequest == false and waitTime ) then
        timer.Create( "SGANG_AdminSearchRetry", math.max( 0.1, waitTime ), 1, function()
            if( IsMenuOpen() ) then
                BRICKS_SERVER.Func.RequestAdminGangs( sSearch )
            end
        end )
    end
end

function Act.AdminOpenGang( nGangID )
    nGangID = math.floor( tonumber( nGangID ) or 0 )
    if( nGangID <= 0 ) then return end

    local canRequest, _, waitTime = BRICKS_SERVER.Func.RequestAdminGangData( nGangID )
    if( canRequest == false and waitTime ) then
        timer.Create( "SGANG_AdminDataRetry", math.max( 0.1, waitTime ), 1, function()
            if( IsMenuOpen() ) then
                BRICKS_SERVER.Func.RequestAdminGangData( nGangID )
            end
        end )
    end
end

-- reqInfo : chaîne JSON (pont JS) ou table (menu Lua)
function Act.AdminCmd( nCmd, nGangID, reqInfo )
    nCmd = math.floor( tonumber( nCmd ) or 0 )
    nGangID = math.floor( tonumber( nGangID ) or 0 )
    if( nCmd <= 0 or nGangID <= 0 ) then return end
    if( not BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then return end
    if( not BRICKS_SERVER.DEVCONFIG.GangAdminCmds[nCmd] ) then return end

    if( not istable( reqInfo ) ) then
        reqInfo = util.JSONToTable( isstring( reqInfo ) and reqInfo or "[]" ) or {}
    end

    net.Start( "BRS.Net.AdminGangCMD" )
        net.WriteUInt( nCmd, 8 )
        net.WriteUInt( nGangID, 16 )
        net.WriteTable( reqInfo )
    net.SendToServer()
end

--[[ ---------------------------------------------------------------- bridge JS -> Lua ]]--

-- Fonctions JS appelées avec les mêmes arguments que l'action correspondante
local tBridgeActions = {
    "OpenSuncoinShop", "Deposit", "Withdraw", "Invite", "SetRank", "Kick", "Transfer", "Disband", "Leave",
    "SendChat", "InboxAccept", "InboxDecline", "SaveSettings", "CreateGang", "CreateGangSunCoins",
    "BuyMemberSlot", "BuyBoost", "BuyShopUpgrade", "CraftUnlock", "CraftWeapon", "CarUnlock",
    "AssocSearch", "AssocRequest", "AssocDissolve", "RefreshLeaderboards", "RequestGangLogs",
    "GangAnnounce", "AdminSearch", "AdminOpenGang"
}

local function RegisterBridge( vHTML )
    vHTML:AddFunction( "gmod", "Close", function()
        SG:Close()
    end )

    vHTML:AddFunction( "gmod", "Ready", function()
        if( IsValid( vHTML ) ) then vHTML:RequestFocus() end
    end )

    vHTML:AddFunction( "gmod", "PlaySound", function( sKey )
        local sSound = tUISounds[sKey]
        if( sSound ) then surface.PlaySound( sSound ) end
    end )

    for _, sName in ipairs( tBridgeActions ) do
        vHTML:AddFunction( "gmod", sName, function( ... )
            Act[sName]( ... )
        end )
    end

    -- le JS envoie les rangs en JSON
    vHTML:AddFunction( "gmod", "SaveRoles", function( sJson )
        if( not isstring( sJson ) ) then return end
        Act.SaveRoles( sJson )
    end )

    vHTML:AddFunction( "gmod", "AdminCmd", function( nCmd, nGangID, sJsonReqInfo )
        Act.AdminCmd( nCmd, nGangID, isstring( sJsonReqInfo ) and sJsonReqInfo or nil )
    end )
end

--[[ ---------------------------------------------------------------- ouverture / fermeture ]]--

function SG:Open()
    if( IsValid( self.vFrame ) ) then
        self:Close()
        return
    end

    -- bascule HTML <-> Lua (convar sunset_ui_lua changée menu ouvert)
    if( self.IsLuaOpen and self:IsLuaOpen() ) then self:CloseLua() end

    local vFrame = vgui.Create( "DPanel" )
    vFrame:SetSize( ScrW(), ScrH() )
    vFrame:SetPos( 0, 0 )
    vFrame:MakePopup()
    function vFrame:Paint( w, h ) end

    local vHTML = vgui.Create( "DHTML", vFrame )
    vHTML:Dock( FILL )
    vHTML:SetMouseInputEnabled( true )
    vHTML:SetKeyBoardInputEnabled( true )
    vFrame.vHTML = vHTML

    RegisterBridge( vHTML )

    local sJson = util.TableToJSON( BuildPayload() ) or "{}"
    sJson = sJson:gsub( "</", "<\\/" )

    local sHtml = (BRICKS_SERVER.SGANG_HTML or ""):gsub( "__PAYLOAD__", function() return sJson end, 1 )
    vHTML:SetHTML( sHtml )
    vHTML:MakePopup()

    self.vFrame = vFrame

    surface.PlaySound( tUISounds.click )
end

function SG:Close()
    local vFrame = self.vFrame
    if( not IsValid( vFrame ) or vFrame.bClosing ) then return end

    vFrame.bClosing = true

    if( IsValid( vFrame.vHTML ) ) then
        vFrame.vHTML:QueueJavascript( "window.SG_Close && SG_Close();" )
    end

    timer.Simple( 0.25, function()
        if( IsValid( vFrame ) ) then vFrame:Remove() end
    end )
end

-- Remplace l'ouverture VGUI d'origine (ce fichier charge apres cl_gang_system.lua)
net.Receive( "BRS.Net.OpenGangMenu", function()
    -- Client 32 bits (ou convar sunset_ui_lua 1) : le DHTML plein ecran epuise la
    -- memoire du jeu -> meme menu en Lua pur (cl_gang_ui_menu_lua.lua, kit SunsetUI)
    if( SunsetUI and SunsetUI.UseLua() ) then
        if( SG.OpenLua ) then
            SG:OpenLua()
        elseif( not IsValid( BRICKS_SERVER_GANGMENU ) ) then
            -- secours si le menu Lua n'a pas chargé : menu VGUI d'origine de Bricks
            BRICKS_SERVER_GANGMENU = vgui.Create( "bricks_server_gangmenu" )
            if( SunsetUI and SunsetUI.Notice32 ) then SunsetUI.Notice32( BRICKS_SERVER_GANGMENU ) end
        elseif( not BRICKS_SERVER_GANGMENU:IsVisible() ) then
            BRICKS_SERVER_GANGMENU:SetVisible( true )
        end
        return
    end

    SG:Open()
end )

-- Journal des actions : reçoit la liste et la pousse au menu ouvert.
net.Receive( "BRS.Net.SendGangLogs", function()
    local n = net.ReadUInt( 16 )
    local logs = {}
    for i = 1, n do
        local t = net.ReadUInt( 32 )
        local name = net.ReadString()
        local msg = net.ReadString()
        logs[#logs+1] = { t = t, name = name, msg = msg }
    end

    Push( "SG_Logs", logs )
end )

--[[ ---------------------------------------------------------------- refresh temps reel ]]--

hook.Add( "BRS.Hooks.RefreshGang", "SGANG_RefreshGang", function()
    SG:QueuePush()
end )

hook.Add( "BRS.Hooks.ConfigReceived", "SGANG_ConfigReceived", function()
    SG:QueuePush()
end )

hook.Add( "BRS.Hooks.RefreshGangInbox", "SGANG_RefreshInbox", function()
    SG:QueuePush()
end )

hook.Add( "BRS.Hooks.RefreshGangLeaderboards", "SGANG_RefreshLeaderboards", function()
    SG:QueuePush()
end )

hook.Add( "BRS.Hooks.RefreshGangTerritories", "SGANG_RefreshTerritories", function()
    SG:QueuePush()
end )

hook.Add( "BRS.Hooks.InsertGangChat", "SGANG_InsertChat", function( messageKey )
    if( not IsMenuOpen() ) then return end

    local gangID = LocalPlayer():GetGangID()
    local gangTable = (BRICKS_SERVER_GANGS or {})[gangID]
    if( not gangTable ) then return end

    local messageTable = ((BRS_GANG_CHATS or {})[gangID] or {})[messageKey]
    if( not messageTable ) then return end

    local memberTable = (gangTable.Members or {})[messageTable[3]] or {}
    local groupData = (gangTable.Roles or {})[memberTable[2] or 0] or {}

    Push( "SG_ChatMsg", {
        name = memberTable[1] or "NIL",
        color = ColorCSS( groupData[2] ),
        msg = messageTable[2] or "",
        timeAgo = TimeInPlace( messageTable[1] )
    } )

    surface.PlaySound( "UI/buttonclick.wav" )
end )

hook.Add( "BRS.Hooks.RefreshGangAssociations", "SGANG_RefreshAssociations", function( gangTables )
    if( not IsMenuOpen() ) then return end

    if( gangTables ) then
        PushAssocGangs( gangTables )
    else
        -- une alliance a change : on repousse le payload et on redemande la liste
        SG:QueuePush()
        BRICKS_SERVER.Func.RequestAssociationGangs( SG.assocSearch or "" )
    end
end )

hook.Add( "BRS.Hooks.RefreshGangAdmin", "SGANG_RefreshAdmin", function( gangTables )
    if( not IsMenuOpen() ) then return end

    PushAdminGangs( gangTables )
end )

hook.Add( "BRS.Hooks.RefreshGangAdminData", "SGANG_RefreshAdminData", function( gangID, gangTable )
    if( not IsMenuOpen() ) then return end

    PushAdminGangData( gangID, gangTable )
end )

hook.Add( "DarkRPVarChanged", "SGANG_MoneyChanged", function( ply, var )
    if( ply != LocalPlayer() or var != "money" ) then return end

    SG:QueuePush()
end )

