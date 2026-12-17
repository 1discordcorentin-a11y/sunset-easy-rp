-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/sh_config.lua
--[[
    Sunset EasyRP - PlateUp
    Configuration (partagee client/serveur)
]]--

PlateUp = PlateUp or {}
PlateUp.Config = PlateUp.Config or {}
local C = PlateUp.Config

-- ---------------------------------------------------------------------------
--  General
-- ---------------------------------------------------------------------------
C.Prefix = "[PlateUp]"

-- Grades autorises a placer / sauvegarder la cuisine et a utiliser les commandes admin
C.AdminRanks = {
    ["superadmin"] = true,
    ["owner"] = true,
}

-- Métiers autorisés à cuisiner (nom du job DarkRP). Table VIDE = tout le monde.
-- Les métiers DarkRP marqués `cook = true` (TEAM_COOK du hungermod) sont acceptés aussi.
C.Jobs = { ["Cuisinier"] = true }
C.AllowCookFlag = true

-- Manger un plat dressé (touche E maintenue, cuisinier ou joueur qui l'a reçu) : l'assiette
-- devient sale et le joueur est nourri (hungermod DarkRP si présent)
C.EatDuration = 2.5       -- s
C.EatEnergy = 40          -- points de faim rendus (Energy DarkRP, sur 100)

-- Nettoyage automatique : un objet / une assiette sale qui traîne plus de StaleTime
-- secondes sur un appareil, une table ou dans l'évier est retiré (les assiettes
-- reviennent sur la pile la plus proche). 0 = désactivé.
C.StaleTime = 1800

-- Ajoute les modeles/materiaux au FastDL (resource.AddFile). Mettre false si
-- le contenu est déjà fourni par un workshop.
C.AddResources = true

-- ---------------------------------------------------------------------------
--  Argent (DarkRP)
-- ---------------------------------------------------------------------------
C.PricePerPlate = 800     -- gain de base par assiette servie
C.PricePerExtra = 150     -- bonus par variante demandée (oignon, fromage...)
-- Pas de pourboire lié à la rapidité : le gain par assiette est fixe
-- (PricePerPlate x multiplicateur du plat + PricePerExtra par variante, puis améliorations).

-- ---------------------------------------------------------------------------
--  Clients
-- ---------------------------------------------------------------------------
C.ThinkTime = 3           -- s : les clients "réfléchissent" avant d'appeler le serveur
C.ServicePatience = 180   -- s : attente maximale avant que la commande soit prise
C.FoodPatience = 240      -- s : attente maximale du plat une fois la commande prise
C.EatTime = 10            -- s : duree du repas
C.SpawnDelay = { 8, 20 }  -- s : delai aleatoire avant l'arrivee d'un nouveau groupe (table libre et propre)
C.GroupSize = { 1, 2 }    -- taille des groupes (bornee par le nombre de chaises)
C.MaxCustomers = 40       -- garde-fou : jamais plus de clients PNJ que ça sur la map
C.RequireCookNearby = true   -- pas de clients si aucun cuisinier (mains equipees) a moins de...
C.CookNearbyDistance = 2500  -- ...cette distance de la table
C.SeatHeight = 18         -- hauteur (unites) de l'assise des chaises des modeles de table
C.CustomerModels = {
    "models/player/Group01/male_01.mdl", "models/player/Group01/male_02.mdl",
    "models/player/Group01/male_03.mdl", "models/player/Group01/male_04.mdl",
    "models/player/Group01/male_05.mdl", "models/player/Group01/male_06.mdl",
    "models/player/Group01/male_07.mdl", "models/player/Group01/male_08.mdl",
    "models/player/Group01/male_09.mdl", "models/player/Group01/female_01.mdl",
    "models/player/Group01/female_02.mdl", "models/player/Group01/female_03.mdl",
    "models/player/Group01/female_04.mdl", "models/player/Group01/female_05.mdl",
    "models/player/Group01/female_06.mdl",
}

-- ---------------------------------------------------------------------------
--  Cuisine
-- ---------------------------------------------------------------------------
C.UseDistance = 110       -- distance max d'interaction (unites)
C.ActionSpeed = 1.0       -- multiplicateur global des actions (decoupe, pétrissage...)
C.CookSpeed = 1.0         -- multiplicateur global des cuissons
C.BurnEnabled = true      -- un plat oublie sur le feu finit par brûler
C.FireEnabled = true      -- ...et l'appareil prend feu : plus rien n'est utilisable dessus tant qu'il brûle
C.FireHits = 4            -- nombre de clics gauches (mains équipées) pour éteindre
C.WashTime = 2.5          -- s par assiette lavee
C.PlateStackStart = 6     -- assiettes propres au depart sur une pile
C.PlateStackMax = 12
C.PlateRegen = 0          -- s : régénération d'assiettes sur la pile (0 = désactivée). Les assiettes
                          -- sont conservées : à la mort / déconnexion, celle tenue en main revient
                          -- sur la pile (propre) ou dans l'évier (sale) le plus proche.
C.HandDropOnDeath = true  -- perd l'objet tenu a la mort
C.RequireHands = true     -- il faut avoir les mains de cuisinier équipées pour interagir (E ne sert qu'à manger)

-- Rotation du plat du jour : basée sur la date serveur (même plat pour tout le monde,
-- change à minuit, indépendant des reboots). Chaque cycle de 15 jours passe par TOUS
-- les plats une fois avant qu'un plat revienne.
-- ShuffleRotation = true : l'ordre est mélangé à chaque cycle (jamais le même plat deux
-- jours de suite) ; false : toujours l'ordre de la liste sh_recipes.lua.
-- DayOffset décale la rotation sans toucher à la liste des plats.
C.ShuffleRotation = true
C.RotationMinGap = 7      -- un plat servi dans les 7 derniers jours d'un cycle ne revient pas
                          -- dans les 7 premiers du suivant (=> au moins 8 jours entre deux passages)
C.DayOffset = 0

-- Commandes chat qui ouvrent le livre de recettes
C.ChatCommands = { "!recettes", "/recettes", "!recette", "!platup" }

-- Aide en jeu (panneau « Comment jouer » en haut à droite) : affichée HelpDuration s
-- chaque fois qu'un joueur prend le métier de cuisinier (rien n'est sauvegardé), et à
-- la demande via ces commandes chat
C.HelpCommands = { "!cuisine", "/cuisine", "!aidecuisine" }
C.HelpDuration = 300      -- 5 minutes

-- ---------------------------------------------------------------------------
--  Améliorations : achetées en SUNCOINS depuis le livre de recettes (clic sur
--  l'amélioration -> confirmation -> débit SBuy), conservées en MySQL par joueur.
--  price = prix en Suncoins (défaut UpgradePrice). Tout est vérifié côté serveur.
--  API serveur : PlateUp.GiveUpgrade(steamid64, id), PlateUp.RemoveUpgrade(...)
-- ---------------------------------------------------------------------------
C.UpgradePrice = 500
-- Explication affichée quand le joueur n'a pas assez de Suncoins
C.ShopHelp = "Les Suncoins s'achètent dans la boutique du serveur (menu F4 → Boutique) ou auprès d'autres joueurs via le Marketplace (!marche dans le chat)."
C.Upgrades = {
    ["tips_1"] = {
        name = "Pourboire +25 %",
        desc = "Chaque assiette servie rapporte 25 % de plus.",
        price = 500,
        tips = 0.25,
    },
    ["knife"] = {
        name = "Couteau affûté",
        desc = "Découpe, pétrissage et dressage 40 % plus rapides.",
        price = 500,
        actSpeed = 1.4,
    },
    ["oven"] = {
        name = "Four rapide",
        desc = "Cuissons 40 % plus rapides et vos plats ne brûlent jamais.",
        price = 500,
        cookSpeed = 1.4,
        noBurn = true,
    },
    ["dishwasher"] = {
        name = "Lave-vaisselle",
        desc = "Les assiettes sales déposées dans l'évier se lavent toutes seules et reviennent sur la pile d'assiettes.",
        price = 500,
        autoWash = true,
    },
    ["regulars"] = {
        name = "Restaurant réputé",
        desc = "Les clients dont vous prenez la commande patientent 50 % plus longtemps et reviennent deux fois plus vite.",
        price = 500,
        patience = 1.5,
        spawnSpeed = 2.0,
    },
}

-- ---------------------------------------------------------------------------
--  Modeles. Chaque cle = modele compile de l'addon + repli sur un bloc hunter
--  (origine au centre -> zoff = demi-hauteur pour poser au sol) si le fichier
--  manque. scale : echelle appliquee au repli.
-- ---------------------------------------------------------------------------
local sM = "models/sunseteasy_platup/"
local sH = "models/hunter/blocks/"
C.Models = {
    -- appareils (origine au sol, hauteur de la surface de travail dans "top")
    counter    = { mdl = sM .. "counter.mdl",    top = 36, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    hob        = { mdl = sM .. "hob.mdl",        top = 37, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    oven       = { mdl = sM .. "oven_v2.mdl",    top = 36, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    sink       = { mdl = sM .. "sink.mdl",       top = 35, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    crate      = { mdl = sM .. "crate.mdl",      top = 28, fallback = { mdl = sH .. "cube075x075x075.mdl", zoff = 17.8, top = 35.6 } },
    platestack = { mdl = sM .. "platestack.mdl", top = 26, fallback = { mdl = sH .. "cube075x075x075.mdl", zoff = 17.8, top = 35.6 } },
    bin        = { mdl = sM .. "bin.mdl",        top = 34, fallback = { mdl = sH .. "cube05x05x05.mdl", zoff = 11.9, top = 23.7 } },
    table2     = { mdl = sM .. "table2.mdl",     top = 30, fallback = { mdl = sH .. "cube1x1x05.mdl", zoff = 11.9, top = 23.7 } },
    table4     = { mdl = sM .. "table4.mdl",     top = 30, fallback = { mdl = sH .. "cube1x1x05.mdl", zoff = 11.9, top = 23.7 } },
    board      = { mdl = sM .. "board.mdl",      top = 72, fallback = { mdl = sH .. "cube05x05x05.mdl", zoff = 11.9, top = 23.7 } },

    -- Les objets (aliments, assiettes, garnitures) ne sont pas listes ici :
    -- PlateUp.Model("xxx") cherche models/sunseteasy_platup/xxx.mdl (hauteur
    -- dans sh_modelinfo.lua, genere) et retombe sur la petite boite hunter.
}

-- ---------------------------------------------------------------------------
--  Mains de cuisinier (vue première personne)
--   "gloves" : un gant blanc modélisé (main droite) avec 3 postures : vide,
--              portant un objet (paume vers le haut), en action (défaut)
--   "none"   : aucune main, l'objet tenu flotte en bas à droite
--  Réglage en direct côté client : platup_hand_offset / platup_hand_ang / platup_hand_scale
-- ---------------------------------------------------------------------------
C.HandsStyle = "gloves"

-- Positions des chaises / assiettes autour des tables (repere du modele, origine au sol).
-- yaw = orientation du client (il regarde vers le centre de la table).
C.TableSeats = {
    [2] = {
        { pos = Vector(32, 0, 0),  yaw = 180, dish = Vector(13, 0, 30) },
        { pos = Vector(-32, 0, 0), yaw = 0,   dish = Vector(-13, 0, 30) },
    },
    [4] = {
        { pos = Vector(32, 0, 0),  yaw = 180, dish = Vector(13, 0, 30) },
        { pos = Vector(-32, 0, 0), yaw = 0,   dish = Vector(-13, 0, 30) },
        { pos = Vector(0, 32, 0),  yaw = 270, dish = Vector(0, 13, 30) },
        { pos = Vector(0, -32, 0), yaw = 90,  dish = Vector(0, -13, 30) },
    },
}

