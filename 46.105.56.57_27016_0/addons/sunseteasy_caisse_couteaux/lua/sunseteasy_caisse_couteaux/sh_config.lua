-- oink.industries
-- lua source: addons/sunseteasy_caisse_couteaux/lua/sunseteasy_caisse_couteaux/sh_config.lua
--[[
    Caisse Couteaux CS : réglages partagés (envoyés aux joueurs : rien de secret ici).
    Les chances sont dans sv_config.lua, qui reste sur le serveur.
]]--

local C = {}
SunsetCouteaux.Config = C

C.Nom = "Caisse Couteaux CS"
C.Prix = 500 -- Suncoins

-- Images des couteaux (fond transparent, détourées par ChatGPT le 12/12/2026) : <classe sans « csgo_ »>.webp
-- Sources : Dev EasyRP/maquettes/caisse-couteaux/couteaux ; en ligne dans /var/www/boutique-assets/couteaux/ sur le VPS
C.Images = "https://sunsetgames.fr/boutique-assets/couteaux/"

-- Raretés, de la plus courante à la plus rare (mêmes couleurs que le Reroll)
C.Raretes = {
    { nom = "Commun",     couleur = "#c9d4ef" },
    { nom = "Peu commun", couleur = "#2ee6a8" },
    { nom = "Rare",       couleur = "#4da3ff" },
    { nom = "Épique",     couleur = "#b066ff" },
    { nom = "Légendaire", couleur = "#ffb155" },
    { nom = "Mythique",   couleur = "#ff4d6d" },
}

-- À partir de cette rareté, le couteau gagné est annoncé à tout le serveur (4 = Épique, comme le Reroll)
C.AnnonceRareteMin = 4
C.Annonce = { texte = "a ouvert une Caisse Couteaux CS", bas = "Quelle chance !" }

-- Durée de la roulette dans la page (secondes) : l'annonce part juste après
C.DureeAnimation = 6

-- Les 36 couteaux : classe, couteau, skin, rareté (1 = Commun ... 6 = Mythique).
-- Classement validé par le gérant le 12/12/2026 : note du couteau (Karambit 6, Butterfly 5, M9 4, Flip 3,
-- Falchion 2, Shadow Daggers 1) + note du skin (Fade, Marble Fade, Lore 3 ; Tiger Tooth, Crimson Webs,
-- Case Hardened 2 ; Night, Ultraviolet 1) : 9 = Mythique, 8 = Légendaire, 7 = Épique, 6 = Rare, 4-5 = Peu commun, 2-3 = Commun.
C.Couteaux = {
    { "csgo_karambit_fade",         "Karambit",       "Fade",          6 },
    { "csgo_karambit_lore",         "Karambit",       "Lore",          6 },
    { "csgo_karambit_marblefade",   "Karambit",       "Marble Fade",   6 },
    { "csgo_karambit_case",         "Karambit",       "Case Hardened", 5 },
    { "csgo_karambit_crimsonwebs",  "Karambit",       "Crimson Webs",  5 },
    { "csgo_karambit_ultraviolet",  "Karambit",       "Ultraviolet",   4 },

    { "csgo_butterfly_fade",        "Butterfly",      "Fade",          5 },
    { "csgo_butterfly_marblefade",  "Butterfly",      "Marble Fade",   5 },
    { "csgo_butterfly_case",        "Butterfly",      "Case Hardened", 4 },
    { "csgo_butterfly_crimsonwebs", "Butterfly",      "Crimson Webs",  4 },
    { "csgo_butterfly_night",       "Butterfly",      "Night",         3 },
    { "csgo_butterfly_ultraviolet", "Butterfly",      "Ultraviolet",   3 },

    { "csgo_m9_fade",               "M9 Bayonet",     "Fade",          4 },
    { "csgo_m9_lore",               "M9 Bayonet",     "Lore",          4 },
    { "csgo_m9_marblefade",         "M9 Bayonet",     "Marble Fade",   4 },
    { "csgo_m9_case",               "M9 Bayonet",     "Case Hardened", 3 },
    { "csgo_m9_crimsonwebs",        "M9 Bayonet",     "Crimson Webs",  3 },
    { "csgo_m9_ultraviolet",        "M9 Bayonet",     "Ultraviolet",   2 },

    { "csgo_flip_fade",             "Flip",           "Fade",          3 },
    { "csgo_flip_lore",             "Flip",           "Lore",          3 },
    { "csgo_flip_marblefade",       "Flip",           "Marble Fade",   3 },
    { "csgo_flip_case",             "Flip",           "Case Hardened", 2 },
    { "csgo_flip_crimsonwebs",      "Flip",           "Crimson Webs",  2 },
    { "csgo_flip_ultraviolet",      "Flip",           "Ultraviolet",   2 },

    { "csgo_falchion_fade",         "Falchion",       "Fade",          2 },
    { "csgo_falchion_marblefade",   "Falchion",       "Marble Fade",   2 },
    { "csgo_falchion_case",         "Falchion",       "Case Hardened", 2 },
    { "csgo_falchion_crimsonwebs",  "Falchion",       "Crimson Webs",  2 },
    { "csgo_falchion_tiger",        "Falchion",       "Tiger Tooth",   2 },
    { "csgo_falchion_ultraviolet",  "Falchion",       "Ultraviolet",   1 },

    { "csgo_daggers_fade",          "Shadow Daggers", "Fade",          2 },
    { "csgo_daggers_marblefade",    "Shadow Daggers", "Marble Fade",   2 },
    { "csgo_daggers_case",          "Shadow Daggers", "Case Hardened", 1 },
    { "csgo_daggers_tiger",         "Shadow Daggers", "Tiger Tooth",   1 },
    { "csgo_daggers_webs",          "Shadow Daggers", "Crimson Webs",  1 },
    { "csgo_daggers_ultraviolet",   "Shadow Daggers", "Ultraviolet",   1 },
}

-- Recherche rapide : classe -> { classe, couteau, skin, rareté }
SunsetCouteaux.Par = {}
for _, d in ipairs(C.Couteaux) do SunsetCouteaux.Par[d[1]] = d end

function SunsetCouteaux.Nom(classe)
    local d = SunsetCouteaux.Par[classe]
    return d and (d[2] .. " | " .. d[3]) or tostring(classe)
end

function SunsetCouteaux.Rarete(i)
    return C.Raretes[i] or C.Raretes[1]
end

