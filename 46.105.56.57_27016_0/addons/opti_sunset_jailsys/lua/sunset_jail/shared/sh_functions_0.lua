-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/sunset_jail/shared/sh_functions.lua
--[[
    SunsetEasyRP - Jail System V2
    Shared Functions
]]--

-- Print conditionnel : n'affiche que si le mode debug est actif.
-- Evite le flood console / I/O sur un serveur charge (100 joueurs).
function SJail:DebugPrint(...)
    if SJail.Config and SJail.Config.Debug then
        print(...)
    end
end

function SJail:CheckPlayerBySteamID(steamid)
    if not isstring(steamid) then return nil end
    
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID() == steamid then
            return ply
        end
    end
    
    return nil
end

function SJail:CheckPlayerByName(sName)
    if not isstring(sName) then return nil end

    sName = sName:Trim():lower()
    
    if sName:find('"') then
        sName = sName:gsub('"', '')
    elseif sName:find('_') then
        sName = sName:gsub("_", " ")
    end

    for _, p in ipairs(player.GetAll()) do
        if p:Nick():lower():find(sName) or p:SteamID():lower():find(sName) then
            return p
        end
    end
    
    return nil
end

-- Normalise un SteamID en SteamID64.
-- Accepte le format STEAM_X:Y:Z (ID32) ou un SteamID64 (17 chiffres).
-- Retourne nil si l'entree n'est pas un SteamID valide.
function SJail:NormalizeToSteamID64(input)
    if not isstring(input) then return nil end

    input = string.Trim(input)
    if input == "" then return nil end

    -- SteamID64 : suite de 17 chiffres (ex: 76561198XXXXXXXXX)
    if string.match(input, "^%d+$") then
        if #input == 17 then
            return input
        end
        return nil
    end

    -- SteamID classique STEAM_X:Y:Z -> conversion en SteamID64
    if string.match(input, "^STEAM_%d+:[01]:%d+$") then
        local sid64 = util.SteamIDTo64(input)
        if sid64 and sid64 ~= "0" and #tostring(sid64) == 17 then
            return tostring(sid64)
        end
    end

    return nil
end

function SJail:FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60
    
    if hours > 0 then
        return string.format("%dh %02dm %02ds", hours, mins, secs)
    elseif mins > 0 then
        return string.format("%dm %02ds", mins, secs)
    else
        return string.format("%ds", secs)
    end
end

