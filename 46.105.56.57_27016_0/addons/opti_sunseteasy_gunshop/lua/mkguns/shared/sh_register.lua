-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/shared/sh_register.lua
--[[
    MKGunS - Caisse enregistreuse (catalogue partagé)

    Le catalogue de commande est dérivé automatiquement de ce que le vendeur
    d'armes vend déjà : les boutons du distributeur (les en-têtes bNoButton
    deviennent les catégories) + la boîte à munitions (catégorie "Munitions").
    Utilisé côté client (affichage) et côté serveur (validation des commandes).
]]--

-- Nettoie un titre d'en-tête ("-------  Fusil d'assault  -------" -> "Fusil d'assault")
-- gsub renvoie 2 valeurs : sans le local intermédiaire, le compteur de
-- remplacements partirait en 2e argument de Trim (= caractère à rogner), le
-- trim échouerait et la catégorie garderait ses espaces (doublons d'en-tête).
local function CleanCategory(sText)
    local sClean = (sText or ""):gsub("%-", "")
    return string.Trim(sClean)
end

-- Limites applicables à un article : quantité max, et s'il compte dans le
-- quota total de la commande (les munitions en sont exclues par défaut)
function MKGunS:GetItemLimits(tItem)

    local tConfig = MKGunS.Config.CashRegisterConfig
    local tLimit = (tConfig.tTypeLimits or {})[tItem.sType or ""] or {}

    return tLimit.iMax or tConfig.iMaxPerItem, not tLimit.bIgnoreTotal

end

-- Retourne { tItems = {..}, tCategories = {..}, tById = {[sId] = tItem} }
-- Reconstruit à chaque appel (pas de cache : une table mémorisée survivrait à
-- l'autorefresh Lua et servirait un catalogue périmé après une mise à jour)
function MKGunS:GetRegisterCatalog()

    local tItems, tCategories, tById = {}, {}, {}

    local function AddCategory(sName)
        if not table.HasValue(tCategories, sName) then
            table.insert(tCategories, sName)
        end
    end

    local function AddItem(tItem)
        -- Normalise le nom de catégorie : deux libellés qui ne diffèrent que par
        -- des espaces ne doivent jamais produire deux sections distinctes
        tItem.sCategory = string.Trim(tostring(tItem.sCategory or "Divers"))
        if tItem.sCategory == "" then tItem.sCategory = "Divers" end

        table.insert(tItems, tItem)
        tById[tItem.sId] = tItem
        AddCategory(tItem.sCategory)
    end

    -- Armes / kevlar du distributeur
    local sCategory = "Divers"
    for i, t in ipairs(MKGunS.Config.VendingMachineConfig.tButtons) do

        if t.bNoButton then
            local sClean = CleanCategory(t.sText)
            if sClean ~= "" then sCategory = sClean end
        else
            AddItem({
                sId = "vm" .. i,
                sName = t.sText,
                sCategory = sCategory,
                iPrice = t.iPrice or 0,
                sClass = t.sClassWeapon,
                sType = t.bIsArmor and "armor" or "weapon",
                iArmor = t.iArmor,
            })
        end

    end

    -- Munitions de la boîte à munitions
    for i, t in ipairs(MKGunS.Config.AmmoboxConfig.tButtons) do

        if not t.bNoButton then
            AddItem({
                sId = "am" .. i,
                sName = "Munitions " .. (t.sText or "?"),
                sCategory = "Munitions",
                iPrice = t.iPrice or 0,
                sClass = t.sAmmoClass,
                sType = "ammo",
            })
        end

    end

    -- Articles vendus uniquement via la caisse enregistreuse (ex : paliers de kevlar)
    for i, t in ipairs(MKGunS.Config.CashRegisterConfig.tExtraItems or {}) do
        AddItem({
            sId = "ex" .. i,
            sName = t.sName,
            sCategory = t.sCategory or "Divers",
            iPrice = t.iPrice or 0,
            sClass = t.sClass,
            sType = t.sType or "armor",
            iArmor = t.iArmor,
        })
    end

    -- Regroupe les articles par catégorie (les extras rejoignent leur section
    -- au lieu de créer un doublon d'en-tête dans la vue "Tout")
    local tOrdered = {}
    for _, sCat in ipairs(tCategories) do

        local tGroup = {}
        for _, tItem in ipairs(tItems) do
            if tItem.sCategory == sCat then
                table.insert(tGroup, tItem)
            end
        end

        -- Trie les paliers de kevlar par pourcentage croissant (uniquement si
        -- toute la catégorie en a un, pour ne pas déranger l'ordre des armes)
        local bAllArmor = #tGroup > 1
        for _, tItem in ipairs(tGroup) do
            if not tItem.iArmor then bAllArmor = false break end
        end
        if bAllArmor then
            table.sort(tGroup, function(a, b) return a.iArmor < b.iArmor end)
        end

        for _, tItem in ipairs(tGroup) do
            table.insert(tOrdered, tItem)
        end

    end

    -- Purge un éventuel cache resté d'une ancienne version du fichier
    self.tRegisterCatalog = nil

    return { tItems = tOrdered, tCategories = tCategories, tById = tById }

end

