-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/sh_config.lua
-- Invalide l'index de packages en cache (reconstruit à la volée) si la config est (re)chargée
MKPoliceS._tPackageIndex = nil

-- Police Jobs config
MKPoliceS.Config.PoliceJobs = {
    ["*VIP* Chef de Police"] = true,
    ["Policier"] = true
}

-- Cooldown to get new ammo from ammobox
MKPoliceS.Config.AmmoCooldown = 20

-- Amount of ammo to give to the player
MKPoliceS.Config.AmmoAmount = 600

-- Weapons config
MKPoliceS.Config.WeaponsConfig = {

    {
        iUniqueId = 654811,
        sClassName = "tfa_m92beretta",
        sRankName = "Policier",
        sDescription = "Un pistolet semi-automatique fiable, utilisé pour les interventions légères et la formation des nouvelles recrues.",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 654812,
        sClassName = "tfa_ump45",
        sRankName = "Policier",
        sDescription = "Un pistolet-mitrailleur compact, idéal pour les situations rapprochées et le soutien des équipes.",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 654813,
        sClassName = "tfa_usp",
        sRankName = "CRS",
        sDescription = "Un pistolet précis et léger, adapté aux patrouilles des Compagnies Républicaines de Sécurité.",
        bBuyable = true,
        iCoinsPrice = 500,
    },
    {
        iUniqueId = 654814,
        sClassName = "tfa_mp5sd",
        sRankName = "BAC",
        sDescription = "Une version silencieuse de la célèbre MP5, idéale pour les opérations discrètes des forces de l'ordre.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 654815,
        sClassName = "tfa_famas",
        sRankName = "CRS",
        sDescription = "Le fusil d'assaut emblématique français, utilisé pour les opérations tactiques des CRS.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654816,
        sClassName = "tfa_deagle",
        sRankName = "RAID",
        sDescription = "Un pistolet puissant et précis, réservé aux situations où la force de frappe est essentielle.",
        bBuyable = true,
        iCoinsPrice = 600,
    },
    {
        iUniqueId = 654818,
        sClassName = "tfa_l85",
        sRankName = "RAID",
        sDescription = "Un fusil bullpup de précision, conçu pour les interventions exigeant une grande fiabilité.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654819,
        sClassName = "tfa_m416",
        sRankName = "RAID",
        sDescription = "Un fusil d'assaut moderne et polyvalent, adapté à toutes les situations tactiques des forces RAID.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654820,
        sClassName = "tfa_m16a4_acog",
        sRankName = "RAID",
        sDescription = "Une version équipée d'un viseur ACOG pour une précision accrue à moyenne portée.",
        bBuyable = true,
        iCoinsPrice = 1500,
    }

}

-- Clothes config
MKPoliceS.Config.ClothesConfig = {

    {
        iUniqueId = 745859,
        sModelName = "Policier # 1",
        sModelPlayer = "models/dorian_/sunset/male/pn/pn_02.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base homme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 745858,
        sModelName = "Policier # 2",
        sModelPlayer = "models/dorian_/sunset/male/pn/pn_07.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base homme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 745857,
        sModelName = "Policier # 3",
        sModelPlayer = "models/dorian_/sunset/female/pn/pn_f_02.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base femme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 457621,
        sModelName = "Uniforme de CRS",
        sModelPlayer = "models/dorian_/sunset/male/crs/crs_02.mdl",
        sRankName = "CRS",
        sDescription = "Skin d'intervention des CRS",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457675,
        sModelName = "Uniforme de la BAC",
        sModelPlayer = "models/player/Group01/Male_02.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 254675,
        sModelName = "[NOUVEAU] BAC avec ceinturon Police 1",
        sModelPlayer = "models/dorian_/player/bac/male_07.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 465675,
        sModelName = "[NOUVEAU] BAC avec ceinturon Police 2",
        sModelPlayer = "models/dorian_/player/bac/male_02.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457622,
        sModelName = "Uniforme du RAID",
        sModelPlayer = "models/dorian_/sunset/male/raid/raid_02.mdl",
        sRankName = "RAID",
        sDescription = "Skin d'intervention musclé du RAID",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457154,
        sModelName = "[NOUVEAU] Uniforme du BRI",
        sModelPlayer = "models/dorian_/sunset/male/bri/bri_02.mdl",
        sRankName = "BRI",
        sDescription = "Skin d'intervention Contre terrorisme et autre du BRI",
        bBuyable = true,
        iCoinsPrice = 1000,
    }

}

-- Equips config
MKPoliceS.Config.EquipsConfig = {

    {

        iUniqueId = 572415,
        sEntityName = "Tazer",
        sEntityModel = "models/realistic_police/taser/w_taser.mdl", -- modèle du SWEP weapon_rpt_stungun
        sRankName = "Policier",
        sDescription = "Un outil essentiel pour immobiliser les suspects de manière non létale. Utilisé par les forces de l'ordre pour éviter l'escalade de la violence.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_stungun") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_stungun"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un taser sur vous.")
            end

            pPlayer:Give("weapon_rpt_stungun")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_stungun"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un taser.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_stungun")

        end

    },
    {

        iUniqueId = 245415,
        sEntityName = "Radio",
        sEntityModel = "models/realistic_police/radio/w_radio.mdl",
        sRankName = "Policier",
        sDescription = "Super important pour communiquer entre collègues.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rdo_radio") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rdo_radio"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà une radio sur vous.")
            end

            pPlayer:Give("weapon_rdo_radio")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rdo_radio"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris une radio.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rdo_radio")

        end

    },
    {

        iUniqueId = 572815,
        sEntityName = "Menotte",
        sEntityModel = "models/realistic_police/handcuffs/w_handcuffs.mdl", -- modèle du SWEP weapon_rpt_handcuff (gms_police)
        sRankName = "Policier",
        sDescription = "Parfait pour menotter et arreter des suspects.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_handcuff") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_handcuff"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà des menottes sur vous.")
            end

            pPlayer:Give("weapon_rpt_handcuff")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_handcuff"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris une paire de menotte.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_handcuff")

        end

    },
    {

        iUniqueId = 523815,
        sEntityName = "Carnet d'amendes",
        sEntityModel = "models/realistic_police/finebook/w_notebook.mdl",
        sRankName = "Policier",
        sDescription = "Indispensable pour votre travail de policier.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_finebook") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_finebook"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un carnet d'amendes sur vous.")
            end

            pPlayer:Give("weapon_rpt_finebook")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_finebook"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un carnet d'amendes.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_finebook")

        end

    },
    {

        iUniqueId = 572416,
        sEntityName = "Spray au poivre",
        sEntityModel = "models/weapons/custom/pepperspray.mdl", -- modèle du SWEP dps_weapon (opti_sunset_pepperspray)
        sRankName = "Policier",
        sDescription = "Une arme défensive efficace conçue pour neutraliser temporairement un adversaire. Idéal pour contrôler les foules ou les suspects agressifs.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("dps_weapon") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["dps_weapon"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un spray au poivre sur vous.")
            end

            pPlayer:Give("dps_weapon")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["dps_weapon"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un spray au poivre.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("dps_weapon")

        end

    },
    {

        iUniqueId = 457215,
        sEntityName = "Kevlar 100",
        bRepetable = true, -- pas de blocage « déjà pris » (mkpolices_armory_unified_fix)
        sEntityModel = "models/combine_vests/bluevest.mdl",
        sRankName = "Policier",
        sDescription = "Un gilet pare-balles standard offrant une protection complète contre les menaces courantes. Essentiel pour les interventions sécurisées.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            -- On peut revenir en prendre autant de fois qu'on veut : ça remet le kevlar au max.
            if pPlayer:Armor() >= 100 then
                return DarkRP.notify(pPlayer, 1, 5, "Votre kevlar est déjà complet.")
            end

            pPlayer:SetArmor(100)
            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un kevlar 100.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return (pPlayer:Armor() >= 100)

        end

    },
    {

        iUniqueId = 455216,
        sEntityName = "Kevlar 150",
        bRepetable = true, -- pas de blocage « déjà pris » (mkpolices_armory_unified_fix)
        sEntityModel = "models/combine_vests/bluevest.mdl",
        sRankName = "RAID",
        sDescription = "Un gilet pare-balles renforcé offrant une protection accrue contre les menaces balistiques avancées. Idéal pour les interventions à haut risque.",
        bBuyable = true,
        iCoinsPrice = 2500,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            -- On peut revenir en prendre autant de fois qu'on veut : ça remet le kevlar au max.
            if pPlayer:Armor() >= 150 then
                return DarkRP.notify(pPlayer, 1, 5, "Votre kevlar est déjà complet.")
            end

            pPlayer:SetArmor(150)
            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un kevlar 150.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return (pPlayer:Armor() >= 150)

        end

    }

}

-- Vehicles config
-- Véhicules du garage de police.
--   Gratuits au grade : bBuyable = false + iGradeMin (grade du métier Policier,
--   voir opti_gms_police_rank) et sGradeName (nom affiché dans le menu).
--   Le Chef de Police a accès à tous ces véhicules, quel que soit son grade.
--   Premium : bBuyable = true + iCoinsPrice (SunCoins, achat définitif).
--   iUniqueId ne doit JAMAIS changer : c'est lui qui retient les achats.
MKPoliceS.Config.VehiclesConfig = {

    -- Gratuits, débloqués par le grade
    {
        iUniqueId = 987860,
        sClassName = "mkproddannio_megane4pn",
        sRankName = "Policier",
        sDescription = "[Véhicule standard] Berline compacte de la Police Nationale, idéale pour les patrouilles en ville et les contrôles routiers.",
        iGradeMin = 2,
        sGradeName = "Gardien de la Paix",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 987861,
        sClassName = "mkproddannio_expertpn",
        sRankName = "Policier",
        sDescription = "[Fourgon de police] Fourgon spacieux pour intervenir en équipe et transporter les personnes interpellées.",
        iGradeMin = 7,
        sGradeName = "Lieutenant Stagiaire",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 987862,
        sClassName = "mkproddannio_5008pn",
        sRankName = "Policier",
        sDescription = "[Véhicule de commandement] SUV des officiers supérieurs, confortable et rapide pour diriger les opérations sur le terrain.",
        iGradeMin = 10,
        sGradeName = "Commandant",
        bBuyable = false,
        iCoinsPrice = 0,
    },

    -- Premium (SunCoins)
    {
        iUniqueId = 987863,
        sClassName = "mkproddannio_yamahapn",
        sRankName = "Policier",
        sDescription = "[Moto] Moto de police agile, parfaite pour se faufiler dans la circulation et rattraper les fuyards.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 987855,
        sClassName = "crsk_skoda_rapid_2014_police_nationale",
        sRankName = "CRS",
        sDescription = "[Véhicule d'intervention] Une berline rapide et fiable, utilisée par les CRS pour des interventions efficaces et des patrouilles sur de longues distances.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 987864,
        sClassName = "mkproddannio_cliobana",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Citadine discrète pour les filatures en ville : personne ne vous voit venir.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 925855,
        sClassName = "metrohd_merc_cla45",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Berline puissante, la CLA 45 AMG en version banalisée vous fera réussir à coup sûr vos courses-poursuites !",
        bBuyable = true,
        iCoinsPrice = 2000,
    },
    {
        iUniqueId = 987865,
        sClassName = "mkproddannio_passatbana",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Break banalisé, rapide et passe-partout, pour les surveillances et les interpellations surprises.",
        bBuyable = true,
        iCoinsPrice = 2000,
    },
    {
        iUniqueId = 987866,
        sClassName = "mkproddannio_touranraid",
        sRankName = "RAID",
        sDescription = "[Véhicule d'intervention] Monospace du RAID pour déployer une équipe d'intervention au plus vite.",
        bBuyable = true,
        iCoinsPrice = 2500,
    },
    {
        iUniqueId = 987867,
        sClassName = "mkproddannio_macanpn",
        sRankName = "Policier",
        sDescription = "[Véhicule d'intervention] SUV sportif sérigraphié, puissant et à l'aise sur tous les terrains.",
        bBuyable = true,
        iCoinsPrice = 3000,
    },
    {
        iUniqueId = 987868,
        sClassName = "mkproddannio_911gt3pn",
        sRankName = "Policier",
        sDescription = "[Véhicule de poursuite] Porsche 911 GT3 sérigraphiée : aucune course-poursuite ne lui résiste.",
        bBuyable = true,
        iCoinsPrice = 3000,
    },

}

-- Positions where the vehicle can be spawned
MKPoliceS.Config.VehiclesSpawn = {

    {
        vecPos = Vector(-7922.376465, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8083.313477, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8083.313477, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8246.435547, -5505.702148, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8402.246094, -5523.322754, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8506.176758, -6081.973633, 64.031250),
        angPos = Angle(0, -90, 0)
    },
    {
        vecPos = Vector(-8508.081055, -6241.965332, 64.031250),
        angPos = Angle(0, -90, 0)
    },

}
