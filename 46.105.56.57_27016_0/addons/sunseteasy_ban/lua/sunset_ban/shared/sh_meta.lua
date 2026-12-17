-- oink.industries
-- lua source: addons/sunseteasy_ban/lua/sunset_ban/shared/sh_meta.lua
--[[
    SunsetEasyRP - Ban System
    Meta functions partagees (lecture des NWVars)
]]--

local PLAYER = FindMetaTable("Player")

function PLAYER:SBan_IsBanned()
    return self:GetNWBool("SBan:Banned", false)
end

function PLAYER:SBan_IsPerma()
    return self:GetNWBool("SBan:Perma", false)
end

-- Temps restant en secondes (0 si perma)
function PLAYER:SBan_TimeLeft()
    return self:GetNWInt("SBan:TimeLeft", 0)
end

function PLAYER:SBan_Reason()
    return self:GetNWString("SBan:Reason", "Aucune raison")
end

function PLAYER:SBan_Staff()
    return self:GetNWString("SBan:Staff", "Console")
end

function PLAYER:SBan_Money()
    return self:GetNWInt("SBan:Money", 0)
end

