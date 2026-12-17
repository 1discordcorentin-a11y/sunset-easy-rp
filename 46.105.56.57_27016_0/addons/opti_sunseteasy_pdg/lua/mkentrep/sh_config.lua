-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/sh_config.lua
-- Distance to see the cocaine tablet
MKEntreP.Config.DistanceCocaineTablet = 500 ^ 2

-- Distance to take action on the tablet
MKEntreP.Config.DistanceActionTablet = 150 ^ 2

-- Logo of the cocaine system
MKEntreP.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Default sound level
MKEntreP.Config.DefaultSoundLevel = 100

-- Multiplication for the illegal system
MKEntreP.Config.MultiplicationIllegal = 1.50

-- Jobs who can use the tablet and sell
MKEntreP.Config.JobsTablet = {
    ["PDG d'entreprise"] = true,
}

-- Elements of production per stage
MKEntreP.Config.ElementsProduction = {

    [1] = { -- Légal

        [1] = "Papier",
        [2] = "Stylo",
        [3] = "Dossier",
        [4] = "Client"

    },
    [2] = { -- Illégal

        [1] = "Bitcoin",
        [2] = "Virus",
        [3] = "Serveur",
        [4] = "Botnet"

    }
    
}

-- Name of the NPC (random)
MKEntreP.Config.NPCName = {
    "Pierre",
    "Jean",
    "Paul",
    "Jacques",
    "Marie",
    "Sophie",
    "Lucie",
    "Julie",
    "Thomas",
    "Nicolas",
    "Alexandre",
    "Antoine",
    "Maxime",
    "Romain",
    "Baptiste",
    "Laurent",
    "François",
    "Sylvain",
    "Sébastien",
    "Guillaume",
    "Mathilde",
    "Connor",
    "Marley",
    "Maya",
    "Winter",
}

-- Icon of basket
MKEntreP.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of cocaine
MKEntreP.Config.PriceCocaine = 2875

-- Time to produce a cocaine
MKEntreP.Config.TimeToProduce = 60

-- Percent of produce per level
MKEntreP.Config.PercentProducePerLevel = 0.02

-- Default amount of cocaine produced
MKEntreP.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKEntreP.Config.DefaultMaxStock = 5

-- Price of a stock
MKEntreP.Config.StockPrice = 10

-- Max level on a tablet
MKEntreP.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKEntreP.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKEntreP.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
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
        sDesc = "Accélère le processus, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre machine, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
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
