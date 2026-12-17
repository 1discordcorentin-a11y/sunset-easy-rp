-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/sh_config.lua
-- Admin ranks who can configurate the zones
MKFishs.Config.AdminRanks = {

    ["superadmin"] = true,
    ["supersuperadmin"] = true

}

-- VIPs ranks who can autofishing
MKFishs.Config.VIPRanks = {

    ["superadmin"] = true,
    ["viplegendary"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true

}

-- Limit of the inventory
MKFishs.Config.InventoryLimit = 100

-- Jobs who can fishing
MKFishs.Config.FishingJobs = {
    ["Pecheur"] = true
}

-- Time to fishing a fish in the water
MKFishs.Config.FishingTime = 5

-- Types of fishs that can be fished
MKFishs.Config.FishsTypes = {

    {
        sFishName = "Sardine",
        iFishPrice = 50,
        iFishChance = 0.60,
        iFishRarety = 1 -- 60% chance de pêcher ce poisson
    },
    {
        sFishName = "Merlan",
        iFishPrice = 75,
        iFishChance = 0.25,
        iFishRarety = 1 -- 25% chance de pêcher ce poisson
    },
    {
        sFishName = "Dorade",
        iFishPrice = 100,
        iFishChance = 0.10,
        iFishRarety = 2 -- 10% chance de pêcher ce poisson
    },
    {
        sFishName = "Thon",
        iFishPrice = 200,
        iFishChance = 0.04,
        iFishRarety = 3 -- 4% chance de pêcher ce poisson
    },
    {
        sFishName = "Espadon",
        iFishPrice = 300,
        iFishChance = 0.01,
        iFishRarety = 4 -- 1% chance de pêcher ce poisson
    },
    {
        sFishName = "Requin",
        iFishPrice = 10000,
        iFishChance = 0.01,
        iFishRarety = 5 -- 1% chance de pêcher ce poisson
    }
    

}
