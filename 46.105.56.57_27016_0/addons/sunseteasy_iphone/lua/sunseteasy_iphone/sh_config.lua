-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/sh_config.lua
--[[
    SunsetEasyRP - iPhone
    Configuration partagee (client + serveur)

    Le telephone est un SWEP (weapon_sunset_iphone). Pour le joueur qui le tient,
    aucune main n'est dessinee : l'ecran du telephone (DHTML) s'affiche en bas a
    droite de l'ecran. Le modele 3D ne sert qu'aux AUTRES joueurs, qui voient le
    telephone dans la main du porteur.

    Contenu (modele, icones, fonds d'ecran, sons) : addon sunseteasy_iphone_content
    a publier sur le workshop puis a ajouter dans lua/autorun/server/workshop.lua.
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.Config = SunsetPhone.Config or {}

local C = SunsetPhone.Config

-- Logs detailles en console (appels, SMS, numeros). Mets a false une fois verifie.
C.Debug = true

-- Classe du SWEP.
C.WeaponClass = "weapon_sunset_iphone"

-- Donner le telephone a chaque (re)spawn ? Les metiers listes dans GiveExcludedJobs
-- (nom de team ou variable TEAM_XXX) n'en recoivent pas.
C.GiveOnSpawn = true
C.GiveExcludedJobs = {
    -- "Clochard",
}

-- Le joueur peut-il jeter le telephone (touche "lacher l'arme") ? false = impossible.
C.AllowDrop = false

-- Modele vu dans la main des AUTRES joueurs (iPhone X [Prop], workshop 1361470125).
-- Offset par rapport a l'os de la main droite (ValveBiped.Bip01_R_Hand) : a caler en
-- jeu si le telephone n'est pas bien place. pos = Vector(avant, gauche, haut).
C.WorldModel = "models/dk_props/iphonex/ipx.mdl"
C.WorldModelPos = Vector(4.4, 2.6, -2.2)
C.WorldModelAng = Angle(10, -30, 220)
C.HoldType = "slam"

-- Commande console et commandes de chat qui sortent/ouvrent le telephone.
C.OpenCommand = "sunset_iphone"
C.ChatCommands = { "!phone", "/phone", "!tel", "/tel", "!telephone", "/telephone" }

-- Touche qui ouvre le telephone directement (0 = desactive, sinon KEY_P par exemple).
-- Clic gauche avec le telephone en main l'ouvre de toute facon.
C.OpenKey = 0

-- Faut-il tenir le telephone en main pour l'ouvrir ? true = la commande sort d'abord
-- le telephone (les autres joueurs le voient), puis l'ecran s'affiche.
C.RequireWeapon = true

-- Taille de l'ecran : fraction de la hauteur de l'ecran du joueur, et marge (fraction).
C.ScreenHeight = 0.80
C.ScreenMargin = 0.02

-- Telephone en main mais ferme : il depasse du bas de l'ecran de cette fraction de sa
-- hauteur (on voit l'heure et les notifications). A l'ouverture il glisse vers le haut.
C.PeekFraction = 0.30

-- Vitesse du glissement (plus grand = plus rapide).
C.SlideSpeed = 9

-- Numeros : prefixe + chiffres aleatoires (06 + 8 chiffres = 10 chiffres au total).
C.NumberPrefix = "06"
C.NumberDigits = 8

-- Nom de l'operateur affiche dans la barre d'etat.
C.Carrier = "Sunset"

-- Fonds d'ecran disponibles dans Reglages (fichiers dans materials/sunseteasy_iphone/wallpapers/).
C.Wallpapers = {
    { id = "night",  name = "Nuit",   file = "night.jpg"  },
    { id = "sunset", name = "Sunset", file = "sunset.jpg" },
    { id = "dark",   name = "Sombre", file = "dark.jpg"   },
}
C.DefaultWallpaper = "night"

-- Sons (dans sound/sunseteasy_iphone/ du pack content).
C.Sounds = {
    ring   = "sunseteasy_iphone/ring.wav",   -- appel entrant (marimba, boucle de 3 s)
    dial   = "sunseteasy_iphone/dial.wav",   -- appel sortant (440 Hz, cadence FR, boucle de 5 s)
    sms    = "sunseteasy_iphone/sms.wav",
    unlock = "sunseteasy_iphone/unlock.wav",
    tap    = "sunseteasy_iphone/tap.wav",
}
-- Duree exacte des deux boucles (doit correspondre aux fichiers .wav)
C.RingLoop = 3.0
C.DialLoop = 5.0

-- Appels : duree de sonnerie avant "pas de reponse" (secondes) et voix par telephone
-- (les deux joueurs en appel s'entendent quelle que soit la distance).
C.RingDuration = 25
C.VoiceCalls = true

-- SMS : longueur max, delai mini entre deux SMS (secondes), messages gardes par
-- conversation lors de la synchronisation.
C.MaxSMSLength = 300
C.SMSCooldown = 1
C.SMSHistory = 60
C.MaxContacts = 100

-- Petites annonces : duree de vie avant retrait automatique (secondes).
C.AdsMaxAge = 7 * 24 * 3600

-- Application Printers : classe de l'entite a lire (addon Elegant Printers) et
-- rafraichissement automatique de l'ecran, en secondes.
C.PrinterClass = "sent_elegant_printer"
C.PrinterRefresh = 4

-- Envoyer les icones, sons et le modele aux clients (resource.AddFile).
-- A passer a false une fois le contenu publie sur le workshop.
C.SendResources = true

-- Zoom de l'appareil photo : bornes et pas de la molette.
C.ZoomMin = 1
C.ZoomMax = 3.2
C.ZoomStep = 0.15

-- Selfie : distance (unites) entre le joueur et la camera, et hauteur du bras.
C.SelfieDistance = 55
C.SelfieHeight = 4

-- Photos (app Camera) : qualite JPEG (1-100, 80 ~ 250 ko en 1080p), delai entre deux
-- photos (secondes), taille des morceaux envoyes au serveur (octets, < 64 ko) et
-- nombre max de photos par joueur. Le webhook Discord est dans sv_photos.lua.
C.PhotoQuality = 80
C.PhotoCooldown = 4
C.PhotoChunk = 30000
C.PhotoChunkDelay = 0.04
C.MaxPhotos = 300

-- Cache disque des photos (data/sunseteasy_iphone/photos/). A 0 : DESACTIVE, le
-- client affiche directement l'image depuis Discord et ne stocke rien. C'est le
-- reglage par defaut : les liens perimes sont rafraichis par le serveur, et on
-- evite d'accumuler des milliers de fichiers chez chaque joueur.
-- Une valeur > 0 garde les N dernieres photos vues (affichage instantane hors ligne).
-- Les avatars de contacts, eux, restent toujours en cache : ils sont peu nombreux.
C.PhotoCacheMax = 0
C.AvatarCacheMax = 40

-- AirDrop : portee (unites source ; 400 ~ 10 m) et duree d'une demande avant abandon.
-- Le destinataire doit avoir le telephone EN MAIN pour etre visible et recevoir.
C.AirdropRange = 400
C.AirdropTimeout = 30
C.AirdropCooldown = 3

-- Reprendre la commande de chat !911 a notre compte : les appels de service
-- passent par l'app Services du telephone, la commande n'a plus lieu d'etre.
C.Disable911Command = true

-- Services ajoutes a ceux de l'addon 911 (CONFIG_SERVICES). Chaque entree a la
-- meme forme : les metiers qui recoivent l'appel, la description et l'icone.
C.ExtraServices = {
    ["Taxi"] = { teams = { "TEAM_TAXI" }, desc = "Appelle un taxi !", icon = "services/sign.png", price = 0 },
    ["Pompiers"] = { teams = { "TEAM_POMPIER", "TEAM_CHEFPOMPIER" }, desc = "Appelle les sapeurs-pompiers !", icon = "services/siren.png", price = 0 },
}

-- Renommage des services existants (l'addon 911 garde son fichier intact).
C.ServiceRenames = {
    ["Secouriste"] = "Médecin",
}

-- Grades autorises a moderer l'app X (voir la publication, son auteur, la supprimer).
-- Liste des rangs staff du serveur, de Modérateur Stagiaire vers le haut.
C.StaffRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
    ["chefmodo"] = true, ["supermodo"] = true,
    ["modosnr"] = true, ["modo"] = true, ["modojnr"] = true, ["modostg"] = true,
}

-- Snap : duree (secondes) avant que l'image d'un snap ouvert soit effacee de Discord,
-- et nombre de messages gardes par conversation.
C.SnapDeleteDelay = 30
C.SnapHistory = 40
-- Flammes : il faut au moins un snap de CHAQUE cote dans cette fenetre (secondes)
-- pour que le compteur monte ; au-dela, il retombe a zero.
C.SnapStreakWindow = 24 * 3600
-- Flammes perdues : l'un des deux amis peut les rallumer en Suncoins, pour
-- les deux, pendant SnapRestoreWindow secondes apres la perte.
C.SnapRestorePrice = 3            -- Suncoins par jour de flamme
C.SnapRestoreWindow = 48 * 3600

-- Annuaire : l'app Telephone liste les joueurs connectes avec leur numero.
-- false = il faut connaitre le numero de quelqu'un pour le joindre (on se le
-- donne en jeu, par AirDrop ou de vive voix). Choix du serveur : pas d'annuaire.
C.PublicDirectory = false

-- Haut-parleur pendant un appel : les joueurs a moins de cette distance (unites
-- Source) de celui qui l'active entendent l'interlocuteur.
C.SpeakerRange = 220

-- Version affichee dans Reglages > A propos.
C.Version = "1.0.0"

