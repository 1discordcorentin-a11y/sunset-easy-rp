-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/mkcocaine/sh_config.lua
-- Distance to see the cocaine tablet
MKCocaine.Config.DistanceCocaineTablet = 500 ^ 2

-- Distance to take action on the tablet
MKCocaine.Config.DistanceActionTablet = 150 ^ 2

-- Logo of the cocaine system
MKCocaine.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Default sound level
MKCocaine.Config.DefaultSoundLevel = 100

-- Jobs who can use the tablet and sell
MKCocaine.Config.JobsTablet = {
    ["Cocaine"] = true,
}

-- Icon of basket
MKCocaine.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of cocaine
MKCocaine.Config.PriceCocaine = 17000

-- Time to produce a cocaine
MKCocaine.Config.TimeToProduce = 60

-- Percent of produce per level
MKCocaine.Config.PercentProducePerLevel = 0.02

-- Default amount of cocaine produced
MKCocaine.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKCocaine.Config.DefaultMaxStock = 5

-- Price of a stock
MKCocaine.Config.StockPrice = 10

-- Max level on a tablet
MKCocaine.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKCocaine.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKCocaine.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale de Cocaine, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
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
