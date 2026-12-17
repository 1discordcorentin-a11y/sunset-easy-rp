-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/sh_config.lua
--[[
    SunsetEasyRP - Zone GF
    Configuration partagee
]]--

ZoneGF = ZoneGF or {}
ZoneGF.Config = ZoneGF.Config or {}

-- Commande console qui fait entrer / sortir de la zone GF (toggle).
-- Le joueur la tape dans sa console : "zonegf".
ZoneGF.Config.Command = "zonegf"

-- Position de teleportation quand on rejoint la zone GF.
ZoneGF.Config.JoinPos = Vector(-6949.774902, 3065.812500, 4864.031250)

-- Rayon de la "bulle audio" de l'arene (autour de JoinPos). Tout son emis a
-- l'interieur n'est entendu QUE par les joueurs en zone GF, et inversement.
-- Sert a couper les sons non rattaches a un joueur (impacts de balles, etc.).
-- L'arene etant un coin isole, ce rayon peut etre large sans gener le RP.
ZoneGF.Config.ArenaRadius = 4000

-- Nombre max de joueurs dans le lobby global.
ZoneGF.Config.MaxPlayers = 10

-- Distance max (en unites) du centre de la zone avant d'etre TP sur un spawn.
-- Le centre = point "center" pose via zonegf_addpoint, sinon JoinPos.
-- Ne sert que sans l'arene modele (addon sunseteasy_arene_gf) : avec elle, la
-- limite est sa boite, et ses 22 points remplacent ceux poses a la main.
ZoneGF.Config.MaxDistance = 1500

-- On ne reapparait pas a moins de cette distance (unites) d'un joueur GF vivant,
-- tant qu'un autre point est libre.
ZoneGF.Config.SpawnLibre = 450

-- Grades autorises a poser/effacer les points (en plus de IsSuperAdmin).
ZoneGF.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
}

-- Reserve de munitions donnee en entrant dans la zone et a chaque respawn
-- (les armes TFA utilisent les types de munitions standards du moteur).
ZoneGF.Config.AmmoAmount = 999

-- Duree (secondes) de la protection anti spawn-kill apres un respawn :
-- joueur transparent clignotant + degats bloques. Tirer annule la protection.
ZoneGF.Config.SpawnProtTime = 3

-- Duree (secondes) de la killcam (vue 3e personne sur le tueur) avant respawn.
-- En zone GF : pas d'ecran de coma medicmod, pas de zone NLR.
ZoneGF.Config.KillcamTime = 3

-- Recompense de frag : a chaque kill GF<->GF, le tueur regagne toute sa vie et
-- son kevlar est remonte a cette valeur (jamais reduit si deja superieur).
ZoneGF.Config.KillArmor = 100

-- Packs d'armes proposes dans le pop-up avant de rejoindre (classes TFA).
--   weapons    = armes donnees (le joueur est strip avant)
--   armor      = armure donnee UNIQUEMENT si le joueur en a MOINS (on n'ecrase
--                pas l'armure boutique, ex: 150)
--   ownWeapons = true -> le joueur garde ses armes perms (rien n'est touche)
ZoneGF.Config.Kits = {
    [1] = { weapons = { "tfa_usp", "tfa_ump45", "tfa_g36" }, armor = 100 },
    [2] = { weapons = { "tfa_colt1911", "tfa_smgp90", "tfa_tar21" }, armor = 100 },
    [3] = { ownWeapons = true },
}

-- Armes RETIREES en zone GF (physgun / gravity gun / toolgun) : strippees a
-- l'entree et au respawn, et impossibles a recuperer tant qu'on est en zone.
ZoneGF.Config.BannedWeapons = {
    ["weapon_physgun"]    = true, -- Physgun
    ["weapon_physcannon"] = true, -- Gravity gun
    ["gmod_tool"]         = true, -- Toolgun
    ["keys"]              = true, -- Clefs DarkRP
    ["itemstore_pickup"]  = true, -- Ramassage itemstore
    ["weapon_keypadchecker"] = true, -- Keypad checker
    ["weapon_fists"]      = true, -- Poings
    ["gmod_camera"]       = true, -- Camera
}

-- Entree de la zone = PNJ (entite "sunseteasy_zonegf_npc" a placer via le
-- spawnmenu, categorie SunsetEasyRP, puis a permaprops). Appuyer sur E dessus
-- ouvre le menu de la zone. (Remplace l'ancien totem 3D au sol.)
ZoneGF.Config.NPCModel = "models/Humans/Group01/male_07.mdl"

-- Nombre d'entrees affichees dans le classement.
ZoneGF.Config.LeaderboardCount = 50

-- Logo du serveur affiche en haut de la sidebar du menu (meme image que le F4).
ZoneGF.Config.LogoURL = "https://i.imgur.com/o0W9WLl.png"

