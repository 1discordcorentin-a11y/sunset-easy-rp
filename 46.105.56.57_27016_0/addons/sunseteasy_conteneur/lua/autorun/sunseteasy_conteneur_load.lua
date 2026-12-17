-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/autorun/sunseteasy_conteneur_load.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Loader

      - un conteneur arrive en ville toutes les 25 min de 17h00 a minuit, sur un
        point pose a l'outil "Conteneur : points d'apparition" ;
      - annonce aux metiers concernes (Citoyen + Illegal par defaut) + capsule en
        bas de l'ecran (F2 = GPS vers le conteneur, "Attention, votre vie peut
        etre en danger") ;
      - E maintenu devant le cadenas : la disqueuse le coupe (camera 3e personne,
        etincelles) ; tue, deconnecte, E relache... = ca s'arrete ;
      - les portes s'ouvrent, une mallette attend sur la table : E maintenu pour
        la forcer, lot selon la rarete (Commun, Rare, Epique, Legendaire =
        100 Suncoins + 100 000), pop-up DHTML du gain, log Discord.

    Modeles faits maison (conteneur, mallette, cadenas, disqueuse), signes
    SUNSET EASYRP ; sources dans _sources/sunseteasy_conteneur (pas sur le serveur).
    L'entite et l'outil sont charges automatiquement (lua/entities, lua/weapons).
]]--

SunsetConteneur = SunsetConteneur or {}

if SERVER then
    AddCSLuaFile("sunseteasy_conteneur/sh_config.lua")
    AddCSLuaFile("sunseteasy_conteneur/sh_conteneur.lua")
    AddCSLuaFile("sunseteasy_conteneur/cl_conteneur.lua")
    AddCSLuaFile("sunseteasy_conteneur/cl_gain.lua")
    AddCSLuaFile("sunseteasy_conteneur/cl_points.lua")

    include("sunseteasy_conteneur/sh_config.lua")
    include("sunseteasy_conteneur/sh_conteneur.lua")
    include("sunseteasy_conteneur/sv_config_prive.lua")   -- webhook Discord (jamais envoye aux joueurs)
    include("sunseteasy_conteneur/sv_conteneur.lua")
    include("sunseteasy_conteneur/sv_resources.lua")
else
    include("sunseteasy_conteneur/sh_config.lua")
    include("sunseteasy_conteneur/sh_conteneur.lua")
    include("sunseteasy_conteneur/cl_conteneur.lua")
    include("sunseteasy_conteneur/cl_gain.lua")
    include("sunseteasy_conteneur/cl_points.lua")
end

