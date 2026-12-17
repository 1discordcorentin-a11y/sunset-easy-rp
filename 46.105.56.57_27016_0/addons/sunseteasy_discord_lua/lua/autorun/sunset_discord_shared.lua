-- oink.industries
-- lua source: addons/sunseteasy_discord_lua/lua/autorun/sunset_discord_shared.lua
-- =====================================================================
--  Sunset EasyRP — Liaison Discord (récompense en jeu)
--  Fichier PARTAGÉ (client + serveur) : config non sensible uniquement.
--  Les identifiants MySQL sont dans le fichier SERVEUR (jamais envoyé aux clients).
-- =====================================================================

SunsetDiscord = SunsetDiscord or {}

SunsetDiscord.Config = {
    InviteURL    = "https://discord.gg/mPabjxarMP", -- lien d'invitation Discord
    RewardAmount = 200000,                          -- argent DarkRP donné (côté serveur)
    RewardLabel  = "200.000$",                      -- affichage (pop-up + chat)
    ServerName   = "Sunset EasyRP",

    -- --- Avantage récurrent : Suncoins tant que le joueur RESTE sur le Discord ---
    -- Le montant et la période font autorité CÔTÉ SERVEUR uniquement ; le client ne
    -- s'en sert que pour l'affichage (il ne peut rien déclencher, cf. sunset_discord_server).
    SunCoinAmount  = 1,            -- Suncoins donnés à chaque palier
    SunCoinMinutes = 30,           -- durée de jeu (hors AFK) entre deux gains
    SunCoinLabel   = "1 Suncoin",  -- affichage
    SunCoinEvery   = "30 min",     -- affichage

    -- Pas cumulable : ne gagnent RIEN ici les grades qui ont déjà des Suncoins
    -- de grade (SBuy.Config.VIPsRanks, F1), tout le staff (SAdmin.Config.AdminRanks,
    -- en service ou non) et les grades listés ci-dessous.
    SunCoinExcludedRanks = {
        ["gerant"] = true,
    },
}

-- Noms des messages réseau (tous SERVEUR -> CLIENT : l'addon n'écoute RIEN
-- venant du client, aucun gain ne peut donc être déclenché depuis le jeu).
SunsetDiscord.Net = {
    Open     = "sunset_discord_open",     -- sv -> cl : ouvre le pop-up
    Reward   = "sunset_discord_reward",   -- sv -> cl : récompense reçue (ferme le pop-up + notif)
    Announce = "sunset_discord_announce", -- sv -> all : message dans le chat
    Tick     = "sunset_discord_tick",     -- sv -> cl : palier de 30 min atteint (gagné / raté)
}

-- Résultats possibles d'un palier de 30 min (envoyés sur NET.Tick)
SunsetDiscord.Tick = {
    Granted    = 1, -- Suncoin(s) crédité(s)
    NotLinked  = 2, -- jamais vérifié sur le Discord
    LeftGuild  = 3, -- vérifié mais a quitté le Discord
}

-- Écran demandé à l'ouverture du pop-up (envoyé sur NET.Open).
-- Attention : ne pas nommer cette table « Popup », le client utilise déjà
-- SunsetDiscord.Popup pour le panel VGUI en cours.
SunsetDiscord.Screen = {
    Join = 1, -- "Rejoins le Discord" : jamais vérifié, 200.000$ + Suncoins à gagner
    Back = 2, -- "Reviens sur le Discord" : déjà payé mais parti, il rate les Suncoins
}

-- Thème aligné sur la boutique gms_ashop (fond sombre chaud + orange + or)
SunsetDiscord.Theme = {
    Orange  = Color(231, 121, 7),         -- accent + bouton principal (boutique)
    OrangeH = Color(233, 139, 25),        -- survol (StateOn boutique)
    Gold    = Color(246, 184, 46),        -- valeur récompense (or, comme les coins)
    Good    = Color(50, 203, 113),        -- coche succès (Good boutique)
    Bg      = Color(26, 24, 16),          -- fond du cadre (Grad1_0)
    Bg2     = Color(43, 39, 28),          -- tuile / panneau (entryColor)
    Text    = Color(231, 240, 241),       -- White
    Muted   = Color(231, 240, 241, 130),  -- White ~50 %
    Red     = Color(230, 77, 62),         -- croix (badInput)
}
SunsetDiscord.Round = 8 -- arrondi (ashop.Config.round)

