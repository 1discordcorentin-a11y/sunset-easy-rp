-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/sh_config.lua
--[[
    SunsetEasyRP - Saisons
    Configuration (partagee client / serveur)

    Distances en unites Source (1 unite ~ 1,9 cm).
]]--

SunsetSaisons = SunsetSaisons or {}
SunsetAutomn = SunsetSaisons   -- ancien nom, encore lu par sunseteasy_purge (sv_points.lua)
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}
local C = {}
SunsetSaisons.Config = C

-- ---------------------------------------------------------------------------
-- Periodes (jour-mois, heure francaise : voir Saisons:Maintenant, le serveur est a l'heure UTC)
-- saison = decor de base ; en cas de chevauchement c'est la derniere de la liste qui donne son
-- nom (halloween l'emporte sur automne, noel sur hiver, entre leurs dates).
-- Forcer une periode : console serveur "sunseteasy_saison_periode auto|off|<id>"
-- ---------------------------------------------------------------------------
C.Periodes = {
    { id = "automne",   saison = "automne", debut = "22-09", fin = "03-11" },
    { id = "halloween", saison = "automne", debut = "15-10", fin = "02-11" },   -- par-dessus l'automne
    { id = "hiver",     saison = "hiver",   debut = "01-12", fin = "15-01" },
    { id = "noel",      saison = "hiver",   debut = "01-12", fin = "15-01" },   -- tout l'hiver : Noel dure jusqu'au 15 janvier
}

-- Qui peut poser / retirer les decorations (outil) et forcer la periode.
-- Les superadmins (et les rangs qui en heritent) ont toujours le droit.
C.RangsEdition = {
    superadmin = true,
    fondateur = true,
}

-- Contenu (textures, modeles, sons) : telechargement integre / FastDL.
-- Si le contenu est mis sur le workshop : SendResources = false et WorkshopID = "123..."
C.SendResources = true
C.WorkshopID = nil

C.Debug = false

-- ---------------------------------------------------------------------------
-- Ambiance (valeurs par defaut ; une carte peut les remplacer dans son fichier cartes/*.lua)
-- ---------------------------------------------------------------------------
C.Brouillard = { debut = 400, fin = 9000, densite = 0.5, couleur = { 196, 176, 150 } }
C.Ciel = { teinte = Vector(1.30, 1.14, 0.92) }
C.Fondu = 0.35            -- vitesse d'apparition / disparition des effets (fraction par seconde)

-- Filtre de couleur (tres leger : plus chaud, un peu moins sature)
C.Filtre = {
    ["$pp_colour_addr"] = 0.012, ["$pp_colour_addg"] = 0.004, ["$pp_colour_addb"] = -0.006,
    ["$pp_colour_brightness"] = -0.01, ["$pp_colour_contrast"] = 1.04, ["$pp_colour_colour"] = 0.9,
    ["$pp_colour_mulr"] = 0.05, ["$pp_colour_mulg"] = 0.015, ["$pp_colour_mulb"] = 0,
}

-- ---------------------------------------------------------------------------
-- Feuilles qui tombent (particules, cote client)
-- ---------------------------------------------------------------------------
C.Feuilles = {
    Rayon = 1800,                         -- arbres qui lachent des feuilles autour du joueur
    -- SUNSET PERF 24/09/2026 : qualite 2 plafonnee a 120 (etait 220) : chaque feuille fait une trace
    -- de collision et un calcul d'eclairage par image
    MaxParticules = { [1] = 90, [2] = 120 },   -- selon la qualite choisie par le joueur (1 ou 2)
    Taille = { 2.4, 3.8 },
    Chute = { 20, 36 },                   -- vitesse de chute (u/s)
    DureeVie = { 16, 26 },
    AuSol = 4,                            -- secondes posees au sol avant de disparaitre
}

-- Tapis de feuilles au pied des arbres (maillages construits une fois par zone)
C.Sol = {
    Rayon = 2800,             -- distance d'affichage
    Cellule = 1024,           -- taille des zones construites / detruites d'un bloc
    Densite = { [1] = 0.5, [2] = 1.0 },
    Luminosite = 1.0,         -- correction de l'eclairage des feuilles au sol
    FeuillesParImage = 350,   -- budget de construction par image
}

-- Vent (identique pour tous les joueurs : calcule depuis CurTime)
C.Vent = {
    Direction = 40,           -- degres
    Vitesse = 26,             -- u/s
    Rafale = { Periode = 24, Chance = 0.45, Duree = 7, Force = 2.2 },
}

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
-- (plus de son de vent : ni boucle dans les feuilles, ni rafales, ni vent qui gemit a Halloween)
C.Sons = {
    Volume = 0.55,
    Corbeaux = { "npc/crow/idle1.wav", "npc/crow/idle2.wav", "npc/crow/idle3.wav", "npc/crow/idle4.wav",
                 "npc/crow/crow2.wav", "npc/crow/crow3.wav" },
    CorbeauDelai = { 35, 90 },
    Pas = { "sunseteasy_automn/feuilles_pas1.wav", "sunseteasy_automn/feuilles_pas2.wav",
            "sunseteasy_automn/feuilles_pas3.wav" },
}

-- ---------------------------------------------------------------------------
-- Halloween (periode "halloween" : s'ajoute a l'automne)
-- ---------------------------------------------------------------------------
C.Halloween = {
    Brouillard = { debut = 120, fin = 3800, densite = 0.8, couleur = { 86, 66, 84 } },   -- mauve, comme l'horizon du ciel
    Ciel = {
        teinte = Vector(0.62, 0.42, 0.62),             -- ciel violet si le skybox Halloween n'est pas installe
        -- Skybox Halloween (nuit violette + lune orange) : addon workshop 3059363501, toujours propose
        -- aux joueurs (resource.AddWorkshop) pour pouvoir forcer Halloween a tout moment.
        -- Il remplace le ciel de la carte pendant Halloween seulement (textures echangees cote client).
        skybox = "sky_harvest_night_01",
        workshop = "3059363501",
        couleur = Vector(1, 1, 1),                      -- $color du ciel pendant Halloween (luminosite)
    },
    Filtre = {
        ["$pp_colour_addr"] = 0.01, ["$pp_colour_addg"] = -0.005, ["$pp_colour_addb"] = 0.02,
        ["$pp_colour_brightness"] = -0.07, ["$pp_colour_contrast"] = 1.15, ["$pp_colour_colour"] = 0.72,
        ["$pp_colour_mulr"] = 0.06, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.04,
    },
    Sculptees = 0.7,                                    -- part des citrouilles d'automne sculptees pendant Halloween
    ChauvesSouris = { [1] = 5, [2] = 11 },              -- selon la qualite des feuilles choisie par le joueur
    SonDelai = { 25, 60 },                              -- hibou, loup, craquements
    ClocheDelai = { 360, 540 },                         -- glas lointain
}

-- ---------------------------------------------------------------------------
-- Hiver (decor, neige, tempete) : du 1er decembre au 15 janvier
-- ---------------------------------------------------------------------------
C.Hiver = {
    Brouillard = { debut = 500, fin = 7300, densite = 0.55, couleur = { 205, 214, 226 } },
    Ciel = { teinte = Vector(0.86, 0.92, 1.02) },
    Filtre = {
        ["$pp_colour_addr"] = -0.004, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.012,
        ["$pp_colour_brightness"] = 0.005, ["$pp_colour_contrast"] = 1.03, ["$pp_colour_colour"] = 0.86,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.02,
    },
    CouronneHauteur = 150,    -- hauteur des couronnes posees aux lampadaires du centre-ville
    LumiereHauteur = 262,     -- decors lumineux des mats (Noel), au-dessus des couronnes
    PoteauHauteur = 165,      -- decors lumineux des poteaux des grands carrefours

    -- Neige : blocs de flocons prepares une fois (IMesh), qui suivent la camera : aucun calcul
    -- par flocon, le cout par image ne depend pas du nombre de flocons. [qualite] = nombre.
    Neige = {
        Pres = { Bloc = 1400, Hauteur = 1200, Flocons = { [1] = 700, [2] = 1600 }, Taille = { 1.5, 3 }, Chute = 85 },
        Loin = { Bloc = 3000, Hauteur = 1800, Flocons = { [1] = 350, [2] = 800 }, Taille = { 3.5, 6 }, Chute = 115 },
        Atlas = 4,            -- flocons.vtf : grille de 4 x 4 flocons
        AlphaTempete = 1.0,
        Alpha = 0.85,
    },

    Pas = {
        Distance = 1100,      -- pas entendus autour de la camera
    },
    Sons = {
        Pas = { "sunseteasy_saisons/pas_neige1_v2.wav", "sunseteasy_saisons/pas_neige2_v2.wav", "sunseteasy_saisons/pas_neige3_v2.wav" },
        Volume = 0.5,
    },

    -- Tempete de neige : evenement court, de temps en temps
    Tempete = {
        Actif = true,
        Brouillard = { debut = 60, fin = 1500, densite = 0.92, couleur = { 224, 230, 238 } },
        Duree = 300,                  -- secondes
        Delai = { 5400, 12600 },      -- entre deux tempetes (1 h 30 a 3 h 30)
        Vent = 4.5,                   -- multiplie la vitesse du vent
    },

    -- Boules de neige (arme donnee a tout le monde pendant l'hiver, sans degats)
    Boule = {
        Max = 10,             -- boules portees
        Delai = 0.7,          -- entre deux lancers
        Vitesse = 1500,
        Ramasse = 0.6,        -- secondes pour ramasser une boule (clic droit, sur la neige)
    },

    -- Bonhomme de neige des joueurs : pousser une boule geante sur la neige la fait grossir
    Bonhomme = {
        MaxBoules = 8,        -- boules geantes en meme temps sur le serveur
        MaxBonhommes = 6,
        Depart = 0.5,         -- echelle de depart
        Grande = 1.8,         -- taille mini de la boule du bas
        Moyenne = 1.2,        -- taille mini des boules du dessus
        Max = 2.4,
        Croissance = 0.0011,  -- echelle gagnee par unite roulee
        DureeBoule = 300,     -- une boule qui n'avance plus fond apres 5 min
        DureeMaxBoule = 1200, -- et toute boule non empilee fond au bout de 20 min
        DureeBonhomme = 1800, -- un bonhomme fini reste 30 min
        Pousse = 90,          -- rayon d'action d'un joueur qui pousse
    },
}

-- ---------------------------------------------------------------------------
-- Noel : du 1er decembre au 15 janvier 23 h 59, heure francaise (toute la saison d'hiver)
-- ---------------------------------------------------------------------------
C.Noel = {
    -- Calendrier de l'Avent (1er au 24 decembre, !avent) : une case par jour, le jour meme
    Avent = {
        Actif = true,
        Argent = { 10000, 10000, 15000, 10000, 15000, 20000, 10000, 15000, 10000, 20000, 15000, 20000,
                   10000, 15000, 20000, 15000, 20000, 25000, 15000, 20000, 25000, 20000, 30000, 50000 },
        Suncoins = { [6] = 5, [12] = 5, [18] = 10, [24] = 100 },   -- cases avec des Suncoins en plus
    },

    -- Traineau du Pere Noel : passe en plein centre-ville et lache des cadeaux. Le ciel de la carte
    -- s'arrete a z = 1792 au-dessus du centre : plus haut, rien ne s'affiche.
    Traineau = {
        Actif = true,
        Delai = 1800,         -- un passage toutes les 30 min
        Vitesse = 550,        -- u/s
        Echelle = 1.5,
        Cadeaux = 20,         -- cadeaux qui tombent du traineau a chaque passage
        Duree = 300,          -- un cadeau non ramasse disparait apres 5 min
        Argent = { 2000, 5000 },
        Routes = {
            { Vector(-9500, -4500, 520), Vector(2700, -4500, 520) },      -- l'avenue, entre les immeubles
            { Vector(-1000, -6560, 460), Vector(-10300, -6560, 460) },    -- devant la mairie et la patinoire
            { Vector(-2500, -8000, 560), Vector(-2500, 300, 560) },       -- nord-sud, entre parking et hopital
        },
        Modele = "models/sunseteasy_saisons/traineau.mdl",
        Son = "sunseteasy_saisons/grelots_v2.wav",
    },

    -- Feux d'artifice (heure francaise) : { mois, jour, heure, minute, avis = 5 min avant }
    Feux = {
        Actif = true,
        Seances = {
            { 12, 31, 21, 0, avis = { 12, 31, 20, 55 } },
            { 12, 31, 22, 0, avis = { 12, 31, 21, 55 } },
            { 12, 31, 23, 0, avis = { 12, 31, 22, 55 } },
            { 1, 1, 0, 0, avis = { 12, 31, 23, 55 }, finale = true },
        },
        Duree = 150,          -- secondes par seance (la finale : +50 %)
        Etincelles = { [1] = 40, [2] = 80 },
        -- chacun voit le pas de tir le plus proche. Rien au-dessus du ciel de la carte (1792 au centre,
        -- 2816 au nord) : au-dela les particules ne s'affichent pas
        Sites = {
            { pos = Vector(-3400, -5800, 760), haut = { 400, 720 } },
            { pos = Vector(-1000, 5200, 1100), haut = { 500, 1200 } },
            { pos = Vector(8700, 3300, 1650), haut = { 400, 800 } },
        },
        Annonce = 12,         -- secondes entre l'annonce et la premiere fusee (la nuit tombe)
        AvisDelai = 300,      -- l'avis tombe 5 min avant (compte a rebours a l'ecran)
        ChanceForme = 0.22,   -- part des explosions qui dessinent une forme (cl_feux_formes.lua)
        TailleForme = 3.4,    -- unites par point de forme
        -- BONNE ANNEE 2027 geant, a la fin de la finale (forme "bonne_annee")
        BonneAnnee = { Taille = 9, Duree = 16, Depart = 0.94, Particule = 44 },
    },

    -- Crepuscule pendant les feux d'artifice : fondu sur Fondu secondes, tout est calcule cote client
    Crepuscule = {
        Fondu = 8,
        Ciel = Vector(0.14, 0.13, 0.27),
        Brouillard = { debut = 300, fin = 6500, densite = 0.65, couleur = { 34, 38, 66 } },
        Filtre = {
            ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.02,
            ["$pp_colour_brightness"] = -0.02, ["$pp_colour_contrast"] = 0.62, ["$pp_colour_colour"] = 0.8,
            ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.06,
        },
    },

    -- Marche de Noel : carillon doux autour de ce point, chocolat chaud au stand
    Marche = {
        Pos = Vector(-6000, -5660, 8),
        RayonSon = 1100,
        Volume = 0.6,
        Son = "sunseteasy_saisons/carillon.wav",
        Stand = { pos = Vector(-6000, -5930, 8), ang = Angle(0, 90, 0) },
        Prix = 100,           -- argent DarkRP
        Soin = 15,            -- points de vie rendus par chocolat
        Delai = 60,           -- secondes entre deux chocolats pour un joueur
        -- Chalets du marche (les "chalet_marche" a moins de RayonStands de Pos, dans l'ordre de la carte) : un stand
        -- chacun, avec un vendeur derriere le comptoir. Les plats s'achetent avec E, s'affichent en bas a droite de
        -- l'ecran et se mangent au clic gauche (Bouchees fois, Soin reparti sur les bouchees).
        RayonStands = 900,
        Bouchees = 3,
        DelaiBouchee = 1.2,
        Stands = {
            { id = "fondue", nom = "La Fondue Savoyarde", plat = "Fondue au fromage", modele = "models/sunseteasy_saisons/plat_fondue.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/male_07.mdl" },
            { id = "raclette", nom = "Chez Raclette", plat = "Raclette et pommes de terre", modele = "models/sunseteasy_saisons/plat_raclette.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/female_02.mdl" },
            { id = "meule", nom = "Pates dans la Meule", plat = "Pates dans la meule", modele = "models/sunseteasy_saisons/plat_meule.mdl",
              prix = 200, soin = 35, vendeur = "models/player/group01/male_02.mdl" },
            { id = "tartiflette", nom = "La Tartiflette", plat = "Tartiflette gratinee", modele = "models/sunseteasy_saisons/plat_tartiflette.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/female_04.mdl" },
            { id = "crepes", nom = "Crepes & Gaufres", plat = "Crepe au chocolat", modele = "models/sunseteasy_saisons/plat_crepes.mdl",
              prix = 80, soin = 15, vendeur = "models/player/group01/female_01.mdl" },
            { id = "marrons", nom = "Marrons Chauds", plat = "Cornet de marrons chauds", modele = "models/sunseteasy_saisons/plat_marrons.mdl",
              prix = 60, soin = 10, vendeur = "models/player/group01/male_09.mdl" },
            -- stands rigolos : rien a acheter, E fait parler le vendeur
            { id = "pulls", nom = "Les Pulls Moches de Mamie", modele = "models/sunseteasy_saisons/stand_pulls.mdl", sousTitre = "Essayage gratuit !",
              vendeur = "models/player/group01/female_06.mdl", repliques = {
                "Celui-la a un renne qui clignote, il est fait pour toi.",
                "Tricote main ! Enfin... tricote pied, Mamie avait les mains prises.",
                "Taille unique : trop grand pour tout le monde.",
                "Garanti 100 % gratte-gratte.",
                "Le vert caca d'oie, c'est la couleur de l'annee, crois-moi.",
              } },
            { id = "lettres", nom = "Bureau des Lettres au Pere Noel", modele = "models/sunseteasy_saisons/stand_lettres.mdl", sousTitre = "Depose ta lettre ici",
              vendeur = "models/player/group01/male_03.mdl", repliques = {
                "Lettre bien recue ! Le Pere Noel la lira entre deux cheminees.",
                "Une Lamborghini ? Je note... mais t'as ete sage cette annee ?",
                "Ta lettre part par traineau express, livraison le 25 au matin.",
                "Desole, les poneys sont en rupture de stock depuis 1987.",
                "Le Pere Noel a vu ton casier judiciaire. On va voir ce qu'on peut faire.",
              } },
        },
    },

    Bonnet = {
        Modele = "models/sunseteasy_saisons/bonnet.mdl",
        Haut = 3.2, Arriere = 3.4, Echelle = 1,    -- repere de l'attachement "eyes"
    },
}

-- Patinoire (toute la saison d'hiver), grand parking au sud de la rue de la mairie. Les cotes de la glace viennent du modele
-- (build_patinoire.py). Personne n'y entre sans passer par la borne : mur invisible cote code.
C.Patinoire = {
    Actif = true,
    Pos = Vector(-5085, -7525, 0),
    Ang = Angle(0, 180, 0),   -- arche et borne cote rue (nord)
    Modele = "models/sunseteasy_saisons/patinoire_v2.mdl",
    DemiX = 320, DemiY = 380, Rayon = 110,   -- glace : rectangle a coins arrondis
    Glace = 5,                -- hauteur du dessus de la glace
    Bande = 26,               -- un joueur a pied reste a cette distance de la glace
    MurHauteur = 700,         -- au-dessus, plus de mur invisible
    Borne = { modele = "models/sunseteasy_saisons/borne_patinoire.mdl", pos = Vector(-5085, -7109, 0), ang = Angle(0, 90, 0) },
    Entree = Vector(-5085, -7185, 5),
    Sortie = Vector(-5205, -7085, 2),
    Max = 24,                 -- patineurs en meme temps
    DureeMax = 900,           -- secondes sur la glace, ensuite on est raccompagne dehors
    Accel = 340,              -- u/s2
    VitesseMax = 260,
    VitesseSprint = 340,
    Glisse = 0.42,            -- ralentissement naturel par seconde
    Frein = 3.5,              -- ralentissement en s'accroupissant
    Rebond = 0.45,            -- vitesse gardee contre les bandes
    Patin = {
        Modele = "models/sunseteasy_saisons/patin.mdl",
        -- repere de l'os du pied (lu dans m_anm.mdl) : la lame vers le bas, la pointe vers l'avant
        Pos = Vector(-2.2, -3.3, 0),
        AngG = Angle(10.4, -33.5, 89.8), AngD = Angle(-9.5, -33.4, 89.8),
    },
    Son = "sunseteasy_saisons/patin_glisse.wav",
}

-- Grande roue (toute la saison d'hiver), parking de l'hopital. Rien de solide ne bouge : la rotation est
-- une formule du temps, calculee a l'identique par le serveur et les clients (aucun reseau).
C.Roue = {
    Actif = true,
    Pos = Vector(-1700, -5760, 0),
    Yaw = 180,                -- +X du modele (cote plateforme) vers l'ouest, la rue
    Axe = 470,                -- hauteur de l'axe
    Rayon = 380,              -- jante : pivots des nacelles
    Nacelles = 16,
    Tour = 160,               -- secondes par tour
    Distance = 9000,          -- rien n'est dessine au-dela
    ModeleBase = "models/sunseteasy_saisons/grande_roue_base.mdl",
    ModeleRotor = "models/sunseteasy_saisons/grande_roue_rotor.mdl",
    ModeleNacelle = "models/sunseteasy_saisons/grande_roue_nacelle.mdl",
    Skins = 4,
    Portee = 260,             -- on monte en visant une nacelle a moins de cette distance
    RayonNacelle = 50,
    CentreNacelle = 42,       -- centre de la nacelle sous son pivot
    Sieges = {                -- par rapport au pivot, repere de la roue
        Vector(24, 16, -58), Vector(24, -16, -58), Vector(-24, 16, -58), Vector(-24, -16, -58),
    },
    Sortie = Vector(-1830, -5760, 22),
}

-- Course de luge (toute la saison d'hiver), sur le flanc de la montagne des Hauteurs : descente libre, 10
-- portes de slalom. Une porte ratee coute Penalite secondes. Le sol est suivi par une trace (relief de la carte).
C.Luge = {
    Actif = true,
    Stand = {
        Borne = { modele = "models/sunseteasy_saisons/borne_luge.mdl", x = 6679, y = -2700, yaw = 90 },
        Chalet = { modele = "models/sunseteasy_saisons/chalet_marche.mdl", x = 6530, y = -2760, yaw = 90 },
    },
    Modele = "models/sunseteasy_saisons/luge.mdl",
    Porte = "models/sunseteasy_saisons/porte_luge.mdl",
    Arche = "models/sunseteasy_saisons/arche_luge.mdl",
    Depart = Vector(6720, -2880, 1520),
    Arrivee = Vector(9400, -5950, 600),
    Retour = Vector(6740, -2690, 1525),
    Portes = {                -- x, y dans l'ordre de la descente ; hauteur lue au sol
        { 7122, -3021 }, { 7099, -3533 }, { 7533, -3646 }, { 7556, -4117 }, { 8088, -4144 },
        { 8091, -4634 }, { 8520, -4751 }, { 8516, -5246 }, { 9047, -5275 }, { 9076, -5741 },
    },
    Largeur = 130,            -- demi-largeur d'une porte
    Couloir = 700,            -- on ne s'ecarte pas plus de l'axe de la piste
    Compte = 3,               -- secondes de compte a rebours
    Penalite = 2,             -- secondes par porte ratee
    Max = 12,
    DureeMax = 120,
    Gravite = 520,            -- poussee de la pente
    Glisse = 0.3,             -- ralentissement naturel par seconde
    Frein = 2.2,              -- touche arriere
    Poussee = 260,            -- touche avant, a l'arret seulement
    VitessePoussee = 160,
    Virage = 95,              -- degres par seconde
    VitesseMax = 620,
    Siege = 16,               -- origine du joueur au-dessus du sol
    Camera = {                -- vue de 3e personne, automatique sur la luge
        Distance = 130,
        Hauteur = 25,
        Inclinaison = 16,     -- degres vers le bas quand la luge avance
        Suivi = 5,            -- vitesse a laquelle la vue se recale derriere la luge
    },
    Classement = 5,           -- lignes affichees par !luge
}

-- Coin photo de Noel : lettres geantes dos au trottoir dans l'angle sud-est du parking de la mairie, tournees
-- vers le parking ; Pere Noel a droite de la grande roue
C.Photo = {
    Actif = true,
    Lettres = { modele = "models/sunseteasy_saisons/lettres_noel.mdl", pos = Vector(-2935, -6441, 0), ang = Angle(0, 90, 0) },
    PereNoel = {
        modele = "models/sunseteasy_saisons/pere_noel.mdl",
        pos = Vector(-1820, -6140, 0), ang = Angle(0, 170, 0),
        Genoux = Vector(27, 13, 44), GenouxYaw = 20,   -- place du joueur, repere du modele
        Sortie = Vector(130, 0, 2),
        Duree = 9,            -- secondes sur les genoux
        Delai = 5,            -- avant de pouvoir y retourner
        Sons = { "sunseteasy_saisons/hoho_v2.wav", "sunseteasy_saisons/joyeux_noel_v2.wav" },
    },
}

-- Guirlandes lumineuses (periode noel) : posees a l'outil + entre les lampadaires du centre-ville
C.Guirlandes = {
    Distance = 3500,          -- rien n'est dessine au-dela
    Zone = 1536,              -- taille des blocs prepares
    Pas = 36,                 -- ecart entre deux ampoules
    Fleche = 42,              -- creux du fil au milieu
    TailleAmpoule = 3.2,
    HauteurLampadaire = 150,
    EcartLampadaires = { 400, 1500 },
    LongueurMax = 2000,       -- longueur maxi d'une guirlande posee a l'outil
    Couleurs = { { 255, 60, 60 }, { 70, 230, 110 }, { 255, 215, 80 }, { 90, 150, 255 } },
}

-- Spawn : un seul modele pose en permaprop, le serveur lui donne celui de la saison en cours
-- (memes coordonnees et meme collision pour les trois).
C.Spawn = {
    Base = "models/props/sunset/spawn7",   -- reconnait spawn7.mdl et ses variantes
    Defaut = "models/props/sunset/spawn7.mdl",
    automne = "models/props/sunset/spawn7_automne_v3.mdl",
    hiver = "models/sunseteasy_saisons/spawn7_hiver.mdl",
}

-- Tombes nominatives (objet "tombe_nom") : un seul modele, le nom est ecrit en jeu.
-- Chaque tombe prend le nom suivant de la liste, dans l'ordre (tout le monde voit les memes),
-- sauf si un nom a ete tape dans l'outil au moment de la pose. Liste a modifier librement.
C.Tombes = {
    Noms = {
        "Maxime MkProd", "Abdel Pomme", "Thomas Provart", "Mathilde", "Melrose Prince", "Steve Fenrys",
        "Antoine Sky", "Frank Suze", "Antoine Manhart", "Bruno", "Czar", "Derek Hale", "Jean Chaine",
        "Lucas Leroy", "Seigneur Moretti", "Zeno Fenrys",
    },
    -- petite ligne sous le nom (tiree au hasard, fixe par tombe) ; vider la liste pour n'avoir que le nom
    Epitaphes = {
        "Repose en paix",
        "Parti trop tôt",
        "Toujours dans nos cœurs",
        "Victime d'un freekill",
        "Mort d'un freekill",
        "Mort en no fear",
        "AFK pour l'éternité",
        "Déco en pleine prise d'otage",
        "Parti sans payer ses impôts",
        "A voulu négocier avec la police",
        "A joué au héros pendant un braquage",
        "Braquage raté",
        "N'a jamais remboursé la mafia",
        "Carjacking qui a mal tourné",
        "Tombé en panne d'essence",
        "Il avait oublié son permis",
    },
    Annee = "2026",
    Distance = 900,           -- distance d'affichage du texte
}

-- Chasse aux cadeaux (periode noel uniquement) : meme fonctionnement que les citrouilles, en argent.
-- Objectif : trouves tous les cadeaux, le joueur s'arrete la et gagne le bonnet de Noel.
C.ChasseNoel = {
    Actif = true,
    Classe = "sunseteasy_cadeau_chasse",
    Nom = "cadeau", Pluriel = "cadeaux", Tag = "Noël", Commandes = { "!cadeaux", "/cadeaux", "!cadeau" },
    Nombre = 50,
    Suncoins = 0,
    MaxSuncoins = 0,
    Argent = 5000,
    Objectif = 100,           -- cadeaux a trouver pour avoir le bonnet (500 000 au total)
    MaxParJour = 0,
    Reapparition = { 300, 300 },
    MemeEndroit = 1800,
    EcartMin = 900,
    LoinDuTrouveur = 1500,
    Annonce = 900,
    Delai = 1.5,
}

-- Chasse aux citrouilles (periode halloween uniquement)
C.Chasse = {
    Actif = true,
    Classe = "sunseteasy_citrouille_chasse",
    Nom = "citrouille", Pluriel = "citrouilles", Tag = "Halloween", Commandes = { "!citrouilles", "/citrouilles", "!citrouille" },
    Nombre = 50,              -- citrouilles cachees en meme temps sur la carte (parmi ~830 cachettes)
    Suncoins = 1,             -- par citrouille (credit atomique dans sbuy_coins)
    MaxSuncoins = 500,        -- plafond par joueur pour tout Halloween (remis a zero chaque annee)
    Argent = 0,               -- argent DarkRP en plus par citrouille (0 = aucun)
    MaxParJour = 0,           -- limite de citrouilles par joueur et par jour (0 = pas de limite)
    Reapparition = { 300, 300 },     -- une citrouille trouvee reapparait ailleurs 5 min plus tard
    MemeEndroit = 1800,       -- une cachette ou une citrouille vient d'etre trouvee reste vide 30 min
    EcartMin = 900,           -- distance mini entre deux citrouilles cachees (~17 m)
    LoinDuTrouveur = 1500,    -- la suivante n'apparait pas a cote de celui qui vient de trouver
    Annonce = 900,            -- rappel dans le chat toutes les 15 min
    Delai = 1.5,              -- anti-spam de la touche E
}

-- ---------------------------------------------------------------------------
-- Decorations
-- ---------------------------------------------------------------------------
C.Deco = {
    -- SUNSET PERF 24/09/2026 : 2500 (etait 5000) : chaque decoration est un modele client dessine a part
    Rayon = 2500,             -- distance d'affichage des decorations non solides (cote client)
    Auto = true,              -- gerbes de mais aux lampadaires / citrouilles pres des bancs du centre-ville
    Fichier = "sunseteasy_automn/deco_%s.json",   -- %s = nom de la carte (dossier data/)
}

