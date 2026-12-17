-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/sh_gt_config.lua
/*
    Refonte "Gran Turismo" du concessionnaire (Sunset)
    - Fusible du menu joueur DHTML
    - Listes de la fiche véhicule (marque, pays, catégorie, transmission, aspiration)
    - Onglet "Fiche véhicule" du menu admin (stocké dans options du véhicule, JSON libre :
      aucun changement de schéma SQL, rétroactif sur les véhicules déjà créés)
*/

--[[ true = menu joueur DHTML (grille photos façon GT7). false = ancien menu VGUI d'origine, intact. ]]
RCD.UseHTMLMenu = true

--[[ Pays : { code, libellé }. Le code sert au drapeau dans le menu. ]]
RCD.GTCountries = {
    {"FR", "France"}, {"DE", "Allemagne"}, {"IT", "Italie"}, {"JP", "Japon"}, {"US", "États-Unis"},
    {"GB", "Royaume-Uni"}, {"KR", "Corée du Sud"}, {"SE", "Suède"}, {"ES", "Espagne"}, {"NL", "Pays-Bas"},
    {"PL", "Pologne"}, {"RU", "Russie"}, {"CZ", "Tchéquie"}, {"CN", "Chine"}, {"IN", "Inde"},
    {"AU", "Australie"}, {"BR", "Brésil"}, {"AT", "Autriche"}, {"CH", "Suisse"}, {"BE", "Belgique"},
    {"CA", "Canada"}, {"MX", "Mexique"}, {"RO", "Roumanie"}, {"MY", "Malaisie"}, {"XX", "Autre"},
}

RCD.GTCategories = {
    "Citadine", "Compacte", "Berline", "Break", "Coupé", "Cabriolet", "Sportive", "Supercar", "Hypercar",
    "Muscle", "Rallye", "SUV", "4x4", "Pick-up", "Utilitaire", "Camion", "Bus", "Moto", "Scooter",
    "Bateau", "Aérien", "Micro-voiture", "Autre",
}

RCD.GTDrivetrains = { "FF", "FR", "MR", "RR", "4WD" }

RCD.GTAspirations = { "NA", "Turbo", "Compresseur", "Hybride", "Électrique", "Diesel" }

--[[
    Paiement en Suncoins.
    - Véhicule "exclusif Suncoins" (coinsEnabled + coinsPrice en admin) : achat UNIQUEMENT en Suncoins, prix fixé.
    - Tout autre véhicule payant : achat en argent OU en Suncoins, converti au taux ci-dessous
      (arrondi au Suncoin supérieur). 1000 => 1 000 000 d'argent = 1 000 Suncoins.
]]
RCD.GTCoinsAlternative = true
RCD.GTCoinsRate = 1000

--[[ Lien "Acheter des Suncoins" (bandeau du menu + solde insuffisant). nil = lien boutique de SBuy (ashop.Config.StoreLink). ]]
RCD.GTCoinsStoreURL = nil

--[[ Valeurs possiblement stockées en texte selon la version du menu admin qui les a écrites ]]
function RCD.GTTruthy(x)
    if x == true or x == 1 then return true end
    if isstring(x) then
        local s = string.Trim(x:lower())
        return s == "true" or s == "1" or s == "yes" or s == "oui"
    end
    return false
end

function RCD.GTNumLoose(x, default)
    if isnumber(x) then return x end
    if isstring(x) then
        local clean = x:gsub("[^%d%.%-]", "")
        return tonumber(clean) or (default or 0)
    end
    return default or 0
end

--[[
    Prix en Suncoins d'un véhicule (partagé client/serveur, source unique).
    Retourne : prix, exclusif   (exclusif = true : pas d'achat en argent possible)
    Retourne nil si le véhicule n'est pas achetable en Suncoins.
]]
function RCD.GTCoinsPrice(vehicleTable)
    if not istable(vehicleTable) then return nil end
    local o = istable(vehicleTable["options"]) and vehicleTable["options"] or {}

    local fixed = RCD.GTNumLoose(o["coinsPrice"])
    if RCD.GTTruthy(o["coinsEnabled"]) and fixed > 0 then
        return math.ceil(fixed), true
    end

    if not RCD.GTCoinsAlternative then return nil end
    if o["cantBuyVehicle"] then return nil end

    local price = tonumber(vehicleTable["price"]) or 0
    local rate = tonumber(RCD.GTCoinsRate) or 0
    if price <= 0 or rate <= 0 then return nil end

    return math.max(1, math.ceil(price / rate)), false
end

--[[ Traductions (les autres langues retombent automatiquement sur "en") ]]
RCD.Language = RCD.Language or {}
RCD.Language["fr"] = RCD.Language["fr"] or {}
RCD.Language["en"] = RCD.Language["en"] or {}

local tFR = {
    ["vehicleIdentity"] = "FICHE VEHICULE (GRAN TURISMO)",
    ["gtNotSet"] = "N/C - non configuré",
    ["gt_brand"] = "Marque",
    ["gt_country"] = "Pays",
    ["gt_year"] = "Année",
    ["gt_category"] = "Catégorie",
    ["gt_drivetrain"] = "Transmission",
    ["gt_aspiration"] = "Aspiration",
    ["gt_image1"] = "Photo principale (URL imgur)",
    ["gt_image2"] = "Photo arrière (URL imgur)",
    ["gt_image3"] = "Photo de côté (URL imgur)",
}
local tEN = {
    ["vehicleIdentity"] = "VEHICLE SHEET (GRAN TURISMO)",
    ["gtNotSet"] = "N/A - not set",
    ["gt_brand"] = "Brand",
    ["gt_country"] = "Country",
    ["gt_year"] = "Year",
    ["gt_category"] = "Category",
    ["gt_drivetrain"] = "Drivetrain",
    ["gt_aspiration"] = "Aspiration",
    ["gt_image1"] = "Main photo (imgur URL)",
    ["gt_image2"] = "Rear photo (imgur URL)",
    ["gt_image3"] = "Side photo (imgur URL)",
}
for k, v in pairs(tFR) do RCD.Language["fr"][k] = RCD.Language["fr"][k] or v end
for k, v in pairs(tEN) do RCD.Language["en"][k] = RCD.Language["en"][k] or v end

--[[
    Onglet "Fiche véhicule" du formulaire admin (RCD.CreateVehicle).
    Même mécanique que les widgets SunCoins : chaque champ écrit RCD.vehicleConfig[clé],
    et le formulaire renvoie toutes les clés au serveur (édition = valeurs existantes rechargées).
]]
RCD.ParametersConfig = RCD.ParametersConfig or {}

local function ReadOption(editVehicle, key)
    if not editVehicle or not istable(editVehicle["options"]) then return "" end
    local val = editVehicle["options"][key]
    if val == nil then return "" end
    return tostring(val)
end

local function TextField(key, sizeX)
    return {
        ["class"] = "RCD:TextEntry",
        ["text"] = "gt_" .. key,
        ["sizeX"] = sizeX or 0.3,
        ["sizeY"] = 0.03,
        ["posX"] = 0.2,
        ["posY"] = 0.012,
        ["func"] = function(pnl, panelLink, editVehicle)
            pnl:SetRounded(6)
            pnl:SetPlaceHolder("")

            local val = ReadOption(editVehicle, key)
            RCD.vehicleConfig[key] = val
            pnl:SetText(val)

            pnl.entry.OnChange = function()
                RCD.vehicleConfig[key] = string.Trim(tostring(pnl:GetText() or ""))
            end
        end,
    }
end

local function ComboField(key, choices)
    return {
        ["class"] = "RCD:DComboBox",
        ["text"] = "gt_" .. key,
        ["sizeX"] = 0.2,
        ["sizeY"] = 0.03,
        ["posX"] = 0.2,
        ["posY"] = 0.012,
        ["func"] = function(pnl, panelLink, editVehicle)
            pnl:SetRounded(6)

            local cur = ReadOption(editVehicle, key)
            RCD.vehicleConfig[key] = cur

            local notSet = RCD.GetSentence("gtNotSet")
            pnl:SetText(notSet)
            pnl:AddChoice(notSet, "")

            local index = 1
            for _, c in ipairs(choices) do
                index = index + 1

                local code, name = c, c
                if istable(c) then code, name = c[1], c[2] end

                pnl:AddChoice(name, code)
                if cur ~= "" and code == cur then
                    pnl:ChooseOption(name, index)
                end
            end

            pnl.OnSelect = function(_, _, _, data)
                RCD.vehicleConfig[key] = tostring(data or "")
            end
        end,
    }
end

RCD.ParametersConfig["vehicleIdentity"] = {
    { TextField("brand", 0.25) },
    { ComboField("country", RCD.GTCountries) },
    { TextField("year", 0.08) },
    { ComboField("category", RCD.GTCategories) },
    { ComboField("drivetrain", RCD.GTDrivetrains) },
    { ComboField("aspiration", RCD.GTAspirations) },
    { TextField("image1", 0.3) },
    { TextField("image2", 0.3) },
    { TextField("image3", 0.3) },
}

--[[ Menu admin (/rcd) en DHTML. false = anciens menus VGUI d'origine, intacts. ]]
RCD.UseHTMLAdmin = true

--[[ Sous-titres des étiquettes 3D2D au-dessus des PNJ (le titre = nom du PNJ configuré en admin) ]]
RCD.GTNPCSubtitle = "Achète, sors et personnalise tes véhicules"
RCD.GTResellerSubtitle = "Assurance & récupération de véhicules"

