-- oink.industries
-- lua source: addons/sunseteasy_visuel/lua/sunseteasy_visuel/sh_config.lua
--[[
    Sunset EasyRP - VISUEL
    sh_config.lua : CONFIG UNIVERSELLE + description des reglages.

    ---------------------------------------------------------------------
    C'est LE fichier a editer pour changer le rendu de tout le serveur.
    La table Config.Default ci-dessous est la config appliquee a TOUS les
    joueurs qui n'ont rien touche. Le menu en jeu (!visuel) permet de
    regler chaque valeur en direct, puis d'exporter le resultat au format
    exact de cette table ("Exporter la config") : il n'y a plus qu'a coller
    le bloc renvoye a la place de Config.Default.
    ---------------------------------------------------------------------
]]--

SunsetVisuel = SunsetVisuel or {}
SunsetVisuel.Config = SunsetVisuel.Config or {}

local C = SunsetVisuel.Config

-- =====================================================================
--  1) ACCES / OUVERTURE
-- =====================================================================

-- Commandes de chat qui ouvrent le menu (le message n'apparait pas dans le chat).
C.ChatCommands = { "!visuel", "/visuel", "!filtre", "!filtres" }

-- Commande console client equivalente.
C.ConCommand = "sunset_visuel"

-- L'outil de reglage (!visuel : tous les sliders + export) est reserve aux
-- SUPERADMIN, point. Les joueurs gardent seulement le menu
-- Q > Options > EasyRP Option pour couper ou doser les filtres.

-- true  = personne ne peut modifier son rendu, la config du serveur est imposee
--         (le joueur garde uniquement le droit de tout couper).
-- false = chaque joueur peut ajuster son propre rendu (sauvegarde en local).
C.ForceDefault = false

-- Force "mat_hdr_level 0" chez le client : le HDR de GMod (auto-exposition qui
-- assombrit / eblouit tout seul) est mal fait et se bagarre avec les filtres.
-- Le bloom de l'addon (DrawBloom) est un post-process ecran, il continue de
-- fonctionner sans HDR.
-- Note : la valeur est bien poussee des le chargement, mais le moteur ne la
-- prend completement en compte qu'au chargement de map suivant.
C.ForceNoHDR = true

-- =====================================================================
--  2) CONFIG UNIVERSELLE (valeurs par defaut de TOUS les joueurs)
-- =====================================================================
--  Unites internes (celles passees aux fonctions GMod) :
--    saturation/contrast : 1 = neutre
--    brightness          : 0 = neutre
--    temperature         : -50 (froid/bleu) .. 0 .. +50 (chaud/orange)
--    tint*               : teinte additionnelle par canal, 0 = aucune
--  Le menu affiche tout en % : c'est juste de la cosmetique d'affichage.

-- Reglage valide en jeu le 26/08/2026 (export du menu !visuel).
C.Default = {
    enabled         = true,   -- filtres actives pour TOUT LE MONDE par defaut
    intensity       = 0.86,   -- dosage global

    -- --- Couleur (DrawColorModify) -------------------------------------
    saturation      = 1.3,
    contrast        = 1.04,
    brightness      = 0.02,
    temperature     = 1,
    tintR           = 0,
    tintG           = 0,
    tintB           = 0,

    -- --- Bloom (DrawBloom) ---------------------------------------------
    bloom           = true,
    bloomMultiply   = 0.22,
    bloomDarken     = 0.82,
    bloomSize       = 5,
    bloomPasses     = 1,
    bloomR          = 1,
    bloomG          = 0.96,
    bloomB          = 0.9,

    -- --- Nettete (DrawSharpen) -----------------------------------------
    -- SUNSET PERF 24/09/2026 : sharpen desactive par defaut (une copie d'ecran +
    -- une passe plein ecran de moins par image). Un joueur qui a sauvegarde son
    -- propre choix (menu !visuel, fichier data local) le garde : seules les
    -- valeurs jamais touchees suivent ce defaut.
    sharpen         = false,
    sharpenContrast = 0.37,
    sharpenDistance = 0.07,

    -- --- Vignette (maison, dessinee sous le HUD) ------------------------
    vignette        = false,
    vignetteAlpha   = 0.36,
    vignetteSize    = 0.07,

    -- --- Rayons de soleil (DrawSunbeams) --------------------------------
    sunbeams        = false,
    sunMultiply     = 0.66,
    sunDarken       = 0.26,
    sunSize         = 0.16,

    -- --- Flou de mouvement (DrawMotionBlur) ------------------------------
    motionblur      = false,
    mbAdd           = 0.12,
    mbDraw          = 1,
    mbDelay         = 0.008,
}

-- =====================================================================
--  3) DESCRIPTION DES REGLAGES (menu + bornes + export)
-- =====================================================================
--  Une seule source de verite : le menu, le clamp, le dosage global et
--  l'export sont tous generes a partir de cette liste.
--    min/max      : en unites d'AFFICHAGE (ce que voit le joueur)
--    scale        : affichage -> valeur interne (interne = affichage * scale)
--    neutral      : valeur interne "aucun effet" (dosage global)
--    blend        : true = le slider "Intensite" agit sur ce reglage
--    adv          : true = visible seulement en mode "reglages avances"

SunsetVisuel.Params = {
    -- Couleur
    { key = "saturation",  group = "couleur", label = "Saturation",  min = 0,   max = 200, scale = 0.01, unit = "%", neutral = 1, blend = true,
      help = "Vivacite des couleurs. 100 % = rendu GMod d'origine." },
    { key = "contrast",    group = "couleur", label = "Contraste",   min = 50,  max = 150, scale = 0.01, unit = "%", neutral = 1, blend = true },
    { key = "brightness",  group = "couleur", label = "Luminosite",  min = -40, max = 40,  scale = 0.01, unit = "",  neutral = 0, blend = true },
    { key = "temperature", group = "couleur", label = "Temperature", min = -50, max = 50,  scale = 1,    unit = "",  neutral = 0, blend = true,
      help = "Negatif = image froide (bleutee), positif = chaude (orangee)." },
    { key = "tintR", group = "couleur", label = "Teinte rouge", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },
    { key = "tintG", group = "couleur", label = "Teinte verte", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },
    { key = "tintB", group = "couleur", label = "Teinte bleue", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },

    -- Bloom
    { key = "bloomMultiply", group = "bloom", label = "Intensite",      min = 0, max = 300, scale = 0.01, unit = "%",  neutral = 0, blend = true,
      help = "Force de la lueur sur les zones claires." },
    { key = "bloomDarken",   group = "bloom", label = "Seuil (darken)", min = 0, max = 150, scale = 0.01, unit = "%",  neutral = 1, blend = false,
      help = "Plus c'est haut, moins de zones deviennent lumineuses." },
    { key = "bloomSize",     group = "bloom", label = "Rayon",          min = 1, max = 30,  scale = 1,    unit = "px", neutral = 9, blend = false },
    { key = "bloomPasses",   group = "bloom", label = "Passes",         min = 1, max = 3,   scale = 1,    unit = "",   neutral = 1, blend = false, adv = true,
      help = "Cout GPU : garder 1 sur un serveur RP charge." },
    { key = "bloomR", group = "bloom", label = "Lueur rouge", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },
    { key = "bloomG", group = "bloom", label = "Lueur verte", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },
    { key = "bloomB", group = "bloom", label = "Lueur bleue", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },

    -- Nettete
    { key = "sharpenContrast", group = "nettete", label = "Force", min = 0, max = 200, scale = 0.01, unit = "%", neutral = 0, blend = true },
    { key = "sharpenDistance", group = "nettete", label = "Rayon", min = 0, max = 300, scale = 0.01, unit = "%", neutral = 0, blend = false,
      help = "Au-dela de ~150 % l'image devient bruitee." },

    -- Vignette
    { key = "vignetteAlpha", group = "vignette", label = "Opacite", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 0,    blend = true },
    { key = "vignetteSize",  group = "vignette", label = "Largeur", min = 5, max = 60,  scale = 0.01, unit = "%", neutral = 0.28, blend = false },

    -- Rayons de soleil
    { key = "sunMultiply", group = "soleil", label = "Intensite", min = 0, max = 200, scale = 0.01, unit = "%", neutral = 0,    blend = true },
    { key = "sunDarken",   group = "soleil", label = "Seuil",     min = 0, max = 100, scale = 0.01, unit = "%", neutral = 0.95, blend = false },
    { key = "sunSize",     group = "soleil", label = "Taille",    min = 0, max = 50,  scale = 0.01, unit = "%", neutral = 0.12, blend = false },

    -- Flou de mouvement
    { key = "mbAdd",   group = "flou", label = "Trainee", min = 0, max = 100, scale = 0.01,  unit = "%",  neutral = 0,     blend = true },
    { key = "mbDraw",  group = "flou", label = "Opacite", min = 0, max = 100, scale = 0.01,  unit = "%",  neutral = 1,     blend = false, adv = true },
    { key = "mbDelay", group = "flou", label = "Delai",   min = 0, max = 50,  scale = 0.001, unit = "ms", neutral = 0.008, blend = false, adv = true },
}

-- Groupes affiches dans le menu (ordre = ordre d'affichage).
-- toggle = cle booleenne de Config.Default qui allume/coupe tout le groupe.
SunsetVisuel.Groups = {
    { id = "couleur",  label = "Couleur",           toggle = nil,          icon = "C" },
    { id = "bloom",    label = "Bloom",             toggle = "bloom",      icon = "B",
      note = "Effet le plus couteux en FPS." },
    { id = "nettete",  label = "Nettete",           toggle = "sharpen",    icon = "N" },
    { id = "vignette", label = "Vignette",          toggle = "vignette",   icon = "V" },
    { id = "soleil",   label = "Rayons de soleil",  toggle = "sunbeams",   icon = "S",
      note = "Visible seulement en exterieur, soleil a l'ecran." },
    { id = "flou",     label = "Flou de mouvement", toggle = "motionblur", icon = "F",
      note = "Desactive par defaut : beaucoup de joueurs n'aiment pas." },
}

-- =====================================================================
--  4) PRESETS (boutons du menu). Valeurs PARTIELLES fusionnees au defaut.
-- =====================================================================
SunsetVisuel.Presets = {
    { id = "neutre", label = "Neutre", values = {
        saturation = 1, contrast = 1, brightness = 0, temperature = 0,
        tintR = 0, tintG = 0, tintB = 0,
        bloom = false, sharpen = false, vignette = false, sunbeams = false, motionblur = false,
    } },
    { id = "leger", label = "Leger", values = {
        saturation = 1.06, contrast = 1.02, brightness = 0, temperature = 3,
        bloom = false, sharpen = true, sharpenContrast = 0.35, sharpenDistance = 0.6,
        vignette = true, vignetteAlpha = 0.1, sunbeams = false, motionblur = false,
    } },
    { id = "sunset", label = "Sunset", values = {} }, -- = Config.Default
    { id = "cinema", label = "Cinema", values = {
        saturation = 1.05, contrast = 1.14, brightness = -0.02, temperature = 9,
        bloom = true, bloomDarken = 0.8, bloomMultiply = 1.0, bloomSize = 12,
        sharpen = true, sharpenContrast = 0.4, sharpenDistance = 0.7,
        vignette = true, vignetteAlpha = 0.3, vignetteSize = 0.34,
        sunbeams = false, motionblur = false,
    } },
    { id = "vif", label = "Vif", values = {
        saturation = 1.32, contrast = 1.1, brightness = 0.02, temperature = 8,
        bloom = true, bloomDarken = 0.68, bloomMultiply = 1.5, bloomSize = 10,
        sharpen = true, sharpenContrast = 0.9, sharpenDistance = 0.8,
        vignette = true, vignetteAlpha = 0.14, sunbeams = false, motionblur = false,
    } },
}

