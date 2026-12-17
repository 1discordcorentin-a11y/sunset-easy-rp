-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/bricks_gangs/sh_devconfig.lua
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

BRICKS_SERVER.DEVCONFIG.GangURLWhitelist = {
    "https://i.imgur.com/",
    "https://imgur.com/"
}

BRICKS_SERVER.DEVCONFIG.GangRankLimit = 15

-- Prix de création d'une famille en Suncoins (SBuy). Le prix en argent reste "Creation Fee" (config en jeu).
BRICKS_SERVER.DEVCONFIG.GangCreationSunCoins = 500

-- Places de membres : base gratuite (créateur inclus), max total, prix par place en Suncoins.
BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots = 5
BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots = 20
BRICKS_SERVER.DEVCONFIG.GangMemberSlotPrice = 250

-- Rangs : base gratuite (Chef + Membre = 2), plafond technique = GangRankLimit (15), prix par rang en Suncoins.
BRICKS_SERVER.DEVCONFIG.GangBaseRanks = 2
BRICKS_SERVER.DEVCONFIG.GangRankSlotPrice = 250

-- Craft d'armes : système en 2 étapes par arme.
--   1) Déblocage : la famille débloque l'arme une fois pour toutes en Suncoins (GangCraftUnlockSunCoins).
--   2) Fabrication : une fois débloquée, tout membre autorisé peut la fabriquer en dépensant
--      l'argent de la banque de la famille (GangCraftPrice), autant de fois que voulu.
-- Class = classe SWEP (validée à l'achat). Par arme : UnlockSunCoins (déblocage), Price (craft $), Damage (info affichée).
-- GangCraftUnlockSunCoins / GangCraftPrice = valeurs par défaut si non précisées sur l'arme.
BRICKS_SERVER.DEVCONFIG.GangCraftUnlockSunCoins = 1000  -- déblocage (Suncoins) par défaut
BRICKS_SERVER.DEVCONFIG.GangCraftPrice = 100000         -- fabrication (argent banque famille) par défaut
BRICKS_SERVER.DEVCONFIG.GangCraftWeapons = {
    { Name = "Desert Eagle", Category = "Pistolet",      Class = "tfa_deagle",       UnlockSunCoins = 1000, Price = 25000, Damage = 20 },
    { Name = "MP5-SD",       Category = "Mitraillette",   Class = "tfa_mp5sd",        UnlockSunCoins = 1500, Price = 50000, Damage = 20 },
    { Name = "MP9",          Category = "Mitraillette",   Class = "tfa_mp9",          UnlockSunCoins = 1500, Price = 50000, Damage = 20 },
    { Name = "AK-47",        Category = "Fusil d'assaut", Class = "tfa_ak47",         UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "FAMAS",        Category = "Fusil d'assaut", Class = "tfa_famas",        UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "M16A4 ACOG",   Category = "Fusil d'assaut", Class = "tfa_m16a4_acog",   UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "SCAR",         Category = "Fusil d'assaut", Class = "tfa_scar",         UnlockSunCoins = 2000, Price = 75000, Damage = 25 }
}

-- Voitures : même système en 2 étapes que le craft d'armes, mais le spawn se fait au PNJ Garage.
--   1) Déblocage : la famille débloque la voiture une fois pour toutes en Suncoins (GangCarUnlockSunCoins).
--   2) Apparition : au PNJ Garage (entité bricks_server_garagenpc), un membre autorisé fait apparaître une
--      voiture débloquée en dépensant la banque de la famille (GangCarSpawnPrice), autant de fois que voulu.
-- Class = classe du véhicule (simfphys / SENT scriptée / liste Vehicles ; validée à l'apparition).
-- Par voiture : UnlockSunCoins (déblocage), Price (apparition $). GangCarUnlockSunCoins / GangCarSpawnPrice = défauts.
-- Trouver les classes exactes : commande console superadmin « bricks_gang_listcars ». Une classe inconnue est
-- refusée à l'apparition (aucun débit). Place le PNJ Garage au SWEP « Garage - Configurateur ».
BRICKS_SERVER.DEVCONFIG.GangCarUnlockSunCoins = 2000    -- déblocage (Suncoins) par défaut
BRICKS_SERVER.DEVCONFIG.GangCarSpawnPrice = 250000      -- apparition (banque famille) par défaut
BRICKS_SERVER.DEVCONFIG.GangCars = {
    { Name = "Fiat Multipla",       Category = "Ville", Class = "ctv_fiat_multipla",              UnlockSunCoins = 1000, Price = 25000 },
    { Name = "Peugeot 406 Taxi",    Category = "Ville", Class = "crsk_peugeot_406_taxi",          UnlockSunCoins = 1000, Price = 25000 },
    { Name = "Volkswagen Golf",     Category = "Ville", Class = "mkproddannio_golf20",            UnlockSunCoins = 1500, Price = 50000 },
    { Name = "Mercedes Classe A",   Category = "Ville", Class = "mkproddannio_aclass",            UnlockSunCoins = 1500, Price = 50000 },
    { Name = "Audi RS6",            Category = "Sport", Class = "sm2020rs6",                      UnlockSunCoins = 2000, Price = 75000 },
    { Name = "BMW M3",              Category = "Sport", Class = "mkproddannio_m3",                UnlockSunCoins = 2000, Price = 75000 },
    { Name = "Shelby GT350R",       Category = "Sport", Class = "gt350r_19785510",               UnlockSunCoins = 2000, Price = 75000 },
    { Name = "Mercedes G-Wagon",    Category = "Luxe",  Class = "mkproddannio_gwagon",            UnlockSunCoins = 2500, Price = 100000 },
    { Name = "Aston Martin DBX",    Category = "Luxe",  Class = "dannio_2023_dbx_aston_marting",  UnlockSunCoins = 2500, Price = 100000 },
    { Name = "Porsche 911 Turbo S", Category = "Luxe",  Class = "dannio_2021_porsche_911_turbos", UnlockSunCoins = 2500, Price = 100000 }
}

-- Territoires en ZONES (boîtes). Plus de drapeaux : chaque territoire configuré (Name/Color/Rewards) reçoit une
-- zone-boîte définie via l'outil « Territory Placer » (2 coins). La capture se fait à la présence :
--   à chaque tick on compte les joueurs de chaque famille dans la boîte ; la famille strictement majoritaire
--   doit tenir la majorité GangZoneCaptureHoldTime secondes d'affilée pour capturer. Égalité = statu quo.
BRICKS_SERVER.DEVCONFIG.GangZoneCaptureHoldTime = 30    -- secondes de majorité à tenir pour capturer un territoire
BRICKS_SERVER.DEVCONFIG.GangZoneMinPlayers = 1          -- joueurs minimum de la famille en tête pour contester
BRICKS_SERVER.DEVCONFIG.GangZoneTickInterval = 1        -- fréquence de vérification de présence (secondes)
BRICKS_SERVER.DEVCONFIG.GangZoneRenderDistance = 4000   -- distance à laquelle le contour de la zone s'affiche
BRICKS_SERVER.DEVCONFIG.GangZoneAbandonTime = 300       -- secondes sans membre du gang proprio sur la zone -> redevient neutre (0 = désactivé)

-- Journal des actions de famille (onglet Actions de l'accueil). Auto-suppression des logs plus vieux que N jours.
BRICKS_SERVER.DEVCONFIG.GangLogRetentionDays = 15

-- Boutique Suncoins : lien affiché dans le message marketing quand un joueur n'a pas assez de Suncoins.
BRICKS_SERVER.DEVCONFIG.GangShopSuncoinsURL = "https://sunsetgames.fr/boutique-easyrp/rayon/suncoins"

-- Logo du serveur affiché en haut de la barre latérale du menu famille (même logo que le F4).
BRICKS_SERVER.DEVCONFIG.GangMenuLogo = "https://i.imgur.com/o0W9WLl.png"

-- Annonces de famille (bouton Actions de l'accueil, permission "SendAnnouncements").
BRICKS_SERVER.DEVCONFIG.GangAnnounceDuration = 5     -- durée d'affichage du HUD par annonce (secondes)
BRICKS_SERVER.DEVCONFIG.GangAnnounceMaxLength = 160  -- longueur max d'une annonce
BRICKS_SERVER.DEVCONFIG.GangAnnounceCooldown = 5     -- délai anti-spam entre 2 annonces (secondes)

-- Boost de famille (achat Suncoins) : x2 XP + x2 récompenses de territoire pendant une durée.
-- Ré-achat = prolongation (le temps s'additionne). Persisté dans Upgrades.BoostUntil.
BRICKS_SERVER.DEVCONFIG.GangBoost = {
    Price = 200,          -- Suncoins
    Duration = 86400,     -- 24h (en secondes)
    XPMult = 2,           -- multiplicateur d'XP (toutes sources)
    TerritoryMult = 2     -- multiplicateur des récompenses argent de territoire (l'XP suit XPMult)
}

-- Les zones sont créées librement à l'outil (nom tapé par l'admin). Elles utilisent ces récompenses par défaut.
BRICKS_SERVER.DEVCONFIG.GangZoneRewardTime = 600        -- cooldown des récompenses d'un territoire capturé (s)
BRICKS_SERVER.DEVCONFIG.GangZoneDefaultRewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
-- Couleur auto-attribuée à une nouvelle zone (rotation sur cette palette selon l'ordre de création).
BRICKS_SERVER.DEVCONFIG.GangZoneColors = {
    { 52, 152, 219 }, { 46, 204, 113 }, { 231, 76, 60 }, { 155, 89, 182 },
    { 241, 196, 15 }, { 26, 188, 156 }, { 230, 126, 34 }, { 52, 73, 94 }
}

--[[ AMÉLIORATIONS ACHETABLES (onglet "Améliorations")
    Système générique par paliers : valeur = Base + niveau*Step, plafonnée à Max.
    Chaque amélioration s'achète en argent (Price.Money, portefeuille du joueur) OU en Suncoins (Price.SunCoins).
    Le niveau est stocké dans gangTable.Upgrades[StoreKey] (persisté). Ajouter une entrée = nouvelle amélioration.
    Type : "money" (formaté en €) ou "number" (formaté avec séparateurs). ]]--
BRICKS_SERVER.DEVCONFIG.GangShopUpgrades = {
    ["Bank"] = {
        Order = 1,
        Name = "Banque",
        Description = "Augmente le montant maximum que ta famille peut stocker dans sa banque.",
        Icon = "balance.png",
        StoreKey = "BankLevel",
        Type = "money",
        Base = 1000000,       -- banque de base : 1 000 000 €
        Step = 5000000,       -- +5 000 000 € par palier
        Max = 1000000000,     -- plafond : 1 milliard
        Price = { Money = 1000000, SunCoins = 100 }
    },
    -- Places de membres : MÊME stockage (Upgrades.MemberSlots) que GangGetMaxMembers.
    -- Réutilise les constantes ci-dessus (5 / 20 / 250) → une seule source de vérité.
    ["MemberSlots"] = {
        Order = 2,
        Name = "Places de membres",
        Description = "Augmente le nombre maximum de membres dans ta famille.",
        Icon = "members_upgrade.png",
        StoreKey = "MemberSlots",
        Type = "number",
        Suffix = " membres",
        Base = BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots,  -- 5 (créateur inclus)
        Step = 1,
        Max = BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots,    -- 20
        Price = { SunCoins = BRICKS_SERVER.DEVCONFIG.GangMemberSlotPrice } -- 250, pas d'option argent
    },
    -- Rangs personnalisés : MÊME stockage (Upgrades.RankSlots) que GangGetMaxRanks. Base 2 (Chef+Membre).
    ["Ranks"] = {
        Order = 3,
        Name = "Rangs personnalisés",
        Description = "Débloque des rangs supplémentaires pour hiérarchiser ta famille (officiers, recruteurs, vétérans...).",
        Icon = "gang_ranks.png",
        StoreKey = "RankSlots",
        Type = "number",
        Suffix = " rangs",
        Base = BRICKS_SERVER.DEVCONFIG.GangBaseRanks,   -- 2 (Chef + Membre)
        Step = 1,
        Max = BRICKS_SERVER.DEVCONFIG.GangRankLimit,    -- 15 (plafond technique)
        Price = { SunCoins = BRICKS_SERVER.DEVCONFIG.GangRankSlotPrice } -- 250, pas d'option argent
    }
}

BRICKS_SERVER.DEVCONFIG.GangNameCharMin = 5
BRICKS_SERVER.DEVCONFIG.GangNameCharMax = 20
BRICKS_SERVER.DEVCONFIG.GangIconCharLimit = 200
BRICKS_SERVER.DEVCONFIG.GangNextEditTime = 1
BRICKS_SERVER.DEVCONFIG.GangPermissions = {
    ["DepositMoney"] = { BRICKS_SERVER.Func.L( "gangDepositMoney" ), BRICKS_SERVER.Func.L( "gangBalance" ) },
    ["WithdrawMoney"] = { BRICKS_SERVER.Func.L( "gangWithdrawMoney" ), BRICKS_SERVER.Func.L( "gangBalance" ) },
    ["EditRoles"] = { BRICKS_SERVER.Func.L( "gangEditRoles" ), BRICKS_SERVER.Func.L( "gangSettings" ) },
    ["EditSettings"] = { BRICKS_SERVER.Func.L( "gangEditSettings" ), BRICKS_SERVER.Func.L( "gangSettings" ) },
    ["InvitePlayers"] = { BRICKS_SERVER.Func.L( "gangInvitePlayers" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["KickPlayers"] = { BRICKS_SERVER.Func.L( "gangKickPlayers" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["ChangePlayerRoles"] = { BRICKS_SERVER.Func.L( "gangChangeRank" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["PurchaseUpgrades"] = { BRICKS_SERVER.Func.L( "gangPurchaseUpgrades" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["EditInbox"] = { BRICKS_SERVER.Func.L( "gangAcceptDeclineInbox" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["SendMessages"] = { BRICKS_SERVER.Func.L( "gangSendChatMessages" ), BRICKS_SERVER.Func.L( "gangChatLower" ) },
    ["CraftWeapons"] = { "Fabriquer des armes", "Armurerie" },
    ["SpawnCars"] = { "Débloquer / faire apparaître des voitures", "Garage" },
    ["SendAnnouncements"] = { "Faire des annonces", "Famille" }
}

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangPermissions["RequestAssociations"] = { "Déclarer / cesser une guerre", "Guerres" }
    BRICKS_SERVER.DEVCONFIG.GangPermissions["AcceptAssociations"] = { "Accepter une guerre", "Guerres" }
end

BRICKS_SERVER.DEVCONFIG.GangUpgrades = {
    ["MaxMembers"] = {
        Name = BRICKS_SERVER.Func.L( "gangMaxMembers" ),
        Format = function( reqInfo )
            return (reqInfo[1] or 0) .. " " .. BRICKS_SERVER.Func.L( "gangMembers" )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangMembers" ), "integer" }
        }
    },
    ["MaxBalance"] = { 
        Name = BRICKS_SERVER.Func.L( "gangMaxBalance" ), 
        Format = function( reqInfo )
            return DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangBalance" ), "integer" }
        }
    },
    ["Health"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedHealth" ), 
        Format = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangXHP", (reqInfo[1] or 0) )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraHealth" ), "integer" }
        }
    },
    ["Armor"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedArmor" ), 
        Format = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangXAP", (reqInfo[1] or 0) )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraArmor" ), "integer" }
        }
    },
    ["Salary"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedSalary" ), 
        Format = function( reqInfo )
            return "+" .. DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraSalary" ), "integer" }
        }
    },
    ["Weapon"] = { 
        Name = BRICKS_SERVER.Func.L( "gangPermWeapon" ), 
        Unlimited = true,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangWeapon" ), "table", "weapons" }
        }
    }
}

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangAchievements = {
        ["Balance"] = {
            Name = "Fortune de la famille",
            Format = function( progress, goal )
                return DarkRP.formatMoney( progress ) .. "/" .. DarkRP.formatMoney( goal )
            end,
            GetProgress = function( gangTable )
                return gangTable.Money or 0
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "gangBalance" ), "integer" }
            }
        },
        ["Members"] = {
            Name = "Effectif de la famille",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " " .. BRICKS_SERVER.Func.L( "gangMembers" )
            end,
            GetProgress = function( gangTable )
                return table.Count( gangTable.Members or {} )
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "gangMembers" ), "integer" }
            }
        },
        ["Level"] = {
            Name = "Ascension de la famille",
            Format = function( progress, goal )
                return BRICKS_SERVER.Func.L( "level" ) .. " " .. progress .. "/" .. goal
            end,
            GetProgress = function( gangTable )
                return gangTable.Level or 0
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "level" ), "integer" }
            }
        },

        -- Conquête de territoires : progression = territoires actuellement contrôlés.
        ["Territory"] = {
            Name = "Conquête de territoires",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " territoires"
            end,
            GetProgress = function( gangTable, gangID )
                local count = 0
                for k, v in pairs( BRS_GANG_TERRITORIES or {} ) do
                    if( v.Claimed and v.GangID == gangID ) then count = count+1 end
                end
                return count
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Territoires", "integer" } }
        },

        -- Guerres : progression = guerres déclarées/actives.
        ["War"] = {
            Name = "Seigneur de guerre",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " guerres"
            end,
            GetProgress = function( gangTable, gangID )
                return BRICKS_SERVER.Func.GangCountAssociations( gangID, "War" )
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Guerres", "integer" } }
        },

        -- Investissements : progression = paliers d'améliorations achetés (banque + membres + rangs).
        ["Investment"] = {
            Name = "Investissements",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " améliorations"
            end,
            GetProgress = function( gangTable )
                local u = gangTable.Upgrades or {}
                return (u.BankLevel or 0)+(u.MemberSlots or 0)+(u.RankSlots or 0)
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Améliorations", "integer" } }
        }
    }

end

BRICKS_SERVER.DEVCONFIG.GangNotifications = {
    ["GangInvite"] = {
        Name = BRICKS_SERVER.Func.L( "gangInvite" ),
        ReqInfo = {
            [1] = { "InviterGangID", "integer" },
            [2] = { "InviterGangName", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangInviteReceivedInbox", reqInfo[2] )
        end,
        AcceptFunc = function( reqInfo ) 
            net.Start( "BRS.Net.GangInviteAccept" )
                net.WriteUInt( reqInfo[1], 16 )
            net.SendToServer()
        end
    },
    ["AssociationInvite"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationInvite" ),
        ReqInfo = {
            [1] = { "InviterGangID", "integer" },
            [2] = { "InviterGangName", "string" },
            [3] = { "AssociationType", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationInviteInbox", reqInfo[2], reqInfo[3] )
        end,
        AcceptFunc = function( reqInfo )
            net.Start( "BRS.Net.AcceptGangAssociation" )
                net.WriteUInt( reqInfo[1], 16 )
            net.SendToServer()
        end
    },
    ["AssociationCreated"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationCreated" ),
        ReqInfo = {
            [1] = { "OtherGangID", "integer" },
            [2] = { "OtherGangName", "string" },
            [3] = { "AssociationType", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationCreatedInbox", reqInfo[2] )
        end
    },
    ["AssociationDissolved"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationDissolved" ),
        ReqInfo = {
            [1] = { "OtherGangID", "integer" },
            [2] = { "OtherGangName", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationDissolvedInbox", reqInfo[2] )
        end
    },
    ["AdminMail"] = {
        Name = BRICKS_SERVER.Func.L( "gangAdminNotification" ),
        ReqInfo = {
            [1] = { "Header", "string" },
            [2] = { "Description", "string" }
        },
        FormatHeader = function( reqInfo )
            return reqInfo[1]
        end,
        FormatDescription = function( reqInfo )
            return reqInfo[2]
        end
    },
    ["Achievement"] = {
        Name = BRICKS_SERVER.Func.L( "gangInboxAchievement" ),
        ReqInfo = {
            [1] = { "Achievement Key", "integer" }
        },
        FormatDescription = function( reqInfo )
            local achievementConfig = BRICKS_SERVER.CONFIG.GANGS.Achievements[reqInfo[1]]

            return BRICKS_SERVER.Func.L( "gangInboxAchievementCompleted", achievementConfig.Name )
        end
    },
    ["AchievementReward"] = {
        Name = BRICKS_SERVER.Func.L( "gangInboxAchievement" ),
        ReqInfo = {
            [1] = { "Achievement Key", "integer" },
            [2] = { "Achievement Rewards", "table" }
        },
        FormatDescription = function( reqInfo )
            local rewardString = ""
            for k, v in pairs( reqInfo[2] or {} ) do
                local devConfigReward = BRICKS_SERVER.DEVCONFIG.GangRewards[k]

                if( not devConfigReward ) then continue end

                if( rewardString == "" ) then
                    rewardString =  devConfigReward.FormatDescription( v )
                else
                    rewardString = rewardString .. ", " .. devConfigReward.FormatDescription( v )
                end
            end

            local achievementConfig = BRICKS_SERVER.CONFIG.GANGS.Achievements[reqInfo[1]]

            return BRICKS_SERVER.Func.L( "gangInboxAchievementCompletedReward", achievementConfig.Name, rewardString )
        end,
        AcceptFunc = function( reqInfo, inboxKey ) 
            net.Start( "BRS.Net.GangAchievementClaim" )
                net.WriteUInt( inboxKey, 16 )
            net.SendToServer()
        end
    }
}

BRICKS_SERVER.DEVCONFIG.GangRewards = {
    ["GangExperience"] = {
        Name = BRICKS_SERVER.Func.L( "gangExperienceFull" ),
        Color = Color( 22, 160, 133 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "experience" ), "integer" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.FormatGangEXP( reqInfo[1] or 0 ) .. " " .. BRICKS_SERVER.Func.L( "exp" )
        end,
        RewardFunc = function( gangID, reqInfo )
            BRICKS_SERVER.Func.AddGangExperience( gangID, reqInfo[1] )

            return true
        end
    },
    ["GangBalance"] = {
        Name = BRICKS_SERVER.Func.L( "gangBalanceFull" ),
        Color = Color( 39, 174, 96 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "money" ), "integer" }
        },
        FormatDescription = function( reqInfo )
            return DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        RewardFunc = function( gangID, reqInfo )
            BRICKS_SERVER.Func.AddGangBalance( gangID, reqInfo[1] )
        end
    }
}

hook.Add("bWhitelist:Init", "BricksServerHooks_bWhitelist:Init_Gang", function()
    BRICKS_SERVER.DEVCONFIG.GangRewards["bWhitelist"] = {
        Name = BRICKS_SERVER.Func.L( "gangJobWhitelist" ),
        Temporary = true,
        Color = Color( 52, 152, 219 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangJobs" ), "custom", function( rewardTable, rewardKey, reqInfoKey, currentReqInfo )
                BRICKS_SERVER.Func.CreateTeamSelector( (currentReqInfo or {}), BRICKS_SERVER.Func.L( "gangJobsSelect" ), function( teamTable ) 
                    if( table.Count( teamTable ) > 0 ) then
                        rewardTable[rewardKey] = rewardTable[rewardKey] or {}
                        rewardTable[rewardKey][reqInfoKey] = teamTable
                    else
                        rewardTable[rewardKey] = nil
                    end
                end, function() end )
            end }
        },
        FormatDescription = function( reqInfo )
            local jobString = ""
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        if( jobString == "" ) then
                            jobString = val.name
                        else
                            jobString = jobString .. ", " .. val.name
                        end
                        break
                    end
                end
            end

            return jobString
        end,
        RewardFunc = function( gangID, reqInfo )
            local teams = {}
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        table.insert( teams, k )
                        break
                    end
                end
            end

            local gangTable = (BRICKS_SERVER_GANGS or {})[gangID] or {}

            for k, v in pairs( teams ) do
                for key, val in pairs( gangTable.Members ) do
                    GAS.JobWhitelist:AddToWhitelist( v, GAS.JobWhitelist.LIST_TYPE_STEAMID, key )
                end
            end

            return true
        end,
        UnRewardFunc = function( gangID, reqInfo )
            local teams = {}
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        table.insert( teams, k )
                        break
                    end
                end
            end

            local gangTable = (BRICKS_SERVER_GANGS or {})[gangID] or {}

            for k, v in pairs( teams ) do
                for key, val in pairs( gangTable.Members ) do
                    GAS.JobWhitelist:RemoveFromWhitelist( v, GAS.JobWhitelist.LIST_TYPE_STEAMID, key )
                end
            end

            return true
        end
    }
end )

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangLeaderboards = {
        ["Experience"] = {
            Name = BRICKS_SERVER.Func.L( "experience" ),
            Color = Color( 22, 160, 133 ),
            FormatDescription = function( value )
                -- Affiche le VRAI niveau (même courbe que le jeu) au lieu du nombre d'XP brut.
                return "Niveau " .. (isfunction( BRICKS_SERVER.Func.GangLevelFromExp ) and BRICKS_SERVER.Func.GangLevelFromExp( value or 0 ) or 0)
            end,
            GetSortValue = function( gangTable )
                return gangTable.Experience or 0
            end
        },
        ["Members"] = {
            Name = BRICKS_SERVER.Func.L( "gangMembers" ),
            Color = Color( 41, 128, 185 ),
            FormatDescription = function( value )
                return (value or 0) .. " " .. (((value or 0) != 1 and BRICKS_SERVER.Func.L( "gangMembers" )) or BRICKS_SERVER.Func.L( "gangMember" ))
            end,
            GetSortValue = function( gangTable )
                return table.Count( gangTable.Members or {} )
            end
        },
        ["Balance"] = {
            Name = BRICKS_SERVER.Func.L( "gangBalance" ),
            Color = Color( 39, 174, 96 ),
            FormatDescription = function( value )
                return DarkRP.formatMoney( value or 0 )
            end,
            GetSortValue = function( gangTable )
                return gangTable.Money or 0
            end
        }
    }

end

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangAssociationTypes = {
        ["War"] = {
            Icon = "gang_war.png",
            Color = Color( 231, 76, 60 ),
            Query = BRICKS_SERVER.Func.L( "gangWarRequest" )
        },
    }
end

BRICKS_SERVER.DEVCONFIG.GangAdminCmds = {
    [1] = {
        Name = BRICKS_SERVER.Func.L( "gangSetLevel" ),
        Icon = "levelling.png",
        ReqInfo = {
            [1] = { "Level", "integer", false, BRICKS_SERVER.Func.L( "gangSetLevelQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local newLevel = math.Clamp( reqInfo[1] or (gangTable.Level or 0), 0, BRICKS_SERVER.CONFIG.GANGS["Max Level"] )
            BRICKS_SERVER.Func.SetGangLevel( gangID, newLevel )
            BRICKS_SERVER.Func.SetGangExperience( gangID, BRICKS_SERVER.Func.GetGangExpToLevel( 0, newLevel ) )
            return BRICKS_SERVER.Func.L( "gangSetLevelMsg", (gangTable.Name or "NIL"), newLevel )
        end
    },
    [2] = {
        Name = BRICKS_SERVER.Func.L( "gangAddExperience" ),
        Icon = "gang_experience.png",
        ReqInfo = {
            [1] = { "Experience", "integer", false, BRICKS_SERVER.Func.L( "gangAddExperienceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local experience = reqInfo[1] or (gangTable.Experience or 0)
            BRICKS_SERVER.Func.AddGangExperience( gangID, experience )
            return BRICKS_SERVER.Func.L( "gangAddExperienceMsg", BRICKS_SERVER.Func.FormatGangEXP( experience ), (gangTable.Name or "NIL") )
        end
    },
    [3] = {
        Name = BRICKS_SERVER.Func.L( "gangSetBalance" ),
        Icon = "balance.png",
        ReqInfo = {
            [1] = { "Money", "integer", false, BRICKS_SERVER.Func.L( "gangSetBalanceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local newBalance = reqInfo[1] or (gangTable.Money or 0)
            BRICKS_SERVER.Func.SetGangBalance( gangID, newBalance )
            return BRICKS_SERVER.Func.L( "gangSetBalanceMsg", (gangTable.Name or "NIL"), DarkRP.formatMoney( newBalance ) )
        end
    },
    [4] = {
        Name = BRICKS_SERVER.Func.L( "gangAddBalance" ),
        Icon = "gang_add_money.png",
        ReqInfo = {
            [1] = { "Money", "integer", false, BRICKS_SERVER.Func.L( "gangAddBalanceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local addBalance = reqInfo[1] or 0
            BRICKS_SERVER.Func.AddGangBalance( gangID, addBalance )
            return BRICKS_SERVER.Func.L( "gangAddBalanceMsg", DarkRP.formatMoney( addBalance ), (gangTable.Name or "NIL") )
        end
    },
    [5] = {
        Name = BRICKS_SERVER.Func.L( "gangViewMembers" ),
        Icon = "gang_viewmembers.png",
        ClientFunc = function( gangTable, gangID, panel )
            panel:ViewMembers()
        end
    },
    [6] = { -- Kick member
        ReqInfo = {
            [1] = { "MemberSteamID", "string" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            if( gangTable.Owner == reqInfo[1] ) then
                return BRICKS_SERVER.Func.L( "gangCantKickOwner" )
            end

            local success = BRICKS_SERVER.Func.GangKickMember( gangID, reqInfo[1] )

            return (success and BRICKS_SERVER.Func.L( "gangKickSuccessAdmin" )) or BRICKS_SERVER.Func.L( "gangKickFailAdmin" )
        end
    },
    [7] = { -- Set member rank
        ReqInfo = {
            [1] = { "MemberSteamID", "string" },
            [2] = { "NewRank", "integer" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local success = BRICKS_SERVER.Func.GangMemberSetRank( gangID, reqInfo[1], reqInfo[2] )

            return (success and BRICKS_SERVER.Func.L( "gangSetRankSuccessAdmin" )) or BRICKS_SERVER.Func.L( "gangSetRankFailAdmin" )
        end
    },
    [8] = { -- Transfer ownership
        ReqInfo = {
            [1] = { "MemberSteamID", "string" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            if( gangTable.Owner == reqInfo[1] ) then
                return BRICKS_SERVER.Func.L( "gangMemberAlreadyOwner" )
            end

            if( not gangTable.Members or not gangTable.Members[reqInfo[1]] ) then 
                return BRICKS_SERVER.Func.L( "gangNotMember" )
            end
        
            BRICKS_SERVER.Func.UpdateGangTable( gangID, "Owner", reqInfo[1] )

            return BRICKS_SERVER.Func.L( "gangOwnershipTransferedAdmin" )
        end
    },
    [9] = {
        Name = BRICKS_SERVER.Func.L( "delete" ),
        Icon = "gang_delete.png",
        ClientFunc = function( gangTable, gangID, panel )
            BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangDeleteAdminQuery", string.upper( gangTable.Name or "" ) ), "", function( text ) 
                if( text == string.upper( gangTable.Name ) ) then
                    net.Start( "BRS.Net.AdminGangCMD" )
                        net.WriteUInt( 9, 8 )
                        net.WriteUInt( gangID, 16 )
                        net.WriteTable( {} )
                    net.SendToServer()
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
        end,
        ServerFunc = function( gangTable, gangID, reqInfo )
            BRICKS_SERVER.Func.DeleteGangTable( gangID )

            return BRICKS_SERVER.Func.L( "gangDeleteSuccessAdmin", gangTable.Name )
        end
    }
}

BRICKS_SERVER.DEVCONFIG.PresetGangIcons = {
    "bricks_server/gang_viewmembers.png",
    "bricks_server/gang_add_money.png",
    "bricks_server/storage_64.png"
}

-- 1: sql key (set to false to not save to DB), 2: data type
BRICKS_SERVER.DEVCONFIG.GangTableKeys = {
    ["Name"] = { "gangName", "string" },
    ["Icon"] = { "gangIcon", "string" },
    ["Owner"] = { "owner", "string" },
    ["Level"] = { "level", "integer" },
    ["Experience"] = { "experience", "integer" },
    ["Money"] = { "money", "integer" },
    ["Storage"] = { "storage", "table" },
    ["Members"] = { "members", "table" },
    ["Roles"] = { "roles", "table" },
    ["Upgrades"] = { "upgrades", "table" },
    ["Achievements"] = { "achievements", "table" },
    ["Printers"] = { false, "table" },
}

BRICKS_SERVER.DEVCONFIG.NPCTypes = BRICKS_SERVER.DEVCONFIG.NPCTypes or {}
BRICKS_SERVER.DEVCONFIG.NPCTypes["Gang"] = {
    UseFunction = function( ply, ent, NPCKey )
        BRICKS_SERVER.Func.OpenGangMenu( ply )
    end
}

BRICKS_SERVER.DEVCONFIG.EntityTypes = BRICKS_SERVER.DEVCONFIG.EntityTypes or {}
BRICKS_SERVER.DEVCONFIG.EntityTypes["bricks_server_territory"] = { 
    GetDataFunc = function( entity ) 
        return entity:GetTerritoryKey() or 0
    end,
    SetDataFunc = function( entity, data ) 
        return entity:SetTerritoryKeyFunc( data or 0 )
    end
}
