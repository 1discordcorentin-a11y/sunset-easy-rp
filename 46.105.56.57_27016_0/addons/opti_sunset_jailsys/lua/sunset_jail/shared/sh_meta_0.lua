-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/sunset_jail/shared/sh_meta.lua
--[[
    SunsetEasyRP - Jail System V2
    Shared Meta Functions
]]--

local PLAYER = FindMetaTable("Player")

function PLAYER:GetJailTime()
    return self:GetNWInt("SJail:TimeJail", 0)
end

function PLAYER:IsJailed()
    return self:GetNWBool("SJail:InJail", false)
end

function PLAYER:GetJailReason()
    return self:GetNWString("SJail:ReasonJail", "Aucune raison")
end

function PLAYER:GetJailStaff()
    return self:GetNWString("SJail:StaffName", "Inconnu")
end

function PLAYER:GetJailMoney()
    return self:GetNWInt("SJail:MoneyEarned", 0)
end

