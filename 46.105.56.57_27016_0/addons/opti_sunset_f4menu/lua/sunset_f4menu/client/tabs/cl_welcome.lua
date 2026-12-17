-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_welcome.lua
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
function TAB:BuildData()

    local pLocal = LocalPlayer()

    -- Staff connecté
    local tStaff = {}
    for _, p in ipairs(player.GetAll()) do

        if IsValid(p) and SF4.Config.StaffRanksConnected[p:GetUserGroup()] then
            tStaff[#tStaff + 1] = {
                name = p:Nick(),
                id64 = p:SteamID64(),
                rank = p:GetUserGroup(),
                admin = (isfunction(p.IsInAdminMod) and p:IsInAdminMod()) and true or false
            }
        end

    end

    -- Les plus riches (top 10)
    local tPlayers = table.Copy(player.GetAll())
    table.sort(tPlayers, function(a, b) return (IsValid(a) and (isfunction(a.getDarkRPVar) and a:getDarkRPVar("money", 0)) or 0) > (IsValid(b) and (isfunction(b.getDarkRPVar) and b:getDarkRPVar("money", 0)) or 0) end)

    local tRich = {}
    for i = 1, math.min(10, #tPlayers) do

        local p = tPlayers[i]
        if IsValid(p) then
            tRich[#tRich + 1] = {
                name = p:Nick(),
                id64 = p:SteamID64(),
                money = Sunset:FormatMoney(p:getDarkRPVar("money") or 0)
            }
        end

    end

    -- Les plus actifs du mois (top 3, envoyé par le serveur dans tSQLInfos)
    local tActive = {}
    local tLeaderSQL = pLocal.tSQLInfos or {}
    for i = 1, 3 do

        if istable(tLeaderSQL[i]) then
            tActive[#tActive + 1] = {
                name = tLeaderSQL[i].name or "Inconnu",
                -- Joueur possiblement hors-ligne: on n'a l'avatar que si le SQL renvoie un SteamID64
                id64 = tLeaderSQL[i].id64 or tLeaderSQL[i].steamid64 or tLeaderSQL[i].steamid,
                time = Sunset:SecondsToTime(tLeaderSQL[i].time or 0)
            }
        end

    end

    return {
        player = {
            money = Sunset:FormatMoney(pLocal:getDarkRPVar("money") or 0),
            job = pLocal:getDarkRPVar("job") or "",
            suncoins = Sunset:FormatCoins(tonumber(isfunction(pLocal.GetSunCoins) and pLocal:GetSunCoins() or 0)),
            afkcoins = Sunset:FormatCoins(tonumber(pLocal.GetAFKCoins and pLocal:GetAFKCoins() or 0))
        },
        staff = tStaff,
        rich = tRich,
        active = tActive
    }

end

SF4Tabs(1, "welcome", SF4.Config.TabsConfig[1].sName, SF4.Config.TabsConfig[1].sImgurOff, SF4.Config.TabsConfig[1].sImgurOn, function() return TAB:BuildData() end)

