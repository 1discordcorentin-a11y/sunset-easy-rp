-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/autorun/sunseteasy_ppa_load.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Loader

    Deux permis (leger = pistolets, lourd = fusils d'assaut, SMG, pompes...),
    passes au stand de tir : on parle au PNJ, on est teleporte au poste de tir
    et on doit toucher des cibles jaunes, vite, avec 3 erreurs au plus
    (comme un entrainement de visee de CS2). Une seule epreuve a la fois.
    Le permis n'est PAS sauvegarde : il faut le repasser a chaque connexion.

    Le stand (models/sunseteasy_ppa/stand_tir_v2.mdl) est pose automatiquement a la
    position de sh_config.lua. Le PNJ est a poser via le spawnmenu (categorie
    SunsetEasyRP) puis a sauvegarder en permaprop.

    Tout joueur qui a un permis recoit la carte "Permis de port d'arme"
    (weapon_sunseteasy_ppa_carte) : photo Steam, nom RP et permis, visibles en main.
    /setlicense (DarkRP) donne les deux permis, /unsetlicense les retire.

    Les entites (PNJ, stand, cible) et les armes (examen, carte) sont chargees
    automatiquement depuis lua/entities/ et lua/weapons/.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_ppa/sh_config.lua")
    AddCSLuaFile("sunseteasy_ppa/sh_ppa.lua")
    AddCSLuaFile("sunseteasy_ppa/cl_menu.lua")
    AddCSLuaFile("sunseteasy_ppa/cl_hud.lua")
    AddCSLuaFile("sunseteasy_ppa/cl_carte.lua")

    include("sunseteasy_ppa/sh_config.lua")
    include("sunseteasy_ppa/sh_ppa.lua")
    include("sunseteasy_ppa/sv_ppa.lua")
    include("sunseteasy_ppa/sv_stand.lua")
    include("sunseteasy_ppa/sv_controle.lua")
    include("sunseteasy_ppa/sv_resources.lua")
else
    include("sunseteasy_ppa/sh_config.lua")
    include("sunseteasy_ppa/sh_ppa.lua")
    include("sunseteasy_ppa/cl_menu.lua")
    include("sunseteasy_ppa/cl_hud.lua")
    include("sunseteasy_ppa/cl_carte.lua")
end

