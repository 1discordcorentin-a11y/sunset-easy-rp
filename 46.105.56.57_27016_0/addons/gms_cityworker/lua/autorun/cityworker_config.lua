-- oink.industries
-- lua source: addons/gms_cityworker/lua/autorun/cityworker_config.lua
CITYWORKER = CITYWORKER or {}

CITYWORKER.Config = CITYWORKER.Config or {}

--[[
  /$$$$$$  /$$   /$$                     /$$      /$$                     /$$                          
 /$$__  $$|__/  | $$                    | $$  /$ | $$                    | $$                          
| $$  \__/ /$$ /$$$$$$   /$$   /$$      | $$ /$$$| $$  /$$$$$$   /$$$$$$ | $$   /$$  /$$$$$$   /$$$$$$ 
| $$      | $$|_  $$_/  | $$  | $$      | $$/$$ $$ $$ /$$__  $$ /$$__  $$| $$  /$$/ /$$__  $$ /$$__  $$
| $$      | $$  | $$    | $$  | $$      | $$$$_  $$$$| $$  \ $$| $$  \__/| $$$$$$/ | $$$$$$$$| $$  \__/
| $$    $$| $$  | $$ /$$| $$  | $$      | $$$/ \  $$$| $$  | $$| $$      | $$_  $$ | $$_____/| $$      
|  $$$$$$/| $$  |  $$$$/|  $$$$$$$      | $$/   \  $$|  $$$$$$/| $$      | $$ \  $$|  $$$$$$$| $$      
 \______/ |__/   \___/   \____  $$      |__/     \__/ \______/ |__/      |__/  \__/ \_______/|__/      
                         /$$  | $$                                                                     
                        |  $$$$$$/                                                                     
                         \______/                                                                      
                                
                                                v1.0.4
                                    By: Silhouhat (76561198072551027)
                                      Licensed to: 76561197987428962

--]]

-- How often should we check (in seconds) for City Workers with no assigned jobs, so we can give them?
CITYWORKER.Config.Time = 15

-- Configuration for the DarkRP job.

/*
CITYWORKER.Config.Job = {
    name = "City Worker",

    color = Color( 20, 150, 20, 255 ),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_03.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/Group01/Female_06.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
        "models/player/Group01/Male_05.mdl",
        "models/player/Group01/Male_06.mdl",
        "models/player/Group01/Male_07.mdl",
        "models/player/Group01/Male_08.mdl",
        "models/player/Group01/Male_09.mdl"
    },
    description = "The city worker's job is to go around and fix leaks, fire hydrants, rubble, and electrical problems around the city, and get paid doing it!",
    weapons = { "cityworker_pliers", "cityworker_shovel", "cityworker_wrench" },
    command = "cityworker",
    max = 6,
    salary = 75,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citizens",
}
*/

------------
-- RUBBLE --
------------

CITYWORKER.Config.Rubble = {}

-- Whether or not rubble is enabled or disabled.
CITYWORKER.Config.Rubble.Enabled = true

-- Rubble models and the range of time (in seconds) it takes to clear them.
CITYWORKER.Config.Rubble.Models = {
    ["models/props_debris/concrete_debris128pile001a.mdl"] = { min = 20, max = 20 },
    ["models/props_debris/concrete_debris128pile001b.mdl"] = { min = 20, max = 20 },
    ["models/props_debris/concrete_floorpile01a.mdl"] = { min = 20, max = 20 },
    ["models/props_debris/concrete_cornerpile01a.mdl"] = { min = 20, max = 20 },
    ["models/props_debris/concrete_spawnplug001a.mdl"] = { min = 20, max = 20 },
    ["models/props_debris/plaster_ceilingpile001a.mdl"] = { min = 20, max = 20 },
}

-- Payout per second it takes to clear a given pile of rubble.
-- (i.e. 10 seconds = 10 * 30 = 300)
CITYWORKER.Config.Rubble.Payout = 200

-------------------
-- FIRE HYDRANTS --
-------------------

CITYWORKER.Config.FireHydrant = {}

-- Whether or not fire hydrants are enabled or disabled.
CITYWORKER.Config.FireHydrant.Enabled = true

-- The range for how long it takes to fix a fire hydrant.
-- Maximum value: 255 seconds.
CITYWORKER.Config.FireHydrant.Time = { min = 20, max = 20 }

-- Payout per second it takes to fix a fire hydrant.
CITYWORKER.Config.FireHydrant.Payout = 200

-----------
-- LEAKS --
-----------

CITYWORKER.Config.Leak = CITYWORKER.Config.Leak or {}

-- Whether or not leaks are enabled or disabled.
CITYWORKER.Config.Leak.Enabled = true

-- The range for how long it takes to fix a leak.
-- Maximum value: 255 seconds.
CITYWORKER.Config.Leak.Time = { min = 20, max = 20 }

-- Payout per second it takes to fix a leak.
CITYWORKER.Config.Leak.Payout = 200

--------------
-- ELECTRIC --
--------------

CITYWORKER.Config.Electric = CITYWORKER.Config.Electric or {}

-- Whether or not electrical problems are enabled or disabled.
CITYWORKER.Config.Electric.Enabled = true

-- The range for how long it takes to fix an electrical problem.
-- Maximum value: 255 seconds.
CITYWORKER.Config.Electric.Time = { min = 20, max = 20 }

-- Payout per second it takes to fix an electrical problem.
CITYWORKER.Config.Electric.Payout = 200

----------------------------
-- LANGUAGE CONFIGURATION --
----------------------------

CITYWORKER.Config.Language = {
    ["FireHydrant"]         = "Fixation de la bouche d'incendie...",
    ["Leak"]                = "Réparation de la fuite en cours...",
    ["Electric"]            = "Réparation du problème électrique en cours...",
    ["Rubble"]              = "Nettoyage des débris...",

    ["CANCEL"]              = "Appuyez sur F2 pour annuler la réparation !",
    ["PAYOUT"]              = "Vous avez gagner %s grâce à votre réparation !",
    ["CANCELLED"]           = "Vous avez annulez votre action !",
    ["NEW_JOB"]             = "Vous avez une nouvelle demande de réparation !",
    ["NOT_CITY_WORKER"]     = "Vous n'êtes pas de la DIR !",
    ["JOB_WORKED"]          = "Cela est déjà en cours de réparation !",
    ["ASSIGNED_ELSE"]       = "Cela a été assigné à un autre agent de la DIR !",
}
