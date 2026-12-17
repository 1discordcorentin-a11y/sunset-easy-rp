-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/autorun/sunseteasy_purge_load.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Loader

    Evenement de soiree lance par un admin (purge_start, ou onglet Admin du menu) :
      - annonce de 5 min (sirene, la nuit tombe), puis 3 h de purge ;
      - nuit, brouillard epais, filtre sombre, cris de zombies au loin ;
      - tout le monde Citoyen, plus de metiers, plus de medecin (reapparition rapide), F4 bloque,
        safezones et Zone GF coupees, prisonniers liberes ;
      - points d'apparition dans les rues du centre-ville, protection a l'apparition, armes
        choisies dans le menu redonnees avec munitions a chaque reapparition ;
      - zombies dans les rues, vagues toutes les 30 min avec un boss, ravitaillements ;
      - series de kills avec prime, bonus de vie au kill, mort subite (points x2) a la fin ;
      - lune de sang (une fois, points x3), la Cible (le n°1 montre a tous), boss en 3 phases ;
      - camera sur le tueur en attendant la reapparition, recap perso de la soiree a la fin ;
      - garages de la purge : on y sort ses vehicules du concessionnaire ;
      - HUD en haut a gauche, menu (F6 ou !purge) : classement, armes, regles, admin ;
      - a la fin : top 5 recompense en argent DarkRP, chacun retrouve son metier.

    Tout se regle dans sunseteasy_purge/sh_config.lua.
]]--

SunsetPurge = SunsetPurge or {}

if SERVER then
    AddCSLuaFile("sunseteasy_purge/sh_config.lua")
    AddCSLuaFile("sunseteasy_purge/sh_etat.lua")
    AddCSLuaFile("sunseteasy_purge/cl_ambiance.lua")
    AddCSLuaFile("sunseteasy_purge/cl_hud.lua")
    AddCSLuaFile("sunseteasy_purge/cl_menu.lua")
    AddCSLuaFile("sunseteasy_purge/cl_garage.lua")

    include("sunseteasy_purge/sh_config.lua")
    include("sunseteasy_purge/sh_etat.lua")
    include("sunseteasy_purge/sv_points.lua")
    include("sunseteasy_purge/sv_core.lua")
    include("sunseteasy_purge/sv_combat.lua")
    include("sunseteasy_purge/sv_zombies.lua")
    include("sunseteasy_purge/sv_ravitaillement.lua")
    include("sunseteasy_purge/sv_garages.lua")
    include("sunseteasy_purge/sv_evenements.lua")
    include("sunseteasy_purge/sv_nodegraph.lua")
else
    include("sunseteasy_purge/sh_config.lua")
    include("sunseteasy_purge/sh_etat.lua")
    include("sunseteasy_purge/cl_ambiance.lua")
    include("sunseteasy_purge/cl_hud.lua")
    include("sunseteasy_purge/cl_menu.lua")
    include("sunseteasy_purge/cl_garage.lua")
end

