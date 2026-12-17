-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/sunseteasy_easybuild/sh_config.lua
--[[
    Sunset EasyRP - EASY BUILD : reglages
    (le tool : Q > Outils > Construction > EasyBuild - Exclusif EasyRP)
]]--

SunsetEB = SunsetEB or {}
SunsetEB.Config = {
    -- Anti-troll : un cote de plaque ne depasse jamais cette longueur (en unites).
    -- 1 case = 47,45 unites (une plaque 1x1). 285 = 6 cases, environ 5,4 m.
    TailleMax = 285,

    -- Plus petit cote accepte (en dessous, la plaque est refusee).
    TailleMin = 16,

    -- Distance max entre le joueur et le point vise.
    Portee = 500,

    -- Pas de limite a part : chaque plaque compte comme un prop (limite de props normale).

    -- Les plaques posees sont figees : personne ne peut les deplacer (physgun, gravity gun,
    -- degel, Drive, tool Precision, E). Groupes qui peuvent quand meme les deplacer
    -- (elles se refigent des qu'on les lache). Exemple : Deplacer = { superadmin = true },
    Deplacer = {},

    -- QUI A ACCES (demande du 14/12/2026) : les VIP Diamant et Legendaire, pas le VIP Or. Le
    -- grade de staff ne donne rien : un staff sans VIP n'a pas acces, un staff qui a pris le VIP
    -- l'a comme un joueur. Le VIP vient de l'addon sunseteasy_vip (a part du grade SAM) :
    -- niveau 1 = Or, 2 = Diamant, 3 = Legendaire.
    VIPNiveauMin = 2,

    -- Pas pendant l'essai gratuit du VIP pris sur la boutique (anti-troll, comme AdvDupe2).
    -- false = l'essai y a droit aussi.
    PasEnEssai = true,

    -- Grades SAM qui ont acces dans tous les cas, VIP ou pas.
    GradesToujours = { superadmin = true },

    -- Temps minimum entre deux plaques (secondes).
    Delai = 0.5,

    -- Rayon de l'aimant (unites) : un point d'une plaque deja posee attire le viseur
    -- s'il passe a moins de cette distance (un peu plus quand on vise loin).
    Aimant = 10,
}

