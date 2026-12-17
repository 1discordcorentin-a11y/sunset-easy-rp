-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/sh_config.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Configuration (partagee serveur / joueurs)
]]--

SunsetPurge = SunsetPurge or {}
local C = {}
SunsetPurge.Config = C

-- ---------------------------------------------------------------------------
-- Deroulement
-- ---------------------------------------------------------------------------
C.DureeMinutes = 180          -- duree par defaut (purge_start sans argument)
C.AnnonceSecondes = 300       -- annonce avant le debut (sirene, la nuit tombe)
C.ResultatsSecondes = 25      -- ecran des gagnants a la fin
C.MortSubiteMinutes = 30      -- les X dernieres minutes : points doubles (0 = jamais)

-- Grades qui peuvent lancer / arreter la purge et poser les points (en plus de superadmin)
C.AdminRanks = {
    ["superadmin"] = true,
}

-- Grades du staff : gardent physgun / toolgun pendant la purge (moderation)
C.StaffRanks = {
    ["superadmin"] = true,
    ["gerant"] = true,
    ["responsablestaff"] = true,
    ["admin"] = true,
    ["modo"] = true,
    ["modostg"] = true,
    ["modojnr"] = true,
    ["modosnr"] = true,
    ["supermodo"] = true,
    ["chefmodo"] = true,
    ["adminjnr"] = true,
    ["adminsnr"] = true,
}

-- Touche du menu (en plus de !purge dans le chat et de la commande console purge_menu)
C.ToucheMenu = KEY_F9

-- ---------------------------------------------------------------------------
-- Regles pendant la purge
-- ---------------------------------------------------------------------------
C.Metier = "TEAM_CITIZEN"     -- nom de la variable du metier impose a tous (Citoyen)
C.RespawnSecondes = 6         -- reapparition automatique apres la mort (pas de medecin)
C.ProtectionSecondes = 4      -- protection a l'apparition (annulee des qu'on tire)
C.Munitions = 1000            -- reserve de munitions donnee pour chaque arme, a chaque apparition
C.ArmureDepart = 75           -- armure minimale a chaque apparition (un pack boutique plus fort est garde)
C.SafezonesActives = false    -- false = les zones « armes interdites » ne protegent plus personne
C.BloquerF4 = true            -- achats F4 (entites, caisses d'armes, armes, munitions) interdits
C.BloquerProps = true         -- pas de props poses pendant la purge (murs, abris)
C.RetirerOutils = true        -- physgun / gravity gun / toolgun retires (sauf staff)
C.OutilsRetires = {
    ["weapon_physgun"] = true,
    ["weapon_physcannon"] = true,
    ["gmod_tool"] = true,
}
C.LibererPrisonniers = true   -- prison police (Realistic Police) et arrestations DarkRP levees au debut
C.FermerZoneGF = true         -- joueurs sortis de la Zone GF au debut, entree fermee pendant la purge

-- Bonus de kill (comme en Zone GF) : le tueur regagne toute sa vie et remonte son armure a cette valeur
-- (jamais baissee : 0 = pas de bonus d'armure, celui qui en a plus la garde)
C.BonusKill = { vie = false, armure = 0 }

-- Vehicule detruit pendant la purge : retire au bout de X s, il peut ressortir a un garage
C.VehiculeDetruitSecondes = 30

-- ---------------------------------------------------------------------------
-- Armes au choix (onglet « Armes » du menu)
-- Chaque joueur choisit UNE arme principale et UN pistolet : il les recoit a chaque apparition,
-- avec ses armes perma du F1. Elles ne tombent pas a la mort.
-- A REMPLIR : classe de l'arme (celle du spawnmenu) + nom affiche. Une classe qui n'existe pas
-- sur le serveur est ignoree (elle n'apparait pas dans le menu).
-- ---------------------------------------------------------------------------
C.Armes = {
    Principales = {
        { classe = "tfa_ins2_mk18", nom = "Mk18" },
        { classe = "tfa_ins2_famas", nom = "Famas" },
        { classe = "tfa_ins2_eftm4a1", nom = "M4A1" },
    },
    Secondaires = {
        { classe = "tfa_ins2_deagle", nom = "Deagle" },
        { classe = "tfa_m29satan", nom = "Satan" },
    },
}

-- ---------------------------------------------------------------------------
-- Points et recompenses
-- ---------------------------------------------------------------------------
C.Points = {
    Kill = 10,                -- tuer un joueur
    Zombie = 2,               -- tuer un zombie
    Boss = 200,               -- boss : partages entre ceux qui l'ont blesse (au prorata des degats)
    BossDernierCoup = 50,     -- en plus, pour celui qui l'acheve
    Ravitaillement = 5,       -- ouvrir une caisse de ravitaillement
}

-- Series : annonce a ces paliers, et prime sur la tete du joueur a partir de PrimeDes kills
C.Series = {
    Annonces = { [5] = true, [10] = true, [15] = true, [20] = true, [25] = true, [30] = true },
    PrimeDes = 5,             -- prime a partir de 5 kills d'affilee
    PrimeBase = 20,           -- prime a 5 kills
    PrimeParKill = 5,         -- +5 par kill en plus
}

-- Argent DarkRP donne au top 5 a la fin (un joueur deconnecte le recoit a sa prochaine connexion)
C.Recompenses = { 100000, 50000, 25000, 10000, 5000 }

C.ClassementTaille = 50       -- lignes du classement dans le menu

-- ---------------------------------------------------------------------------
-- Points d'apparition (centre-ville de rp_rockford_v2b)
-- Automatiques : pris dans les rues du centre (cachettes de la chasse aux citrouilles,
-- en exterieur et au niveau de la rue), plus ceux poses a la main (purge_point_ajouter).
-- ---------------------------------------------------------------------------
C.Centre = Vector(-5000, -4700, 0)
C.RayonCentre = 3200
C.PointsAuto = true
C.EcartPoints = 300           -- distance minimale entre deux points automatiques
C.MaxPointsAuto = 150

-- ---------------------------------------------------------------------------
-- Zombies
-- ---------------------------------------------------------------------------
C.Zombies = {
    Actifs = true,
    Max = 10,                 -- zombies a la fois (hors vague)
    Intervalle = 3,           -- s entre deux apparitions
    DistMin = 700,            -- jamais plus pres d'un joueur que ca
    DistMax = 2200,           -- apparaissent a moins de ca d'un joueur
    DistDisparition = 3800,   -- plus aucun joueur a cette distance pendant 30 s : retire
    Degats = 2.5,             -- multiplicateur des degats des zombies sur les joueurs
    Headcrabs = false,        -- false = les crabes lâches par les zombies sont retires (perf)
    Cadavres = 5,             -- s avant que le cadavre d'un zombie disparaisse
    PartEnVille = 0.5,        -- part des zombies qui errent dans toute la ville (les autres viennent vers les joueurs)
    DistChasse = 1200,        -- un zombie errant ne charge qu'un joueur a moins de ca
    Types = {
        { classe = "npc_zombie", poids = 55, vie = 250 },
        { classe = "npc_fastzombie", poids = 35, vie = 150 },
        { classe = "npc_poisonzombie", poids = 10, vie = 400 },
    },
}

-- Vagues : toutes les X minutes, plus de zombies pendant Duree s, puis le boss arrive
C.Vagues = {
    Actives = true,
    TouteLesMinutes = 30,
    Duree = 180,
    Max = 35,                 -- zombies a la fois pendant la vague
    Intervalle = 1,
    ParSeconde = 3,           -- zombies qui apparaissent a chaque fois pendant la vague (ils reviennent vite)
    -- que des zombies rapides pendant la vague
    Types = {
        { classe = "npc_fastzombie", poids = 1, vie = 150 },
    },
}

C.Boss = {
    Classe = "npc_antlionguard", -- zombie rapide (court, saute)
    Echelle = 1.3,            -- taille
    Vie = 20000,              -- + VieParJoueur par joueur connecte
    VieParJoueur = 50,
    Degats = 100.0,           -- ses coups font 100x plus mal
    Couleur = Color(255, 70, 70),
    Nom = "Le Boucher",
    -- a 50 % de vie : il appelle des zombies autour de lui
    Invocation = { SeuilVie = 0.5, Nombre = 6 },
    -- a 25 % de vie : enrage (plus gros, rouge vif, ses coups font encore Degats fois plus mal)
    Enrage = { SeuilVie = 0.25, Echelle = 2.2, Degats = 1.5, Couleur = Color(255, 20, 20), Invocation = 4 },
}

-- ---------------------------------------------------------------------------
-- Lune de sang : une fois dans la soiree, a un moment tire au hasard (entre 25 % et 75 % de la purge).
-- Ciel et brouillard rouges, plus de zombies, points multiplies pendant DureeMinutes.
-- ---------------------------------------------------------------------------
C.LuneDeSang = {
    Active = true,
    DureeMinutes = 5,
    Multiplicateur = 3,       -- points x3
    ZombiesMax = 32,          -- zombies a la fois pendant la lune
    Intervalle = 1,
    Brouillard = { 70, 4, 8 }, -- couleur du brouillard
    Ciel = Vector(0.5, 0.03, 0.03),
    Rouge = 0.09,             -- rouge ajoute au filtre de couleur
}

-- ---------------------------------------------------------------------------
-- La Cible : toutes les X minutes, le n°1 du classement (vivant) est montre a tout le monde.
-- Celui qui l'abat gagne PointsChasseur ; s'il tient DureeSecondes, il gagne PointsSurvie.
-- Sa position est mise a jour toutes les PositionSecondes (pas en direct : il peut se cacher).
-- ---------------------------------------------------------------------------
C.Cible = {
    Active = true,
    TouteLesMinutes = 20,
    DureeSecondes = 180,
    PointsChasseur = 60,
    PointsSurvie = 40,
    PositionSecondes = 2,
}

-- Camera sur le tueur pendant l'attente avant la reapparition
C.CameraTueur = true

-- ---------------------------------------------------------------------------
-- Ravitaillements : une caisse lâchee dans une rue toutes les X minutes, au premier qui l'ouvre (E)
-- ---------------------------------------------------------------------------
C.Ravitaillement = {
    Actif = true,
    TouteLesMinutes = 5,
    DureeVie = 300,           -- s avant qu'elle disparaisse si personne ne l'ouvre
    Modele = "models/items/ammocrate_smg1.mdl",
    -- un contenu tire au hasard (poids) ; arme = classe donnee en plus de son equipement
    Contenus = {
        { poids = 35, nom = "Armure lourde", armure = 150 },
        { poids = 25, nom = "Soins complets", vie = 150 },
        { poids = 25, nom = "ARX 160", arme = "tfa_ins2_arx160" },
        { poids = 10, nom = "Plasma Rifle", arme = "weapon_neon_rifle" },
    },
}

-- ---------------------------------------------------------------------------
-- Garages de la purge : poses par un admin (purge_garage_ajouter), presents seulement
-- pendant la purge. Le joueur y sort les vehicules achetes au concessionnaire (RCD).
-- ---------------------------------------------------------------------------
C.Garages = {
    Actifs = true,
    Modele = "models/props_wasteland/controlroom_storagecloset001b.mdl",
    DistanceUtilisation = 200,
    DistanceRangement = 700,  -- « Ranger » range ses vehicules a moins de ca du garage
    MaxVehicules = 1,         -- vehicules sortis a la fois par joueur pendant la purge
}

-- ---------------------------------------------------------------------------
-- Ambiance
-- ---------------------------------------------------------------------------
C.Ambiance = {
    Nuit = true,
    StyleNuit = "g",          -- eclairage de la carte : "b" = presque noir, "m" = normal (en jeu : purge_nuit)
    SoleilSeul = true,        -- carte avec light_environment : seule la lumiere du ciel baisse (lampes gardees)
    Brouillard = { debut = 0, fin = 1900, densite = 0.96, couleur = { 175, 175, 170 } },  -- blanc facon Silent Hill
    Ciel = Vector(0.06, 0.04, 0.06),       -- couleur du ciel (multiplie)
    CielBrume = 1,            -- ciel recouvert de la couleur du brouillard (1 = entierement, 0 = ciel de nuit)
    -- filtre « clair de lune » : legerement bleute, les zones sombres foncent plus que
    -- les claires (contraste) ; adouci a l'interieur
    Filtre = {
        ["$pp_colour_addr"] = -0.02,
        ["$pp_colour_addg"] = -0.005,
        ["$pp_colour_addb"] = 0.025,
        ["$pp_colour_brightness"] = -0.02,
        ["$pp_colour_contrast"] = 1.05,
        ["$pp_colour_colour"] = 1,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0,
    },
    Fondu = 0.25,             -- vitesse du fondu (1 = 1 s)
}

C.Sons = {
    Sirene = "ambient/alarms/klaxon1.wav",
    -- lien direct vers un mp3 de sirene (facultatif, joue a la place de Sirene) :
    SireneURL = "",
    Fin = "ambient/alarms/warningbell1.wav",
    Cris = {
        "npc/zombie/zombie_voice_idle1.wav",
        "npc/zombie/zombie_voice_idle6.wav",
        "npc/fast_zombie/fz_alert_far1.wav",
        "npc/zombie_poison/pz_call1.wav",
    },
    CrisIntervalle = { 35, 80 },
    Boss = "npc/fast_zombie/fz_scream1.wav",
    Lune = "npc/zombie_poison/pz_alert1.wav",
    Cible = "buttons/blip2.wav",
    Ravitaillement = "buttons/blip1.wav",
}

