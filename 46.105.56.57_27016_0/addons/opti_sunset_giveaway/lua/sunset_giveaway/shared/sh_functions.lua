-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/shared/sh_functions.lua
-- Check if the player is already in the table
function SGW:CheckPlayerInTable(tTable, pPlayer)

    if not istable(tTable) then return end
    if not IsValid(pPlayer) then return end

    for i, p in ipairs(tTable) do
        
        if not IsValid(p) then
            return table.remove(tTable, i)
        end

        if p == pPlayer then
            return true
        end

    end

    return false

end

local PLAYER = FindMetaTable("Player")

function PLAYER:GetGiveStatus()
    return self:GetLocalNWVar("SGW:StatusGiveaway", false)
end
