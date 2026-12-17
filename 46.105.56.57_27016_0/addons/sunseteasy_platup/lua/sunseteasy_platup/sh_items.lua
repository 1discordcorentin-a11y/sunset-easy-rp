-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/sh_items.lua
--[[
    Sunset EasyRP - PlateUp
    Registre des objets (ingrédients, étapes intermédiaires, plats) et de
    leurs transformations. Tout le gameplay est piloté par ces données.

    Champs d'un objet :
      name        nom affiché
      vis         liste de parties 3D { mdl = nom du modèle, col = Color|nil (nil = couleurs
                  cuites dans le modèle), scale, z, after = true (dessiné APRÈS les garnitures,
                  ex. pain du dessus d'un burger) }
      visAlt      { [variante] = vis } : apparence alternative si la variante est présente (toast)
      variantBase nom de base des modèles de variantes cuits "<base>__<extra1>_<extra2>" (défaut :
                  modèle de la 1re partie). Si le fichier existe il remplace vis + garnitures.
      extraMode   "scatter" (garnitures éparpillées sur le dessus, défaut) | "stack" (empilées)
      extraZ      hauteur où poser les garnitures (défaut : sommet du modèle)
      provider    true = peut être fourni par une caisse d'ingrédients (pname = nom de la caisse)
      act         { verb, time, result }              clic droit maintenu sur un plan de travail
      cook        { on = "hob"|"oven"|"any", time, result }   ("burnt" = brûlé)
      add         { [id de l'autre objet] = { result, extra, plated, any, max } }
                  combinaison quand on pose un objet sur un autre. result nil = même objet.
                  extra = ajoute une variante. plated = uniquement sur un plat dressé,
                  any = dressé ou non (défaut : non dressé). max = nb max de variantes (défaut 3).
      plateable   true = peut être posé sur une assiette (devient "dressé"), ou
      plate       id du plat obtenu une fois dressé (défaut : même id)
      portion     { result, count, time, needsPlate, leaves }
      container   id du contenant rendu quand on dresse / jette (casserole, wok, poêle)
      fill        id obtenu en remplissant à l'évier (casserole -> casserole d'eau)
      isPlate / isDirtyPlate
]]--

PlateUp = PlateUp or {}
PlateUp.Items = {}
local Items = PlateUp.Items

local function def(id, t)
    t.id = id
    Items[id] = t
    return t
end

local function P(mdl, col, scale, z, after)
    return { mdl = mdl, col = col, scale = scale or 1, z = z or 0, after = after or nil }
end

-- Couleurs utilisées pour les parties "blanches" colorées en Lua (bol + contenu)
local WHITE  = Color(245, 245, 245)
local RED    = Color(225, 60, 50)

-- Noms des variantes (garnitures) affichés dans les commandes
PlateUp.ExtraNames = {
    tomato = "Tomate", mushroom = "Champignon", onion = "Oignon", olives = "Olives",
    cheese = "Fromage", lettuce = "Laitue", pickles = "Cornichons", toast = "Toast",
    seaweed = "Algue", cranberry = "Canneberge", ketchup = "Ketchup", mustard = "Moutarde",
    pepper = "Poivron", beans = "Haricots", egg = "Oeuf", carrot = "Carotte",
    broccoli = "Brocoli", meat = "Viande", fries = "Frites",
    salad = "Salade", rice = "Riz", ham = "Jambon de dinde",
}

-- Accompagnements ("sides") : posés À CÔTÉ du plat sur l'assiette (pas dessus).
-- UN SEUL par commande (MaxSides) : « hot-dog + frites », jamais « + frites + salade ».
-- Le générateur de modèles applique la même règle (MAX_SIDES).
PlateUp.SideExtras = { fries = true, toast = true, broccoli = true, carrot = true, salad = true, rice = true }
PlateUp.MaxSides = 1

-- Modèle de garniture posé sur le plat (repli si la variante cuite n'existe pas)
PlateUp.ExtraModels = {
    tomato = "top_tomato", mushroom = "top_mushroom", onion = "top_onion", olives = "top_olives",
    cheese = "top_cheese", lettuce = "top_lettuce", pickles = "top_pickles", seaweed = "top_seaweed",
    cranberry = "top_cranberry", ketchup = "top_ketchup", mustard = "top_mustard", pepper = "top_pepper",
    beans = "top_beans", egg = "top_egg", carrot = "top_carrot", broccoli = "top_broccoli", meat = "top_meat",
    fries = "top_fries", toast = "top_toast", salad = "top_salad", rice = "top_rice", ham = "top_ham",
}

-- Couleur de repli d'une variante (petit cube si le modèle manque)
PlateUp.ExtraColors = {
    tomato = RED, mushroom = Color(200, 180, 150), onion = Color(190, 120, 200), olives = Color(60, 80, 50),
    cheese = Color(250, 210, 70), lettuce = Color(110, 190, 70), pickles = Color(60, 140, 60), toast = Color(200, 140, 80),
    seaweed = Color(60, 140, 60), cranberry = Color(170, 30, 60), ketchup = RED, mustard = Color(250, 210, 70),
    pepper = Color(60, 160, 60), beans = Color(200, 120, 80), egg = WHITE, carrot = Color(245, 140, 40),
    broccoli = Color(60, 140, 60), meat = Color(210, 70, 80), fries = Color(240, 190, 90),
    salad = Color(110, 190, 70), rice = Color(250, 245, 220), ham = Color(245, 205, 200),
}

-- ===========================================================================
--  Commun
-- ===========================================================================
def("plate",       { name = "Assiette",      vis = { P("plate") }, isPlate = true })
def("plate_dirty", { name = "Assiette sale", vis = { P("plate_dirty") }, isDirtyPlate = true })
def("burnt",       { name = "Brûlé",         vis = { P("burnt") } })

def("pot",       { name = "Casserole",       vis = { P("pot") }, provider = true, fill = "pot_water", pname = "Casseroles" })
def("pot_water", { name = "Casserole d'eau", vis = { P("pot_water") }, container = "pot",
    add = { spaghetti_raw = { result = "pot_spaghetti_raw" }, rice = { result = "pot_rice_raw" } } })
def("wok", { name = "Wok",   vis = { P("wok") }, provider = true, pname = "Woks",
    add = { rice = { result = "wok_rice_raw" } } })
def("pan", { name = "Poêle", vis = { P("pan") }, provider = true, pname = "Poêles",
    add = { meat_chopped = { result = "pan_fajitas_raw" } } })

-- ===========================================================================
--  Légumes & bases communes
-- ===========================================================================
def("tomato",         { name = "Tomate",        vis = { P("tomato") }, provider = true, act = { verb = "Découper", time = 1.5, result = "tomato_chopped" } })
def("tomato_chopped", { name = "Tomate coupée", vis = { P("tomato_chopped") }, act = { verb = "Réduire en sauce", time = 1.5, result = "tomato_sauce" } })
def("tomato_sauce",   { name = "Sauce tomate",  vis = { P("bowl"), P("fill", RED, 0.9, 2.6) } })

def("mushroom",         { name = "Champignon",       vis = { P("mushroom") }, provider = true, pname = "Champignons", act = { verb = "Découper", time = 1.5, result = "mushroom_chopped" } })
def("mushroom_chopped", { name = "Champignon coupé", vis = { P("mushroom_chopped") } })

def("lettuce",         { name = "Laitue",        vis = { P("lettuce") }, provider = true, act = { verb = "Découper", time = 1.5, result = "lettuce_chopped" } })
def("lettuce_chopped", { name = "Laitue coupée", vis = { P("lettuce_chopped") }, plate = "salad" })

def("onion",         { name = "Oignon",       vis = { P("onion") }, provider = true, act = { verb = "Découper", time = 1.5, result = "onion_chopped" } })
def("onion_chopped", { name = "Oignon coupé", vis = { P("onion_chopped") } })

def("olives", { name = "Olives", vis = { P("olives") }, provider = true })

def("carrot",         { name = "Carotte",        vis = { P("carrot") }, provider = true, act = { verb = "Découper", time = 1.5, result = "carrot_chopped" } })
def("carrot_chopped", { name = "Carotte coupée", vis = { P("carrot_chopped") }, cook = { on = "hob", time = 4, result = "carrot_cooked" } })
def("carrot_cooked",  { name = "Carottes sautées", vis = { P("carrot_cooked") }, cook = { on = "hob", time = 8, result = "burnt" } })

def("broccoli",         { name = "Brocoli",       vis = { P("broccoli") }, provider = true, act = { verb = "Découper", time = 1.5, result = "broccoli_chopped" } })
def("broccoli_chopped", { name = "Brocoli coupé", vis = { P("broccoli_chopped") }, cook = { on = "hob", time = 4, result = "broccoli_cooked" } })
def("broccoli_cooked",  { name = "Brocoli vapeur", vis = { P("broccoli_cooked") }, cook = { on = "hob", time = 8, result = "burnt" } })

def("pepper",         { name = "Poivron",       vis = { P("pepper") }, provider = true, pname = "Poivrons", act = { verb = "Découper", time = 1.5, result = "pepper_chopped" } })
def("pepper_chopped", { name = "Poivron coupé", vis = { P("pepper_chopped") } })

def("cheese",         { name = "Fromage",      vis = { P("cheese") }, provider = true, act = { verb = "Râper", time = 1.5, result = "cheese_chopped" } })
def("cheese_chopped", { name = "Fromage râpé", vis = { P("cheese_chopped") } })

def("flour", { name = "Farine", vis = { P("flour") }, provider = true, act = { verb = "Pétrir", time = 2, result = "dough" } })
def("dough", { name = "Pâte",   vis = { P("dough") },
    act  = { verb = "Façonner un fond de tarte", time = 3, result = "pie_crust" },
    cook = { on = "oven", time = 24, result = "bread" },
    add  = {
        oil            = { result = "pizza_base" },
        meat_chopped   = { result = "dumplings_m" },
        carrot_chopped = { result = "dumplings_c" },
    } })
def("oil",   { name = "Huile", vis = { P("oil") }, provider = true })
def("sugar", { name = "Sucre", vis = { P("sugar") }, provider = true })

def("egg",         { name = "Oeuf",         vis = { P("egg") }, provider = true, pname = "Oeufs", act = { verb = "Casser", time = 0.5, result = "egg_cracked" } })
def("egg_cracked", { name = "Oeuf cassé",   vis = { P("egg_cracked") }, cook = { on = "hob", time = 4, result = "egg_fried" } })
def("egg_fried",   { name = "Oeuf au plat", vis = { P("egg_fried") }, cook = { on = "hob", time = 10, result = "burnt" } })

-- ===========================================================================
--  Viandes
-- ===========================================================================
def("meat", { name = "Viande crue", vis = { P("meat") }, provider = true, pname = "Viande",
    act  = { verb = "Découper", time = 2, result = "meat_chopped" },
    cook = { on = "hob", time = 6, result = "steak_rare" } })
def("meat_chopped", { name = "Viande coupée", vis = { P("meat_chopped") } })

-- Pommes de terre -> bâtonnets -> frites (accompagnement du steak et de la dinde)
def("potato",    { name = "Pomme de terre", vis = { P("potato") }, provider = true, pname = "Pommes de terre", act = { verb = "Découper en bâtonnets", time = 2, result = "fries_raw" } })
def("fries_raw", { name = "Bâtonnets de pomme de terre", vis = { P("fries_raw") }, cook = { on = "hob", time = 6, result = "fries" } })
def("fries",     { name = "Frites", vis = { P("fries") }, cook = { on = "hob", time = 8, result = "burnt" } })

-- Accompagnements : objet à poser sur le plat DRESSÉ -> variante. sideAdds(liste, max) en
-- fabrique les règles ; withSides(règles, liste, max) les fusionne avec celles d'un plat.
local tSideItems = {
    fries = "fries", broccoli = "broccoli_cooked", carrot = "carrot_cooked",
    salad = "lettuce_chopped", rice = "rice_side", toast = "toast",
}
local function sideAdds(tExtras, iMax)
    local t = {}
    for _, e in ipairs(tExtras) do t[tSideItems[e]] = { extra = e, plated = true, max = iMax or 2 } end
    return t
end
local function withSides(tAdd, tExtras, iMax)
    local t = table.Copy(tAdd or {})
    for k, v in pairs(sideAdds(tExtras, iMax)) do t[k] = v end
    return t
end

local tSteakAdds = withSides({
    tomato_chopped   = { extra = "tomato",   plated = true, max = 2 },
    mushroom_chopped = { extra = "mushroom", plated = true, max = 2 },
}, { "fries", "broccoli", "salad" }, 2)
def("steak_rare",     { name = "Steak saignant",  vis = { P("steak_rare") },     plateable = true, add = tSteakAdds, cook = { on = "hob", time = 3, result = "steak_medium" } })
def("steak_medium",   { name = "Steak à point",   vis = { P("steak_medium") },   plateable = true, add = tSteakAdds, cook = { on = "hob", time = 3, result = "steak_welldone" } })
def("steak_welldone", { name = "Steak bien cuit", vis = { P("steak_welldone") }, plateable = true, add = tSteakAdds, cook = { on = "hob", time = 12, result = "burnt" } })

def("patty",        { name = "Steak haché",      vis = { P("patty") }, provider = true, pname = "Steaks hachés", cook = { on = "hob", time = 5, result = "patty_cooked" } })
def("patty_cooked", { name = "Steak haché cuit", vis = { P("patty_cooked") }, cook = { on = "hob", time = 6, result = "burnt" },
    add = { bun = { result = "burger" } } })

def("mince",        { name = "Viande hachée",       vis = { P("mince") }, provider = true, pname = "Viande hachée", cook = { on = "hob", time = 4, result = "mince_cooked" } })
def("mince_cooked", { name = "Viande hachée cuite", vis = { P("mince_cooked") }, cook = { on = "hob", time = 6, result = "burnt" },
    add = {
        tomato_sauce = { result = "bolognese" },
        tortilla     = { result = "taco" },
    } })
def("bolognese", { name = "Sauce bolognaise", vis = { P("bolognese") } })

def("ham", { name = "Jambon", vis = { P("ham") }, provider = true })
def("turkey_ham",       { name = "Jambon de dinde",         vis = { P("turkey_ham") }, provider = true, act = { verb = "Découper en dés", time = 1.5, result = "turkey_ham_diced" } })
def("turkey_ham_diced", { name = "Dés de jambon de dinde", vis = { P("turkey_ham_diced") } })

def("hotdog_raw",    { name = "Saucisse crue",  vis = { P("hotdog_raw") }, provider = true, pname = "Saucisses", cook = { on = "hob", time = 4, result = "hotdog_cooked" } })
def("hotdog_cooked", { name = "Saucisse cuite", vis = { P("hotdog_cooked") }, cook = { on = "hob", time = 5, result = "burnt" },
    add = { hotdog_bun = { result = "hotdog" } } })
def("hotdog_bun", { name = "Pain hot-dog", vis = { P("hotdog_bun") }, provider = true, pname = "Pains hot-dog",
    add = { hotdog_cooked = { result = "hotdog" } } })
def("hotdog", { name = "Hot-dog", vis = { P("hotdog") }, plateable = true, extraZ = 3.5,
    add = withSides({
        ketchup = { extra = "ketchup", any = true, max = 2 },
        mustard = { extra = "mustard", any = true, max = 2 },
    }, { "fries", "salad", "broccoli" }, 2) })
def("ketchup", { name = "Ketchup",  vis = { P("ketchup") }, provider = true })
def("mustard", { name = "Moutarde", vis = { P("mustard") }, provider = true })

def("turkey",        { name = "Dinde crue",  vis = { P("turkey") }, provider = true, pname = "Dinde", cook = { on = "oven", time = 24, result = "turkey_cooked" } })
def("turkey_cooked", { name = "Dinde rôtie", vis = { P("turkey_cooked") }, cook = { on = "oven", time = 12, result = "burnt" },
    portion = { result = "turkey_slice", count = 4, time = 1.2, needsPlate = true } })
def("turkey_slice", { name = "Tranche de dinde", vis = { P("turkey_slice") }, plateable = true,
    add = {
        cranberry_sauce = { extra = "cranberry", plated = true, max = 2 },
        fries           = { extra = "fries",     plated = true, max = 2 },
        toast           = { extra = "toast",     plated = true, max = 2 },
    } })
def("cranberry",         { name = "Canneberges",          vis = { P("cranberry") }, provider = true, act = { verb = "Écraser", time = 1.5, result = "cranberry_chopped" } })
def("cranberry_chopped", { name = "Canneberges écrasées", vis = { P("cranberry_chopped") }, add = { sugar = { result = "cranberry_sauce" } } })
def("cranberry_sauce",   { name = "Sauce canneberge",     vis = { P("cranberry_sauce") } })

-- ===========================================================================
--  Poissons
-- ===========================================================================
def("fish_blue",        { name = "Poisson bleu",      vis = { P("fish_blue") }, provider = true, cook = { on = "hob", time = 8, result = "fish_blue_cooked" } })
local tFishSides = { "fries", "broccoli", "carrot", "salad" }
def("fish_blue_cooked", { name = "Poisson bleu cuit", vis = { P("fish_blue_cooked") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 14, result = "burnt" } })
def("fish_pink",        { name = "Poisson rose",      vis = { P("fish_pink") }, provider = true, cook = { on = "hob", time = 5, result = "fish_pink_cooked" } })
def("fish_pink_cooked", { name = "Poisson rose cuit", vis = { P("fish_pink_cooked") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 6, result = "burnt" } })
def("fish_fillet_raw",     { name = "Filet de poisson cru", vis = { P("fish_fillet_raw") }, provider = true, pname = "Filets de poisson", act = { verb = "Parer", time = 2.5, result = "fish_fillet_chopped" } })
def("fish_fillet_chopped", { name = "Filet paré",           vis = { P("fish_fillet_chopped") }, cook = { on = "hob", time = 4, result = "fish_fillet" } })
def("fish_fillet",         { name = "Filet de poisson",     vis = { P("fish_fillet") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 5, result = "burnt" } })

-- ===========================================================================
--  Salade / Pizza / Burger / Sandwich / Tacos
-- ===========================================================================
def("salad", { name = "Salade", vis = { P("salad") }, plateable = true,
    add = {
        tomato_chopped   = { extra = "tomato",   plated = true, max = 2 },
        onion_chopped    = { extra = "onion",    plated = true, max = 2 },
        olives           = { extra = "olives",   plated = true, max = 2 },
        turkey_ham_diced = { extra = "ham",      plated = true, max = 2 },
        mushroom_chopped = { extra = "mushroom", plated = true, max = 2 },
    } })

def("pizza_base",   { name = "Pâte à pizza",  vis = { P("pizza_base") }, add = { tomato_sauce = { result = "pizza_sauced" } } })
def("pizza_sauced", { name = "Pizza (sauce)", vis = { P("pizza_sauced") }, add = { cheese_chopped = { result = "pizza_raw" } } })
def("pizza_raw", { name = "Pizza crue", vis = { P("pizza_raw") }, extraZ = 2.3, extraSpread = 2.4,
    add = {
        onion_chopped    = { extra = "onion",    max = 1 },
        mushroom_chopped = { extra = "mushroom", max = 1 },
    },
    cook = { on = "oven", time = 12, result = "pizza_cooked" } })
def("pizza_cooked", { name = "Pizza cuite", vis = { P("pizza_cooked") }, extraZ = 2.1, extraSpread = 2.4, cook = { on = "oven", time = 12, result = "burnt" },
    portion = { result = "pizza", count = 4, time = 1, needsPlate = true } })
def("pizza", { name = "Part de pizza", vis = { P("pizza") }, plateable = true, extraZ = 2.1 })

def("bun", { name = "Pain burger", vis = { P("bun") }, provider = true, pname = "Pains burger",
    add = { patty_cooked = { result = "burger" } } })
def("burger", { name = "Burger", vis = { P("bun_bottom"), P("patty_cooked", nil, 1, 1.75), P("bun_top", nil, 1, 3.25, true) },
    variantBase = "burger", plateable = true, extraMode = "stack", extraZ = 3.25,
    add = withSides({
        onion_chopped  = { extra = "onion",  any = true },
        tomato_chopped = { extra = "tomato", any = true },
        cheese_chopped = { extra = "cheese", any = true },
    }, { "fries", "salad" }, 3) })

def("bread", { name = "Pain (miche)", vis = { P("bread") }, portion = { result = "bread_slice", count = 10, time = 0.8, needsPlate = false } })
def("bread_slice", { name = "Tranche de pain", vis = { P("bread_slice") }, cook = { on = "any", time = 4, result = "toast" },
    add = { ham = { result = "sandwich" } } })
def("toast", { name = "Toast", vis = { P("toast") }, plateable = true, cook = { on = "any", time = 4, result = "burnt" },
    add = {
        ham              = { result = "sandwich", extra = "toast" },
        beans_cooked     = { extra = "beans",    plated = true },
        egg_fried        = { extra = "egg",      plated = true },
        tomato_chopped   = { extra = "tomato",   plated = true },
        mushroom_chopped = { extra = "mushroom", plated = true },
    } })
def("sandwich", { name = "Sandwich", vis = { P("sandwich"), P("slice_top", nil, 1, 1.95, true) },
    visAlt = { toast = { P("sandwich_toast"), P("slice_top_toast", nil, 1, 1.95, true) } },
    variantBase = "sandwich", plateable = true, extraMode = "stack", extraZ = 1.95,
    add = {
        lettuce_chopped = { extra = "lettuce", any = true },
        tomato_chopped  = { extra = "tomato",  any = true },
        cheese_chopped  = { extra = "cheese",  any = true },
        pickles         = { extra = "pickles", any = true },
    } })
def("pickles", { name = "Cornichons", vis = { P("bowl"), P("top_pickles", nil, 1.2, 2.4) }, provider = true })

def("tortilla", { name = "Tortilla", vis = { P("tortilla") }, provider = true, pname = "Tortillas",
    add = { mince_cooked = { result = "taco" } } })
def("taco", { name = "Taco", vis = { P("taco") }, plateable = true, extraZ = 3.2, extraSpread = 1.0,
    add = withSides({
        cheese_chopped  = { extra = "cheese",  any = true, max = 2 },
        lettuce_chopped = { extra = "lettuce", any = true, max = 2 },
        onion_chopped   = { extra = "onion",   any = true, max = 2 },
        tomato_chopped  = { extra = "tomato",  any = true, max = 2 },
    }, { "fries" }, 2) })

-- ===========================================================================
--  Raviolis
-- ===========================================================================
def("dumplings_m", { name = "Raviolis (viande)",  vis = { P("dumplings_m") }, add = { carrot_chopped = { result = "dumplings_unwrapped" } } })
def("dumplings_c", { name = "Raviolis (carotte)", vis = { P("dumplings_c") }, add = { meat_chopped = { result = "dumplings_unwrapped" } } })
def("dumplings_unwrapped", { name = "Raviolis à plier", vis = { P("dumplings_unwrapped") }, act = { verb = "Plier", time = 1.5, result = "dumplings_raw" } })
def("dumplings_raw",    { name = "Raviolis crus",  vis = { P("dumplings_raw") }, cook = { on = "hob", time = 4, result = "dumplings_cooked" } })
def("dumplings_cooked", { name = "Raviolis cuits", vis = { P("dumplings_cooked") }, plate = "dumplings", cook = { on = "hob", time = 8, result = "burnt" } })
def("dumplings", { name = "Raviolis", vis = { P("dumplings") }, plateable = true,
    add = withSides({ seaweed_cooked = { extra = "seaweed", plated = true, max = 2 } }, { "rice", "carrot", "broccoli" }, 2) })
def("seaweed",        { name = "Algue",       vis = { P("seaweed") }, provider = true, pname = "Algues", cook = { on = "hob", time = 3, result = "seaweed_cooked" } })
def("seaweed_cooked", { name = "Algue frite", vis = { P("seaweed_cooked") }, cook = { on = "hob", time = 5, result = "burnt" } })

-- ===========================================================================
--  Tourtes
-- ===========================================================================
-- Chaque tourte = fond de tarte + 3 garnitures COUPÉES. La première garniture posée
-- sur le fond choisit la tourte (viande / champignon / carotte ou brocoli = légumes),
-- les deux autres s'ajoutent dans n'importe quel ordre. Un objet (et un modèle
-- "pie_<sorte>_<codes triés>", cf. gen_models.py PIE_DEFS) par état intermédiaire.
def("pie_crust", { name = "Fond de tarte", vis = { P("pie_crust") }, add = {} })
local tPieCodes = { meat_chopped = "m", onion_chopped = "o", carrot_chopped = "c", mushroom_chopped = "h", cheese_chopped = "f", broccoli_chopped = "b" }
local function pieChain(sKind, sName, tFills, tFirst)
    local n = #tFills
    local function codes(t)
        local c = {}
        for _, f in ipairs(t) do c[#c + 1] = tPieCodes[f] end
        table.sort(c)
        return table.concat(c)
    end
    local function stateId(t) return (#t == n) and ("pie_" .. sKind .. "_raw") or ("pie_" .. sKind .. "_" .. codes(t)) end
    for mask = 1, (2 ^ n) - 2 do
        local t, bFirst = {}, false
        for i = 1, n do
            if bit.band(mask, 2 ^ (i - 1)) ~= 0 then
                t[#t + 1] = tFills[i]
                if tFirst[tFills[i]] then bFirst = true end
            end
        end
        if bFirst then
            local add = {}
            for _, f in ipairs(tFills) do
                if not table.HasValue(t, f) then
                    local t2 = table.Copy(t)
                    t2[#t2 + 1] = f
                    add[f] = { result = stateId(t2) }
                end
            end
            local id = stateId(t)
            def(id, { name = sName .. " (" .. #t .. "/" .. n .. ")", vis = { P(id) }, add = add })
        end
    end
    for f in pairs(tFirst) do Items.pie_crust.add[f] = { result = stateId({ f }) } end
end
pieChain("meat",     "Tourte à la viande",      { "meat_chopped", "onion_chopped", "carrot_chopped" },      { meat_chopped = true })
pieChain("mushroom", "Tourte aux champignons",  { "mushroom_chopped", "cheese_chopped", "onion_chopped" },  { mushroom_chopped = true })
pieChain("veg",      "Tourte aux légumes",      { "carrot_chopped", "broccoli_chopped", "onion_chopped" },  { carrot_chopped = true, broccoli_chopped = true })
def("pie_meat_raw",     { name = "Tourte à la viande (crue)",     vis = { P("pie_meat_raw") }, cook = { on = "oven", time = 8, result = "pie_meat" } })
def("pie_meat",         { name = "Tourte à la viande",            vis = { P("pie_meat") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })
def("pie_mushroom_raw", { name = "Tourte aux champignons (crue)", vis = { P("pie_mushroom_raw") }, cook = { on = "oven", time = 8, result = "pie_mushroom" } })
def("pie_mushroom",     { name = "Tourte aux champignons",        vis = { P("pie_mushroom") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })
def("pie_veg_raw", { name = "Tourte aux légumes (crue)",   vis = { P("pie_veg_raw") }, cook = { on = "oven", time = 8, result = "pie_veg" } })
def("pie_veg",     { name = "Tourte aux légumes",          vis = { P("pie_veg") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })

-- ===========================================================================
--  Spaghetti
-- ===========================================================================
def("spaghetti_raw",     { name = "Spaghetti crus",         vis = { P("spaghetti_raw") }, provider = true, pname = "Spaghetti" })
def("pot_spaghetti_raw", { name = "Casserole de spaghetti", vis = { P("pot_spaghetti_raw") }, container = "pot", cook = { on = "hob", time = 4, result = "pot_spaghetti" } })
def("pot_spaghetti",     { name = "Spaghetti cuits",        vis = { P("pot_spaghetti") }, container = "pot",
    portion = { result = "spaghetti_plain", count = 2, time = 1, needsPlate = true, leaves = "pot" } })
local tPastaSides = { "broccoli", "carrot" }
def("spaghetti_plain", { name = "Spaghetti nature", vis = { P("spaghetti_plain") }, plateable = true,
    add = withSides({
        tomato_sauce = { result = "spaghetti",      plated = true, max = 3 },
        bolognese    = { result = "spaghetti_bolo", plated = true, max = 3 },
    }, tPastaSides, 2) })
def("spaghetti",      { name = "Spaghetti à la tomate", vis = { P("spaghetti") }, plateable = true, add = sideAdds(tPastaSides, 2) })
def("spaghetti_bolo", { name = "Spaghetti bolognaise",  vis = { P("spaghetti_bolo") }, plateable = true, add = sideAdds(tPastaSides, 2) })

-- ===========================================================================
--  Fajitas
-- ===========================================================================
local tFajitaAdds = {
    pepper_chopped = { result = "pan_fajitas_raw", extra = "pepper", max = 2 },
    onion_chopped  = { result = "pan_fajitas_raw", extra = "onion",  max = 2 },
}
def("pan_fajitas_raw", { name = "Poêle de fajitas (à cuire)", vis = { P("pan_fajitas_raw") }, extraZ = 1.0, extraSpread = 2.4, container = "pan", cook = { on = "hob", time = 4, result = "pan_fajitas" } })
def("pan_fajitas",     { name = "Fajitas grésillantes",       vis = { P("pan_fajitas") }, extraZ = 1.0, extraSpread = 2.4, container = "pan", plate = "fajitas", add = tFajitaAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("fajitas", { name = "Fajitas", vis = { P("fajitas") }, plateable = true, extraZ = 0.9, extraSpread = 2.2,
    add = {
        cheese_chopped = { extra = "cheese", plated = true },
        tomato_chopped = { extra = "tomato", plated = true },
    } })

-- ===========================================================================
--  Petit-déjeuner
-- ===========================================================================
def("beans",        { name = "Haricots",       vis = { P("beans") }, provider = true, cook = { on = "hob", time = 8, result = "beans_cooked" } })
def("beans_cooked", { name = "Haricots cuits", vis = { P("beans_cooked") } })

-- ===========================================================================
--  Sauté (wok)
-- ===========================================================================
def("rice",         { name = "Riz",              vis = { P("rice") }, provider = true })
def("pot_rice_raw", { name = "Casserole de riz (à cuire)", vis = { P("pot_rice_raw") }, container = "pot", cook = { on = "hob", time = 5, result = "pot_rice" } })
def("pot_rice",     { name = "Riz cuit",                   vis = { P("pot_rice") }, container = "pot",
    portion = { result = "rice_side", count = 2, time = 1, needsPlate = false, leaves = "pot" } })
def("rice_side",    { name = "Bol de riz",                 vis = { P("rice_side") } })
def("wok_rice_raw", { name = "Wok de riz (cru)", vis = { P("wok_rice_raw") }, container = "wok", cook = { on = "hob", time = 3, result = "wok_rice" } })
local tWokAdds = {
    carrot_chopped   = { result = "wok_stirfry_raw", extra = "carrot",   max = 2 },
    broccoli_chopped = { result = "wok_stirfry_raw", extra = "broccoli", max = 2 },
    mushroom_chopped = { result = "wok_stirfry_raw", extra = "mushroom", max = 2 },
    meat_chopped     = { result = "wok_stirfry_raw", extra = "meat",     max = 2 },
}
def("wok_rice",        { name = "Wok de riz",      vis = { P("wok_rice") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", add = tWokAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("wok_stirfry_raw", { name = "Sauté (à cuire)", vis = { P("wok_stirfry_raw") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", cook = { on = "hob", time = 3, result = "wok_stirfry" } })
def("wok_stirfry",     { name = "Sauté",           vis = { P("wok_stirfry") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", plate = "stirfry", add = tWokAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("stirfry", { name = "Sauté au wok", vis = { P("stirfry") }, plateable = true, extraZ = 1.6, extraSpread = 2.0 })

-- ===========================================================================
--  Vérification de cohérence (au chargement) : toutes les références existent
-- ===========================================================================
do
    local function check(sFrom, sId)
        if sId and not Items[sId] then
            print(("[PlateUp] ATTENTION : l'objet '%s' référence '%s' qui n'existe pas"):format(sFrom, sId))
        end
    end
    for id, t in pairs(Items) do
        if t.act then check(id, t.act.result) end
        if t.cook then check(id, t.cook.result) end
        if t.portion then check(id, t.portion.result) check(id, t.portion.leaves) end
        if t.plate then check(id, t.plate) end
        if t.container then check(id, t.container) end
        if t.fill then check(id, t.fill) end
        if t.add then
            for other, rule in pairs(t.add) do
                check(id, other)
                check(id, rule.result)
                if rule.extra and not PlateUp.ExtraNames[rule.extra] then
                    print(("[PlateUp] ATTENTION : variante '%s' sans nom (objet %s)"):format(rule.extra, id))
                end
            end
        end
    end
end

