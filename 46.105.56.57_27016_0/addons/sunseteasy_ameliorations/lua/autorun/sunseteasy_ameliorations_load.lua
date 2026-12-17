-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/autorun/sunseteasy_ameliorations_load.lua
--[[
    SunsetEasyRP - Caisses mystère (améliorations d'armes TFA)
    Loader

    Onglet « Caisse mystère » du menu F1 (boutique AShop), payé en Suncoins :
      - caisses d'amélioration, ARME PAR ARME (modèle d'arme : toutes les AK-47 du joueur) :
        chargeur, canon (dégâts), poignée (précision), rechargement rapide.
        Chaque ouverture tire une rareté puis une valeur, qui REMPLACE l'ancienne (même moins bonne).
      - caisse Couleurs : traçantes et couleur de la flamme, collection PAR JOUEUR
        (une couleur débloquée vaut pour toutes ses armes, il choisit laquelle il porte).
      - achats directs : compteur d'éliminations (par arme), échange des améliorations entre deux armes.
    Les tirages Épique, Légendaire et Mythique sont annoncés à tout le serveur (annonce de la boutique, en haut à droite).

    Fichiers :
      sh_config.lua   prix, raretés (sans les chances), valeurs, couleurs   (envoyé aux joueurs)
      sv_config.lua   les CHANCES de chaque rareté                          (jamais envoyé aux joueurs)
      sh_ameliorations.lua  effets sur les armes TFA (chargeur, dégâts, précision, recharge, traçantes, flamme)
      sv_ameliorations.lua  base MySQL, achats, tirages, compteur, échange, commandes console
      cl_ameliorations.lua  données du joueur, compteur d'éliminations à l'écran
      cl_caisses.lua        le panneau « Caisse mystère » (Lua pur : 32 et 64 bits)
      effects/sunset_traceur, effects/sunset_flamme
]]--

SunsetAmelio = SunsetAmelio or {}

if SERVER then
    AddCSLuaFile("sunseteasy_ameliorations/sh_config.lua")
    AddCSLuaFile("sunseteasy_ameliorations/sh_ameliorations.lua")
    AddCSLuaFile("sunseteasy_ameliorations/cl_ameliorations.lua")
    AddCSLuaFile("sunseteasy_ameliorations/cl_caisses.lua")
end

include("sunseteasy_ameliorations/sh_config.lua")
include("sunseteasy_ameliorations/sh_ameliorations.lua")

if SERVER then
    include("sunseteasy_ameliorations/sv_config.lua")
    include("sunseteasy_ameliorations/sv_ameliorations.lua")
else
    include("sunseteasy_ameliorations/cl_ameliorations.lua")
    include("sunseteasy_ameliorations/cl_caisses.lua")
end

