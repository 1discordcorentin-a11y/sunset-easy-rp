-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/sunseteasy_promo/sh_config.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Config partagee
]]--

SunsetPromo = SunsetPromo or {}

SunsetPromo.Config = {
    -- Modele de depart quand on place une nouvelle entite (change ensuite
    -- dans le menu).
    DefaultModel = "models/props_junk/wood_crate001a.mdl",

    -- Bornes des sliders du menu.
    MinScale  = 0.1,   -- taille mini (x0.10)
    MaxScale  = 6,     -- taille maxi (x6.00)
    MinHeight = -100,  -- decalage hauteur mini (unites source)
    MaxHeight = 200,   -- decalage hauteur maxi
    MaxShift  = 100,   -- decalage lateral / avant-arriere maxi (+/-, unites source)
    MinTitleH = -150,  -- reglage hauteur du titre 3D2D mini
    MaxTitleH = 300,   -- reglage hauteur du titre 3D2D maxi
    MinTitleSize = 25, -- taille du texte du titre mini (%)
    MaxTitleSize = 300,-- taille du texte du titre maxi (%)

    -- Distance d'affichage des entites de promo (unites source) : au-dela,
    -- modele + titre ne sont plus rendus du tout (anti-lag au spawn).
    DrawDistance = 1250,

    -- Etiquette au-dessus de chaque promo : plaque sombre, titre, et le prix
    -- de la fiche en dessous. Elle s'estompe avec la distance.
    ShowPrice = true,
    FadeStart = 450,
    FadeEnd   = 650,
    WrapChars = 18, -- titre plus long : l'etiquette le coupe en 2 lignes

    -- Panneau de famille ("PISTOLETS", "SUNCOINS"...) : une promo avec ce
    -- modele et SANS prix n'affiche que son titre, en orange (pas de modele).
    EnseigneModele = "models/hunter/plates/plate025x025.mdl",


    -- Longueurs maxi des textes.
    TitleMax = 64,
    DescMax  = 300,
    PriceMax = 32,   -- texte libre ("9,99 EUR", "1500 Suncoins"...)
    LinkMax  = 256,  -- lien du produit sur la boutique web (https://...)
}

-- Modeles colles en bonemerge sur un modele de promo : les decors des armes
-- de Noel sont des modeles a part (sans eux, l'arme posee est nue).
-- Cle = modele de l'entite, en minuscules.
SunsetPromo.Config.Extras = {
    ["models/weapons/akm_noel/w_akm_noel.mdl"] = {
        "models/weapons/akm_noel/deco_akm_noel_w.mdl",
        "models/weapons/akm_noel/deco_akm_noel_haut_w.mdl",
        "models/weapons/akm_noel/traineau_akm_noel_w.mdl",
    },
    -- l'USP Noel n'a pas de modele monde : on pose son modele de vue, comme
    -- l'arme elle-meme le fait en 3e personne (WElements de tfa_usp_noel)
    ["models/weapons/usp_noel/c_usp_noel.mdl"] = {
        "models/weapons/usp_noel/deco_usp_noel.mdl",
        "models/weapons/usp_noel/deco_usp_noel_haut.mdl",
    },
}

-- Groupes de pieces (bodygroups) a afficher par modele, { nom = valeur }.
-- Motoneige Nagasaki du Pack Noel : sapin illumine, nez rouge, guirlandes
-- LED, bois de renne (cf. le QC dans _sources/sunseteasy_motoneige).
SunsetPromo.Config.Bodygroups = {
    ["models/sunseteasy_motoneige/motoneige.mdl"] = {
        ["Arriere"] = 3,
        ["Noel - nez rouge"] = 1,
        ["Noel - guirlande avant"] = 3,
        ["Noel - guirlande cotes"] = 3,
        ["Noel - bois de renne"] = 1,
    },
}

-- Qui a le droit d'utiliser l'outil / de modifier les entites.
function SunsetPromo.CanEdit(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin()
end

-- =====================================================================
--  Panneau comparatif des grades VIP (3D2D)
--  Place avec la commande console `promo_vipboard` (ou !vipboard en chat),
--  supprime au clic droit du tool. E dessus -> lien boutique.
--  Tout le contenu du tableau se modifie ICI.
-- =====================================================================
SunsetPromo.VipBoard = {
    Link = "https://sunsetgames.fr/boutique-easyrp/rayon/vip",

    Title    = "COMPARATIF DES GRADES",
    TitleAcc = "VIP",   -- partie coloree du titre

    -- Meme contenu que le tableau de la page VIP de la boutique web
    -- (nouveau site boutique/js/reglages.js, partie vip) : a tenir a jour
    -- ensemble. Libelles raccourcis pour tenir dans la colonne de gauche.

    -- Colonne grise "sans VIP", puis les 3 grades (couleurs du site).
    Base = { top = "JOUEUR", name = "SANS VIP" },
    Cols = {
        { top = "VIP", name = "OR",        badge = "POUR COMMENCER",    color = Color(250, 201, 60) },
        { top = "VIP", name = "DIAMOND",   badge = "LE PLUS POPULAIRE", color = Color(93, 200, 250), vedette = true },
        { top = "VIP", name = "LEGENDARY", badge = "LE PLUS RENTABLE",  color = Color(250, 107, 120) },
    },

    -- { libelle, sans VIP, OR, DIAMOND, LEGENDARY } : false = rien (tiret),
    -- true = coche verte.
    Rows = {
        { "Salaire",                   false, "x1,5",  "x2",    "x4"    },
        { "Suncoins / 30 min de jeu",  false, "+1",    "+2",    "+5"    },
        { "Props de construction",     "50",  "75",    "100",   "150"   },
        { "Places d'inventaire",       "4",   "8",     "12",    "16"    },
        { "Places à la banque",        "20",  "20",    "30",    "40"    },
        { "Voitures sorties à la fois","1",   "2",     "4",     "6"     },
        { "Caméras",                   "1",   "2",     "4",     "6"     },
        { "Printers à la fois",        "1",   "2",     "2",     "2"     },
        { "Plats du Cuisinier",        false, "-10 %", "-25 %", "-50 %" },
        { "Vendeur d'armes",           false, "-10 %", "-25 %", "-50 %" },
        { "Grade VIP affiché",         false, true,    true,    true    },
    },

    -- Ligne cadeau (valeurs dorees) : offert au paiement puis a chaque
    -- renouvellement.
    Bonus = { "Argent offert chaque mois", false, "500.000 €", "1.500.000 €", "5.000.000 €" },

    -- Prix : gros chiffre + 2 sous-lignes courtes (une colonne fait 216 px).
    Prices = {
        { main = "Gratuit" },
        { main = "9,99 €",  sub = "par mois", sub2 = "soit 0,33 € / jour" },
        { main = "19,99 €", sub = "par mois", sub2 = "soit 0,67 € / jour" },
        { main = "49,99 €", sub = "par mois", sub2 = "soit 1,67 € / jour" },
    },

    -- Inclus dans les trois grades (3 colonnes, de gauche a droite).
    IncludedTitle = "Inclus dans les trois grades",
    Included = {
        "Un 3e personnage", "Métier Pyromane", "Métier Chef des pompiers VIP",
        "Métier Chef de Police VIP", "Pêche automatique", "Outil AdvDupe2",
        "Vidéos YouTube sur les télés", "Étoile VIP au-dessus de la tête",
    },

    BtnText  = "S'ABONNER",
    HintText = "Appuie sur [E] sur le panneau pour t'abonner",
}

