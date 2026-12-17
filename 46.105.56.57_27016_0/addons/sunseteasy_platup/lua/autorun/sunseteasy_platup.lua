-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/autorun/sunseteasy_platup.lua
--[[
    Sunset EasyRP - PlateUp (sunseteasy_platup)
    Loader

    Mini-jeu de cuisine inspire de PlateUp! : des clients PNJ s'installent aux
    tables, commandent le plat du jour (rotation quotidienne sur 15 recettes),
    le cuisinier prepare (decoupe, petrissage, cuisson, dressage), sert, ramasse
    et lave les assiettes. Chaque assiette servie rapporte de l'argent DarkRP.

    Fichiers :
      sh_config.lua    reglages (argent, temps, modeles, ameliorations)
      sh_modelinfo.lua hauteurs des modeles (GENERE par tools/gen_models.py)
      sh_items.lua     tous les objets (ingredients, etapes, plats) + transformations
      sh_recipes.lua   les 15 plats du jour (commandes possibles + livre de recettes)
      sh_core.lua      logique partagee : serialisation, resolution des interactions
      sv_core.lua      execution serveur (mains, actions, argent, plat du jour, commandes)
      sv_upgrades.lua  ameliorations boutique (MySQL via MySQLite) + API PlateUp.GiveUpgrade
      sv_persist.lua   sauvegarde/rechargement de la cuisine par map (MySQL)
      cl_render.lua    rendu client : objets 3D, etiquettes 3D2D, objet en main
      cl_hud.lua       HUD (objet tenu, aide contextuelle, plat du jour)
      cl_book.lua      livre de recettes DHTML (touche R avec les mains / !recettes)

    /!\ sv_*.lua ne sont JAMAIS AddCSLuaFile.
]]--

PlateUp = PlateUp or {}
PlateUp.Version = "1.0.0"

local sBase = "sunseteasy_platup/"

local tShared = { "sh_config.lua", "sh_modelinfo.lua", "sh_items.lua", "sh_recipes.lua", "sh_core.lua" }
local tClient = { "cl_render.lua", "cl_hud.lua", "cl_book.lua", "cl_book_lua.lua" }
local tServer = { "sv_core.lua", "sv_upgrades.lua", "sv_persist.lua" }

if SERVER then
    for _, f in ipairs(tShared) do AddCSLuaFile(sBase .. f) end
    for _, f in ipairs(tClient) do AddCSLuaFile(sBase .. f) end
end

for _, f in ipairs(tShared) do include(sBase .. f) end

if SERVER then
    for _, f in ipairs(tServer) do include(sBase .. f) end

    -- Contenu a telecharger (modeles low-poly + materiaux). Si le serveur
    -- passe par un workshop, uploader le dossier sunseteasy_platup dedans.
    if PlateUp.Config.AddResources then
        local tFiles = file.Find("models/sunseteasy_platup/*.mdl", "GAME")
        for _, f in ipairs(tFiles or {}) do resource.AddFile("models/sunseteasy_platup/" .. f) end
        local tMats = file.Find("materials/models/sunseteasy_platup/*.vmt", "GAME")
        for _, f in ipairs(tMats or {}) do resource.AddSingleFile("materials/models/sunseteasy_platup/" .. f) end
    end
else
    for _, f in ipairs(tClient) do include(sBase .. f) end
end

print(("[PlateUp] v%s charge (%s)"):format(PlateUp.Version, SERVER and "serveur" or "client"))

