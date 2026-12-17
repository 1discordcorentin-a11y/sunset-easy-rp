-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/sh_config.lua
-- ============================================================
-- SHARED CONFIG - sunset_afk_v2
-- Tout ce qui est ici est accessible côté serveur ET client
-- (le cookie clicker a été retiré : plus de VIP / niveaux / coûts d'upgrade)
-- ============================================================

if sunsetAFK.config then table.Empty(sunsetAFK.config)
else sunsetAFK.config={} end

local cfg = sunsetAFK.config

cfg.command = "/afk"
cfg.secondsCooldown = 5
cfg.moneyGeneratedPerGeneration = 500
cfg.sunCoinGeneratedPerGeneration = 1
cfg.secondsPerMoneyGeneration = 60
cfg.moneyGenerationsPerSunCoinGeneration = 10  -- 10 x 60s = 10 min

cfg.afkPosition = Vector(673, -292, -12598)

-- Textes de l'écran AFK (DHTML)
cfg.welcomeText = "Bienvenue en Zone AFK !"
cfg.motivationText = "Reste AFK ici et gagne des Suncoins boutique F1 et de l'argent !"
cfg.nightModeOffText = "Appuie sur n'importe quelle touche pour quitter le mode nuit."

-- ============================================================
-- AUTO-AFK POLICE
-- Si un joueur sur un job police reste immobile (position ET angle de vue
-- inchangés) pendant un certain temps, il est automatiquement envoyé en zone AFK.
-- ============================================================

cfg.policeAutoAFK = {
    enabled = true,

    -- Durée d'inactivité avant l'envoi automatique en zone AFK (en secondes)
    inactivitySeconds = 15 * 60,    -- 15 minutes

    -- Fréquence de vérification (en secondes). Plus c'est bas, plus c'est précis,
    -- mais plus le serveur fait de checks. 5s est un bon compromis.
    checkInterval = 5,

    -- Jobs police concernés. On résout d'abord via les globals DarkRP
    -- (TEAM_POLICE / TEAM_CHIEF) s'ils existent, sinon on compare par nom de job.
    jobNames = {
        ["Policier"]              = true,   -- TEAM_POLICE
        ["*VIP* Chef de Police"]  = true,   -- TEAM_CHIEF
    },

    -- Tolérances : en-dessous, on considère que le joueur n'a pas bougé.
    minMoveDistance = 4,    -- units (distance de déplacement mini pour être "actif")
    minAngleDelta   = 5,    -- degrés (variation d'angle de vue mini pour être "actif")
}

-- ============================================================
-- Calculs dérivés (NE PAS modifier ces lignes)
-- ============================================================

cfg.secondsPerSunCoinGeneration = cfg.moneyGenerationsPerSunCoinGeneration * cfg.secondsPerMoneyGeneration

