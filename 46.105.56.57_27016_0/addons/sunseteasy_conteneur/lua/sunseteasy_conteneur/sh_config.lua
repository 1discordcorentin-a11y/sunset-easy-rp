-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/sunseteasy_conteneur/sh_config.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Configuration (partagee serveur / client)

    L'adresse du webhook Discord n'est PAS ici (ce fichier est envoye aux
    joueurs) : elle est dans sv_config_prive.lua, lu par le serveur seulement.
]]--

SunsetConteneur = SunsetConteneur or {}
SunsetConteneur.Config = SunsetConteneur.Config or {}
local C = SunsetConteneur.Config

-- ---------------------------------------------------------------------------
-- Horaires : un conteneur toutes les 25 min, de 17h00 a minuit
-- (17h00, 17h25, 17h50 ... 23h40 ; aucun apres 00h00)
-- ---------------------------------------------------------------------------
C.HeureDebut = 17            -- heure du premier conteneur
C.HeureFin = 24              -- plus aucun conteneur a partir de cette heure (24 = minuit)
C.Intervalle = 25            -- minutes entre deux conteneurs
C.HeureDeParis = true        -- true : heure de Paris calculee depuis l'heure UTC (ete / hiver compris),
                             -- quelle que soit l'horloge du serveur (le serveur est en UTC : il affichait
                             -- 8h55 au lieu de 10h55 le 25/09/2026)
C.DecalageHoraire = 0        -- seulement si HeureDeParis = false : heures ajoutees a l'horloge du serveur
                             -- (verifier avec la commande conteneur_statut)
C.JoueursMin = 1             -- joueurs connectes minimum pour qu'un conteneur arrive
C.DureeVie = 20 * 60         -- conteneur jamais force : il repart au bout de 20 min
C.DureeVieOuvert = 5 * 60    -- conteneur ouvert mais mallette jamais prise : il repart au bout de 5 min
C.DelaiDisparition = 5 * 60  -- apres le pillage, le conteneur (ouvert, mallette vide) disparait au bout de 5 min

-- ---------------------------------------------------------------------------
-- Braquage
-- ---------------------------------------------------------------------------
C.DureeDecoupe = 15          -- secondes de disqueuse (E maintenu) pour couper le cadenas
C.DureeMallette = 3          -- secondes (E maintenu) pour forcer la mallette
C.GarderProgression = false  -- true : une decoupe interrompue repart d'ou elle en etait
C.PoliciersMin = 0           -- policiers connectes minimum pour pouvoir braquer (0 = aucun)
C.PlacerDecoupeur = true     -- le joueur est place face au cadenas (pose de la disqueuse)
C.CameraDecoupe = true       -- vue a la 3e personne pendant la decoupe (facon GTA)

-- Qui est concerne par le conteneur : annonces (chat, barre d'infos, capsule du bas, GPS F2)
-- ET droit de le braquer. Categories du menu F4 (SF4.Config.JobsList) ; pour un metier absent
-- du F4, sa categorie DarkRP. Demande du user (25/09/2026) : rien pour Mairie, Police & Pompier,
-- Services Publics, Fun et Legal, SAUF le Citoyen (range dans "Légal" au F4).
C.CategoriesExclues = {
    ["Mairie"] = true,
    ["Police & Pompier"] = true, ["Police"] = true,
    ["Services Publics"] = true, ["Service Publique"] = true,   -- ancien nom, au cas ou
    ["Fun"] = true,
    ["Légal"] = true,
}
C.MetiersToujoursInclus = { ["Citoyen"] = true }   -- noms exacts, prioritaires sur les categories
C.MetiersExclus = {}                               -- noms exacts a exclure en plus
C.AlerteBraquage = true      -- les joueurs concernes voient "BRAQUAGE EN COURS" quand la decoupe commence
C.GagnantPourTous = true     -- true : tout le serveur voit dans le chat qui a gagne et son gain
                             -- false : seulement les joueurs concernes (+ le gagnant)
-- Metiers comptes comme policiers pour C.PoliciersMin
C.MetiersPolice = { ["Policier"] = true, ["*VIP* Chef de Police"] = true }

-- ---------------------------------------------------------------------------
-- Lots (tires au moment ou la mallette s'ouvre, jamais avant)
-- poids = chance en % ; argent = { min, max } (arrondi a 500) ; suncoins = en plus
-- ---------------------------------------------------------------------------
C.Raretes = {
    { id = "commun",     nom = "Commun",     poids = 62,   argent = { 25000, 50000 },   couleur = Color(190, 200, 218) },
    { id = "rare",       nom = "Rare",       poids = 28.2, argent = { 50000, 100000 },  couleur = Color(84, 156, 255) },
    { id = "epique",     nom = "Épique",     poids = 9,    argent = { 100000, 150000 }, couleur = Color(182, 102, 255) },
    { id = "legendaire", nom = "Légendaire", poids = 0.8,  argent = { 100000, 100000 }, suncoins = 100, couleur = Color(255, 196, 64) },
}

-- ---------------------------------------------------------------------------
-- Outil et commandes staff
-- ---------------------------------------------------------------------------
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }
C.PointsFile = "sunseteasy_conteneur/points_%s.json"   -- dans data/, %s = nom de la carte

-- ---------------------------------------------------------------------------
-- HUD
-- ---------------------------------------------------------------------------
C.ToucheGPS = KEY_F2         -- touche pour mettre / retirer le GPS vers le conteneur
C.GPSCacheDistance = 250     -- le repere GPS disparait une fois sur place
C.HUDOuvertDuree = 25        -- secondes pendant lesquelles la capsule du bas est depliee
C.DelaiPopup = 1.4           -- le pop-up du gain attend que la mallette soit grande ouverte (secondes)
C.DureePopup = 5             -- duree maximale d'affichage du pop-up de gain, en secondes

-- Couleurs du HUD (charte Sunset : bleu nuit + degrade orange / rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 228),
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
-- Modeles (faits maison, signes SUNSET EASYRP)
-- ---------------------------------------------------------------------------
C.Modele = "models/sunseteasy_conteneur/conteneur.mdl"
C.ModeleMallette = "models/sunseteasy_conteneur/mallette.mdl"
C.ModeleCadenas = "models/sunseteasy_conteneur/cadenas.mdl"
C.ModeleDisqueuse = "models/sunseteasy_conteneur/disqueuse.mdl"

