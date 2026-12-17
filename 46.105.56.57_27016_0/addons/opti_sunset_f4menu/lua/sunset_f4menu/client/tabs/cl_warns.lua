-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_warns.lua
local TAB = {}

-- Onglet "Casier admin" du F4 : le casier perso du joueur (jails + bans),
-- alimenté par sunseteasy_log (SunsetLog.PlayerCasier, déjà formaté côté
-- serveur depuis MySQL casier_jails / casier_bans). Rendu JS : rWarns() dans
-- cl_interfaces.lua. (L'ancien système de warns MKWarns a été retiré.)
function TAB:BuildData()

    local tCasier = (SunsetLog and SunsetLog.PlayerCasier) or {}

    return {
        jails = tCasier.jails or {},
        bans  = tCasier.bans  or {},
    }

end

SF4Tabs(6, "warns", "Casier admin", "https://i.imgur.com/amk3tkj.png", "https://i.imgur.com/MAVF55c.png", function() return TAB:BuildData() end)

