-- oink.industries
-- lua source: addons/sunseteasy_ban/lua/sunset_ban/sh_config.lua
--[[
    SunsetEasyRP - Ban System (sunseteasy_ban)
    Configuration partagee

    Principe : quand un joueur est ban via SAM, il n'est PLUS kick du serveur.
    Il est retenu dans une "salle de ban" (hors map) avec un ecran fullscreen
    qui lui affiche sa sanction. S'il reste connecte, son temps de ban s'ecoule
    2x plus vite et il gagne de l'argent (comme la jail).
]]--

SBan = SBan or {}
SBan.Config = SBan.Config or {}

-- Mode debug : active les prints verbeux (a laisser sur false en production)
SBan.Config.Debug = false

-- Position de la salle de ban (hors map, meme salle que la jail)
SBan.Config.BanPos = Vector(-19947, 2123, -6327)

-- Argent gagne par minute en restant connecte pendant le ban (comme la jail).
-- Les bans PERMANENTS ne generent pas d'argent (aucun interet, evite le farm AFK).
SBan.Config.MoneyPerMinute = 500
SBan.Config.MoneyInterval = 60

-- Multiplicateur de temps quand le joueur reste connecte.
-- 2 = chaque seconde reelle passee sur le serveur retire 2 secondes de ban.
-- (Implemente en retirant (multiplicateur - 1) seconde supplementaire par seconde.)
SBan.Config.TimeMultiplier = 2

-- Lien Discord affiche pour les demandes de deban
SBan.Config.DiscordURL = "https://discord.gg/mPabjxarMP"

-- Lien boutique pour payer un deban (bouton "PAYER UN DEBAN")
SBan.Config.UnbanShopURL = "https://sunsetgames.fr/boutique-easyrp/produit/unban"

-- Prefixes de chat encore autorises pendant le ban.
-- "/unownalldoors" est necessaire : execute automatiquement a l'application du ban.
SBan.Config.ChatMuteWhitelist = { "/report", "@", "!ticket", "/unownalldoors" }

-- true = les bans PERMANENTS gardent le comportement classique (connexion refusee).
-- false = les permas sont aussi retenus sur l'ecran de ban (sans compteur).
SBan.Config.KickPermaBans = false

-- Grades EXEMPTES du blocage reseau/concommands pendant un ban.
-- Ils restent sur l'ecran de ban (restrictions chat/props conservees) mais
-- gardent leurs commandes : un superadmin (owner) qui se ban pour tester peut
-- ainsi se deban depuis sa propre console ("sam unban STEAM_...").
SBan.Config.NetblockExemptRanks = {
    ["superadmin"] = true
}

