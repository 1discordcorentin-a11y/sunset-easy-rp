-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/sh_config.lua
SBuy = SBuy or {}
SBuy.Config = SBuy.Config or {}
SBuy.Constants = SBuy.Constants or {}

-- Command to add somes suncoins
SBuy.Config.CommandAddCoins = "sbuy_coins_add"

-- Command to remove somes suncoins
SBuy.Config.CommandRemoveCoins = "sbuy_coins_remove"

-- Command to send a notification for all the players
SBuy.Config.CommandNotifyPlayers = "sbuy_notify"


-- Command to reset notifys to all players
SBuy.Config.CommandResetNotifys = "sbuy_resetnotifys"

-- Command to refresh the notifys system
SBuy.Config.CommandRefreshNotifys = "sbuy_refreshnotifys"

-- Command to give a permanent weapon to a SteamID/SteamID64
SBuy.Config.CommandWeaponPermGive = "sbuy_givelifeweapon"

-- Command to give a package from the store to a SteamID/SteamID64
SBuy.Config.CommandPackageGive = "sbuy_givepackage"

-- Every x time for a player to win somes suncoins
SBuy.Config.WinningTime = 30 * 60 -- 30 * 60 = 30 mn

-- Link of the reel store online
SBuy.Config.LinkStore = "https://sunsetgames.fr/boutique-easyrp/"

-- Command of the menu
SBuy.Config.CommandMenu = "/sunmenu"

-- The key to open the menu
SBuy.Config.KeyOpenMenu = KEY_F1

-- CarDealer used on this server | RCD = Realistic Car Dealer | FCD = Fresh Car Dealer
SBuy.Config.CarDealerUsed = "RCD"

-- Max of promo days
SBuy.Config.MaxPromoDays = 6

-- Promo for the package of the day
SBuy.Config.PromoPackageOfTheDay = 0.90 -- -10% of the price

-- List of the packages in the store
SBuy.Config.ListPackages = {

    [34] = {
        bEnabled = true,
        sName = "ARMURE 100",
        sImgur = "https://i.imgur.com/tPqglAO.png",
        sDesc = [[
            Le kit armure Essentiel à votre survie! (Sera à chaque respawn sur vous)
            Utilisable pour tout les METIER.

            Finito les galères bonjour le bonheur.
        ]],
        sType = "booster",
        iPrice = 2000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)

            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
            end

            pPlayer:SetArmor(100)
            SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 34)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [35] = {
        bEnabled = true,
        sName = "ARMURE 150",
        sImgur = "https://i.imgur.com/f4EeRlG.png",
        sDesc = [[
            Le kit armure ULTIME ! (Sera à chaque respawn sur vous)
            Utilisable pour tout les METIER.
            Offrez vous la sécuriter absolu.
        ]],
        sType = "booster",
        iPrice = 4000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
            end

            pPlayer:SetArmor(150)
            SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 35)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [36] = {
        bEnabled = true,
        sName = "MUNITIONS ILLIMITÉES",
        sImgur = "https://i.imgur.com/3B1YdR9.jpeg",
        sDesc = [[
            Fini la galère des munitions ! (UNIQUEMENT POUR LES ARMES PERMS)
            Valable pour Armes perm Boutique, et armes des jobs perso
            
            Attention : Ce n'est pas vraiment illimité, mais un très grand nombre suffisant pour ne pas à en acheter à chaque respawn.
        ]],
        sType = "booster",
        iPrice = 1000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
            end
        
            RunConsoleCommand("sam", "giveammo", pPlayer:SteamID64(), "99999")
            SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 36)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [39] = {
        bEnabled = true,
        sName = "LICENSE D'ARME PERM",
        sImgur = "https://i.imgur.com/95TteEb.jpg",
        sDesc = [[
            Fini la galère des munitions ! (UNIQUEMENT POUR LES ARMES PERMS)
            Valable pour Armes perm Boutique, et armes des jobs perso
            
            Attention : Ce n'est pas vraiment illimité, mais un très grand nombre suffisant pour ne pas à en acheter à chaque respawn.
        ]],
        sType = "booster",
        iPrice = 1000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
            end
            
            RunConsoleCommand("DarkRP", "setlicense", pPlayer:Nick())
            SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 39)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },

}

-- List of the VIPs ranks (suncoins gagnés toutes les SBuy.Config.WinningTime)
-- Le staff n'est plus ici : il est payé par le staffmod (SAdmin.Config.AmountWinSuncoins).
-- Ces grades ne touchent pas non plus les suncoins Discord (sunseteasy_discord_lua).
SBuy.Config.VIPsRanks = {
    ["vipor"] = 1,
    ["vipdiamond"] = 2,
    ["viplegendary"] = 5,
}

-- The link of the store for the button reload
SBuy.Config.LinkStore = "https://sunsetgames.fr/boutique-easyrp/"

-- The list of the hours to not winning coins (02h00 -> 11h59 : reprise à 12h00)
-- Pendant ces heures le compteur VIP est en pause, rien n'est perdu.
SBuy.Config.NotWinningHours = {
    ["02"] = true,
    ["03"] = true,
    ["04"] = true,
    ["05"] = true,
    ["06"] = true,
    ["07"] = true,
    ["08"] = true,
    ["09"] = true,
    ["10"] = true,
    ["11"] = true
}

-- Couleur du trait de chaque notif, par type
SBuy.Config.ListColorsTypes = {
    [0] = Color(46, 230, 168),  -- general / info  (vert sunset)
    [1] = Color(255, 93, 108),  -- error           (rouge)
    [2] = Color(55, 138, 221),  -- undo            (bleu)
    [3] = Color(255, 194, 75),  -- hint            (or)
    [4] = Color(255, 122, 72)   -- cleanup         (orange)
}

-- Nom de chaque type. Plus affiché depuis les notifs « Épuré trait » du 13/12/2026 (gardé pour mémoire).
SBuy.Config.ListLabelsTypes = {
    [0] = "Info",      -- le type vert est le fourre-tout générique => libellé neutre
    [1] = "Erreur",
    [2] = "Annulé",
    [3] = "Astuce",
    [4] = "Nettoyage"
}

-- Correction centralisée des notifs mal typées par un addon/DarkRP.
-- Clé = bout de texte (recherche littérale, sans motif), valeur = type forcé (0-4).
-- Pratique quand le type est imposé par le cœur DarkRP ou un framework qu'on ne peut pas éditer.
-- ATTENTION : forcer le type change aussi la COULEUR (type 0 = vert, 1 = rouge, etc.).
SBuy.Config.NotifyTypeRemap = {
    ["salaire a été multiplier"] = 0, -- salaire (jfsr -> payday DarkRP) envoyé en "nettoyage" => repassé en "info"
}

-- Couleurs des notifications (sans fond depuis le 13/12/2026 : seul le texte a une couleur)
SBuy.Config.NotifyColors = {
    cMessage    = Color(238, 240, 255)      -- texte du message
}

-- Largeur maximale du texte d'une notification, au-delà il passe à la ligne (px, réf. 1920x1080)
SBuy.Config.NotifyWidth = 560

-- Nombre maximum de notifications à l'écran (les plus anciennes s'effacent pour laisser la place)
SBuy.Config.NotifyMax = 6

-- Position des notifications : coin haut-gauche, sous le rappel des touches (marges en px, réf. 1920x1080)
SBuy.Config.PosNotifys = {
    iMarginX = 25, -- distance depuis le bord gauche (aligné sur le rappel des touches)
    iMarginY = 70  -- distance depuis le haut de l'écran
}
