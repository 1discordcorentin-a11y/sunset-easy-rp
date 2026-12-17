-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/sh_config.lua
SGW = SGW or {}
SGW.Config = SGW.Config or {}

-- Hours when a giveaway can be started
SGW.Config.EnableHours = {
    ["12:30"] = true,
    ["13:30"] = true,
    ["14:30"] = true,
    ["15:30"] = true,
    ["16:30"] = true,
    ["17:30"] = true,
    ["18:30"] = true,
    ["19:30"] = true,
    ["20:30"] = true,
    ["21:30"] = true,
    ["22:30"] = true,
    ["23:30"] = true,
    ["00:30"] = true,
    ["01:30"] = true,
    ["02:30"] = true
}

-- Amount of suncoins to be win
SGW.Config.WinAmountSCoins = 50

-- Duration of a giveaway
SGW.Config.GiveawayDuration = 15 * 60

-- ==========================================================================
-- PLACEMENT DES HUD
-- Coordonnées en référence 1080p (1920x1080), mises à l'échelle automatiquement
-- par RX/RY sur toutes les résolutions. Modifie librement ces valeurs.
-- ==========================================================================

-- Popup d'invitation + barre fine "inscrit" (même emplacement : ils ne
-- s'affichent jamais en même temps). Calé à droite, juste sous le HUD infos
-- citoyen (opti_sunset_hud occupe x≈1580→1880, y≈50→200).
--   HUDPosX  : bord gauche (baisse pour aller vers la gauche)
--   HUDPosY  : hauteur (augmente pour descendre, si tu ajoutes des lignes au HUD citoyen)
--   HUDWidth : largeur
SGW.Config.HUDPosX  = 1580
SGW.Config.HUDPosY  = 210
SGW.Config.HUDWidth = 300

-- Bannière "X a gagné le giveaway" (centrée en haut par défaut).
--   WinnerPosX = 960 = centre horizontal de l'écran
--   WinnerPosY = hauteur de la bannière
SGW.Config.WinnerPosX = 960
SGW.Config.WinnerPosY = 55

-- Durée d'affichage de la bannière du gagnant (secondes).
SGW.Config.WinnerDisplayTime = 10

-- Délai avant fermeture automatique du popup d'invitation (secondes).
SGW.Config.PopupTimeout = 20

-- Touche pour participer depuis le popup (enum KEY_*). Pas de curseur souris en
-- jeu en DarkRP, donc la participation se fait au clavier (comme calltoaction).
-- Le nom est affiché automatiquement via input.GetKeyName. Change-la si elle
-- entre en conflit avec un bind de ton serveur (ex: KEY_E pour rester sur "+use").
SGW.Config.JoinKey = KEY_F2
