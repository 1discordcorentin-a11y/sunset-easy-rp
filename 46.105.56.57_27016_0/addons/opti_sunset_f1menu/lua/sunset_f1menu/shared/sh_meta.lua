-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/shared/sh_meta.lua
local PLAYER = FindMetaTable("Player")

-- Get the suncoins amount
function PLAYER:GetSunCoins()
    return self:GetLocalNWVar("SBuy:SunsetCoins", 0)
end
