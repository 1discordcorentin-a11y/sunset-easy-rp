-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/sh_config.lua
--[[
    SunsetEasyRP - Journaliste
    Configuration (partagee serveur / client)
]]--

SunsetJournal.Config = SunsetJournal.Config or {}
local C = SunsetJournal.Config

-- Metiers journalistes : noms des globales DarkRP (resolues a la lecture)
C.JournalistTeams = { "TEAM_JOURNALISTE" }

-- Rangs qui peuvent lire toutes les editions et en retirer une (sunset_journal_retirer <n>)
C.StaffRanks = {
    superadmin = true, responsablestaff = true, adminsnr = true, admin = true, adminjnr = true,
    chefmodo = true, supermodo = true, modosnr = true, modo = true, modojnr = true, modostg = true,
}

---------------------------------------------------------------------------
-- Appareil photo
---------------------------------------------------------------------------
C.PhotoLargeur  = 1024      -- taille des photos (16:9). Plus grand = plus lourd a envoyer
C.PhotoHauteur  = 576
C.PhotoQualite  = 72        -- qualite JPEG (1-100)
C.PhotoTailleMax = 350 * 1024   -- octets, une photo plus lourde est refusee
C.PhotosMax     = 24        -- taille de la pellicule d'un journaliste
C.PhotoDelai    = 1.5       -- secondes entre deux photos
C.PhotoConservation = 7 * 24 * 3600   -- une photo jamais publiee est effacee apres 7 jours
C.Flash         = true      -- eclair du flash (lumiere + son) a chaque photo
C.ZoomMax       = 4         -- zoom maxi du viseur (x4)
C.ViewModelFOV  = 54

-- Filtres du viseur (R dans le viseur)
C.Filtres = {
    { nom = "Couleur" },
    { nom = "Noir & blanc", couleur = 0, contraste = 1.12, luminosite = -0.02 },
    { nom = "Sépia", couleur = 0, contraste = 1.05, luminosite = 0.0, teinte = Color(255, 226, 178) },
}

---------------------------------------------------------------------------
-- Redaction / editions
---------------------------------------------------------------------------
C.PublicationDelai  = 300   -- secondes entre deux editions d'un meme journaliste
C.EditionsConservees = 30   -- au-dela, les plus anciennes sont retirees (et leurs photos effacees)
C.AnnoncePublication = true -- message dans le chat du staff (StaffRanks) quand une edition sort

-- Longueur maxi de chaque texte (en caracteres)
C.Limites = {
    titre        = 40,      -- grand titre
    cote_titre   = 30,      -- titre de la colonne de droite
    cote_texte   = 600,     -- texte de la colonne de droite
    art_titre    = 22,      -- titre d'un article du bas
    art_sous     = 24,      -- sous-titre (accroche) d'un article du bas
    art_texte    = 220,     -- texte d'un article du bas
}

-- Une colonne laissee vide affiche une de ces publicites
C.Publicites = {
    { titre = "SUNSET MOTORS", texte = "Vos véhicules au meilleur prix !\nConcession du centre-ville" },
    { titre = "BANQUE DE SUNSET", texte = "Votre argent en sécurité.\nOuvert 24h/24" },
    { titre = "CHEZ SUNSET", texte = "Le restaurant de la ville.\nPlat du jour, desserts maison" },
    { titre = "RECRUTEMENT", texte = "La mairie recrute !\nPolice, pompiers, médecins" },
}

---------------------------------------------------------------------------
-- Vente
---------------------------------------------------------------------------
C.PrixMin      = 100
C.PrixMax      = 5000
C.PrixDefaut   = 500
C.PrimeVente   = 0          -- le journaliste touche 100% du prix ; prime de la ville en plus a chaque vente (0 = aucune)
C.VenteDistance = 140       -- distance maxi journaliste -> acheteur
C.VenteDelaiCible = 8       -- secondes avant de pouvoir relancer le meme joueur
C.OffreDuree   = 20         -- secondes pour accepter une offre

---------------------------------------------------------------------------
-- Contenu
---------------------------------------------------------------------------
C.SendResources = false     -- le contenu est dans le pack workshop "Sunset EasyRP - Content V2" (true = FastDL)

