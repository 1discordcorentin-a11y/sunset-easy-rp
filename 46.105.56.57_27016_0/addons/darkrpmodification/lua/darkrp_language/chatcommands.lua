-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_language/chatcommands.lua
--[[---------------------------------------------------------------------------
Traduction des descriptions des commandes du chat (en français)
---------------------------------------------------------------------------

Ce fichier contient les descriptions des commandes du chat.
À gauche se trouve la commande, à droite sa description.
En traduisant, gardez bien les guillemets (" ") et les virgules !

= Attention =
Quand DarkRP est mis à jour, des commandes peuvent être ajoutées, modifiées ou supprimées.
Une commande sans traduction garde sa description anglaise.
Une traduction de commande qui n'existe pas est simplement ignorée.


= Traduire les commandes manquantes =
1. Démarrez le serveur
2. Rejoignez-le
3. Dans la console, tapez la commande suivante :
    darkrp_translateChatCommands
4. Revenez dans ce fichier
5. Collez le résultat sous la ligne « Ajoutez les nouvelles traductions sous cette ligne »

= Langue =
Contrairement aux phrases, DarkRP ne se rabat PAS sur "en" pour les commandes : il faut
enregistrer la traduction pour chaque langue de jeu. On l'enregistre donc pour "en", "fr"
et la langue du jeu (voir tout en bas), pour que tout le monde la voie.
---------------------------------------------------------------------------]]

local descriptions = {
    ["/"]                     = "Chat global du serveur.",
    ["a"]                     = "Chat global du serveur.",
    ["addjailpos"]            = "Ajouter une position de prison là où vous vous trouvez.",
    ["addlaw"]                = "Ajouter une loi au tableau des lois.",
    ["addowner"]              = "Inviter quelqu'un à devenir copropriétaire de la porte visée.",
    ["addspawn"]              = "Ajouter un point d'apparition pour un métier (la commande du métier en argument).",
    ["addzombie"]             = "Ajouter un point d'apparition de zombie.",
    ["advert"]                = "Faire une annonce à tout le serveur.",
    ["agenda"]                = "Définir l'agenda.",
    ["ao"]                    = "Inviter quelqu'un à devenir copropriétaire de la porte visée.",
    ["broadcast"]             = "Faire une annonce en tant que maire.",
    ["buy"]                   = "Acheter un pistolet.",
    ["buyammo"]               = "Acheter des munitions.",
    ["buydruglab"]            = "Acheter un laboratoire de drogue.",
    ["buygunlab"]             = "Acheter une fabrique d'armes.",
    ["buymoneyprinter"]       = "Acheter une imprimante à billets.",
    ["buyshipment"]           = "Acheter une cargaison.",
    ["buyvehicle"]            = "Acheter un véhicule.",
    ["channel"]               = "Se régler sur un canal radio.",
    ["check"]                 = "Faire un chèque à une personne.",
    ["cheque"]                = "Faire un chèque à une personne.",
    ["chief"]                 = "Devenir chef de la police.",
    ["citizen"]               = "Devenir citoyen.",
    ["cp"]                    = "Devenir policier sans passer par le vote.",
    ["cr"]                    = "Appeler à l'aide : la police viendra (normalement) !",
    ["credits"]               = "Envoyer les crédits de DarkRP à quelqu'un.",
    ["demote"]                = "Rétrograder un joueur de son métier.",
    ["demotelicense"]         = "Lancer un vote pour retirer le permis de port d'arme de quelqu'un.",
    ["disablestorm"]          = "Désactiver les pluies de météores.",
    ["disablezombie"]         = "Désactiver le mode zombie.",
    ["dropmoney"]             = "Jeter de l'argent par terre.",
    ["enablestorm"]           = "Activer les pluies de météores.",
    ["enablezombie"]          = "Activer le mode zombie.",
    ["g"]                     = "Chat de groupe.",
    ["gangster"]              = "Devenir gangster.",
    ["give"]                  = "Donner de l'argent au joueur visé.",
    ["givelicense"]           = "Donner un permis de port d'arme à quelqu'un.",
    ["gundealer"]             = "Devenir vendeur d'armes.",
    ["hitprice"]              = "Fixer le prix de vos contrats.",
    ["hobo"]                  = "Devenir clochard.",
    ["jailpos"]               = "Supprimer les positions de prison et en créer une là où vous êtes.",
    ["job"]                   = "Changer le nom de votre métier.",
    ["jobswitch"]             = "Échanger votre métier avec le joueur visé.",
    ["lockdown"]              = "Déclencher un couvre-feu : tout le monde doit rester à l'intérieur.",
    ["lottery"]               = "Lancer une loterie.",
    ["makeshipment"]          = "Créer une cargaison à partir d'une arme posée au sol.",
    ["maxzombie"]             = "Définir le nombre maximum de zombies sur la carte.",
    ["maxzombies"]            = "Définir le nombre maximum de zombies sur la carte.",
    ["mayor"]                 = "Devenir maire sans passer par le vote.",
    ["me"]                    = "Décrire en roleplay une action que vous ne pouvez pas montrer autrement.",
    ["medic"]                 = "Devenir médecin.",
    ["mobboss"]               = "Devenir parrain de la mafia.",
    ["moneydrop"]             = "Jeter de l'argent par terre.",
    ["name"]                  = "Choisir votre nom RP.",
    ["nick"]                  = "Choisir votre nom RP.",
    ["ooc"]                   = "Chat global du serveur.",
    ["placelaws"]             = "Poser un tableau des lois.",
    ["pm"]                    = "Envoyer un message privé à quelqu'un.",
    ["price"]                 = "Fixer le prix du micro-ondes ou de la fabrique d'armes visé.",
    ["radio"]                 = "Parler à la radio.",
    ["removelaw"]             = "Retirer une loi du tableau des lois.",
    ["removeletters"]         = "Supprimer toutes vos lettres.",
    ["removeowner"]           = "Retirer un propriétaire de la porte visée.",
    ["removespawn"]           = "Supprimer un point d'apparition d'un métier (la commande du métier en argument).",
    ["removezombie"]          = "Supprimer un point d'apparition de zombie par son numéro (voir /showzombie).",
    ["requesthit"]            = "Demander un contrat au joueur visé.",
    ["requestlicense"]        = "Demander un permis de port d'arme.",
    ["ro"]                    = "Retirer un propriétaire de la porte visée.",
    ["rpname"]                = "Choisir votre nom RP.",
    ["setprice"]              = "Fixer le prix du micro-ondes ou de la fabrique d'armes visé.",
    ["setspawn"]              = "Remplacer les points d'apparition d'un métier par un seul, là où vous êtes (la commande du métier en argument).",
    ["showzombie"]            = "Afficher les points d'apparition des zombies.",
    ["sleep"]                 = "Dormir ou se réveiller.",
    ["splitshipment"]         = "Diviser la cargaison visée.",
    ["switchjob"]             = "Échanger votre métier avec le joueur visé.",
    ["switchjobs"]            = "Échanger votre métier avec le joueur visé.",
    ["teamban"]               = "Interdire un métier à quelqu'un.",
    ["teamunban"]             = "Lever l'interdiction d'un métier.",
    ["title"]                 = "Donner un nom à la porte visée.",
    ["togglegroupownable"]    = "Réserver cette porte à un groupe de portes.",
    ["toggleown"]             = "Acheter ou vendre la porte visée.",
    ["toggleownable"]         = "Rendre cette porte achetable ou non.",
    ["toggleteamownable"]     = "Rendre cette porte achetable ou non par un métier donné.",
    ["type"]                  = "Taper une lettre à la machine.",
    ["unlockdown"]            = "Arrêter le couvre-feu.",
    ["unownalldoors"]         = "Vendre toutes vos portes.",
    ["unwanted"]              = "Annuler l'avis de recherche d'un joueur.",
    ["votecp"]                = "Lancer un vote pour devenir policier.",
    ["votemayor"]             = "Lancer un vote pour devenir maire.",
    ["w"]                     = "Chuchoter.",
    ["wake"]                  = "Dormir ou se réveiller.",
    ["wakeup"]                = "Dormir ou se réveiller.",
    ["wanted"]                = "Lancer un avis de recherche contre un joueur. Nécessaire pour pouvoir l'arrêter.",
    ["warrant"]               = "Obtenir un mandat de perquisition contre un joueur : il permet de fouiller son domicile.",
    ["write"]                 = "Écrire une lettre.",
    ["y"]                     = "Crier.",
    ["zombiemax"]             = "Définir le nombre maximum de zombies sur la carte.",

    -- Ajoutez les nouvelles traductions sous cette ligne :

}

-- Enregistrée pour l'anglais, le français et la langue actuelle du jeu (si c'en est une autre).
DarkRP.addChatCommandsLanguage("en", descriptions)
DarkRP.addChatCommandsLanguage("fr", descriptions)

local langueDuJeu = GetConVar("gmod_language"):GetString()
if langueDuJeu ~= "" and langueDuJeu ~= "en" and langueDuJeu ~= "fr" then
    DarkRP.addChatCommandsLanguage(langueDuJeu, descriptions)
end

