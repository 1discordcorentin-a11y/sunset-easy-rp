-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/shared/sh_meta.lua
local PLAYER = FindMetaTable("Player")

-- Get the statut of the adminmod of a player
function PLAYER:IsInAdminMod()
    return self:GetNWBool("SAdmin:AdminMod", false)
end

-- Menu F7 complet même HORS staffmod (14/12/2026) : les superadmins (héritage
-- des rangs SAM compris) et les rangs de SAdmin.Config.AdminModExemptRanks,
-- les mêmes qui gardent leurs pouvoirs hors staffmod (server/sv_restrictions.lua).
function PLAYER:IsAdminMenuFree()
    local tExempt = SAdmin and SAdmin.Config and SAdmin.Config.AdminModExemptRanks
    if tExempt and tExempt[self:GetUserGroup()] then return true end
    return self:IsSuperAdmin() and true or false
end

-- Peut utiliser les actions du menu F7 : en staffmod, ou dispensé
function PLAYER:CanUseAdminMenu()
    return self:IsInAdminMod() or self:IsAdminMenuFree()
end

-- Get the statut if the player is in the admin zone
function PLAYER:IsInAdminZone()
    return self:GetNWBool("SAdmin:AdminZone", false)
end

-- AFK en staffmod (détecté par server/sv_afk.lua)
function PLAYER:IsAdminModAFK()
    return self:GetNWBool("SAdmin:AdminModAFK", false)
end

-- CurTime() du passage en AFK (CurTime est synchronisé client/serveur)
function PLAYER:GetAdminModAFKSince()
    return self:GetNWFloat("SAdmin:AdminModAFKSince", 0)
end
