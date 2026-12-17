-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua
--[[-----------------------------------------------------------------------
Catégories
---------------------------------------------------------------------------
Les catégories du menu F4.

Plus d'informations sur cette page :
https://darkrp.miraheze.org/wiki/DarkRP:Categories

Si la page est inaccessible, voici un exemple commenté :

DarkRP.createCategory{
    name = "Citoyens", -- Nom de la catégorie.
    categorises = "jobs", -- Ce qu'elle classe. OBLIGATOIREMENT "jobs", "entities", "shipments", "weapons", "vehicles" ou "ammo".
    startExpanded = true, -- La catégorie est-elle dépliée à l'ouverture du menu F4 ?
    color = Color(0, 107, 0, 255), -- Couleur de l'en-tête de la catégorie.
    canSee = function(ply) return true end, -- FACULTATIF : le joueur peut-il voir cette catégorie ET TOUT SON CONTENU ?
    sortOrder = 100, -- FACULTATIF : position de la catégorie. Petit nombre = en haut, grand nombre = en bas. 100 par défaut.
}

Attention : le nom d'une catégorie sert d'identifiant. Le renommer oblige à mettre à jour
le champ category de tous les métiers et objets qui l'utilisent.

Ajoutez les nouvelles catégories sous la ligne suivante !
---------------------------------------------------------------------------]]

DarkRP.createCategory{
    name = "Citoyen",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 0,
}

DarkRP.createCategory{
    name = "Légal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 1,
}

DarkRP.createCategory{
    name = "Illégal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Services Publics",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Fun",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Police",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 95, 228),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Mairie",
    categorises = "jobs",
    startExpanded = true,
    color = Color(248, 8, 8),
    sortOrder = 2,
}
