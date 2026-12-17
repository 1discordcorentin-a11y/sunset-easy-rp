-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/sunset_jail/sh_config.lua
--[[
    SunsetEasyRP - Jail System V2
    Configuration partagee
]]--

SJail = SJail or {}
SJail.Config = SJail.Config or {}

-- Mode debug : active les prints verbeux (a laisser sur false en production)
SJail.Config.Debug = false

-- Grades admin autorises
SJail.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true
}

-- Commande pour ouvrir le menu jail
SJail.Config.JailCommand = "!sjail"

-- Commande pour unjail un joueur
SJail.Config.UnjailCommand = "!sunjail"

-- Position de la jail (hors map)
SJail.Config.JailPos = Vector(-19947, 2123, -6327)

-- Distance max avant teleportation forcee
SJail.Config.MaxDistance = 500 ^ 2

-- Argent gagne par minute en jail
SJail.Config.MoneyPerMinute = 500

-- Temps entre chaque gain d'argent (en secondes)
SJail.Config.MoneyInterval = 60

-- Mute le chat en jail
SJail.Config.MuteChatWhileJailed = true

-- Prefixes autorises en jail
SJail.Config.ChatMuteWhitelist = { "/report", "@", "!ticket" }

