-- oink.industries
-- lua source: addons/sunseteasy_tags/lua/sunseteasy_tags/sh_config.lua
--[[
    SunsetEasyRP - Tags : configuration
]]--

SunsetTags.Config = {
    -- touche des tags (enums KEY_*) : appui bref = dernier sticker, maintenue = grille.
    -- G est deja pris (ceinture du concessionnaire, mute de la radio), T aussi (reddition police)
    Touche = KEY_J,

    -- distance max entre les yeux du joueur et la surface taguee (unites)
    Distance = 110,

    -- cote du tag (unites, ~1 unite = 2 cm)
    Taille = 52,

    -- prix d'un tag en Suncoins : une fois achete, il est debloque pour toujours
    -- (utilisations illimitees), garde en base MySQL
    Prix = 300,

    -- delai entre deux tags d'un meme joueur (secondes), garde meme s'il se reconnecte
    Delai = 60,

    -- tags gardes par joueur : au-dela, son plus ancien tag disparait
    MaxParJoueur = 1,

    -- tags gardes sur la map en tout : au-dela, le plus ancien disparait
    MaxTotal = 150,

    -- duree de vie d'un tag (secondes), 0 = jusqu'au reboot / cleanup de la map
    Duree = 600,

    -- son joue a la pose
    Son = "player/sprayer.wav",

    -- distance d'affichage par defaut (le joueur peut la changer : cl_sunset_tag_distance)
    DistanceAffichage = 3000,
}

-- grille ouverte a tous ; pour taguer il faut en plus avoir achete le tag
function SunsetTags.PeutTagger(ply)
    return IsValid(ply)
end

-- moderation : sunset_tag_effacer, sunset_tag_vider
function SunsetTags.EstAdmin(ply)
    return IsValid(ply) and ply:IsSuperAdmin()
end

