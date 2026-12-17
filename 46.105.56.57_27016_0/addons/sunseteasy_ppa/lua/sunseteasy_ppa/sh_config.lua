-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/sunseteasy_ppa/sh_config.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Configuration partagee (serveur + client)

    Deux permis : LEGER (pistolets) et LOURD (fusils d'assaut, SMG, pompes...).
    On les passe au stand de tir en parlant au PNJ "sunseteasy_ppa_npc".
    Rien n'est sauvegarde : un permis est perdu a la deconnexion.
]]--

SunsetPPA = SunsetPPA or {}
SunsetPPA.Config = SunsetPPA.Config or {}
local C = SunsetPPA.Config

-- ---------------------------------------------------------------------------
-- Les deux permis et leur epreuve
--   Prix        : paye a CHAQUE tentative (un echec n'est pas rembourse)
--   Cibles      : nombre de cibles a toucher
--   Delai       : secondes pour toucher chaque cible (le meme pour toutes)
--   Echelle     : taille des cibles (1 = boule de 16 u de diametre, ~30 cm)
--   Profondeur  : distance des cibles dans le stand, du debut a la fin de
--                 l'epreuve (0 = pres du comptoir, 1 = contre le pare-balles) :
--                 chaque nouvelle cible apparait un peu plus loin derriere.
--   Arme        : arme d'examen fournie le temps de l'epreuve
--   Icone       : image (lien imgur) affichee sur la carte du permis dans le menu
-- ---------------------------------------------------------------------------
C.Permis = {
    leger = {
        Nom = "PPA léger",
        Description = "Pistolets et revolvers",
        Prix = 5000,
        Cibles = 20,
        Delai = 3.0,
        Echelle = 1.25,
        Profondeur = { 0.00, 0.55 },
        Arme = "weapon_sunseteasy_ppa_leger",
        Icone = "https://i.imgur.com/BbfReai.png",
    },
    lourd = {
        Nom = "PPA lourd",
        Description = "Fusils d'assaut, SMG, fusils à pompe et de précision",
        Prix = 15000,
        Cibles = 30,
        Delai = 2.5,
        Echelle = 1.0,
        Profondeur = { 0.25, 1.00 },
        Arme = "weapon_sunseteasy_ppa_lourd",
        Icone = "https://i.imgur.com/ZCJYcHH.png",
    },
}
C.Ordre = { "leger", "lourd" }

-- Le PPA lourd donne-t-il aussi le droit aux armes legeres ?
C.LourdInclutLeger = false

-- Erreurs autorisees : un tir rate OU une cible trop lente = 1 erreur (la
-- cible suivante apparait). A la derniere, l'examen est annule.
C.ErreursMax = 3

-- Compte a rebours avant la 1re cible (secondes), lance par le bouton rouge
-- du comptoir (touche E en le visant)
C.CompteARebours = 3

-- Temps laisse pour appuyer sur le bouton avant que l'examen soit annule
-- (non rembourse : le stand ne reste pas bloque par un joueur parti)
C.AttenteMax = 120

-- Un tir tire moins de X secondes apres avoir touche une cible ne compte pas
-- comme rate (double clic, 2e balle partie sur une cible deja detruite).
C.GraceApresTouche = 0.12

-- Delai entre deux tentatives d'un meme joueur (secondes)
C.DelaiEntreTentatives = 10

-- ---------------------------------------------------------------------------
-- Stand de tir (modele models/sunseteasy_ppa/stand_tir_v3.mdl, pose automatiquement)
-- Position = centre du sol de la salle. Yaw = direction de tir.
-- En jeu : "ppa_stand_ici" (staff) le deplace a vos pieds, dans la direction
-- ou vous regardez ; "ppa_stand_reset" revient a cette config.
-- ---------------------------------------------------------------------------
C.Stand = {
    ["rp_rockford_v2b"] = { Pos = Vector(-3266.560303, -6466.511719, 4864.031250), Yaw = 0 },
}
C.StandHausse = 1          -- remonte le stand de 1 u (pas de scintillement avec un sol deja la)

-- Reperes dans le stand (coordonnees locales du modele, ne pas toucher sans
-- regenerer le modele) : poste du tireur et volume ou naissent les cibles.
C.PosteTireur = Vector(-495, 0, 2)
C.Bouton = Vector(-442, 0, 46)      -- capot du bouton "LANCER" sur le comptoir
C.BoutonRayon = 7                   -- tolerance de visee pour l'appui (unites)
C.BoutonPortee = 110
C.ZoneCibles = {
    XProche = -200, XLoin = 470,  -- profondeur (0 -> 1)
    Y = 250,                      -- +/- largeur
    ZBas = 26, ZHaut = 220,       -- hauteur
    EcartMin = 110,               -- distance mini avec la cible precedente
}

-- ---------------------------------------------------------------------------
-- PNJ (entite "sunseteasy_ppa_npc", categorie SunsetEasyRP du spawnmenu,
-- a poser puis a sauvegarder en permaprop)
-- ---------------------------------------------------------------------------
C.ModelePNJ = "models/Humans/Group03/male_04.mdl"
C.DistancePNJ = 150

-- ---------------------------------------------------------------------------
-- Ce que le permis controle
-- ---------------------------------------------------------------------------
-- Par defaut le permis ne bloque RIEN : sans PPA on peut acheter, ramasser et
-- utiliser une arme. C'est un controle RP (la police verifie la carte ou
-- !verifppa et arrete le joueur sans permis). Les deux options ci-dessous
-- existent si un jour on veut un blocage technique.

-- Caisse de livraison de l'armurerie (mkguns) : impossible de l'ouvrir s'il
-- manque un permis pour une des armes qu'elle contient.
C.ControleArmurerie = false

-- Ramassage d'une arme DarkRP posee au sol (spawned_weapon : /drop, mort...).
C.ControleRamassage = false

-- Categorie de chaque arme : "leger", "lourd", ou false = aucun permis.
-- Une arme absente de la liste est classee d'apres sa tenue (HoldType) :
-- pistol / revolver -> leger ; ar2 / smg / shotgun / rpg / crossbow -> lourd.
C.Armes = {
    ["tfa_watergun"] = false,
    ["tfa_custom_ranger"] = "lourd",   -- fusil a pompe tenu comme un pistolet
}
C.TenuesLeger = { pistol = true, revolver = true, duel = true }
C.TenuesLourd = { ar2 = true, smg = true, shotgun = true, rpg = true, crossbow = true }

-- ---------------------------------------------------------------------------
-- Commandes de chat
--   !ppa       -> vos permis
--   !verifppa  -> (police) controle le joueur que vous regardez
-- ---------------------------------------------------------------------------
C.CommandeMesPermis = { ["!ppa"] = true, ["/ppa"] = true }
C.CommandeControle = { ["!verifppa"] = true, ["/verifppa"] = true }
C.DistanceControle = 160

-- Rangs autorises a deplacer le stand / donner-retirer un permis / annuler une
-- epreuve (en plus des superadmins et de la console)
C.RangsStaff = {
    ["superadmin"] = true,
    ["fondateur"] = true,
    ["responsablestaff"] = true,
}

-- Logo du serveur en haut du menu (meme image que le F4 / la Zone GF)
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Couleurs du HUD de l'epreuve (theme Sunset : navy + degrade orange/rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Orange = Color(255, 122, 72),
    Jaune = Color(255, 210, 40),
    Rouge = Color(255, 77, 94),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

