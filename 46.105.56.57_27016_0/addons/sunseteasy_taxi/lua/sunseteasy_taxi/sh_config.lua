-- oink.industries
-- lua source: addons/sunseteasy_taxi/lua/sunseteasy_taxi/sh_config.lua
--[[
    SunsetEasyRP - Taxi
    Configuration (partagee client / serveur)

    Distances en unites Source (1 unite ~ 1,9 cm), delais en secondes.
]]--

SunsetTaxi = SunsetTaxi or {}
local C = {}
SunsetTaxi.Config = C

-- Metiers qui recoivent des courses (noms des globales DarkRP, resolues a la lecture)
C.Metiers = { "TEAM_TAXI" }

-- ---------------------------------------------------------------------------
-- Courses
-- ---------------------------------------------------------------------------
C.Paie = 5000                   -- par course terminee (avec 5 etoiles, voir C.Note)

-- Note du client : il monte avec 5 etoiles, chaque accident pendant la course lui en
-- retire une, et la prime depend des etoiles qui restent a l'arrivee.
-- Accident = la voiture percute quelque chose (mur, voiture, poteau, pieton...) a plus de
-- ChocMin unites/s dans la direction du choc (~15 km/h) ; se faire percuter a l'arret ne compte pas.
C.Note = {
    Actif = true,
    Etoiles = 5,
    ParAccident = 1,            -- etoiles perdues par accident
    -- part de la prime selon les etoiles restantes (-20 % par etoile perdue)
    Prime = { [5] = 1, [4] = 0.8, [3] = 0.6, [2] = 0.4, [1] = 0.2, [0] = 0 },
    ChocMin = 220,
    Intervalle = 2,             -- un meme accident ne compte qu'une fois (secondes entre deux)
    DescendAZero = true,        -- plus aucune etoile : le client descend sans payer
}

C.DelaiPremierClient = 10       -- apres la prise du metier
C.DelaiEntreCourses = 15        -- apres une course terminee
C.DelaiEchec = 30               -- apres une course ratee (client parti, vehicule perdu, mort...)
C.DelaiAnnulation = 60          -- apres !annulercourse (evite de "relancer" un client jusqu'a en avoir un pratique)

C.DelaiPrise = 8 * 60           -- le client attend 8 min, puis appelle un autre taxi
C.DelaiCourse = 8 * 60          -- temps pour l'amener a destination une fois a bord
C.DelaiEmbarquement = 12        -- s'il n'arrive pas a la portiere (obstacle), il monte quand meme

-- Le client est choisi entre DistancePrise[1] et [2] du chauffeur (si un point s'y trouve)
C.DistancePrise = { 600, 9000 }
-- Distance minimale entre le depart et l'arrivee ; [2] = maximale (0 = pas de maximum)
C.DistanceCourse = { 3500, 0 }

C.RayonPrise = 400              -- s'arreter a moins de 400 unites (~7,5 m) du client
C.RayonArrivee = 450            -- zone d'arrivee autour du point de destination (~8,5 m)
C.VitesseArret = 150            -- en dessous de ~10 km/h, la voiture est consideree a l'arret

-- Vehicule : le client ne monte que dans la Peugeot 406 Taxi (false = n'importe quelle voiture).
-- Reconnue par sa classe de vehicule (posee par le Marketplace / RCD / les voitures de gang),
-- ou par son modele si un spawner ne pose pas la classe.
C.TaxiSeulement = true
C.NomTaxi = "Peugeot 406 Taxi"
C.VehiculesTaxi = { ["crsk_peugeot_406_taxi"] = true }
C.ModelesTaxi = { ["models/crsk_autos/peugeot/406_taxi.mdl"] = true }

-- ---------------------------------------------------------------------------
-- Client (PNJ)
-- ---------------------------------------------------------------------------
C.VitesseMarche = 85            -- unites/s
-- Assis dans la voiture : meme animation que les passagers SVMod, posee sur
-- l'attache "vehicle_feet_passenger0" du siege (decalage en plus si besoin)
C.SequenceAssis = "sit_rollercoaster"
C.DecalageAssis = Vector(0, 0, 0)
C.SonPortiere = "doors/door_metal_thin_close2.wav"

-- Modeles des clients : { modele, "h" ou "f" } (pour le prenom)
C.Clients = {
    { "models/player/group01/male_01.mdl", "h" }, { "models/player/group01/male_02.mdl", "h" },
    { "models/player/group01/male_03.mdl", "h" }, { "models/player/group01/male_04.mdl", "h" },
    { "models/player/group01/male_05.mdl", "h" }, { "models/player/group01/male_06.mdl", "h" },
    { "models/player/group01/male_07.mdl", "h" }, { "models/player/group01/male_08.mdl", "h" },
    { "models/player/group01/male_09.mdl", "h" }, { "models/player/group02/male_02.mdl", "h" },
    { "models/player/group02/male_04.mdl", "h" }, { "models/player/group02/male_06.mdl", "h" },
    { "models/player/group02/male_08.mdl", "h" }, { "models/player/magnusson.mdl", "h" },
    { "models/player/breen.mdl", "h" }, { "models/player/odessa.mdl", "h" },
    { "models/player/group01/female_01.mdl", "f" }, { "models/player/group01/female_02.mdl", "f" },
    { "models/player/group01/female_03.mdl", "f" }, { "models/player/group01/female_04.mdl", "f" },
    { "models/player/group01/female_05.mdl", "f" }, { "models/player/group01/female_06.mdl", "f" },
    { "models/player/mossman.mdl", "f" }, { "models/player/alyx.mdl", "f" },
}

C.PrenomsH = { "Julien", "Thomas", "Nicolas", "Kevin", "Mehdi", "Lucas", "Hugo", "Antoine", "Karim", "Maxime",
    "Bruno", "Patrick", "Sofiane", "Yann", "Romain", "Gérard", "Enzo", "Théo", "Samir", "Alexandre" }
C.PrenomsF = { "Julie", "Sarah", "Camille", "Léa", "Inès", "Manon", "Chloé", "Nadia", "Emma", "Sophie",
    "Laura", "Yasmine", "Clara", "Élodie", "Martine", "Jade", "Océane", "Amandine", "Lina", "Pauline" }
C.Noms = { "Martin", "Bernard", "Dubois", "Moreau", "Laurent", "Girard", "Roux", "Fournier", "Morel", "Garnier",
    "Benali", "Lefebvre", "Mercier", "Blanc", "Guerin", "Muller", "Fontaine", "Chevalier", "Robin", "Masson" }

-- Ce que dit le client en montant (%s = destination) et en descendant
C.Phrases = {
    "Bonjour ! Direction %s, s'il vous plaît.",
    "Bonsoir. %s, s'il vous plaît.",
    "Direction %s, et vite, je suis en retard !",
    "Salut ! Vous pouvez m'emmener vers %s ?",
    "Je dois aller vers %s, prenez votre temps.",
}
C.Merci = {
    "Merci, bonne journée !",
    "Parfait, merci beaucoup !",
    "Super trajet, merci chauffeur !",
    "Merci, à la prochaine !",
}
C.MerciMoyen = {
    "Bon... on est arrivés, c'est l'essentiel.",
    "Merci. Vous devriez repasser votre permis.",
    "Je n'ai jamais eu aussi peur dans un taxi.",
}
C.PhrasesAccident = {
    "Aïe ! Regardez la route !",
    "Hé ! Doucement, je tiens à la vie !",
    "Mais faites attention, enfin !",
    "Ma nuque... Vous êtes sérieux ?",
    "Vous avez eu votre permis dans un paquet de céréales ?",
}

-- ---------------------------------------------------------------------------
-- Staff : !taxipoint (affiche la ligne de config de sa position dans la console)
-- et taxi_points 1 (affiche tous les points en jeu)
-- ---------------------------------------------------------------------------
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }

-- Couleurs du HUD (charte Sunset, comme le HUD des pompiers) + jaune taxi
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Jaune = Color(255, 204, 0),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rouge = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
}

-- ---------------------------------------------------------------------------
-- Points de prise en charge / depose, par carte : { nom, pos (sur le trottoir,
-- ~55 unites du bord de la route, a l'air libre), ang (lacet : le client regarde la route) }.
-- rp_rockford_v2b : places a partir de la BSP (trottoirs au bord des routes
-- principales, portes nommees de la carte pour les lieux). La hauteur est recalee
-- au sol en jeu.
-- ---------------------------------------------------------------------------
C.Points = {
    ["rp_rockford_v2b"] = {
        -- Centre-ville
        { nom = "Mairie",                        pos = Vector(-4648, -6536, 8),   ang = -90 },
        { nom = "Commissariat",                  pos = Vector(-8984, -5784, 8),   ang = 180 },
        { nom = "Banque",                        pos = Vector(-2680, -2920, 8),   ang = 0 },
        { nom = "Caserne des pompiers",          pos = Vector(-6408, -3224, 8),   ang = 180 },
        { nom = "Bureaux du centre-ville",       pos = Vector(-2680, -5240, 8),   ang = 0 },
        { nom = "Hôpital",                       pos = Vector(-1010, -5750, 2),   ang = 180 },
        { nom = "Concessionnaire",               pos = Vector(-4100, -1990, 8),   ang = -90 },
        { nom = "Grand carrefour",               pos = Vector(-6280, -2680, 8),   ang = 122 },
        { nom = "Centre-ville sud",              pos = Vector(-3432, -6536, 0),   ang = -90 },
        { nom = "Sortie sud de la ville",        pos = Vector(-2120, -7240, 0),   ang = 180 },
        -- Avenue Ouest
        { nom = "Garage",                        pos = Vector(-7010, 650, 0),     ang = 0 },
        { nom = "Garage Customs",                pos = Vector(-8120, -2056, 4),   ang = -90 },
        { nom = "Boîte de nuit",                 pos = Vector(-9512, -1000, 8),   ang = 0 },
        { nom = "Boutiques de l'avenue Ouest",   pos = Vector(-8728, 1208, 8),    ang = 180 },
        { nom = "Commerces de l'avenue Ouest",   pos = Vector(-8744, -3160, 8),   ang = 180 },
        { nom = "Entrepôts",                     pos = Vector(-8184, 4664, 5),    ang = 90 },
        { nom = "Centrale électrique",           pos = Vector(-7992, 5304, 8),    ang = -90 },
        { nom = "Entrée ouest de la ville",      pos = Vector(-11240, -2072, 8),  ang = -90 },
        -- Quartier Nord
        { nom = "Cinéma",                        pos = Vector(-568, 2328, 544),   ang = 0 },
        { nom = "Restaurant",                    pos = Vector(620, 2440, 536),    ang = 90 },
        { nom = "Galerie marchande",             pos = Vector(2600, 2700, 544),   ang = 0 },
        { nom = "Bar",                           pos = Vector(-1384, 5304, 536),  ang = -90 },
        { nom = "Boutiques du quartier Nord",    pos = Vector(-1496, 6904, 536),  ang = 90 },
        { nom = "Supermarché",                   pos = Vector(1912, 5288, 536),   ang = -90 },
        { nom = "Résidence Nord",                pos = Vector(424, 7480, 544),    ang = -90 },
        { nom = "Immeubles du Nord",             pos = Vector(-2312, 9160, 544),  ang = 180 },
        -- Les Hauteurs (lotissement a l'est)
        { nom = "Les Hauteurs - allée Ouest",    pos = Vector(7544, 7704, 1544),  ang = 180 },
        { nom = "Les Hauteurs - pavillons",      pos = Vector(8040, 4792, 1544),  ang = -90 },
        { nom = "Parc des Hauteurs",             pos = Vector(7560, 3512, 1544),  ang = 180 },
        { nom = "Villa des Hauteurs",            pos = Vector(10840, 6776, 1544), ang = -90 },
        { nom = "Les Hauteurs - maison Est",     pos = Vector(10248, 4920, 1544), ang = 180 },
        { nom = "Les Hauteurs - maison Sud",     pos = Vector(8280, 1912, 1544),  ang = 90 },
    },
}

-- ---------------------------------------------------------------------------
-- Fonctions partagees
-- ---------------------------------------------------------------------------
function SunsetTaxi:EstChauffeur(pPlayer, iTeam)
    iTeam = iTeam or pPlayer:Team()
    for _, sTeam in ipairs(C.Metiers) do
        if _G[sTeam] == iTeam then return true end
    end
    return false
end

-- Prime d'une course selon les etoiles restantes
function SunsetTaxi:Prime(iEtoiles)
    local N = C.Note
    if not N or not N.Actif then return C.Paie end
    return math.floor(C.Paie * (N.Prime[iEtoiles] or 0) + 0.5)
end

-- Vehicule accepte par les clients (classe de vehicule, sinon modele)
function SunsetTaxi:EstUnTaxi(eVeh)
    if not C.TaxiSeulement then return true end
    if not IsValid(eVeh) then return false end
    local sClasse = eVeh.GetVehicleClass and eVeh:GetVehicleClass()
    if sClasse and C.VehiculesTaxi[sClasse] then return true end
    if eVeh.VehicleName and C.VehiculesTaxi[eVeh.VehicleName] then return true end
    return C.ModelesTaxi[string.lower(eVeh:GetModel() or "")] == true
end

function SunsetTaxi:Points()
    return C.Points[game.GetMap()]
end

function SunsetTaxi:PeutEditer(pPlayer)
    return IsValid(pPlayer) and (C.EditRanks[pPlayer:GetUserGroup()] == true or pPlayer:IsSuperAdmin())
end

