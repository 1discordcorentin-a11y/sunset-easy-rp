-- oink.industries
-- lua source: addons/sunseteasy_ban/lua/sunset_ban/shared/sh_functions.lua
--[[
    SunsetEasyRP - Ban System
    Fonctions partagees
]]--

-- Print conditionnel : n'affiche que si le mode debug est actif.
function SBan:DebugPrint(...)
    if SBan.Config and SBan.Config.Debug then
        print(...)
    end
end

-- Formate une duree en secondes -> "2j 03h 12m 05s" (les bans peuvent etre longs)
function SBan:FormatTime(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))

    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    if days > 0 then
        return string.format("%dj %02dh %02dm %02ds", days, hours, mins, secs)
    elseif hours > 0 then
        return string.format("%dh %02dm %02ds", hours, mins, secs)
    elseif mins > 0 then
        return string.format("%dm %02ds", mins, secs)
    else
        return string.format("%ds", secs)
    end
end

