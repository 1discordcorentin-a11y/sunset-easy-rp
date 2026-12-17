-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/bricks_gangs/sh_baseconfig.lua
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

--[[ MODULES CONFIG ]]--
BRICKS_SERVER.BASECONFIG.MODULES = BRICKS_SERVER.BASECONFIG.MODULES or {}
BRICKS_SERVER.BASECONFIG.MODULES["gangs"] = { true, {
    ["achievements"] = true,
    ["associations"] = true,
    ["leaderboards"] = true,
    ["territories"] = true
} }

--[[ GANGS CONFIG ]]--
BRICKS_SERVER.BASECONFIG.GANGS = {}
BRICKS_SERVER.BASECONFIG.GANGS["Max Level"] = 100
BRICKS_SERVER.BASECONFIG.GANGS["Original EXP Required"] = 100
BRICKS_SERVER.BASECONFIG.GANGS["EXP Required Increase"] = 1.25
BRICKS_SERVER.BASECONFIG.GANGS["Creation Fee"] = 1000000
BRICKS_SERVER.BASECONFIG.GANGS["Minimum Deposit"] = 1000
BRICKS_SERVER.BASECONFIG.GANGS["Minimum Withdraw"] = 1000
BRICKS_SERVER.BASECONFIG.GANGS["Max Storage Item Stack"] = 5
BRICKS_SERVER.BASECONFIG.GANGS["Territory Capture Distance"] = 20000
BRICKS_SERVER.BASECONFIG.GANGS["Territory UnCapture Time"] = 3
BRICKS_SERVER.BASECONFIG.GANGS["Territory Capture Time"] = 3
BRICKS_SERVER.BASECONFIG.GANGS["Leaderboard Refresh Time"] = 300
BRICKS_SERVER.BASECONFIG.GANGS["Gang Display Limit"] = 10
BRICKS_SERVER.BASECONFIG.GANGS["Gang Friendly Fire"] = true
BRICKS_SERVER.BASECONFIG.GANGS["Disable Gang Chat"] = false
BRICKS_SERVER.BASECONFIG.GANGS["Gang Display Distance"] = 10000
BRICKS_SERVER.BASECONFIG.GANGS.Upgrades = {
    ["MaxMembers"] = {
        Name = "Max Members", 
        Description = "Maximum allowed members.",
        Icon = "members_upgrade.png",
        Default = { 10 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 20 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 30 }
            }
        }
    },
    ["MaxBalance"] = {
        Name = "Max Balance", 
        Description = "Maximum allowed balance.",
        Icon = "balance.png",
        Default = { 500000000 },
        Tiers = {
            [1] = {
                Price = 5000,
                ReqInfo = { 500000000 }
            },
            [2] = {
                Price = 25000,
                ReqInfo = { 500000000 }
            }
        }
    },
    ["Health"] = {
        Name = "Increased Health", 
        Description = "Gives extra health on spawn.",
        Icon = "health_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 25 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 50 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 75 }
            },
            [4] = {
                Price = 500000000,
                ReqInfo = { 100 }
            }
        }
    },
    ["Armor"] = {
        Name = "Increased Armor", 
        Description = "Gives extra armor on spawn.",
        Icon = "armor_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 10 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 25 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 50 }
            }
        }
    },
    ["Salary"] = {
        Name = "Increased Salary", 
        Description = "Gives a higher salary.",
        Icon = "salary_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 75 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 150 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 250 }
            }
        }
    },
    ["Weapon_1"] = {
        Name = "Permanent AK47",
        Description = "All members spawn with an AK47!",
        Icon = "https://i.imgur.com/iDezZ62.png",
        Price = 500000000,
        Type = "Weapon",
        ReqInfo = { "weapon_ak472" }
    },
    ["Weapon_2"] = {
        Name = "Permanent Sniper",
        Description = "All members spawn with a sniper!",
        Icon = "https://i.imgur.com/mPSQunx.png",
        Price = 500000000,
        Type = "Weapon",
        ReqInfo = { "ls_sniper" }
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Achievements = {
    --[[ CHAÎNE : FORTUNE (solde en banque) — jusqu'au milliard ]]--
    [1] = {
        Name = "Fortune I",
        Description = "Atteindre un solde de 10 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 10000 },
        Rewards = { ["GangBalance"] = { 2500 }, ["GangExperience"] = { 250 } }
    },
    [2] = {
        Name = "Fortune II",
        Description = "Atteindre un solde de 100 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 100000 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [3] = {
        Name = "Fortune III",
        Description = "Atteindre un solde de 1 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 1000000 },
        Rewards = { ["GangBalance"] = { 15000 }, ["GangExperience"] = { 1000 } }
    },
    [4] = {
        Name = "Fortune IV",
        Description = "Atteindre un solde de 10 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 10000000 },
        Rewards = { ["GangBalance"] = { 50000 }, ["GangExperience"] = { 2500 } }
    },
    [5] = {
        Name = "Fortune V",
        Description = "Atteindre un solde de 100 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 100000000 },
        Rewards = { ["GangBalance"] = { 150000 }, ["GangExperience"] = { 5000 } }
    },
    [6] = {
        Name = "Empire financier",
        Description = "Atteindre le milliard en banque. La famille la plus riche du serveur.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 1000000000 },
        Rewards = { ["GangBalance"] = { 500000 }, ["GangExperience"] = { 10000 } }
    },

    --[[ CHAÎNE : EFFECTIF (nombre de membres) — jusqu'à la famille complète ]]--
    [10] = {
        Name = "Recrutement I",
        Description = "Compter 5 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 2500 }, ["GangExperience"] = { 250 } }
    },
    [11] = {
        Name = "Recrutement II",
        Description = "Compter 10 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 10 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [12] = {
        Name = "Recrutement III",
        Description = "Compter 15 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 15 },
        Rewards = { ["GangBalance"] = { 10000 }, ["GangExperience"] = { 1000 } }
    },
    [13] = {
        Name = "Famille au complet",
        Description = "Atteindre 20 membres, l'effectif maximum d'une famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 20 },
        Rewards = { ["GangBalance"] = { 25000 }, ["GangExperience"] = { 2500 } }
    },

    --[[ CHAÎNE : ASCENSION (niveau de la famille) — jusqu'au niveau 100 ]]--
    [20] = {
        Name = "Ascension I",
        Description = "Atteindre le niveau 10.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 10 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [21] = {
        Name = "Ascension II",
        Description = "Atteindre le niveau 25.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 25 },
        Rewards = { ["GangBalance"] = { 15000 }, ["GangExperience"] = { 1500 } }
    },
    [22] = {
        Name = "Ascension III",
        Description = "Atteindre le niveau 50.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 50 },
        Rewards = { ["GangBalance"] = { 50000 }, ["GangExperience"] = { 5000 } }
    },
    [23] = {
        Name = "Ascension IV",
        Description = "Atteindre le niveau 75.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 75 },
        Rewards = { ["GangBalance"] = { 100000 }, ["GangExperience"] = { 7500 } }
    },
    [24] = {
        Name = "Légende du serveur",
        Description = "Atteindre le niveau 100, le sommet absolu.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 100 },
        Rewards = { ["GangBalance"] = { 250000 }, ["GangExperience"] = { 10000 } }
    },

    --[[ CHAÎNE : CONQUÊTE (territoires contrôlés) — petits gains ]]--
    [30] = {
        Name = "Premier territoire",
        Description = "Contrôler 1 territoire.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 1 },
        Rewards = { ["GangBalance"] = { 1000 }, ["GangExperience"] = { 100 } }
    },
    [31] = {
        Name = "Territoires sous contrôle",
        Description = "Contrôler 2 territoires en même temps.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 2 },
        Rewards = { ["GangBalance"] = { 2000 }, ["GangExperience"] = { 150 } }
    },
    [32] = {
        Name = "Mainmise",
        Description = "Contrôler 3 territoires en même temps.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 3 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 250 } }
    },

    --[[ CHAÎNE : GUERRES (guerres déclarées) — petits gains ]]--
    [50] = {
        Name = "Première guerre",
        Description = "Déclarer 1 guerre à une autre famille.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 1 },
        Rewards = { ["GangBalance"] = { 500 }, ["GangExperience"] = { 50 } }
    },
    [51] = {
        Name = "Belliqueux",
        Description = "Être en guerre avec 3 familles.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 3 },
        Rewards = { ["GangBalance"] = { 1500 }, ["GangExperience"] = { 150 } }
    },
    [52] = {
        Name = "Terreur du serveur",
        Description = "Être en guerre avec 5 familles.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 300 } }
    },

    --[[ CHAÎNE : INVESTISSEUR (améliorations achetées) — petits gains ]]--
    [60] = {
        Name = "Premiers investissements",
        Description = "Acheter 5 améliorations (banque, membres ou rangs).",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 1000 }, ["GangExperience"] = { 100 } }
    },
    [61] = {
        Name = "Mécène de la famille",
        Description = "Acheter 15 améliorations au total.",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 15 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 250 } }
    },
    [62] = {
        Name = "Bâtisseur d'empire",
        Description = "Acheter 30 améliorations au total.",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 30 },
        Rewards = { ["GangBalance"] = { 6000 }, ["GangExperience"] = { 500 } }
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Leaderboards = {
    [1] = {
        Name = "Famille avec le plus d'XPs", 
        Type = "Experience",
        Color = Color( 22, 160, 133 )
    },
    [2] = {
        Name = "Famille avec le plus de membres", 
        Type = "Members",
        Color = Color( 41, 128, 185 )
    },
    [3] = {
        Name = "Famille avec le plus d'argent",
        Type = "Balance",
        Color = Color( 39, 174, 96 )
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Territories = {
    [1] = {
        Name = "HLM TACOS BELL",
        Color = Color( 52, 152, 219 ),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
    [2] = {
        Name = "Ruelle sombre",
        Color = Color( 103, 103, 103),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
    [3] = {
        Name = "Campagne",
        Color = Color( 5, 182, 11),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
}

--[[ NPCS ]]--
BRICKS_SERVER.BASECONFIG.NPCS = BRICKS_SERVER.BASECONFIG.NPCS or {}
table.insert( BRICKS_SERVER.BASECONFIG.NPCS, {
    Name = "Gang",
    Type = "Gang"
} )
