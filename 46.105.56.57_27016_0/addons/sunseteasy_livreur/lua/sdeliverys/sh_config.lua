-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/sh_config.lua
-- Admin Ranks who can configurate the deliverys points
SDeliverys.Config.AdminRanks = {

    ["superadmin"] = true,
    ["owner"] = true

}

-- Winning per mission
SDeliverys.Config.MissionWinning = 8000

-- Max missions a player can do
SDeliverys.Config.MaxMissions = 5

-- Distance MINIMALE (en unités source) entre le point courant et le prochain
-- point de livraison. Évite que le prochain point soit collé à l'ancien (le
-- joueur enchaînait deux livraisons à quelques mètres = trop rapide / abus).
-- Le prochain point est tiré en priorité parmi les points "assez loin" ET pas
-- encore faits ; si aucun point n'est assez loin (carte avec peu de points ou
-- tous proches), on retombe sur le comportement normal pour ne jamais bloquer.
-- ~1 unité = ~1,9 cm. À ajuster selon la taille de ta map (0 = désactivé).
SDeliverys.Config.MinNextPointDistance = 3000

-- Objects who can be delivered
SDeliverys.Config.DeliveryObjects = {
    "PS5",
    "Ordinateur",
    "Macbook",
    "iPad",
    "Téléphone",
    "Matelas",
    "Smartwatch",
    "Drone",
    "Écouteurs Bluetooth",
    "Tablette Graphique",
    "Caméra 4K",
    "Enceinte Connectée",
    "Télévision 4K",
    "PC Gaming",
    "Casque VR",
    "Console Xbox",
    "Clavier Mécanique",
    "Souris Gamer",
    "Router WiFi",
    "Moniteur Gaming",
    "Imprimante 3D",
    "Projecteur Vidéo",
    "Barre de Son",
    "Lecteur Blu-Ray",
    "Home Cinéma",
    "Appareil Photo Numérique",
    "Powerbank",
    "Chargeur Rapide",
    "Lampes LED Connectées",
    "Thermostat Intelligent",
    "Balance Connectée",
    "Aspirateur Robot",
    "Montre Luxe",
    "Coffret Cadeau",
    "Paire de Lunettes de Soleil",
    "Sac à Dos",
    "Chaussures de Sport",
    "Livre Collector",
    "Vinyle",
    "Clé USB",
    "Disque Dur Externe",
    "Carte Graphique",
    "Processeur",
    "Ram DDR5",
    "Casque Audio Hi-Fi",
    "Microphone Studio",
    "Mixeur Électrique",
    "Réfrigérateur Intelligent",
    "Machine à Café",
    "Cuisinière à Induction"
}


-- Jobs who can delivering
SDeliverys.Config.DeliveryJobs = {
    ["Livreur"] = true
}

-- Tablet Shop configuration
SDeliverys.Config.ShopConfig = {
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Meilleur rentabilité",
        sDesc = "Augmente votre prime de livraison après chaque livraison effectuée. Plus vous livrez, plus vous gagnez !",
        iCoinsPrice = 500,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },

}
