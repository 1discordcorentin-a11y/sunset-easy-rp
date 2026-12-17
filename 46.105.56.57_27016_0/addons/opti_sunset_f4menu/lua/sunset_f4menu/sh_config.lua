-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/sh_config.lua
SF4 = SF4 or {}
SF4.Config = SF4.Config or {}

-- List of the available categories (ordre d'affichage dans la colonne du F4)
SF4.Config.CategoriesAvailable = {
    "Mairie",
    "Police & Pompier",
    "Services Publics",
    "Légal",
    "Illégal",
    "Fun"
}

-- Jobs who can be see in the Jobs Tab
SF4.Config.JobsList = {

    ["Maire"] = "Mairie",
    ["Garde du maire"] = "Mairie",
    ["Secretaire du Maire"] = "Mairie",

    ["Policier"] = "Police & Pompier",
    ["*VIP* Chef de Police"] = "Police & Pompier",
    ["Sapeur-pompier"] = "Police & Pompier",
    ["*VIP* Chef des pompiers"] = "Police & Pompier",

    ["Vendeur d'armes"] = "Services Publics",
    ["Medecin"] = "Services Publics",
    ["Cuisinier"] = "Services Publics",
    ["Banquier"] = "Services Publics",

    ["Citoyen"] = "Légal",
    ["PDG d'entreprise"] = "Légal",
    ["Pecheur"] = "Légal",
    ["Conducteur de Taxi"] = "Légal",
    --["Père Noel"] = "Légal",
    ["Livreur"] = "Légal",
    ["Journaliste"] = "Légal",
    --["Mineur"] = "Légal",
    ["Agent de sécurité"] = "Légal",
    ["Agent d'entretien"] = "Légal",
    ["Réparateur de caméra"] = "Légal",
    ["Mecanicien"] = "Légal",

    ["Clochard"] = "Fun",
    ["Chien"] = "Fun",
    ["Chat"] = "Fun",
    ["BigFoot"] = "Fun",
    ["Psychopathe"] = "Fun",

    ["Cannabis"] = "Illégal",
    ["Cannabis VIP"] = "Illégal",
    ["Producteur de Meth"] = "Illégal",
    ["Cannabis EasyRP"] = "Illégal",
    ["Cocaine"] = "Illégal",
    ["Meth"] = "Illégal",
    ["Voleur"] = "Illégal",
    ["Braqueur"] = "Illégal",
    ["Pyromane"] = "Illégal",
    ["Tueur à gage"] = "Illégal",
    ["Bloods"] = "Illégal",
    ["Crips"] = "Illégal",
    
}

-- Colours of the top
SF4.Config.ColorsTop = {
    [1] = Sunset:GetColor("top1"),
    [2] = Sunset:GetColor("top2"),
    [3] = Sunset:GetColor("top3")
}

-- Jobs who his restricted to the VIPs
SF4.Config.JobsVIPs = {
    ["Père Noel"] = true,
    ["*VIP* Chef de Police"] = true,
    ["*VIP* Chef des pompiers"] = true,
    ["Cannabis VIP"] = true,
    ["Pyromane"] = true
}

-- Jobs who his new on the server
SF4.Config.JobsNew = {
    ["Sapeur-pompier"] = true,
    ["*VIP* Chef des pompiers"] = true,
    ["Pyromane"] = true,
    ["Journaliste"] = true,
    ["Conducteur de Taxi"] = true,
}

-- Jobs who have a icon in the Jobs Tabs
SF4.Config.JobsIconList = {
    ["Medecin"] = "https://i.imgur.com/Pyh1cgI.png",
    -- icone livree avec l'addon sunseteasy_pompier (lue sur le disque du joueur, pas d'imgur)
    ["Sapeur-pompier"] = "asset://garrysmod/materials/sunseteasy_pompier/job_pompier.png",
    ["*VIP* Chef des pompiers"] = "asset://garrysmod/materials/sunseteasy_pompier/job_pompier.png",
    ["Pyromane"] = "asset://garrysmod/materials/entities/weapon_sunseteasy_molotov.png",
    -- icone livree avec l'addon sunseteasy_journaliste
    ["Journaliste"] = "asset://garrysmod/materials/sunseteasy_journal/job_journaliste.png",
    ["Réparateur de caméra"] = "https://i.imgur.com/AlOrb1W.png",
    ["Clochard"] = "https://i.imgur.com/KgwlJCu.png",
    ["Citoyen"] = "https://i.imgur.com/quJSgdP.png",
    ["Conducteur de Taxi"] = "https://i.imgur.com/LKAxF9I.png",
    ["Vendeur d'armes"] = "https://i.imgur.com/aBT6Xdp.png",
    ["Mecanicien"] = "https://i.imgur.com/vAcRrIQ.png",
    ["Agent de sécurité"] = "https://i.imgur.com/v7ZhEcd.png",
    ["Banquier"] = "https://i.imgur.com/K8ut97x.png",
    ["Cuisinier"] = "https://i.imgur.com/0sUThIQ.png",
    ["Pecheur"] = "https://i.imgur.com/5kChxaU.png",
    ["Agent d'entretien"] = "https://i.imgur.com/jXcu6JU.png",
    ["Chien"] = "https://i.imgur.com/ILvqtoN.png",
    ["Chat"] = "https://i.imgur.com/FwLr0v1.png",
    ["BigFoot"] = "https://i.imgur.com/ilSCMw3.png",
    ["Policier"] = "https://i.imgur.com/VPSVvXC.png",
    ["*VIP* Chef de Police"] = "https://i.imgur.com/sIFcquu.png",
    ["Garde du maire"] = "https://i.imgur.com/pL0Ea5T.png",
    ["Secretaire du Maire"] = "https://i.imgur.com/vUhjewa.png",
    ["Maire"] = "https://i.imgur.com/me6URR2.png",
    ["Cannabis"] = "https://i.imgur.com/LYijgUn.png",
    ["Producteur de Meth"] = "https://i.imgur.com/42SK7Dy.png",
    ["Cannabis VIP"] = "https://i.imgur.com/LYijgUn.png",
    ["Cannabis EasyRP"] = "https://i.imgur.com/LYijgUn.png",
    ["Cocaine"] = "https://i.imgur.com/1Yoj0Ly.png",
    ["Meth"] = "https://i.imgur.com/K5AguXK.png",
    ["Psychopathe"] = "https://i.imgur.com/fTwEGtb.png",
    ["Voleur"] = "https://i.imgur.com/B9ds5Qd.png",
    ["Braqueur"] = "https://i.imgur.com/0yAHyQN.png",
    ["Conducteur de Taxi"] = "https://i.imgur.com/E69w6PC.png",
    ["Tueur à gage"] = "https://i.imgur.com/8Ifxq74.png",
    ["Bloods"] = "https://i.imgur.com/ELHusx6.png",
    ["Crips"] = "https://i.imgur.com/dXttWLS.png",
    ["PDG d'entreprise"] = "https://i.imgur.com/ilLd68M.png",
    ["Père Noel"] = "https://i.imgur.com/FKc0H3B.png",
    ["Livreur"] = "https://i.imgur.com/XEELoSS.png",
}

-- List of ranks who can be see in the administrators connected
SF4.Config.StaffRanksConnected = {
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

-- Jobs who can see the tab "Weapons"
SF4.Config.JobsSeeWeapons = {
    ["pipi"] = true,
}

-- Logo (imgur) et titre affichés en haut à gauche du menu
SF4.Config.LogoImgur = "https://i.imgur.com/o0W9WLl.png"
SF4.Config.BrandName = "Sunset EasyRP"
SF4.Config.BrandSub = "Menu F4"

-- VIP Promo image imgur
SF4.Config.VIPPromoImgur = "https://i.imgur.com/lUxbfU3.png"

-- New Pormo Image Imgur
SF4.Config.NewPromoImgur = "https://i.imgur.com/ceOqbUu.png"

-- List of tabs config
SF4.Config.TabsConfig = {

    [1] = {
        sName = "Accueil",
        sImgurOff = "https://i.imgur.com/TWqFcpg.png",
        sImgurOn = "https://i.imgur.com/1xBPh1x.png"
    },
    [2] = {
        sName = "Métiers",
        sImgurOff = "https://i.imgur.com/gDMFUKP.png",
        sImgurOn = "https://i.imgur.com/83pvIKx.png"
    },
    [3] = {
        sName = "Entités",
        sImgurOff = "https://i.imgur.com/78UWLiL.png",
        sImgurOn = "https://i.imgur.com/QI6zmYt.png"
    },
    [4] = {
        sName = "Armement",
        sImgurOff = "https://i.imgur.com/yLwKtj8.png",
        sImgurOn = "https://i.imgur.com/G2SedYp.png"
    },
    [5] = {
        sName = "Raccourcis",
        sImgurOff = "https://i.imgur.com/LDYEuYm.png",
        sImgurOn = "https://i.imgur.com/G4AvMaL.png"
    },

}

-- List of the link imgur
SF4.Config.ImgurLinks = {
    ["purchasePackageOff"] = "https://i.imgur.com/3bzcPni.png",
    ["purchasePackageOn"] = "https://i.imgur.com/5Su26z0.png"
}

-- Raccourcis affichés en tuiles dans l'onglet "Raccourcis".
-- Un clic exécute la commande puis ferme le menu F4.
-- Par défaut le résultat (sCmd + valeurs saisies) est envoyé dans le chat
-- (ex: "/advert <message>"). tFields vide = envoi direct sans popup de saisie.
--   sIcon     : clé d'icône (megaphone, send, chat, help, clock, alert, car,
--               wallet, drop, gang, doors, action, mute, letter...) - fallback auto
--   bConsole  : exécute une commande console côté client au lieu du chat (ex: stopsound)
--   tFields[].bArea     : champ multi-ligne (zone de texte) au lieu d'une ligne
--   tFields[].bOptional : champ facultatif (n'empêche pas l'envoi s'il est vide)
SF4.Config.Shortcuts = {

    {
        sName = "Annonce Publicitaire",
        sDesc = "Diffuser un message à tout le serveur",
        sIcon = "megaphone",
        sCmd = "/advert",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Votre annonce publicitaire...", bArea = true }
        }
    },
    {
        sName = "Message privé",
        sDesc = "Envoyer un SMS privé à un joueur",
        sIcon = "send",
        sCmd = "/pm",
        tFields = {
            -- Un seul mot: GMod ne prend que le premier mot comme cible
            { sLabel = "Destinataire (un seul mot)", sPlaceholder = "Prénom OU nom du joueur" },
            { sLabel = "Message", sPlaceholder = "Votre message..." }
        }
    },
    {
        sName = "Action RP",
        sDesc = "Décrire une action dans le chat de proximité",
        sIcon = "action",
        sCmd = "/me",
        tFields = {
            { sLabel = "Action", sPlaceholder = "Ex: ouvre lentement la porte...", bArea = true }
        }
    },
    {
        sName = "Écrire une lettre",
        sDesc = "Rédiger et déposer une lettre",
        sIcon = "letter",
        sCmd = "/write",
        tFields = {
            { sLabel = "Contenu de la lettre", sPlaceholder = "Votre texte...", bArea = true }
        }
    },
    {
        sName = "Hors Roleplay",
        sDesc = "Parler hors du contexte RP (OOC)",
        sIcon = "chat",
        sCmd = "//",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Votre message OOC...", bArea = true }
        }
    },
    {
        sName = "Ticket Admin",
        sDesc = "Demander de l'aide à un membre du staff",
        sIcon = "help",
        sCmd = "///",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Décrivez votre problème...", bArea = true }
        }
    },
    {
        sName = "Déposer de l'argent",
        sDesc = "Lâcher une somme d'argent au sol",
        sIcon = "wallet",
        sCmd = "/dropmoney",
        tFields = {
            { sLabel = "Montant", sPlaceholder = "Ex: 5000" }
        }
    },
    {
        sName = "Poser son arme",
        sDesc = "Lâcher l'arme en main au sol",
        sIcon = "drop",
        sCmd = "/drop",
        tFields = {}
    },
    {
        sName = "Vendre mes portes",
        sDesc = "Revendre toutes vos portes achetées",
        sIcon = "doors",
        sCmd = "/sellalldoors",
        tFields = {}
    },
    {
        sName = "Familles illégales",
        sDesc = "Ouvrir le menu des gangs",
        sIcon = "gang",
        sCmd = "!gang",
        tFields = {}
    },
    {
        sName = "Appel d'urgence",
        sDesc = "Appeler Police, Médecin, Pompiers ou Garagiste",
        sIcon = "alert",
        sCmd = "!911",
        tFields = {}
    },
    {
        sName = "Temps de jeu",
        sDesc = "Voir votre temps passé sur le serveur",
        sIcon = "clock",
        sCmd = "!time",
        tFields = {}
    },
    {
        sName = "Couper les sons",
        sDesc = "Arrêter les bruits en cours",
        sIcon = "mute",
        sCmd = "stopsound",
        bConsole = true,
        tFields = {}
    },
    {
        sName = "Raccourcis Véhicule",
        sDesc = "Configurer vos touches de voiture (VCMod)",
        sIcon = "car",
        sCmd = "!vcmod",
        tFields = {}
    },

}

-- List of the linkButtons
SF4.Config.ButtonsLink = {

    [1] = {
        sName = "Boutique",
        sIconOff = "https://i.imgur.com/78UWLiL.png",
        sIconOn = "https://i.imgur.com/QI6zmYt.png",
        sLink = "https://sunsetgames.fr/boutique-easyrp/"
    },
    [2] = {
        sName = "Workshop",
        sIconOff = "https://i.imgur.com/KCSzDo7.png",
        sIconOn = "https://i.imgur.com/097Vh3d.png",
        sLink = "https://steamcommunity.com/sharedfiles/filedetails/?id=3350286359"
    },
    [3] = {
        sName = "Discord",
        sIconOff = "https://i.imgur.com/Qozvx9C.png",
        sIconOn = "https://i.imgur.com/fKrplpd.png",
        sLink = "https://discord.gg/mPabjxarMP"
    },
    [4] = {
        sName = "Règlement",
        sIconOff = "https://i.imgur.com/ivIRAye.png",
        sIconOn = "https://i.imgur.com/ObunOX7.png",
        sLink = "https://docs.google.com/spreadsheets/d/14vMdGK1GxNPS_HpK7AYX5__XGuLCrtmNfVuqakhjv40/edit?gid=823296460#gid=823296460"
    },

}
