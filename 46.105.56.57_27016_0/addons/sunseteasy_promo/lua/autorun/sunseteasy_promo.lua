-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/autorun/sunseteasy_promo.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Loader

    Outil toolgun (superadmin) pour placer des entites de promotion des
    produits boutique (armes, etc.) :
      - clic gauche dans le vide  -> cree une entite + menu de reglage DHTML
        (bande droite : modele, taille, rotation, inclinaison, roulis,
        hauteur, titre, description ; l'entite bouge EN DIRECT)
      - clic gauche sur une promo -> reouvre le menu pour la modifier
      - clic droit sur une promo  -> la supprime

    Persistance : MySQL via MySQLite (connexion partagee DarkRP/SBuy),
    table `promo_entities`, une ligne par entite et par map. Les entites
    reapparaissent apres reboot ET apres un cleanup map.

    Cote joueur : appuyer E sur l'entite affiche juste "Config en cours..."
    (la vraie vitrine client sera faite plus tard).

    /!\ sv_sql.lua n'est JAMAIS AddCSLuaFile.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_promo/sh_config.lua")
    AddCSLuaFile("sunseteasy_promo/cl_menu.lua")
    AddCSLuaFile("sunseteasy_promo/cl_list.lua")
    AddCSLuaFile("sunseteasy_promo/cl_popup.lua")

    include("sunseteasy_promo/sh_config.lua")
    include("sunseteasy_promo/sv_sql.lua")
    include("sunseteasy_promo/sv_promo.lua")
    include("sunseteasy_promo/sv_remplir.lua") -- remplissage du magasin du spawn
else
    include("sunseteasy_promo/sh_config.lua")
    include("sunseteasy_promo/cl_menu.lua")
    include("sunseteasy_promo/cl_list.lua")
    include("sunseteasy_promo/cl_popup.lua")
end

