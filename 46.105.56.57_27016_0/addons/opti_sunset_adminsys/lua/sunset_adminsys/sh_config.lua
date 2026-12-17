-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/sh_config.lua
SAdmin = SAdmin or {}
SAdmin.Config = SAdmin.Config or {}
 
-- Admin ranks configuration
SAdmin.Config.AdminRanks = {

    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true

}

-- Touch to open the admin menu
SAdmin.Config.OpenAdminMenuKey = KEY_F7

-- Distance configuration
SAdmin.Config.DistanceConfig = {

    ["PlayerHUD"] = {
        ["showId"] = 4500 ^ 2,
        ["showHUD"] = 4500 ^ 2
    },
    ["AdminMenu"] = {
        ["playerzone"] = 1500 ^ 2
    }

}

-- Colors available for the staffs in mod
SAdmin.Config.ColorsStaffs = {

    [1] = Color(255, 229, 0),
    [2] = Color(255, 0, 0),
    [3] = Color(0, 119, 255),
    [4] = Color(0, 255, 0),
    [5] = Color(255, 0, 255),
    [6] = Color(0, 255, 255),
    [7] = Color(255, 255, 0),
    [8] = Color(255, 255, 255),
    [9] = Color(0, 0, 0)

}

-- Position of the admin mod HUD
SAdmin.Config.HUDPosition = {
    ["x"] = 1600,
    ["y"] = 960
}

-- Enable/Disable the collision between the admins and the players
SAdmin.Config.DisableCollisionPlayers = true

-- Enable/Disable the logs System (with bLogs)
SAdmin.Config.EnableLogsSystem = true

-- Enable/Disable the admin mod HUD
SAdmin.Config.EnableAdminModHUD = true

-- Enable the Wallhack HUD for the admin mod
SAdmin.Config.EnableWallhackHUD = true

-- Affiche un indicateur "NEW" à côté des pseudos des joueurs récents
-- (dans le wallhack HUD du staffmod)
SAdmin.Config.EnableNewPlayerTag = true

-- En dessous de ce temps de jeu TOTAL (en secondes), un joueur est marqué "NEW".
-- Le temps de jeu est lu depuis SAM (sam_get_play_time). Les bots sont
-- TOUJOURS marqués "NEW" (pratique pour tester sans vrais joueurs).
SAdmin.Config.NewPlayerTime = 24 * 60 * 60 -- 24 heures

-- Admin model set when the player is in the admin mod
SAdmin.Config.AdminModel = "models/player/anon/anon.mdl"

-- Position of the City center
SAdmin.Config.PosCityCenter = Vector(-4618.170898, -6289.580078, 72.031250)

-- Position of the admin zone
-- (ne sert plus que si les salles admin ci-dessous ne peuvent pas apparaître, ex. modèle absent)
SAdmin.Config.PosAdminZone = Vector(-800.504578, -3552.378906, 896.031250)

-- Salles admin (tribunal, models/props/sunset/salle_admin_v2.mdl), posées toutes seules au démarrage
-- et après un nettoyage de la map. Sous le terrain de rp_rockford_v2b, sur le sol en brush à z = -512 :
-- volume vérifié sur la BSP (aucun mur, clip, trigger ni displacement dans la salle, terrain au moins
-- 54 u au-dessus du sommet du dôme de ciel). Centres à ~1400 u l'un de l'autre : la voix (550 u) ne passe pas d'une
-- salle à l'autre, et sv_salles.lua coupe en plus la voix entre une salle et le reste de la map.
-- pos = origine du modèle (le centre de la salle est à +0.8 / +0.4, son sol 187.5 u plus bas).
SAdmin.Config.SallesAdmin = {
    { pos = Vector(2609.23, -1590.38, -309.5), ang = Angle(0, 0, 0) },
    { pos = Vector(1969.23, -2838.38, -309.5), ang = Angle(0, 0, 0) },
    { pos = Vector(1201.23, -1654.38, -309.5), ang = Angle(0, 0, 0) },
}

-- Lumière des salles : la map n'éclaire pas sous le terrain (noir complet), l'éclairage est donc
-- imposé côté client à la salle, aux joueurs et à l'arme en main quand on est dedans.
SAdmin.Config.SalleLumiere = {
    Haut = Vector(0.46, 0.48, 0.53),    -- lumière qui vient du plafond (valeurs linéaires, 1 = très fort)
    Cotes = Vector(0.27, 0.28, 0.32),
    Bas = Vector(0.13, 0.14, 0.17),
    -- lampes : x vers l'estrade du juge, z au-dessus du sol de la salle
    Lampes = {
        { pos = Vector(0, 0, 250), couleur = Vector(0.55, 0.58, 0.65), demi = 320, zero = 700 },
        { pos = Vector(285, 0, 190), couleur = Vector(0.35, 0.38, 0.45), demi = 220, zero = 450 },
    },
}

-- Enable/Disable the change of the player's model color
SAdmin.Config.ChangeModelColor = true

-- Hours who the coins system doesn't work
SAdmin.Config.HoursDontWork = {
    ["02"] = true,
    ["03"] = true,
    ["04"] = true,
    ["05"] = true,
    ["06"] = true,
    ["07"] = true,
    ["08"] = true,
    ["09"] = true,
    ["10"] = true,
    ["11"] = true,
    ["12"] = true
}

-- Amount of suncoins a administrator can win in staffmod
SAdmin.Config.AmountWinSuncoins = 10

-- Tickets de JOUEURS (différents) à prendre en charge pendant la période
-- pour toucher AmountWinSuncoins. En dessous : rien, le compteur repart à zéro.
SAdmin.Config.TicketsForCoins = 5

-- Time between every souncoins give to a administrator
-- (temps de service RÉEL : ni AFK, ni zone /afk, ni heures HoursDontWork)
SAdmin.Config.TimeBetweenGive = 60 * 60

-- AFK cumulé toléré sur une même période de TimeBetweenGive (en secondes).
-- Au-delà, la période en cours est perdue et le compteur repart de zéro.
-- Les minutes d'inactivité AVANT la détection AFK (AdminModAFKDelay) comptent
-- comme de l'AFK. 0 = aucune tolérance.
SAdmin.Config.MaxAFKPerPeriod = 10 * 60

-- Command to open a new report
SAdmin.Config.ReportCommand = {
    ["/report"] = true,
    ["/ticket"] = true,
    ["///"] = true
}

-- Limit of reports per time
SAdmin.Config.ReportLimit = 1

-- Used icons in the addon
SAdmin.Config.ImgurIcons = {
    ["sadmin_adminmod"] = "https://i.imgur.com/Nta6OYC.png"
}

--[[ ------------------------------------------------------------------------
    Blocage des pouvoirs administratifs HORS staffmod

    Tant qu'un membre du staff n'est pas en service (F7), il redevient un
    joueur normal : plus aucune commande SAM, plus de noclip, plus de physgun
    sur les joueurs, plus d'armes admin. Le but est d'empêcher l'utilisation
    des permissions pendant le RP.
------------------------------------------------------------------------- ]]

-- Active (ou non) tout le système de blocage
SAdmin.Config.EnableBlockPowersOutsideAdminMod = true

-- Durée minimale (en secondes) à passer en staffmod avant de pouvoir le
-- quitter : évite de se mettre en service le temps d'une action puis d'en
-- ressortir aussitôt. 0 pour désactiver. Les superadmins n'y sont pas soumis.
SAdmin.Config.MinAdminModDuration = 5 * 60

-- AFK en staffmod : au bout de ce temps sans aucune action (touche, souris,
-- chat), le staff passe AFK : suncoins staff gelés, avertissement à l'écran,
-- et son temps d'AFK (compté à partir de ce moment) part sur Discord dès
-- qu'il reprend, quitte le service ou se déconnecte. 0 pour désactiver.
SAdmin.Config.AdminModAFKDelay = 5 * 60

-- Rangs non soumis à la détection d'AFK (vide = tout le monde en staffmod)
SAdmin.Config.AdminModAFKExemptRanks = {}

-- Rangs qui ne sont JAMAIS bloqués. Les superadmins sont de toute façon
-- toujours dispensés (héritage des rangs SAM compris) : pour eux rien ne change.
SAdmin.Config.AdminModExemptRanks = {
    ["superadmin"] = true
}

-- Rangs bloqués EN PLUS des rangs staff de SAdmin.Config.AdminRanks.
-- À n'utiliser que pour un rang qui a des permissions admin SANS pouvoir
-- passer en staffmod : il perdra ces permissions en permanence.
SAdmin.Config.AdminModBlockedRanks = {}

-- Coupe aussi IsAdmin() hors staffmod. C'est ce qui bloque les pouvoirs des
-- addons qui ne passent PAS par les permissions SAM (noclip du gamemode,
-- armes admin d'autres addons, etc.).
-- À repasser en false si un addon se comporte mal pour le staff hors service.
SAdmin.Config.BlockIsAdminOutsideAdminMod = true

-- Commandes SAM laissées disponibles hors staffmod, même si elles sont
-- réservées au staff. Exemple : ["menu"] = true
-- (les commandes ouvertes à tous les joueurs ne sont jamais bloquées)
SAdmin.Config.CommandsAllowedOutsideAdminMod = {}

-- Permissions SAM laissées disponibles hors staffmod. Par défaut on laisse
-- passer ce qui sert à ÊTRE PRÉVENU : le staff doit pouvoir voir qu'on
-- l'appelle avant de se mettre en service.
SAdmin.Config.PermissionsAllowedOutsideAdminMod = {
    ["see_admin_chat"] = true,
    ["command_notify"] = true
}

-- Permissions bloquées hors staffmod EN PLUS de celles trouvées
-- automatiquement (toute permission SAM dont le rang minimum n'est pas
-- "user" est considérée comme un pouvoir de staff).
SAdmin.Config.PermissionsBlockedOutsideAdminMod = {}

-- Privilèges FAdmin (et privilèges CAMI auxquels FAdmin répond) laissés
-- disponibles hors staffmod. Même logique que plus haut : on garde ce qui
-- sert à être prévenu, pas ce qui sert à agir.
SAdmin.Config.FAdminPrivilegesAllowedOutsideAdminMod = {
    ["AdminChat"] = true,
    ["SeeAdmins"] = true,
    ["Message"] = true,
    ["MOTDPage"] = true,
    ["FAdminCredits"] = true
}

-- Privilèges bloqués SANS notification ni log. Certains addons vérifient un
-- privilège en boucle (FPP teste chaque prop touché) : inutile de spammer.
-- Tous les privilèges "FPP_*" sont déjà silencieux automatiquement.
SAdmin.Config.SilentPrivilegesOutsideAdminMod = {}

--[[ ------------------------------------------------------------------------
    Droits accordés au staff EN SERVICE

    Le staffmod est la seule source de vérité : en service, un rang de
    SAdmin.Config.AdminRanks a ces droits, quelle que soit la façon dont SAM,
    FAdmin ou gProtect sont configurés pour ce rang. Sans ça, chaque nouveau
    rang créé devait être déclaré à la main dans TROIS systèmes -- c'est
    exactement ce qui était arrivé aux rangs intermédiaires (seuls "modo" et
    "admin" pouvaient porter les props et les voitures des joueurs).
------------------------------------------------------------------------- ]]

-- Privilèges CAMI accordés en service (vérifications sans cible uniquement :
-- avec une cible, FAdmin doit garder son contrôle d'immunité).
SAdmin.Config.PrivilegesGrantedInService = {
    ["FPP_TouchOtherPlayersProps"] = true
}

-- En service, gProtect laisse le staff prendre au physgun les props des
-- joueurs et les véhicules, même si son rang n'est pas dans les listes du
-- tableau de bord gProtect. Ses protections anti-abus valables pour tout le
-- monde (prop déjà tenu par quelqu'un, entités bloquées) restent appliquées.
SAdmin.Config.GrantGProtectPhysgunInService = true

-- DON'T TOUCH THIS --
-- DON'T TOUCH THIS --
-- DON'T TOUCH THIS --

SAdmin.GlobalVars = SAdmin.GlobalVars or {}
SAdmin.GlobalVars.bShowNames = SAdmin.GlobalVars.bShowNames or true
SAdmin.GlobalVars.bGetPlayersZone = SAdmin.GlobalVars.bGetPlayersZone or false
SAdmin.GlobalVars.bHideTakenTickets = SAdmin.GlobalVars.bHideTakenTickets or false
