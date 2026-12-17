-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/sunseteasy_kitreparation/sh_config.lua
--[[
    SunsetEasyRP - Kit de reparation
    Configuration partagee (serveur + client)
]]--

SunsetKitRepa = SunsetKitRepa or {}
SunsetKitRepa.Config = SunsetKitRepa.Config or {}
local C = SunsetKitRepa.Config

-- Prix d'un kit au PNJ ($)
C.Prix = 50000

-- Reparations possibles avec un kit : il disparait des qu'il est vide
C.Utilisations = 1

-- Temps a maintenir clic gauche pour reparer (secondes)
C.DureeReparation = 12

-- Portee : distance max entre les yeux du joueur et le point vise du vehicule
C.Portee = 110

-- true = uniquement ses propres vehicules (proprietaire, ou cles DarkRP donnees)
C.SeulementSesVehicules = true

-- true = impossible d'acheter un kit si on en a deja un sur soi
C.UnSeulKit = true

-- PNJ vendeur (entite sunseteasy_kitreparation_npc)
C.ModelePNJ = "models/Humans/Group02/male_02.mdl"
C.DistancePNJ = 150

-- Logo du serveur en haut du menu (meme image que le F4 / la Zone GF / le PPA)
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Ne pas toucher
C.Arme = "weapon_sunseteasy_kitreparation"
C.Modele = "models/sunseteasy_kitreparation/caisse_outils.mdl"

