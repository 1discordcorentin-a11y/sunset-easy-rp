-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/mkfood/sh_config.lua
-- Distance to see the 3D2D on the entities
MKFood.Config.Distance3D2D = 200 ^ 2

-- Distance to be able to spawn a new entity
MKFood.Config.DistanceSpawn = 1000 ^ 2

-- Ranks who can have a discount on all of the price
MKFood.Config.RanksDiscount = {
    ["superadmin"] = 0.80, -- 80% of the price to pay
    ["viplegendary"] = 0.50,
    ["vipdiamond"] = 0.75,
    ["vipor"] = 0.90, -- 80% of the price to pay
}

