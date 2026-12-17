-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/sunseteasy_ameliorations/sh_config.lua
--[[
    Caisses mystère : réglages partagés (ce fichier est envoyé aux joueurs).
    Les CHANCES de chaque rareté sont dans sv_config.lua, qui reste sur le serveur :
    les joueurs voient les raretés et ce qu'elles donnent, jamais les pourcentages.
]]--

SunsetAmelio = SunsetAmelio or {}
SunsetAmelio.Config = SunsetAmelio.Config or {}
local C = SunsetAmelio.Config

-- Prix en Suncoins. PROVISOIRES : à régler par le gérant.
-- (prix fixés par le gérant le 10/12/2026)
C.Prix = {
    caisseArme = 200,       -- un reroll Chargeur, Canon, Poignée ou Rechargement
    caisseCouleurs = 200,   -- un reroll Couleurs (traçante ou flamme)
    compteur = 500,         -- le compteur d'éliminations, sur une arme (à vie)
    echange = 7500,         -- échange des améliorations de deux armes
}

-- Couleur tirée alors que le joueur l'a déjà : cette part du prix de la caisse lui est rendue
C.RemboursementDoublon = 0.25

-- Raretés, de la plus courante à la plus rare (l'ordre compte : 1 à 6)
C.Raretes = {
    { id = "commun",     nom = "Commun",     couleur = Color(201, 212, 239) },
    { id = "peucommun",  nom = "Peu commun", couleur = Color(46, 230, 168) },
    { id = "rare",       nom = "Rare",       couleur = Color(77, 163, 255) },
    { id = "epique",     nom = "Épique",     couleur = Color(176, 102, 255) },
    { id = "legendaire", nom = "Légendaire", couleur = Color(255, 177, 85) },
    { id = "mythique",   nom = "Mythique",   couleur = Color(255, 77, 109) },
}

-- À partir de cette rareté, le tirage est annoncé à tout le serveur (4 = Épique, demandé par le gérant le 10/12)
C.AnnonceRareteMin = 4

-- Annonce en haut à droite (même affichage que les achats de la boutique)
C.Annonce = {
    texte = "a fait un reroll",
    bas = "Quelle chance !",
    duree = 12,
}

-- Durée de l'animation d'ouverture (secondes) : l'annonce part juste après
C.DureeAnimation = 6

-- Légendaire au choix (demandé par le gérant le 11/12/2026) : chaque reroll d'arme PAYÉ en Suncoins donne 1 point
-- (les rerolls gratuits et les rerolls Couleurs ne comptent pas). Avec C.PointsLegendaire points, le joueur choisit
-- l'arme et l'amélioration, et reçoit un Légendaire (valeur au hasard dans le palier Légendaire). Rétroactif : les
-- points se comptent dans le journal des rerolls, depuis le premier.
C.PointsLegendaire = 100
C.AnnonceChoix = { texte = "a pris un Légendaire au choix", bas = "Avec ses points de reroll" }

-- Derniers gros tirages, montrés dans l'onglet Reroll (à partir de cette rareté : 4 = Épique)
C.GainsRareteMin = 4
C.GainsNombre = 10

--[[ Améliorations d'arme.
     paliers[rareté] = { valeur mini, valeur maxi }, tirée au hasard entre les deux.
       canon, poignee, recharge : pourcentage. Maximum (Mythique) : +15 % de dégâts, +30 % de précision,
                                  -25 % de temps de recharge (précision et recharge fixées par le gérant le 10/12)
       chargeur : des balles EN PLUS du chargeur d'origine, pareil pour toutes les armes
                  (+40 au maximum, demandé par le gérant le 10/12 : une arme de 40 balles monte à 80). ]]
C.ChargeurMax = 40          -- balles en plus, au plus (les anciens tirages au-dessus sont ramenés à 40)
C.ChargeurReference = 30    -- chargeur montré quand on ne connaît pas l'arme

C.Types = {
    chargeur = {
        nom = "Chargeur", caisse = "Reroll Chargeur", icone = "box",
        desc = "Plus de balles dans le chargeur de l'arme choisie.",
        paliers = { { 1, 6 }, { 7, 14 }, { 15, 22 }, { 23, 30 }, { 31, 39 }, { 40, 40 } },
    },
    canon = {
        nom = "Canon", caisse = "Reroll Canon", icone = "zap",
        desc = "Plus de dégâts pour l'arme choisie.",
        paliers = { { 1, 3 }, { 4, 6 }, { 7, 9 }, { 10, 12 }, { 13, 14 }, { 15, 15 } },
    },
    poignee = {
        nom = "Poignée", caisse = "Reroll Poignée", icone = "target",
        desc = "Plus de précision pour l'arme choisie.",
        paliers = { { 1, 6 }, { 7, 12 }, { 13, 18 }, { 19, 24 }, { 25, 29 }, { 30, 30 } },
    },
    recharge = {
        nom = "Rechargement rapide", caisse = "Reroll Vitesse rechargement", icone = "refresh",
        desc = "Recharge plus vite avec l'arme choisie.",
        paliers = { { 1, 5 }, { 6, 10 }, { 11, 15 }, { 16, 20 }, { 21, 24 }, { 25, 25 } },
    },
}
C.OrdreTypes = { "chargeur", "canon", "poignee", "recharge" }

--[[ Couleurs : traçantes (type "traceur") et flamme au bout du canon (type "flamme").
     rarete = 1 à 6. effet : "arcenciel" (chaque balle / tir d'une couleur différente),
     "disco" (la couleur clignote pendant le vol), "confettis" (la flamme crache des confettis).
     Pas de flamme noire : les sprites de flamme s'ajoutent à la lumière, le noir serait invisible. ]]
C.Couleurs = {
    -- Traçantes
    { id = "tr_rouge",     type = "traceur", rarete = 1, nom = "Rouge",                couleur = Color(255, 60, 60) },
    { id = "tr_vert",      type = "traceur", rarete = 1, nom = "Vert",                 couleur = Color(60, 230, 90) },
    { id = "tr_bleu",      type = "traceur", rarete = 1, nom = "Bleu",                 couleur = Color(60, 120, 255) },
    { id = "tr_jaune",     type = "traceur", rarete = 1, nom = "Jaune",                couleur = Color(255, 230, 60) },
    { id = "tr_orange",    type = "traceur", rarete = 2, nom = "Orange",               couleur = Color(255, 140, 30) },
    { id = "tr_cyan",      type = "traceur", rarete = 2, nom = "Cyan",                 couleur = Color(40, 230, 255) },
    { id = "tr_violet",    type = "traceur", rarete = 2, nom = "Violet",               couleur = Color(160, 80, 255) },
    { id = "tr_rose",      type = "traceur", rarete = 3, nom = "Rose bonbon",          couleur = Color(255, 105, 200) },
    { id = "tr_blanc",     type = "traceur", rarete = 3, nom = "Blanc pur",            couleur = Color(255, 255, 255) },
    { id = "tr_or",        type = "traceur", rarete = 4, nom = "Doré",                 couleur = Color(255, 200, 60) },
    { id = "tr_fluo",      type = "traceur", rarete = 4, nom = "Vert fluo radioactif", couleur = Color(150, 255, 30) },
    { id = "tr_arcenciel", type = "traceur", rarete = 5, nom = "Arc-en-ciel",          couleur = Color(255, 120, 200), effet = "arcenciel" },
    { id = "tr_disco",     type = "traceur", rarete = 6, nom = "Disco",                couleur = Color(255, 80, 255), effet = "disco" },
    -- Flammes
    { id = "fl_rouge",     type = "flamme", rarete = 1, nom = "Rouge",                 couleur = Color(255, 50, 40) },
    { id = "fl_jaune",     type = "flamme", rarete = 1, nom = "Jaune",                 couleur = Color(255, 220, 60) },
    { id = "fl_blanche",   type = "flamme", rarete = 1, nom = "Blanche",               couleur = Color(255, 255, 255) },
    { id = "fl_bleue",     type = "flamme", rarete = 2, nom = "Bleue",                 couleur = Color(50, 120, 255) },
    { id = "fl_verte",     type = "flamme", rarete = 2, nom = "Verte",                 couleur = Color(50, 230, 80) },
    { id = "fl_violette",  type = "flamme", rarete = 3, nom = "Violette",              couleur = Color(170, 70, 255) },
    { id = "fl_rose",      type = "flamme", rarete = 3, nom = "Rose",                  couleur = Color(255, 90, 190) },
    { id = "fl_doree",     type = "flamme", rarete = 4, nom = "Dorée",                 couleur = Color(255, 190, 50) },
    { id = "fl_fluo",      type = "flamme", rarete = 4, nom = "Fluo radioactive",      couleur = Color(150, 255, 30) },
    { id = "fl_arcenciel", type = "flamme", rarete = 5, nom = "Arc-en-ciel",           couleur = Color(255, 120, 200), effet = "arcenciel" },
    { id = "fl_confettis", type = "flamme", rarete = 6, nom = "Confettis",             couleur = Color(255, 210, 80), effet = "confettis" },
}

-- Armes jamais améliorables (classe => true), en plus des corps à corps, grenades et arcs
C.ArmesExclues = {
    -- ["tfa_exemple"] = true,
}

-- Bases d'armes TFA exclues (corps à corps, grenades, arcs)
C.BasesExclues = {
    "tfa_melee_base", "tfa_nmrimelee_base", "tfa_ins2_melee_base", "tfa_knife_base",
    "tfa_sword_advanced_base", "tfa_nade_base", "tfa_bow_base",
}

