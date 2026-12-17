-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/autorun/sunseteasy_saisons_load.lua
--[[
    SunsetEasyRP - Saisons
    Loader

    Decor de saison, active selon la date (serveur) : l'automne (avec Halloween par-dessus) et
    l'hiver (avec Noel par-dessus). Meme socle : periodes, textures de la carte, ambiance, options
    du joueur, decorations, outil, chasses. Hiver : neige, sols enneiges, bruit des pas, spawn
    d'hiver, boules de neige, bonshommes ; Noel : guirlandes, marche, chasse aux cadeaux,
    calendrier de l'Avent, traineau, feux d'artifice, bonnet.

    Automne :
      - vegetation de la carte aux couleurs d'automne (textures remplacees cote client, la
        carte n'est pas modifiee) ;
      - brouillard chaud, leger filtre de couleur, ciel teinte ;
      - feuilles qui tombent des arbres, tapis de feuilles au pied des arbres, rafales ;
      - ambiance sonore (corbeaux, froissement des tas de feuilles ; plus de vent) ;
      - pack de props fait maison (citrouilles, bottes de paille, epouvantail...) poses par
        defaut autour de la mairie et modifiables en jeu avec l'outil "Decorations d'automne".

    Periode halloween (par-dessus l'automne) : ambiance sombre, citrouilles sculptees, pack de
    props Halloween, chauves-souris, sons lugubres, chasse aux citrouilles (Suncoins), screamer
    quand on touche une toile d'araignee avec E.
    Tout se coupe hors periode.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_saisons/sh_config.lua")
    AddCSLuaFile("sunseteasy_saisons/sh_periode.lua")
    AddCSLuaFile("sunseteasy_saisons/sh_placements.lua")
    AddCSLuaFile("sunseteasy_saisons/sh_props.lua")
    AddCSLuaFile("sunseteasy_saisons/sh_loisirs.lua")
    AddCSLuaFile("sunseteasy_saisons/cartes/rp_rockford_v2b.lua")
    AddCSLuaFile("sunseteasy_saisons/cartes/rp_rockford_v2b_hiver.lua")
    AddCSLuaFile("sunseteasy_saisons/cartes/rp_rockford_v2b_noel.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_options.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_textures.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_ambiance.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_feuilles.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_sol.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_sons.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_deco.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_halloween.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_chasse.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_tombes.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_toile.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_hiver.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_guirlandes.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_feux_formes.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_noel.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_repas.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_sapin.lua")
    AddCSLuaFile("sunseteasy_saisons/cl_loisirs.lua")

    include("sunseteasy_saisons/sh_config.lua")
    include("sunseteasy_saisons/sh_periode.lua")
    include("sunseteasy_saisons/sh_placements.lua")
    include("sunseteasy_saisons/sh_props.lua")
    include("sunseteasy_saisons/sh_loisirs.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b_hiver.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b_noel.lua")
    include("sunseteasy_saisons/sv_periode.lua")
    include("sunseteasy_saisons/sv_deco.lua")
    include("sunseteasy_saisons/sv_resources.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b_chasse.lua")   -- cachettes : serveur uniquement
    include("sunseteasy_saisons/sv_chasse.lua")
    include("sunseteasy_saisons/sv_hiver.lua")
    include("sunseteasy_saisons/sv_noel.lua")
    include("sunseteasy_saisons/sv_repas.lua")
    include("sunseteasy_saisons/sv_guirlandes.lua")
    include("sunseteasy_saisons/sv_loisirs.lua")
else
    include("sunseteasy_saisons/sh_config.lua")
    include("sunseteasy_saisons/sh_periode.lua")
    include("sunseteasy_saisons/sh_placements.lua")
    include("sunseteasy_saisons/sh_props.lua")
    include("sunseteasy_saisons/sh_loisirs.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b_hiver.lua")
    include("sunseteasy_saisons/cartes/rp_rockford_v2b_noel.lua")
    include("sunseteasy_saisons/cl_options.lua")    -- convars + suivi de l'etat, donc en premier
    include("sunseteasy_saisons/cl_textures.lua")
    include("sunseteasy_saisons/cl_ambiance.lua")
    include("sunseteasy_saisons/cl_feuilles.lua")   -- vent + arbres proches, utilises par sol / sons / deco
    include("sunseteasy_saisons/cl_sol.lua")
    include("sunseteasy_saisons/cl_sons.lua")
    include("sunseteasy_saisons/cl_deco.lua")
    include("sunseteasy_saisons/cl_halloween.lua")
    include("sunseteasy_saisons/cl_chasse.lua")
    include("sunseteasy_saisons/cl_tombes.lua")
    include("sunseteasy_saisons/cl_toile.lua")      -- screamer des toiles d'araignee (touche E)
    include("sunseteasy_saisons/cl_hiver.lua")
    include("sunseteasy_saisons/cl_guirlandes.lua")
    include("sunseteasy_saisons/cl_feux_formes.lua")
    include("sunseteasy_saisons/cl_noel.lua")
    include("sunseteasy_saisons/cl_repas.lua")
    include("sunseteasy_saisons/cl_sapin.lua")
    include("sunseteasy_saisons/cl_loisirs.lua")
end

