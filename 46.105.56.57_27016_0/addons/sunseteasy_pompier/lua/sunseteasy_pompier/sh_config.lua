-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/sh_config.lua
--[[
    SunsetEasyRP - Pompiers
    Configuration (partagee client / serveur)

    Les valeurs d'intensite vont de 0 (eteint) a 100 (brasier).
    Distances en unites Source (1 unite ~ 1,9 cm).
]]--

SunsetPompier = SunsetPompier or {}
local C = {}
SunsetPompier.Config = C

-- ---------------------------------------------------------------------------
-- Feu (serveur)
-- ---------------------------------------------------------------------------
C.MaxFires = 150            -- plafond dur de foyers sur toute la map
C.MaxPerIncident = 25       -- foyers simultanes max pour un meme incendie (depart + propagation)
C.FuelPerIncident = 45      -- foyers crees au total par propagation : au-dela l'incendie n'a plus de combustible
C.TickRate = 0.25           -- frequence de la simulation du feu (secondes)

C.StartIntensity = 35       -- intensite d'un foyer allume a l'allume-feu (clic gauche)
C.BigIntensity = 75         -- intensite des foyers d'un gros incendie (clic droit)
C.GrowthPerSec = 2.5        -- un foyer non arrose grandit de 2,5 points par seconde
C.WetDelay = 1.2            -- secondes sans croissance apres avoir ete arrose

-- Un incendie (normal ou mega-feu) que personne n'a eteint au bout de 20 min
-- s'eteint tout seul (en quelques secondes, sans prime)
C.IncidentMaxLifetime = 20 * 60

-- Propagation (plafonnee par MaxPerIncident / FuelPerIncident / MaxFires)
C.Spread = true
C.SpreadMinIntensity = 60   -- seuls les foyers bien installes se propagent
C.SpreadInterval = { 6, 12 } -- delai aleatoire entre deux tentatives, par foyer
C.SpreadDistance = { 45, 95 }
C.MinFireSpacing = 40       -- distance minimale entre deux foyers

-- Aucun pompier en service (les pompiers AFK ne comptent pas) : un incendie s'eteint tout
-- seul passe ce delai, en secondes depuis son depart (Molotov du pyromane compris)
C.FirefighterTeams = { "TEAM_POMPIER", "TEAM_CHEFPOMPIER" }   -- noms des globales DarkRP, resolues a la lecture
C.NoFirefighterLifetime = 60
C.NoFirefighterBurnOut = 50  -- points d'intensite perdus par seconde une fois le delai passe (2 s max)

-- Ce que l'eau et le feu laissent derriere eux (empeche un foyer eteint de
-- se rallumer aussitot par propagation, comme en vrai)
C.CoolDuration = 25         -- un foyer arrose reste refroidi : croissance x0,3 et aucune propagation
C.CoolGrowth = 0.3
C.WetDuration = 60          -- zone arrosee / foyer eteint : le feu ne peut pas s'y propager
C.WetRadius = 70
C.BurntDuration = 300       -- zone deja brulee : plus de combustible pendant 5 min
C.BurntRadius = 45

-- Chance de propagation selon la surface touchee (MAT_*), 0 = ne prend jamais.
-- Les noms sont resolus en valeurs d'enum (une enum absente est ignoree).
local tFlammability = {
    MAT_WOOD = 1.0, MAT_FOLIAGE = 1.0, MAT_GRASS = 0.9, MAT_PLASTIC = 0.8,
    MAT_DIRT = 0.55, MAT_SAND = 0.3, MAT_CONCRETE = 0.35, MAT_TILE = 0.35,
    MAT_COMPUTER = 0.6, MAT_VENT = 0.4, MAT_METAL = 0.2, MAT_GLASS = 0.1,
    MAT_SNOW = 0.0, MAT_SLOSH = 0.0,
}
C.Flammability = {}
for sEnum, fChance in pairs(tFlammability) do
    if _G[sEnum] then C.Flammability[_G[sEnum]] = fChance end
end
C.DefaultFlammability = 0.5

-- Taille d'un foyer selon son intensite (rayon au sol et hauteur des flammes)
C.RadiusMin, C.RadiusMax = 22, 58
C.HeightMin, C.HeightMax = 35, 125

-- Brulures : proportionnelles a la proximite. Plein effet au coeur du foyer, puis
-- decroissance jusqu'a HeatRange fois le rayon des flammes (chaleur rayonnante).
C.Damage = true
C.DamageInterval = 0.5
C.DamagePerSec = 16         -- a intensite 100, au coeur du foyer
C.HeatRange = 2.4           -- portee de la chaleur, en multiple du rayon du foyer
C.HeatFalloff = 2           -- 1 = lineaire, 2 = chute rapide en s'eloignant
-- Multiplicateur de degats par metier (nom de la globale DarkRP, resolue a la lecture)
C.DamageTeams = {
    TEAM_POMPIER = 0.2,     -- tenue de feu : 5 fois moins de degats
    TEAM_CHEFPOMPIER = 0.2,
}

-- ---------------------------------------------------------------------------
-- Eau (lance)
-- ---------------------------------------------------------------------------
C.NozzleTick = 0.15         -- frequence du calcul serveur du jet (secondes)
-- Jet diffuse (seul mode de la lance) : ~6 m de portee, large, protege du rayonnement.
-- rate = points d'intensite retires par seconde a un foyer arrose (20 : un foyer a 100 tombe
-- en 5 s ; 30 avant le 24/09/2026, extinction 50 % plus lente voulue par le user)
C.Jet = { speed = 900, gravity = 520, drag = 1.5, dt = 0.05, steps = 16,
          radius = 55, impact = 120, rate = 20, cone = 0.35 }
C.ExtinguishEntities = true -- eteint aussi les props / joueurs en feu touches par l'eau
-- La lance ne s'ouvre que si un foyer est a moins de cette distance du porteur
C.NozzleFireRange = 900

-- ---------------------------------------------------------------------------
-- Alertes des pompiers (GPS a l'ecran)
-- ---------------------------------------------------------------------------
C.Alert = true
C.AlertHideDistance = 500   -- le repere disparait une fois arrive sur place
C.AlertSound = "ambient/alarms/warningbell1.wav"

-- Couleurs du HUD (charte Sunset, comme le HUD du PPA : bleu nuit + degrade orange/rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rouge = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

-- ---------------------------------------------------------------------------
-- Departs de feu automatiques
-- ---------------------------------------------------------------------------
C.PrinterFire = true        -- imprimante (Elegant Printers) qui explose
C.PrinterIntensity = 60
C.PrinterExtraFires = 2
C.VehicleFire = true        -- vehicule SVMod qui prend feu (0 PV)
C.VehicleIntensity = 80
C.VehicleExtraFires = 3

-- ---------------------------------------------------------------------------
-- Points de la carte (poses a l'outil "Pompiers : points de la carte")
-- ---------------------------------------------------------------------------
-- Rangs qui peuvent poser / retirer les points (enregistres pour la carte)
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }
C.PointsFile = "sunseteasy_pompier/points_%s.json"   -- dans data/, %s = nom de la carte

-- Types de depart de feu : cause affichee, intensite, foyers autour, rayon de l'essaimage
C.DepartTypes = {
    { id = "poubelle",      nom = "Feu de poubelle",               intensite = 45, extra = { 0, 1 }, rayon = 60 },
    { id = "court_circuit", nom = "Court-circuit dans un bâtiment", intensite = 60, extra = { 1, 2 }, rayon = 80 },
    { id = "broussailles",  nom = "Feu de broussailles",           intensite = 55, extra = { 3, 4 }, rayon = 150 },
}

-- Types de point de ronde : chaque point fait apparaitre son objet (modeles de l'addon).
-- mur = true : se pose sur un mur (on vise le mur, a hauteur voulue) ; sinon au sol.
C.RondeTypes = {
    { id = "extincteur", nom = "Extincteur",       mur = true,  modele = "models/sunseteasy_pompier/ronde/extincteur.mdl" },
    { id = "borne",      nom = "Borne d'incendie", mur = false, modele = "models/sunseteasy_pompier/ronde/borne_incendie.mdl" },
    { id = "issue",      nom = "Issue de secours", mur = true,  modele = "models/sunseteasy_pompier/ronde/baes.mdl" },
    { id = "alarme",     nom = "Alarme incendie",  mur = true,  modele = "models/sunseteasy_pompier/ronde/alarme.mdl" },
}

-- ---------------------------------------------------------------------------
-- Departs de feu aleatoires : UNIQUEMENT quand des pompiers sont en service
-- (les pompiers AFK ne comptent pas)
-- ---------------------------------------------------------------------------
C.Aleatoire = {
    Actif = true,
    PremierDelai = { 60, 60 },          -- apres la prise de service du premier pompier (1 min)
    -- delai entre deux departs selon le nombre de pompiers en service (1, 2, 3, 4 et plus) :
    -- une seule valeur = le meme rythme quel que soit le nombre ({ min, max } en secondes)
    Intervalle = { { 300, 300 } },      -- toutes les 5 min
    -- a l'heure d'un depart, si un feu (quel qu'il soit) brule deja, ce depart est saute :
    -- le suivant est a l'heure suivante (5 min plus tard)
    SiFeuEnCours = "sauter",
    DistanceMin = 1000,                 -- evite un point juste a cote d'un pompier (si possible)
}

-- Mega-feux : une zone / un batiment entier, seulement avec beaucoup de pompiers
C.Mega = {
    Actif = true,
    MinPompiers = 5,                    -- "plus de 4 pompiers"
    PremierDelai = { 900, 900 },        -- 15 min une fois le nombre de pompiers atteint
    Intervalle = { 900, 900 },          -- puis toutes les 15 min (saute si un mega-feu brule encore)
    Foyers = 22,                        -- foyers allumes d'un coup dans la zone
    MaxFoyers = 40,                     -- plafond de l'incendie (au lieu de MaxPerIncident)
    Combustible = 60,                   -- propagation possible (au lieu de FuelPerIncident)
    Intensite = { 65, 90 },
    Hauteur = 350,                      -- hauteur par defaut d'une zone posee a l'outil
}

-- ---------------------------------------------------------------------------
-- Primes d'intervention (payees a la fin d'un incendie eteint)
-- ---------------------------------------------------------------------------
C.Prime = {
    Actif = true,
    -- incendie normal : entre Participation (minimum) et Plafond (maximum)
    Participation = 2000,               -- des qu'on a eteint au moins un foyer
    ParFoyer = 100,                     -- par foyer eteint soi-meme
    RapideDelai = 180,                  -- incendie eteint en moins de 3 min...
    BonusRapide = 0.5,                  -- ...= +50 %
    Plafond = 4000,                     -- par pompier et par incendie
    Mega = 20000,                       -- mega-feu : prime fixe pour chaque pompier qui a participe
    Exercice = false,                   -- feux de l'allume-feu du staff : pas de prime
}

-- ---------------------------------------------------------------------------
-- Rondes de prevention (!ronde) : controler des points de la carte avec E
-- ---------------------------------------------------------------------------
C.Ronde = {
    Actif = true,
    Points = 4,                         -- points a controler par ronde
    MinPoints = 2,                      -- points poses necessaires pour lancer une ronde
    Duree = 900,                        -- 15 min pour la finir
    DureeControle = 3,                  -- secondes de controle sur place
    Distance = 130,                     -- distance max pour controler un point
    Total = 5000,                       -- paie d'une ronde complete
    PartBonus = 0.2,                    -- part du total versee seulement si la ronde est complete
                                        -- (le reste est reparti entre les points controles)
    Delai = 60,                         -- attente entre deux rondes
}

-- ---------------------------------------------------------------------------
-- Camion de pompiers TDM : livree Sunset EasyRP appliquee a l'apparition (sv_camion.lua).
-- Mettre Actif = false pour garder la livree d'origine.
-- Modeles : _v2 = celui du pack "Sunset EasyRP - Content V2" (workshop 3807772533), tables
-- de LOD reparees le 02/10/2026 (l'original du workshop TDM 847159359 est invisible en
-- detail des modeles moyen/bas, r_rootlod 1 ou 2).
-- ---------------------------------------------------------------------------
C.Camion = {
    Actif = true,
    Modeles = {
        ["models/tdmcars/trucks/scania_firetruck_v2.mdl"] = true,
        ["models/tdmcars/trucks/scania_firetruck.mdl"] = true,
    },
    MateriauOrigine = "models/tdmcars/scania_firetruck/skin",
    Livree = "models/sunseteasy_pompier/camion/skin_sunset",
}

-- ---------------------------------------------------------------------------
-- Cocktail Molotov
-- ---------------------------------------------------------------------------
C.Molotov = {
    ThrowForce = 1000,      -- vitesse de lancer
    BreakSpeed = 90,        -- vitesse d'impact minimale pour briser la bouteille
    Intensity = 65,         -- intensite du foyer central
    ExtraFires = { 3, 5 },  -- foyers autour (essence repandue)
    Spill = 110,            -- rayon de la flaque
    FuseTime = 8,           -- se brise d'elle-meme si elle ne touche rien assez fort
}

-- Metier Pyromane (TEAM_PYROMANE, darkrpmodification/jobs.lua) : son cocktail
-- (weapon_sunseteasy_pyromane) ne s'epuise pas mais ne se relance qu'une fois toutes les
-- Delai secondes. Le delai suit le joueur (SteamID) : mourir, changer de metier ou se
-- reconnecter ne le remet pas a zero (seul un redemarrage du serveur le fait).
C.Pyromane = {
    Delai = 10 * 60,
}

-- ---------------------------------------------------------------------------
-- Affichage (client)
-- ---------------------------------------------------------------------------
C.FireDrawDistance = 7000   -- au-dela, rien n'est dessine
C.SmokeDrawDistance = 9000  -- la colonne de fumee se voit de plus loin que les flammes
C.StreamDrawDistance = 3500 -- jet des autres joueurs
C.HoseDrawDistance = 1500
C.MaxLights = 3             -- lumieres dynamiques simultanees (les plus proches)
C.MaxSounds = 4             -- foyers entendus simultanement (les plus proches)
C.HoseGroundLength = 40     -- longueur du tuyau qui traine au sol (unites)
C.ParticleBudget = 900      -- particules de flammes emises par seconde au maximum, tous foyers confondus
C.SmokeBudget = 150         -- idem pour la fumee (grosses particules translucides : les plus couteuses)
C.DrawHose = true

-- ---------------------------------------------------------------------------
-- Allume-feu de test : reserve au staff
-- ---------------------------------------------------------------------------
C.FireStarterRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
}
C.FireStarterRange = 600

-- !stopfeu (eteindre tous les feux de la carte) : tout le staff, moderation comprise
C.StopFeuRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
    ["chefmodo"] = true, ["supermodo"] = true, ["modosnr"] = true,
    ["modo"] = true, ["modojnr"] = true, ["modostg"] = true,
}

-- ---------------------------------------------------------------------------
-- Contenu a envoyer aux clients (modele, textures). Mettre a false si le
-- contenu est publie sur le workshop.
-- ---------------------------------------------------------------------------
C.SendResources = true

C.Debug = false

