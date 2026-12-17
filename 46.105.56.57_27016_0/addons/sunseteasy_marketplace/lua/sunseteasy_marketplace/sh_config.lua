-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/sunseteasy_marketplace/sh_config.lua
--[[
    SunsetEasyRP - Marketplace
    Configuration partagee (client + serveur)

    Boutique cible = SBuy / opti_sunset_f1menu (menu F1).

    Principe : le DEMANDEUR propose un montant en argent DarkRP contre un produit
    boutique. Chaque produit a un PRIX FIXE en sunCoins (configure ici). Un PRENEUR
    (qui possede des sunCoins) clique "Acheter" : ses sunCoins sont debites, le
    produit est livre au demandeur, et le preneur encaisse l'argent DarkRP.
    => marche sunCoins <-> argent DarkRP, transaction instantanee.

    Le catalogue final = Marketplace.Config.Products + (optionnel) import auto
    des packages SBuy. La livraison vit dans sv_delivery.lua (champ `delivery`).
]]--

Marketplace = Marketplace or {}
Marketplace.Config = Marketplace.Config or {}

local C = Marketplace.Config

-- Logs detailles en console a chaque achat (produit livre, argent + Suncoins
-- du preneur ET du demandeur avant/apres). Mets a false une fois verifie.
C.Debug = true

-- Commande console qui ouvre le menu.
C.OpenCommand = "marketplace"

-- Commandes de chat qui ouvrent le menu (interceptees, non affichees).
C.ChatCommands = { "!marketplace", "!marche", "/marche", "/marketplace" }

-- Logo serveur affiche en haut de la sidebar (meme image que le F4).
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Modele du PNJ Marketplace (entite "sunseteasy_marketplace_npc" a placer via le
-- spawnmenu, categorie SunsetEasyRP, puis a permaprops). E ouvre le menu.
C.NPCModel = "models/Humans/Group01/male_07.mdl"

-- Nombre maximum de demandes ouvertes simultanees par joueur.
C.MaxOpenOffersPerPlayer = 5

-- Bornes du montant propose (argent DarkRP).
C.MinPrice = 1
C.MaxPrice = 1000000000 -- 1 000 000 000 $

-- Rafraichissement live du menu cote client (secondes).
C.PollInterval = 3

-- Importe automatiquement les packages SBuy (SBuy.Config.ListPackages) comme
-- produits. Desactive : le catalogue est defini explicitement ci-dessous avec
-- les prix convertis (1 EUR = 100 sunCoins), sinon doublons + prix SBuy.
C.AutoImportSBuyPackages = false

-- Categories affichees en haut de la Boutique et du Marketplace. L'ordre ici
-- est l'ordre de base ; a l'ecran, les categories qui ont des demandes passent
-- automatiquement devant.
C.Categories = {
    { id = "suncoins",  name = "SunCoins",  icon = "coin"  },
    { id = "vip",       name = "VIP",       icon = "crown" },
    { id = "armes",     name = "Armes",     icon = "gun"   },
    { id = "avantages", name = "Avantages", icon = "star"  },
    { id = "voitures",  name = "Voitures",  icon = "car"   },
}

-- Categorie des packages SBuy importes automatiquement : defaut + override
-- par id de package.
C.DefaultPackageCategory = "avantages"
C.PackageCategories = {
    -- [34] = "vip",
    -- [35] = "vip",
}

-- Grades autorises a annuler N'IMPORTE QUELLE demande (en plus de IsSuperAdmin).
C.AdminRanks = {
    ["superadmin"]        = true,
    ["responsablestaff"]  = true,
}

-- =====================================================================
-- ACHAT : qui peut payer en Suncoins pour honorer une demande ?
-- =====================================================================
-- Le staff gagne des Suncoins gratuitement -> on l'empeche de les revendre
-- contre de l'argent DarkRP via le marketplace (blanchiment). Le SUPERADMIN
-- reste autorise.
--
-- Liste EXPLICITE des grades staff (le superadmin n'y est PAS : il reste
-- autorise). En plus de cette liste, tout grade marque "admin" cote SAM
-- (ply:IsAdmin) est bloque automatiquement, en filet de securite.
C.BuyBlockedRanks = {
    ["responsablestaff"] = true,
    ["adminsnr"]         = true,
    ["admin"]            = true,
    ["adminjnr"]         = true,
    ["chefmodo"]         = true,
    ["supermodo"]        = true,
    ["modosnr"]          = true,
    ["modo"]             = true,
    ["modojnr"]          = true,
    ["modostg"]          = true,
}

-- =====================================================================
-- CATALOGUE DE BASE
-- =====================================================================
-- Champs :
--   id        : identifiant unique stable (cle en base)
--   name/desc : affichage
--   icon      : gem coin box gun car crown ticket star
--   delivery  : handler dans sv_delivery.lua
--               "sbuy_coins" "sbuy_package" "sbuy_weapon" "sam_rank" "rcd_car"
--   coinCost  : PRIX en sunCoins paye par le preneur (obligatoire)
--   amount    : (sbuy_coins) nombre de sunCoins livres au demandeur
--               (par defaut = coinCost ; transfert 1:1)
--   param     : (sbuy_package) id package | (sbuy_weapon) classe d'arme
--               | (sam_rank) grade VIP de sunseteasy_vip (ex: "vipor") : plus un grade SAM depuis le 14/12/2026
--   length    : (sam_rank) duree du grade TEMPORAIRE (ex: "4w", "30d", "12h").
--               Vide/0 = permanent.
--
-- Prix : 1 EUR boutique = 100 sunCoins, arrondi a la centaine.
C.Products = {
    -- ========================= SUNCOINS =========================
    -- Revente directe de sunCoins (transfert 1:1 : le preneur donne exactement
    -- ce que le demandeur recoit).
    { id = "coins_1000",  name = "1 000 SunCoins",  desc = "1 000 sunCoins livres",  icon = "coin", category = "suncoins", delivery = "sbuy_coins", coinCost = 1000,  amount = 1000  },
    { id = "coins_2500",  name = "2 500 SunCoins",  desc = "2 500 sunCoins livres",  icon = "gem",  category = "suncoins", delivery = "sbuy_coins", coinCost = 2500,  amount = 2500  },
    { id = "coins_5000",  name = "5 000 SunCoins",  desc = "5 000 sunCoins livres",  icon = "box",  category = "suncoins", delivery = "sbuy_coins", coinCost = 5000,  amount = 5000  },
    { id = "coins_10000", name = "10 000 SunCoins", desc = "10 000 sunCoins livres", icon = "box",  category = "suncoins", delivery = "sbuy_coins", coinCost = 10000, amount = 10000 },

    -- =========================== VIP ============================
    -- VIP TEMPORAIRE attribue au demandeur par l'addon sunseteasy_vip (il garde son grade SAM, staff compris).
    -- Modifie `length` pour changer la duree de l'abonnement.
    { id = "vip_or",        name = "VIP Or",        desc = "Grade VIP Or (4 semaines)",        icon = "crown", category = "vip", delivery = "sam_rank", param = "vipor",        length = "4w", coinCost = 1000 },
    { id = "vip_diamond",   name = "VIP Diamond",   desc = "Grade VIP Diamond (4 semaines)",   icon = "crown", category = "vip", delivery = "sam_rank", param = "vipdiamond",   length = "4w", coinCost = 2000 },
    { id = "vip_legendary", name = "VIP Legendary", desc = "Grade VIP Legendary (4 semaines)", icon = "crown", category = "vip", delivery = "sam_rank", param = "viplegendary", length = "4w", coinCost = 5000 },

    -- ========================= AVANTAGES ========================
    -- Packages SBuy (ids verifies dans SBuy.Config.ListPackages).
    { id = "kevlar_100",   name = "Kevlar 100",          desc = "Armure 100 a chaque respawn",  icon = "box",    category = "avantages", delivery = "sbuy_package", param = 34, coinCost = 2500 },
    { id = "kevlar_150",   name = "Kevlar 150",          desc = "Armure 150 a chaque respawn",  icon = "box",    category = "avantages", delivery = "sbuy_package", param = 35, coinCost = 4000 },
    { id = "munitions",    name = "Munitions Illimitees",desc = "Munitions quasi illimitees",   icon = "box",    category = "avantages", delivery = "sbuy_package", param = 36, coinCost = 1500 },
    { id = "licence_arme", name = "Licence d'arme perm", desc = "Licence d'arme permanente",    icon = "ticket", category = "avantages", delivery = "sbuy_package", param = 39, coinCost = 500  },
    -- Vapes : SWEPs livrees comme armes perm (verifier les classes).
    { id = "vape_us",    name = "Vape Americaine",    desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_american",      coinCost = 800 },
    { id = "vape_juicy", name = "Vape Juicy",         desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_juicy",         coinCost = 800 },
    { id = "vape_hallu", name = "Vape Hallucinogene", desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_hallucinogenic", coinCost = 800 },
    -- /!\ Livraison in-game introuvable dans les scripts -> a completer avant activation :
    -- { id = "pack_voleur", name = "Pack Voleur",  icon = "box", category = "avantages", delivery = "???", param = nil, coinCost = 1500 },
    -- { id = "plaque_perso",name = "Plaque Perso", icon = "box", category = "avantages", delivery = "???", param = nil, coinCost = 1000 },

    -- =========================== ARMES ==========================
    -- Armes perm boutique (sbuy_givelifeweapon <classe>). PrintName -> classe.
    { id = "couteau_squid", name = "Couteau Squid", desc = "Couteau (50 degats)",  icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "weapon_squid_knife",                       coinCost = 500  },
    { id = "dsr1",    name = "DSR1 Nikke", desc = "Sniper (120 degats)",     icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_warface_amp_dsr1_nikke_d", coinCost = 6000 },
    { id = "arx160",  name = "ARX 160",    desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_arx160",                  coinCost = 2500 },
    { id = "arc",     name = "Arc",        desc = "Arc (50 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "rust_bow",                         coinCost = 1000 },
    { id = "revolver",name = "Revolver",   desc = "Revolver (25 degats)",    icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_m29satan",                     coinCost = 1000 },
    { id = "deagle",  name = "Deagle",     desc = "Deagle (25 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_deagle",                       coinCost = 1000 },
    { id = "vector",  name = "Vector",     desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_vector",                       coinCost = 1500 },
    { id = "mp40",    name = "MP40",       desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_wpn_steyrmp40",                         coinCost = 1500 },
    { id = "mp5k",    name = "MP5K",       desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_wpn_hkmp5kpdw",           coinCost = 1500 },
    { id = "scarh",   name = "SCAR-H",     desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_scar_h_ssr",                         coinCost = 2000 },
    { id = "famas",   name = "FAMAS",      desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_famas",                        coinCost = 2000 },
    { id = "m4a1",    name = "M4A1",       desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_eftm4a1",                         coinCost = 2000 },
    { id = "mk18",    name = "MK18",       desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_mk18",                    coinCost = 2500 },
    { id = "ak47",    name = "AK-47",      desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ak47",                         coinCost = 2500 },
    { id = "l85",     name = "L85",        desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_l85a2",                          coinCost = 2500 },
    { id = "spas12",  name = "SPAS12",     desc = "Fusil a pompe (48 degats)",icon = "gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_spas12",                       coinCost = 3000 },
    { id = "m870",    name = "M870",       desc = "Fusil a pompe (48 degats)",icon = "gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_remington_m870",          coinCost = 3000 },
    { id = "canon_scie",name = "Canon Scie",desc = "Fusil a pompe (48 degats)",icon="gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_custom_ranger",                coinCost = 3000 },
    { id = "m24",     name = "M24",        desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_remington_m24_sws",                          coinCost = 4000 },
    { id = "l115a3",  name = "L115A3",     desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_cod_accuracy_international_l115a3", coinCost = 4000 },
    { id = "m200",    name = "M200",       desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_warface_cheytac_m200",    coinCost = 4000 },
    { id = "minigun", name = "Minigun",    desc = "LMG (15 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_minigun",                      coinCost = 5000 },
    { id = "m249",    name = "M249",       desc = "LMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_m249lmg",                       coinCost = 5000 },
    { id = "couteau_lapin", name = "Couteau Lapin", desc = "Couteau (50 degats)", icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_knif_pool_m", coinCost = 1000 },

    -- ========================= VOITURES =========================
    -- Livrees via Realistic Car Dealer : rcd_give_vehicle <sid> <id>.
    -- param = id RCD, coinCost = coinsPrice de la boutique.
    { id = "car_22", name = "2010 Porsche Panamera",                  icon = "car", category = "voitures", delivery = "rcd_car", param = 22, coinCost = 1000 },
    { id = "car_23", name = "2011 BMW X5M",                           icon = "car", category = "voitures", delivery = "rcd_car", param = 23, coinCost = 1500 },
    { id = "car_24", name = "2013 Mclaren 570s",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 24, coinCost = 3000 },
    { id = "car_25", name = "2015 Range Rover Sport",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 25, coinCost = 1000 },
    { id = "car_26", name = "2020 Audi RS6 Avant",                    icon = "car", category = "voitures", delivery = "rcd_car", param = 26, coinCost = 2000 },
    { id = "car_27", name = "Shelby",                                 icon = "car", category = "voitures", delivery = "rcd_car", param = 27, coinCost = 2000 },
    { id = "car_28", name = "Koenigsegg Gemera",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 28, coinCost = 3000 },
    { id = "car_29", name = "Mclaren Senna GTR",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 29, coinCost = 3000 },
    { id = "car_30", name = "Mercedes Benz S63 AMG Coupe",            icon = "car", category = "voitures", delivery = "rcd_car", param = 30, coinCost = 2000 },
    { id = "car_31", name = "Aston Martin DBX 2023",                  icon = "car", category = "voitures", delivery = "rcd_car", param = 31, coinCost = 2500 },
    { id = "car_32", name = "Aston Martin Vantage V12 2023",          icon = "car", category = "voitures", delivery = "rcd_car", param = 32, coinCost = 3000 },
    { id = "car_33", name = "Audi RS3 Sportback 2021",                icon = "car", category = "voitures", delivery = "rcd_car", param = 33, coinCost = 1500 },
    { id = "car_34", name = "Bentley Continental GT Convertible 2020",icon = "car", category = "voitures", delivery = "rcd_car", param = 34, coinCost = 2500 },
    { id = "car_35", name = "BMW M3 2021",                            icon = "car", category = "voitures", delivery = "rcd_car", param = 35, coinCost = 2000 },
    { id = "car_36", name = "Brabus G900 6x6 G Wagon 2021",           icon = "car", category = "voitures", delivery = "rcd_car", param = 36, coinCost = 3000 },
    { id = "car_37", name = "Brabus G900 G Wagon 2021",               icon = "car", category = "voitures", delivery = "rcd_car", param = 37, coinCost = 2500 },
    { id = "car_38", name = "Cadillac CT5-V Blackwing 2022",          icon = "car", category = "voitures", delivery = "rcd_car", param = 38, coinCost = 2000 },
    { id = "car_39", name = "Mercedes-AMG A 45 S 2020",               icon = "car", category = "voitures", delivery = "rcd_car", param = 39, coinCost = 1500 },
    { id = "car_40", name = "Mercedes-AMG E63s 2021",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 40, coinCost = 2000 },
    { id = "car_41", name = "Porsche 718 Cayman GT4 2022",            icon = "car", category = "voitures", delivery = "rcd_car", param = 41, coinCost = 2500 },
    { id = "car_42", name = "Porsche 911 Turbo S 2021",               icon = "car", category = "voitures", delivery = "rcd_car", param = 42, coinCost = 2500 },
    { id = "car_43", name = "Volkswagen Golf GTI 2020",               icon = "car", category = "voitures", delivery = "rcd_car", param = 43, coinCost = 1500 },
    { id = "car_44", name = "Volvo V60 2018",                         icon = "car", category = "voitures", delivery = "rcd_car", param = 44, coinCost = 1500 },
    { id = "car_45", name = "Alfa Romeo Giulia GTAm",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 45, coinCost = 2000 },
    { id = "car_46", name = "Lamborghini Revuelto",                   icon = "car", category = "voitures", delivery = "rcd_car", param = 46, coinCost = 3000 },
    { id = "car_47", name = "Bugatti Vision Gran Turismo 2015",       icon = "car", category = "voitures", delivery = "rcd_car", param = 47, coinCost = 3000 },
    { id = "car_48", name = "Honda Civic Type R FK8 '17",             icon = "car", category = "voitures", delivery = "rcd_car", param = 48, coinCost = 2000 },
    { id = "car_49", name = "Fiat Multipla",                          icon = "car", category = "voitures", delivery = "rcd_car", param = 49, coinCost = 1000 },
    { id = "car_50", name = "MINI JCW Convertible",                   icon = "car", category = "voitures", delivery = "rcd_car", param = 50, coinCost = 1500 },
    { id = "car_54", name = "Peugeot 406 Taxi",                       icon = "car", category = "voitures", delivery = "rcd_car", param = 54, coinCost = 500  },
    { id = "car_55", name = "Skoda Karoq 2018",                       icon = "car", category = "voitures", delivery = "rcd_car", param = 55, coinCost = 500  },
    { id = "car_57", name = "Lamborghini Huracan Sterrato 2024",      icon = "car", category = "voitures", delivery = "rcd_car", param = 57, coinCost = 3000 },
}

