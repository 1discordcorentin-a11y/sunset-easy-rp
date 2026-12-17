-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_config.lua
--[[
    SunsetEasyRP - Tir au but
    Configuration
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.Config = SunsetTirBut.Config or {}
local C = SunsetTirBut.Config

-- Visee
C.Portee = 140              -- distance max pour selectionner un joueur (unites)
C.Recharge = 0              -- secondes entre deux tirs au but du meme joueur (0 = aucune attente)

-- Remise en jeu a la fin de la scene
-- true : la victime reapparait la ou son ragdoll est tombe (place libre la plus
-- proche) ; false : a sa place d'origine
C.VictimeLaOuTombee = true
-- true : le tireur revient a sa place d'origine ; false : la ou il a frappe
C.TireurRetourDepart = true

-- Elan du tireur
C.ElanMin = 150             -- le tireur recule au moins de ca avant de courir
C.ElanMax = 260
C.ElanMinimumAccepte = 60   -- en dessous (mur derriere), le tir est refuse
C.VitesseCourse = 300       -- unites / seconde

-- Placement : le corps de la victime s'allonge dans l'axe du tir, la tete
-- reste a sa place ; le tireur plante son pied d'appui juste devant la tete
C.LongueurCorps = 62
C.DistanceFrappe = 18       -- entre la tete et le bassin du tireur au moment du tir
C.DecalageHanche = 4        -- pied droit a droite du bassin

-- Deroule (secondes)
C.Preparation = 0.7         -- le tireur regarde le "ballon" avant de s'elancer
C.Armer = 0.22              -- jambe droite armee vers l'arriere
C.Frappe = 0.10             -- la jambe fouette vers l'avant
C.ImpactDansFrappe = 0.45   -- moment du contact dans la frappe (0 a 1)
C.Accompagner = 0.40        -- jambe haute apres le tir
C.Retour = 0.45             -- retour en position debout
C.PoseApres = 0.8           -- avant de rendre la main au tireur

-- Vol de la victime : vitesse donnee a tout le ragdoll au contact, pour une
-- force x1. Le clic droit de l'arme multiplie ces valeurs de x1 a x10.
-- (x10 = 16 000 : le serveur accepte jusqu'a 20 000, cf. vehiclespeed.lua)
C.ForceAvant = 1600
C.ForceHaut = 950
C.ForceTete = 350           -- en plus sur la tete, pour le coup du lapin
C.ForceDefaut = 5           -- force a la prise de l'arme
C.ForceMax = 10
C.VolMin = 3                -- la victime est rendue quand son ragdoll ne bouge
C.VolMax = 30           -- plus (apres VolMin), au plus tard apres VolMax

-- Camera exterieure des deux joueurs pendant la scene
C.DistanceCamera = 140
C.CameraCote = 22          -- degres : 0 = derriere, 90 = pile de profil (cote droit, celui du pied qui frappe) ; negatif = cote gauche
C.CameraPlongee = 12        -- degres en plus vers le bas

-- Posture de frappe (degres), images cles relatives au debut de l'armement.
--   hanche : jambe droite vers l'avant (+) / l'arriere (-)
--   genou  : flexion du genou droit ; genouG : flexion de la jambe d'appui
--   buste  : buste penche en arriere (+) / en avant (-)
--   brasG / brasD : bras ecartes sur le cote
C.Pose = {
    { t = 0,    hanche = 0,   genou = 0,  genouG = 0,  buste = 0,  brasG = 0,  brasD = 0 },
    { t = "armer",       hanche = -38, genou = 95, genouG = 20, buste = -6, brasG = 45, brasD = 25 },
    { t = "frappe",      hanche = 75,  genou = 10, genouG = 12, buste = 18, brasG = 70, brasD = 40 },
    { t = "accompagner", hanche = 100, genou = 5,  genouG = 8,  buste = 22, brasG = 60, brasD = 35 },
    { t = "retour",      hanche = 0,   genou = 0,  genouG = 0,  buste = 0,  brasG = 0,  brasD = 0 },
}

-- Sons
C.SonFrappe = "weapons/iceaxe/iceaxe_swing1.wav"
C.SonsImpact = {
    "physics/body/body_medium_impact_hard1.wav",
    "physics/body/body_medium_impact_hard2.wav",
    "physics/body/body_medium_impact_hard3.wav",
    "physics/body/body_medium_impact_hard4.wav",
}

--------------------------------------------------------------------------------
-- Coup de pied retourne (weapon_sunseteasy_retourne)
-- Saisie par les epaules, deux coups de genou dans le ventre, lancer juste
-- au-dessus du tireur, retourne acrobatique : la victime part derriere lui.
-- Visee, force (clic droit), recharge, remise en jeu et camera a la souris :
-- memes reglages que le tir au but ci-dessus.
--------------------------------------------------------------------------------
C.Retourne = C.Retourne or {}
local CR = C.Retourne

CR.DistancePrise = 30       -- entre les deux joueurs pendant la saisie
CR.VitesseApproche = 250    -- le tireur marche jusqu'a la victime (u/s)
CR.HauteurBassin = 38       -- hauteur du bassin d'un joueur debout
CR.LongueurJambe = 34       -- du bassin au coup de pied
CR.EpaisseurVictime = 8     -- le pied frappe sous le bassin de la victime
CR.Gravite = 600            -- chute de la victime lancee en l'air
CR.HauteurLibre = 135       -- plafond minimum au-dessus du tireur
CR.PlaceDerriere = 70       -- recul libre minimum derriere le tireur

-- Deroule (secondes)
CR.Saisie = 0.35            -- attrape les epaules, la victime se penche
CR.Genou = 0.42             -- un coup de genou (il y en a deux)
CR.GenouImpact = 0.13       -- contact du genou dans ce coup
CR.Soulever = 0.30          -- flexion puis lancer au-dessus de la tete
CR.Vol = 0.55               -- la victime en l'air jusqu'au retourne
CR.Saut = 0.32              -- le tireur saute et bascule en arriere avant le contact
CR.Accompagner = 0.12       -- jambe qui finit son mouvement
CR.Chute = 0.30             -- le tireur retombe sur le dos
CR.AuSol = 0.35             -- reste au sol
CR.Releve = 0.50            -- se releve d'un coup de reins
CR.PoseApres = 0.40         -- avant de rendre la main au tireur

-- Vol de la victime pour une force x1 (multiplie par le clic droit)
CR.ForceArriere = 1600      -- vers l'arriere du tireur
CR.ForceHaut = 1100

-- Camera : de profil pour voir le retourne ; la souris la tourne toujours
CR.DistanceCamera = 170
CR.CameraCote = 80
CR.CameraPlongee = 6

CR.SonsGenou = {
    "physics/body/body_medium_impact_hard5.wav",
    "physics/body/body_medium_impact_hard6.wav",
}
CR.SonLancer = "npc/zombie/claw_miss1.wav"
CR.SonChute = "physics/body/body_medium_impact_soft3.wav"

--------------------------------------------------------------------------------
-- Lancer du marteau (weapon_sunseteasy_marteau)
-- Attrape les chevilles, bascule la victime tete en bas, tourne sur lui-meme
-- de plus en plus vite et la lache : elle part en spirale sur sa gauche.
--------------------------------------------------------------------------------
C.Marteau = C.Marteau or {}
local CM = C.Marteau

CM.DistancePrise = 30
CM.VitesseApproche = 250
CM.HauteurLibre = 100
CM.Rayon = 95               -- place libre autour du tireur pour faire tourner la victime

CM.Attrape = 0.35           -- se baisse et attrape les chevilles
CM.Bascule = 0.40           -- la bascule tete en bas
CM.Tours = 3                -- tours complets avant de lacher
CM.DureeTours = 1.6         -- duree des tours (de plus en plus vite)
CM.Freinage = 0.8           -- dernier tour freine apres le lacher
CM.PoseApres = 0.3

CM.Vitesse = { av = 700, gauche = 1500, haut = 800 }   -- force x1

CM.DistanceCamera = 220
CM.CameraCote = 30
CM.CameraPlongee = 25       -- vue un peu d'en haut pour voir les tours

CM.SonAttrape = "physics/body/body_medium_impact_soft1.wav"
CM.SonTour = "npc/zombie/claw_miss1.wav"
CM.SonLacher = "npc/zombie/claw_miss2.wav"

--------------------------------------------------------------------------------
-- Shoryuken (weapon_sunseteasy_shoryuken)
-- Deux directs au visage, puis uppercut saute en vrille : la victime part a la
-- verticale et retombe du ciel.
--------------------------------------------------------------------------------
C.Shoryuken = C.Shoryuken or {}
local CS = C.Shoryuken

CS.DistancePrise = 24
CS.VitesseApproche = 250
CS.HauteurLibre = 130       -- le tireur saute haut

CS.Garde = 0.25             -- se met en garde
CS.Coup = 0.26              -- un direct (il y en a deux)
CS.CoupImpact = 0.08        -- contact du poing dans ce direct
CS.Accroupi = 0.22          -- s'accroupit avant l'uppercut
CS.Montee = 0.45            -- uppercut saute en vrille, jusqu'au sommet
CS.Chute = 0.35
CS.Reception = 0.35
CS.PoseApres = 0.35

CS.Vitesse = { av = 400, gauche = 0, haut = 2000 }     -- force x1 : surtout vers le ciel

CS.DistanceCamera = 180
CS.CameraCote = 60
CS.CameraPlongee = 0

CS.SonsCoup = {
    "physics/body/body_medium_impact_hard1.wav",
    "physics/body/body_medium_impact_hard3.wav",
}
CS.SonUppercut = "weapons/iceaxe/iceaxe_swing1.wav"
CS.SonReception = "physics/body/body_medium_impact_soft3.wav"

--------------------------------------------------------------------------------
-- Suplex allemand (weapon_sunseteasy_suplex)
-- Par derriere, ceinture la taille, pont arriere : tete plantee dans le sol,
-- la victime rebondit au loin comme une balle.
--------------------------------------------------------------------------------
C.Suplex = C.Suplex or {}
local CX = C.Suplex

CX.DistancePrise = 14       -- colle au dos de la victime
CX.VitesseApproche = 250
CX.HauteurLibre = 115
CX.PlaceDerriere = 65       -- la victime atterrit derriere le tireur

CX.Ceinture = 0.35          -- passe les bras autour de la taille
CX.Flexion = 0.25
CX.Pont = 0.45              -- souleve et bascule jusqu'a la tete au sol
CX.Tenu = 0.40              -- tient le pont
CX.Releve = 0.55
CX.PoseApres = 0.35

CX.Vitesse = { av = -1300, gauche = 0, haut = 1500 }   -- force x1 : rebond vers l'arriere

CX.DistanceCamera = 170
CX.CameraCote = 85          -- de profil pour voir le pont
CX.CameraPlongee = 5

CX.SonCeinture = "physics/body/body_medium_impact_soft1.wav"
CX.SonSouleve = "npc/zombie/claw_miss1.wav"
CX.SonSol = "physics/body/body_medium_break2.wav"

--------------------------------------------------------------------------------
-- Home run (weapon_sunseteasy_homerun)
-- Lance la victime en l'air devant lui et la frappe au pied-de-biche quand
-- elle redescend : elle part en cloche sur sa gauche. Le pied-de-biche n'est
-- qu'un modele dans la main du pantin, aucune arme n'est donnee.
--------------------------------------------------------------------------------
C.HomeRun = C.HomeRun or {}
local CH = C.HomeRun

CH.DistancePrise = 28
CH.VitesseApproche = 250
CH.HauteurLibre = 125

CH.Empoigne = 0.30
CH.Soulever = 0.30          -- flexion puis lancer
CH.Vol = 0.80               -- la victime monte puis redescend sur la batte
CH.Elan = 0.20              -- duree de la frappe
CH.Accompagner = 0.25
CH.Pose = 0.40              -- admire son coup
CH.Retour = 0.40
CH.PoseApres = 0.25

-- Ou la batte touche la victime (bassin), dans le repere du tireur
CH.PointFrappe = { av = 38, gauche = -6, haut = 55 }

CH.Vitesse = { av = 600, gauche = 1500, haut = 900 }   -- force x1

CH.Batte = "models/weapons/w_crowbar.mdl"
-- Point du modele tenu dans la main (le pied-de-biche est dans l'axe Y du
-- modele, de -15.6 a 18.6) : tenu pres du bout, il prolonge l'avant-bras
CH.PriseBatte = Vector(-0.63, -12, -3.65)

CH.DistanceCamera = 180
CH.CameraCote = 25
CH.CameraPlongee = 8

CH.SonEmpoigne = "physics/body/body_medium_impact_soft1.wav"
CH.SonLancer = "npc/zombie/claw_miss1.wav"
CH.SonBatte = "weapons/crowbar/crowbar_impact1.wav"

