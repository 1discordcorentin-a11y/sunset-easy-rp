-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/sh_recipes.lua
--[[
    Sunset EasyRP - PlateUp
    Les 15 plats du jour (recettes de base de PlateUp!, version simplifiee).

    Chaque plat :
      id, name, icon        identite
      priceMult             multiplicateur du prix de base (plats longs = mieux payes)
      ingredients           ingredients fournis par les caisses AUTO n°1..n (dans l'ordre, 8 max)
      appliances            appareils nécessaires (info livre de recettes)
      bases                 { {id = objet dresse, w = poids}, ... } : ce que le client peut commander
      extras                { {id = variante, w = poids}, ... } garnitures / accompagnements optionnels
                            (au plus PlateUp.MaxSides accompagnements par commande)
      extrasChance          proba qu'un client demande au moins une variante
      extrasMax             nb max de variantes par commande
      steps                 etapes de la recette de base (livre de recettes)
      variants              { {name, steps = {...}}, ... } explications des variantes
]]--

PlateUp = PlateUp or {}
PlateUp.Dishes = {}
PlateUp.DishById = {}

local function dish(t)
    table.insert(PlateUp.Dishes, t)
    PlateUp.DishById[t.id] = t
end

-- Accompagnements (posés À CÔTÉ du plat dressé, dans l'assiette) : textes du livre
local SIDE = {
    fries    = { name = "Frites (à côté)",           steps = { "Découpez une pomme de terre en bâtonnets (clic droit maintenu sur le plan de travail).", "Faites cuire les bâtonnets 6 s sur la plaque (ils brûlent après 14 s).", "Posez les frites sur le plat dressé : elles se placent à côté." } },
    broccoli = { name = "Brocoli vapeur (à côté)",   steps = { "Découpez un brocoli, faites-le cuire 4 s sur la plaque (brûle après 12 s).", "Posez-le sur le plat dressé : il se place à côté." } },
    carrot   = { name = "Carottes sautées (à côté)", steps = { "Découpez une carotte, faites-la cuire 4 s sur la plaque (brûle après 12 s).", "Posez-la sur le plat dressé : elle se place à côté." } },
    salad    = { name = "Salade (à côté)",           steps = { "Découpez une laitue.", "Posez la laitue coupée sur le plat dressé : elle se place à côté." } },
    rice     = { name = "Riz (à côté)",              steps = { "Remplissez une casserole à l'évier, posez le riz dedans et faites cuire 5 s sur la plaque.", "Posez la casserole sur un plan de travail et servez un bol de riz (clic droit maintenu, mains vides). 2 bols par casserole.", "Posez le bol sur le plat dressé : il se place à côté." } },
}

dish({
    id = "steak", name = "Steak", icon = "🥩", priceMult = 1.0,
    ingredients = { "meat", "potato", "tomato", "mushroom", "broccoli", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "steak_rare", w = 3 }, { id = "steak_medium", w = 4 }, { id = "steak_welldone", w = 3 } },
    extras = { { id = "fries", w = 3 }, { id = "broccoli", w = 2 }, { id = "salad", w = 2 }, { id = "tomato", w = 1 }, { id = "mushroom", w = 1 } },
    extrasChance = 0.8, extrasMax = 2,
    steps = {
        "Prenez une viande crue dans la caisse et posez-la sur la plaque de cuisson.",
        "Saignant après 6 s, à point après 9 s, bien cuit après 12 s. Au-delà, ça brûle !",
        "Retirez le steak à la cuisson demandée, posez-le sur une assiette, ajoutez l'accompagnement demandé et servez.",
    },
    variants = {
        SIDE.fries, SIDE.broccoli, SIDE.salad,
        { name = "Garniture tomate", steps = { "Découpez une tomate.", "Posez la tomate coupée sur le steak dressé." } },
        { name = "Garniture champignon", steps = { "Découpez un champignon.", "Posez-le sur le steak dressé." } },
    },
})

dish({
    id = "salad", name = "Salade", icon = "🥗", priceMult = 0.8,
    ingredients = { "lettuce", "tomato", "onion", "olives", "turkey_ham", "mushroom" },
    appliances = { "counter" },
    bases = { { id = "salad", w = 1 } },
    extras = { { id = "tomato", w = 3 }, { id = "onion", w = 2 }, { id = "olives", w = 2 }, { id = "ham", w = 2 }, { id = "mushroom", w = 2 } },
    extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Découpez une laitue sur le plan de travail.",
        "Posez la laitue coupée sur une assiette : la salade est prête.",
        "Ajoutez les garnitures demandées puis servez.",
    },
    variants = {
        { name = "Tomate", steps = { "Découpez une tomate et posez-la sur la salade dressée." } },
        { name = "Oignon", steps = { "Découpez un oignon et posez-le sur la salade dressée." } },
        { name = "Olives", steps = { "Prenez des olives dans la caisse et posez-les sur la salade dressée." } },
        { name = "Jambon de dinde", steps = { "Découpez le jambon de dinde en dés (clic droit maintenu) et posez-les sur la salade dressée." } },
        { name = "Champignon", steps = { "Découpez un champignon et posez-le sur la salade dressée." } },
    },
})

dish({
    id = "pizza", name = "Pizza", icon = "🍕", priceMult = 1.0,
    ingredients = { "flour", "oil", "tomato", "cheese", "onion", "mushroom" },
    appliances = { "oven", "counter" },
    bases = { { id = "pizza", w = 1 } },
    extras = { { id = "onion", w = 1 }, { id = "mushroom", w = 1 } }, extrasChance = 0.5, extrasMax = 1,
    steps = {
        "Pétrissez la farine sur le plan de travail pour obtenir une pâte.",
        "Posez l'huile sur la pâte : pâte à pizza.",
        "Découpez une tomate deux fois (tomate coupée puis sauce tomate) et posez la sauce sur la pâte.",
        "Râpez du fromage et posez-le sur la pizza : pizza crue.",
        "Enfournez 12 s. Sortez-la avant qu'elle brûle (24 s).",
        "Posez la pizza cuite sur un plan de travail, prenez une assiette et découpez une part (clic droit). 4 parts par pizza.",
    },
    variants = {
        { name = "Pizza aux oignons", steps = { "Découpez un oignon et posez-le sur la pizza CRUE avant cuisson." } },
        { name = "Pizza aux champignons", steps = { "Découpez un champignon et posez-le sur la pizza CRUE avant cuisson." } },
    },
})

dish({
    id = "dumplings", name = "Raviolis", icon = "🥟", priceMult = 1.5,
    ingredients = { "flour", "meat", "carrot", "seaweed", "broccoli", "pot", "rice" },
    appliances = { "hob", "counter", "sink" },
    bases = { { id = "dumplings", w = 1 } },
    extras = { { id = "rice", w = 3 }, { id = "seaweed", w = 2 }, { id = "carrot", w = 2 }, { id = "broccoli", w = 2 } },
    extrasChance = 0.7, extrasMax = 2,
    steps = {
        "Pétrissez la farine pour obtenir une pâte.",
        "Découpez une viande crue et une carotte.",
        "Posez la viande coupée puis la carotte coupée sur la pâte : raviolis à plier.",
        "Pliez les raviolis (clic droit maintenu) puis faites-les cuire 4 s sur la plaque.",
        "Dressez sur une assiette, ajoutez l'accompagnement demandé et servez.",
    },
    variants = {
        { name = "Algue frite", steps = { "Faites cuire une algue 3 s sur la plaque et posez-la sur les raviolis dressés." } },
        SIDE.rice, SIDE.carrot, SIDE.broccoli,
    },
})

dish({
    id = "burger", name = "Burgers", icon = "🍔", priceMult = 0.8,
    ingredients = { "patty", "bun", "onion", "tomato", "cheese", "potato", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "burger", w = 1 } },
    extras = { { id = "cheese", w = 3 }, { id = "fries", w = 3 }, { id = "onion", w = 2 }, { id = "tomato", w = 2 }, { id = "salad", w = 2 } },
    extrasChance = 0.8, extrasMax = 3,
    steps = {
        "Faites cuire un steak haché 5 s sur la plaque.",
        "Posez le steak cuit sur un pain burger (ou l'inverse) : burger.",
        "Ajoutez les garnitures demandées, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Cheeseburger", steps = { "Râpez du fromage et posez-le sur le burger." } },
        { name = "Oignon / Tomate", steps = { "Découpez l'oignon ou la tomate et posez-les sur le burger." } },
        SIDE.fries, SIDE.salad,
    },
})

dish({
    id = "sandwich", name = "Sandwich", icon = "🥪", priceMult = 0.9,
    ingredients = { "flour", "ham", "lettuce", "tomato", "cheese", "pickles" },
    appliances = { "oven", "counter", "hob" },
    bases = { { id = "sandwich", w = 1 } },
    extras = { { id = "lettuce", w = 3 }, { id = "tomato", w = 3 }, { id = "cheese", w = 2 }, { id = "pickles", w = 1 }, { id = "toast", w = 2 } },
    extrasChance = 0.8, extrasMax = 3,
    steps = {
        "Pétrissez la farine, puis enfournez la pâte 24 s : une miche de pain (10 tranches).",
        "Posez la miche sur un plan de travail et coupez une tranche (clic droit).",
        "Posez du jambon sur la tranche : sandwich.",
        "Ajoutez les garnitures demandées, dressez sur une assiette et servez.",
    },
    variants = {
        { name = "Toast", steps = { "Faites griller la tranche 4 s (plaque ou four) AVANT d'ajouter le jambon." } },
        { name = "Laitue / Tomate / Fromage", steps = { "Découpez l'ingrédient et posez-le sur le sandwich." } },
        { name = "Cornichons", steps = { "Prenez des cornichons dans la caisse et posez-les sur le sandwich." } },
    },
})

dish({
    id = "turkey", name = "Dinde", icon = "🦃", priceMult = 1.2,
    ingredients = { "turkey", "potato", "flour", "cranberry", "sugar" },
    appliances = { "oven", "hob", "counter" },
    bases = { { id = "turkey_slice", w = 1 } },
    extras = { { id = "fries", w = 3 }, { id = "toast", w = 2 }, { id = "cranberry", w = 2 } }, extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Enfournez la dinde crue 24 s (elle brûle après 36 s).",
        "Posez la dinde rôtie sur un plan de travail, prenez une assiette et tranchez (clic droit). 4 tranches par dinde.",
        "Ajoutez l'accompagnement demandé et servez la tranche.",
    },
    variants = {
        SIDE.fries,
        { name = "Toast (à côté)", steps = { "Pétrissez la farine, enfournez la pâte 24 s : une miche (10 tranches).", "Coupez une tranche et faites-la griller 4 s.", "Posez le toast sur la tranche de dinde dressée : il se place à côté." } },
        { name = "Sauce canneberge", steps = { "Écrasez des canneberges sur le plan de travail.", "Posez le sucre dessus : sauce canneberge.", "Posez la sauce sur la tranche de dinde dressée." } },
    },
})

dish({
    id = "pies", name = "Tourtes", icon = "🥧", priceMult = 1.4,
    ingredients = { "flour", "meat", "mushroom", "carrot", "broccoli", "onion", "cheese" },
    appliances = { "oven", "counter" },
    bases = { { id = "pie_meat", w = 4 }, { id = "pie_mushroom", w = 3 }, { id = "pie_veg", w = 3 } },
    extras = {}, extrasChance = 0, extrasMax = 0,
    steps = {
        "Pétrissez la farine (pâte), puis pétrissez encore la pâte : fond de tarte.",
        "Découpez les 3 garnitures de la tourte demandée (clic droit maintenu sur le plan de travail).",
        "La PREMIÈRE garniture posée sur le fond choisit la tourte : viande → tourte à la viande, champignon → aux champignons, carotte ou brocoli → aux légumes.",
        "Ajoutez les deux autres garnitures (dans n'importe quel ordre), enfournez 8 s (brûle après 28 s), dressez sur une assiette et servez.",
    },
    variants = {
        { name = "Tourte à la viande", steps = { "Fond de tarte + viande coupée, puis oignon coupé et carotte coupée." } },
        { name = "Tourte aux champignons", steps = { "Fond de tarte + champignon coupé, puis fromage râpé et oignon coupé." } },
        { name = "Tourte aux légumes", steps = { "Fond de tarte + carotte ou brocoli coupé, puis l'autre légume et un oignon coupé." } },
    },
})

dish({
    id = "spaghetti", name = "Spaghetti", icon = "🍝", priceMult = 1.1,
    ingredients = { "pot", "spaghetti_raw", "tomato", "mince", "broccoli", "carrot" },
    appliances = { "sink", "hob", "counter" },
    bases = { { id = "spaghetti", w = 3 }, { id = "spaghetti_bolo", w = 2 } },
    extras = { { id = "broccoli", w = 2 }, { id = "carrot", w = 2 } }, extrasChance = 0.6, extrasMax = 2,
    steps = {
        "Prenez une casserole et remplissez-la à l'évier.",
        "Posez les spaghetti crus dans la casserole d'eau, puis faites cuire 4 s sur la plaque.",
        "Posez la casserole sur un plan de travail, prenez une assiette et servez une portion (clic droit). 2 portions par casserole.",
        "Découpez une tomate deux fois (sauce tomate) et posez la sauce sur les spaghetti dressés. Ajoutez l'accompagnement demandé.",
    },
    variants = {
        { name = "Bolognaise", steps = { "Faites cuire la viande hachée 4 s.", "Posez la sauce tomate sur la viande cuite : sauce bolognaise.", "Posez la bolognaise sur les spaghetti dressés." } },
        SIDE.broccoli, SIDE.carrot,
    },
})

dish({
    id = "fish", name = "Poisson", icon = "🐟", priceMult = 1.1,
    ingredients = { "fish_blue", "fish_pink", "fish_fillet_raw", "potato", "broccoli", "carrot", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "fish_blue_cooked", w = 3 }, { id = "fish_pink_cooked", w = 3 }, { id = "fish_fillet", w = 3 } },
    extras = { { id = "fries", w = 3 }, { id = "broccoli", w = 2 }, { id = "carrot", w = 2 }, { id = "salad", w = 2 } },
    extrasChance = 0.7, extrasMax = 2,
    steps = {
        "Poisson bleu : 8 s de cuisson sur la plaque (brûle après 22 s).",
        "Poisson rose : 5 s de cuisson (brûle après 11 s).",
        "Filet : parez le filet cru sur le plan de travail (clic droit), puis 4 s de cuisson.",
        "Dressez sur une assiette, ajoutez l'accompagnement demandé et servez le poisson demandé.",
    },
    variants = { SIDE.fries, SIDE.broccoli, SIDE.carrot, SIDE.salad },
})

dish({
    id = "tacos", name = "Tacos", icon = "🌮", priceMult = 0.8,
    ingredients = { "mince", "tortilla", "cheese", "lettuce", "onion", "tomato", "potato" },
    appliances = { "hob", "counter" },
    bases = { { id = "taco", w = 1 } },
    extras = { { id = "cheese", w = 3 }, { id = "fries", w = 3 }, { id = "lettuce", w = 2 }, { id = "onion", w = 2 }, { id = "tomato", w = 2 } },
    extrasChance = 0.8, extrasMax = 2,
    steps = {
        "Faites cuire la viande hachée 4 s sur la plaque.",
        "Posez la viande cuite sur une tortilla : taco.",
        "Ajoutez les garnitures demandées, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Fromage / Laitue / Oignon / Tomate", steps = { "Découpez l'ingrédient et posez-le sur le taco." } },
        SIDE.fries,
    },
})

dish({
    id = "hotdogs", name = "Hot-dogs", icon = "🌭", priceMult = 0.9,
    ingredients = { "hotdog_raw", "hotdog_bun", "ketchup", "mustard", "potato", "lettuce", "broccoli" },
    appliances = { "hob", "counter" },
    bases = { { id = "hotdog", w = 1 } },
    extras = { { id = "fries", w = 3 }, { id = "ketchup", w = 2 }, { id = "mustard", w = 2 }, { id = "salad", w = 2 }, { id = "broccoli", w = 1 } },
    extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Faites cuire une saucisse 4 s sur la plaque (brûle après 9 s).",
        "Posez la saucisse cuite sur un pain hot-dog : hot-dog.",
        "Ajoutez la sauce demandée, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Ketchup / Moutarde", steps = { "Prenez la bouteille dans la caisse et posez-la sur le hot-dog." } },
        SIDE.fries, SIDE.salad, SIDE.broccoli,
    },
})

dish({
    id = "fajitas", name = "Fajitas", icon = "🌯", priceMult = 1.3,
    ingredients = { "meat", "pan", "pepper", "onion", "cheese", "tomato" },
    appliances = { "hob", "counter" },
    bases = { { id = "fajitas", w = 1 } },
    extras = { { id = "pepper", w = 3 }, { id = "onion", w = 3 }, { id = "cheese", w = 1 }, { id = "tomato", w = 1 } }, extrasChance = 0.85, extrasMax = 2,
    steps = {
        "Découpez une viande crue et posez-la dans une poêle : poêle de fajitas.",
        "Faites cuire 4 s sur la plaque (brûle après 14 s).",
        "Posez la poêle sur un plan de travail, prenez une assiette et posez-la dessus : fajitas dressées (la poêle est rendue).",
        "Servez.",
    },
    variants = {
        { name = "Poivron / Oignon", steps = { "Découpez le légume et posez-le dans la poêle CUITE : il faut refaire cuire 4 s." } },
        { name = "Fromage / Tomate", steps = { "Découpez l'ingrédient et posez-le sur les fajitas dressées." } },
    },
})

dish({
    id = "breakfast", name = "Petit-déjeuner", icon = "🍳", priceMult = 1.0,
    ingredients = { "flour", "beans", "egg", "tomato", "mushroom" },
    appliances = { "oven", "hob", "counter" },
    bases = { { id = "toast", w = 1 } },
    extras = { { id = "egg", w = 3 }, { id = "beans", w = 3 }, { id = "tomato", w = 2 }, { id = "mushroom", w = 2 } }, extrasChance = 0.85, extrasMax = 2,
    steps = {
        "Pétrissez la farine, enfournez la pâte 24 s : une miche de pain (10 tranches).",
        "Coupez une tranche (clic droit sur la miche posée), puis faites-la griller 4 s : toast.",
        "Dressez le toast sur une assiette, ajoutez les garnitures demandées et servez.",
    },
    variants = {
        { name = "Oeuf au plat", steps = { "Cassez un oeuf sur le plan de travail (clic droit), faites-le cuire 4 s et posez-le sur le toast dressé." } },
        { name = "Haricots", steps = { "Faites cuire les haricots 8 s sur la plaque et posez-les sur le toast dressé." } },
        { name = "Tomate / Champignon", steps = { "Découpez l'ingrédient et posez-le sur le toast dressé." } },
    },
})

dish({
    id = "stirfry", name = "Sauté au wok", icon = "🥡", priceMult = 1.6,
    ingredients = { "wok", "rice", "carrot", "broccoli", "mushroom", "meat" },
    appliances = { "hob", "counter" },
    bases = { { id = "stirfry", w = 1 } },
    extras = { { id = "carrot", w = 3 }, { id = "broccoli", w = 3 }, { id = "mushroom", w = 2 }, { id = "meat", w = 2 } }, extrasChance = 1, extrasMax = 2, extrasMin = 1,
    steps = {
        "Posez le riz dans un wok et faites cuire 3 s sur la plaque.",
        "Découpez le(s) légume(s) demandé(s) et posez-les dans le wok de riz : il faut refaire cuire 3 s après chaque ajout.",
        "Posez le wok sur un plan de travail, prenez une assiette et posez-la dessus : sauté dressé (le wok est rendu).",
        "Servez.",
    },
    variants = {
        { name = "Carotte / Brocoli / Champignon / Viande", steps = { "Chaque ingrédient coupé ajoute une variante ; 2 maximum. Cuisson 3 s après chaque ajout." } },
    },
})

-- Verification des references
for _, d in ipairs(PlateUp.Dishes) do
    for _, b in ipairs(d.bases) do
        if not PlateUp.Items[b.id] then print("[PlateUp] ATTENTION : plat " .. d.id .. " base inconnue " .. tostring(b.id)) end
    end
    for _, e in ipairs(d.extras or {}) do
        if not PlateUp.ExtraNames[e.id] then print("[PlateUp] ATTENTION : plat " .. d.id .. " variante inconnue " .. tostring(e.id)) end
    end
    if #d.ingredients > 8 then print("[PlateUp] ATTENTION : plat " .. d.id .. " a plus de 8 ingrédients (caisses auto n°1 à 8)") end
    for _, i in ipairs(d.ingredients) do
        if not PlateUp.Items[i] or not PlateUp.Items[i].provider then print("[PlateUp] ATTENTION : plat " .. d.id .. " ingredient non fournissable " .. tostring(i)) end
    end
end

