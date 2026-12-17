-- oink.industries
-- lua source: addons/opti_sunset_hud/lua/sunset_hud/sh_config.lua
SHUD = SHUD or {}
SHUD.Config = SHUD.Config or {}

-- Cursor image
SHUD.Config.CursorImage = Material("mkprod_minimap/cursor.png")

-- Z position of the break point (where the floor is changing)
SHUD.Config.BreakPosZ = 10000

-- Key to open the map menu
SHUD.Config.MapOpenKey = KEY_M

-- Show the real name of a player on a door
SHUD.Config.ShowDoorOwner = true

-- Distance to see the text on a door
SHUD.Config.DoorTextDistance = 300

-- Minimap position on the screen
SHUD.Config.PosX = 20
SHUD.Config.PosY = 870

-- Minimap size on the screen
SHUD.Config.SizeX = 280
SHUD.Config.SizeY = 176

-- Zoom on the map
SHUD.Config.Zoom = 1

-- Offsets configurations (do not touch if you don't know what you are doing)
SHUD.Config.OffsetX = -50
SHUD.Config.OffsetY = -50

-- Enable the Informations HUD
SHUD.Config.EnableInfosHUD = true

-- Avis de recherche facon GTA (etoiles + motif + compte a rebours), affiche au
-- joueur recherche par la police, sous la barre d'infos.
SHUD.Config.EnableWantedHUD = true

-- Position verticale (sur une base 1080p) et echelle du bandeau
SHUD.Config.WantedHUDPosY = 80
SHUD.Config.WantedHUDScale = 1.5

-- Duree d'une recherche, en secondes. DOIT correspondre a GM.Config.wantedtime
-- (darkrpmodification/lua/darkrp_config/settings.lua) : c'est elle qui sert de
-- reference pour vider les etoiles au fil du temps.
SHUD.Config.WantedHUDDuration = 300

-- Etoiles de recherche au-dessus de la tete des joueurs, avec les autres icones
SHUD.Config.EnableWantedStars3D = true

SHUD.Config.WantedHUDTitle = "RECHERCHÉ PAR LA POLICE"
SHUD.Config.WantedHUDNoReason = "Motif non precise"

-- Barre d'infos : marge depuis le haut de l'écran (la barre est centrée en X)
SHUD.Config.InfosHUDPosY = 14

-- Facteur d'échelle de la barre d'infos (hauteur, texte, icônes, marges).
-- 1 = taille d'origine, 1.5 = +50 %. La barre reste auto-centrée.
SHUD.Config.InfosHUDScale = 1.5

-- Contenu de l'annonce "boutique" (call to action), diffusée automatiquement
-- toutes les demie-heures pile (cf. server/sv_announce.lua).
-- Le texte est codé ici (Lua) -> les accents s'affichent correctement.
SHUD.Config.BoutiqueAnnounce = {
    title  = "DÉCOUVRE NOTRE BOUTIQUE",
    url    = "sunsetgames.fr/boutique-easyrp",
    key    = "F1",
    offers = "Armes Perm / Voitures / VIP / Caisse / etc.",
}

-- Hauteur du logo affiché dans le coin haut-droite
SHUD.Config.LogoHeight = 200

-- Recadrage (crop) vertical du logo en fraction (0 = rien, 0.25 = 25% retirés).
-- Le PNG du logo a du vide en haut/bas : on le coupe pour coller le logo en haut.
SHUD.Config.LogoCropTop    = 0.22
SHUD.Config.LogoCropBottom = 0.22

-- Marge depuis le haut de l'écran pour le logo
SHUD.Config.LogoTopY = 6

-- (InfosHUDPosX / InfosHUDSize ne sont plus utilisés : la barre est auto-centrée)
SHUD.Config.InfosHUDPosX = 1590
SHUD.Config.InfosHUDSize = 300

-- Color of the sidebar
SHUD.Config.SidebarColor = Color(10, 167, 214)

-- Logo du serveur affiché en haut du panneau d'infos (le même que le menu F4).
-- On reprend automatiquement celui du F4 s'il est dispo, sinon URL par défaut.
SHUD.Config.LogoImgur = (SF4 and SF4.Config and SF4.Config.LogoImgur) or "https://i.imgur.com/o0W9WLl.png"

-- Libellés "jolis" des grades affichés dans le chip du panneau d'infos.
-- Les grades absents de cette table affichent GradeDefaultLabel.
SHUD.Config.GradeLabels = {
    -- Staff (usergroups SAM)
    ["superadmin"]       = "Fondateur",
    ["responsablestaff"] = "Responsable Staff",
    ["adminsnr"]         = "Admin Senior",
    ["admin"]            = "Admin",
    ["adminjnr"]         = "Admin Junior",
    ["chefmodo"]         = "Chef Modérateur",
    ["supermodo"]        = "Super Modérateur",
    ["modosnr"]          = "Modérateur Senior",
    ["modo"]             = "Modérateur",
    ["modojnr"]          = "Modérateur Junior",
    ["modostg"]          = "Modérateur Stagiaire",
    -- VIP
    ["vipor"]            = "VIP Or",
    ["vipdiamond"]       = "VIP Diamant",
    ["viplegendary"]     = "VIP Légendaire",
}
SHUD.Config.GradeDefaultLabel = "Joueur"

-- Enable the 3D Name
SHUD.Config.Enable3DName = true

-- Enable the 3D Speaking
SHUD.Config.Enable3DSpeaking = true

-- Enable the 3D Writing 
SHUD.Config.Enable3DWritting = true

-- Enable the VIP Star
-- Icone VIP, a gauche du nom RP
SHUD.Config.EnableVIPStar = true

-- Icone de staff au-dessus de la tete : retiree du plaque-nom, ce reglage n'a plus
-- d'effet (RanksAdmin sert toujours a l'accent du panneau d'infos).
SHUD.Config.EnableAdminIcon = false

-- Enable the Weapon License
-- Icone de licence d'arme, a droite du nom RP. Desactivee le 24/09/2026 : le permis
-- se montre avec la carte "Permis de port d'arme" (addon sunseteasy_ppa).
SHUD.Config.EnableLicenseWeapon = false

-- Ranks VIPs on the server (étoile VIP au-dessus de la tête + accent panneau)
SHUD.Config.RanksVIPs = {
    ["vipor"] = true,
    ["vipdiamond"] = true,
    ["viplegendary"] = true,
}

-- Ranks Admin/Staff on the server (icône admin au-dessus de la tête + accent panneau)
SHUD.Config.RanksAdmin = {
    ["superadmin"]       = true, -- owner, au-dessus du staff
    ["responsablestaff"] = true,
    ["adminsnr"]         = true,
    ["admin"]            = true,
    ["adminjnr"]         = true,
    ["chefmodo"]         = true,
    ["supermodo"]        = true,
    ["modosnr"]          = true,
    ["modo"]             = true,
    ["modojnr"]          = true,
    ["modostg"]          = true,
}

-- Distance between the localPlayer and the Player
SHUD.Config.Distance3D = 250 ^ 2

-- Imgurs Link config
SHUD.Config.ImgurLinks = {

    ["hud_cursor"] = "https://i.imgur.com/IlIz9K4.png",
    ["hud_minimap_bottom"] = "https://i.imgur.com/7lHyl15.png",
    ["hud_minimap_top"] = "https://i.imgur.com/7lHyl15.png",

    ["hud_identity"] = "https://i.imgur.com/IeSVVTD.png",
    ["hud_money"] = "https://i.imgur.com/rJ4clv6.png",
    ["hud_bank"] = "https://i.imgur.com/nM2UHLR.png",
    ["hud_license"] = "https://i.imgur.com/0UUTRkl.png",
    ["hud_vip"] = "https://i.imgur.com/Mfkvdb9.png",
    ["hud_admin"] = "https://i.imgur.com/Nta6OYC.png"
}

-- Blips config on the map
SHUD.Config.BlipsMap = {
    {
        sName = "Mairie",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/98LcE76.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-4638.644531, -5857.780762, 128.031250)
    },
    {
        sName = "Poste de Police",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/k2p45vm.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-8962.947266, -5860.008789, 72.031250)
    },
    {
        sName = "Concessionaire",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ebp5W6B.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-4100.107422, -1145.566528, 64.031250)
    },
    {
        sName = "Mécanicien",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/1LfDCor.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-7045.132324, 88.420685, 72.031250)
    },
    {
        sName = "Banque",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ccsLv1y.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-2964.724854, -2966.097412, 96.028336)
    },
    {
        sName = "Hopital",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ofHSvLc.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-478.639832, -5860.395996, 128.031250)
    },
    {
        sName = "Restaurant",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/9yi38zR.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(603.076294, 2215.909424, 608.031250)
    },
}
