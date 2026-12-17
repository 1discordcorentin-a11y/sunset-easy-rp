-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
--[[---------------------------------------------------------------------------
Métiers personnalisés de DarkRP
---------------------------------------------------------------------------
Ce fichier contient vos métiers personnalisés,
ainsi que les métiers de DarkRP que vous avez modifiés.

Remarque : pour modifier un métier par défaut de DarkRP, désactivez-le d'abord dans darkrp_config/disabled_defaults.lua,
      puis copiez-collez-le dans ce fichier et modifiez-le.

Les métiers par défaut se trouvent ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/jobrelated.lua

Exemples et explications sur cette page du wiki :
https://darkrp.miraheze.org/wiki/DarkRP:CustomJobFields

Ajoutez vos métiers personnalisés sous la ligne suivante :
---------------------------------------------------------------------------]]

TEAM_CITIZEN = DarkRP.createJob("Citoyen", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_03.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/Group01/Female_06.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
        "models/player/Group01/Male_05.mdl",
        "models/player/Group01/Male_06.mdl",
        "models/player/Group01/Male_07.mdl",
        "models/player/Group01/Male_08.mdl",
        "models/player/Group01/Male_09.mdl"
    },
    description = [[Le métier de départ de tout joueur : pas de limite de places, pas d'équipement.
C'est le seul métier admis dans la Zone Gunfight : appuyez sur E sur le PNJ « Zone Gunfight » (ou tapez zonegf dans la console).
Dans l'arène (10 joueurs max), choisissez un kit d'armes ou gardez les vôtres : chaque kill vous rend toute votre vie et 100 d'armure.
C'est aussi le seul métier qui garde l'apparence de votre personnage personnalisé.
Vous redevenez Citoyen automatiquement si vous passez AFK.]],
    weapons = {},
    command = "bexfdvgr",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citoyen"
})

TEAM_PECHE = DarkRP.createJob("Pecheur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/zelpa/fisherman.mdl"
    },
    description = [[Pêchez dans les zones de pêche de la ville avec votre canne.
Dans une zone, faites clic gauche : vous restez immobile 5 secondes puis attrapez un poisson.
Votre sac contient 100 poissons maximum.
Revendez tout le sac d'un coup au PNJ « Revendeur de poissons » (touche E).
Prix : Sardine 50€, Merlan 75€, Dorade 100€, Thon 200€, Espadon 300€, et le Requin (1% de chance) : 10 000€ !
VIP Or, Diamant et Légendaire : appuyez sur E pendant la pêche pour pêcher automatiquement.
Attention : votre sac se vide si vous mourez.]],
    weapons = {"mkfishs_rod"},
    command = "bezrzxfdvgr",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_HOBOO = DarkRP.createJob("Clochard", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/eli.mdl"
    },
    description = [[Survivez dans la rue, sans rien d'autre que vos deux armes... très personnelles.
« Rots & Pets » : clic gauche pour péter (nuage vert), clic droit pour roter (nuage jaune), entendu par tout le voisinage.
« Lance caca » : clic gauche pour lancer un caca, sans dégâts, qui reste 5 secondes au sol.
La police ne peut pas vous confisquer ces deux objets.
Pour gagner de quoi vivre, faites la manche : les passants vous donnent ce qu'ils veulent (/give).]],
    weapons = {"shobojob_actionwep", "shobojob_poop"},
    command = "grosclochard",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_PERENOEL = DarkRP.createJob("Père Noel", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/christmas/santa.mdl"
    },
    description = [[C'est le mois de Noel !]],
    weapons = {},
    command = "gfsdgsd",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_MECA = DarkRP.createJob("Mecanicien", {
    color = Color(255, 214, 9),
    model = {
        "models/player/odessa.mdl"
    },
    description = [[Réparez les véhicules de la ville avec votre clé.
Clé en main, vous voyez l'état (en %) de tous les véhicules autour de vous.
Visez un véhicule vide et faites clic gauche : il est réparé instantanément à 100%, fumée et incendie compris.
Les réparations ne sont pas payées automatiquement : fixez votre prix avec le client (/give).
Les joueurs vous appellent depuis l'application Services de leur téléphone (« Mécanicien ») : acceptez l'appel pour voir leur position pendant 60 secondes.
Soyez compétitif : le PNJ « Réparateur de véhicule » facture 25 000€ la réparation.]],
    weapons = {"mkmecanic_wrench"},
    command = "bexzdzfdvgr",
    max = 3,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_GUN = DarkRP.createJob("Vendeur d'armes", {
    color = Color(255, 140, 0, 255),
    model = "models/player/monk.mdl",
    description = [[Commandez des armes en gros et revendez-les aux habitants.
Achetez une « Caisse enregistreuse » dans l'onglet Entités (100€) et appuyez sur E dessus pour ouvrir le site ARMURERIE-EASYRP.
Vous payez la commande au prix de gros : pistolets 5 000 à 7 500€, SMG 10 000 à 15 000€, fusils d'assaut 20 000 à 75 000€, Mossberg 40 000€, kevlar 5 000 à 30 000€, munitions par boîtes de 50.
9 articles maximum par commande (1 de chaque arme) et 4 caisses en attente au plus.
La caisse de livraison apparaît à côté de votre caisse enregistreuse : attention, n'importe qui peut l'ouvrir avec E.
Votre bénéfice, c'est le prix que vous négociez avec le client.
VIP : -10% (Or), -25% (Diamant), -50% (Légendaire) sur vos commandes.
Vos caisses disparaissent si vous vous déconnectez ou changez de métier.
Rappelez à vos clients le permis de port d'arme (léger pour les pistolets, lourd pour le reste) : la police le contrôle.]],
    weapons = {},
    command = "gundezzzaler",
    max = 2,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Services Publics",
})

TEAM_CITYWORKER = DarkRP.createJob("Agent d'entretien", {
    color = Color(20, 150, 20, 255),
    model = "models/player/eli.mdl",
    description = [[Réparez la ville : dès que vous n'avez plus d'intervention, une nouvelle vous est attribuée en moins de 15 secondes.
Suivez le repère à l'écran jusqu'au lieu, puis faites clic gauche avec le bon outil :
- Débris : Pelle
- Fuite d'eau ou bouche d'incendie : Clé
- Problème électrique : Pince électrique
Vous restez immobile 20 secondes pendant la réparation, puis touchez 4 000€.
F2 ou vous éloigner annule la réparation.]],
    weapons = {"cityworker_pliers", "cityworker_shovel", "cityworker_wrench"},
    command = "cityworking",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_TAXI = DarkRP.createJob("Conducteur de Taxi", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_07.mdl",
        "models/player/Group01/Male_08.mdl",
        "models/player/Group01/Male_09.mdl"
    },
    description = [[Transportez les habitants d'un bout à l'autre de la ville.
Des clients vous attendent automatiquement en ville : suivez le repère, arrêtez-vous à côté du client avec la Peugeot 406 Taxi (ils ne montent que dans celle-ci), il monte à bord. Déposez-le à sa destination pour toucher 5 000€ par course (!annulercourse pour annuler).
Le client vous note sur 5 étoiles : chaque accident pendant la course lui en fait perdre une, et vous perdez 20 % de la prime par étoile perdue.
Les joueurs peuvent aussi vous appeler depuis l'application Services de leur téléphone (« Taxi ») : fixez le prix avec eux et faites-vous payer en main propre (/give).
Aucune voiture n'est fournie : la Peugeot 406 Taxi s'achète au Marketplace.]],
    weapons = {""},
    command = "taximen",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_CHIEN = DarkRP.createJob("Chien", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/dizcordum/skyrim/dawnguard_husky.mdl"
    },
    description = [[Incarnez un chien : interdit de parler, communiquez uniquement en aboyant.
Clic gauche : mordre (25 dégâts).
Clic droit : aboiement agressif.
R : aboiement amical.
Trouvez-vous un maître parmi les habitants, ou vivez votre vie de chien errant.]],
    weapons = {"weapon_dogswep"},
    command = "marleylegentil",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_CHAT = DarkRP.createJob("Chat", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/yevocore/cat/cat.mdl"
    },
    description = [[Incarnez un chat : interdit de parler, communiquez uniquement en miaulant.
Clic gauche : griffer (25 dégâts).
Clic droit : miauler.
R : grogner.
Trouvez-vous un maître parmi les habitants, ou vivez votre vie de chat de gouttière.]],
    weapons = {"weapon_catswep"},
    command = "mioulechatdehans",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_BIGFOOT = DarkRP.createJob("BigFoot", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/winningrook/gtav/bigfoot/bigfoot.mdl"
    },
    description = [[Incarnez la créature légendaire qui rôde autour de la ville.
Restez caché : laissez-vous apercevoir de loin, effrayez les passants, puis disparaissez.
Personne ne doit pouvoir prouver que vous existez : entretenez la légende.]],
    weapons = {""},
    command = "bigfoot",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_GARDE = DarkRP.createJob("Agent de sécurité", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Proposez vos services de protection : garde d'un commerce, d'une entreprise ou d'un PDG, escorte de convoi, surveillance d'un bâtiment.
Aucun salaire en plus de la paie : négociez votre tarif avec le client (/give).
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes, avec le permis de port d'arme adapté (léger pour les pistolets, lourd pour le reste).]],
    weapons = {""},
    command = "garderandom",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_LIVREUR = DarkRP.createJob("Livreur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Prenez une mission auprès du PNJ « Livraisons » (touche E) : 5 livraisons à enchaîner.
Pour chaque livraison, un repère vous indique le lieu, l'objet à livrer et la distance : elle est validée dès que vous arrivez sur place.
Chaque livraison rapporte 8 000€, soit 40 000€ la mission complète.
La prime n'est versée qu'en revenant au PNJ : « Récupérer ma prime ».
Si vous mourez, la mission est annulée et la prime non récupérée est perdue.
Boutique du PNJ : « Meilleure rentabilité », +25% par niveau (3 niveaux, 500 Suncoins chacun), jusqu'à 14 000€ par livraison.]],
    weapons = {""},
    command = "grsdfdfddsfez",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

-- Addon sunseteasy_journaliste : appareil photo, redaction de la une et pile de journaux a vendre.
-- Prix d'un exemplaire, prime de la ville par vente, taille de la pellicule : sh_config.lua de l'addon.
TEAM_JOURNALISTE = DarkRP.createJob("Journaliste", {
    color = Color(232, 176, 60, 255),
    model = {
        "models/player/magnusson.mdl",
        "models/player/mossman_arctic.mdl"
    },
    description = [[Faites l'actualité de la ville dans « Sunset Easy RP », le journal du serveur.
Appareil photo en main : clic gauche pour photographier, clic droit pour le viseur (molette : zoom, R : noir et blanc ou sépia).
Touche R (ou !redaction) : la rédaction. Cliquez sur les textes de la une pour les écrire et glissez vos photos dans les cadres, puis publiez l'édition en fixant son prix.
Chaque journaliste publie son propre journal, numéroté pour lui (votre n°1, n°2...).
Pile de journaux en main : clic droit pour choisir l'édition à vendre, clic gauche sur un joueur pour la lui proposer. Vous touchez 100% du prix.
Les acheteurs lisent le journal en cliquant dessus, retrouvent leurs anciens numéros avec le clic droit (ou !journaux) et peuvent le jeter avec R.]],
    weapons = {"sunseteasy_appareil_photo", "sunseteasy_journal_vente"},
    command = "journalistqzxkr",
    max = 4,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_PDG = DarkRP.createJob("PDG d'entreprise", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/spike/michael.mdl"
    },
    description = [[Montez votre entreprise : achetez un « Bureau d'entreprise » dans l'onglet Entités (100€, 4 max).
Sur la tablette du bureau (touche E), cliquez « Lancer mon entreprise » puis choisissez votre activité :
- Légale : fournitures Papier, Stylo, Dossier, Client.
- Illégale : fournitures Bitcoin, Virus, Serveur, Botnet, pour une production 1,5 fois plus rentable.
Achetez vos fournitures (10€ l'unité, 5 de chaque en stock), puis « Lancer la production » : un cycle de 60 secondes consomme 1 de chaque et produit 0,1 document.
« Revendre les documents » : 2 875€ le document.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {""},
    command = "gdfjfpolreznkgv",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_WEED = DarkRP.createJob("Cannabis EasyRP", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/voikanaa/snoop_dogg.mdl"
    },
    description = [[Produisez de la weed dans votre tente : achetez « Production de Weed » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (graines, terre, eau, engrais : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "weedcvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_COCAINE = DarkRP.createJob("Cocaine", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/spike/michael.mdl"
    },
    description = [[Produisez de la cocaïne dans votre tente : achetez « Production de Cocaine » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (feuilles de coca, éther, acide, bicarbonate : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "cocainecvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_METH = DarkRP.createJob("Meth", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/walter/playermodels/walter.mdl"
    },
    description = [[Produisez de la meth dans votre tente : achetez « Production de Meth » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (ammoniac, éphédrine, acide, aluminium : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "methcvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_PSY = DarkRP.createJob("Psychopathe", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/winningrook/gtav/clowns/clown_000.mdl"
    },
    description = [[Semez la peur en ville sous votre masque de clown, pied-de-biche en main (impossible à lâcher).
Rôdez, surprenez, faites monter la tension... mais restez dans le roleplay : pas de meurtre sans raison.]],
    weapons = {"weapon_crowbar"},
    command = "clowntueur",
    max = 3,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_VOLEUR = DarkRP.createJob("Voleur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/terrorist/terrorist.mdl"
    },
    description = [[Volez sans vous faire prendre.
Crochet : clic gauche sur une porte, un véhicule ou un joueur menotté (pour le libérer). Cliquez quand l'arc passe dans la zone verte pour aller plus vite (20 secondes max).
Casseur de digicode : posez-le sur un digicode, il l'ouvre en 15 secondes. La police peut le détruire.
Vol de voiture : amenez une voiture volée (vide, arrêtée, propriétaire connecté) au PNJ « NPC REVENDEUR » : vous touchez 5% de son prix (100 000€ max).
Braquage de supérette : E sur le commerçant (4 policiers connectés minimum), restez 30 secondes dans la zone, puis ramassez vite les sacs (30 000 à 40 000€ au total) avant qu'un autre ne le fasse. 30 minutes d'attente par commerce.]],
    weapons = {"lockpick", "bkeypads_cracker"},
    command = "voleurdevoiture",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_TUEURAGAGE = DarkRP.createJob("Tueur à gage", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/terrorist/terrorist.mdl"
    },
    description = [[Exécutez des contrats en toute discrétion.
Trouvez vos clients via les annonces anonymes du Darknet sur le téléphone (catégorie Services) et négociez le prix du contrat.
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes.
Chaque contrat doit avoir une raison roleplay : pas de meurtre gratuit.]],
    weapons = {""},
    command = "tueuragege",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_BLOODS = DarkRP.createJob("Bloods", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/bloodz/slow_1.mdl",
        "models/player/bloodz/slow_2.mdl",
        "models/player/bloodz/slow_3.mdl"
    },
    description = [[Membre du gang des Bloods, armé d'une matraque électrique.
Tenez votre quartier et défendez vos membres face aux Crips.
Rejoignez ou créez une famille (!famille) pour capturer les territoires de la ville : ils rapportent de l'argent à la banque de la famille.]],
    weapons = {"weapon_stunstick"},
    command = "bloodsgang",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_CRIPS = DarkRP.createJob("Crips", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/cripz/slow_1.mdl",
        "models/player/cripz/slow_2.mdl",
        "models/player/cripz/slow_3.mdl"
    },
    description = [[Membre du gang des Crips, armé d'une matraque électrique.
Tenez votre quartier et défendez vos membres face aux Bloods.
Rejoignez ou créez une famille (!famille) pour capturer les territoires de la ville : ils rapportent de l'argent à la banque de la famille.]],
    weapons = {"weapon_stunstick"},
    command = "cropsgang",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_BRAQ = DarkRP.createJob("Braqueur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/payday2/hoxtonold.mdl"
    },
    description = [[Braquez la banque et les supérettes. Crochet et casseur de digicode fournis.
Banque (RockFord Bank) : 4 Policiers connectés minimum. Appuyez sur E sur le coffre : il reste ouvert 60 secondes et chaque E fait tomber une mallette de 100 000€ (5 max). Vous devenez recherché et la police est alertée.
Les mallettes restent verrouillées près du coffre : éloignez-vous d'une quarantaine de mètres, puis appuyez sur E pour les encaisser. Un policier qui en récupère une la renvoie au coffre.
Un braquage de banque par heure maximum.
Supérette : E sur le commerçant (4 policiers connectés), restez 30 secondes dans la zone (20 si vous le braquez avec une arme), puis ramassez 30 000 à 40 000€ en sacs. 30 minutes d'attente par commerce.]],
    weapons = {"lockpick", "bkeypads_cracker"},
    command = "braqueur",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

-- Addon sunseteasy_pompier : cocktail Molotov sans munition, un lancer toutes les 10 min
-- (Config.Pyromane.Delai). Le delai suit le joueur (SteamID) : mourir, changer de metier ou
-- se reconnecter ne le remet pas a zero. Sans pompier en service, le feu s'eteint tout seul
-- au bout de Config.NoFirefighterLifetime secondes (60).
-- Reserve aux VIP payants de la boutique (comme SBuy.Config.VIPsRanks) et aux superadmins.
local PYROMANE_GROUPS = {
    -- VIP boutique
    vipor = true, vipdiamond = true, viplegendary = true,
    -- Le staff n'y est plus (15/12/2026) : il lui faut le VIP, comme tout le monde
    superadmin = true,
}
TEAM_PYROMANE = DarkRP.createJob("Pyromane", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/phoenix.mdl",
        "models/player/leet.mdl"
    },
    description = [[Mettez le feu à la ville avec votre cocktail Molotov. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Maintenez clic gauche pour allumer le chiffon, relâchez pour lancer : la bouteille se brise et l'essence s'enflamme.
Un seul cocktail toutes les 10 minutes : mourir ou changer de métier ne remet pas le délai à zéro.
Les pompiers sont alertés à chaque incendie. Sans pompier en service, le feu s'éteint de lui-même au bout d'une minute.
Restez dans le roleplay : pas d'incendie sans raison.]],
    weapons = {"weapon_sunseteasy_pyromane"},
    command = "pyromane",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    customCheck = function(ply)
        -- Grade SAM (staff) OU VIP à part (addon sunseteasy_vip, 14/12/2026)
        if SunsetVIP then return SunsetVIP.Dans(ply, PYROMANE_GROUPS) end
        return PYROMANE_GROUPS[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Métier réservé aux VIP (VIP Or, Diamant ou Légendaire) : rendez-vous en boutique.",
})

TEAM_MEDIC = DarkRP.createJob("Medecin", {
    color = Color(47, 79, 79, 255),
    model = "models/player/kleiner.mdl",
    description = [[Réanimez les joueurs tombés dans le coma.
Défibrillateur en main, faites clic gauche sur le corps puis suivez les 3 étapes : massage cardiaque (cliquez 10 fois sur le cœur), oxygène (maintenez le clic), choc électrique.
Le patient choisit ensuite : revivre sur place, être transporté à l'hôpital (déposez-le sur un lit : il revit en 10 secondes) ou rester mort.
Chaque intervention rapporte 7 500€ (une prime par minute au maximum).
Trousse de soins : clic gauche sur un joueur pour lui rendre 5 PV par clic.
Tant qu'un médecin est connecté, les morts restent 70 secondes dans le coma avant de pouvoir réapparaître.
Les appels « Médecin » de l'application Services du téléphone vous arrivent : acceptez pour voir la position du patient.]],
    weapons = {"smedicmod_defrib", "smedicmod_medkit"},
    command = "jdkvhoiezbjkvhoiez",
    max = 6,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    medic = true,
    category = "Services Publics",
})

-- Addon sunseteasy_pompier : modele, lance et feux. La tenue de feu divise les brulures par 5
-- (Config.DamageTeams de l'addon) ; pompier_casque / pompier_ari retirent ou remettent l'equipement.
TEAM_POMPIER = DarkRP.createJob("Sapeur-pompier", {
    color = Color(200, 35, 30, 255),
    model = "models/sunseteasy_pompier/sapeur_pompier.mdl",
    description = [[Éteignez les incendies de la ville avec votre lance.
Chaque départ de feu vous est signalé : suivez le repère à l'écran jusqu'au sinistre.
Clic gauche pour arroser (la lance ne s'ouvre qu'à proximité d'un feu).
Chaque incendie éteint rapporte une prime de 2 000 à 4 000€ (20 000€ pour un incendie majeur).
Pas de feu ? Tapez !ronde pour une ronde de prévention (5 000€).
Votre tenue de feu vous protège : le feu vous blesse cinq fois moins.
Montez en grade en jouant, de Sapeur de 2e classe à Capitaine : +15€ de salaire par grade.]],
    weapons = {"weapon_sunseteasy_lance"},
    command = "spfeuxkdzqzmr",
    max = 6,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics",
})

-- Chef des pompiers : reserve aux VIP payants de la boutique (rangs vipor / vipdiamond /
-- viplegendary, comme SBuy.Config.VIPsRanks) et aux superadmins. Aucune condition d'heures de jeu.
-- Il a sa propre table de grades (opti_gms_police_rank, table 4) et il est
-- pompier pour l'addon sunseteasy_pompier (alertes, primes, rondes, tenue de feu).
local CHEFPOMPIER_GROUPS = {
    -- VIP boutique
    vipor = true, vipdiamond = true, viplegendary = true,
    -- Le staff n'y est plus (15/12/2026) : il lui faut le VIP, comme tout le monde
    superadmin = true,
}
TEAM_CHEFPOMPIER = DarkRP.createJob("*VIP* Chef des pompiers", {
    color = Color(170, 20, 20, 255),
    model = "models/sunseteasy_pompier/sapeur_pompier.mdl",
    description = [[Commandez les sapeurs-pompiers. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Vous intervenez comme un sapeur : alertes et repère GPS, lance, primes d'intervention, rondes de prévention (!ronde).
Radio : fréquence 18, réservée aux pompiers.
Montez en grade avec votre temps de jeu, de Commandant des pompiers (0 h) à Directeur départemental (60 h) : +15€ de salaire par grade.]],
    weapons = {"weapon_sunseteasy_lance"},
    command = "chefpompzqxkdmr",
    max = 2,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics",
    customCheck = function(ply)
        -- Grade SAM (staff) OU VIP à part (addon sunseteasy_vip, 14/12/2026)
        if SunsetVIP then return SunsetVIP.Dans(ply, CHEFPOMPIER_GROUPS) end
        return CHEFPOMPIER_GROUPS[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Métier réservé aux VIP (VIP Or, Diamant ou Légendaire) : rendez-vous en boutique.",
})

TEAM_POLICE = DarkRP.createJob("Policier", {
    color = Color(0, 20, 255, 255),
    model = "models/dorian_/sunset/male/pn/pn_02.mdl",
    description = [[Faites respecter la loi. Pour entrer dans la police, réussissez le questionnaire (10 questions, 70% de bonnes réponses, 30 minutes d'attente en cas d'échec).
Équipez-vous aux armoires du commissariat (touche E) : radio, menottes, spray au poivre et kevlar gratuits ; le Beretta, l'UMP45 et le taser se débloquent au grade Gardien de la Paix. Munitions à la boîte de munitions, véhicule au stand de véhicules.
Menottes : clic gauche pour menotter, clic droit pour escorter ou mettre en voiture, R pour fouiller et confisquer les armes.
Amendes (carnet d'amendes) à partir du grade Sous-Brigadier de Police : vous touchez 10% de chaque amende payée.
Prison : amenez le suspect au PNJ « Prison » (touche E), de 1 à 10 minutes.
Bélier : clic droit pour l'armer. Une porte à digicode ne se force que si son propriétaire est recherché ou visé par un mandat.
Ordinateur de police (ou touche I dans le Berlingo ou la Skoda) : caméras, casiers, rapports, plaques.
!verifppa : contrôle le permis de port d'arme du joueur visé. Radio : canaux 911 et 912.
Rapporter une mallette volée à la banque vous rapporte 10 000€.
Montez en grade avec votre temps de jeu, de Gardien de la Paix Stagiaire (0 h) à Commandant (180 h) : +15€ de salaire par grade.]],
    weapons = {"door_ram", "weaponchecker", "itemstore_checker"},
    command = "zgzgpgdsoliceblackmssenzgzg",
    max = 15,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = true,
    category = "Police"
})

TEAM_CHIEF = DarkRP.createJob("*VIP* Chef de Police", {
    color = Color(20, 20, 255, 255),
    model = "models/dorian_/sunset/male/pn/commissaire_06.mdl",
    description = [[Dirigez les forces de police. Nécessite le grade de Lieutenant (100 h de jeu en tant que Policier).
Vous avez tout l'équipement du Policier, sans les restrictions du grade Stagiaire.
Carnet d'amendes : jusqu'à 2 infractions par amende, de 1 000 à 10 000€ pour une personne, de 320 à 3 000€ pour un véhicule.
Vous touchez 10% de chaque amende payée. Un joueur qui refuse de payer devient recherché pendant 2 minutes.
Montez en grade avec votre temps de jeu, de Commissaire de Police (0 h) à Directeur des Services Actifs (60 h) : +15€ de salaire par grade.]],
    weapons = {"door_ram", "weaponchecker", "itemstore_checker"},
    command = "chdzdzdzief",
    max = 4,
    salary = 500,
    admin = 0,
    vote = false,
    hasLicense = true,
    chief = true,
    category = "Police",
})

TEAM_MAYOR = DarkRP.createJob("Maire", {
    color = Color(150, 20, 20, 255),
    model = "models/player/donald_trump.mdl",
    description = [[Dirigez la ville. Le poste ne se prend pas dans le F4 : présentez-vous au PNJ « S'inscrire pour devenir Maire » ou dans l'application Gouvernement du téléphone. Le vote démarre 60 secondes après l'inscription du 2e candidat.
Sur l'ordinateur de la mairie (touche E) :
- Impôts de 0 à 50% par métier, prélevés sur les salaires et versés dans les fonds de la ville.
- Fonds de la ville : augmentez le salaire de la police, agrandissez le coffre, versez des primes aux policiers.
- Lois, couvre-feu, avis de recherche (5 minutes) et mandats de perquisition (10 minutes).
- Messages à la ville (150 caractères), diffusés sur les télévisions et les téléphones.
Le coffre de la ville s'ouvre avec E : tant qu'il est ouvert, n'importe qui peut y déposer ou retirer de l'argent.
!verifppa : contrôle le permis de port d'arme du joueur visé.
Si vous mourez, vous redevenez Citoyen et tout est remis à zéro (fonds, impôts, lois).]],
    weapons = {},
    command = "maydzdzorbg",
    max = 1,
    salary = 100,
    admin = 0,
    vote = true,
    hasLicense = false,
    mayor = true,
    category = "Mairie",
    PlayerDeath = function(ply)
        -- On vérifie le métier : le joueur est-il bien le maire ?
              if ply:Team() == TEAM_MAYOR then
                -- Si c'est bien le maire et qu'il meurt, il redevient citoyen
                      ply:changeTeam( TEAM_CITIZEN, true )
                      for k,v in pairs( player.GetAll() ) do
                        -- DarkRP prévient tout le serveur que le maire a été tué
                              DarkRP.notify(v, 1, 4, "Le maire vient de mourir !")
                      end
              end
      end,
})

TEAM_GARDEMAIRE = DarkRP.createJob("Garde du maire", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Assurez la protection rapprochée du Maire : s'il meurt, il perd son poste et la ville perd ses fonds, ses impôts et ses lois.
Vous avez accès aux portes de la Mairie.
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes, avec le permis de port d'arme adapté.]],
    weapons = {""},
    command = "gardedumaire",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Mairie"
})

TEAM_SECMAIRE = DarkRP.createJob("Secretaire du Maire", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/mossman.mdl"
    },
    description = [[Gérez l'agenda du Maire : prenez les rendez-vous des habitants, accueillez-les à la mairie et transmettez leurs demandes.
Vous avez accès aux portes de la Mairie.
Seul le Maire peut utiliser l'ordinateur de la mairie : préparez-lui les lois, impôts et annonces à publier.]],
    weapons = {""},
    command = "secretairedumaire",
    max = 1,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Mairie"
})

TEAM_BANQUIER = DarkRP.createJob("Banquier", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/gman_high.mdl"
    },
    description = [[Gardez en sécurité les imprimantes à billets des habitants, contre une commission que vous fixez avec eux.
Vous êtes le seul à avoir accès aux portes de la Banque.
Attention : n'importe qui peut vider une imprimante en appuyant sur E, et la police touche 250€ par imprimante saisie. Surveillez bien celles qu'on vous confie.]],
    weapons = {""},
    command = "banquierdeouf",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

if not DarkRP.disabledDefaults["modules"]["hungermod"] then
    TEAM_COOK = DarkRP.createJob("Cuisinier", {
        color = Color(238, 99, 99, 255),
        model = "models/player/mossman.mdl",
        description = [[Tenez le restaurant de la ville : tant qu'un cuisinier est dans le coin, mains de cuisinier en main, des clients s'installent et commandent le plat du jour.
Clic gauche : prendre, poser, servir, prendre une commande. Maintenir clic droit : couper, pétrir, laver. R (ou !recettes) : livre de recettes. !cuisine : aide.
Chaque assiette servie rapporte (800€ + 150€ par supplément) × le multiplicateur du plat : de 0,8 (salade, burger, tacos) à 1,6 (sauté au wok). Les ingrédients sont gratuits.
Ne laissez rien sur le feu : le plat brûle et l'appareil prend feu (4 clics gauches pour l'éteindre).
Vous pouvez aussi vendre vos plats aux joueurs (clic gauche sur eux) : manger rend 40 de faim.
La faim des joueurs ne baisse que lorsqu'un cuisinier est connecté.
Améliorations permanentes (500 Suncoins chacune) : pourboires +25%, couteau, four rapide, lave-vaisselle, restaurant réputé.]],
        weapons = { "platup_hands" },
        command = "cooook",
        max = 2,
        salary = 45,
        admin = 0,
        vote = false,
        hasLicense = false,
        cook = true,
        category = "Services Publics"
    })
end

--[[---------------------------------------------------------------------------
Métier des joueurs à leur arrivée, et métier retrouvé après une rétrogradation
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_CITIZEN
--[[---------------------------------------------------------------------------
Métiers qui font partie des forces de l'ordre
Les forces de l'ordre peuvent demander des mandats, lancer des avis de recherche et d'autres actions de police
---------------------------------------------------------------------------]]
GAMEMODE.CivilProtection = {
    [TEAM_POLICE] = true,
    [TEAM_CHIEF] = true,
    [TEAM_MAYOR] = true,
}
--[[---------------------------------------------------------------------------
Métiers de tueur à gages (active le menu des contrats)
---------------------------------------------------------------------------]]
DarkRP.addHitmanTeam(TEAM_MOB)

