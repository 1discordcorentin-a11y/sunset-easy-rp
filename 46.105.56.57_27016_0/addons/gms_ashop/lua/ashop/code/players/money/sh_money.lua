-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/players/money/sh_money.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:ashopMoneyGet(premium)
    assert(self.ashop_data, "Can't get player money, there is no data")

    if premium then
        return self:GetSunCoins()
    end

    return self.ashop_data["money_normal"]

end

function PLAYER:ashopMoneyAfford(price, premium)
    return self:ashopMoneyGet(premium) >= price
end
