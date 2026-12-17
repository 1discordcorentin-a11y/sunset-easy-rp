-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/autorun/sunseteasy_tirbut_load.lua
--[[
    SunsetEasyRP - Tir au but
    Loader

    Arme "Tir au but" (weapon_sunseteasy_tirbut) : clic gauche sur un joueur vise.
      - la victime devient un ragdoll couche sur le ventre, la tete tournee vers
        le tireur (c'est le "ballon") ;
      - le tireur devient un pantin que tout le monde voit : il se place, prend
        son elan en courant et frappe la tete comme un tir au but ;
      - au contact, le ragdoll de la victime part tres loin ;
      - quelques secondes plus tard, les deux joueurs redeviennent normaux, a leur
        place d'origine, comme si de rien n'etait (sh_config.lua).

    Arme "Coup de pied retourne" (weapon_sunseteasy_retourne), meme principe :
      - le tireur attrape la victime par les epaules, la plie en deux et lui met
        deux coups de genou dans le ventre ;
      - il la lance juste au-dessus de lui et la frappe d'un retourne
        acrobatique : son ragdoll part tres loin derriere lui
        (la victime est un pantin jusqu'au coup).

    Sur le meme principe (sh_combos.lua, un fichier sh_combo_*.lua chacun) :
      - "Lancer du marteau" (weapon_sunseteasy_marteau) : par les chevilles,
        trois tours sur lui-meme, lachee en spirale ;
      - "Shoryuken" (weapon_sunseteasy_shoryuken) : deux directs, uppercut saute
        en vrille, la victime part a la verticale ;
      - "Suplex" (weapon_sunseteasy_suplex) : par derriere, pont arriere, tete au
        sol, elle rebondit au loin ;
      - "Home run" (weapon_sunseteasy_homerun) : lancee en l'air puis frappee au
        pied-de-biche (simple modele dans la main, aucune arme donnee).

    Aucun degat. Pendant l'animation, les deux joueurs sont invisibles, immobiles,
    intouchables, et suivent la scene en camera exterieure.

    L'arme est chargee automatiquement depuis lua/weapons/.
]]--

SunsetTirBut = SunsetTirBut or {}

-- Combos a deux pantins (sh_combos.lua + un fichier par combo)
local tCombos = { "retourne", "marteau", "shoryuken", "suplex", "homerun" }

if SERVER then
    AddCSLuaFile("sunseteasy_tirbut/sh_config.lua")
    AddCSLuaFile("sunseteasy_tirbut/sh_tirbut.lua")
    AddCSLuaFile("sunseteasy_tirbut/sh_combos.lua")
    for _, s in ipairs(tCombos) do AddCSLuaFile("sunseteasy_tirbut/sh_combo_" .. s .. ".lua") end
    AddCSLuaFile("sunseteasy_tirbut/cl_tirbut.lua")
end

include("sunseteasy_tirbut/sh_config.lua")
include("sunseteasy_tirbut/sh_tirbut.lua")
include("sunseteasy_tirbut/sh_combos.lua")
for _, s in ipairs(tCombos) do include("sunseteasy_tirbut/sh_combo_" .. s .. ".lua") end

if SERVER then
    include("sunseteasy_tirbut/sv_tirbut.lua")
else
    include("sunseteasy_tirbut/cl_tirbut.lua")
end

