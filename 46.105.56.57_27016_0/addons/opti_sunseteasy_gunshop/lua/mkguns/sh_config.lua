-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/sh_config.lua
-- Distance to see the 3D2D on the entities
MKGunS.Config.Distance3D2D = 300 ^ 2

-- Distance to be able to spawn a new entity
MKGunS.Config.DistanceSpawn = 1000 ^ 2

-- Ranks who can have a discount on all of the price
MKGunS.Config.RanksDiscount = {
    ["superadmin"] = 1, -- 80% of the price to pay
    ["viplegendary"] = 0.50,
    ["vipdiamond"] = 0.75,
    ["vipor"] = 0.90, 
}

-- VendingMachine config 
MKGunS.Config.VendingMachineConfig = {

    sModel = "models/props_interiors/vendingmachinesoda01a.mdl",
    iMaxEntities = 5,
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },
    tPosButtons = {
        iUp = 23,
        iForward = -20,
        iRight = -21
    },
    tAngButtons = {
        iUp = 0,
        iForward = 90,
        iRight = -90
    },
    tButtons = {

        -- Le distributeur 3D2D n'existe plus : ces boutons ne servent qu'au
        -- catalogue de la caisse enregistreuse (en-tête bNoButton = catégorie),
        -- les positions / tailles ne sont donc pas renseignées ici.
        { bNoButton = true, sText = "-------  Nouvelles armes  -------" },
        { sText = "M29 Satan",           sClassWeapon = "tfa_m29satan",               bIsArmor = false, iPrice = 50000 },
        { sText = "Desert Eagle",        sClassWeapon = "tfa_ins2_deagle",            bIsArmor = false, iPrice = 75000 },
        { sText = "KRISS Vector",        sClassWeapon = "tfa_vector",                 bIsArmor = false, iPrice = 150000 },
        { sText = "MP40",                sClassWeapon = "tfa_ins2_wpn_steyrmp40",     bIsArmor = false, iPrice = 150000 },
        { sText = "MP5K",                sClassWeapon = "tfa_ins2_wpn_hkmp5kpdw",     bIsArmor = false, iPrice = 150000 },
        { sText = "SCAR-H SSR",          sClassWeapon = "tfa_ins2_scar_h_ssr",        bIsArmor = false, iPrice = 200000 },
        { sText = "FAMAS F1",            sClassWeapon = "tfa_ins2_famas",             bIsArmor = false, iPrice = 200000 },
        { sText = "M4A1",                sClassWeapon = "tfa_ins2_eftm4a1",           bIsArmor = false, iPrice = 200000 },
        { sText = "AK-74",               sClassWeapon = "tfa_ins2_wpn_ak74izh",       bIsArmor = false, iPrice = 250000 },
        { sText = "SA80 (L85A2)",        sClassWeapon = "tfa_ins2_l85a2",             bIsArmor = false, iPrice = 250000 },
        { sText = "MK18",                sClassWeapon = "tfa_ins2_mk18",              bIsArmor = false, iPrice = 250000 },
        { sText = "Remington M24 SWS",   sClassWeapon = "tfa_ins2_remington_m24_sws", bIsArmor = false, iPrice = 400000 },
        { sText = "M249 LMG",            sClassWeapon = "tfa_m249lmg",                bIsArmor = false, iPrice = 500000 },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = -250,

            iButtonSizeX = 405,
            iButtonSizeY = 50,

            sText = "-------  Fusil d'assault  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = -185,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "TAR21",
            sClassWeapon = "tfa_tar21",
            bIsArmor = false,
            iPrice = 20000,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = -185,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "G36",
            sClassWeapon = "tfa_g36",
            bIsArmor = false,
            iPrice = 25000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = -120,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "G3A3",
            sClassWeapon = "tfa_g3a3",
            bIsArmor = false,
            iPrice = 22500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = -120,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "AK 47",
            sClassWeapon = "tfa_ak47",
            bIsArmor = false,
            iPrice = 75000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = -50,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  SMG  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 5,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "P90",
            sClassWeapon = "tfa_smgp90",
            bIsArmor = false,
            iPrice = 12500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = 5,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "UMP45",
            sClassWeapon = "tfa_ump45",
            bIsArmor = false,
            iPrice = 15000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 70,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "UZI",
            sClassWeapon = "tfa_uzi",
            bIsArmor = false,
            iPrice = 10000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 140,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Pistolet  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 200,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "Colt 1911",
            sClassWeapon = "tfa_colt1911",
            bIsArmor = false,
            iPrice = 7500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = 200,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "Beretta",
            sClassWeapon = "tfa_m92beretta",
            bIsArmor = false,
            iPrice = 5000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 265,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "USP",
            sClassWeapon = "tfa_usp",
            bIsArmor = false,
            iPrice = 7500,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 335,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Pompes  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 390,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "Mossberg 590",
            sClassWeapon = "tfa_mossberg590",
            bIsArmor = false,
            iPrice = 40000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 460,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Kevlar  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 515,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "Kevlar 100%",
            sClassWeapon = "light kevlar armor",
            bIsArmor = true,
            iArmor = 100, -- armure donnée directement par la caisse de livraison
            iPrice = 10000,

        },

    }

} 

-- CashRegister config (caisse enregistreuse de commande, réservée au vendeur d'armes)
MKGunS.Config.CashRegisterConfig = {

    sModel = "models/sickness/cashregister_pos.mdl",
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },

    -- Limites d'une commande
    iMaxPerItem = 9,    -- quantité maximum par article (valeur par défaut)
    iMaxTotalUnits = 9, -- quantité maximum d'articles comptés dans une commande

    -- Limites par type d'article ("weapon", "armor", "ammo") :
    --   iMax         = quantité maximum pour un article de ce type
    --   bIgnoreTotal = true -> l'article n'entre pas dans le quota des 9
    tTypeLimits = {
        ["weapon"] = { iMax = 1 },
        ["armor"] = { iMax = 1 },
        ["ammo"] = { iMax = 10, bIgnoreTotal = true },
    },

    -- Habillage du faux site web
    sSiteName = "ARMURERIE-EASYRP",
    sSiteSlogan = "Votre grossiste en armement depuis 1997",
    sSiteURL = "http://www.armurerie-easyrp.fr/commande.php",

    -- Articles vendus uniquement via la caisse enregistreuse (pas de bouton
    -- sur le distributeur 3D2D). sType "armor" + iArmor = kevlar donné
    -- directement sur le joueur à l'ouverture de la caisse de livraison.
    tExtraItems = {
        {
            sName = "Kevlar 50%",
            sCategory = "Kevlar",
            iPrice = 5000,
            sType = "armor",
            iArmor = 50,
        },
        {
            sName = "Kevlar 150%",
            sCategory = "Kevlar",
            iPrice = 30000,
            sType = "armor",
            iArmor = 150,
        },
    },

}

-- Delivery config (caisse de livraison spawnée près de la caisse enregistreuse)
MKGunS.Config.DeliveryConfig = {

    sModel = "models/items/item_item_crate.mdl",

    iMaxCrates = 4,      -- caisses en attente maximum par caisse enregistreuse
    iLifeTime = 0,       -- secondes avant disparition d'une caisse non récupérée
                         -- (0 = jamais ; la caisse disparaît quand le vendeur
                         --  qui a commandé déconnecte ou change de métier)

    -- ============================================================
    -- RÉGLAGE DU PAPIER (liste du contenu affichée sur la boîte)
    -- Position en unités monde par rapport au centre de la boîte :
    --   iUp      = hauteur, iForward = avant/arrière, iRight = gauche/droite
    -- Angles (mêmes conventions que tAngButtons du distributeur) :
    --   iForward / iRight / iUp = rotations successives du plan 3D2D
    -- fScale = taille globale du papier
    -- ============================================================
    tPosPaper = {
        iUp = 13,
        iForward = 17.5,
        iRight = 0
    },
    tAngPaper = {
        iForward = 90,
        iRight = -90,
        iUp = 0
    },
    fScale = 0.055,

}

-- Ammobox config
MKGunS.Config.AmmoboxConfig = {

    sModel = "models/Items/ammocrate_ar2.mdl",
    iMaxEntities = 5,
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },
    tPosButtons = {
        iUp = 17.2,
        iForward = -18.3,
        iRight = -18
    },
    tAngButtons = {
        iUp = 0,
        iForward = 90,
        iRight = -90
    },
    tButtons = {

        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 50,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Pistolet",
            sAmmoClass = "tfa_ammo_pistol",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 115,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "SMG",
            sAmmoClass = "tfa_ammo_smg",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 180,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Assault",
            sAmmoClass = "tfa_ammo_ar2",
            iPrice = 50,

        },

        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 50,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Pompes",
            sAmmoClass = "tfa_ammo_buckshot",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 115,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "357",
            sAmmoClass = "tfa_ammo_357",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 180,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = ".308",
            sAmmoClass = "tfa_ammo_winchester",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 245,

            iButtonSizeX = 365,
            iButtonSizeY = 60,

            sText = "Sniper",
            sAmmoClass = "tfa_ammo_sniper_rounds",
            iPrice = 50,

        },

    }

} 
