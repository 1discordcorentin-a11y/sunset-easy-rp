-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/sunset_npcrobbery/sh_config.lua
SNR = SNR or {}
SNR.Config = SNR.Config or {}

-- The name of the garry's mod Server
SNR.Config.ServerName = "Sunset EasyRP"

-- Distance to display the NPC and bag 3D2D
SNR.Config.Distance3D2D = 350 ^ 2

-- Min police to start a robbery
SNR.Config.MinPoliceRobbery = 4

-- The time before the NPC drop the bag
SNR.Config.TimeBeforeBags = 30

-- Cooldown before a another robbery
SNR.Config.CooldownRobbery = 30 * 60 -- 30 minutes

-- Cooldown between two robberys
SNR.Config.CooldownBetweenRobberys = 10

-- The speedtime up by second when the player aiming the NPC
SNR.Config.AimingSpeed = 1.5

-- Jobs who can do robbery
SNR.Config.JobsRobbery = {
    ["Voleur"] = true,
    ["Braqueur"] = true
}

-- The class of the weapons to up the speed time when the NPC is aiming
SNR.Config.ClassWeapon = {
    ["tfa_"] = true,
	["tigg_"] = true,
    ["doi_"] = true
}

-- Min Wining price at the end of the robbery
SNR.Config.MinPriceRobbery = 30000

-- Max Wining price at the end of the robbery
SNR.Config.MaxPriceRobbery = 40000

-- Police sound when a robbery started
SNR.Config.PoliceSoundEffect = "ambient/alarms/siren.wav"

-- Model of the money bag
SNR.Config.ModelMoneyBag = "models/props_c17/SuitCase_Passenger_Physics.mdl"

-- Min amount of bags to spawn
SNR.Config.MinMoneyBagsSpawn = 1

-- Max amount of bags to spawn
SNR.Config.MaxMoneyBagsSpawn = 3

-- The discount for the cops
SNR.Config.DiscountCops = 0.20 -- 0.20 = 20% | 1 = 100%

-- The list of jobs that will receive an alert when a robbery starts
SNR.Config.PoliceTeams = {
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}

-- The list of admin ranks to have access to create or delete a npc
SNR.Config.AdminRanks = {
    ["superadmin"] = true
}

-- Enable or not the alarm sound
SNR.Config.EnableAlarmSound = true

-- The dir of the alarm
-- For a list of all the usable sounds, go to: https://maurits.tv/data/garrysmod/wiki/wiki.garrysmod.com/index8f77.html
SNR.Config.AlarmSoundDir = "ambient/alarms/alarm1.wav"

-- The volume of the alarm
SNR.Config.AlarmSoundVolume = 0.5 -- 0.5 = 50% | 1.0 = 100%

-- Enable the animation for fear
SNR.Config.EnableFearAnimation = true

-- The name of the animation
-- For a list of all the usable ainimations, go to: https://pastebin.com/7Ezumawk
SNR.Config.FearAnimationName = "cower_Idle"
