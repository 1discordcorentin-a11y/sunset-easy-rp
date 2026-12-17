-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_config/settings.lua
--[[-------------------------------------------------------------------------
Paramètres de configuration de DarkRP.
-----------------------------------------------------------------------------

Voici le fichier des paramètres de DarkRP. Tous les paramètres de DarkRP y sont listés.

Attention :
S'il manque des paramètres dans ce fichier (par exemple après une mise à jour), DarkRP utilise leur valeur par défaut.
Inutile donc de mettre ce fichier à jour. Si un nouveau paramètre apparaît, vous pouvez l'ajouter ici vous-même.
---------------------------------------------------------------------------]]


--[[
Paramètres activés / désactivés.
Valeur : true (activé) ou false (désactivé).
]]

-- voice3D - Active/désactive la voix en 3D (spatialisée).
GM.Config.voice3D                       = true
-- AdminsCopWeapons - Active/désactive l'apparition des admins avec les armes de police.
GM.Config.AdminsCopWeapons              = false
-- adminBypassJobCustomCheck - Autorise ou non un admin à forcer un métier même quand son customCheck renvoie false.
GM.Config.adminBypassJobRestrictions    = true
-- Acts/Taunts - Active/désactive les provocations (ex. : act salute).
GM.Config.allowActs                     = false
-- Autorise les joueurs à échanger leur métier entre eux.
GM.Config.allowjobswitch                = true
-- allowrpnames - Autorise les joueurs à choisir leur nom RP avec la commande /rpname.
GM.Config.allowrpnames                  = false
-- allowsprays - Active/désactive les sprays sur le serveur.
GM.Config.allowsprays                   = false
-- allowvehicleowning - Active/désactive la possession de véhicules par les joueurs.
GM.Config.allowvehicleowning            = true
-- allowvnocollide - Active/désactive le no-collide sur les véhicules (sécurité).
GM.Config.allowvnocollide               = false
-- alltalk - Activé : chat global ; désactivé : chat local.
GM.Config.alltalk                       = false
-- antimultirun - Empêche de rejoindre votre ou vos serveurs deux fois avec le même compte.
GM.Config.antimultirun                  = true
-- autovehiclelock - Active/désactive le verrouillage automatique d'un véhicule quand un joueur en sort.
GM.Config.autovehiclelock               = false
-- babygod - Les joueurs apparaissent invincibles quelques secondes (évite le spawn kill).
GM.Config.babygod                       = true
-- canforcedooropen - Permet ou non de forcer une porte non achetable (crochet, bélier, etc.).
GM.Config.canforcedooropen              = true
-- chatsounds - Des sons sont joués quand certaines phrases sont dites dans le chat.
GM.Config.chatsounds                    = false
-- chiefjailpos - Autorise le chef de la police à définir les positions de prison.
GM.Config.chiefjailpos                  = false
-- cit_propertytax - Active/désactive la taxe foncière réservée aux citoyens.
GM.Config.cit_propertytax               = false
-- copscanunfreeze - Autorise ou non les policiers à dégeler les props des autres.
GM.Config.copscanunfreeze               = false
-- copscanunweld - Autorise ou non les policiers à dessouder les props des autres.
GM.Config.copscanunweld                 = false
-- cpcanarrestcp - Autorise ou non les policiers à arrêter d'autres policiers.
GM.Config.cpcanarrestcp                 = true
-- currencyLeft - Position du symbole monétaire : true à gauche, false à droite.
GM.Config.currencyLeft                  = true
-- customjobs - Active/désactive la commande /job (nom de métier personnalisé).
GM.Config.customjobs                    = false
-- customspawns - Active/désactive les points d'apparition personnalisés.
GM.Config.customspawns                  = true
-- deathblack - L'écran devient noir ou non à la mort.
GM.Config.deathblack                    = false
-- showdeaths - Affiche les morts en haut à droite de l'écran de tout le monde.
GM.Config.showdeaths                    = true
-- deadtalk - Permet ou non de parler et d'utiliser les commandes une fois mort.
GM.Config.deadtalk                      = false
-- deadvoice - Permet ou non de parler au micro une fois mort.
GM.Config.deadvoice                     = false
-- deathpov - Les joueurs voient ou non leur mort à la première personne.
GM.Config.deathpov                      = false
-- decalcleaner - Active/désactive le nettoyage des décalques (impacts, sang) de tous les joueurs.
GM.Config.decalcleaner                  = false
-- disallowClientsideScripts - Interdit les scripts côté client (utiles pour personnaliser le HUD ou aider à construire).
GM.Config.disallowClientsideScripts     = true
-- doorwarrants - Exige ou non un mandat pour entrer dans une propriété.
GM.Config.doorwarrants                  = false
-- dropmoneyondeath - Les joueurs lâchent ou non de l'argent à leur mort.
GM.Config.dropmoneyondeath              = false
-- droppocketarrest - Les joueurs lâchent ou non le contenu de leur poche quand ils sont arrêtés.
GM.Config.droppocketarrest              = false
-- droppocketdeath - Les joueurs lâchent ou non le contenu de leur poche à leur mort.
GM.Config.droppocketdeath               = false
-- dropweapondeath - Les joueurs lâchent ou non leur arme en main à leur mort.
GM.Config.dropweapondeath               = false
-- Les joueurs peuvent-ils lâcher les armes avec lesquelles ils apparaissent ?
GM.Config.dropspawnedweapons            = false
-- dynamicvoice - Seules les personnes dans la même pièce que vous entendent votre micro.
GM.Config.dynamicvoice                  = true
-- earthquakes - Active/désactive les tremblements de terre.
GM.Config.earthquakes                   = false
-- enablebuypistol - Active/désactive la commande /buy.
GM.Config.enablebuypistol               = false
-- enforceplayermodel - Impose ou non aux joueurs le modèle de personnage de leur métier.
GM.Config.enforceplayermodel            = true
-- globalshow - Affiche ou non les infos des joueurs au-dessus de leur tête.
GM.Config.globalshow                    = false
-- ironshoot - Oblige ou non à viser pour tirer.
GM.Config.ironshoot                     = true
-- showjob - Affiche ou non le métier d'un joueur au-dessus de sa tête.
GM.Config.showjob                       = true
-- letters - Active/désactive l'écriture de lettres (à la main ou à la machine).
GM.Config.letters                       = true
-- license - Oblige ou non à avoir un permis pour ramasser des armes.
GM.Config.license                       = false
-- lockdown - Autorise ou non le maire à déclencher un couvre-feu.
GM.Config.lockdown                      = true
-- lockpickfading - Autorise ou non le crochetage des fading doors.
GM.Config.lockpickfading                = true
-- logging - Active/désactive la journalisation de tout ce qui se passe.
GM.Config.logging                       = true
-- lottery - Autorise ou non le maire à lancer des loteries.
GM.Config.lottery                       = true
-- showname - Affiche ou non le nom d'un joueur au-dessus de sa tête.
GM.Config.showname                      = true
-- showhealth - Affiche ou non la vie d'un joueur au-dessus de sa tête.
GM.Config.showhealth                    = false
-- needwantedforarrest - Les policiers ne peuvent arrêter que les joueurs recherchés.
GM.Config.needwantedforarrest           = false
-- noguns - Interdit les armes et les vendeurs d'armes.
GM.Config.noguns                        = false
-- norespawn - Activé : les joueurs ne réapparaissent pas quand ils changent de métier.
GM.Config.norespawn                     = false
-- keepPickedUp - Les joueurs gardent ou non les armes ramassées en changeant de métier.
GM.Config.keepPickedUp                  = false
-- instantjob - Réapparition immédiate au changement de métier (quand norespawn vaut false).
GM.Config.instantjob                    = true
-- npcarrest - Autorise ou non l'arrestation des PNJ.
GM.Config.npcarrest                     = false
-- ooc - Active ou non les balises HRP (OOC).
GM.Config.ooc                           = true
-- propertytax - Active/désactive la taxe foncière.
GM.Config.propertytax                   = false
-- proppaying - Les joueurs paient ou non pour faire apparaître des props.
GM.Config.proppaying                    = false
-- propspawning - Active/désactive l'apparition de props. S'applique aussi aux admins.
GM.Config.propspawning                  = true
-- removeclassitems - Supprime ou non les cargaisons, micro-ondes, etc. quand le joueur change de métier.
GM.Config.removeclassitems              = true
-- removeondisconnect - Supprime ou non les cargaisons, micro-ondes, etc. quand le joueur se déconnecte.
GM.Config.removeondisconnect            = true
-- respawninjail - Les joueurs réapparaissent ou non en prison s'ils meurent pendant leur peine.
GM.Config.respawninjail                 = true
-- restrictallteams - Activé : les joueurs restent citoyens tant qu'un admin ne les autorise pas.
GM.Config.restrictallteams              = false
-- restrictbuypistol - Réserve la commande /buy aux vendeurs d'armes.
GM.Config.restrictbuypistol             = false
-- restrictdrop - Limite les armes que l'on peut lâcher. Activé : les armes issues de cargaisons ne peuvent pas être lâchées.
GM.Config.restrictdrop                  = false
-- revokeLicenseOnJobChange - Retire ou non les permis quand un joueur change de métier.
GM.Config.revokeLicenseOnJobChange      = true
-- shouldResetLaws - Remet ou non les lois par défaut quand le maire change.
GM.Config.shouldResetLaws               = false
-- strictsuicide - Les joueurs réapparaissent ou non à l'endroit de leur suicide.
GM.Config.strictsuicide                 = false
-- telefromjail - Active/désactive la téléportation à la sortie de prison.
GM.Config.telefromjail                  = true
-- teletojail - Active/désactive la téléportation en prison.
GM.Config.teletojail                    = true
-- unlockdoorsonstart - Déverrouille ou non toutes les portes au lancement de la carte.
GM.Config.unlockdoorsonstart            = false
-- voiceradius - Active/désactive le chat vocal local (portée limitée).
GM.Config.voiceradius                   = true
-- tax - Les joueurs paient ou non un impôt sur leur portefeuille.
GM.Config.wallettax                     = false
-- wantedrespawn - Les joueurs restent ou non recherchés après leur réapparition.
GM.Config.wantedrespawn                 = false
-- wantedsuicide - Autorise ou non le suicide quand on est recherché par la police.
GM.Config.wantedsuicide                 = false
-- realisticfalldamage - Active/désactive les dégâts de chute réalistes. Mettre mp_falldamage à 1 prend le dessus.
GM.Config.realisticfalldamage           = true
-- printeroverheat - L'imprimante à billets par défaut peut surchauffer d'elle-même ou non.
GM.Config.printeroverheat               = true
-- weaponCheckerHideDefault - Masque les armes par défaut lors d'une fouille.
GM.Config.weaponCheckerHideDefault      = true
-- weaponCheckerHideNoLicense - Masque les armes qui ne nécessitent pas de permis lors d'une fouille.
GM.Config.weaponCheckerHideNoLicense    = false

--[[
Paramètres à valeur
]]
-- adminnpcs - Qui peut faire apparaître des PNJ. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminnpcs                     = 2
-- adminsents - Qui peut faire apparaître des SENT. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminsents                    = 2
-- adminvehicles - Qui peut faire apparaître des véhicules. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminvehicles                 = 2
-- adminweapons - Qui peut faire apparaître des armes : 0 = admins seulement, 1 = superadmins seulement, 2 = personne, 3 = tout le monde
GM.Config.adminweapons                  = 2
-- arrestspeed - Vitesse maximale d'un joueur arrêté.
GM.Config.arrestspeed                   = 120
-- babygodtime - Durée de l'invincibilité à l'apparition.
GM.Config.babygodtime                   = 5
-- chatsoundsdelay - Délai avant qu'un joueur puisse de nouveau déclencher un son depuis le chat.
-- Laissez au moins quelques secondes pour éviter le spam de sons. 0 pour désactiver.
GM.Config.chatsoundsdelay               = 5
-- deathfee - Somme d'argent lâchée à la mort.
GM.Config.deathfee                      = 500
-- decaltimer - Délai de nettoyage des décalques côté client (en secondes).
GM.Config.decaltimer                    = 120
-- demotetime - Nombre de secondes avant de pouvoir reprendre un métier après en avoir été rétrogradé.
GM.Config.demotetime                    = 600
-- doorcost - Prix d'une porte.
GM.Config.doorcost                      = 30
-- entremovedelay - Délai avant la suppression d'une entité achetée après une déconnexion.
GM.Config.entremovedelay                = 0
-- gunlabweapon - Arme produite par la fabrique d'armes.
GM.Config.gunlabweapon                  = "weapon_p2282"
-- jailtimer - Durée de la prison (en secondes).
GM.Config.jailtimer                     = 120
-- lockdowndelay - Délai que le maire doit attendre avant de déclencher un nouveau couvre-feu.
GM.Config.lockdowndelay                 = 120
-- maxadvertbillboards - Nombre maximum de panneaux /advert qu'un joueur peut poser.
GM.Config.maxadvertbillboards           = 0
-- maxCheques - Nombre maximum de chèques qu'un joueur peut faire.
GM.Config.maxCheques                    = 1
-- maxdoors - Nombre maximum de portes qu'un joueur peut posséder.
GM.Config.maxdoors                      = 15
-- maxdrugs - Nombre maximum de drogues.
GM.Config.maxdrugs                      = 0
-- maxfoods - Nombre maximum de plats par propriétaire de micro-ondes.
GM.Config.maxfoods                      = 2
-- maxfooditems - Nombre maximum d'aliments qu'un joueur peut acheter dans le menu F4.
GM.Config.maxfooditems                  = 20
-- maxlawboards - Nombre maximum de tableaux des lois que le maire peut poser.
GM.Config.maxlawboards                  = 2
-- maxletters - Nombre maximum de lettres.
GM.Config.maxletters                    = 1
-- maxlotterycost - Prix de participation maximum qu'un maire peut fixer pour une loterie.
GM.Config.maxlotterycost                = 250
-- maxvehicles - Nombre de véhicules qu'un joueur peut acheter.
GM.Config.maxvehicles                   = 5
-- microwavefoodcost - Prix de vente des plats du micro-ondes.
GM.Config.microwavefoodcost             = 50
-- gunlabguncost - Prix de départ d'une arme de la fabrique d'armes.
-- Le propriétaire de la fabrique peut le modifier.
GM.Config.gunlabguncost                 = 200
-- druglabdrugcost - Prix de départ de la drogue du laboratoire.
-- Le propriétaire du laboratoire peut le modifier.
GM.Config.druglabdrugcost               = 100
-- minlotterycost - Prix de participation minimum qu'un maire peut fixer pour une loterie.
GM.Config.minlotterycost                = 30
-- Les liasses de billets non ramassées disparaissent au bout de ce délai (en secondes). 0 pour désactiver.
GM.Config.moneyRemoveTime               = 600
-- mprintamount - Montant produit à chaque fois par l'imprimante à billets.
GM.Config.mprintamount                  = 250
-- normalsalary - Salaire de départ des nouveaux joueurs.
GM.Config.normalsalary                  = 45
-- npckillpay - Somme gagnée pour chaque PNJ tué.
GM.Config.npckillpay                    = 0
-- paydelay - Intervalle entre deux paies (en secondes).
GM.Config.paydelay                      = 120
-- pocketitems - Nombre d'objets que peut contenir la poche.
GM.Config.pocketitems                   = 10
-- pricecap - Prix maximum des objets (avec /price).
GM.Config.pricecap                      = 500
-- pricemin - Prix minimum des objets (avec /price).
GM.Config.pricemin                      = 50
-- propcost - Prix d'un prop (seulement si proppaying est activé).
GM.Config.propcost                      = 0
-- quakechance - Probabilité d'un tremblement de terre (plus c'est haut, plus c'est rare).
GM.Config.quakechance                   = 4000
-- respawntime - Nombre minimum de secondes à attendre avant de réapparaître.
GM.Config.respawntime                   = 1
-- changejobtime - Nombre minimum de secondes à attendre avant de changer de métier.
GM.Config.changejobtime                 = 10
-- runspeed - Vitesse de course maximale.
GM.Config.runspeed                      = 240
-- runspeedcp - Vitesse de course maximale des métiers de police.
GM.Config.runspeedcp                    = 245
-- searchtime - Durée de validité d'un mandat de perquisition (en secondes).
GM.Config.searchtime                    = 600
-- ShipmentSpamTime - Délai anti-spam entre deux apparitions de cargaisons.
GM.Config.ShipmentSpamTime              = 1
-- shipmentspawntime - Nombre de secondes avant qu'une cargaison apparaisse.
GM.Config.shipmentspawntime             = 5
-- startinghealth - Vie à l'apparition.
GM.Config.startinghealth                = 100
-- startingmoney - Argent dans le portefeuille à la toute première connexion.
GM.Config.startingmoney                 = 100000
-- stunstickdamage - Dégâts de la matraque électrique sur les entités.
-- Entre 0 et 1 : dégâts relatifs (1 retire toute la vie de l'entité).
-- Au-dessus de 1 : dégâts absolus.
GM.Config.stunstickdamage               = 1000
-- vehiclecost - Prix pour devenir propriétaire d'un véhicule.
GM.Config.vehiclecost                   = 40
-- wallettaxmax - Pourcentage d'impôt maximum.
GM.Config.wallettaxmax                  = 5
-- wallettaxmin - Pourcentage d'impôt minimum.
GM.Config.wallettaxmin                  = 1
-- wallettaxtime - Intervalle en secondes entre deux prélèvements d'impôt. Nécessite un redémarrage du serveur.
GM.Config.wallettaxtime                 = 600
-- wantedtime - Durée d'un avis de recherche (en secondes).
GM.Config.wantedtime                    = 300
-- walkspeed - Vitesse de marche maximale.
GM.Config.walkspeed                     = 160
-- falldamagedamper - Atténuation des dégâts de chute réalistes. 15 par défaut. Plus c'est bas, plus ça fait mal.
GM.Config.falldamagedamper              = 15
-- falldamageamount - Dégâts de base d'une chute (dégâts de chute fixes). 10 par défaut.
GM.Config.falldamageamount              = 10
-- printeroverheatchance - Probabilité de surchauffe d'une imprimante. Plus c'est haut, plus c'est rare (minimum 3, 22 par défaut).
GM.Config.printeroverheatchance         = 22
-- printerreward - Récompense pour la destruction d'une imprimante à billets.
GM.Config.printerreward                 = 950

--[[---------------------------------------------------------------------------
Distances du chat
Distances en unités Source (à peu près des pouces)
---------------------------------------------------------------------------]]
GM.Config.talkDistance    = 250
GM.Config.whisperDistance = 90
GM.Config.yellDistance    = 550
GM.Config.meDistance      = 250
GM.Config.voiceDistance   = 550

--[[---------------------------------------------------------------------------
Autres paramètres
---------------------------------------------------------------------------]]

-- Classe des liasses de billets. Changez-la pour utiliser votre propre entité d'argent !
-- Remarque : l'entité doit gérer la méthode "Setamount" (ou la DTVar amount).
GM.Config.MoneyClass = "spawned_money"
-- Pour garder l'argent par défaut mais changer son modèle, c'est ici :
GM.Config.moneyModel = "models/props/cs_assault/money.mdl"
-- Son joué pour tous les joueurs quand un couvre-feu est déclenché.
-- Remarque : n'oubliez pas le dossier où se trouve le fichier son.
GM.Config.lockdownsound = "npc/overwatch/cityvoice/f_confirmcivilstatus_1_spkr.wav"

-- Thème d'interface de DarkRP. Mettre "default" pour le thème derma par défaut de GMod.
GM.Config.DarkRPSkin = "DarkRP"
GM.Config.currency = "€"
GM.Config.currencyThousandSeparator = ","
GM.Config.chatCommandPrefix = "/"
GM.Config.F1MenuHelpPage = "https://darkrp.miraheze.org/wiki/Main_Page"
GM.Config.F1MenuHelpPageTitle = "Wiki DarkRP"

-- Son joué à chaque notification DarkRP
GM.Config.notificationSound = "buttons/lightswitch2.wav"

-- SteamID et rangs : les joueurs listés reçoivent ce rang à leur connexion.
GM.Config.DefaultPlayerGroups = {
    ["STEAM_0:0:00000000"] = "superadmin",
    ["STEAM_0:0:11111111"] = "admin",
}

-- Modules de cet addon qui sont désactivés.
GM.Config.DisabledCustomModules = {
    ["hudreplacement"] = false,
    ["extraf4tab"] = false,
}

-- Armes que les joueurs n'ont pas le droit de lâcher. Les armes à true ne peuvent pas être lâchées.
GM.Config.DisallowDrop = {
    ["arrest_stick"] = true,
    ["door_ram"] = true,
    ["gmod_camera"] = true,
    ["gmod_tool"] = true,
    ["keys"] = true,
    ["lockpick"] = true,
    ["med_kit"] = true,
    ["pocket"] = true,
    ["stunstick"] = true,
    ["unarrest_stick"] = true,
    ["weapon_keypadchecker"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_physgun"] = true,
    ["weaponchecker"] = true,
    ["tfa_acr"] = true,
    ["tfa_auga3"] = true,
    ["tfa_m416"] = true,
    ["tfa_l85"] = true,
    ["tfa_m4a1"] = true,
    ["tfa_minigun"] = true,
    ["tfa_m249lmg"] = true,
    ["tfa_pkm"] = true,
    ["tfa_glock"] = true,
    ["tfa_hk45"] = true,
    ["tfa_m29satan"] = true,
    ["tfa_luger"] = true,
    ["tfa_ithacam37"] = true,
    ["tfa_spas12"] = true,
    ["tfa_1887winchester"] = true,
    ["tfa_honeybadger"] = true,
    ["tfa_vector"] = true,
    ["tfa_mp40"] = true,
    ["tfa_thompson"] = true,
    ["weapon_r_handcuffs"] = true,
    ["vc_spikestrip_wep"] = true,
    ["vc_jerrycan"] = true,
    ["vc_wrench"] = true,
    ["weapon_catswep"] = true,
    ["weapon_dogswep"] = true,
    ["bandage"] = true,
    ["smedicmod_defrib"] = true,
    ["smedicmod_admindefrib"] = true,
    ["smedicmod_medkit"] = true,
    ["smedicmod_syrheal"] = true,
    ["smedicmod_syrpoison"] = true,
    ["mkfishs_rod"] = true,
    ["mkmecanic_wrench"] = true,
    ["weapon_357"] = true,
    ["weapon_ar2"] = true,
    ["weapon_bugbait"] = true,
    ["weapon_crossbow"] = true,
    ["weapon_crowbar"] = true,
    ["weapon_frag"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_pistol"] = true,
    ["weapon_rpg"] = true,
    ["weapon_shotgun"] = true,
    ["weapon_slam"] = true,
    ["weapon_smg1"] = true,
    ["weapon_stunstick"] = true,
    ["dps_weapon"] = true,
    ["weapon_stungun"] = true,
    ["bkeypads_cracker"] = true,
    ["bkeycard"] = true,
    ["tfa_ins2_arx160"] = true,
    ["weapon_squid_knife"] = true,
    ["weapon_neon_rifle"] = true,
    ["tfa_ins2_akvalentin"] = true,
    ["tfa_bat"] = true,
    ["tfa_cane"] = true,
    ["tfa_paddle"] = true,
    ["tfa_paddle2"] = true,
    ["tfa_pump"] = true,
    ["tfa_rose"] = true,
    ["tfa_roses"] = true,
    ["tfa_whip"] = true,
    ["tfa_whip2"] = true,
    ["tfa_wine"] = true,
    ["tfa_watergun"] = true,
    ["tfa_knif_pool_m"] = true,
    ["tfa_mw_aac_deepspace"] = true,
    ["tfa_ins2_warface_amp_dsr1_nikke_d"] = true,
    -- cocktails Molotov (sunseteasy_pompier) : ni /drop, ni coffre de gang
    ["weapon_sunseteasy_molotov"] = true,
    ["weapon_sunseteasy_pyromane"] = true,
}

-- Armes données à chaque apparition.
GM.Config.DefaultWeapons = {
    "keys",
    "weapon_physcannon",
    "gmod_camera",
    "gmod_tool",
    "weapon_physgun",
    "weapon_fists",
    "itemstore_pickup"
}

-- Remplacement des catégories.
-- REMARQUE : la catégorie se choisit dans le champ "category" de vos métiers, cargaisons, entités, munitions, pistolets et véhicules.
-- Ce tableau sert UNIQUEMENT à changer la catégorie des éléments _par défaut_ de DarkRP.
-- Il ne marche PAS pour vos propres éléments.
-- La catégorie doit exister dans darkrp_customthings/categories.lua, sinon ça ne marchera pas !
-- Les noms à gauche sont les noms internes des éléments de DarkRP : ne pas les traduire.
GM.Config.CategoryOverride = {
    jobs = {
        ["Citizen"]                             = "Citizens",
        ["Hobo"]                                = "Citizens",
        ["Gun Dealer"]                          = "Citizens",
        ["Medic"]                               = "Citizens",
        ["Civil Protection"]                    = "Civil Protection",
        ["Gangster"]                            = "Gangsters",
        ["Mob boss"]                            = "Gangsters",
        ["Civil Protection Chief"]              = "Civil Protection",
        ["Mayor"]                               = "Civil Protection",
    },
    entities = {
        ["Drug lab"]                            = "Other",
        ["Money printer"]                       = "Other",
        ["Gun lab"]                             = "Other",

    },
    shipments = {
        ["AK47"]                                = "Rifles",
        ["MP5"]                                 = "Rifles",
        ["M4"]                                  = "Rifles",
        ["Mac 10"]                              = "Other",
        ["Pump shotgun"]                        = "Shotguns",
        ["Sniper rifle"]                        = "Snipers",

    },
    weapons = {
        ["Desert eagle"]                        = "Pistols",
        ["Fiveseven"]                           = "Pistols",
        ["Glock"]                               = "Pistols",
        ["P228"]                                = "Pistols",
    },
    vehicles = {}, -- Il n'y a aucun véhicule par défaut.
    ammo = {
        ["Pistol ammo"]                         = "Other",
        ["Shotgun ammo"]                        = "Other",
        ["Rifle ammo"]                          = "Other",
    },
}

-- Armes données aux admins, en plus des armes par défaut, des armes du métier et de GM.Config.AdminsCopWeapons.
GM.Config.AdminWeapons = {
    "weapon_keypadchecker",
}

-- Lois par défaut : elles ne peuvent pas être modifiées en jeu.
GM.Config.DefaultLaws = {
    "Loi de la Ville de Sunset Easy RP",
}

GM.Config.PocketBlacklist = {
    ["fadmin_jail"] = true,
    ["meteor"] = true,
    ["door"] = true,
    ["func_"] = true,
    ["player"] = true,
    ["beam"] = true,
    ["worldspawn"] = true,
    ["env_"] = true,
    ["path_"] = true,
    ["prop_physics"] = true,
    ["money_printer"] = true,
    ["gunlab"] = true,
    ["prop_dynamic"] = true,
    ["prop_vehicle_prisoner_pod"] = true,
    ["keypad_wire"] = true,
    ["gmod_button"] = true,
    ["gmod_rtcameraprop"] = true,
    ["gmod_cameraprop"] = true,
    ["gmod_dynamite"] = true,
    ["gmod_thruster"] = true,
    ["gmod_light"] = true,
    ["gmod_lamp"] = true,
    ["gmod_emitter"] = true,
}

-- Ces armes sont considérées comme « légales » lors d'une fouille : elles ne sont pas confisquées.
-- Ce paramètre s'ajoute à GM.Config.weaponCheckerHideDefault et GM.Config.weaponCheckerHideNoLicense.
-- Le premier rend légales les armes par défaut (GM.Config.DefaultWeapons et, pour un admin, GM.Config.AdminWeapons) ainsi que les armes du métier.
-- Le second rend légales les armes de GM.NoLicense (voir licenseweapons.lua).
-- Même format que GM.Config.DisallowDrop.
GM.Config.noStripWeapons = {

}

-- Les entités listées ici ne sont pas supprimées quand un joueur change de métier.
-- Ne s'applique que si removeclassitems vaut true.
-- Remarque : une entité n'est supprimée que si le nouveau métier n'a pas le droit de l'avoir.
GM.Config.preventClassItemRemoval = {
    ["gunlab"] = false,
    ["microwave"] = false,
    ["spawned_shipment"] = false,
}

-- Propriétés du menu contextuel (clic droit) : true = autorisée. À false ou absente de la liste = bloquée.
GM.Config.allowedProperties = {
    remover = false,
    ignite = false,
    extinguish = false,
    keepupright = false,
    gravity = false,
    collision = false,
    skin = true,
    bodygroups = true,
}

--[[---------------------------------------------------------------------------
Menu F4
---------------------------------------------------------------------------]]
-- Masque (au lieu de griser) les objets que vous ne pouvez pas acheter et les métiers que vous ne pouvez pas prendre.
-- Masque dans tous les cas : pas assez d'argent, métier complet ou toute autre raison.
GM.Config.hideNonBuyable = false

-- Masque uniquement ce qui n'est pas pour votre métier (ou ce que le customCheck refuse).
-- Avec cette option à true et hideNonBuyable à false, vous VERREZ par exemple les objets trop chers pour vous,
-- mais pas les cargaisons du vendeur d'armes si vous êtes citoyen.
GM.Config.hideTeamUnbuyable = true

--[[---------------------------------------------------------------------------
Module AFK
---------------------------------------------------------------------------]]
-- Durée d'inactivité avant la rétrogradation.
GM.Config.afkdemotetime = 600
-- Empêche de passer AFK en boucle.
GM.Config.AFKDelay = 300

--[[---------------------------------------------------------------------------
Module des contrats (tueur à gages)
---------------------------------------------------------------------------]]
-- Prix minimum d'un contrat.
GM.Config.minHitPrice = 200
-- Prix maximum d'un contrat.
GM.Config.maxHitPrice = 50000
-- Distance minimum entre le tueur à gages et son client au moment de conclure le contrat.
GM.Config.minHitDistance = 150
-- Texte indiquant qu'on peut appuyer sur E sur le tueur à gages pour lui demander un contrat.
GM.Config.hudText = "Je suis tueur à gages.\nAppuyez sur E sur moi pour demander un contrat !"
-- Texte affiché au-dessus du tueur à gages quand il a un contrat.
GM.Config.hitmanText = "Contrat\naccepté !"
-- Délai de protection d'une cible (pour éviter qu'elle soit tuée en boucle).
GM.Config.hitTargetCooldown = 120
-- Délai avant qu'un client puisse commander un autre contrat (à partir de l'acceptation du contrat).
GM.Config.hitCustomerCooldown = 240

--[[---------------------------------------------------------------------------
Module de la faim
---------------------------------------------------------------------------]]
-- hungerspeed <Quantité> - Vitesse à laquelle les joueurs ont faim (2 par défaut).
GM.Config.hungerspeed = 0.15
-- starverate <Quantité> - Vie retirée chaque seconde à un joueur affamé (3 par défaut).
GM.Config.starverate = 1

