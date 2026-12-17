-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua
--[[---------------------------------------------------------------------------
Entités personnalisées de DarkRP
---------------------------------------------------------------------------

Ce fichier contient vos entités personnalisées,
ainsi que les entités de DarkRP que vous avez modifiées.

Remarque : pour modifier une entité par défaut de DarkRP, désactivez-la d'abord dans darkrp_config/disabled_defaults.lua,
    puis copiez-collez-la dans ce fichier et modifiez-la.

Les entités par défaut se trouvent ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua#L111

Exemples et explications sur cette page du wiki :
http://wiki.darkrp.com/index.php/DarkRP:CustomEntityFields

Ajoutez les entités sous la ligne suivante :
---------------------------------------------------------------------------]]

DarkRP.createEntity("Caisse enregistreuse", {
    ent = "mkguns_cashregister",
    model = "models/sickness/cashregister_pos.mdl",
    price = 100,
    max = 1,
    cmd = "armecaisse",
    allowed = {TEAM_GUN},
})

DarkRP.createEntity("Bureau d'entreprise", {
    ent = "mkentrep_tent",
    model = "models/props_wasteland/controlroom_desk001a.mdl",
    price = 100,
    max = 4,
    cmd = "nouvellecomandepdg",
    allowed = {TEAM_PDG},
})

-----------------------------Drogue-----------------------------

DarkRP.createEntity("Production de Meth", {
    ent = "mkmeth_tent",
    model = "models/zerochain/zmlab/zmlab_combiner.mdl",
    price = 100,
    max = 1,
    cmd = "methjob",
    allowed = {TEAM_METH},
})

DarkRP.createEntity("Production de Weed", {
    ent = "mkweed_tent",
    model = "models/zerochain/props_growop2/zgo2_tent01.mdl",
    price = 100,
    max = 1,
    cmd = "weedjob",
    allowed = {TEAM_WEED},
})

DarkRP.createEntity("Production de Cocaine", {
    ent = "mkcocaine_tent",
    model = "models/props_c17/furnitureStove001a.mdl",
    price = 100,
    max = 1,
    cmd = "cocainejob",
    allowed = {TEAM_COCAINE},
})

-----------------------------Categorie-----------------------------
-- Les noms "Other", "Rifles", "Pistols"... sont des identifiants : DarkRP range d'office dans "Other"
-- tout ce qui n'a pas de catégorie, et d'autres addons (bKeypads...) utilisent "Other". Ne pas les renommer.

DarkRP.createCategory{
    name = "Other",
    categorises = "entities",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Rifles",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "illegale",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 103,
}

DarkRP.createCategory{
    name = "Shotguns",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Snipers",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 102,
}

DarkRP.createCategory{
    name = "Pistols",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "vehicles",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

