-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/wasied/cl_menu.lua
--[[
    SunsetShop - Skin DHTML de la boutique AShop (style Sunset / F4)

    Toute l'interface est rendue en HTML/CSS/JS dans un panel DHTML plein écran
    (même pattern que opti_sunset_f4menu) :
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture (__PAYLOAD__),
                    puis rafraîchi via AShopUpdate() (envoi chunké 4096)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    Les visuels d'items (AShop_ShopItem) et l'aperçu du personnage
    (AShop_DModelPanel) restent des panels Lua : ils sont superposés au HTML,
    le JS envoie les rectangles (getBoundingClientRect) où les placer après
    chaque rendu de page (grille paginée -> positions stables, pas de scroll).

    Ouverture sans freeze (le menu a beaucoup de produits) :
      - le menu est créé UNE fois puis caché/montré : à la fermeture on ne
        détruit plus rien (navigateur CEF, page, polices, aperçu 3D et visuels
        d'items restent en mémoire) -> la réouverture ne coûte presque rien.
        Il est même préparé caché en arrière-plan après le join (PrewarmMenu).
      - le catalogue (le gros du payload) est encodé en JSON une seule fois et
        mis en cache ; un payload identique au précédent n'est pas renvoyé.
      - les visuels d'items sont RÉUTILISÉS d'un layout à l'autre et créés avec
        un budget de temps par frame (plus de paquets de modèles 3D d'un coup).
      - le serveur précharge le catalogue en silence après le join
        (sv_openui.lua) : le premier F1 n'a plus rien à télécharger.

    Ce qui est conservé du fonctionnement d'origine :
      - achats        : net "ashop_buy"
      - équipement    : net "ashop_PlayerEquippedItem" (+ miroir sur l'aperçu)
      - vente         : net "ashop_SellOwnItem" (si Config.SellPrice valide)
      - params d'item : AShop_DModelPanel:CreateUserEntry (titres, etc.)
      - armes perma   : net "SBuy:StoreActions"/"SBuy:WeaponAction" (opti_sunset_f1menu)
      - ashop.menu garde PushFocus/PopFocus/PaintOver -> popAskbox et
        ashop.DermaNotify continuent de fonctionner par-dessus le HTML
      - fermeture     : net "ashop_openUI" (le serveur sort le joueur de inMenus)
      - ancien menu   : convar "ashop_old_menu 1" (géré dans cl_openui.lua)
]]

SunsetShop = SunsetShop or {}

-- Rechargement à chaud du fichier : l'ancien menu persistant garde les anciennes
-- fonctions (closures) -> on le jette, il sera recréé à la prochaine ouverture
if IsValid(SunsetShop.vFrame) then
    SunsetShop.vFrame.bSilentRemove = not SunsetShop.vFrame.bOpen
    SunsetShop.vFrame:Remove()
end
SunsetShop.vFrame = nil

-- Menu visible (ou en train de se fermer) ? Le menu caché n'est PAS ouvert.
function SunsetShop:IsOpen()
    local vFrame = self.vFrame
    return IsValid(vFrame) and vFrame.bOpen == true
end

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

--------------------------------------------------------------------------
-- Helpers données
--------------------------------------------------------------------------

local function ColorToHex(clr)
    if not istable(clr) and not IsColor(clr) then return "#c9d4ef" end
    return string.format("#%02x%02x%02x", clr.r or 200, clr.g or 200, clr.b or 200)
end

local function GetRarity(item)
    local rarity = ashop.rarity[item.rarity]
    if not rarity then
        rarity = select(2, next(ashop.rarity))
    end
    return rarity
end

-- Diagnostic: liste dans la console (F8) les items dont la rareté configurée
-- n'existe pas (cause du spam "non-existing rarity" de AShop_ShopItem). Une
-- seule fois par session. Le serveur du user n'a pas lua_run -> on imprime
-- directement depuis l'addon pour que l'item fautif soit identifiable.
function SunsetShop:WarnInvalidRarities()
    if self.__rarityWarned then return end
    self.__rarityWarned = true

    local tBad = {}
    for id, item in pairs(ashop.items or {}) do
        if not ashop.rarity[item.rarity] then
            tBad[#tBad + 1] = { id = id, item = item }
        end
    end

    if #tBad > 0 then
        MsgC(Color(255, 122, 72), "[AShop] Items avec une rarete inexistante :\n")

        -- Dump complet de chaque item fautif: si SEULE la rareté est aberrante
        -- (premium_price, name... corrects) -> pas un decalage de flux reseau.
        -- Si plusieurs champs sont incoherents -> decalage en amont dans le flux.
        for _, e in ipairs(tBad) do
            local item = e.item
            MsgC(Color(255, 177, 85), string.format("    - cle table = %s\n", tostring(e.id)))
            MsgC(Color(201, 212, 239), string.format(
                "        id=%s  object_types=%s  name=%q\n        price=%s  premium_price=%s  rarity=%s  delete_death=%s\n        promo(start=%s end=%s amount=%s)  picture_link=%s  expireTime=%s\n",
                tostring(item.id), tostring(item.object_types), tostring(item.name),
                tostring(item.price), tostring(item.premium_price), tostring(item.rarity), tostring(item.delete_death),
                tostring(item.promotion_start), tostring(item.promotion_end), tostring(item.promotion_amount),
                tostring(item.picture_link), tostring(item.expireTime)))
            MsgC(Color(154, 160, 195), "        metadata = ")
            if istable(item.metadata) then
                MsgC(Color(154, 160, 195), util.TableToJSON(item.metadata) .. "\n")
            else
                MsgC(Color(154, 160, 195), tostring(item.metadata) .. "\n")
            end
        end

        -- Liste des raretés valides pour savoir laquelle réassigner
        MsgC(Color(255, 122, 72), "[AShop] Raretes disponibles (id : nom) :\n")
        for rid, rar in SortedPairs(ashop.rarity or {}) do
            MsgC(Color(201, 212, 239), string.format("    - %s : %s\n", tostring(rid), tostring(rar.name)))
        end
    end
end

local function IsPromotionValid(item, iNow)
    return item.promotion_start and item.promotion_end and item.promotion_amount and
        item.promotion_start < iNow and iNow - 20 < item.promotion_end and item.promotion_amount > 0
end

-- Prix premium après promo de rang, puis après promotion de l'item
-- (promo de rang et heure passées par l'appelant : calculées une fois pour tout le catalogue)
local function ComputePrices(item, iRankPromo, iNow)
    local iBase = item.premium_price or 0
    local iAfterRank = math.floor(iBase * (100 - iRankPromo) / 100)

    local iPromo, iFinal = 0, iAfterRank
    if IsPromotionValid(item, iNow) then
        iPromo = item.promotion_amount
        iFinal = math.floor(iAfterRank * (1 - iPromo / 100))
    end

    return iAfterRank, iPromo, iFinal
end

local function GetEquippedSlot(iPid, item)
    local tEquipped = (LocalPlayer().ashop_data or {}).equipped or {}
    local tByType = tEquipped[item.object_types]
    local t = tByType and tByType[item.sub_types or 0]
    if not t then return false end

    for iSlot, v in pairs(t) do
        if v == iPid then return true, iSlot end
    end

    return false
end

-- Accès direct à l'arme enregistrée (weapons.GetList() recopiait toute la
-- liste des SWEP du serveur à CHAQUE arme affichée)
local function FindWeaponPrintName(sClass)
    local t = weapons.GetStored(sClass)
    return t and t.PrintName
end

-- Image complète d'une kill card (pour l'aperçu en grand au clic). metadata[1] =
-- le lien de l'image de la carte. nil pour les autres types d'objets.
local function GetCardImg(item)
    local ot = ashop.object_types[item.object_types]
    if ot and ot.UniqueIdentifier == "KillCards" then
        local sLink = (item.metadata or {})[1]
        if isstring(sLink) and sLink:find("^https?://") then return sLink end
    end
end

-- Types d'objets dont le visuel est du TEXTE clair (titres : blanc ou couleur
-- choisie, prévus pour s'afficher sur le jeu) : leur tuile garde un fond sombre,
-- ils seraient illisibles sur le fond crème des autres articles
local tDarkTileTypes = { TitleText = true, TitleColor = true, TitleEffect = true }

local function IsDarkTile(item)
    local ot = ashop.object_types[item.object_types]
    return (ot and tDarkTileTypes[ot.UniqueIdentifier]) or nil
end

-- Vue « Sims » : la catégorie qui contient les accessoires (type Wearables)
-- est affichée avec le personnage en grand et une colonne d'emplacements. Les
-- emplacements sont les sous-catégories AShop (noms anglais en base), dans cet
-- ordre (de la tête au dos) et avec ces libellés / icônes / cadrages caméra.
local tSimsSlots = {
    Hat      = { name = "Chapeaux", icon = "hat",      focus = "head", order = 1 },
    Facemask = { name = "Visage",   icon = "mask",     focus = "head", order = 2 },
    Glasses  = { name = "Lunettes", icon = "glasses",  focus = "head", order = 3 },
    Neck     = { name = "Cou",      icon = "scarf",    focus = "neck", order = 4 },
    Back     = { name = "Dos",      icon = "backpack", focus = "back", order = 5 },
}
-- Autres types d'objets rangés dans la même catégorie (ex : les caisses)
local tSimsTypes = {
    CaseOpening = { name = "Caisses", icon = "box" },
}

-- Emplacements de la vue Sims pour une catégorie (liste des types d'objets qui
-- la composent), ou nil si elle ne contient pas d'accessoires
local function BuildSimsSlots(tTypes)
    local iWear
    for _, iType in ipairs(tTypes) do
        local ot = ashop.object_types[iType]
        if ot and ot.UniqueIdentifier == "Wearables" then iWear = iType end
    end
    if not iWear then return nil end

    -- Nombre d'articles par type et par emplacement : on n'affiche pas d'entrée vide
    local tCountType, bNoSub = {}, false
    for _, item in pairs(ashop.items or {}) do
        tCountType[item.object_types] = (tCountType[item.object_types] or 0) + 1
        if item.object_types == iWear and not item.sub_types then bNoSub = true end
    end

    local tSlots = {}
    for iSub, sub in pairs(ashop.object_types[iWear].sub_cat or {}) do
        local tDef = tSimsSlots[sub.name] or {}
        tSlots[#tSlots + 1] = { key = "s" .. iSub, name = tDef.name or sub.name, icon = tDef.icon or "sparkle",
            focus = tDef.focus or "body", type = iWear, sub = iSub, order = tDef.order or 50 }
    end
    if bNoSub then
        tSlots[#tSlots + 1] = { key = "s0", name = "Autres", icon = "sparkle", focus = "body", type = iWear, sub = 0, order = 60 }
    end

    for _, iType in ipairs(tTypes) do
        local ot = ashop.object_types[iType]
        if iType ~= iWear and (tCountType[iType] or 0) > 0 then
            local tDef = (ot and tSimsTypes[ot.UniqueIdentifier]) or {}
            tSlots[#tSlots + 1] = { key = "t" .. iType, name = tDef.name or (ot and ot.Name) or "Autres",
                icon = tDef.icon or "box", focus = "body", type = iType, order = 100 + iType }
        end
    end

    table.sort(tSlots, function(a, b) return a.order < b.order end)
    return tSlots
end

-- Caisses (AShop « Case Opening ») : metadata[2] = { {itemID, taux}, ... },
-- [3] = description, [5] = couleur de la caisse
local function IsCaseItem(item)
    local ot = item and ashop.object_types[item.object_types]
    return (ot and ot.UniqueIdentifier == "CaseOpening") and true or false
end

-- Contenu d'une caisse (articles qui existent encore)
local function CaseLots(item)
    local t = {}
    local meta = item and item.metadata
    for _, v in ipairs((istable(meta) and istable(meta[2])) and meta[2] or {}) do
        local iID, fRate = istable(v) and tonumber(v[1]), istable(v) and tonumber(v[2])
        if iID and fRate and fRate > 0 and ashop.items[iID] then t[#t + 1] = { iID, fRate } end
    end
    return t
end

-- Ce que la page Caisse mystère montre d'une caisse
local function CaseInfo(item)
    if not IsCaseItem(item) then return nil end
    local meta = istable(item.metadata) and item.metadata or {}
    return {
        lots = CaseLots(item),
        desc = (isstring(meta[3]) and meta[3] ~= "") and meta[3] or nil,
        clr = (istable(meta[5]) and meta[5].r) and ColorToHex(meta[5]) or nil
    }
end

--------------------------------------------------------------------------
-- Payload Lua -> JS
--------------------------------------------------------------------------

-- Catalogue = le gros du payload (tous les produits) et il ne change presque
-- jamais : encodé en JSON UNE fois puis réutilisé tel quel. Reconstruit si un
-- item change (hooks plus bas), si le grade du joueur change (prix de grade,
-- items réservés), si le nombre d'items change, ou au bout de 30 s (début/fin
-- des promotions).
local tCatalog = { sJson = nil, sGroup = nil, iCount = -1, fExpire = 0 }

function SunsetShop:InvalidateCatalog()
    tCatalog.sJson = nil
end

-- Renvoie le tableau JSON du catalogue, ou "" s'il est vide
local function GetCatalogJson()
    local lp = LocalPlayer()
    local sGroup = lp:GetUserGroup()

    local iCount = 0
    for _ in pairs(ashop.items or {}) do iCount = iCount + 1 end

    if tCatalog.sJson and tCatalog.sGroup == sGroup and tCatalog.iCount == iCount and RealTime() < tCatalog.fExpire then
        return tCatalog.sJson
    end

    local iRankPromo = ashop.rankpromo[sGroup] or 0
    local iNow = os.time()

    local tItems = {}
    for id, item in pairs(ashop.items or {}) do
        local rarity = GetRarity(item)
        local iAfterRank, iPromo, iFinal = ComputePrices(item, iRankPromo, iNow)

        local sLock, bLockCan
        if item.group_restrained and ashop.groupranks[item.group_restrained] then
            bLockCan = ashop.groupranks[item.group_restrained].ranks[sGroup] and true or false
            sLock = ashop.groupranks[item.group_restrained].desc or ashop.L("CantBuyRank")
        end

        tItems[#tItems + 1] = {
            id = id,
            name = item.name,
            type = item.object_types,
            rid = item.rarity or 0,
            rarity = { name = rarity and rarity.name or "Commun", clr = rarity and ColorToHex(rarity.clr) or "#c9d4ef" },
            price = iAfterRank,
            promo = iPromo,
            pricePromo = iFinal,
            lockDesc = sLock,
            lockCan = bLockCan,
            cardImg = GetCardImg(item),
            dark = IsDarkTile(item),
            sub = item.sub_types, -- emplacement de l'accessoire (vue Sims)
            isCase = IsCaseItem(item) or nil,
            case = CaseInfo(item), -- contenu, description et couleur (onglet Caisse mystère)
            expire = item.expireTime and ashop.FormatDate(item.expireTime, 99) or nil
        }
    end

    tCatalog.sJson = #tItems > 0 and (util.TableToJSON(tItems) or "") or ""
    tCatalog.sGroup = sGroup
    tCatalog.iCount = iCount
    tCatalog.fExpire = RealTime() + 30

    return tCatalog.sJson
end

-- Partie « vivante » du payload (argent, inventaire, armes...) : petite, refaite à chaque envoi
local function BuildPayload()
    local lp = LocalPlayer()
    local iMoney = lp:ashopMoneyGet(true) or 0

    -- Catégories depuis ashop.render + onglet armes permanentes (SBuy)
    local tCategories = {}
    for renderID, v in pairs(ashop.render or {}) do
        local tTypes = {}
        for objType in pairs(v.cat or {}) do
            tTypes[#tTypes + 1] = objType
        end

        local tSlots = BuildSimsSlots(tTypes)
        tCategories[#tCategories + 1] = {
            id = "r" .. tostring(renderID),
            name = v.name,
            types = #tTypes > 0 and tTypes or nil,
            sims = tSlots and true or nil,
            slots = tSlots,
            order = tonumber(renderID) or 0
        }
    end

    table.sort(tCategories, function(a, b) return a.order < b.order end)

    if SBuy then
        tCategories[#tCategories + 1] = { id = "weapons", name = "Armes permanentes", weapons = true }
    end

    -- Reroll (addon sunseteasy_ameliorations), ancienne page : panneau Lua posé sur la zone centrale
    -- (le JS envoie son rectangle dans SetTiles, champ « caisse »). La boutique v2 l'ignore : elle a sa vue Reroll.
    if SunsetAmelio and SunsetAmelio.ZoneMenuHTML then
        tCategories[#tCategories + 1] = { id = "caisses", name = SunsetAmelio.NomOnglet or "Reroll", caisses = true }
    end

    -- Inventaire du joueur
    local tOwned = {}
    for iPid, plyItem in pairs((lp.ashop_data or {}).items or {}) do
        local item = ashop.items[plyItem.item_id]

        if item then
            local objectType = ashop.object_types[item.object_types]
            local rarity = GetRarity(item)

            local tParams = {}
            for iParamID, p in SortedPairs((objectType or {}).ItemParameters or {}) do
                if p.userEditable then
                    tParams[#tParams + 1] = { paramId = iParamID, name = p.name }
                end
            end

            local tExtras = {}
            for sName in SortedPairs((objectType or {}).ExtraMenuOptions or {}) do
                tExtras[#tExtras + 1] = sName
            end

            local iSellPrice = 0
            if ashop.Config.SellPrice and ashop.Config.SellPrice > 0 and ashop.Config.SellPrice <= 1 and plyItem.price_buy then
                iSellPrice = math.floor(plyItem.price_buy * ashop.Config.SellPrice)
            end

            tOwned[#tOwned + 1] = {
                pid = iPid,
                id = plyItem.item_id,
                name = item.name,
                type = item.object_types,
                rid = item.rarity or 0,
                rarity = { name = rarity and rarity.name or "Commun", clr = rarity and ColorToHex(rarity.clr) or "#c9d4ef" },
                equipped = GetEquippedSlot(iPid, item) and true or false,
                params = #tParams > 0 and tParams or nil,
                extras = #tExtras > 0 and tExtras or nil,
                sellPrice = iSellPrice,
                cardImg = GetCardImg(item),
                dark = IsDarkTile(item),
                sub = item.sub_types,
                -- caisse : bouton « Ouvrir » direct (pas d'inspection)
                canOpen = (objectType and objectType.UniqueIdentifier == "CaseOpening") or nil,
                expire = item.expireTime and ashop.FormatDate(math.max(item.expireTime - (os.time() - (plyItem.when or os.time())), 0), 99) or nil
            }
        end
    end

    -- Armes permanentes (synchronisées par opti_sunset_f1menu)
    local tWeapons = {}
    for _, t in ipairs((SBuy and SBuy.tWeaponsInventory) or {}) do
        if t.class then
            tWeapons[#tWeapons + 1] = {
                class = t.class,
                name = FindWeaponPrintName(t.class) or t.class,
                equipped = ((SBuy and SBuy.tEquipedWeapons) or {})[t.class] and true or false
            }
        end
    end

    return {
        brand = {
            name = (SF4 and SF4.Config and SF4.Config.BrandName) or "Sunset EasyRP",
            sub = "Boutique"
        },
        -- Même logo que le menu F4
        logo = (SF4 and SF4.Config and SF4.Config.LogoImgur)
            or (SEchap and SEchap.Config and SEchap.Config.Logo) or nil,
        money = { raw = iMoney, fmt = string.Comma(iMoney, " ") },
        storeLink = ashop.Config.StoreLink,
        sellRatio = ashop.Config.SellPrice or 0,
        promoPercent = ashop.rankpromo[lp:GetUserGroup()] or 0,
        -- Nouvelle page : qui est connecté (grade = groupe SAM, en minuscules). Le VIP est à part du grade SAM depuis
        -- le 14/12/2026 (addon sunseteasy_vip) : un VIP est envoyé à la place, la page s'en sert pour « ton VIP actuel »
        player = {
            name = lp:Nick(),
            sid64 = lp:SteamID64() or "",
            grade = string.lower((SunsetVIP and SunsetVIP.Grade(lp)) or lp:GetUserGroup() or "user")
        },
        categories = #tCategories > 0 and tCategories or nil,
        -- items : ajouté en JSON déjà encodé par BuildPayloadJson (cache catalogue)
        owned = #tOwned > 0 and tOwned or nil,
        weapons = #tWeapons > 0 and tWeapons or nil,
        -- Rerolls d'améliorations d'armes (addon sunseteasy_ameliorations), vue Reroll de la v2
        amelio = SunsetAmelio and isfunction(SunsetAmelio.InfosMenu) and SunsetAmelio.InfosMenu() or nil,
        -- Caisse Couteaux CS (addon sunseteasy_caisse_couteaux), carte dans l'onglet Caisse mystère de la v2
        couteaux = SunsetCouteaux and isfunction(SunsetCouteaux.InfosMenu) and SunsetCouteaux.InfosMenu() or nil,
        -- Derniers gains rares des autres joueurs (onglet Caisse mystère)
        -- Le serveur a-t-il déjà répondu sur l'inventaire d'armes ? (sinon l'onglet
        -- Armes affiche un chargement plutôt qu'un faux "aucune arme")
        weaponsLoaded = (not SBuy) or (SBuy.bWeaponsReceived and true or false)
    }
end

-- Payload complet en JSON = partie vivante + catalogue en cache, collés sans
-- ré-encoder le catalogue
local function BuildPayloadJson()
    local sRest = util.TableToJSON(BuildPayload()) or "{}"
    local sItems = GetCatalogJson()

    if sItems == "" then return sRest end
    if sRest == "{}" then return '{"items":' .. sItems .. '}' end
    return '{"items":' .. sItems .. ',' .. sRest:sub(2)
end

-- Renvoie un payload frais au JS (chunké: RunJavascript a une limite de taille).
-- Rien n'est envoyé si la page n'est pas encore chargée (le JS serait perdu :
-- le callback Ready repoussera) ni si le payload est identique au dernier
-- envoyé (le JS ne re-rend alors rien du tout).
local function PushPayload(vHTML)
    if not IsValid(vHTML) or not vHTML.bPageReady then return end

    local sJson = BuildPayloadJson()
    if sJson == vHTML.sLastPayload then return end
    vHTML.sLastPayload = sJson

    vHTML:QueueJavascript("window.__ashopbuf = '';")

    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        -- Échappement par chunk APRES découpe (une découpe au milieu d'une
        -- séquence échappée casserait le string literal JS)
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__ashopbuf += '" .. sPart .. "';")
    end

    vHTML:QueueJavascript("window.AShopUpdate && AShopUpdate(JSON.parse(window.__ashopbuf));")
end

--------------------------------------------------------------------------
-- Nouvelle page de la boutique (addon sunseteasy_boutique_ingame)
--------------------------------------------------------------------------

-- 1 = nouvelle page si elle est disponible, 0 = ancienne page de ce fichier.
-- Changée menu fermé : la page est refaite à l'ouverture suivante (GetFrame).
local cvBoutiqueV2 = CreateClientConVar("sunset_boutique_v2", "1", true, false,
    "Boutique F1 : 1 = nouvelle page, 0 = ancienne page", 0, 1)

-- HTML de la nouvelle page, ou nil (convar à 0, addon absent, morceau manquant, erreur)
local function GetV2PageHTML()
    if cvBoutiqueV2:GetInt() ~= 1 or not isfunction(SunsetBoutiqueV2GetHTML) then return nil end
    local bOk, sHtml = pcall(SunsetBoutiqueV2GetHTML)
    if not bOk then
        print("[SunsetShop] Nouvelle page indisponible : " .. tostring(sHtml))
        return nil
    end
    if not isstring(sHtml) or not sHtml:find("__PAYLOAD__", 1, true) then return nil end
    return sHtml
end

-- Morceaux de la nouvelle page changés depuis la création du menu (fichiers html1..5
-- renvoyés par le serveur en lua refresh) : le menu gardé caché montrerait encore
-- l'ancienne page. Comparaison de chaînes = comparaison d'adresses en LuaJIT.
local function V2PageChanged(vHTML)
    local t, tOld = SunsetBoutiqueV2HTML, vHTML.tV2Parts
    if not istable(t) or not istable(tOld) then return false end
    for i = 1, math.max(tonumber(t.n) or 0, #tOld) do
        if t[i] ~= tOld[i] then return true end
    end
    return false
end

--------------------------------------------------------------------------
-- Panier Steam de la nouvelle page : copie gardée par le site (boutique_paniers),
-- lue et écrite par le serveur de jeu (addon sunseteasy_boutique, panier.lua).
-- Format réseau (pas de JSON sur le réseau) :
--   UInt(6) n, n x { UInt(30) idProduit, UInt(7) qte }, UInt(2) duree, UInt(30) appoint
--   duree : 0 = "", 1 = "mois", 2 = "an" ; appoint : 0 = aucun
--------------------------------------------------------------------------

local NET_CART_ASK = "SunsetBoutique.PanierDemander" -- joueur -> serveur
local NET_CART_SET = "SunsetBoutique.PanierEcrire"   -- joueur -> serveur
local NET_CART     = "SunsetBoutique.Panier"         -- serveur -> joueur
local tDureeCode = { [""] = 0, mois = 1, an = 2 }
local tDureeName = { [0] = "", [1] = "mois", [2] = "an" }

-- Message réseau connu du serveur ? (net.Start d'un nom inconnu = erreur Lua)
local function CartNetOK(sName)
    return util.NetworkStringToID(sName) ~= 0
end

-- Panier venant de la page (JSON), nettoyé : { panier = {[id] = qte}, n, duree, appoint } ou nil
local function CleanCart(sJson)
    if not isstring(sJson) or #sJson > 8192 then return nil end
    local bOk, t = pcall(util.JSONToTable, sJson)
    if not bOk or not istable(t) then return nil end

    -- Accepte aussi un objet {id: qte} tout seul
    local tIn = istable(t.panier) and t.panier or ((t.panier == nil and t.duree == nil and t.appoint == nil) and t or {})

    local tCart, iCount = {}, 0
    for k, v in pairs(tIn) do
        if iCount >= 50 then break end
        local sKey = tostring(k)
        local iQte = math.floor(tonumber(v) or 0)
        if sKey:find("^%d+$") and #sKey <= 9 and iQte > 0 then
            local iID = tonumber(sKey)
            if iID > 0 and not tCart[iID] then
                tCart[iID] = math.min(iQte, 99)
                iCount = iCount + 1
            end
        end
    end

    local sDuree = (t.duree == "mois" or t.duree == "an") and t.duree or ""
    local iAppoint = math.floor(tonumber(t.appoint) or 0)
    if iAppoint < 0 or iAppoint > 999999999 or not tCart[iAppoint] then iAppoint = 0 end

    return { panier = tCart, n = iCount, duree = sDuree, appoint = iAppoint }
end

local function SendCart()
    timer.Remove("SunsetShop_CartSend")
    local t = SunsetShop.tCartPending
    SunsetShop.tCartPending = nil
    if not t or not CartNetOK(NET_CART_SET) then return end
    SunsetShop.fCartLastSend = RealTime()

    net.Start(NET_CART_SET)
        net.WriteUInt(t.n, 6)
        for iID, iQte in pairs(t.panier) do
            net.WriteUInt(iID, 30)
            net.WriteUInt(iQte, 7)
        end
        net.WriteUInt(tDureeCode[t.duree] or 0, 2)
        net.WriteUInt(t.appoint, 30)
    net.SendToServer()
end

-- Appelé par la page (gmod.CartSet). Au plus un envoi toutes les 0,5 s : le
-- dernier état est toujours envoyé. Ignoré tant que le panier du serveur n'a pas
-- été reçu à cette ouverture (une page encore vide effacerait le panier gardé).
function SunsetShop:CartSet(sJson)
    if not self.bCartSynced then return end
    local t = CleanCart(sJson)
    if not t then return end

    self.tCartPending = t
    if timer.Exists("SunsetShop_CartSend") then return end

    local fWait = (self.fCartLastSend or 0) + 0.5 - RealTime()
    if fWait <= 0 then
        SendCart()
    else
        timer.Create("SunsetShop_CartSend", fWait, 1, SendCart)
    end
end

-- Demande le panier gardé (à chaque ouverture, nouvelle page seulement)
function SunsetShop:CartRequest()
    local vFrame = self.vFrame
    if not IsValid(vFrame) or not IsValid(vFrame.vHTML) or not vFrame.vHTML.bV2 then return end

    -- Un envoi en attente part d'abord : la réponse en tiendra compte
    if self.tCartPending then SendCart() end
    self.bCartSynced = false

    if not CartNetOK(NET_CART_ASK) then
        -- Serveur sans la partie panier : la page sait qu'il n'y a pas de copie
        self:CartPush('{"ok":false,"panier":{},"duree":"","appoint":null}', false)
        return
    end

    net.Start(NET_CART_ASK)
    net.SendToServer()
end

-- Donne le panier à la page (si elle est prête et la connaît)
function SunsetShop:CartPush(sJson, bOk)
    local vFrame = self.vFrame
    if not IsValid(vFrame) or not IsValid(vFrame.vHTML) or not vFrame.vHTML.bPageReady or not vFrame.vHTML.bV2 then return end
    self.bCartSynced = bOk and true or false
    vFrame.vHTML:QueueJavascript("window.AShopSyncCart && AShopSyncCart(" .. sJson .. ");")
end

net.Receive(NET_CART, function()
    local bOk = net.ReadBool()
    local iCount = net.ReadUInt(6)

    -- JSON écrit à la main : clés en texte, triées comme le site (JSON.stringify)
    local tIDs, tQte = {}, {}
    for _ = 1, math.min(iCount, 50) do
        local iID, iQte = net.ReadUInt(30), net.ReadUInt(7)
        if iID > 0 and iQte > 0 and not tQte[iID] then
            tIDs[#tIDs + 1] = iID
            tQte[iID] = iQte
        end
    end
    local sDuree = tDureeName[net.ReadUInt(2)] or ""
    local iAppoint = net.ReadUInt(30)

    table.sort(tIDs)
    local tParts = {}
    for _, iID in ipairs(tIDs) do
        tParts[#tParts + 1] = string.format('"%d":%d', iID, tQte[iID])
    end

    local sJson = string.format('{"ok":%s,"panier":{%s},"duree":"%s","appoint":%s}',
        bOk and "true" or "false", table.concat(tParts, ","), sDuree,
        (iAppoint > 0 and tQte[iAppoint]) and string.format("%d", iAppoint) or "null")

    SunsetShop:CartPush(sJson, bOk)
end)

-- JS vers la nouvelle page (si elle est ouverte et prête)
function SunsetShop:PageJS(sJS)
    local vFrame = self.vFrame
    if not IsValid(vFrame) or not IsValid(vFrame.vHTML) or not vFrame.vHTML.bPageReady or not vFrame.vHTML.bV2 then return false end
    vFrame.vHTML:QueueJavascript(sJS)
    return true
end

-- Solde de points de fidélité (sunseteasy_boutique/panier.lua, envoyé à chaque
-- demande du panier) : la page le montre dans l'onglet Fidélité. -1 = inconnu.
net.Receive("SunsetBoutique.Points", function()
    local bOk = net.ReadBool()
    local iPoints = net.ReadUInt(14)
    SunsetShop.iPoints = bOk and iPoints or -1
    SunsetShop:PageJS(string.format("window.AShopPoints && AShopPoints(%d);", SunsetShop.iPoints))
end)

------------------------------------------------------------------
-- Bouton « Tester » (essai d'arme / de voiture, mêmes règles que le site)
------------------------------------------------------------------
local NET_TEST   = "SunsetBoutique.EssaiF1"   -- joueur -> serveur
local NET_TEST_R = "SunsetBoutique.EssaiF1R"  -- serveur -> joueur

function SunsetShop:TestProduct(iID)
    iID = math.floor(tonumber(iID) or 0)
    if iID <= 0 or iID > 999999999 then return end

    local function Reponse(bOk, sMsg)
        self:PageJS(string.format('window.AShopTestResult && AShopTestResult(%s,"%s");', bOk and "true" or "false", string.JavascriptSafe(sMsg)))
    end

    if not CartNetOK(NET_TEST) then
        Reponse(false, "Les essais ne sont pas encore disponibles depuis le jeu : passe par le site.")
        return
    end
    if (self.fTestLast or 0) + 3 > RealTime() then
        Reponse(false, "Doucement : attends quelques secondes avant de redemander un essai.")
        return
    end
    self.fTestLast = RealTime()

    net.Start(NET_TEST)
        net.WriteUInt(iID, 32)
    net.SendToServer()
end

net.Receive(NET_TEST_R, function()
    local bOk = net.ReadBool()
    local sMsg = net.ReadString()
    SunsetShop:PageJS(string.format('window.AShopTestResult && AShopTestResult(%s,"%s");', bOk and "true" or "false", string.JavascriptSafe(sMsg)))
    if bOk then
        -- L'essai commence (téléportation) : on ferme la boutique et on le dit aussi en jeu
        chat.AddText(Color(127, 207, 140), "[Boutique] ", color_white, sMsg)
        if SunsetShop:IsOpen() then SunsetShop:CloseMenu() end
    end
end)

------------------------------------------------------------------
-- Données publiques du site (populaires, nouveautés, avis, liste des
-- produits en €) : seulement ces trois adresses, gardées 5 minutes.
-- « jeu » = la liste des produits et le calendrier de l'Avent, en JSON :
-- la page la vérifie et la pose par-dessus sa copie figée (jamais exécutée).
------------------------------------------------------------------
local WEB_BASE = "https://sunsetgames.fr/boutique-easyrp/api/"
SunsetShop.tWebCache = SunsetShop.tWebCache or {}
SunsetShop.tWebWait = {}

function SunsetShop:FetchWeb(sKind, iID)
    local sUrl
    local iMax = 262144
    iID = math.floor(tonumber(iID) or 0)
    if sKind == "cat" then
        iID = 0
        sUrl = WEB_BASE .. "catalogue.js"
    elseif sKind == "jeu" then
        iID = 0
        iMax = 131072
        sUrl = WEB_BASE .. "boutique-jeu.json"
    elseif sKind == "avis" and iID > 0 and iID <= 999999999 then
        sUrl = WEB_BASE .. "evaluations?produit=" .. iID
    else
        return
    end

    local function Donner(sBody)
        self:PageJS(string.format('window.AShopWeb && AShopWeb("%s",%d,%s);', sKind, iID,
            sBody and ('"' .. string.JavascriptSafe(sBody) .. '"') or "null"))
    end

    local tC = self.tWebCache[sUrl]
    if tC and tC.t + 300 > RealTime() then Donner(tC.body) return end
    if self.tWebWait[sUrl] and self.tWebWait[sUrl] + 15 > RealTime() then return end
    self.tWebWait[sUrl] = RealTime()

    http.Fetch(sUrl, function(sBody, _, _, iCode)
        SunsetShop.tWebWait[sUrl] = nil
        if iCode ~= 200 or not isstring(sBody) or #sBody > iMax then Donner(nil) return end
        SunsetShop.tWebCache[sUrl] = { t = RealTime(), body = sBody }
        Donner(sBody)
    end, function()
        SunsetShop.tWebWait[sUrl] = nil
        Donner(nil)
    end)
end

-- Menu caché : rien à rafraîchir, la prochaine ouverture repousse le payload
function SunsetShop:QueueRefresh()
    timer.Create("SunsetShop_RefreshPayload", 0.15, 1, function()
        local vFrame = SunsetShop.vFrame
        if SunsetShop:IsOpen() and not vFrame.bClosing and IsValid(vFrame.vHTML) then
            PushPayload(vFrame.vHTML)
        end
    end)
end

-- Rafraîchissement auto quand les données changent (hooks de cl_sync.lua)
local tRefreshHooks = {
    "ashop_moneyChanged",
    "Ashop_PlayerNewItem",
    "Ashop_PlayerRemoveItem",
    "ashop_itemnew",
    "ashop_itemedit",
    "ashop_itemdelete"
}

for _, sHook in ipairs(tRefreshHooks) do
    hook.Add(sHook, "SunsetShopDHTML_Refresh", function()
        if SunsetShop:IsOpen() then
            SunsetShop:QueueRefresh()
        end
    end)
end

-- Suncoins dépensés ou reçus hors d'AShop (rerolls, marketplace, achat Tebex...) : le solde affiché suit en direct
hook.Add("OnLocalNWVarChanged", "SunsetShopDHTML_Suncoins", function(sVar)
    if sVar == "SBuy:SunsetCoins" and SunsetShop:IsOpen() then SunsetShop:QueueRefresh() end
end)

-- Hooks qui touchent au catalogue (items, raretés, grades...) : on jette le cache JSON
local tCatalogHooks = {
    "Ashop_PlayerNewItem",
    "ashop_itemnew",
    "ashop_itemedit",
    "ashop_itemdelete",
    "ashop_refreshSettingsUI"
}

for _, sHook in ipairs(tCatalogHooks) do
    hook.Add(sHook, "SunsetShopDHTML_Catalog", function()
        SunsetShop:InvalidateCatalog()
    end)
end

-- Armes permanentes (SBuy): mise à jour CIBLÉE (pas un refresh complet qui
-- reconstruirait toute la grille). On pousse la liste fraîche {classe, nom, équipé}
-- au JS qui met à jour les cartes armes en place -> le bouton bascule bien
-- Équiper/Déséquiper, sans clignotement.
function SunsetShop:PushWeapons()
    timer.Create("SunsetShop_PushWeapons", 0.05, 1, function()
        local vFrame = SunsetShop.vFrame
        if not SunsetShop:IsOpen() or vFrame.bClosing or not IsValid(vFrame.vHTML) then return end
        -- Le DATA de la page diverge du dernier payload complet : le prochain
        -- PushPayload ne doit pas être sauté par la déduplication
        vFrame.vHTML.sLastPayload = nil

        local tWeapons = {}
        for _, t in ipairs((SBuy and SBuy.tWeaponsInventory) or {}) do
            if t.class then
                tWeapons[#tWeapons + 1] = {
                    class = t.class,
                    name = FindWeaponPrintName(t.class) or t.class,
                    equipped = ((SBuy and SBuy.tEquipedWeapons) or {})[t.class] and true or false
                }
            end
        end

        local sJson = (util.TableToJSON({ weapons = tWeapons }) or "{}")
            :gsub("\\", "\\\\"):gsub("'", "\\'")
        vFrame.vHTML:QueueJavascript("window.AShopSyncWeapons && AShopSyncWeapons(JSON.parse('" .. sJson .. "'));")
    end)
end

hook.Add("SBuy_WeaponsInventoryUpdated", "SunsetShopDHTML_WeaponSync", function()
    if SunsetShop:IsOpen() then
        SunsetShop:PushWeapons()
    end
end)

-- Équip/déséquip: mise à jour CIBLÉE (pas de refresh complet -> pas de clignotement).
-- On n'envoie que la/les carte(s) impactée(s) au JS, qui met à jour le bouton/badge/
-- bordure en place sans reconstruire la grille ni recréer les overlays Lua.
-- (les hooks tirent aussi pour l'entité d'aperçu -> on filtre sur le joueur réel)
hook.Add("ashop_equip", "SunsetShopDHTML_Equip", function(eEntity, _, _, plyItem)
    if eEntity ~= LocalPlayer() or not SunsetShop:IsOpen() then return end
    if istable(plyItem) and plyItem.id then SunsetShop:QueueEquipUpdate(plyItem.id, true) end
    SunsetShop:QueueDisplayerResync()
end)

hook.Add("ashop_unequip", "SunsetShopDHTML_Unequip", function(eEntity, _, _, plyItem)
    if eEntity ~= LocalPlayer() or not SunsetShop:IsOpen() then return end
    if istable(plyItem) and plyItem.id then SunsetShop:QueueEquipUpdate(plyItem.id, false) end
    SunsetShop:QueueDisplayerResync()
end)

-- Caisses : ouverture directe, sans passer par l'écran d'inspection
-- (ashop.OpenCaseNow, cl_caseopening.lua)
function SunsetShop:OpenCase(iPid)
    if not self:IsOpen() or not isfunction(ashop.OpenCaseNow) then return end
    local plyItem = ((LocalPlayer().ashop_data or {}).items or {})[iPid]
    if plyItem then ashop.OpenCaseNow(plyItem) end
end

-- Caisse achetée dans la boutique (ConfirmBuy) : ouverte dès sa livraison
hook.Add("Ashop_PlayerNewItem", "SunsetShopDHTML_AutoOpenCase", function(_, plyItem)
    local t = SunsetShop.tPendingCase
    if not t or not istable(plyItem) or plyItem.item_id ~= t.id then return end
    SunsetShop.tPendingCase = nil
    if CurTime() - t.t > 15 then return end

    -- Petit délai : laisse passer le rafraîchissement de la page avant l'animation
    timer.Simple(0.3, function() SunsetShop:OpenCase(plyItem.id) end)
end)

-- Accumule les changements d'équipement (un équip peut en déséquiper un autre du
-- même slot) et les pousse en UN seul petit appel JS, débattu (debounce 0.03s).
function SunsetShop:QueueEquipUpdate(iPid, bEquipped)
    self.tEquipQueue = self.tEquipQueue or {}
    self.tEquipQueue[tostring(iPid)] = bEquipped and true or false

    timer.Create("SunsetShop_PushEquip", 0.03, 1, function()
        local vFrame = SunsetShop.vFrame
        local tQueue = SunsetShop.tEquipQueue
        SunsetShop.tEquipQueue = nil

        if not SunsetShop:IsOpen() or vFrame.bClosing or not IsValid(vFrame.vHTML) then return end
        if not istable(tQueue) then return end

        -- Le DATA de la page diverge du dernier payload complet (cf. PushWeapons)
        vFrame.vHTML.sLastPayload = nil

        -- ANTI-DESYNC (spam équip/déséquip) : on NE fait PAS confiance a la valeur
        -- portee par le hook (capturee plus tot, peut etre perimee si on enchaine
        -- vite). On relit l'etat REEL de chaque pid (meme source que le badge Lua
        -- DrawEquippedBadge -> ashop_data.equipped) au moment de pousser. Ainsi le
        -- bouton + la bordure HTML collent TOUJOURS a la realite, jamais l'inverse.
        local tReal = {}
        local tItems = (LocalPlayer().ashop_data or {}).items or {}
        for sPid in pairs(tQueue) do
            local iPid = tonumber(sPid)
            local bEq = false
            if iPid then
                local plyItem = tItems[iPid]
                local item = plyItem and ashop.items[plyItem.item_id]
                bEq = (item and GetEquippedSlot(iPid, item)) and true or false
            end
            tReal[sPid] = bEq
        end

        local sJson = (util.TableToJSON(tReal) or "{}"):gsub("\\", "\\\\"):gsub("'", "\\'")
        vFrame.vHTML:QueueJavascript("window.AShopSyncEquip && AShopSyncEquip(JSON.parse('" .. sJson .. "'));")
    end)
end

--------------------------------------------------------------------------
-- Template HTML
--------------------------------------------------------------------------

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 90))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer}

/* La page reste chargée entre deux ouvertures (menu caché côté Lua) : elle
   démarre invisible, body.open joue l'ouverture, body.closing la fermeture */
#dim{position:absolute;top:0;left:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0}
@keyframes dimIn{from{opacity:0}to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:86rem;height:46rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);opacity:0}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}

body.open #dim{animation:dimIn .3s ease forwards}
body.open #window{animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{from{opacity:1}to{opacity:0}}
@keyframes popOut{from{opacity:1;transform:translate(-50%,-50%) scale(1)}to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}
/* Menu fermé/caché : plus aucune animation ne tourne (reflet du bandeau AFK,
   spinner...) -> le navigateur intégré reste au repos pendant qu'on joue */
body:not(.open) #window *{animation-play-state:paused!important}
/* SUNSET PERF 24/09/2026 : "*" ne vise pas les pseudo-elements ; le reflet infini du bandeau AFK
   (#afkPromo:after) tournait donc encore menu cache. Pause aussi :before/:after, reprise a l'ouverture (body.open) */
body:not(.open) #window *:before,body:not(.open) #window *:after{animation-play-state:paused!important}

/* ---------- Sidebar ---------- */
#side{width:16rem;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.1rem;position:relative;z-index:2}
#brand{display:flex;flex-direction:column;align-items:center;gap:.5rem;padding:.2rem}
#brand .logo{width:11.5rem;height:3.6rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover}
#brand .logo #brandIco{display:none}
#brand .logo.noimg{width:3.2rem;height:3.2rem;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo.noimg #brandIco{display:flex}
#brand .logo svg{width:1.7rem;height:1.7rem;color:#fff}
#brand b{display:none;font-size:1rem;font-weight:800;letter-spacing:.04em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;white-space:nowrap}
#brand .logo.noimg~b{display:block}
#brand span{font-size:.7rem;color:var(--muted);font-weight:800;letter-spacing:.22em;text-transform:uppercase}

#coinCard{margin-top:1rem;border-radius:.9rem;padding:.85rem .9rem;background:linear-gradient(135deg,rgba(255,177,85,.12),rgba(255,77,109,.08));border:1px solid rgba(255,177,85,.25);display:flex;align-items:center;gap:.65rem}
#coinCard .ico{width:2.1rem;height:2.1rem;border-radius:.65rem;background:var(--grad);display:flex;align-items:center;justify-content:center;box-shadow:0 .3rem .9rem rgba(255,99,79,.35)}
#coinCard .ico svg{width:1.2rem;height:1.2rem;color:#fff}
#coinCard .val{flex:1;min-width:0}
#coinCard .val b{display:block;font-size:1.05rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#coinCard .val span{font-size:.66rem;color:var(--muted);font-weight:700;letter-spacing:.08em;text-transform:uppercase}
#coinAdd{width:1.9rem;height:1.9rem;border-radius:.6rem;border:1px solid rgba(255,177,85,.45);background:rgba(255,177,85,.12);color:var(--acc1);font-size:1.1rem;font-weight:800;display:flex;align-items:center;justify-content:center;transition:all .15s}
#coinAdd:hover{background:var(--grad);color:#fff;border-color:transparent}

#tabs{margin-top:1.1rem;display:flex;flex-direction:column;gap:.3rem;overflow-y:auto;min-height:0;flex:1}
.tab{display:flex;align-items:center;gap:.7rem;padding:.72rem .8rem;border-radius:.7rem;color:var(--muted);font-weight:700;font-size:.88rem;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.tab span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;flex:1}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.tab .cnt{background:var(--card2);color:var(--muted);font-size:.62rem;font-weight:800;padding:.12rem .45rem;border-radius:.5rem}
.tab.on .cnt{background:rgba(0,0,0,.25);color:#fff}
.tab svg{width:1.05rem;height:1.05rem}

#sideFoot{margin-top:.9rem;flex-shrink:0}
#storeBtn{width:100%;padding:.8rem;border-radius:.8rem;border:none;background:var(--grad);color:#fff;font-weight:800;font-size:.9rem;display:flex;align-items:center;justify-content:center;gap:.55rem;box-shadow:0 .5rem 1.6rem rgba(255,99,79,.35);transition:transform .15s,box-shadow .15s}
#storeBtn:hover{transform:translateY(-.12rem);box-shadow:0 .7rem 2rem rgba(255,99,79,.5)}
#oldHint{margin-top:.6rem;text-align:center;font-size:.62rem;color:var(--muted2);font-weight:600;line-height:1.5}
#oldHint code{color:var(--muted);background:var(--card);padding:.05rem .3rem;border-radius:.3rem;font-family:inherit}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:.9rem;padding:0 1.3rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#topTitles{min-width:0;flex-shrink:0}
#filterSeg{display:flex;gap:.2rem;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.22rem;flex-shrink:0}
.fseg{padding:.42rem .85rem;border:none;background:transparent;color:var(--muted);font-weight:700;font-size:.8rem;border-radius:.45rem;white-space:nowrap;transition:all .15s}
.fseg:hover{color:var(--txt)}
.fseg.on{background:var(--grad);color:#fff;box-shadow:0 .25rem .9rem rgba(255,99,79,.3)}
#crumb{font-size:.72rem;color:var(--muted);font-weight:700;letter-spacing:.06em;text-transform:uppercase}
#catTitle{font-size:1.25rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.searchWrap{display:flex;align-items:center;gap:.5rem;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.55rem .8rem;width:15rem;margin-left:auto;transition:border-color .15s}
.searchWrap:focus-within{border-color:rgba(255,122,72,.5)}
.searchWrap svg{width:.95rem;height:.95rem;color:var(--muted)}
.searchWrap input{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-family:inherit;font-size:.85rem;font-weight:600;-webkit-user-select:text;user-select:text}
.searchWrap input::placeholder{color:var(--muted2)}
.iconBtn{width:2.35rem;height:2.35rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1rem;height:1rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2)}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#body{flex:1;min-height:0;display:flex}
#listCol{flex:1;min-width:0;display:flex;flex-direction:column}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.1rem 1.3rem 1rem;position:relative}

/* ---------- Vue « Sims » des accessoires (#window.sims) ----------
   Personnage en grand à gauche (prix + achat dessous), colonne d'emplacements
   (Chapeaux, Visage...), puis les articles avec les onglets Acheter / Possédés.
   Le personnage est le panel Lua d'aperçu, posé sur #simsZone. */
#simsStage,#simsRail,#simsHead{display:none}
#window.sims #preview{display:none}
#window.sims #simsStage{display:flex;flex-direction:column;width:25rem;flex-shrink:0;border-right:1px solid var(--stroke)}
#simsZone{flex:1;min-height:0;margin:1rem 1rem .8rem;border-radius:1rem;position:relative;overflow:hidden;background:radial-gradient(80% 60% at 50% 28%,#f7f8fc 0%,#e3e7f2 55%,#c9cfe1 100%);box-shadow:inset 0 0 0 1px rgba(255,255,255,.4)}
#simsZone .hint{position:absolute;left:0;right:0;bottom:.65rem;text-align:center;font-size:.62rem;font-weight:700;color:rgba(20,24,48,.42);pointer-events:none}
#simsBuy{flex-shrink:0;margin:0 1rem 1rem;display:flex;align-items:center;gap:.7rem;padding:.75rem .8rem .75rem 1rem;border-radius:.9rem;background:var(--card);border:1px solid var(--stroke);min-height:4.3rem}
#simsBuy .bInfo{flex:1;min-width:0}
#simsBuy .bInfo b{display:block;font-size:.95rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#simsBuy .bInfo span{display:block;margin-top:.15rem;font-size:.74rem;color:var(--muted);font-weight:700}
#simsBuy .bPrice{display:flex!important;align-items:center;gap:.35rem}
#simsBuy .bPrice .coin{width:1.05rem;height:1.05rem}
#simsBuy .bPrice b{display:inline;font-size:1.15rem;color:var(--acc1)}
#simsBuy .bPrice s{font-size:.78rem;color:var(--muted2)}
.bBtn{flex-shrink:0;padding:.75rem 1.25rem;border-radius:.75rem;border:none;font-weight:800;font-size:.88rem;transition:filter .15s,transform .1s}
.bBtn:hover{filter:brightness(1.1)}
.bBtn:active{transform:scale(.97)}
.bBtn.buy{background:var(--green);color:#06281c}
.bBtn.equip{background:var(--grad);color:#fff}
.bBtn.unequip{background:var(--card2);color:var(--txt);border:1px solid var(--stroke2)}
.bBtn.locked{background:var(--card2);color:var(--muted2);cursor:not-allowed}
.bSec{flex-shrink:0;display:flex;align-items:center;gap:.4rem;padding:.75rem .85rem;border-radius:.75rem;border:1px solid var(--stroke2);background:var(--card2);color:var(--txt);font-weight:800;font-size:.82rem;transition:border-color .15s,background .15s}
.bSec svg{width:.95rem;height:.95rem;color:var(--acc1)}
.bSec:hover{border-color:var(--acc2);background:rgba(255,122,72,.12)}
.bOpts{flex-shrink:0;width:2.6rem;align-self:stretch;border-radius:.75rem;border:1px solid var(--stroke);background:var(--card);color:var(--muted);font-weight:800;font-size:1rem}
.bOpts:hover{color:#fff;border-color:var(--stroke2)}
.bEmpty{flex:1;display:flex;align-items:center;gap:.6rem;color:var(--muted);font-size:.82rem;font-weight:700}
.bEmpty svg{width:1.1rem;height:1.1rem;color:var(--acc1)}

#window.sims #simsRail{display:flex;flex-direction:column;align-items:center;gap:.8rem;width:6.4rem;flex-shrink:0;padding:1.1rem 0;border-right:1px solid var(--stroke);overflow-y:auto}
.rbtn{display:flex;flex-direction:column;align-items:center;gap:.32rem;cursor:pointer;color:var(--muted);width:100%}
.rbtn .rc{width:3.3rem;height:3.3rem;border-radius:50%;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;transition:all .15s ease}
.rbtn .rc svg{width:1.45rem;height:1.45rem}
.rbtn span{font-size:.64rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;text-align:center}
.rbtn:hover .rc{border-color:var(--stroke2);color:var(--txt);transform:translateY(-.08rem)}
.rbtn.on{color:var(--txt)}
.rbtn.on .rc{background:var(--grad);border-color:transparent;color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}

#window.sims #simsHead{display:flex;align-items:center;gap:1rem;padding:1rem 1.2rem .1rem;flex-shrink:0}
#simsTitle{font-size:1.15rem;font-weight:800;margin-right:auto;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#simsTabs{display:flex;gap:.2rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.22rem;flex-shrink:0}
.stab{display:flex;align-items:center;gap:.45rem;padding:.48rem .95rem;border:none;background:transparent;color:var(--muted);font-weight:800;font-size:.78rem;letter-spacing:.06em;text-transform:uppercase;border-radius:.5rem;transition:all .15s}
.stab em{font-style:normal;font-size:.66rem;padding:.08rem .4rem;border-radius:.4rem;background:var(--card2);letter-spacing:0}
.stab:hover{color:var(--txt)}
.stab.on{background:var(--grad);color:#fff;box-shadow:0 .25rem .9rem rgba(255,99,79,.3)}
.stab.on em{background:rgba(0,0,0,.2)}
#window.sims #content{padding:.9rem 1.2rem 1rem}
#window.sims #grid{grid-template-columns:repeat(4,minmax(0,1fr));grid-auto-rows:11.5rem;gap:.7rem}
.scard{cursor:pointer}
.scard.equipped{border-color:var(--stroke);box-shadow:none}
.scard.sel{border-color:var(--acc2);box-shadow:0 0 0 2px rgba(255,122,72,.6),0 .5rem 1.4rem rgba(255,99,79,.25)}
.sInfo{flex-shrink:0;padding:.5rem .65rem .6rem;border-top:1px solid var(--stroke);background:rgba(0,0,0,.18)}
.sName{font-size:.8rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sPrice{display:flex;align-items:center;gap:.3rem;margin-top:.2rem;font-size:.82rem;font-weight:800;color:var(--acc1)}
.sPrice .coin{width:.85rem;height:.85rem}
.sPrice s{font-size:.7rem;color:var(--muted2)}
.sSub{margin-top:.2rem;font-size:.72rem;font-weight:700;color:var(--muted)}
.sSub.on{color:var(--green)}

/* Bandeau Zone AFK sous la grille : carré jaune plein, cliquable, avec un reflet qui passe.
   Hors de #content -> il ne défile pas et les tuiles Lua (rognées à #content) ne le couvrent jamais */
#afkPromo{flex-shrink:0;margin:0 1.3rem 1.1rem;display:flex;align-items:center;gap:.75rem;padding:.4rem .5rem .4rem .6rem;border-radius:.8rem;background:linear-gradient(135deg,#ffe36e,#ffc83d);color:#1d1705;cursor:pointer;position:relative;overflow:hidden;box-shadow:0 .5rem 1.6rem rgba(255,200,61,.2);transition:transform .15s ease,box-shadow .15s ease,filter .15s ease}
#afkPromo:hover{transform:translateY(-.12rem);box-shadow:0 .75rem 2.1rem rgba(255,200,61,.34);filter:brightness(1.04)}
#afkPromo:active{transform:scale(.99)}
#afkPromo:after{content:'';position:absolute;top:0;bottom:0;left:-40%;width:28%;background:linear-gradient(100deg,transparent,rgba(255,255,255,.5),transparent);transform:skewX(-20deg);animation:afkShine 4s ease-in-out infinite;pointer-events:none}
@keyframes afkShine{0%,62%{left:-40%}100%{left:130%}}
#afkPromo .aIco{width:1.8rem;height:1.8rem;border-radius:.55rem;background:rgba(29,23,5,.12);display:flex;align-items:center;justify-content:center;flex-shrink:0}
#afkPromo .aIco svg{width:1rem;height:1rem}
#afkPromo p{flex:1;min-width:0;font-size:.88rem;font-weight:800;line-height:1.2;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.afkGo{display:flex;align-items:center;gap:.3rem;flex-shrink:0;background:#1d1705;color:#ffd84d;font-size:.68rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;padding:.36rem .5rem .36rem .75rem;border-radius:.5rem;transition:gap .15s ease}
.afkGo svg{width:.85rem;height:.85rem}
#afkPromo:hover .afkGo{gap:.55rem}

/* ---------- Grille items (scroll naturel) ----------
   5 articles par ligne. grid-auto-rows : zone image (.tileZone) en PORTRAIT
   (~1,25 fois plus haute que large, comme avec 4 colonnes), le cadrage des
   modèles 3D d'AShop a été réglé pour ce format. */
#grid{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));grid-auto-rows:20rem;gap:.9rem;align-content:start}
.card{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;display:flex;flex-direction:column;min-height:0;overflow:hidden;position:relative;animation:cardIn .25s ease both;transition:border-color .15s,background .15s}
@keyframes cardIn{from{opacity:0}to{opacity:1}}
.card:hover{border-color:var(--stroke2);background:var(--card2)}
.card.equipped{border-color:var(--acc2);box-shadow:0 0 0 2px rgba(255,122,72,.55),0 .5rem 1.6rem rgba(255,99,79,.32)}

.tileZone{flex:1;min-height:0;position:relative;cursor:pointer;background:radial-gradient(circle at 50% 35%,rgba(255,255,255,.05),transparent 70%)}
/* Zone image d'un article : fond clair « studio » (le bleu du menu, éclairci)
   pour que les objets sombres ressortent. Plus de rareté affichée. Le visuel
   Lua ne dessine que le modèle ou l'image par-dessus, sans fond. */
.tileZone.rz{background:radial-gradient(85% 65% at 50% 32%,#f6f7fc 0%,#e4e7f2 55%,#cfd4e5 100%);box-shadow:inset 0 0 0 1px rgba(255,255,255,.35)}
/* Titres (texte blanc/clair dessiné en Lua) : fond sombre, sinon illisibles */
.tileZone.rz.dk{background:linear-gradient(180deg,#171c38,#10132a);box-shadow:none}
.equipTag{position:absolute;top:.55rem;left:.55rem;z-index:2;background:var(--grad);color:#fff;font-size:.6rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;padding:.2rem .5rem;border-radius:.45rem;box-shadow:0 .2rem .7rem rgba(0,0,0,.4);pointer-events:none}
.promoTag{position:absolute;top:.55rem;left:.55rem;z-index:2;background:var(--red);color:#fff;font-size:.62rem;font-weight:800;padding:.2rem .5rem;border-radius:.45rem;pointer-events:none}

.cardInfo{flex-shrink:0;padding:.6rem .7rem .7rem;border-top:1px solid var(--stroke);background:rgba(0,0,0,.18)}
/* Nom sur 2 lignes max, hauteur TOUJOURS réservée pour 2 lignes : toutes les
   cartes d'une ligne gardent la même hauteur d'image (tuiles Lua alignées) */
.cardInfo .name{font-size:.82rem;font-weight:800;line-height:1.2;height:2.4em;overflow:hidden;display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:2;word-break:break-word}
.chips{display:flex;align-items:center;gap:.4rem;margin-top:.4rem;flex-wrap:nowrap;overflow:hidden;min-height:1.05rem}
.chip{display:inline-flex;align-items:center;gap:.25rem;font-size:.62rem;font-weight:700;padding:.16rem .45rem;border-radius:.45rem;background:var(--card2);color:var(--muted);white-space:nowrap}
.chip svg{width:.7rem;height:.7rem}
.chip.lock{color:var(--red);background:rgba(255,93,108,.12)}
.priceRow{display:flex;align-items:baseline;gap:.45rem;margin-top:.5rem;min-height:1.2rem}
.priceRow .coin{width:.95rem;height:.95rem;align-self:center}
.priceRow b{font-size:.98rem;font-weight:800;color:var(--acc1)}
.priceRow s{font-size:.74rem;color:var(--muted2);font-weight:700}
.priceRow .ownLbl{font-size:.74rem;color:var(--muted);font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;min-width:0}
.btnRow{display:flex;gap:.45rem;margin-top:.55rem}
.btnMain{flex:1;padding:.55rem;border-radius:.6rem;border:none;font-weight:800;font-size:.78rem;transition:filter .15s,transform .1s}
.btnMain:hover{filter:brightness(1.12)}
.btnMain:active{transform:scale(.97)}
.btnMain.buy{background:var(--green);color:#06281c}
.btnMain.equip{background:var(--grad);color:#fff}
.btnMain.unequip{background:var(--card2);color:var(--txt);border:1px solid var(--stroke2)}
.btnMain.locked{background:var(--card2);color:var(--muted2);cursor:not-allowed}
.btnOpts{width:2.1rem;border-radius:.6rem;border:1px solid var(--stroke);background:var(--card);color:var(--muted);font-weight:800;font-size:.9rem;transition:all .15s}
.btnOpts:hover{color:#fff;border-color:var(--stroke2)}

.emptyState{position:absolute;top:0;left:0;right:0;bottom:0;display:none;flex-direction:column;align-items:center;justify-content:center;gap:.8rem;text-align:center;color:var(--muted)}
.emptyState svg{width:3rem;height:3rem;color:var(--muted2)}
.emptyState b{font-size:1.05rem;color:var(--txt)}
.emptyState p{font-size:.8rem;max-width:22rem;line-height:1.5}
.emptyState button{margin-top:.3rem;padding:.65rem 1.2rem;border-radius:.7rem;border:none;background:var(--grad);color:#fff;font-weight:800;font-size:.85rem}
.loadingState{position:absolute;top:0;left:0;right:0;bottom:0;display:none;flex-direction:column;align-items:center;justify-content:center;gap:.9rem;color:var(--muted);pointer-events:none}
.loadingState .spin{width:2.4rem;height:2.4rem;border-radius:50%;border:.25rem solid var(--card2);border-top-color:var(--acc2);animation:spin .7s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
.loadingState p{font-size:.85rem;font-weight:700}

/* ---------- Aperçu ---------- */
#preview{width:17.5rem;flex-shrink:0;border-left:1px solid var(--stroke);background:rgba(7,9,20,.4);display:flex;flex-direction:column;position:relative;z-index:2}
#prevHead{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:.6rem;padding:0 1.1rem;border-bottom:1px solid var(--stroke);font-weight:800;font-size:.92rem}
#prevHead svg{width:1rem;height:1rem;color:var(--acc2)}
#previewZone{flex:1;min-height:0;margin:.9rem;border-radius:.9rem;border:1px solid var(--stroke);background:radial-gradient(circle at 50% 30%,rgba(255,177,85,.07),transparent 60%),rgba(255,255,255,.02);position:relative;overflow:hidden}
#previewZone .ph{position:absolute;top:0;left:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;color:rgba(255,255,255,.12)}
#previewZone .ph svg{width:3.4rem;height:3.4rem}
#prevHint{flex-shrink:0;padding:0 1.1rem .9rem;text-align:center;font-size:.64rem;color:var(--muted2);font-weight:600;line-height:1.5}

/* ---------- Modales ---------- */
.modalBack{position:absolute;top:0;left:0;right:0;bottom:0;z-index:50;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.72)}
.modalBack.open{display:flex}
.mCard{width:26rem;max-width:90vw;border-radius:1rem;background:linear-gradient(160deg,#181f42,#10142c);border:1px solid var(--stroke2);box-shadow:0 1.5rem 4rem rgba(0,0,0,.6);padding:1.3rem;animation:mIn .2s ease}
/* Mode "carte Lua": la modale HTML est invisible, l'image est rendue en Lua par-dessus */
.mCard.cardlua{background:none;border:none;box-shadow:none;padding:0;width:0;height:0;animation:none}
@keyframes mIn{from{opacity:0;transform:translateY(.6rem) scale(.97)}to{opacity:1;transform:none}}
.mCard h3{font-size:1.05rem;font-weight:800;margin-bottom:.3rem}
.mCard p{font-size:.84rem;color:var(--muted);line-height:1.5;margin-bottom:1rem}
.mCard p b{color:var(--acc1)}
.mRow{display:flex;gap:.6rem}
.mBtn{flex:1;padding:.7rem;border-radius:.7rem;border:none;font-weight:800;font-size:.85rem;transition:filter .15s}
.mBtn:hover{filter:brightness(1.12)}
.mBtn.ok{background:var(--green);color:#06281c}
.mBtn.store{background:var(--grad);color:#fff}
.mBtn.danger{background:var(--red);color:#fff}
.mBtn.cancel{background:var(--card2);color:var(--txt);border:1px solid var(--stroke)}
.mList{display:flex;flex-direction:column;gap:.4rem;margin-bottom:1rem}
.mItem{display:flex;align-items:center;gap:.6rem;padding:.7rem .8rem;border-radius:.7rem;border:1px solid var(--stroke);background:var(--card);color:var(--txt);font-weight:700;font-size:.84rem;text-align:left;transition:all .15s}
.mItem:hover{background:var(--card2);border-color:var(--stroke2)}
.mItem svg{width:.95rem;height:.95rem;color:var(--acc2)}
.mItem.danger{color:var(--red)}
.mItem.danger svg{color:var(--red)}

::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <aside id="side">
        <div id="brand">
            <div class="logo"><div id="brandIco"></div></div>
            <b id="brandName"></b>
            <span id="brandSub"></span>
        </div>
        <div id="coinCard">
            <div class="ico" id="coinIco"></div>
            <div class="val"><b id="coinVal">0</b><span>suncoins</span></div>
            <button id="coinAdd" title="Acheter des suncoins">+</button>
        </div>
        <nav id="tabs"></nav>
        <div id="sideFoot">
            <button id="storeBtn"><span id="cartIco"></span>Acheter des suncoins</button>
            <div id="oldHint">Ancien menu : <code>ashop_old_menu 1</code> dans la console</div>
        </div>
    </aside>
    <main id="main">
        <header id="top">
            <div id="topTitles">
                <div id="crumb">Catalogue</div>
                <div id="catTitle">Boutique</div>
            </div>
            <div id="filterSeg">
                <button class="fseg on" data-f="all">Tout</button>
                <button class="fseg" data-f="owned">Possédé</button>
                <button class="fseg" data-f="buy">À acheter</button>
            </div>
            <label class="searchWrap"><span id="searchIco"></span><input id="search" placeholder="Rechercher un article..."></label>
            <button class="iconBtn" id="closeBtn"></button>
        </header>
        <div id="body">
            <div id="simsStage">
                <div id="simsZone"><div class="hint">Clic gauche : tourner · Clic droit : zoomer</div></div>
                <div id="simsBuy"></div>
            </div>
            <nav id="simsRail"></nav>
            <div id="listCol">
                <div id="simsHead"><div id="simsTitle"></div><div id="simsTabs"></div></div>
                <section id="content">
                    <div id="grid"></div>
                    <div id="empty" class="emptyState"></div>
                    <div id="loading" class="loadingState"><div class="spin"></div><p>Chargement de vos armes…</p></div>
                </section>
            </div>
        </div>
        <div id="afkPromo">
            <div class="aIco" id="afkIco"></div>
            <p>Reçois des Suncoins gratuitement en restant dans notre Zone AFK !</p>
            <span class="afkGo" id="afkGo">Y aller</span>
        </div>
    </main>
    <aside id="preview">
        <div id="prevHead"><span id="prevIco"></span>Aperçu du personnage</div>
        <div id="previewZone"><div class="ph"><span id="prevPh"></span></div></div>
        <div id="prevHint">Clic gauche : tourner le personnage<br>Clic droit : zoomer</div>
    </aside>
</div>
<div id="modal" class="modalBack"><div class="mCard" id="mCard"></div></div>
<script>
var DATA = __PAYLOAD__;

/* Garde-fou si le bridge gmod n'est pas encore disponible */
if(!window.gmod){
    window.gmod={};
    ['CloseMenu','OpenLink','PlaySound','Ready','RequestData','RequestWeapons','PreviewItem','EquipToggle',
     'ConfirmBuy','ConfirmSell','EditParam','ExtraOption','WeaponAction','SetTiles','SetScroll','SetOverlays',
     'PreviewCard','ClosePreviewCard','GoAFK','TryOn','FocusSlot','OpenCase','InspectCase']
    .forEach(function(n){window.gmod[n]=function(){};});
}

/* ---------- Icônes SVG ---------- */
function I(n){
    var p={
        sun:'<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"/>',
        search:'<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
        x:'<path d="M18 6 6 18M6 6l12 12"/>',
        coins:'<circle cx="8" cy="8" r="6"/><path d="M18.09 10.37A6 6 0 1 1 10.34 18M7 6h1v4"/><path d="m16.71 13.88.7.71-2.82 2.82"/>',
        cart:'<circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>',
        user:'<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
        shirt:'<path d="M20.38 3.46 16 2a4 4 0 0 1-8 0L3.62 3.46a2 2 0 0 0-1.34 2.23l.58 3.47a1 1 0 0 0 .99.84H6v10c0 1.1.9 2 2 2h8a2 2 0 0 0 2-2V10h2.15a1 1 0 0 0 .99-.84l.58-3.47a2 2 0 0 0-1.34-2.23z"/>',
        cam:'<path d="m22 8-6 4 6 4V8Z"/><rect width="14" height="12" x="2" y="6" rx="2" ry="2"/>',
        gun:'<path d="M2 8h17l-1 4h-5l-.5 2H9l-1 6H5l1-6H4z"/><path d="M19 8l2-2"/>',
        car:'<path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9C18.7 10.6 16 10 16 10s-1.3-1.4-2.2-2.3c-.5-.4-1.1-.7-1.8-.7H5c-.6 0-1.1.4-1.4.9l-1.4 2.9A3.7 3.7 0 0 0 2 12v4c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/><path d="M9 17h6"/><circle cx="17" cy="17" r="2"/>',
        tag:'<path d="M12.586 2.586A2 2 0 0 0 11.172 2H4a2 2 0 0 0-2 2v7.172a2 2 0 0 0 .586 1.414l8.704 8.704a2.426 2.426 0 0 0 3.42 0l6.58-6.58a2.426 2.426 0 0 0 0-3.42z"/><circle cx="7.5" cy="7.5" r=".5" fill="currentColor"/>',
        music:'<path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/>',
        paw:'<circle cx="11" cy="4" r="2"/><circle cx="18" cy="8" r="2"/><circle cx="20" cy="16" r="2"/><path d="M9 10a5 5 0 0 1 5 5v3.5a3.5 3.5 0 0 1-6.84 1.045Q6.52 17.48 4.46 16.84A3.5 3.5 0 0 1 5.5 10Z"/>',
        sparkle:'<path d="M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z"/>',
        lock:'<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
        clock:'<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
        chevL:'<path d="m15 18-6-6 6-6"/>',
        chevR:'<path d="m9 18 6-6-6-6"/>',
        pen:'<path d="M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z"/>',
        trash:'<path d="M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
        box:'<path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5M12 22V12"/>',
        zap:'<path d="M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z"/>',
        eye:'<path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/><circle cx="12" cy="12" r="3"/>',
        moon:'<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>',
        // Emplacements de la vue Sims
        hat:'<path d="M2.5 16.8c0 1.3 4.3 2.4 9.5 2.4s9.5-1.1 9.5-2.4-4.3-2.4-9.5-2.4-9.5 1.1-9.5 2.4Z"/><path d="M7 14.9V9.6a5 5 0 0 1 10 0v5.3"/><path d="M7 12.4h10"/>',
        mask:'<path d="M4 6.5C4 5 7.6 3.5 12 3.5S20 5 20 6.5V11c0 5.2-3.9 9.5-8 9.5S4 16.2 4 11Z"/><path d="M7.8 10.4c.9-.7 2.1-.7 3 0M13.2 10.4c.9-.7 2.1-.7 3 0"/><path d="M9.8 15.3c1.4.9 3 .9 4.4 0"/>',
        glasses:'<circle cx="6.5" cy="14.5" r="3.6"/><circle cx="17.5" cy="14.5" r="3.6"/><path d="M10.1 14.2c1.2-.9 2.6-.9 3.8 0"/><path d="M2.9 13.7 4.6 7.6M21.1 13.7l-1.7-6.1"/>',
        scarf:'<path d="M4 6.5c2.5 3 13.5 3 16 0"/><path d="M4 6.5c0 3.2 3.6 5.3 8 5.3s8-2.1 8-5.3"/><path d="M13.5 11.6 15 20h3.2l-1.9-9"/>',
        backpack:'<path d="M6 10a6 6 0 0 1 12 0v9a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2Z"/><path d="M9.5 4.3V3.5a2.5 2.5 0 0 1 5 0v.8"/><path d="M8.5 14.5h7v3.5h-7z"/>'
    };
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(p[n]||p.box)+'</svg>';
}
function coinSVG(cls){
    return '<svg class="'+(cls||'coin')+'" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="10" fill="url(#cg)" stroke="rgba(255,255,255,.35)"/><circle cx="12" cy="12" r="6.5" fill="none" stroke="rgba(120,40,0,.35)"/><text x="12" y="16" text-anchor="middle" font-size="10" font-weight="800" fill="rgba(90,30,0,.7)" font-family="inherit">S</text><defs><linearGradient id="cg" x1="0" y1="0" x2="24" y2="24"><stop offset="0" stop-color="#ffd97a"/><stop offset=".5" stop-color="#ffb155"/><stop offset="1" stop-color="#ff8a4d"/></linearGradient></defs></svg>';
}
var CAT_ICONS={'accessoires':'shirt','kill cams':'cam','kill cam':'cam',"skins d'armes":'gun','skins voiture':'car','skin voiture':'car','peds jouables':'user','titres':'tag','danses':'music','pets':'paw','armes permanentes':'zap','reroll':'box'};
function catIcon(name){return CAT_ICONS[(name||'').toLowerCase()]||'sparkle';}

/* ---------- État ---------- */
var state={cat:null,search:'',page:0,windowReady:false,modal:null,closing:false,shown:false,filter:'all'};
var PER_PAGE=8;

function snd(){try{gmod.PlaySound('click');}catch(e){}}
function fmtNum(n){
    n=Math.floor(n||0);var s=''+n,o='';
    while(s.length>3){o=' '+s.slice(-3)+o;s=s.slice(0,-3);}
    return s+o;
}
function esc(s){return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');}

/* ---------- Données par catégorie ---------- */
function catById(id){
    var c=DATA.categories||[];
    for(var i=0;i<c.length;i++){if(c[i].id===id)return c[i];}
    return null;
}
function rid(t){return t.rid||0;}
function buildList(cat){
    var out=[],q=state.search,f=state.filter;
    function match(t){return !q||(t.name||'').toLowerCase().indexOf(q)>=0;}
    function inCat(t){return (cat.types||[]).indexOf(t.type)>=0;}
    // ids déjà possédés -> on ne les remontre PAS dans le catalogue à acheter
    // (un article possédé n'apparaît qu'une fois, en "Possédé", pas en double "Acheter")
    var ownedIds={};
    (DATA.owned||[]).forEach(function(t){ ownedIds[t.id]=true; });
    // filtre: 'all' = tout, 'buy' = catalogue à acheter, 'owned' = déjà possédé
    if(f!=='owned'){
        (DATA.items||[]).forEach(function(t){
            if(!inCat(t)||!match(t)||ownedIds[t.id])return;
            out.push({kind:'item',it:t,prio:rid(t)});
        });
    }
    var maxR=0;
    (DATA.items||[]).forEach(function(t){if(rid(t)>maxR)maxR=rid(t);});
    if(f!=='buy'){
        (DATA.owned||[]).forEach(function(t){
            if(!inCat(t)||!match(t))return;
            out.push({kind:'owned',it:t,prio:maxR+1+rid(t)+(t.equipped?1000:0)});
        });
    }
    out.sort(function(a,b){return b.prio-a.prio;});
    return out;
}
function catCount(cat){
    if(cat.weapons)return (DATA.weapons||[]).length;
    var n=0;
    (DATA.items||[]).forEach(function(t){if((cat.types||[]).indexOf(t.type)>=0)n++;});
    (DATA.owned||[]).forEach(function(t){if((cat.types||[]).indexOf(t.type)>=0)n++;});
    return n;
}

/* ---------- Sidebar ---------- */
function renderSidebar(){
    var tabs=document.getElementById('tabs');
    tabs.innerHTML='';
    (DATA.categories||[]).forEach(function(c){
        var d=document.createElement('div');
        d.className='tab'+(state.cat===c.id?' on':'');
        d.innerHTML=I(catIcon(c.name))+'<span>'+esc(c.name)+'</span>';
        d.onclick=function(){snd();openCat(c.id);};
        tabs.appendChild(d);
    });
    document.getElementById('coinVal').textContent=(DATA.money&&DATA.money.fmt)||'0';
}

/* ---------- Cartes ---------- */
function priceHTML(t){
    var h='';
    if(t.promo>0){
        h+=coinSVG()+'<b>'+fmtNum(t.pricePromo)+'</b><s>'+fmtNum(t.price)+'</s>';
    }else{
        h+=coinSVG()+'<b>'+fmtNum(t.price)+'</b>';
    }
    return h;
}
function cardItem(e,idx){
    var t=e.it,owned=e.kind==='owned';
    var d=document.createElement('div');
    d.className='card'+(owned&&t.equipped?' equipped':'');
    // Délai plafonné : avec beaucoup d'articles, les cartes du bas restaient invisibles des secondes
    d.style.animationDelay=(Math.min(idx,11)*0.03)+'s';

    var z=document.createElement('div');
    z.className='tileZone rz'+(t.dark?' dk':'');
    z.dataset.k='item';
    z.dataset.id=t.id;
    z.dataset.pid=owned?t.pid:0;
    // Pas d'icône d'attente : le fond clair vide suffit le temps que le modèle
    // se charge (une icône resterait visible DERRIÈRE le modèle, transparent).
    // Le badge "ÉQUIPÉE" est dessiné en Lua (DrawEquippedBadge), en haut à gauche.
    z.innerHTML=(!owned&&t.promo>0?'<div class="promoTag">-'+t.promo+'%</div>':'');
    // Kill card -> aperçu de la carte en grand; sinon -> essai sur le personnage
    z.onclick=function(){snd();if(t.cardImg){openCardModal(t);}else{gmod.PreviewItem(t.id);}};
    d.appendChild(z);

    var info=document.createElement('div');
    info.className='cardInfo';

    // Rareté volontairement non affichée (demande du serveur)
    var chips='';
    if(t.lockDesc&&!owned)chips+='<span class="chip lock" title="'+esc(t.lockDesc)+'">'+I('lock')+'</span>';
    if(t.expire)chips+='<span class="chip">'+I('clock')+esc(t.expire)+'</span>';
    // (plus de pastille « Possédé » : « Dans l'inventaire » le dit déjà, et à 5 par ligne elle était rognée)

    var price=owned?'<span class="ownLbl">Dans l’inventaire</span>':priceHTML(t);

    info.innerHTML='<div class="name" title="'+esc(t.name)+'">'+esc(t.name)+'</div>'
        +'<div class="chips">'+chips+'</div>'
        +'<div class="priceRow">'+price+'</div>';

    var row=document.createElement('div');
    row.className='btnRow';
    var main=document.createElement('button');
    if(owned){
        main.className='btnMain '+(t.equipped?'unequip':'equip');
        main.textContent=t.equipped?'Déséquiper':'Équiper';
        main.onclick=function(){snd();gmod.EquipToggle(t.pid);};
    }else if(t.lockDesc&&t.lockCan===false){
        main.className='btnMain locked';
        main.textContent='Grade requis';
        main.title=t.lockDesc;
    }else{
        main.className='btnMain buy';
        main.textContent='Acheter';
        main.onclick=function(){snd();openBuyModal(t);};
    }
    row.appendChild(main);

    if(owned){
        var hasOpts=(t.params&&t.params.length)||(t.extras&&t.extras.length)||(t.sellPrice>0);
        if(hasOpts){
            var o=document.createElement('button');
            o.className='btnOpts';o.textContent='⋯';o.title='Options';
            o.onclick=function(){snd();openOptsModal(t);};
            row.appendChild(o);
        }
    }
    info.appendChild(row);
    d.appendChild(info);
    return d;
}
function cardWeapon(t,idx){
    var d=document.createElement('div');
    d.className='card'+(t.equipped?' equipped':'');
    d.style.animationDelay=(Math.min(idx,11)*0.03)+'s';

    var z=document.createElement('div');
    z.className='tileZone rz'; // même fond clair que les articles
    z.dataset.k='wep';
    z.dataset.cls=t.class;
    // Badge "ÉQUIPÉE" dessiné en Lua par-dessus l'icône (DrawEquippedBadge).
    // Pas d'icône d'attente : elle resterait visible derrière l'icône de l'arme.
    d.appendChild(z);

    var info=document.createElement('div');
    info.className='cardInfo';
    info.innerHTML='<div class="name" title="'+esc(t.name)+'">'+esc(t.name)+'</div>'
        +'<div class="chips"><span class="chip">'+I('zap')+'Arme permanente</span></div>'
        +'<div class="priceRow"><span class="ownLbl">'+(t.equipped?'Équipée':'Dans l’inventaire')+'</span></div>';

    var row=document.createElement('div');
    row.className='btnRow';
    var main=document.createElement('button');
    main.className='btnMain '+(t.equipped?'unequip':'equip');
    main.textContent=t.equipped?'Déséquiper':'Équiper';
    main.onclick=function(){
        snd();
        gmod.WeaponAction(t.class);
        // Optimiste: l'équip/déséquip serveur est fiable -> on bascule le visuel tout
        // de suite. La sync autoritaire (AShopSyncWeapons) confirme à la réponse.
        t.equipped=!t.equipped;
        rerenderWeaponCard(t.class);
    };
    row.appendChild(main);
    info.appendChild(row);
    d.appendChild(info);
    return d;
}

/* ---------- Vue « Sims » des accessoires ----------
   Catégorie marquée sims par le Lua (celle qui contient les accessoires) :
   personnage en grand, emplacements (cat.slots : Chapeaux, Visage...), onglets
   Acheter / Possédés, et l'article sélectionné est essayé sur le personnage
   (prix + achat sous le personnage). */
function isSims(){var c=catById(state.cat);return !!(c&&c.sims);}
function slotOf(cat){
    var s=(cat&&cat.slots)||[];
    for(var i=0;i<s.length;i++){if(s[i].key===state.slot)return s[i];}
    return s[0]||null;
}
// sub != null : accessoire d'un emplacement (0 = sans emplacement) ; sinon tout un type (ex: caisses)
function inSlot(t,sl){return sl.sub!=null?(t.type===sl.type&&(t.sub||0)===sl.sub):t.type===sl.type;}
function cleanName(n){return String(n||'').replace(/^\s*ACC\s*[-–—]\s*/i,'');}
function simsLists(sl){
    var q=state.search,buy=[],own=[],ownedIds={};
    function match(t){return !q||(t.name||'').toLowerCase().indexOf(q)>=0;}
    (DATA.owned||[]).forEach(function(t){ownedIds[t.id]=true;});
    (DATA.items||[]).forEach(function(t){
        if(!ownedIds[t.id]&&inSlot(t,sl)&&match(t))buy.push({kind:'item',it:t,prio:rid(t)});
    });
    (DATA.owned||[]).forEach(function(t){
        if(inSlot(t,sl)&&match(t))own.push({kind:'owned',it:t,prio:rid(t)+(t.equipped?1000:0)});
    });
    function byPrio(a,b){return b.prio-a.prio;}
    buy.sort(byPrio);own.sort(byPrio);
    return {buy:buy,owned:own};
}
// L'article sélectionné, retrouvé dans les données fraîches (un article acheté
// passe du catalogue à l'inventaire : la sélection le suit)
function resolveSel(){
    var s=state.sel;
    if(!s)return null;
    var i,o=DATA.owned||[],it=DATA.items||[];
    if(s.pid){for(i=0;i<o.length;i++){if(o[i].pid===s.pid)return {kind:'owned',it:o[i]};}}
    for(i=0;i<o.length;i++){if(o[i].id===s.id)return {kind:'owned',it:o[i]};}
    for(i=0;i<it.length;i++){if(it[i].id===s.id)return {kind:'item',it:it[i]};}
    return null;
}
function isSel(e){
    var s=state.sel;
    if(!s)return false;
    return e.kind==='owned'?(s.pid===e.it.pid||(!s.pid&&s.id===e.it.id)):(!s.pid&&s.id===e.it.id);
}
function cardSims(e,idx){
    var t=e.it,owned=e.kind==='owned';
    var d=document.createElement('div');
    d.className='card scard'+(owned&&t.equipped?' equipped':'')+(isSel(e)?' sel':'');
    d.style.animationDelay=(Math.min(idx,11)*0.03)+'s';

    var z=document.createElement('div');
    z.className='tileZone rz';
    z.dataset.k='item';
    z.dataset.id=t.id;
    z.dataset.pid=owned?t.pid:0;
    z.innerHTML=(!owned&&t.promo>0?'<div class="promoTag">-'+t.promo+'%</div>':'');
    d.appendChild(z);

    var info=document.createElement('div');
    info.className='sInfo';
    info.innerHTML='<div class="sName" title="'+esc(t.name)+'">'+esc(cleanName(t.name))+'</div>'
        +(owned
            ?'<div class="sSub'+(t.equipped?' on':'')+'">'+(t.equipped?'Porté':'Dans l’inventaire')+'</div>'
            :'<div class="sPrice">'+coinSVG()+'<b>'+fmtNum(t.pricePromo)+'</b>'+(t.promo>0?'<s>'+fmtNum(t.price)+'</s>':'')+'</div>');
    d.appendChild(info);

    d.onclick=function(){snd();selectSims(e,d);};
    return d;
}
function selectSims(e,el){
    state.sel={id:e.it.id,pid:e.kind==='owned'?e.it.pid:0};
    [].forEach.call(document.querySelectorAll('.scard.sel'),function(x){x.classList.remove('sel');});
    if(el)el.classList.add('sel');
    // Essayage sur le personnage (seulement ce qui se porte : pas les caisses)
    var sl=slotOf(catById(state.cat));
    if(sl&&sl.sub!=null){try{gmod.TryOn(state.sel.id,state.sel.pid);}catch(err){}}
    renderBuy();
}
function hasOpts(t){return (t.params&&t.params.length)||(t.extras&&t.extras.length)||(t.sellPrice>0);}
// Barre sous le personnage : nom + prix + Acheter, ou Équiper pour un article possédé
function renderBuy(){
    var box=document.getElementById('simsBuy');
    if(!box)return;
    var e=resolveSel();
    if(!e){
        box.innerHTML='<div class="bEmpty">'+I('sparkle')+'<span>Clique sur un article pour l’essayer</span></div>';
        return;
    }
    var t=e.it,owned=e.kind==='owned',sl=slotOf(catById(state.cat));
    var wearable=!!(sl&&sl.sub!=null);
    var h='<div class="bInfo"><b title="'+esc(t.name)+'">'+esc(cleanName(t.name))+'</b>';
    var act=null;
    if(owned){
        h+='<span>'+(t.canOpen?'Prête à être ouverte':(t.equipped?'Porté actuellement':'Dans ton inventaire'))+(t.expire?' · '+esc(t.expire):'')+'</span></div>';
        if(t.canOpen){
            // Caisse : « Contenu » (voir les lots) puis ouverture directe
            h+='<button class="bSec" id="bInspect">'+I('eye')+'Contenu</button>';
            h+='<button class="bBtn equip" id="bMain">Ouvrir</button>';
            act=function(){gmod.OpenCase(t.pid);};
        }else if(wearable||!(t.extras&&t.extras.length)){
            h+='<button class="bBtn '+(t.equipped?'unequip':'equip')+'" id="bMain">'+(t.equipped?'Déséquiper':'Équiper')+'</button>';
            act=function(){gmod.EquipToggle(t.pid);};
        }else{
            // Caisse & co : l'action principale est leur option (Inspecter / ouvrir)
            h+='<button class="bBtn equip" id="bMain">'+esc(t.extras[0])+'</button>';
            act=function(){gmod.ExtraOption(t.pid,t.extras[0]);};
        }
        // (caisse : son option « Inspecter » fait doublon avec « Contenu »)
        if(t.canOpen?((t.params&&t.params.length)||t.sellPrice>0):hasOpts(t))h+='<button class="bOpts" id="bOpts" title="Options">⋯</button>';
    }else{
        h+='<span class="bPrice">'+coinSVG()+'<b>'+fmtNum(t.pricePromo)+'</b>'+(t.promo>0?'<s>'+fmtNum(t.price)+'</s>':'')+'</span></div>';
        // Caisse pas encore achetée : on peut voir ce qu'il y a dedans avant
        if(t.isCase)h+='<button class="bSec" id="bInspect">'+I('eye')+'Contenu</button>';
        if(t.lockDesc&&t.lockCan===false){
            h+='<button class="bBtn locked" title="'+esc(t.lockDesc)+'">Grade requis</button>';
        }else{
            h+='<button class="bBtn buy" id="bMain">Acheter</button>';
            act=function(){openBuyModal(t);};
        }
    }
    box.innerHTML=h;
    var b=document.getElementById('bMain');
    if(b&&act)b.onclick=function(){snd();act();};
    var ib=document.getElementById('bInspect');
    if(ib)ib.onclick=function(){snd();gmod.InspectCase(t.id,owned?t.pid:0);};
    var o=document.getElementById('bOpts');
    if(o)o.onclick=function(){snd();openOptsModal(t);};
}
function renderRail(cat){
    var r=document.getElementById('simsRail');
    r.innerHTML='';
    (cat.slots||[]).forEach(function(s){
        var b=document.createElement('div');
        b.className='rbtn'+(s.key===state.slot?' on':'');
        b.innerHTML='<div class="rc">'+I(s.icon)+'</div><span>'+esc(s.name)+'</span>';
        b.onclick=function(){
            if(state.slot===s.key)return;
            snd();
            state.slot=s.key;state.sel=null;
            renderGrid();
            // Nouvel emplacement : tenue réelle + caméra cadrée sur la zone du corps
            try{gmod.TryOn(0,0);gmod.FocusSlot(s.focus);}catch(e){}
        };
        r.appendChild(b);
    });
}
function renderSims(cat,keep){
    var grid=document.getElementById('grid'),empty=document.getElementById('empty');
    var sc=document.getElementById('content');
    var st=keep&&sc?sc.scrollTop:0;
    document.getElementById('loading').style.display='none';
    document.getElementById('filterSeg').style.display='none';
    document.getElementById('crumb').textContent='Catalogue';
    document.getElementById('catTitle').textContent=cat.name;
    grid.innerHTML='';

    var sl=slotOf(cat);
    state.slot=sl?sl.key:null;
    renderRail(cat);
    if(!sl){empty.style.display='flex';empty.innerHTML=I('box')+'<b>Catégorie vide</b>';renderBuy();return;}

    var L=simsLists(sl);
    var tab=state.stab==='owned'?'owned':'buy';
    document.getElementById('simsTitle').textContent=sl.name;
    var tabs=document.getElementById('simsTabs');
    tabs.innerHTML='<button class="stab'+(tab==='buy'?' on':'')+'" data-t="buy">Acheter<em>'+L.buy.length+'</em></button>'
        +'<button class="stab'+(tab==='owned'?' on':'')+'" data-t="owned">Possédés<em>'+L.owned.length+'</em></button>';
    [].forEach.call(tabs.querySelectorAll('.stab'),function(b){
        b.onclick=function(){if(state.stab===b.dataset.t)return;snd();state.stab=b.dataset.t;renderGrid();};
    });

    var list=tab==='owned'?L.owned:L.buy;
    var what=sl.name.toLowerCase();
    if(!list.length){
        empty.style.display='flex';
        if(state.search){
            empty.innerHTML=I('search')+'<b>Aucun résultat</b><p>Rien ne correspond à « '+esc(state.search)+' » dans '+esc(what)+'.</p>';
        }else if(tab==='owned'){
            empty.innerHTML=I('box')+'<b>Rien pour l’instant</b><p>Tu n’as encore aucun article dans '+esc(what)+'.</p>'
                +(L.buy.length?'<button id="goBuy">Voir les articles à acheter</button>':'');
        }else{
            empty.innerHTML=I('sparkle')+'<b>Collection complète !</b><p>Tu possèdes déjà tous les articles de '+esc(what)+'.</p>';
        }
        var gb=document.getElementById('goBuy');
        if(gb)gb.onclick=function(){snd();state.stab='buy';renderGrid();};
    }else{
        empty.style.display='none';
    }

    var frag=document.createDocumentFragment();
    list.forEach(function(e,i){
        var c=cardSims(e,i);
        if(keep)c.style.animation='none';
        frag.appendChild(c);
    });
    grid.appendChild(frag);
    if(sc)sc.scrollTop=st;

    renderBuy();
    scheduleTiles();
}
// Caméra : cadrée sur l'emplacement en vue Sims, plan large ailleurs
function syncFocus(){
    var sl=isSims()?slotOf(catById(state.cat)):null;
    try{gmod.FocusSlot(sl?sl.focus:'body');}catch(e){}
}

/* ---------- Grille (scroll naturel) ---------- */
/* keep=true : simple rafraîchissement des données (achat, argent, sync serveur)
   -> on garde la position de scroll et on ne rejoue pas le fondu des cartes */
function renderGrid(keep){
    var cat=catById(state.cat);
    if(!cat)return;
    document.getElementById('window').classList.toggle('sims',!!cat.sims);
    if(cat.sims){renderSims(cat,keep);return;}
    var grid=document.getElementById('grid'),empty=document.getElementById('empty'),loading=document.getElementById('loading');
    var sc=document.getElementById('content');
    var st=keep&&sc?sc.scrollTop:0;
    grid.innerHTML='';

    // Caisses mystère : la zone reste vide, le panneau Lua est posé dessus (collectTiles -> SetTiles)
    if(cat.caisses){
        document.getElementById('filterSeg').style.display='none';
        empty.style.display='none';
        loading.style.display='none';
        document.getElementById('crumb').textContent='Catalogue';
        document.getElementById('catTitle').textContent=cat.name;
        if(sc)sc.scrollTop=0;
        scheduleTiles();
        return;
    }

    // Filtres Possédé/À acheter: masqués sur l'onglet armes perma (tout est possédé)
    document.getElementById('filterSeg').style.display=cat.weapons?'none':'flex';

    var list=cat.weapons
        ?(DATA.weapons||[]).filter(function(t){return !state.search||(t.name||'').toLowerCase().indexOf(state.search)>=0;})
        :buildList(cat);

    // Onglet armes: le chargement ne s'affiche QUE s'il n'y a encore rien à montrer
    // (serveur pas répondu ET aucune arme en liste). Dès qu'une arme est là, on
    // masque le spinner (sinon il restait par-dessus et bloquait les clics).
    var weaponsPending=cat.weapons&&!DATA.weaponsLoaded&&list.length===0;
    loading.style.display=weaponsPending?'flex':'none';

    if(!list.length&&!weaponsPending){
        empty.style.display='flex';
        if(cat.weapons){
            empty.innerHTML=I('zap')+'<b>Aucune arme permanente</b><p>Vous ne possédez pas encore d’arme permanente. Rendez-vous sur la boutique pour en obtenir une !</p><button onclick="snd();gmod.OpenLink(DATA.storeLink)">Ouvrir la boutique</button>';
        }else if(state.search){
            empty.innerHTML=I('search')+'<b>Aucun résultat</b><p>Aucun article ne correspond à « '+esc(state.search)+' » dans cette catégorie.</p>';
        }else{
            empty.innerHTML=I('box')+'<b>Catégorie vide</b><p>Aucun article disponible dans cette catégorie pour le moment.</p>';
        }
    }else{
        empty.style.display='none';
    }

    // Construit hors du DOM puis insère en une fois (un seul recalcul de mise en page)
    var frag=document.createDocumentFragment();
    list.forEach(function(e,i){
        var c=cat.weapons?cardWeapon(e,i):cardItem(e,i);
        if(keep)c.style.animation='none';
        frag.appendChild(c);
    });
    grid.appendChild(frag);

    document.getElementById('crumb').textContent='Catalogue';
    document.getElementById('catTitle').textContent=cat.name;

    // Retour en haut à chaque changement de catégorie/recherche (pas sur un refresh)
    if(sc)sc.scrollTop=st;

    scheduleTiles();
}
function openCat(id){
    var wasSims=isSims();
    state.cat=id;
    if(isSims()&&!wasSims){state.stab='buy';state.sel=null;}
    renderSidebar();
    renderGrid();
    // Sortie de la vue Sims : on retire l'essayage (tenue réelle) ; caméra adaptée
    if(wasSims&&!isSims()){try{gmod.TryOn(0,0);}catch(e){}}
    syncFocus();
    // Re-demande l'inventaire d'armes à l'ouverture de l'onglet (réponse async)
    var cat=catById(id);
    if(cat&&cat.weapons){try{gmod.RequestWeapons();}catch(e){}}
}

/* ---------- Overlays Lua (tuiles + aperçu) ----------
   Les visuels d'items sont des panels Lua superposés. Pour un scroll naturel:
   - on envoie une fois les positions de BASE des tuiles (relatives au haut du
     canvas scrollable) + le rectangle de clip (#content) via SetTiles
   - à chaque frame de scroll on n'envoie que l'offset (SetScroll), le Lua
     décale et rogne les tuiles -> léger et fluide. */
function collectTiles(){
    if(!state.windowReady||state.closing)return;
    if(state.modal){try{gmod.SetOverlays(false);}catch(e){}return;}

    var sc=document.getElementById('content');
    var vr=sc.getBoundingClientRect();
    var st=Math.round(sc.scrollTop);

    var out={
        clip:{x:Math.round(vr.left),y:Math.round(vr.top),w:Math.round(vr.width),h:Math.round(vr.height)},
        scroll:st,
        tiles:[]
    };

    var zones=sc.querySelectorAll('.tileZone');
    for(var i=0;i<zones.length;i++){
        var z=zones[i],r=z.getBoundingClientRect();
        if(r.width<2||r.height<2)continue;
        out.tiles.push({
            k:z.dataset.k,
            id:parseInt(z.dataset.id||'0',10)||0,
            pid:parseInt(z.dataset.pid||'0',10)||0,
            cls:z.dataset.cls||'',
            // bx/by = position dans le canvas scrollable (indépendante du scroll)
            bx:Math.round(r.left-vr.left),
            by:Math.round(r.top-vr.top+st),
            w:Math.round(r.width),h:Math.round(r.height)
        });
    }

    // Personnage : grand à gauche en vue Sims, colonne de droite sinon
    var pz=document.getElementById(isSims()?'simsZone':'previewZone'),pr=pz.getBoundingClientRect();
    out.preview={x:Math.round(pr.left),y:Math.round(pr.top),w:Math.round(pr.width),h:Math.round(pr.height),
        // coins arrondis du cadre : le Lua rogne le personnage pareil (sinon il déborde dans les coins)
        r:Math.round(parseFloat(getComputedStyle(pz).borderTopLeftRadius)||0)};

    // Onglet « Caisse mystère » : rectangle de la zone centrale (sans ses marges intérieures)
    var ccat=catById(state.cat);
    if(ccat&&ccat.caisses){
        var cs=getComputedStyle(sc);
        var pl=parseFloat(cs.paddingLeft)||0,pt=parseFloat(cs.paddingTop)||0,pr2=parseFloat(cs.paddingRight)||0,pb=parseFloat(cs.paddingBottom)||0;
        out.caisse={x:Math.round(vr.left+pl),y:Math.round(vr.top+pt),w:Math.round(vr.width-pl-pr2),h:Math.round(vr.height-pt-pb)};
    }

    // Overlays visibles AVANT le layout : les tuiles créées tout de suite ont leur fondu
    try{gmod.SetOverlays(true);gmod.SetTiles(JSON.stringify(out));}catch(e){}
}
function scheduleTiles(){
    requestAnimationFrame(function(){requestAnimationFrame(collectTiles);});
}
// Scroll: n'envoie que l'offset, le Lua décale/rogne les tuiles (très léger,
// pas de recréation) -> appel direct à chaque event, fluide frame par frame.
function onScroll(){
    if(state.closing||state.modal)return;
    var sc=document.getElementById('content');
    try{gmod.SetScroll(Math.round(sc.scrollTop));}catch(e){}
}

/* ---------- Modales ---------- */
function openModal(html,cls){
    state.modal=true;
    var mc=document.getElementById('mCard');
    mc.className='mCard'+(cls?' '+cls:'');
    mc.innerHTML=html;
    document.getElementById('modal').classList.add('open');
    try{gmod.SetOverlays(false);}catch(e){}
}
// Aperçu d'une kill card en grand. L'image est rendue EN LUA (par-dessus le HTML):
// le même chargement que la tuile, qui met l'image en cache local -> fiable
// (un <img> distant échoue aléatoirement: limitation imgur/referrer en CEF).
// La modale HTML ne sert qu'au fond sombre + fermeture au clic.
function openCardModal(t){
    state.modal=true;
    var mc=document.getElementById('mCard');
    mc.className='mCard cardlua';
    mc.innerHTML='';
    document.getElementById('modal').classList.add('open');
    try{gmod.SetOverlays(false);}catch(e){}
    try{gmod.PreviewCard(t.id);}catch(e){}
}
function closeModal(){
    state.modal=null;
    document.getElementById('modal').classList.remove('open');
    try{gmod.ClosePreviewCard&&gmod.ClosePreviewCard();}catch(e){}
    scheduleTiles();
}
function openBuyModal(t){
    var afford=(DATA.money&&DATA.money.raw||0)>=t.pricePromo;
    var h='<h3>'+esc(t.name)+'</h3>';
    if(afford){
        h+='<p>Confirmer l’achat de cet article pour <b>'+fmtNum(t.pricePromo)+' suncoins</b> ?'+(t.promo>0?' <s style="color:var(--muted2)">'+fmtNum(t.price)+'</s> (-'+t.promo+'%)':'')+'</p>';
        h+='<div class="mRow"><button class="mBtn cancel" onclick="snd();closeModal()">Annuler</button><button class="mBtn ok" onclick="snd();closeModal();gmod.ConfirmBuy('+t.id+')">Acheter</button></div>';
    }else{
        h+='<p>Cet article coûte <b>'+fmtNum(t.pricePromo)+' suncoins</b> et il vous manque <b>'+fmtNum(t.pricePromo-(DATA.money&&DATA.money.raw||0))+'</b>. Rechargez votre solde sur la boutique !</p>';
        h+='<div class="mRow"><button class="mBtn cancel" onclick="snd();closeModal()">Annuler</button><button class="mBtn store" onclick="snd();closeModal();gmod.OpenLink(DATA.storeLink)">Acheter des suncoins</button></div>';
    }
    openModal(h);
}
function openSellModal(t){
    var h='<h3>Vendre « '+esc(t.name)+' »</h3>'
        +'<p>Vous allez vendre cet article pour <b>'+fmtNum(t.sellPrice)+' suncoins</b>. Cette action est définitive.</p>'
        +'<div class="mRow"><button class="mBtn cancel" onclick="snd();closeModal()">Annuler</button><button class="mBtn danger" onclick="snd();closeModal();gmod.ConfirmSell('+t.pid+')">Vendre</button></div>';
    openModal(h);
}
function openOptsModal(t){
    var h='<h3>'+esc(t.name)+'</h3><p>Options de l’article</p><div class="mList">';
    (t.params||[]).forEach(function(p){
        h+='<button class="mItem" onclick="snd();closeModal();gmod.EditParam('+t.pid+','+p.paramId+')">'+I('pen')+esc(p.name)+'</button>';
    });
    (t.extras||[]).forEach(function(name){
        h+='<button class="mItem" onclick="snd();closeModal();gmod.ExtraOption('+t.pid+',\''+esc(name).replace(/'/g,"\\'")+'\')">'+I('sparkle')+esc(name)+'</button>';
    });
    if(t.sellPrice>0){
        h+='<button class="mItem danger" id="optSell">'+I('trash')+'Vendre pour '+fmtNum(t.sellPrice)+' suncoins</button>';
    }
    h+='</div><div class="mRow"><button class="mBtn cancel" onclick="snd();closeModal()">Fermer</button></div>';
    openModal(h);
    var s=document.getElementById('optSell');
    if(s)s.onclick=function(){snd();openSellModal(t);};
}

/* ---------- Ouverture / fermeture ----------
   La page n'est jamais rechargée : le Lua cache le menu à la fermeture et
   appelle AShopShow() à la réouverture (animation d'entrée rejouée). */
function onShown(){
    if(state.windowReady||!state.shown||state.closing)return;
    state.windowReady=true;
    collectTiles();
}
window.AShopShow=function(){
    clearTimeout(state._showT);clearTimeout(state._closeT);
    state.closing=false;state.shown=true;state.windowReady=false;
    if(state.modal)closeModal();
    // Chaque ouverture repart sans essayage (le Lua remet aussi la tenue réelle)
    if(state.sel){state.sel=null;if(isSims())renderGrid(true);}
    syncFocus();
    document.body.className='open';
    // Les overlays Lua ne sont positionnés qu'une fois l'animation d'entrée
    // terminée (sinon getBoundingClientRect mesure en plein scale)
    state._showT=setTimeout(onShown,600); // garde-fou si animationend ne tire pas
};
function requestClose(){
    if(state.closing)return;
    state.closing=true;state.windowReady=false;
    try{gmod.SetOverlays(false);}catch(e){}
    document.body.className='closing';
    state._closeT=setTimeout(function(){try{gmod.CloseMenu();}catch(e){}},180);
}
window.AShopClose=function(){
    if(state.closing)return;
    state.closing=true;state.windowReady=false;
    clearTimeout(state._showT);
    document.body.className='closing';
};

/* ---------- Mise à jour des données depuis le Lua ---------- */
window.AShopUpdate=function(d){
    if(!d||!d.categories)return;
    DATA=d;
    renderSidebar();
    var keep=true;
    if(!catById(state.cat)){
        state.cat=(DATA.categories[0]||{}).id;
        state.page=0;
        keep=false;
    }
    renderGrid(keep);
};

/* ---------- Sync équipement CIBLÉ (sans rebuild -> pas de clignotement) ----------
   Le Lua n'envoie que la/les carte(s) impactée(s) {pid:equipped}. On met à jour DATA
   et on re-rend UNIQUEMENT ces cartes en place (même position/taille -> l'overlay Lua
   reste accroché, aucun SetTiles, aucun model recréé). */
function rerenderOwnedCard(pid){
    var zone=document.querySelector('.tileZone[data-pid="'+pid+'"]');
    if(!zone)return;
    var card=zone.closest('.card');
    if(!card||!card.parentNode)return;

    var e=null;
    for(var i=0;i<(DATA.owned||[]).length;i++){
        if(String(DATA.owned[i].pid)===String(pid)){ e={kind:'owned',it:DATA.owned[i]}; break; }
    }
    if(!e)return;

    var idx=Array.prototype.indexOf.call(card.parentNode.children, card);
    var nc=isSims()?cardSims(e, idx):cardItem(e, idx);
    nc.style.animation='none'; // pas de fondu d'apparition -> pas de flash
    card.parentNode.replaceChild(nc, card);
}
window.AShopSyncEquip=function(map){
    if(isSims())setTimeout(renderBuy,0); // bouton Équiper/Déséquiper sous le personnage
    if(!map)return;
    for(var pid in map){
        var eq=!!map[pid];
        for(var i=0;i<(DATA.owned||[]).length;i++){
            if(String(DATA.owned[i].pid)===String(pid)) DATA.owned[i].equipped=eq;
        }
        rerenderOwnedCard(pid);
    }
};

/* ---------- Sync armes permanentes (ciblé, pas de rebuild) ---------- */
function rerenderWeaponCard(cls){
    var zone=document.querySelector('.tileZone[data-cls="'+cls+'"]');
    if(!zone)return;
    var card=zone.closest('.card');
    if(!card||!card.parentNode)return;

    var t=null;
    for(var i=0;i<(DATA.weapons||[]).length;i++){ if(DATA.weapons[i].class===cls){ t=DATA.weapons[i]; break; } }
    if(!t)return;

    var idx=Array.prototype.indexOf.call(card.parentNode.children, card);
    var nc=cardWeapon(t, idx);
    nc.style.animation='none';
    card.parentNode.replaceChild(nc, card);
}
window.AShopSyncWeapons=function(d){
    if(!d)return;
    var oldCount=(DATA.weapons||[]).length;
    DATA.weapons=d.weapons||[];
    DATA.weaponsLoaded=true;

    var cat=catById(state.cat);
    if(!cat||!cat.weapons)return; // pas sur l'onglet armes: données à jour, rien à rendre

    // Liste changée (arme ajoutée/retirée) -> rebuild; sinon maj en place des boutons
    if(DATA.weapons.length!==oldCount){ renderGrid(); return; }
    DATA.weapons.forEach(function(w){ rerenderWeaponCard(w.class); });
};

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandIco').innerHTML=I('sun');
    document.getElementById('brandName').textContent=(DATA.brand&&DATA.brand.name)||'Sunset EasyRP';
    document.getElementById('brandSub').textContent=(DATA.brand&&DATA.brand.sub)||'Boutique';
    var lg=document.querySelector('#brand .logo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lim.style.display='none';lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('coinIco').innerHTML=I('coins');
    document.getElementById('cartIco').innerHTML=I('cart');
    document.getElementById('searchIco').innerHTML=I('search');
    document.getElementById('closeBtn').innerHTML=I('x');
    document.getElementById('prevIco').innerHTML=I('eye');
    document.getElementById('prevPh').innerHTML=I('user');
    document.getElementById('afkIco').innerHTML=I('moon');
    document.getElementById('afkGo').insertAdjacentHTML('beforeend',I('chevR'));
    // Bandeau Zone AFK : le Lua ferme la boutique puis demande confirmation
    document.getElementById('afkPromo').onclick=function(){
        if(state.closing)return;
        snd();try{gmod.GoAFK();}catch(e){}
    };

    document.getElementById('closeBtn').onclick=function(){snd();requestClose();};
    document.getElementById('coinAdd').onclick=function(){snd();gmod.OpenLink(DATA.storeLink);};
    document.getElementById('storeBtn').onclick=function(){snd();gmod.OpenLink(DATA.storeLink);};
    document.getElementById('dim').onclick=function(){
        if(state.modal){snd();closeModal();return;}
        requestClose();
    };
    document.getElementById('modal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('.mCard'))return;
        snd();closeModal();
    });
    // Scroll naturel: le HTML scrolle nativement, les overlays Lua suivent
    document.getElementById('content').addEventListener('scroll',onScroll);
    // Recherche : on attend une courte pause de frappe avant de reconstruire la grille
    // (sinon chaque lettre reconstruisait toutes les cartes et les visuels Lua)
    var searchT;
    document.getElementById('search').addEventListener('input',function(){
        var v=this.value.toLowerCase();
        clearTimeout(searchT);
        searchT=setTimeout(function(){state.search=v;renderGrid();},140);
    });
    // Filtres Tout / Possédé / À acheter
    [].forEach.call(document.querySelectorAll('.fseg'),function(b){
        b.onclick=function(){
            if(state.filter===b.dataset.f)return;
            snd();
            state.filter=b.dataset.f;
            [].forEach.call(document.querySelectorAll('.fseg'),function(x){x.classList.toggle('on',x===b);});
            renderGrid();
        };
    });
    document.addEventListener('keydown',function(e){
        if(e.keyCode===112||e.keyCode===27){ // F1 / Échap
            e.preventDefault();
            if(state.modal){closeModal();return;}
            requestClose();
        }
    });
    window.addEventListener('resize',scheduleTiles);

    // Fin de l'animation d'entrée -> positionnement des overlays Lua (cf. AShopShow)
    var win=document.getElementById('window');
    win.addEventListener('animationend',function(e){if(e.target===win&&e.animationName==='popIn')onShown();});

    // La page démarre cachée : c'est le Lua qui appelle AShopShow() à l'ouverture
    renderSidebar();
    state.cat=(DATA.categories&&DATA.categories[0]||{}).id;
    renderGrid();
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

--------------------------------------------------------------------------
-- Overlays Lua (visuels d'items, icônes d'armes, aperçu du personnage)
--------------------------------------------------------------------------

-- vFrame.tSpecs = toutes les specs de la catégorie ; vFrame.tTilesBySpec = tuiles
-- RÉELLEMENT créées (seulement celles dans/proches de la zone visible ->
-- virtualisation), enfants du panel de clip vFrame.vClip. Elles vivent aussi
-- longtemps que le menu (réutilisées d'un layout à l'autre, cf. SetTiles).

-- Positionne une tuile selon l'offset de scroll courant et masque celles hors zone.
-- Les tuiles sont enfants du panel de clip (vClip) -> rognées à ses bords.
local function LayoutTile(vFrame, p)
    if not IsValid(p) then return end

    local iScroll = vFrame.scroll or 0
    local iClipH = vFrame.clipH or 0
    local iY = (p.ashopBaseY or 0) - iScroll

    p:SetPos(p.ashopBaseX or 0, iY)

    -- Visible seulement si elle intersecte la zone de contenu (perf: les
    -- panels invisibles ne se dessinent pas -> pas de rendu 3D inutile)
    local bVisible = (vFrame.bOverlaysVisible ~= false)
        and (iY + (p.ashopH or 0) > 0)
        and (iY < iClipH)

    p:SetVisible(bVisible)
end

function SunsetShop:LayoutTiles(vFrame)
    for _, p in pairs(vFrame.tTilesBySpec or {}) do
        LayoutTile(vFrame, p)
    end
end

-- Crée UNE tuile (visuel d'item ou icône d'arme), enfant du panel de clip, avec
-- un léger fondu. Appelée en cascade par SetTiles pour étaler le coût (anti-lag).
-- Badge "ÉQUIPÉE" + liseré orange dessinés EN LUA par-dessus la tuile (le badge
-- HTML serait caché derrière le visuel Lua opaque des items). L'état équipé est
-- vérifié EN DIRECT chaque frame -> il apparaît/disparaît à l'équip/déséquip sans
-- avoir à recréer la tuile.
local clrEquipBadge = Color(255, 122, 72)
local function DrawEquippedBadge(self, w, h)
    local bEq = false

    if self.ashopPid and self.ashopPid > 0 then
        local plyItem = ((LocalPlayer().ashop_data or {}).items or {})[self.ashopPid]
        local item = plyItem and ashop.items[plyItem.item_id]
        bEq = (item and GetEquippedSlot(self.ashopPid, item)) and true or false
    elseif self.ashopWepClass then
        bEq = (SBuy and SBuy.tEquipedWeapons and SBuy.tEquipedWeapons[self.ashopWepClass]) and true or false
    end

    if not bEq then return end

    -- Pastille "ÉQUIPÉE" en haut à gauche (le contour orange est géré par le bord
    -- de la carte HTML, comme pour les armes -> cohérent sur toute la carte)
    surface.SetFont("ashop_12_600")
    local sText = "ÉQUIPÉE"
    local tw, th = surface.GetTextSize(sText)
    local px, py = math.max(6, w * 0.045), math.max(3, h * 0.02)
    local m = math.max(6, w * 0.05)
    local bw, bh = tw + px * 2, th + py * 2

    draw.RoundedBox(math.Round(bh / 2), m, m, bw, bh, clrEquipBadge)
    draw.SimpleText(sText, "ashop_12_600", m + bw / 2, m + bh / 2, color_white, 1, 1)
end

-- Rendu d'une tuile d'article : UNIQUEMENT le modèle 3D (ou l'image / le texte,
-- qui sont des panels enfants). Plus de fond ni d'effet de rareté animé
-- (galaxie, glitch, pixels...) : la tuile est transparente et laisse voir le
-- dégradé de rareté du cadre HTML (.tileZone.rz).
local function PaintTileSimple(self, w, h)
    for _, v in ipairs(self.ModelDrawTable or {}) do
        if IsValid(v) then v:PaintManual() end
    end
end

-- Recadrage des accessoires dans leur tuile. AShop dessine le modèle dans un
-- carré de 60 % de la tuile (rogné par un panneau plus petit que la tuile) avec
-- un cadrage réglé pour l'ancien format : certains objets sortaient coupés net
-- ou décentrés. Ici le panneau 3D couvre toute la tuile et la caméra est
-- replacée pour que TOUT le modèle tienne, centré, en gardant l'angle de vue
-- choisi dans AShop (réglage par article compris).
local function FitTileModels(vTile, w, h)
    for _, pnl in ipairs(vTile.ModelDrawTable or {}) do
        local ent = IsValid(pnl) and pnl.Entity
        if IsValid(ent) and pnl.GetCamPos and pnl.GetLookAt then
            pnl:SetParent(vTile)
            pnl:SetPos(0, 0)
            pnl:SetSize(w, h)

            local mn, mx = ent:GetModelBounds()
            local vCenter = (mn + mx) * 0.5
            local fRadius = (mx - mn):Length() * 0.5

            if fRadius > 0 then
                local vDir = pnl:GetCamPos() - pnl:GetLookAt()
                if vDir:LengthSqr() < 0.01 then vDir = Vector(1, 1, 0.5) end
                vDir:Normalize()

                -- Distance pour que la sphère englobante tienne dans le champ
                -- (marge de 70 % : l'objet ne remplit plus toute la tuile), dans le sens le plus étroit
                local fFov = math.Clamp(pnl:GetFOV() or 30, 10, 80)
                local fHalf = math.rad(fFov / 2) * math.min(1, h / math.max(w, 1))
                local fDist = fRadius / math.sin(math.max(fHalf, 0.05)) * 1.7

                pnl:SetLookAt(vCenter)
                pnl:SetCamPos(vCenter + vDir * fDist)
                pnl.FarZ = math.max(tonumber(pnl.FarZ) or 4096, fDist + fRadius * 4)
            end
        end
    end
end

local function IsWearable(item)
    local ot = item and ashop.object_types[item.object_types]
    return ot and ot.UniqueIdentifier == "Wearables"
end

-- Type d'objet « personnage entier » : ped jouable ou danse
local function BodyKind(item)
    local ot = item and ashop.object_types[item.object_types]
    local s = ot and ot.UniqueIdentifier
    if s == "PlayerModel" then return "ped" end
    if s == "Taunts" then return "danse" end
end

-- Peds et danses : AShop cadre le ped sur la tête (gros plan) et la danse
-- depuis les pieds (on ne voit que les jambes). Ici le personnage entier tient
-- dans la tuile, de trois quarts face, au repos pour le ped.
local function FitBodyTile(vTile, w, h, sKind)
    for _, pnl in ipairs(vTile.ModelDrawTable or {}) do
        local ent = IsValid(pnl) and pnl.Entity
        if IsValid(ent) and pnl.SetCamPos then
            pnl:Dock(NODOCK)
            pnl:SetParent(vTile)
            pnl:SetPos(0, 0)
            pnl:SetSize(w, h)

            if sKind == "ped" then
                local iSeq = ent:LookupSequence("idle_all_01")
                if not iSeq or iSeq < 0 then iSeq = ent:LookupSequence("idle_passive") end
                if iSeq and iSeq >= 0 then ent:ResetSequence(iSeq) end
            end

            local _, mx = ent:GetModelBounds()
            local fH = math.Clamp((mx and mx.z) or 72, 40, 120)
            if fH < 50 then fH = 72 end
            -- Une danse bouge (bras levés, jambes écartées) : plus de marge
            local fMargin = sKind == "danse" and 1.3 or 1.1
            local fHalfH, fHalfW = fH * 0.5 * fMargin, (sKind == "danse" and 34 or 22)

            pnl:SetFOV(30)
            local t = math.tan(math.rad(15))
            local tanV = math.min(0.75 * t, t * h / math.max(w, 1))
            local fDist = math.max(fHalfH / tanV, fHalfW / (tanV * w / math.max(h, 1)))

            -- Le ped regarde +x ; la danse est tournée de 90° (regarde +y)
            local vDir = sKind == "danse" and Vector(0.35, 1, 0.12) or Vector(1, 0.35, 0.12)
            vDir:Normalize()
            local vLook = Vector(0, 0, fH * 0.5)
            pnl:SetLookAt(vLook)
            pnl:SetCamPos(vLook + vDir * fDist)
            pnl.FarZ = math.max(tonumber(pnl.FarZ) or 4096, fDist * 4)
        end
    end
end

local function FitTileByKind(vTile, item, w, h)
    if IsWearable(item) then FitTileModels(vTile, w, h); return end
    local sKind = BodyKind(item)
    if sKind then FitBodyTile(vTile, w, h, sKind) end
end

-- AShop rappelle SetItem sur ses tuiles quand un admin modifie un article ou
-- une rareté (Refresh), ce qui redéfinit leur Paint d'origine -> on le remplace à nouveau
local function RefreshTileSimple(self)
    self:SetItem(self.plyItem, self.itemID, self.drawPrice, self.wasiedOnly)
    self.Paint = PaintTileSimple
    FitTileByKind(self, ashop.items[self.itemID], self:GetWide(), self:GetTall())
end

-- Identité d'une tuile : même article, même taille -> le panel peut être
-- réutilisé tel quel à une autre position (refresh, recherche, filtre...)
local function TileKey(e)
    return string.format("%s|%s|%s|%s|%d|%d", tostring(e.k), tostring(e.id or 0), tostring(e.pid or 0),
        tostring(e.cls or ""), math.Round(tonumber(e.w) or 0), math.Round(tonumber(e.h) or 0))
end

function SunsetShop:SpawnTile(vFrame, e)
    if not IsValid(vFrame) or not IsValid(vFrame.vClip) then return end

    local bx = math.Round(tonumber(e.bx) or 0)
    local by = math.Round(tonumber(e.by) or 0)
    local w = math.Round(tonumber(e.w) or 0)
    local h = math.Round(tonumber(e.h) or 0)
    if w <= 4 or h <= 4 then return end

    local vTile

    if e.k == "item" then
        local iItemID = tonumber(e.id) or 0
        if not ashop.items[iItemID] then return end

        local iPid = tonumber(e.pid) or 0
        local plyItem = iPid > 0 and ((LocalPlayer().ashop_data or {}).items or {})[iPid] or nil

        vTile = vgui.Create("AShop_ShopItem", vFrame.vClip)
        vTile:SetSize(w, h)
        vTile:SetMouseInputEnabled(false)
        vTile:SetKeyboardInputEnabled(false)
        vTile.ashopPid = iPid
        vTile.ashopItemID = iItemID

        -- Certains types d'objets peuvent échouer au rendu: on ne casse pas la grille
        local bOk = pcall(vTile.SetItem, vTile, plyItem, iItemID, false, true)
        if not bOk then
            vTile:Remove()
            return
        end

        vTile.Paint = PaintTileSimple
        vTile.Refresh = RefreshTileSimple
        FitTileByKind(vTile, ashop.items[iItemID], w, h)
    elseif e.k == "wep" then
        local sClass = tostring(e.cls or "")
        local tStored = weapons.Get(sClass)

        vTile = vgui.Create("SpawnIcon", vFrame.vClip)
        vTile:SetSize(w, h)
        -- Skin de l'arme (couteaux CS:GO : un seul modèle, le skin est dans SWEP.SkinIndex)
        vTile:SetModel((tStored and isstring(tStored.WorldModel) and tStored.WorldModel ~= "" and tStored.WorldModel) or "models/weapons/w_rif_ak47.mdl",
            tStored and tonumber(tStored.SkinIndex) or 0)
        vTile:SetMouseInputEnabled(false)
        vTile.ashopWepClass = sClass
    else
        return
    end

    -- Badge "ÉQUIPÉE" + liseré orange par-dessus le modèle (cf. DrawEquippedBadge).
    -- Boutique v2 : la page HTML affiche déjà son propre badge « Équipé » -> pas de doublon.
    if not (IsValid(vFrame.vHTML) and vFrame.vHTML.bV2) then
        vTile.PaintOver = DrawEquippedBadge
    end

    vTile.ashopBaseX = bx
    vTile.ashopBaseY = by
    vTile.ashopH = h
    vTile.ashopKey = e.key or TileKey(e)

    -- Le suivi de cycle de vie est fait par RefreshTileWindow (virtualisation)
    LayoutTile(vFrame, vTile)

    -- Fondu d'apparition doux (seulement si la tuile est dans la zone visible:
    -- les tuiles créées en marge hors-écran apparaissent sans fondu au scroll)
    if vTile:IsVisible() then
        vTile:SetAlpha(0)
        vTile:AlphaTo(255, 0.18, 0)
    end

    return vTile
end

-- VIRTUALISATION: ne crée des panels Lua (modèles 3D, coûteux) que pour les tuiles
-- dans la zone visible + une marge, et retire celles qui s'en éloignent vraiment.
-- Au lieu de créer N tuiles pour toute la catégorie, on en garde ~20 vivantes
-- -> navigation fluide même avec beaucoup d'items.
-- Création au BUDGET DE TEMPS : on crée des tuiles tant qu'on reste sous
-- TILE_BUDGET par frame (au moins une), la suite à la frame suivante. Les
-- tuiles visibles passent avant celles de la marge. (Avant : 6 modèles 3D d'un
-- coup toutes les 20 ms -> pics visibles.)
local TILE_BUDGET = 0.003 -- secondes de création de tuiles max par frame
-- Une tuile dont le modèle n'est pas encore en mémoire (ped jouable, danse : un
-- playermodel complet lu sur le disque) prend bien plus qu'une frame à créer.
-- Enchaînées frame après frame, elles gelaient le jeu à l'ouverture de l'onglet
-- Skins. Après une création lente, on laisse donc respirer le jeu à peu près
-- aussi longtemps avant la suivante : la grille se remplit au fil de l'eau et
-- le menu reste fluide. Les modèles déjà chargés ne sont pas ralentis.
local TILE_SLOW = 0.02       -- au-delà (en s), la création a chargé quelque chose
local TILE_PAUSE_MIN = 0.05
local TILE_PAUSE_MAX = 0.25
local TILE_FIRST_DELAY = 0.06 -- changement d'onglet : la page s'affiche d'abord

function SunsetShop:RefreshTileWindow(vFrame)
    if not IsValid(vFrame) or vFrame.bClosing or not IsValid(vFrame.vClip) then return end

    local tSpecs = vFrame.tSpecs
    if not istable(tSpecs) then return end

    vFrame.tTilesBySpec = vFrame.tTilesBySpec or {}
    local tBySpec = vFrame.tTilesBySpec

    local iScroll = vFrame.scroll or 0
    local iClipH = vFrame.clipH or 0
    local iBuffer = math.max(iClipH * 0.75, 200) -- ~ une demi-page de marge de chaque côté
    local iDrop = iBuffer * 2 -- hystérésis : on ne détruit que bien au-delà de la marge

    local fStart = SysTime()
    local iCreated = 0
    local bMore = false

    local function TrySpawn(i, spec)
        if bMore then return end
        if SysTime() < (vFrame.fTilePause or 0) or (iCreated > 0 and SysTime() - fStart >= TILE_BUDGET) then
            bMore = true
            return
        end
        local fT0 = SysTime()
        local vTile = SunsetShop:SpawnTile(vFrame, spec)
        local fTook = SysTime() - fT0
        if fTook > TILE_SLOW then
            vFrame.fTilePause = SysTime() + math.Clamp(fTook * 1.5, TILE_PAUSE_MIN, TILE_PAUSE_MAX)
        end
        tBySpec[i] = vTile
        iCreated = iCreated + 1
        -- Article qui ne sait pas s'afficher : on ne réessaie pas à chaque scroll
        if not vTile then spec.bFailed = true end
    end

    -- Passe 1 : place/retire les tuiles existantes et crée celles VISIBLES
    for i = 1, #tSpecs do
        local spec = tSpecs[i]
        local iY = spec.by - iScroll
        local iH = spec.h
        local vTile = tBySpec[i]

        if IsValid(vTile) then
            if iY + iH < -iDrop or iY > iClipH + iDrop then
                vTile:Remove()
                tBySpec[i] = nil
            else
                LayoutTile(vFrame, vTile)
            end
        elseif not spec.bFailed and iY + iH > 0 and iY < iClipH then
            TrySpawn(i, spec)
        end
    end

    -- Passe 2 : la marge (pré-création pour un scroll sans trou)
    for i = 1, #tSpecs do
        if bMore then break end
        local spec = tSpecs[i]
        local iY = spec.by - iScroll

        if not spec.bFailed and not IsValid(tBySpec[i]) and iY + spec.h > -iBuffer and iY < iClipH + iBuffer then
            TrySpawn(i, spec)
        end
    end

    -- Budget atteint : la suite à la frame suivante (ou après la pause d'un chargement)
    if bMore then
        timer.Create("SunsetShop_TileWindow", math.max(0, (vFrame.fTilePause or 0) - SysTime()), 1, function()
            local vFrame = SunsetShop.vFrame
            if IsValid(vFrame) then SunsetShop:RefreshTileWindow(vFrame) end
        end)
    end
end

-- Identité de l'aperçu : modèle du joueur + items réellement équipés
local function DisplayerSignature()
    local lp = LocalPlayer()
    local tPids = {}

    for _, tByType in pairs((lp.ashop_data or {}).equipped or {}) do
        for _, tSlots in pairs(tByType or {}) do
            for _, iPid in pairs(tSlots or {}) do
                tPids[#tPids + 1] = tostring(iPid)
            end
        end
    end

    table.sort(tPids)
    return tostring(lp:GetModel()) .. "|" .. table.concat(tPids, ",")
end

-- Rendu de l'aperçu : le personnage SEUL, sans le cadre sombre d'AShop, pour
-- laisser voir le fond « studio » clair de la page (vue Sims) ou la colonne
-- d'aperçu. Même éclairage que le Paint d'AShop_DModelPanel.
local function PaintDisplayerClean(self, w, h)
    if not IsValid(self.Entity) then return end

    local x, y = self:LocalToScreen(0, 0)
    self:LayoutEntity(self.Entity)

    -- Coins arrondis comme le cadre HTML : un POLYGONE arrondi (pas draw.RoundedBox,
    -- dont les coins texturés écriraient aussi leurs pixels transparents) est
    -- écrit dans le stencil sans couleur, puis le personnage n'est dessiné que
    -- dedans. Sinon il déborde dans les coins (bras, arme...).
    local iRadius = self.iClipRadius or 0
    if iRadius > 0 then
        local sKey = w .. "x" .. h .. "r" .. iRadius
        if self.sClipKey ~= sKey then
            self.tClipPoly = ashop.ui.RoundedBox(iRadius, 0, 0, w, h)
            self.sClipKey = sKey
        end
    end
    if iRadius > 0 and self.tClipPoly then
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.OverrideColorWriteEnable(true, false)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawPoly(self.tClipPoly)
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
    end

    -- Rognage à la zone scrollable de la page (le rognage VGUI ne s'applique pas à la 3D)
    local tSc = self.tScissor
    if tSc then
        local sx, sy = math.max(x, x + tSc[1]), math.max(y, y + tSc[2])
        local ex, ey = math.min(x + w, x + tSc[1] + tSc[3]), math.min(y + h, y + tSc[2] + tSc[4])
        if ex <= sx or ey <= sy then
            if iRadius > 0 and self.tClipPoly then render.SetStencilEnable(false) end
            return
        end
        render.SetScissorRect(sx, sy, ex, ey, true)
    end

    local ang = self.aLookAngle or (self.vLookatPos - self.vCamPos):Angle()
    cam.Start3D(self.vCamPos, ang, self.fFOV, x, y, w, h, 5, self.FarZ)
        local fBlend = render.GetBlend()
        local r, g, b = render.GetColorModulation()

        render.SuppressEngineLighting(true)
        render.SetColorModulation(self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255)
        render.SetBlend((self:GetAlpha() / 255) * (self.colColor.a / 255))
        for i = 0, 6 do
            local col = self.DirectionalLight[i]
            if col then render.SetModelLighting(i, col.r / 255, col.g / 255, col.b / 255) end
        end

        self:DrawModel()

        render.SuppressEngineLighting(false)
        render.SetColorModulation(r, g, b)
        render.SetBlend(fBlend)
    cam.End3D()

    if tSc then render.SetScissorRect(0, 0, 0, 0, false) end
    if iRadius > 0 and self.tClipPoly then render.SetStencilEnable(false) end

    self.LastPaint = RealTime()
end

-- Cadrages caméra de la vue Sims (os visé, distance, orientation du personnage) :
-- tête pour chapeaux / visage / lunettes, cou pour les écharpes, de dos pour les sacs
local tFocus = {
    body = { bone = "ValveBiped.Bip01_Spine2", ratio = 1,    yaw = 30 },
    head = { bone = "ValveBiped.Bip01_Head1",  ratio = 0.33, yaw = 35 },
    neck = { bone = "ValveBiped.Bip01_Neck1",  ratio = 0.45, yaw = 35 },
    back = { bone = "ValveBiped.Bip01_Spine2", ratio = 0.85, yaw = 215 },
}

-- Transition douce de la caméra et de la rotation vers le cadrage demandé
local function LayoutDisplayerAnim(self, ent)
    local a = self.tFocusAnim
    if not a then return end

    a.t = math.min(1, a.t + FrameTime() * 2.6)
    local k = a.t * a.t * (3 - 2 * a.t) -- smoothstep

    self.vCamPos = LerpVector(k, a.fromCam, a.toCam)
    self.vLookatPos = LerpVector(k, a.fromLook, a.toLook)
    if IsValid(ent) then ent:SetAngles(Angle(0, Lerp(k, a.fromYaw, a.toYaw), 0)) end

    if a.t >= 1 then self.tFocusAnim = nil end
end

-- Crée l'aperçu du personnage (même séquence d'init que l'ancien skin)
function SunsetShop:EnsureDisplayer(vFrame)
    if IsValid(vFrame.vDisplayer) then return end
    if not IsValid(vFrame.vHTML) then return end

    local vDisplayer = vgui.Create("AShop_DModelPanel", vFrame.vHTML)
    vDisplayer:SetLookAt(Vector())
    vDisplayer:SetModel(LocalPlayer():GetModel())
    vDisplayer:EquipWeapon()
    vDisplayer:DoClick()
    vDisplayer:InitItems()
    vDisplayer:SetFOV(45)
    vDisplayer:BoneFocus("ValveBiped.Bip01_Spine2")
    if IsValid(vDisplayer.Entity) then
        vDisplayer.Entity:SetSequence("idle_passive")
    end
    vDisplayer.LayoutEntity = LayoutDisplayerAnim
    vDisplayer.Paint = PaintDisplayerClean

    vFrame.vDisplayer = vDisplayer
    -- Ce que montre l'aperçu : sert à savoir à la réouverture s'il est à jour
    vFrame.sDisplayerSig = DisplayerSignature()
    vFrame.bDisplayerDirty = false

    -- Cadrage et essayage demandés avant que l'aperçu n'existe (vue Sims)
    self:ApplyFocus(vFrame, false)
    if vFrame.tTry then self:ApplyTryOn(vFrame) end
end

-- Cadre la caméra sur l'emplacement choisi (vFrame.sFocus). Animé, sauf à la
-- création de l'aperçu. Rien à faire si c'est déjà le cadrage en cours.
function SunsetShop:ApplyFocus(vFrame, bAnimate)
    local vDisplayer = vFrame.vDisplayer
    if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) then return end

    local sKey = tFocus[vFrame.sFocus or ""] and vFrame.sFocus or "body"
    if vDisplayer.sFocus == sKey then return end

    local f = tFocus[sKey]
    local ent = vDisplayer.Entity
    local iBone = ent:LookupBone(f.bone) or ent:LookupBone("ValveBiped.Bip01_Spine2")
    if not iBone then return end

    local vLook = ent:GetBonePosition(iBone)
    if not vLook then return end
    local r = ent:GetModelRadius() * f.ratio * 0.75
    local vCam = vLook + Vector(r, r, 5) -- même placement que BoneFocus d'AShop

    -- Plein pied : tout le personnage tient dans la cabine, pieds compris.
    -- Distance calculée d'après la taille réelle du panneau (champ vertical
    -- pris au plus étroit des deux lectures possibles du FOV Source).
    if sKey == "body" then
        local iHead = ent:LookupBone("ValveBiped.Bip01_Head1")
        local vHead = iHead and ent:GetBonePosition(iHead)
        local fTop = (vHead and vHead.z > 30) and (vHead.z + 10) or 74
        local w, h = vDisplayer:GetWide(), vDisplayer:GetTall()
        if w < 8 or h < 8 then w, h = 3, 4 end
        local t = math.tan(math.rad(22.5))
        local tanV = math.min(0.75 * t, t * h / w)
        local fDist = math.max((fTop * 0.56) / tanV, 26 / (tanV * w / h))
        vLook = Vector(0, 0, fTop * 0.5)
        vCam = vLook + Vector(1, 1, 0.12):GetNormalized() * fDist
        vDisplayer.sBodySize = w .. "x" .. h
        vDisplayer.FarZ = math.max(tonumber(vDisplayer.FarZ) or 4096, fDist * 4)
    end

    vDisplayer.sFocus = sKey
    vDisplayer:SetFOV(45)

    local fYaw = ent:GetAngles().yaw
    local fToYaw = fYaw + math.NormalizeAngle(f.yaw - fYaw) -- par le plus court chemin

    if bAnimate then
        vDisplayer.tFocusAnim = { t = 0, fromCam = vDisplayer.vCamPos, toCam = vCam,
            fromLook = vDisplayer.vLookatPos, toLook = vLook, fromYaw = fYaw, toYaw = fToYaw }
    else
        vDisplayer.tFocusAnim = nil
        vDisplayer:SetCamPos(vCam)
        vDisplayer:SetLookAt(vLook)
        ent:SetAngles(Angle(0, f.yaw, 0))
    end
end

-- L'item est-il équipé sur l'entité d'aperçu ? (table possiblement vide = équipé "type")
local function GetDisplayerTypeState(vDisplayer, item)
    if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) then return nil end
    return (((vDisplayer.Entity.ashop_data or {}).equipped or {})[item.object_types] or {})[item.sub_types or 0]
end

local function IsPidOnDisplayer(vDisplayer, item, iPid)
    local t = GetDisplayerTypeState(vDisplayer, item)
    if not istable(t) then return false end

    for _, v in pairs(t) do
        if v == iPid then return true end
    end

    return false
end

-- Miroir équipement sur l'aperçu (copie du comportement de l'ancien skin)
local function MirrorDisplayerEquip(vDisplayer, item, iPid, bWasEquipped)
    if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) or not vDisplayer.Entity.ashop_data then return end

    local tTbl, iCount = vDisplayer.Entity:AShop_SlotStateGet(item.object_types, item.sub_types)
    if not tTbl or iCount > 1 then return end

    local bOnModel = false
    for _, v in pairs(tTbl) do
        if v == iPid then bOnModel = true break end
    end

    -- Déséquipé en vrai mais encore sur le model (ou l'inverse) -> toggle
    if bWasEquipped == bOnModel then
        vDisplayer:EquipItem(iPid)
    end
end

-- Essayage de la vue Sims : l'aperçu repart de la tenue RÉELLE du joueur puis
-- porte l'article essayé (vFrame.tTry = {id, pid}), qui prend la place de ce
-- qui occupe son emplacement. tTry = nil -> tenue réelle seule.
function SunsetShop:ApplyTryOn(vFrame)
    local vDisplayer = vFrame.vDisplayer
    if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) or not vDisplayer.Entity.ashop_data then return end

    -- UnequipAll d'abord : InitItems seul laisserait les objets de l'essai précédent
    ashop.UnequipAll(vDisplayer.Entity)
    vDisplayer:InitItems()

    -- tTry = {id, pid} (TryOn) ou {list = {{id, pid}, ...}} (TryOnList, nouvelle page)
    local t = vFrame.tTry
    local bAny = false
    for _, e in ipairs(t and (t.list or { t }) or {}) do
        local item = istable(e) and ashop.items[e.id]
        -- Type d'objet pas (encore) connu de ce client : AShop planterait dans AShop_ItemEquip
        if item and not ashop.object_types[item.object_types] then
            print(string.format("[SunsetShop] Essayage ignoré : article %s (%s), type d'objet %s inconnu du client",
                tostring(e.id), tostring(item.name), tostring(item.object_types)))
            item = nil
        end
        if item then
            local iPid = tonumber(e.pid) or 0
            local plyItem = iPid > 0 and ((LocalPlayer().ashop_data or {}).items or {})[iPid]
            local bOk, sErr = pcall(function()
                if plyItem then
                    -- Objet possédé : déjà porté pour de vrai -> rien à faire (sinon on l'enlèverait)
                    if not IsPidOnDisplayer(vDisplayer, item, iPid) then vDisplayer:EquipItem(iPid) end
                else
                    -- Article du catalogue : identifiant d'essai hors plage, jamais confondu
                    -- avec un objet possédé du joueur (EquipItem regarde d'abord l'inventaire)
                    vDisplayer:EquipItem(-1000000 - e.id, nil, e.id)
                end
            end)
            if bOk then
                bAny = true
            else
                print("[SunsetShop] Essayage de l'article " .. tostring(e.id) .. " impossible : " .. tostring(sErr))
            end
        end
    end

    vFrame.bDisplayerDirty = bAny
    vFrame.sDisplayerSig = DisplayerSignature()
end

-- Après un équipement réel (confirmé par le serveur) : l'aperçu reprend la
-- tenue réelle (+ l'essai en cours). Regroupé : un équip peut en retirer un autre.
function SunsetShop:QueueDisplayerResync()
    timer.Create("SunsetShop_Resync", 0.1, 1, function()
        local vFrame = SunsetShop.vFrame
        if SunsetShop:IsOpen() and IsValid(vFrame.vDisplayer) then
            SunsetShop:ApplyTryOn(vFrame)
        end
    end)
end

--------------------------------------------------------------------------
-- Aperçu kill card en grand (rendu Lua par-dessus le HTML)
--------------------------------------------------------------------------

function SunsetShop:CloseCardPopup()
    -- La carte est stockée sur la FRAME (vFrame.vCardPopup), pas sur SunsetShop
    local vFrame = self.vFrame
    if IsValid(vFrame) and IsValid(vFrame.vCardPopup) then
        vFrame.vCardPopup:Remove()
        vFrame.vCardPopup = nil
    end
end

-- Affiche l'image complète d'une kill card. Rendue en LUA (même chargement que la
-- tuile -> image en cache local, fiable) ; un <img> distant échoue aléatoirement.
-- Le fond sombre + la fermeture au clic viennent de la modale HTML.
function SunsetShop:OpenCardPopup(iItemID)
    local vFrame = self.vFrame
    if not IsValid(vFrame) or not IsValid(vFrame.vHTML) then return end

    local item = ashop.items[tonumber(iItemID) or 0]
    if not item then return end

    local sLink = (item.metadata or {})[1]
    if not isstring(sLink) then return end

    self:CloseCardPopup()

    -- Carte centrée, enfant du DHTML (donc au-dessus du HTML). Souris désactivée:
    -- un clic dessus passe au fond HTML -> ferme la modale (effet lightbox).
    local vCard = vgui.Create("DPanel", vFrame.vHTML)
    vCard:SetMouseInputEnabled(false)
    vFrame.vCardPopup = vCard

    local iNameH = 38
    local function fit(iMW, iMH)
        if not iMW or iMW <= 0 or not iMH or iMH <= 0 then return end
        local cw = math.min(ScrW() * 0.55, 1000)
        local ch = cw * (iMH / iMW)
        local iMaxH = ScrH() * 0.72 - iNameH
        if ch > iMaxH then ch = iMaxH; cw = ch * (iMW / iMH) end
        vCard:SetSize(math.Round(cw), math.Round(ch + iNameH))
        vCard:Center()
    end

    fit(1000, 380) -- ratio bannière par défaut, ré-ajusté à l'image au chargement

    local mat
    function vCard:Paint(w, h)
        local iImgH = h - iNameH
        local m = isfunction(mat) and mat() or mat

        if not m or (m.IsError and m:IsError()) then
            draw.RoundedBox(10, 0, 0, w, iImgH, Color(20, 24, 45))
            draw.SimpleText("Chargement de l'aperçu…", "ashop_16", w / 2, iImgH / 2, Color(154, 160, 195), 1, 1)
        else
            draw.RoundedBox(12, -2, -2, w + 4, iImgH + 4, Color(255, 255, 255, 30))
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(m)
            surface.DrawTexturedRect(0, 0, w, iImgH)
        end

        draw.SimpleText(item.name or "", "ashop_18", w / 2, iImgH + iNameH / 2 + 2, color_white, 1, 1)
    end

    ashop.ui.setMaterialByLink(sLink, nil, function(m)
        if not IsValid(vCard) then return end
        mat = m
        local mm = isfunction(m) and m() or m
        if mm and not (mm.IsError and mm:IsError()) and mm.Width and mm:Width() > 0 then
            fit(mm:Width(), mm:Height())
        end
    end, 'UnlitGeneric')
end

--------------------------------------------------------------------------
-- Caisse mystère (boutique v2) : achat puis ouverture de 1 à 5 caisses d'un
-- coup, et roulette dessinée EN LUA par-dessus la fenêtre HTML (la page donne
-- la place de chaque bande : CaseSpin puis CaseSpinPlace). Le gain reste tiré
-- par le serveur AShop (OnUse de la caisse) : la roulette ne fait que le montrer.
-- Les messages partent UN PAR UN, chacun après la réponse du précédent : AShop
-- ignore un 2e message du même nom reçu moins de 0,15 s après le 1er.
--------------------------------------------------------------------------

local CASE_GAP = 0.2
local CASE_WAIT = 5 -- sans réponse du serveur au bout de 5 s : on continue avec ce qui est arrivé
local CASE_TICK = "ui/buttonrollover.wav"
local CASE_WIN = "garrysmod/content_downloaded.wav"
local matCaseGradD = Material("vgui/gradient-d")
local matCaseGradL = Material("vgui/gradient-l")
local matCaseGradR = Material("vgui/gradient-r")
local clrCaseCard = Color(255, 255, 255, 14)
local clrCaseShade = Color(6, 4, 12)

local function CaseJS(t)
    SunsetShop:PageJS("window.AShopCase && AShopCase(" .. (util.TableToJSON(t) or "{}") .. ");")
end

local function CaseFail(sMsg)
    SunsetShop:CaseSpinClear()
    CaseJS({ etat = "erreur", msg = sMsg })
end

local function CaseWait(run, fDelay, fc)
    timer.Create("SunsetShop_CaseStep", fDelay, 1, function()
        if SunsetShop.tCaseRun == run then fc(run) end
    end)
end

-- Réponse du serveur à chaque caisse ouverte (AShop_CaseOpening, sv_caseopening).
-- L'ancienne fenêtre d'AShop pose aussi son récepteur sur ce message : on garde
-- le sien et on lui passe la main quand la boutique n'attend aucune réponse.
SunsetShop.tCaseRecvs = SunsetShop.tCaseRecvs or {}
local function CaseRecv(iLen, ply)
    local run = SunsetShop.tCaseRun
    if not run or not run.bAwait then
        local f = SunsetShop.fCaseLegacy
        if isfunction(f) then return f(iLen, ply) end
        return
    end

    local iID = net.ReadUInt(ashop.Config.BitsItemID)
    run.bAwait = false
    if ashop.items[iID] then run.tGains[#run.tGains + 1] = iID end
    CaseWait(run, CASE_GAP, function(r) SunsetShop:CaseNextOpen(r) end)
end
SunsetShop.tCaseRecvs[CaseRecv] = true

local function CaseHookNet()
    local fCur = net.Receivers["ashop_caseopening"]
    if fCur == CaseRecv then return end
    if isfunction(fCur) and not SunsetShop.tCaseRecvs[fCur] then SunsetShop.fCaseLegacy = fCur end
    net.Receive("AShop_CaseOpening", CaseRecv)
end

function SunsetShop:CaseOpen(iItemID, iQty)
    iItemID = tonumber(iItemID) or 0
    iQty = math.Clamp(math.floor(tonumber(iQty) or 1), 1, 5)
    if not self:IsOpen() then return end

    local item = ashop.items[iItemID]
    if not IsCaseItem(item) then CaseFail("Cette caisse n’existe plus.") return end
    self:CaseSpinClear()

    local lp = LocalPlayer()
    local tKnown, tPids = {}, {}
    for iPid, plyItem in SortedPairs((lp.ashop_data or {}).items or {}) do
        tKnown[iPid] = true
        if plyItem.item_id == iItemID and #tPids < iQty then tPids[#tPids + 1] = iPid end
    end

    local iBuy = iQty - #tPids
    if iBuy > 0 then
        local sGroup = lp:GetUserGroup()
        local tRank = item.group_restrained and ashop.groupranks[item.group_restrained]
        if tRank and not tRank.ranks[sGroup] then CaseFail(tRank.desc or "Cette caisse est réservée à un autre grade.") return end
        if (item.premium_price or 0) <= 0 then CaseFail("Cette caisse n’est pas en vente.") return end

        local _, _, iPrice = ComputePrices(item, ashop.rankpromo[sGroup] or 0, os.time())
        local iMoney = lp:ashopMoneyGet(true) or 0
        if iPrice * iBuy > iMoney then
            CaseJS({ etat = "argent", besoin = iPrice * iBuy - iMoney })
            return
        end
    end

    local run = { id = iItemID, tPids = tPids, tKnown = tKnown, iBuy = iBuy, iBought = 0, iNext = 0, tGains = {} }
    self.tCaseRun = run

    if iBuy > 0 then
        CaseJS({ etat = "achat" })
        self:CaseNextBuy(run)
    else
        CaseJS({ etat = "ouverture" })
        self:CaseNextOpen(run)
    end
end

-- Achat suivant : la caisse arrive par Ashop_PlayerNewItem (hook plus bas)
function SunsetShop:CaseNextBuy(run)
    if self.tCaseRun ~= run then return end
    if run.iBought >= run.iBuy then
        CaseJS({ etat = "ouverture" })
        return self:CaseNextOpen(run)
    end

    run.bBuying = true
    net.Start("ashop_buy")
        net.WriteUInt(run.id, ashop.Config.BitsItemID)
        net.WriteBool(true)
    net.SendToServer()
    CaseWait(run, CASE_WAIT, function(r) SunsetShop:CaseStall(r) end)
end

hook.Add("Ashop_PlayerNewItem", "SunsetShopDHTML_CaseBuy", function(iPid, plyItem)
    local run = SunsetShop.tCaseRun
    if not run or not run.bBuying or not istable(plyItem) or plyItem.item_id ~= run.id then return end
    iPid = tonumber(iPid) or plyItem.id
    if not iPid or run.tKnown[iPid] then return end

    run.tKnown[iPid] = true
    run.bBuying = false
    run.iBought = run.iBought + 1
    run.tPids[#run.tPids + 1] = iPid
    CaseWait(run, CASE_GAP, function(r) SunsetShop:CaseNextBuy(r) end)
end)

-- Ouverture suivante : le gain revient par AShop_CaseOpening (CaseRecv)
function SunsetShop:CaseNextOpen(run)
    if self.tCaseRun ~= run then return end
    run.bBuying = false

    run.iNext = run.iNext + 1
    local iPid = run.tPids[run.iNext]
    if not iPid then return self:CaseReady(run) end
    -- Caisse disparue entre-temps (ouverte ailleurs) : on passe à la suivante
    if not ((LocalPlayer().ashop_data or {}).items or {})[iPid] then return self:CaseNextOpen(run) end

    CaseHookNet()
    run.bAwait = true
    net.Start("ashop_PlayerEquippedItem")
        net.WriteUInt(iPid, ashop.Config.BitsPlyItemID)
        net.WriteBool(false)
    net.SendToServer()
    CaseWait(run, CASE_WAIT, function(r) SunsetShop:CaseStall(r) end)
end

-- Le serveur ne répond plus : achat refusé (argent, grade...) ou message perdu
function SunsetShop:CaseStall(run)
    if self.tCaseRun ~= run then return end
    if run.bBuying then
        if #run.tPids == 0 then
            CaseFail("L’achat n’a pas abouti. Réessaie dans un instant.")
            return
        end
        CaseJS({ etat = "ouverture" })
        return self:CaseNextOpen(run)
    end
    run.bAwait = false
    self:CaseReady(run)
end

function SunsetShop:CaseReady(run)
    if self.tCaseRun ~= run or run.bPret then return end
    run.bPret = true
    run.bAwait = false
    timer.Remove("SunsetShop_CaseStep")

    if #run.tGains == 0 then
        CaseFail("L’ouverture n’a pas pu se faire. Si une caisse a été payée, elle t’attend dans ton inventaire.")
        return
    end
    CaseJS({ etat = "pret", gains = run.tGains })
end

------------------------------------------------------------------
-- Roulette
------------------------------------------------------------------

local function CaseHex(s, clrDefault)
    local sHex = isstring(s) and s:match("^%s*#(%x%x%x%x%x%x)")
    if not sHex then return clrDefault end
    return Color(tonumber(sHex:sub(1, 2), 16), tonumber(sHex:sub(3, 4), 16), tonumber(sHex:sub(5, 6), 16))
end

-- Mesures d'une bande : marge, hauteur et largeur des cartes, écart
local function CaseMetrics(w, h)
    local iPad = math.max(3, math.Round(h * 0.06))
    local iCh = math.max(10, h - iPad * 2)
    local iCw = math.Round(math.Clamp(iCh * 0.86, 36, math.max(36, w * 0.4)))
    local iGap = math.max(3, math.Round(iCw * 0.06))
    return iPad, iCh, iCw, iGap
end

local function CaseNameFont(h)
    if h >= 150 then return "ashop_14_600" end
    if h >= 95 then return "ashop_12_600" end
end

local function CaseEase(p)
    return 1 - (1 - p) ^ 4
end

-- Nom raccourci pour tenir dans la carte (gardé en cache par bande)
local function CaseShortName(vRow, iID, sFont, iMax)
    local sKey = iID .. "|" .. sFont .. "|" .. iMax
    local s = vRow.tNames[sKey]
    if s then return s end

    local item = ashop.items[iID]
    s = item and tostring(item.name or "") or ""
    surface.SetFont(sFont)
    if surface.GetTextSize(s) > iMax then
        while #s > 1 and surface.GetTextSize(s .. "…") > iMax do
            s = s:gsub("[%z\1-\127\194-\244][\128-\191]*$", "") -- enlève le dernier caractère UTF-8 entier
        end
        s = s .. "…"
    end
    vRow.tNames[sKey] = s
    return s
end

-- Visuel 3D d'un article dans la roulette (même rendu que les tuiles de la grille)
local function CaseModel(vRow, iID, w, h)
    if vRow.tBad[iID] then return end

    local p = vgui.Create("AShop_ShopItem", vRow)
    p:SetSize(w, h)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    if not pcall(p.SetItem, p, nil, iID, false, true) then
        p:Remove()
        vRow.tBad[iID] = true
        return
    end
    p.Paint = PaintTileSimple
    p.Refresh = RefreshTileSimple
    FitTileByKind(p, ashop.items[iID], w, h)

    local tList = vRow.tPool[iID] or {}
    vRow.tPool[iID] = tList
    tList[#tList + 1] = p
    vRow.iModels = vRow.iModels + 1
    return p
end

local function CaseClearModels(vRow)
    for _, tList in pairs(vRow.tPool) do
        for _, p in ipairs(tList) do
            if IsValid(p) then p:Remove() end
        end
    end
    vRow.tPool, vRow.tCard, vRow.iModels = {}, {}, 0
end

local function CasePlaceRow(vRow, r)
    local x, y = math.Round(tonumber(r.x) or 0), math.Round(tonumber(r.y) or 0)
    local w, h = math.Round(tonumber(r.w) or 0), math.Round(tonumber(r.h) or 0)
    if w < 40 or h < 16 then vRow:SetVisible(false) return end

    if vRow:GetTall() ~= h or vRow:GetWide() ~= w then
        CaseClearModels(vRow)
        vRow.tNames = {}
    end
    vRow:SetPos(x, y)
    vRow:SetSize(w, h)
    vRow:SetVisible(true)
end

-- Position de la bande (en pixels) à l'instant présent
local function CaseOffset(vRow, w, iCw, iGap)
    local p = math.Clamp((RealTime() - vRow.fStart) / vRow.fDur, 0, 1)
    local fEnd = vRow.iWin * (iCw + iGap) + iCw / 2 - w / 2 + vRow.fJit * iCw
    return CaseEase(p) * fEnd, p >= 1
end

local function CaseRowThink(vRow)
    local w, h = vRow:GetSize()
    local iPad, iCh, iCw, iGap = CaseMetrics(w, h)
    local iPitch = iCw + iGap
    local s, bFin = CaseOffset(vRow, w, iCw, iGap)
    vRow.fS = s

    if bFin and not vRow.bStop then
        vRow.bStop = true
        vRow.fStopT = RealTime()
    end

    -- Tic à chaque carte qui passe sous le repère (une seule bande : la dernière à s'arrêter)
    if vRow.bTick and not vRow.bStop then
        local iC = math.floor((s + w / 2) / iPitch)
        if iC ~= vRow.iLastC then
            vRow.iLastC = iC
            if RealTime() - (SunsetShop.fCaseTick or 0) > 0.045 then
                SunsetShop.fCaseTick = RealTime()
                surface.PlaySound(CASE_TICK)
            end
        end
    end

    -- Modèles 3D : seulement pour les cartes visibles, repris d'une carte à l'autre
    local sFont = CaseNameFont(h)
    local iModelH = sFont and math.Round(iCh * 0.8) or iCh
    local iFirst = math.max(0, math.floor(s / iPitch))
    local iLast = math.min(#vRow.tStrip - 1, math.floor((s + w) / iPitch))
    local tNew, tUsed, iMade = {}, {}, 0
    local iCap = (math.ceil(w / iPitch) + 2) * 3

    for i = iFirst, iLast do
        local iID = vRow.tStrip[i + 1]
        local p = vRow.tCard[i]
        if not IsValid(p) or p.iCaseItem ~= iID then
            p = nil
            for _, q in ipairs(vRow.tPool[iID] or {}) do
                if IsValid(q) and q.bFree then p = q break end
            end
            if not p and iMade < 2 and vRow.iModels < iCap then
                p = CaseModel(vRow, iID, iCw, iModelH)
                if p then p.iCaseItem = iID; iMade = iMade + 1 end
            end
        end
        if p then
            p.bFree = false
            p:SetPos(math.Round(i * iPitch - s), iPad)
            if not p:IsVisible() then p:SetVisible(true) end
            tNew[i] = p
            tUsed[p] = true
        end
    end

    -- Cartes sorties de la bande : leur modèle retourne dans la réserve
    for _, p in pairs(vRow.tCard) do
        if IsValid(p) and not tUsed[p] then
            p.bFree = true
            p:SetVisible(false)
        end
    end
    vRow.tCard = tNew
end

local function CaseRowPaint(vRow, w, h)
    local iPad, iCh, iCw, iGap = CaseMetrics(w, h)
    local iPitch = iCw + iGap
    local s = vRow.fS or 0
    local sFont = CaseNameFont(h)
    local iBar = math.max(2, math.Round(iCh * 0.035))
    local fWin = vRow.bStop and math.Clamp((RealTime() - vRow.fStopT) / 0.35, 0, 1) or 0

    for i = math.max(0, math.floor(s / iPitch)), math.min(#vRow.tStrip - 1, math.floor((s + w) / iPitch)) do
        local iID = vRow.tStrip[i + 1]
        local tRarity = ashop.items[iID] and GetRarity(ashop.items[iID])
        local clr = tRarity and tRarity.clr or color_white
        local x = math.Round(i * iPitch - s)
        local bWin = i == vRow.iWin

        draw.RoundedBox(6, x, iPad, iCw, iCh, clrCaseCard)
        surface.SetMaterial(matCaseGradD)
        surface.SetDrawColor(clr.r, clr.g, clr.b, 60 + (bWin and 140 * fWin or 0))
        surface.DrawTexturedRect(x, iPad + iCh * (bWin and 0.1 or 0.4), iCw, iCh * (bWin and 0.9 or 0.6))
        surface.SetDrawColor(clr.r, clr.g, clr.b, 255)
        surface.DrawRect(x, iPad + iCh - iBar, iCw, iBar)

        if sFont then
            local iNameH = iCh - math.Round(iCh * 0.8)
            draw.SimpleText(CaseShortName(vRow, iID, sFont, iCw - 8), sFont, x + iCw / 2, iPad + iCh - iBar - iNameH / 2, color_white, 1, 1)
        end
    end
end

local function CaseRowPaintOver(vRow, w, h)
    local iPad, iCh, iCw, iGap = CaseMetrics(w, h)
    local iPitch = iCw + iGap
    local s = vRow.fS or 0

    -- Fin : les autres cartes s'assombrissent, le gain s'entoure de sa couleur
    if vRow.bStop then
        local f = math.Clamp((RealTime() - vRow.fStopT) / 0.35, 0, 1)
        for i = math.max(0, math.floor(s / iPitch)), math.min(#vRow.tStrip - 1, math.floor((s + w) / iPitch)) do
            local x = math.Round(i * iPitch - s)
            if i == vRow.iWin then
                local tRarity = ashop.items[vRow.tStrip[i + 1]] and GetRarity(ashop.items[vRow.tStrip[i + 1]])
                local clr = tRarity and tRarity.clr or color_white
                surface.SetDrawColor(clr.r, clr.g, clr.b, 255 * f)
                for k = 0, 1 do surface.DrawOutlinedRect(x - k, iPad - k, iCw + k * 2, iCh + k * 2) end
            else
                surface.SetDrawColor(clrCaseShade.r, clrCaseShade.g, clrCaseShade.b, 165 * f)
                surface.DrawRect(x, iPad, iCw, iCh)
            end
        end
    end

    -- Bords fondus
    local iFade = math.Round(w * 0.14)
    surface.SetDrawColor(clrCaseShade.r, clrCaseShade.g, clrCaseShade.b, 235)
    surface.SetMaterial(matCaseGradL)
    surface.DrawTexturedRect(0, 0, iFade, h)
    surface.SetMaterial(matCaseGradR)
    surface.DrawTexturedRect(w - iFade, 0, iFade, h)

    -- Repère central
    local clr = vRow.clrAccent
    local cx = math.floor(w / 2)
    surface.SetDrawColor(clr.r, clr.g, clr.b, 50)
    surface.DrawRect(cx - 4, 0, 9, h)
    surface.SetDrawColor(clr.r, clr.g, clr.b, 255)
    surface.DrawRect(cx - 1, 0, 3, h)
end

-- Son du gain : celui de la rareté du plus beau lot (réglé dans AShop), sinon un son du jeu
local function CaseWinSound(run)
    local tRate = {}
    for _, v in ipairs(CaseLots(ashop.items[run.id])) do tRate[v[1]] = (tRate[v[1]] or 0) + v[2] end

    local iBest, fBest = run.tGains[1], math.huge
    for _, iID in ipairs(run.tGains) do
        local f = tRate[iID] or math.huge
        if f < fBest then iBest, fBest = iID, f end
    end

    local item = ashop.items[iBest]
    local rarity = item and ashop.rarity[item.rarity]
    local sSound = rarity and isstring(rarity.notif_unboxsound) and rarity.notif_unboxsound ~= "" and rarity.notif_unboxsound or nil
    if sSound and sSound:find("^https?://") then
        sound.PlayURL(sSound, "", function(st) if IsValid(st) then st:Play() end end)
    else
        surface.PlaySound(sSound or CASE_WIN)
    end
end

-- La page a posé la fenêtre « Bonne chance ! » : on lance les bandes
function SunsetShop:CaseSpin(sJson)
    local run = self.tCaseRun
    local vFrame = self.vFrame
    if not run or not run.bPret or IsValid(run.vSpin) or not IsValid(vFrame) or not IsValid(vFrame.vHTML) then return end

    local t = isstring(sJson) and util.JSONToTable(sJson)
    if not istable(t) or not istable(t.rows) then return end

    local tLots = CaseLots(ashop.items[run.id])
    if #tLots == 0 then
        self:PageJS("window.AShopCaseFin && AShopCaseFin();")
        return
    end

    local fTotal, iRare, fRare = 0, nil, math.huge
    for _, v in ipairs(tLots) do
        fTotal = fTotal + v[2]
        if v[2] < fRare then iRare, fRare = v[1], v[2] end
    end
    local function Pick()
        local r = math.Rand(0, fTotal)
        for _, v in ipairs(tLots) do
            r = r - v[2]
            if r <= 0 then return v[1] end
        end
        return tLots[#tLots][1]
    end

    local bFast = tobool(t.fast)
    local iWin = bFast and 30 or 54
    local clrAccent = CaseHex(t.accent, Color(255, 201, 60))
    local fNow = RealTime()

    local vSpin = vgui.Create("EditablePanel", vFrame.vHTML)
    vSpin:SetPos(0, 0)
    vSpin:SetSize(vFrame.vHTML:GetWide(), vFrame.vHTML:GetTall())
    vSpin:SetMouseInputEnabled(false)
    vSpin:SetKeyboardInputEnabled(false)
    vSpin:MoveToFront()
    function vSpin:Paint() end
    run.vSpin = vSpin
    run.tRows = {}

    local iRows = math.min(#t.rows, #run.tGains)
    for j = 1, iRows do
        local tStrip = {}
        for i = 1, iWin + 14 do tStrip[i] = Pick() end
        local iGain = run.tGains[j]
        tStrip[iWin + 1] = iGain

        -- « Presque » : de temps en temps, le plus rare juste après le gain
        local fJit = math.Rand(-0.36, 0.36)
        if iRare and iRare ~= iGain and math.random() < 0.4 then
            tStrip[iWin + 2] = iRare
            fJit = math.Rand(0.22, 0.42)
        end

        local vRow = vgui.Create("EditablePanel", vSpin)
        vRow:SetMouseInputEnabled(false)
        vRow:SetKeyboardInputEnabled(false)
        vRow.tStrip, vRow.iWin, vRow.fJit = tStrip, iWin, fJit
        vRow.fStart = fNow
        vRow.fDur = (bFast and 2.1 or 6.2) + (j - 1) * (bFast and 0.12 or 0.32)
        vRow.bTick = j == iRows
        vRow.clrAccent = clrAccent
        vRow.tPool, vRow.tCard, vRow.tBad, vRow.tNames, vRow.iModels = {}, {}, {}, {}, 0
        vRow.Think = CaseRowThink
        vRow.Paint = CaseRowPaint
        vRow.PaintOver = CaseRowPaintOver
        CasePlaceRow(vRow, istable(t.rows[j]) and t.rows[j] or {})
        run.tRows[j] = vRow
    end

    function vSpin:Think()
        if run.bSpinFini then return end
        -- À l'heure plutôt qu'à l'état des bandes : une bande cachée ne pense pas
        for _, vRow in ipairs(run.tRows) do
            if IsValid(vRow) and RealTime() - vRow.fStart < vRow.fDur then return end
        end
        run.bSpinFini = true
        CaseWinSound(run)
        SunsetShop:PageJS("window.AShopCaseFin && AShopCaseFin();")
    end
end

-- La fenêtre a bougé (nouveau rendu de la page) : les bandes suivent
function SunsetShop:CaseSpinPlace(sJson)
    local run = self.tCaseRun
    if not run or not IsValid(run.vSpin) then return end

    local t = isstring(sJson) and util.JSONToTable(sJson)
    if not istable(t) or not istable(t.rows) then return end

    for j, vRow in ipairs(run.tRows or {}) do
        if IsValid(vRow) and istable(t.rows[j]) then CasePlaceRow(vRow, t.rows[j]) end
    end
end

-- « Passer l'animation » / Échap : les bandes sautent à la fin
function SunsetShop:CaseSpinSkip()
    local run = self.tCaseRun
    if not run or not IsValid(run.vSpin) then return end

    for _, vRow in ipairs(run.tRows or {}) do
        if IsValid(vRow) then vRow.fStart = RealTime() - vRow.fDur end
    end
end

-- Fin de l'ouverture (fenêtre fermée, menu fermé, nouvelle ouverture)
function SunsetShop:CaseSpinClear()
    local run = self.tCaseRun
    self.tCaseRun = nil
    timer.Remove("SunsetShop_CaseStep")
    if run and IsValid(run.vSpin) then run.vSpin:Remove() end
end

--------------------------------------------------------------------------
-- Menu principal : créé UNE fois (caché), puis montré/caché
--------------------------------------------------------------------------

-- Crée le menu CACHÉ : navigateur, page, bridge JS. Appelé à la première
-- ouverture, ou en avance par PrewarmMenu pour que même le premier F1 soit
-- instantané. Toutes les étapes lourdes (création du navigateur CEF, parsing
-- de la page, polices) ne se font qu'ici.
function SunsetShop:CreateFrame()

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:SetVisible(false)
    vFrame.bOpen = false
    vFrame.bOverlaysVisible = false
    function vFrame:Paint(w, h) end

    -- Fermeture garantie avec la touche d'ouverture (état brut du clavier,
    -- indépendant du focus VGUI/CEF). On attend d'abord le relâchement de la
    -- touche qui vient d'ouvrir le menu.
    local iOpenKey = ashop.Config.OpenKey or KEY_F1
    vFrame.bKeyArmed = false
    function vFrame:Think()
        if input.IsKeyDown(iOpenKey) then
            if self.bKeyArmed then
                self.bKeyArmed = false
                SunsetShop:CloseMenu()
            end
        else
            self.bKeyArmed = true
        end
    end

    -- Destruction réelle (rechargement du fichier, résolution changée, DHTML
    -- supprimé par un autre script) : ce n'est PAS le chemin normal de fermeture
    function vFrame:OnRemove()
        timer.Remove("FixModelBecauseAshopSucks")
        timer.Remove("SunsetShop_RefreshPayload")
        timer.Remove("SunsetShop_TileWindow")
        timer.Remove("SunsetShop_Hide")

        if ashop.menu == self.vHTML or ashop.menu == self then
            ashop.menu = nil
        end

        if self.bOpen and not self.bSilentRemove then
            -- Préviens le serveur que le menu est fermé (sort de inMenus)
            net.Start("ashop_openUI")
            net.SendToServer()
        end

        if SunsetShop.vFrame == self then SunsetShop.vFrame = nil end
    end

    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    -- Taille explicite (et pas Dock) : le menu est créé caché, la mise en page
    -- par Dock n'est pas garantie avant le premier affichage
    vHTML:SetPos(0, 0)
    vHTML:SetSize(ScrW(), ScrH())
    vHTML:SetVisible(false)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- le champ de recherche HTML ne reçoit jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- DHTML supprimé de l'extérieur (ex: ashop.menu:Remove() de l'ancien code
    -- des échanges) : un menu sans page n'a plus de sens, on jette tout
    local fcHTMLOnRemove = vHTML.OnRemove
    function vHTML:OnRemove()
        if fcHTMLOnRemove then fcHTMLOnRemove(self) end
        if IsValid(vFrame) then vFrame:Remove() end
    end

    -- Support de popAskbox / DermaNotify (ils s'appuient sur ashop.menu).
    -- IMPORTANT: ashop.menu = le DHTML, pas la frame. Le DHTML est un popup,
    -- seuls SES enfants se dessinent au-dessus du HTML (un sibling de la
    -- frame serait peint derrière). ashop.menu n'est renseigné que menu OUVERT
    -- (cf. OpenMenu / HideFrame) : caché, AShop doit le considérer fermé.
    vHTML.formAlpha = 0 -- lu par le case opening (fade du fond), animé dans PaintOver

    function vHTML:PushFocus(pnl)
        if not self.form then
            self.blockClicks = vgui.Create("EditablePanel", self)
            self.blockClicks:SetSize(self:GetSize())
            self.blockClicks:SetMouseInputEnabled(true)
            self.blockClicks:SetZPos(10)

            function self.blockClicks:Paint(w, h)
                surface.SetDrawColor(0, 0, 0, 180)
                surface.DrawRect(0, 0, w, h)
            end

            self.form = util.Stack()
        else
            self.form:Top():SetMouseInputEnabled(false)
        end

        self.form:Push(pnl)
        pnl:SetZPos(self.form:Size() + 15)
    end

    function vHTML:PopFocus()
        if not self.form then return end
        self.form:Pop()

        if self.form:Size() == 0 then
            self.form = nil
            if IsValid(self.blockClicks) then self.blockClicks:Remove() end
        else
            self.form:Top():SetMouseInputEnabled(true)
        end
    end

    function vHTML:PaintOver()
        -- Même animation que AShop_Main: 0 -> 1 tant qu'un panel a le focus
        if self.form then
            self.formAlpha = math.min(self.formAlpha + FrameTime(), 1)
        else
            self.formAlpha = 0
        end

        self.notifications = self.notifications or {}
        if not table.IsEmpty(self.notifications) then
            for _, v in ipairs(self.notifications) do
                if IsValid(v) then v:PaintManual() end
            end
        end
    end

    ------------------------------------------------------------------
    -- Bridge JS -> Lua (les callbacks peuvent arriver après fermeture: tout est guardé)
    ------------------------------------------------------------------

    vHTML:AddFunction("gmod", "CloseMenu", function()
        SunsetShop:CloseMenu()
    end)

    vHTML:AddFunction("gmod", "OpenLink", function(sUrl)
        if isstring(sUrl) and sUrl:find("^https?://") then
            gui.OpenURL(sUrl)
        end
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Reroll (sunseteasy_ameliorations) : fiches des rerolls dans la page v2 (état du joueur, demandes, résultat)
    if SunsetAmelio and SunsetAmelio.BrancherPage then SunsetAmelio.BrancherPage(vHTML) end
    -- Caisse Couteaux CS (sunseteasy_caisse_couteaux) : ouverture et sons de la roulette
    if SunsetCouteaux and SunsetCouteaux.BrancherPage then SunsetCouteaux.BrancherPage(vHTML) end

    -- Appelé UNE fois par le JS quand la page est chargée
    vHTML:AddFunction("gmod", "Ready", function()
        if not IsValid(vHTML) then return end
        vHTML.bPageReady = true

        -- La page est prête (AShopUpdate est défini): on repousse les données
        -- si elles ont changé depuis celles injectées à la création (le menu
        -- a pu être préparé en avance, ou la réponse serveur arriver PENDANT
        -- le chargement du CEF, quand AShopUpdate n'existait pas encore).
        PushPayload(vHTML)

        -- Ouverture demandée pendant le chargement : on la joue maintenant
        if SunsetShop:IsOpen() and not vFrame.bClosing then
            vHTML:RequestFocus()
            vHTML:QueueJavascript("window.AShopShow && AShopShow();")
            -- Nouvelle page : panier Steam gardé par le site
            SunsetShop:CartRequest()
        end
    end)

    vHTML:AddFunction("gmod", "RequestData", function()
        PushPayload(vHTML)
    end)

    -- Bandeau "Zone AFK" : on ferme la boutique puis on passe par la même
    -- confirmation que le menu Échap / le PNJ / le F4 (passer AFK supprime les
    -- entités du joueur et le remet citoyen : pas question sur un clic raté).
    -- Délai = le temps que la boutique finisse de disparaître (0.25s).
    vHTML:AddFunction("gmod", "GoAFK", function()
        SunsetShop:CloseMenu()
        timer.Simple(0.3, function()
            if sunsetAFK and isfunction(sunsetAFK.GenerateConfirmMenu) then
                sunsetAFK:GenerateConfirmMenu(
                    "Êtes-vous sûr de vouloir passer en mode AFK ?",
                    "En passant en mode AFK, vous pourriez gagner des\nSuncoins Boutique F1 et de l'argent.",
                    function() RunConsoleCommand("sunsetAFK_goAFK") end
                )
            else
                RunConsoleCommand("sunsetAFK_goAFK")
            end
        end)
    end)

    -- Le JS envoie le layout complet (clip + offset + positions de base des
    -- tuiles + aperçu). Les tuiles sont créées en cascade, enfants du panel de
    -- clip, et suivront ensuite le scroll via SetScroll (léger).
    vHTML:AddFunction("gmod", "SetTiles", function(sJson)
        if not isstring(sJson) then return end

        local t = util.JSONToTable(sJson)
        if not istable(t) then return end

        local vFrame = SunsetShop.vFrame
        if not SunsetShop:IsOpen() or vFrame.bClosing or not IsValid(vFrame.vHTML) then return end

        timer.Remove("SunsetShop_TileWindow")
        local bVisible = vFrame.bOverlaysVisible ~= false

        -- Reroll (sunseteasy_ameliorations) : posé sur la zone centrale, ou caché sur les autres onglets
        if SunsetAmelio and SunsetAmelio.ZoneMenuHTML then
            SunsetAmelio.ZoneMenuHTML(vFrame, t.caisse, bVisible)
        end

        -- Aperçu du personnage (dans la sidebar, jamais scrollé). Pas de zone
        -- d'aperçu dans la page (accueil, inventaire...) ou zone sortie de
        -- l'écran -> l'aperçu est caché, sinon il reste « fantôme » en haut à droite.
        vFrame.bPreviewOn = istable(t.preview)
        if vFrame.bPreviewOn then
            SunsetShop:EnsureDisplayer(vFrame)
            local vDisplayer = vFrame.vDisplayer
            if IsValid(vDisplayer) then
                local px, py = math.Round(tonumber(t.preview.x) or 0), math.Round(tonumber(t.preview.y) or 0)
                vDisplayer:SetPos(px, py)
                vDisplayer:SetSize(math.Round(tonumber(t.preview.w) or 0), math.Round(tonumber(t.preview.h) or 0))
                vDisplayer.iClipRadius = math.Round(tonumber(t.preview.r) or 0)
                -- Rognage à la zone scrollable (#page) quand la cabine en dépasse
                if t.preview.cw then
                    vDisplayer.tScissor = { math.Round((tonumber(t.preview.cx) or 0) - px), math.Round((tonumber(t.preview.cy) or 0) - py),
                        math.Round(tonumber(t.preview.cw) or 0), math.Round(tonumber(t.preview.ch) or 0) }
                else
                    vDisplayer.tScissor = nil
                end
                -- Cadrage plein pied recalculé si la taille de la cabine change
                if vDisplayer.sFocus == "body" and vDisplayer.sBodySize ~= vDisplayer:GetWide() .. "x" .. vDisplayer:GetTall() then
                    vDisplayer.sFocus = nil
                    SunsetShop:ApplyFocus(vFrame, false)
                end
                vDisplayer:SetVisible(bVisible)
            end
        elseif IsValid(vFrame.vDisplayer) then
            vFrame.vDisplayer:SetVisible(false)
        end

        -- Zone de clip = #content. Les tuiles, enfants de ce panel, sont rognées
        -- à ses bords quand elles scrollent au-delà du haut/bas.
        local tClip = t.clip or {}
        vFrame.clipX = math.Round(tonumber(tClip.x) or 0)
        vFrame.clipY = math.Round(tonumber(tClip.y) or 0)
        vFrame.clipW = math.Round(tonumber(tClip.w) or 0)
        vFrame.clipH = math.Round(tonumber(tClip.h) or 0)
        vFrame.scroll = tonumber(t.scroll) or 0

        -- Le panel de clip est créé une fois puis seulement repositionné
        local vClip = vFrame.vClip
        if not IsValid(vClip) then
            vClip = vgui.Create("EditablePanel", vFrame.vHTML)
            vClip:SetMouseInputEnabled(false)
            function vClip:Paint() end
            vFrame.vClip = vClip
        end
        vClip:SetPos(vFrame.clipX, vFrame.clipY)
        vClip:SetSize(vFrame.clipW, vFrame.clipH)

        -- On STOCKE toutes les specs, mais on ne crée que la fenêtre visible (+marge).
        -- -> au lieu de N modèles 3D pour toute la catégorie, ~20 vivants max.
        local tSpecs = {}
        for _, e in ipairs(t.tiles or {}) do
            if e.k == "item" or e.k == "wep" then
                e.bx = math.Round(tonumber(e.bx) or 0)
                e.by = math.Round(tonumber(e.by) or 0)
                e.w = math.Round(tonumber(e.w) or 0)
                e.h = math.Round(tonumber(e.h) or 0)
                e.key = TileKey(e)
                tSpecs[#tSpecs + 1] = e
            end
        end

        -- RÉUTILISATION : les tuiles déjà créées pour le même article (même
        -- taille) sont reprises et juste déplacées au lieu d'être recréées.
        -- Un refresh de données, une recherche ou un filtre ne recréent donc
        -- plus les modèles 3D déjà affichés.
        local tPool = {}
        for _, p in pairs(vFrame.tTilesBySpec or {}) do
            if IsValid(p) then
                local tList = tPool[p.ashopKey]
                if not tList then tList = {}; tPool[p.ashopKey] = tList end
                tList[#tList + 1] = p
            end
        end

        local tBySpec = {}
        for i, e in ipairs(tSpecs) do
            local tList = tPool[e.key]
            local p = tList and table.remove(tList)
            if p then
                p.ashopBaseX, p.ashopBaseY, p.ashopH = e.bx, e.by, e.h
                tBySpec[i] = p
            end
        end

        -- Les tuiles qui ne correspondent plus à rien disparaissent
        for _, tList in pairs(tPool) do
            for _, p in ipairs(tList) do
                if IsValid(p) then p:Remove() end
            end
        end

        vFrame.tSpecs = tSpecs
        vFrame.tTilesBySpec = tBySpec
        -- Les nouvelles tuiles attendent un instant : la page (changement d'onglet) s'affiche avant les modèles
        vFrame.fTilePause = math.max(vFrame.fTilePause or 0, SysTime() + TILE_FIRST_DELAY)

        SunsetShop:RefreshTileWindow(vFrame)
    end)

    -- Le JS n'envoie que l'offset de scroll en continu: le Lua décale les tuiles,
    -- crée celles qui entrent dans la fenêtre et retire celles qui en sortent.
    vHTML:AddFunction("gmod", "SetScroll", function(iScroll)
        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) or vFrame.bClosing then return end

        vFrame.scroll = tonumber(iScroll) or 0
        SunsetShop:RefreshTileWindow(vFrame)
    end)

    -- Re-demande l'inventaire d'armes permanentes (clic sur l'onglet Armes)
    vHTML:AddFunction("gmod", "RequestWeapons", function()
        if not SBuy then return end

        net.Start("SBuy:StoreActions")
            net.WriteUInt(2, 8)
            net.WriteUInt(0, 12)
        net.SendToServer()
    end)

    -- Cache/montre les overlays (le HTML ouvre une modale par-dessus)
    vHTML:AddFunction("gmod", "SetOverlays", function(bVisible)
        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        vFrame.bOverlaysVisible = tobool(bVisible)

        if IsValid(vFrame.vDisplayer) then
            vFrame.vDisplayer:SetVisible(vFrame.bOverlaysVisible and vFrame.bPreviewOn ~= false)
        end

        -- Reroll : caché sous une fenêtre (popup) du menu, remontré par le SetTiles qui suit
        if SunsetAmelio and SunsetAmelio.VisibiliteMenuHTML then
            SunsetAmelio.VisibiliteMenuHTML(vFrame, vFrame.bOverlaysVisible)
        end

        -- Re-applique la visibilité par tuile (dépend aussi du scroll)
        SunsetShop:LayoutTiles(vFrame)
    end)

    -- Clic sur le visuel d'une carte: aperçu de l'item sur le personnage
    -- (même logique que l'ancien skin: reset sur l'état réel puis équipe l'aperçu)
    vHTML:AddFunction("gmod", "PreviewItem", function(iItemID)
        iItemID = tonumber(iItemID) or 0
        local item = ashop.items[iItemID]
        if not item then return end

        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        SunsetShop:EnsureDisplayer(vFrame)
        local vDisplayer = vFrame.vDisplayer
        if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) then return end
        vFrame.bDisplayerDirty = true -- l'aperçu montre un essai, plus le joueur réel

        local bModelEquipped = GetDisplayerTypeState(vDisplayer, item)
        vDisplayer:InitItems()

        if not bModelEquipped then
            vDisplayer:EquipItem(iItemID)
        end
    end)

    -- Vue Sims : essaie un article sur le personnage (iItemID = 0 -> tenue réelle).
    -- Mémorisé : si l'aperçu n'existe pas encore, il l'appliquera à sa création.
    vHTML:AddFunction("gmod", "TryOn", function(iItemID, iPid)
        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        iItemID, iPid = tonumber(iItemID) or 0, tonumber(iPid) or 0
        vFrame.tTry = ashop.items[iItemID] and { id = iItemID, pid = iPid } or nil
        SunsetShop:ApplyTryOn(vFrame)
    end)

    -- Nouvelle page : essaie PLUSIEURS articles à la fois.
    -- sJson = '[{"id":n,"pid":n},...]' ; liste vide -> tenue réelle (comme TryOn(0, 0))
    vHTML:AddFunction("gmod", "TryOnList", function(sJson)
        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end
        if not isstring(sJson) or #sJson > 4096 then return end

        local bOk, tIn = pcall(util.JSONToTable, sJson)
        if not bOk or not istable(tIn) then tIn = {} end

        local tList, tSeen = {}, {}
        for _, e in ipairs(tIn) do
            if #tList >= 12 then break end
            if istable(e) then
                local iID = math.floor(tonumber(e.id) or 0)
                local iPid = math.floor(tonumber(e.pid) or 0)
                if iPid < 0 then iPid = 0 end
                if iID > 0 and ashop.items[iID] and not tSeen[iID .. ":" .. iPid] then
                    tSeen[iID .. ":" .. iPid] = true
                    tList[#tList + 1] = { id = iID, pid = iPid }
                end
            end
        end

        vFrame.tTry = #tList > 0 and { list = tList } or nil
        SunsetShop:ApplyTryOn(vFrame)
    end)

    -- Nouvelle page : panier Steam (copie gardée par le site, table boutique_paniers).
    -- sJson = '{"panier":{"<idProduit>":qte,...},"duree":"mois"|"an"|"","appoint":id|null}'
    vHTML:AddFunction("gmod", "CartSet", function(sJson)
        SunsetShop:CartSet(sJson)
    end)

    -- Bouton « Tester » d'une arme / voiture (id produit du site)
    vHTML:AddFunction("gmod", "TestProduct", function(iID)
        SunsetShop:TestProduct(iID)
    end)

    -- Données publiques du site : "cat" (catalogue live) ou "avis" (+ id produit)
    vHTML:AddFunction("gmod", "FetchWeb", function(sKind, iID)
        if isstring(sKind) then SunsetShop:FetchWeb(sKind, iID) end
    end)

    -- Vue Sims : cadre la caméra sur l'emplacement (tête, cou, dos...) et tourne
    -- le personnage pour qu'on voie tout de suite l'article (de dos pour les sacs)
    vHTML:AddFunction("gmod", "FocusSlot", function(sFocus)
        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        vFrame.sFocus = isstring(sFocus) and sFocus or "body"
        SunsetShop:ApplyFocus(vFrame, true)
    end)

    -- Aperçu d'une kill card en grand (rendu Lua par-dessus le HTML)
    vHTML:AddFunction("gmod", "PreviewCard", function(iItemID)
        SunsetShop:OpenCardPopup(iItemID)
    end)

    vHTML:AddFunction("gmod", "ClosePreviewCard", function()
        SunsetShop:CloseCardPopup()
    end)

    -- Équipe/déséquipe un item possédé
    vHTML:AddFunction("gmod", "EquipToggle", function(iPid)
        iPid = tonumber(iPid) or 0

        local lp = LocalPlayer()
        local plyItem = ((lp.ashop_data or {}).items or {})[iPid]
        if not plyItem then return end

        local item = ashop.items[plyItem.item_id]
        if not item then return end

        local vFrame = SunsetShop.vFrame
        local vDisplayer = IsValid(vFrame) and vFrame.vDisplayer or nil
        -- Le miroir sur l'aperçu n'est pas garanti (slots multiples) : il sera
        -- reconstruit à la prochaine ouverture
        if IsValid(vFrame) then vFrame.bDisplayerDirty = true end

        local tSlots, iCount = lp:AShop_SlotStateGet(item.object_types, item.sub_types)
        if not tSlots then return end

        local bEquipped, iSlot = false, nil
        for k, v in pairs(tSlots) do
            if v == iPid then
                bEquipped = true
                iSlot = k
                break
            end
        end

        if bEquipped then
            net.Start("ashop_PlayerEquippedItem")
                net.WriteUInt(iPid, ashop.Config.BitsPlyItemID)
                net.WriteBool(true)
                net.WriteUInt(iSlot, math.ceil(math.log(iCount, 2)))
            net.SendToServer()

            -- Vue Sims : un objet qu'on retire ne doit pas rester « essayé » sur le personnage
            if IsValid(vFrame) and vFrame.tTry then
                if vFrame.tTry.list then
                    for i = #vFrame.tTry.list, 1, -1 do
                        if vFrame.tTry.list[i].pid == iPid then table.remove(vFrame.tTry.list, i) end
                    end
                    if #vFrame.tTry.list == 0 then vFrame.tTry = nil end
                elseif vFrame.tTry.pid == iPid then
                    vFrame.tTry = nil
                end
            end
            MirrorDisplayerEquip(vDisplayer, item, iPid, true)
        else
            if item.group_restrained and ashop.groupranks[item.group_restrained]
                and not ashop.groupranks[item.group_restrained].ranks[lp:GetUserGroup()] then
                ashop.DermaNotify(ashop.L("WrongEquipRank"), NOTIFY_ERROR, 5)
                return
            end

            net.Start("ashop_PlayerEquippedItem")
                net.WriteUInt(iPid, ashop.Config.BitsPlyItemID)
                net.WriteBool(false)
            net.SendToServer()

            MirrorDisplayerEquip(vDisplayer, item, iPid, false)
        end

        -- Répare l'aperçu si le serveur change le modèle du joueur (peds, etc.)
        timer.Create("FixModelBecauseAshopSucks", 0.01, 100, function()
            local vFrame = SunsetShop.vFrame
            local vDisplayer = IsValid(vFrame) and vFrame.vDisplayer or nil

            if IsValid(vDisplayer) and IsValid(vDisplayer.Entity) and vDisplayer.Entity:GetModel() ~= LocalPlayer():GetModel() then
                vDisplayer:SetLookAt(Vector())
                vDisplayer:SetModel(LocalPlayer():GetModel())
                vDisplayer:EquipWeapon()
                vDisplayer:DoClick()
                vDisplayer:InitItems()
                vDisplayer:SetFOV(45)
                vDisplayer:BoneFocus("ValveBiped.Bip01_Spine2")
                vDisplayer.Entity:SetSequence("idle_passive")
                -- BoneFocus a remis le cadrage d'AShop : on réapplique le nôtre
                vDisplayer.sFocus = nil
                SunsetShop:ApplyFocus(vFrame, false)
            end
        end)

        -- Pas de QueueRefresh ici: les hooks ashop_equip/unequip déclenchent une
        -- mise à jour CIBLÉE de la/des carte(s) (QueueEquipUpdate) -> pas de
        -- reconstruction de la grille, donc pas de clignotement.
    end)

    -- Achat (confirmé côté HTML, re-vérifié ici, autoritaire côté serveur)
    vHTML:AddFunction("gmod", "ConfirmBuy", function(iItemID)
        iItemID = tonumber(iItemID) or 0
        local item = ashop.items[iItemID]
        if not item then return end

        local lp = LocalPlayer()
        local iMult = (1 - (ashop.rankpromo[lp:GetUserGroup()] or 0) / 100)

        if not lp:ashopMoneyAfford((item.premium_price or 0) * iMult, true) then
            gui.OpenURL(ashop.Config.StoreLink)
            return
        end

        net.Start("ashop_buy")
            net.WriteUInt(iItemID, ashop.Config.BitsItemID)
            net.WriteBool(true)
        net.SendToServer()

        -- Caisse achetée : elle s'ouvrira dès que le serveur l'aura livrée
        local ot = ashop.object_types[item.object_types]
        if ot and ot.UniqueIdentifier == "CaseOpening" then
            SunsetShop.tPendingCase = { id = iItemID, t = CurTime() }
        end

        SunsetShop:QueueRefresh()
    end)

    -- Ouvre directement une caisse possédée (bouton « Ouvrir » sous le personnage)
    vHTML:AddFunction("gmod", "OpenCase", function(iPid)
        SunsetShop:OpenCase(tonumber(iPid) or 0)
    end)

    -- Montre le contenu d'une caisse, achetée ou non (bouton « Contenu »)
    vHTML:AddFunction("gmod", "InspectCase", function(iItemID, iPid)
        if not SunsetShop:IsOpen() or not isfunction(ashop.InspectCaseNow) then return end
        local plyItem = ((LocalPlayer().ashop_data or {}).items or {})[tonumber(iPid) or 0]
        ashop.InspectCaseNow(tonumber(iItemID) or 0, plyItem)
    end)

    -- Caisse mystère : achat + ouverture (1 à 5), puis roulette Lua posée sur la page
    vHTML:AddFunction("gmod", "CaseOpen", function(iItemID, iQty)
        SunsetShop:CaseOpen(iItemID, iQty)
    end)

    vHTML:AddFunction("gmod", "CaseSpin", function(sJson)
        SunsetShop:CaseSpin(sJson)
    end)

    vHTML:AddFunction("gmod", "CaseSpinPlace", function(sJson)
        SunsetShop:CaseSpinPlace(sJson)
    end)

    vHTML:AddFunction("gmod", "CaseSpinSkip", function()
        SunsetShop:CaseSpinSkip()
    end)

    vHTML:AddFunction("gmod", "CaseSpinClear", function()
        SunsetShop:CaseSpinClear()
    end)

    -- Vente d'un item possédé (confirmée côté HTML)
    vHTML:AddFunction("gmod", "ConfirmSell", function(iPid)
        iPid = tonumber(iPid) or 0

        local plyItem = ((LocalPlayer().ashop_data or {}).items or {})[iPid]
        if not plyItem then return end
        if not (ashop.Config.SellPrice and ashop.Config.SellPrice > 0 and ashop.Config.SellPrice <= 1) then return end

        net.Start("ashop_SellOwnItem")
            net.WriteUInt(iPid, ashop.Config.BitsPlyItemID)
        net.SendToServer()

        SunsetShop:QueueRefresh()
    end)

    -- Édition d'un paramètre d'item (texte du titre, couleur...) via l'aperçu
    vHTML:AddFunction("gmod", "EditParam", function(iPid, iParamID)
        iPid, iParamID = tonumber(iPid) or 0, tonumber(iParamID) or 0

        local lp = LocalPlayer()
        local plyItem = ((lp.ashop_data or {}).items or {})[iPid]
        if not plyItem then return end

        local item = ashop.items[plyItem.item_id]
        if not item then return end

        local objectType = ashop.object_types[item.object_types]
        local tParam = objectType and (objectType.ItemParameters or {})[iParamID]
        if not tParam or not tParam.userEditable then return end

        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        SunsetShop:EnsureDisplayer(vFrame)
        local vDisplayer = vFrame.vDisplayer
        if not IsValid(vDisplayer) or not IsValid(vDisplayer.Entity) then return end
        vFrame.bDisplayerDirty = true

        -- L'item doit être enregistré/équipé sur l'entité d'aperçu pour que
        -- CreateUserEntry puisse mettre à jour ses metadata en live
        if not IsPidOnDisplayer(vDisplayer, item, iPid) then
            vDisplayer:EquipItem(iPid)
        end

        vDisplayer:CreateUserEntry(plyItem, tParam, iParamID)

        local vBonus = vDisplayer.bonusPanel
        if IsValid(vBonus) then
            function vBonus:OnRemove()
                if IsValid(vDisplayer) then
                    vDisplayer:InitItems()
                end
            end
        end
    end)

    -- Options spéciales déclarées par les types d'objets (ExtraMenuOptions)
    vHTML:AddFunction("gmod", "ExtraOption", function(iPid, sOption)
        iPid = tonumber(iPid) or 0
        if not isstring(sOption) then return end

        local lp = LocalPlayer()
        local plyItem = ((lp.ashop_data or {}).items or {})[iPid]
        if not plyItem then return end

        local item = ashop.items[plyItem.item_id]
        if not item then return end

        local objectType = ashop.object_types[item.object_types]
        local fcOption = objectType and (objectType.ExtraMenuOptions or {})[sOption]
        if not isfunction(fcOption) then return end

        local vFrame = SunsetShop.vFrame
        if not IsValid(vFrame) then return end

        SunsetShop:EnsureDisplayer(vFrame)
        vFrame.bDisplayerDirty = true

        -- Même forme d'item que l'ancien skin (catalogue + infos de possession)
        local tItem = table.Copy(item)
        tItem.id = plyItem.item_id
        tItem.iPlayerItemId = iPid
        tItem.tPlayerItem = plyItem
        tItem.bOwned = true

        local vTile
        for _, p in pairs(vFrame.tTilesBySpec or {}) do
            if IsValid(p) and p.ashopPid == iPid then
                vTile = p
                break
            end
        end

        -- plyItem en 1er argument comme l'ancien menu (cl_shopdisplayer):
        -- le case opening en a besoin pour afficher le bouton d'ouverture
        fcOption(plyItem, tItem, vFrame.vDisplayer, vTile or vFrame.vDisplayer)
    end)

    -- Équipe/déséquipe une arme permanente (opti_sunset_f1menu, cooldown serveur 1s)
    vHTML:AddFunction("gmod", "WeaponAction", function(sClass)
        if not SBuy then return end
        if not isstring(sClass) or sClass == "" then return end

        net.Start("SBuy:WeaponAction")
            net.WriteString(sClass)
        net.SendToServer()
    end)

    ------------------------------------------------------------------
    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    ------------------------------------------------------------------

    local sJson = BuildPayloadJson()
    vHTML.sLastPayload = sJson

    -- Nouvelle page (addon sunseteasy_boutique_ingame) si la convar le veut et
    -- qu'elle est complète ; sinon l'ancienne page intégrée à ce fichier
    vHTML.iV2Convar = cvBoutiqueV2:GetInt()
    vHTML.tV2Parts = {}
    if istable(SunsetBoutiqueV2HTML) then
        for i = 1, tonumber(SunsetBoutiqueV2HTML.n) or 0 do vHTML.tV2Parts[i] = SunsetBoutiqueV2HTML[i] end
    end
    local sPage = GetV2PageHTML() or sMenuHTML
    vHTML.bV2 = sPage ~= sMenuHTML

    local sInline = sJson:gsub("</", "<\\/")
    local sHtml = sPage:gsub("__PAYLOAD__", function() return sInline end, 1)
    vHTML:SetHTML(sHtml)

    return vFrame

end

-- Menu prêt à l'emploi : le menu existant, ou un nouveau s'il a disparu ou si
-- la résolution a changé depuis sa création
function SunsetShop:GetFrame()

    local vFrame = self.vFrame
    if IsValid(vFrame) and IsValid(vFrame.vHTML) and vFrame:GetWide() == ScrW() and vFrame:GetTall() == ScrH()
        -- convar sunset_boutique_v2 changée, ou page mise à jour depuis la création :
        -- on refait la page (jamais en plein usage)
        and (vFrame.bOpen or (vFrame.vHTML.iV2Convar == cvBoutiqueV2:GetInt() and not V2PageChanged(vFrame.vHTML))) then
        return vFrame
    end

    if IsValid(vFrame) then
        vFrame.bSilentRemove = not vFrame.bOpen
        vFrame:Remove()
    end

    return self:CreateFrame()

end

-- L'aperçu du personnage est gardé d'une ouverture à l'autre, et doit montrer
-- le joueur réel à l'ouverture (sans essayage) :
--  - modèle du joueur changé (métier, ped...) -> on le jette, il est recréé
--    après l'animation d'entrée, comme avant ;
--  - équipement changé ou article essayé -> simple remise à la tenue réelle,
--    sans recréer le personnage.
function SunsetShop:ResetDisplayerIfStale(vFrame)

    vFrame.tTry = nil

    local vDisplayer = vFrame.vDisplayer
    if not IsValid(vDisplayer) then return end

    if not IsValid(vDisplayer.Entity) or vDisplayer.Entity:GetModel() ~= LocalPlayer():GetModel() then
        vDisplayer:Remove()
        vFrame.vDisplayer = nil
    elseif vFrame.bDisplayerDirty or vFrame.sDisplayerSig ~= DisplayerSignature() then
        self:ApplyTryOn(vFrame)
    end

end

function SunsetShop:OpenMenu()

    -- Signale en console les items à rareté invalide (une fois par session)
    self:WarnInvalidRarities()

    local vFrame = self:GetFrame()
    if not IsValid(vFrame) or not IsValid(vFrame.vHTML) then return end
    if vFrame.bOpen and not vFrame.bClosing then return end -- déjà ouvert

    local vHTML = vFrame.vHTML
    timer.Remove("SunsetShop_Hide")

    vFrame.bOpen = true
    vFrame.bClosing = false
    vFrame.bKeyArmed = false -- attend le relâchement du F1 qui vient d'ouvrir

    -- Visuels Lua masqués jusqu'à la fin de l'animation d'entrée (le JS les
    -- remontre via SetTiles/SetOverlays une fois la fenêtre en place)
    vFrame.bOverlaysVisible = false
    self:LayoutTiles(vFrame)
    self:ResetDisplayerIfStale(vFrame)
    if IsValid(vFrame.vDisplayer) then vFrame.vDisplayer:SetVisible(false) end

    vFrame:SetVisible(true)
    vHTML:SetVisible(true)
    vFrame:MakePopup()
    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas)
    vHTML:MakePopup()
    ashop.menu = vHTML

    -- Demande l'inventaire d'armes permanentes (réponse async de opti_sunset_f1menu)
    if SBuy then
        net.Start("SBuy:StoreActions")
            net.WriteUInt(2, 8)
            net.WriteUInt(0, 12)
        net.SendToServer()
    end

    -- Données fraîches (rien n'est envoyé si elles n'ont pas changé)
    PushPayload(vHTML)

    -- Page chargée : on joue l'ouverture tout de suite. Sinon c'est le
    -- callback Ready qui la lancera à la fin du chargement.
    if vHTML.bPageReady then
        vHTML:RequestFocus()
        vHTML:QueueJavascript("window.AShopShow && AShopShow();")
        -- Nouvelle page : panier Steam gardé par le site
        self:CartRequest()
    end

end

-- Ferme les fenêtres AShop ouvertes par-dessus le menu (confirmations, case
-- opening, notifications...) comme le faisait la suppression du menu. Appelé
-- au DÉBUT de la fermeture : leurs OnRemove utilisent ashop.menu sans
-- vérifier, il doit donc être encore renseigné à ce moment-là.
local function CloseAShopOverlays(vHTML)
    if not IsValid(vHTML) then return end

    local tForms = {}
    for _ = 1, 64 do
        if not vHTML.form or vHTML.form:Size() <= 0 then break end
        tForms[#tForms + 1] = vHTML.form:Top()
        vHTML.form:Pop()
    end
    vHTML.form = nil
    if IsValid(vHTML.blockClicks) then vHTML.blockClicks:Remove() end

    for _, p in ipairs(tForms) do
        if IsValid(p) then p:Remove() end
    end

    local tNotifs = vHTML.notifications or {}
    vHTML.notifications = {}
    for _, p in ipairs(tNotifs) do
        if IsValid(p) then p:Remove() end
    end
end

-- Fermeture: anim JS puis le menu est CACHÉ (plus détruit, cf. en-tête)
function SunsetShop:CloseMenu()

    local vFrame = self.vFrame
    if not IsValid(vFrame) or not vFrame.bOpen or vFrame.bClosing then return end

    vFrame.bClosing = true
    vFrame.bOverlaysVisible = false
    timer.Remove("SunsetShop_TileWindow")
    self:CaseSpinClear()
    self:LayoutTiles(vFrame)
    self:CloseCardPopup()

    if IsValid(vFrame.vDisplayer) then
        vFrame.vDisplayer:SetVisible(false)
    end

    if IsValid(vFrame.vHTML) then
        CloseAShopOverlays(vFrame.vHTML)
        vFrame.vHTML:QueueJavascript("window.AShopClose && AShopClose();")
    end

    timer.Create("SunsetShop_Hide", 0.25, 1, function()
        SunsetShop:HideFrame()
    end)

end

-- Fin de la fermeture (après l'animation) : on cache tout
function SunsetShop:HideFrame()

    local vFrame = self.vFrame
    if not IsValid(vFrame) or not vFrame.bClosing then return end

    vFrame.bOpen = false
    vFrame.bClosing = false
    timer.Remove("FixModelBecauseAshopSucks")
    timer.Remove("SunsetShop_RefreshPayload")

    local vHTML = vFrame.vHTML
    if IsValid(vHTML) then
        vHTML:KillFocus()
        vHTML:SetVisible(false)
        if ashop.menu == vHTML then ashop.menu = nil end
    end

    vFrame:KillFocus()
    vFrame:SetVisible(false)

    -- Préviens le serveur que le menu est fermé (sort de inMenus)
    net.Start("ashop_openUI")
    net.SendToServer()

end

-- Prépare le menu CACHÉ en avance pour que même le premier F1 soit instantané.
-- Déclenché quand le serveur a fini de précharger le catalogue (cl_openui.lua),
-- avec un repli après le spawn si ce préchargement n'arrive pas.
function SunsetShop:PrewarmMenu()

    if IsValid(self.vFrame) then return end

    -- Ancien menu (convar ou client 32 bits) : surtout pas de DHTML caché
    if isfunction(ashop.UseOldMenu) and ashop.UseOldMenu() then return end
    local cvOld = GetConVar("ashop_old_menu")
    if cvOld and cvOld:GetBool() then return end

    if not istable(ashop.render) or not istable(ashop.rarity) or not istable(ashop.items) then return end
    if not istable((LocalPlayer().ashop_data or {}).items) then return end

    self:CreateFrame()

end

hook.Add("InitPostEntity", "SunsetShop_Prewarm", function()
    timer.Simple(45, function()
        if SunsetShop then SunsetShop:PrewarmMenu() end
    end)
end)

-- Résolution changée : le menu caché est à la mauvaise taille, on le jette
-- (recréé à la prochaine ouverture). Ouvert, GetFrame s'en chargera ensuite.
hook.Add("OnScreenSizeChanged", "SunsetShop_Resize", function()
    local vFrame = SunsetShop.vFrame
    if IsValid(vFrame) and not vFrame.bOpen then
        vFrame.bSilentRemove = true
        vFrame:Remove()
    end
end)

