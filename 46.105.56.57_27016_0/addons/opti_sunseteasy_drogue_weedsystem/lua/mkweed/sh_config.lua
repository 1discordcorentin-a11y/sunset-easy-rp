-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/mkweed/sh_config.lua
-- Distance to see the weed tablet
MKWeed.Config.DistanceWeedTablet = 500 ^ 2

-- Distance to take action on the tablet
MKWeed.Config.DistanceActionTablet = 150 ^ 2

-- Jobs who can use the tablet and sell
MKWeed.Config.JobsTablet = {
    ["Cannabis EasyRP"] = true,
}

-- Logo of the weed system
MKWeed.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Icon of basket
MKWeed.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of weed
MKWeed.Config.PriceWeed = 17000

-- Time to produce a weed
MKWeed.Config.TimeToProduce = 60

-- Percent of produce per level
MKWeed.Config.PercentProducePerLevel = 0.02

-- Default amount of weed produced
MKWeed.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKWeed.Config.DefaultMaxStock = 5

-- Price of a stock
MKWeed.Config.StockPrice = 10

-- Max level on a tablet
MKWeed.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKWeed.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKWeed.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale de cannabis, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Boost de revente",
        sDesc = "Augmente le prix de revente de votre production. Obtenez des marges plus élevées et maximisez vos revenus à chaque transaction.",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_speed"] = {
        bIsBoost = true,
        sName = "Boost de vitesse",
        sDesc = "Accélère le processus de croissance de vos plants, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre production, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },
    
    ["produc_auto"] = {
        bIsBoost = false,
        sName = "Production automatique",
        sDesc = "Automatise la récolte de votre production. Détendez-vous pendant que vos machines travaillent pour vous !",
        iCoinsPrice = 500,
        iMaxLevel = 1,
        iBoostPerLevel = 3600
    },
    
    ["boost_stock"] = {
        bIsBoost = true,
        sName = "Stockage amélioré",
        sDesc = "Augmente la capacité de stockage de vos ingrédients essentiels à la production. Ne laissez plus une pénurie freiner vos activités lucratives !",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 1
    },

}
