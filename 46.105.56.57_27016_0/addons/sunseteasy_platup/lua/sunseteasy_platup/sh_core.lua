-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/sh_core.lua
--[[
    Sunset EasyRP - PlateUp
    Logique partagee : modeles, objets (serialisation), commandes, plat du jour,
    améliorations (lecture), et surtout la RESOLUTION des interactions : la meme
    fonction sert au client (aide contextuelle du HUD) et au serveur (execution),
    ce qui garantit que l'aide affichee correspond a ce qui va se passer.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local Items = PlateUp.Items

-- ===========================================================================
--  Modeles (compile de l'addon, sinon repli bloc hunter)
-- ===========================================================================
local tModelCache = {}

function PlateUp.Model(sKey)
    local cached = tModelCache[sKey]
    if cached then return cached end

    local def = C.Models[sKey]
    local res
    if def then
        if file.Exists(def.mdl, "GAME") then
            res = { mdl = def.mdl, zoff = 0, scale = 1, top = def.top or 0 }
        else
            local fb = def.fallback or {}
            res = { mdl = fb.mdl or "models/hunter/blocks/cube025x025x025.mdl", zoff = fb.zoff or 0, scale = fb.scale or 1, top = fb.top or def.top or 0, fallback = true }
        end
    else
        -- objets / garnitures : models/sunseteasy_platup/<cle>.mdl, sinon la petite boite hunter
        local sPath = "models/sunseteasy_platup/" .. sKey .. ".mdl"
        if file.Exists(sPath, "GAME") then
            local info = PlateUp.ModelInfo and PlateUp.ModelInfo[sKey]
            res = { mdl = sPath, zoff = 0, scale = 1, top = info and info.h or 5 }
        else
            res = { mdl = "models/hunter/blocks/cube025x025x025.mdl", zoff = 2.5, scale = 0.42, top = 5, fallback = true }
        end
    end
    tModelCache[sKey] = res
    return res
end

-- ===========================================================================
--  Objets
-- ===========================================================================
function PlateUp.NewItem(sId, tExtras, iPortions, bPlated)
    return { id = sId, extras = tExtras or {}, portions = iPortions, plated = bPlated or false }
end

function PlateUp.ItemDef(vItem)
    if istable(vItem) then return Items[vItem.id] end
    return Items[vItem]
end

function PlateUp.CopyItem(t)
    if not t then return nil end
    return { id = t.id, extras = table.Copy(t.extras or {}), portions = t.portions, plated = t.plated or false }
end

function PlateUp.HasExtra(tItem, sExtra)
    for _, v in ipairs(tItem.extras or {}) do
        if v == sExtra then return true end
    end
    return false
end

function PlateUp.SameExtras(a, b)
    a, b = a or {}, b or {}
    if #a ~= #b then return false end
    local t = {}
    for _, v in ipairs(a) do t[v] = (t[v] or 0) + 1 end
    for _, v in ipairs(b) do
        if not t[v] or t[v] == 0 then return false end
        t[v] = t[v] - 1
    end
    return true
end

function PlateUp.ExtraLabel(sExtra)
    return PlateUp.ExtraNames[sExtra] or sExtra
end

function PlateUp.ExtrasLabel(tExtras)
    local t = {}
    for _, e in ipairs(tExtras or {}) do t[#t + 1] = PlateUp.ExtraLabel(e) end
    return table.concat(t, ", ")
end

-- Nom complet : "Pizza crue (Oignon) x4"
function PlateUp.ItemName(tItem, bNoCount)
    if not tItem then return "" end
    local def = Items[tItem.id]
    local s = def and def.name or tostring(tItem.id)
    if tItem.extras and #tItem.extras > 0 then s = s .. " (" .. PlateUp.ExtrasLabel(tItem.extras) .. ")" end
    if not bNoCount and tItem.portions and tItem.portions > 1 then s = s .. " x" .. tItem.portions end
    return s
end

function PlateUp.ItemToString(tItem)
    if not tItem or not tItem.id then return "" end
    return table.concat({
        tItem.id,
        table.concat(tItem.extras or {}, ","),
        tItem.portions and tostring(tItem.portions) or "",
        tItem.plated and "1" or "0",
    }, "|")
end

function PlateUp.ItemFromString(s)
    if not isstring(s) or s == "" then return nil end
    local id, ex, po, pl = string.match(s, "^([^|]*)|([^|]*)|([^|]*)|([^|]*)$")
    if not id or id == "" or not Items[id] then return nil end
    local extras = {}
    if ex ~= "" then extras = string.Explode(",", ex) end
    return { id = id, extras = extras, portions = tonumber(po), plated = (pl == "1") }
end

-- ===========================================================================
--  Commandes des clients : { base = id du plat dresse, extras = {...} }
-- ===========================================================================
function PlateUp.OrderToString(o)
    if not o then return "" end
    return o.base .. "|" .. table.concat(o.extras or {}, ",")
end

function PlateUp.OrderFromString(s)
    if not isstring(s) or s == "" then return nil end
    local base, ex = string.match(s, "^([^|]*)|([^|]*)$")
    if not base or base == "" then return nil end
    local extras = {}
    if ex and ex ~= "" then extras = string.Explode(",", ex) end
    return { base = base, extras = extras }
end

function PlateUp.OrderName(o)
    if not o then return "" end
    local def = Items[o.base]
    local s = def and def.name or tostring(o.base)
    if o.extras and #o.extras > 0 then s = s .. " + " .. PlateUp.ExtrasLabel(o.extras) end
    return s
end

function PlateUp.ItemMatchesOrder(tItem, o)
    if not tItem or not o then return false end
    return tItem.plated == true and tItem.id == o.base and PlateUp.SameExtras(tItem.extras, o.extras)
end

local function pickWeighted(t)
    local total = 0
    for _, e in ipairs(t) do total = total + (e.w or 1) end
    local r = math.Rand(0, total)
    for _, e in ipairs(t) do
        r = r - (e.w or 1)
        if r <= 0 then return e end
    end
    return t[#t]
end

-- Genere une commande aleatoire pour un plat
function PlateUp.GenerateOrder(tDish)
    local base = pickWeighted(tDish.bases)
    local extras = {}
    local tPool = table.Copy(tDish.extras or {})
    local iMax = tDish.extrasMax or 0
    local iMin = tDish.extrasMin or 0
    if #tPool > 0 and iMax > 0 and (iMin > 0 or math.Rand(0, 1) < (tDish.extrasChance or 0)) then
        local n = math.random(math.max(1, iMin), math.min(iMax, #tPool))
        local iSides, iMaxSides = 0, PlateUp.MaxSides or 2
        for _ = 1, n do
            if #tPool == 0 then break end
            local e = pickWeighted(tPool)
            table.insert(extras, e.id)
            table.RemoveByValue(tPool, e)
            -- au plus MaxSides accompagnements (frites, haricots...) sur une assiette
            if PlateUp.SideExtras and PlateUp.SideExtras[e.id] then
                iSides = iSides + 1
                if iSides >= iMaxSides then
                    for i = #tPool, 1, -1 do
                        if PlateUp.SideExtras[tPool[i].id] then table.remove(tPool, i) end
                    end
                end
            end
        end
        table.sort(extras)
    end
    return { base = base.id, extras = extras }
end

-- ===========================================================================
--  Plat du jour
-- ===========================================================================
-- Numéro du jour (date serveur, décalé par DayOffset)
function PlateUp.GetDayNumber()
    local t = os.date("*t")
    local iDays = math.floor(os.time({ year = t.year, month = t.month, day = t.day, hour = 12 }) / 86400 + 0.5)
    return iDays + (C.DayOffset or 0)
end

-- Ordre des plats d'un cycle : chaque cycle de N jours (N = nombre de plats) passe
-- par TOUS les plats une fois, dans un ordre mélangé propre au cycle (déterministe :
-- même résultat sur le serveur, les clients et après un reboot). Le premier plat
-- d'un cycle n'est jamais le dernier du cycle précédent.
local tOrderCache = {}
local function rawOrder(iCycle)
    local n = #PlateUp.Dishes
    local t = {}
    for i = 1, n do t[i] = i end
    if C.ShuffleRotation then
        local seed = (iCycle * 7919 + 104729) % 2147483647
        if seed <= 0 then seed = seed + 2147483646 end
        local function rnd()
            seed = (seed * 16807) % 2147483647
            return seed
        end
        for i = n, 2, -1 do
            local j = (rnd() % i) + 1
            t[i], t[j] = t[j], t[i]
        end
    end
    return t
end

-- Contrainte d'écart : les plats servis dans les K derniers jours du cycle précédent
-- ne peuvent pas apparaître dans les K premiers jours du nouveau cycle. Avec N = 15
-- et K = 7, un plat revient au plus tôt 8 jours après son dernier passage.
local function arrange(iCycle, tPrev)
    local t = rawOrder(iCycle)
    local n = #t
    if not C.ShuffleRotation or not tPrev or n < 4 then return t end
    local K = math.min(C.RotationMinGap or 7, math.floor(n / 2))
    local tTail = {}
    for i = n - K + 1, n do tTail[tPrev[i]] = true end
    local tHead, tChosen, tOut = {}, {}, {}
    for _, v in ipairs(t) do
        if not tTail[v] and #tHead < K then
            tHead[#tHead + 1] = v
            tChosen[v] = true
        end
    end
    for i = 1, #tHead do tOut[i] = tHead[i] end
    for _, v in ipairs(t) do
        if not tChosen[v] then tOut[#tOut + 1] = v end
    end
    return tOut
end

function PlateUp.GetCycleOrder(iCycle)
    local cached = tOrderCache[iCycle]
    if cached then return cached end
    -- chaque cycle dépend du précédent : on construit depuis le cycle 0 (une seule fois, mis en cache)
    local iStart = 0
    for c = iCycle - 1, 0, -1 do
        if tOrderCache[c] then iStart = c + 1 break end
    end
    for c = math.max(iStart, 0), iCycle do
        if not tOrderCache[c] then
            tOrderCache[c] = arrange(c, tOrderCache[c - 1])
        end
    end
    return tOrderCache[iCycle]
end

-- Index (1..N) du plat pour un numéro de jour donné (défaut : aujourd'hui)
function PlateUp.GetDayIndex(iDay)
    local n = #PlateUp.Dishes
    if n == 0 then return 1 end
    iDay = iDay or PlateUp.GetDayNumber()
    local iCycle = math.floor(iDay / n)
    local iPos = iDay - iCycle * n
    return PlateUp.GetCycleOrder(iCycle)[iPos + 1] or 1
end

-- Les k prochains plats (à partir de demain), pour l'info admin
function PlateUp.GetUpcoming(k)
    local t = {}
    local iDay = PlateUp.GetDayNumber()
    for i = 1, k or 7 do
        local d = PlateUp.Dishes[PlateUp.GetDayIndex(iDay + i)]
        if d then t[#t + 1] = d end
    end
    return t
end

function PlateUp.GetDishOfDay()
    local sId = GetGlobalString("pu_dish", "")
    return PlateUp.DishById[sId] or PlateUp.Dishes[PlateUp.GetDayIndex()]
end

-- Ingredient fourni par la caisse automatique n°N aujourd'hui
function PlateUp.GetAutoIngredient(n)
    local d = PlateUp.GetDishOfDay()
    return d and d.ingredients[n] or nil
end

-- Nom de caisse pour un ingredient
function PlateUp.ProviderName(sId)
    local def = Items[sId]
    if not def then return "?" end
    return def.pname or def.name
end

-- ===========================================================================
--  Joueurs
-- ===========================================================================
function PlateUp.IsAdmin(ply)
    if not IsValid(ply) then return false end
    return ply:IsSuperAdmin() or C.AdminRanks[ply:GetUserGroup()] == true
end

function PlateUp.CanCook(ply)
    if not IsValid(ply) then return false end
    if table.IsEmpty(C.Jobs) then return true end
    if C.Jobs[team.GetName(ply:Team())] == true then return true end
    -- métier DarkRP marqué cook = true (TEAM_COOK du hungermod)
    if C.AllowCookFlag and RPExtraTeams then
        local t = RPExtraTeams[ply:Team()]
        if t and t.cook then return true end
    end
    return false
end

-- Objet en main. Cache par joueur (clé = chaîne réseau) : lu chaque frame par le HUD /
-- le rendu, et chaque tick par le SWEP -> on ne re-parse que quand la chaîne change.
function PlateUp.GetHand(ply)
    if not IsValid(ply) then return nil end
    local s = ply:GetNWString("pu_hand", "")
    if s == "" then return nil end
    local c = ply.PlatupHandCache
    if c and c.s == s then return c.t end
    local t = PlateUp.ItemFromString(s)
    ply.PlatupHandCache = { s = s, t = t }
    return t
end

function PlateUp.IsCookActive(ply)
    return IsValid(ply) and ply:Alive() and PlateUp.CanCook(ply) and IsValid(ply:GetWeapon("platup_hands"))
end

-- Améliorations : la liste des ids possèdes est reseautee en CSV (NWString pu_upg)
function PlateUp.GetUpgrades(ply)
    local t = {}
    if not IsValid(ply) then return t end
    local s = ply:GetNWString("pu_upg", "")
    if s == "" then return t end
    for _, id in ipairs(string.Explode(",", s)) do
        if C.Upgrades[id] then t[#t + 1] = id end
    end
    return t
end

function PlateUp.HasUpgrade(ply, sId)
    if not IsValid(ply) then return false end
    local s = ply:GetNWString("pu_upg", "")
    if s == "" then return false end
    return string.find("," .. s .. ",", "," .. sId .. ",", 1, true) ~= nil
end

-- Meilleure valeur numerique d'un champ parmi les améliorations possèdees
local function upgradeValue(ply, sKey, fDefault)
    local v = fDefault
    for _, id in ipairs(PlateUp.GetUpgrades(ply)) do
        local u = C.Upgrades[id]
        if u and isnumber(u[sKey]) and u[sKey] > v then v = u[sKey] end
    end
    return v
end

local function upgradeFlag(ply, sKey)
    for _, id in ipairs(PlateUp.GetUpgrades(ply)) do
        local u = C.Upgrades[id]
        if u and u[sKey] then return true end
    end
    return false
end

function PlateUp.ActSpeed(ply)     return (C.ActionSpeed or 1) * upgradeValue(ply, "actSpeed", 1) end
function PlateUp.CookSpeed(ply)    return (C.CookSpeed or 1) * upgradeValue(ply, "cookSpeed", 1) end
function PlateUp.NoBurn(ply)       return (not C.BurnEnabled) or upgradeFlag(ply, "noBurn") end
function PlateUp.TipBonus(ply)     return upgradeValue(ply, "tips", 0) end
function PlateUp.PatienceMult(ply) return upgradeValue(ply, "patience", 1) end
function PlateUp.SpawnMult(ply)    return upgradeValue(ply, "spawnSpeed", 1) end
function PlateUp.AutoWash(ply)     return upgradeFlag(ply, "autoWash") end

-- ===========================================================================
--  Etat des entites (lecture partagee)
-- ===========================================================================
-- Objet posé sur un appareil, même cache par entité (les fonctions de combinaison /
-- dressage ne modifient jamais l'objet reçu : elles retournent une copie).
function PlateUp.GetEntItem(ent)
    if not IsValid(ent) or not ent.GetItemStr then return nil end
    local s = ent:GetItemStr()
    if s == "" then return nil end
    local c = ent.PlatupItemCache
    if c and c.s == s then return c.t end
    local t = PlateUp.ItemFromString(s)
    ent.PlatupItemCache = { s = s, t = t }
    return t
end

-- ===========================================================================
--  Combinaisons / dressage (fonctions pures)
-- ===========================================================================

-- Essaie d'ajouter tOther SUR tRecv. Retourne l'objet resultat ou nil, raison.
function PlateUp.TryCombine(tRecv, tOther)
    if not tRecv or not tOther then return nil end
    local defR = Items[tRecv.id]
    if not defR or not defR.add then return nil end
    local rule = defR.add[tOther.id]
    if not rule then return nil end
    if tOther.plated then return nil end
    if rule.plated and not tRecv.plated then return nil, "Dressez d'abord ce plat sur une assiette" end
    if not rule.plated and not rule.any and tRecv.plated then return nil end

    local extras = table.Copy(tRecv.extras or {})
    if rule.extra then
        if PlateUp.HasExtra(tRecv, rule.extra) then return nil, "Déjà ajouté" end
        if #extras >= (rule.max or 3) then return nil, "Plus de place pour une garniture" end
        table.insert(extras, rule.extra)
    end
    for _, e in ipairs(tOther.extras or {}) do
        if not table.HasValue(extras, e) then table.insert(extras, e) end
    end
    table.sort(extras)

    local sResult = rule.result or tRecv.id
    return {
        id = sResult,
        extras = extras,
        portions = (sResult == tRecv.id) and tRecv.portions or nil,
        plated = tRecv.plated or false,
    }
end

-- Combine dans les deux sens. Retourne resultat, bRecvIsA, raison
function PlateUp.Combine(a, b)
    local res, reason = PlateUp.TryCombine(a, b)
    if res then return res, true end
    local res2, reason2 = PlateUp.TryCombine(b, a)
    if res2 then return res2, false end
    return nil, nil, reason or reason2
end

-- Pose de la nourriture sur une assiette propre -> plat dresse
function PlateUp.TryPlate(tPlate, tFood)
    if not tPlate or not tFood then return nil end
    local defP = Items[tPlate.id]
    if not defP or not defP.isPlate then return nil end
    local defF = Items[tFood.id]
    if not defF or tFood.plated then return nil end
    if not (defF.plateable or defF.plate) then return nil end
    return { id = defF.plate or tFood.id, extras = table.Copy(tFood.extras or {}), portions = nil, plated = true }
end

-- Objet rendu quand on vide un contenant (casserole, wok, poêle)
function PlateUp.ContainerOf(tItem)
    local def = tItem and Items[tItem.id]
    if def and def.container then return PlateUp.NewItem(def.container) end
    return nil
end

function PlateUp.CanCookOn(tItem, sKind)
    local def = tItem and Items[tItem.id]
    if not def or not def.cook then return false end
    -- un plat déjà dressé sur une assiette ne se (re)cuit jamais : l'assiette serait perdue
    if tItem.plated then return false end
    return def.cook.on == "any" or def.cook.on == sKind
end

-- ===========================================================================
--  Resolution des interactions (clic gauche des mains ; la touche E ne sert pas)
--  Retourne { type, label, ok } ; ok == false => juste un message d'aide.
-- ===========================================================================
local Resolve = {}
PlateUp.ResolveTable = Resolve
local N = PlateUp.ItemName

local function resolveSlot(ply, ent, hand, sKind)
    local slot = PlateUp.GetEntItem(ent)

    if not hand then
        if slot then return { type = "take", label = "Prendre : " .. N(slot) } end
        return nil
    end

    if not slot then
        if sKind ~= "counter" and not PlateUp.CanCookOn(hand, sKind) then
            local d = Items[hand.id]
            if hand.plated then return { ok = false, label = "Un plat dressé sur une assiette ne va pas " .. (sKind == "oven" and "au four" or "sur la plaque") } end
            if d and d.cook then return { ok = false, label = "Ça se cuit " .. (d.cook.on == "oven" and "au four" or "sur la plaque") } end
            return { ok = false, label = "Ça ne se cuit pas" }
        end
        return { type = "place", label = "Poser : " .. N(hand) }
    end

    -- sur une plaque / un four, pas de combinaison ni de dressage avec une assiette :
    -- le résultat serait cuit et l'assiette perdue
    if sKind ~= "counter" and (hand.plated or (Items[hand.id] and Items[hand.id].isPlate)) then
        return { ok = false, label = "Faites ça sur un plan de travail, pas " .. (sKind == "oven" and "dans le four" or "sur la plaque") }
    end

    local res, bRecvSlot, reason = PlateUp.Combine(slot, hand)
    if res then
        return { type = "combine", label = "Ajouter " .. N(hand, true) .. " -> " .. N(res), result = res, recvSlot = bRecvSlot }
    end

    local plated = PlateUp.TryPlate(hand, slot)
    if plated then return { type = "plate", label = "Dresser : " .. N(plated), result = plated, plateInHand = true } end
    plated = PlateUp.TryPlate(slot, hand)
    if plated then return { type = "plate", label = "Dresser : " .. N(plated), result = plated, plateInHand = false } end

    local ds = Items[slot.id]
    local dh = Items[hand.id]
    if ds and ds.portion and ds.portion.needsPlate and dh and dh.isPlate then
        return { ok = false, label = "Clic droit maintenu pour servir une portion" }
    end
    return { ok = false, label = reason or "Impossible de combiner ces deux objets" }
end

Resolve.counter = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "counter") end
Resolve.hob     = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "hob") end
Resolve.oven    = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "oven") end

Resolve.provider = function(ply, ent, hand)
    local sIng = ent:GetIngredient()
    if not sIng or not Items[sIng] then return { ok = false, label = "Caisse vide aujourd'hui" } end
    if not hand then return { type = "provider_take", label = "Prendre : " .. Items[sIng].name, ingredient = sIng } end
    if hand.id == sIng and not hand.plated then return { type = "provider_return", label = "Remettre : " .. N(hand) } end
    return { ok = false, label = "Mains pleines" }
end

Resolve.sink = function(ply, ent, hand)
    local iDirty = ent:GetDirty()
    local iClean = ent:GetClean()
    if hand then
        local d = Items[hand.id]
        if d.isDirtyPlate then return { type = "sink_deposit", label = "Déposer les assiettes sales (" .. (hand.portions or 1) .. ")" } end
        if d.fill then return { type = "sink_fill", label = "Remplir d'eau" } end
        if d.isPlate then return { ok = false, label = "Cette assiette est déjà propre" } end
        return { ok = false, label = "Seules les assiettes sales vont dans l'évier" }
    end
    if iClean > 0 then return { type = "sink_takeclean", label = "Prendre une assiette propre (" .. iClean .. ")" } end
    if iDirty > 0 then return { ok = false, label = "Clic droit maintenu pour laver (" .. iDirty .. ")" } end
    return nil
end

Resolve.platestack = function(ply, ent, hand)
    local iCount = ent:GetCount()
    if hand then
        local d = Items[hand.id]
        if d.isPlate then
            if iCount >= C.PlateStackMax then return { ok = false, label = "Pile pleine" } end
            return { type = "stack_put", label = "Ranger l'assiette" }
        end
        if d.isDirtyPlate then return { ok = false, label = "Les assiettes sales vont à l'évier" } end
        -- plat tenu en main : on prend une assiette de la pile et on dresse directement
        local plated = PlateUp.TryPlate(PlateUp.NewItem("plate"), hand)
        if plated then
            if iCount <= 0 then return { ok = false, label = "Plus d'assiettes : lavez-en à l'évier" } end
            if d.container then return { ok = false, label = "Posez d'abord " .. d.name:lower() .. " sur un plan de travail, puis dressez avec une assiette" } end
            return { type = "stack_plate", label = "Dresser : " .. N(plated), result = plated }
        end
        if d.portion and d.portion.needsPlate then return { ok = false, label = "Posez-le sur un plan de travail et servez une portion avec une assiette" } end
        return { ok = false, label = "Seules les assiettes propres vont ici" }
    end
    if iCount > 0 then return { type = "stack_take", label = "Prendre une assiette (" .. iCount .. ")" } end
    return { ok = false, label = "Plus d'assiettes : lavez-en à l'évier" }
end

Resolve.bin = function(ply, ent, hand)
    if not hand then return nil end
    local d = Items[hand.id]
    if d.isPlate or d.isDirtyPlate then return { ok = false, label = "On ne jette pas les assiettes" } end
    local sBack = hand.plated and "l'assiette sale" or (d.container and Items[d.container].name:lower() or nil)
    return { type = "bin", label = "Jeter : " .. N(hand) .. (sBack and (" (garde " .. sBack .. ")") or "") }
end

Resolve.table = function(ply, ent, hand)
    local iState = ent:GetTState()
    local iDirty = ent:GetDirty()
    if iState == 2 then return { type = "table_order", label = "Prendre la commande" } end
    if hand then
        if hand.plated then
            if iState == 3 then return { type = "table_serve", label = "Servir : " .. N(hand) } end
            if iState == 1 then return { ok = false, label = "Les clients réfléchissent encore..." } end
            return { ok = false, label = "Personne n'attend de plat à cette table" }
        end
        local d = Items[hand.id]
        if d.isDirtyPlate and iDirty > 0 then return { type = "table_collect", label = "Ramasser les assiettes sales (" .. iDirty .. ")" } end
        return { ok = false, label = "Il faut un plat dressé sur une assiette" }
    end
    if iDirty > 0 then return { type = "table_collect", label = "Ramasser les assiettes sales (" .. iDirty .. ")" } end
    return nil
end

Resolve.customer = function(ply, ent, hand)
    local tbl = ent:GetTableEnt()
    if IsValid(tbl) then return Resolve.table(ply, tbl, hand) end
    return nil
end

Resolve.board = function(ply, ent, hand)
    return { type = "board", label = "Consulter le livre de recettes" }
end

function PlateUp.ResolveUse(ply, ent, hand)
    if not IsValid(ent) or not ent.PlatupKind then return nil end
    -- appareil en feu : la seule action possible est de l'éteindre (à coups de clic gauche)
    if ent.GetFire and ent:GetFire() then
        local n = ent:GetFireHits()
        return { type = "extinguish", label = "Éteindre le feu ! (" .. n .. " coup" .. (n > 1 and "s" or "") .. ")" }
    end
    local fn = Resolve[ent.PlatupKind]
    if not fn then return nil end
    return fn(ply, ent, hand)
end

-- ===========================================================================
--  Resolution de l'action maintenue (clic droit) : decouper, petrir, laver...
-- ===========================================================================
function PlateUp.ResolveAct(ply, ent, hand)
    if not IsValid(ent) or not ent.PlatupKind then return nil end
    if ent.GetFire and ent:GetFire() then return { ok = false, label = "Éteignez d'abord le feu (clic gauche)" } end
    local sKind = ent.PlatupKind

    if sKind == "sink" then
        local iDirty = ent:GetDirty()
        if iDirty <= 0 then return nil end
        if hand then
            local dh = Items[hand.id]
            if dh and dh.isPlate then return { ok = false, label = "Rangez d'abord l'assiette propre sur la pile" } end
            return { ok = false, label = "Mains libres nécessaires pour laver" }
        end
        return { type = "wash", label = "Laver une assiette (" .. iDirty .. " sale" .. (iDirty > 1 and "s" or "") .. ")", time = C.WashTime }
    end

    if sKind ~= "counter" then return nil end
    local slot = PlateUp.GetEntItem(ent)
    if not slot then return nil end
    local d = Items[slot.id]
    if not d then return nil end

    if d.portion then
        local iLeft = slot.portions or d.portion.count
        if d.portion.needsPlate then
            if hand and Items[hand.id].isPlate then
                return { type = "portion", label = "Servir une portion (" .. iLeft .. " restante" .. (iLeft > 1 and "s" or "") .. ")", time = d.portion.time }
            end
            if not hand then return { ok = false, label = "Prenez une assiette pour servir une portion" } end
        else
            if not hand then
                return { type = "portion", label = "Couper une portion (" .. iLeft .. " restante" .. (iLeft > 1 and "s" or "") .. ")", time = d.portion.time }
            end
        end
    end

    if d.act then
        if hand then return { ok = false, label = "Mains libres nécessaires : " .. d.act.verb:lower() } end
        return { type = "act", label = d.act.verb .. " (" .. string.format("%.1f", d.act.time / PlateUp.ActSpeed(ply)) .. " s)", time = d.act.time }
    end

    return nil
end

