-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/sunseteasy_ameliorations/sh_ameliorations.lua
--[[
    Caisses mystère : outils partagés et effets sur les armes TFA.

    Les bonus passent par les crochets de la base TFA, rien n'est écrit dans les armes :
      TFA_GetStat        chargeur (Primary.ClipSize), dégâts (Primary.Damage),
                         précision (Primary.Spread / Primary.IronAccuracy),
                         traçantes (TracerName / TracerCount / TracerPCF), flamme (MuzzleFlashEffect)
      TFA_AnimationRate  rechargement rapide (animation ET durée de la recharge, comme le Speed Cola de nZombies)

    Les améliorations sont au JOUEUR et au modèle d'arme : on lit celles du porteur de l'arme.
      serveur : ply.SunsetAmelio.armes[classe]
      client  : SunsetAmelio.Moi.armes[classe], seulement pour ses propres armes (prédiction des tirs
                et de la recharge) ; les dégâts, eux, sont calculés par le serveur.
    Les couleurs portées (traçante, flamme) se voient chez tout le monde : NW2 « SA_Tr » / « SA_Fl » du joueur.
]]--

local A = SunsetAmelio
local C = A.Config

A.NW_TRACEUR = "SA_Tr"
A.NW_FLAMME = "SA_Fl"

A.TypesStats = { chargeur = true, canon = true, poignee = true, recharge = true }

-- Demandes du client au serveur (message SunsetAmelio.Action)
A.ACT = { CaisseArme = 1, CaisseCouleurs = 2, Compteur = 3, Echange = 4, Porter = 5, Etat = 6, Choix = 7 }

-- Numéro de la rareté Légendaire (Légendaire au choix)
A.LEGENDAIRE = 5
for i, r in ipairs(C.Raretes) do if r.id == "legendaire" then A.LEGENDAIRE = i end end

-- Couleurs rangées par id, et par rareté
A.CouleurParId = {}
A.CouleursParRarete = {}
for _, c in ipairs(C.Couleurs) do
    A.CouleurParId[c.id] = c
    A.CouleursParRarete[c.rarete] = A.CouleursParRarete[c.rarete] or {}
    table.insert(A.CouleursParRarete[c.rarete], c)
end

--[[----------------------------------------------------------------------
    Armes
------------------------------------------------------------------------]]
local cacheEligible, cacheChargeur = {}, {}

-- Taille du chargeur d'origine de l'arme (sans accessoire ni amélioration)
function A.ChargeurOrigine(classe)
    local n = cacheChargeur[classe]
    if n then return n end

    local t = weapons.Get(classe) -- copie fusionnée avec sa base
    n = (t and t.Primary and tonumber(t.Primary.ClipSize)) or 0
    if t then cacheChargeur[classe] = n end

    return n
end

-- Chargeur avec l'amélioration : « points » = balles en plus (au plus C.ChargeurMax)
function A.ChargeurAvec(base, points)
    if not base or base <= 0 or not points or points <= 0 then return base end
    return base + math.min(math.floor(points), C.ChargeurMax or 40)
end

-- L'arme peut-elle recevoir des améliorations ? (arme à feu TFA avec un vrai chargeur)
function A.ArmeEligible(classe)
    if not isstring(classe) or classe == "" then return false end

    local r = cacheEligible[classe]
    if r ~= nil then return r end

    local t = weapons.GetStored(classe)
    if not t then return false end -- pas (encore) enregistrée : pas de cache

    r = false
    if not C.ArmesExclues[classe] and not string.EndsWith(classe, "_base") and weapons.IsBasedOn(classe, "tfa_gun_base") then
        local exclue = false
        for _, b in ipairs(C.BasesExclues) do
            if classe == b or weapons.IsBasedOn(classe, b) then exclue = true break end
        end
        if not exclue and A.ChargeurOrigine(classe) >= 2 then r = true end
    end

    cacheEligible[classe] = r
    return r
end

-- Toutes les armes améliorables du serveur, triées par nom
local listeEligibles
function A.ArmesEligibles()
    if listeEligibles then return listeEligibles end

    local l = {}
    for _, t in ipairs(weapons.GetList()) do
        local classe = t.ClassName
        if classe and A.ArmeEligible(classe) then l[#l + 1] = classe end
    end
    table.sort(l, function(a, b) return string.lower(A.NomArme(a)) < string.lower(A.NomArme(b)) end)

    if #l > 0 then listeEligibles = l end
    return l
end

function A.NomArme(classe)
    local t = weapons.GetStored(classe)
    local nom = t and t.PrintName
    if isstring(nom) and nom ~= "" then
        if string.sub(nom, 1, 1) == "#" and language then nom = language.GetPhrase(string.sub(nom, 2)) end
        return nom
    end
    return tostring(classe)
end

--[[----------------------------------------------------------------------
    Raretés et textes
------------------------------------------------------------------------]]
function A.Rarete(i)
    return C.Raretes[i] or C.Raretes[1]
end

-- Rareté d'une valeur d'amélioration (les paliers se suivent sans trou)
function A.RareteDe(typ, valeur)
    local def = C.Types[typ]
    if not def or not valeur then return 1 end
    for i = #def.paliers, 1, -1 do
        if valeur >= def.paliers[i][1] then return i end
    end
    return 1
end

local function Pct(n) return tostring(n) .. " %" end

-- « 55 balles », « +12 % de dégâts »... (classe : pour le chargeur, la taille d'origine de l'arme)
function A.TexteValeur(typ, valeur, classe)
    if typ == "chargeur" then
        local base = classe and A.ChargeurOrigine(classe) or C.ChargeurReference
        if base <= 0 then base = C.ChargeurReference end
        return A.ChargeurAvec(base, valeur) .. " balles"
    elseif typ == "canon" then
        return "+" .. Pct(valeur) .. " de dégâts"
    elseif typ == "poignee" then
        return "+" .. Pct(valeur) .. " de précision"
    elseif typ == "recharge" then
        return "-" .. Pct(valeur) .. " de temps de recharge"
    end
    return tostring(valeur)
end

-- Ce que donne une rareté : « 71 à 79 balles », « 80 balles », « +13 à +14 % de dégâts »
function A.TextePalier(typ, rarete, classe)
    local def = C.Types[typ]
    local p = def and def.paliers[rarete]
    if not p then return "" end

    if typ == "chargeur" then
        local base = classe and A.ChargeurOrigine(classe) or C.ChargeurReference
        if base <= 0 then base = C.ChargeurReference end
        local a, b = A.ChargeurAvec(base, p[1]), A.ChargeurAvec(base, p[2])
        if a == b then return a .. " balles" end
        return a .. " à " .. b .. " balles"
    end

    local signe = (typ == "recharge") and "-" or "+"
    local fin = (typ == "canon" and " de dégâts") or (typ == "poignee" and " de précision") or " de temps de recharge"
    if p[1] == p[2] then return signe .. Pct(p[1]) .. fin end
    return signe .. p[1] .. " à " .. signe .. Pct(p[2]) .. fin
end

-- Couleur d'une couleur « spéciale » à un instant donné (arc-en-ciel, disco)
function A.CouleurEffet(def, graine)
    if not def then return color_white end
    if def.effet == "disco" then
        return HSVToColor((CurTime() * 720 + (graine or 0)) % 360, 1, 1)
    elseif def.effet == "arcenciel" or def.effet == "confettis" then
        return HSVToColor((graine or math.random(0, 359)) % 360, 0.9, 1)
    end
    return def.couleur or color_white
end

--[[----------------------------------------------------------------------
    Données du porteur d'une arme
------------------------------------------------------------------------]]
local function AmeliosArme(wep)
    local ow = wep:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return nil end

    local d
    if SERVER then
        d = ow.SunsetAmelio
    else
        if ow ~= LocalPlayer() then return nil end
        d = A.Moi
    end

    local armes = d and d.armes
    return armes and armes[wep:GetClass()]
end
A.AmeliosArme = AmeliosArme

--[[----------------------------------------------------------------------
    Crochets TFA
------------------------------------------------------------------------]]
-- Appelé à CHAQUE lecture de stat d'arme : on sort tout de suite pour les autres stats.
local STATS = {
    ["Primary.ClipSize"] = 1,
    ["Primary.Damage"] = 2,
    ["Primary.Spread"] = 3,
    ["Primary.IronAccuracy"] = 3,
    ["TracerName"] = 4,
    ["TracerCount"] = 5,
    ["TracerPCF"] = 6,
    ["MuzzleFlashEffect"] = 7,
}

hook.Add("TFA_GetStat", "SunsetAmelio", function(wep, stat, val)
    local k = STATS[stat]
    if not k then return end

    if k <= 3 then
        if not isnumber(val) then return end
        local a = AmeliosArme(wep)
        if not a then return end

        if k == 1 then
            local p = a.chargeur
            if p and val > 0 then return A.ChargeurAvec(val, p) end
        elseif k == 2 then
            local p = a.canon
            if p then return val * (1 + p / 100) end
        else
            local p = a.poignee
            if p then return val * (1 - p / 100) end
        end
        return
    end

    -- Cosmétiques : la couleur que porte le joueur, vue par tout le monde
    local ow = wep:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return end

    if k <= 6 then
        if ow:GetNW2String(A.NW_TRACEUR, "") == "" then return end
        if k == 4 then return "sunset_traceur" end
        if k == 5 then return 1 end
        return false
    end

    if ow:GetNW2String(A.NW_FLAMME, "") == "" then return end
    if not isstring(val) or val == "" or val == "sunset_flamme" then return end
    wep.SA_FlammeOrigine = val -- l'effet coloré reprend la taille de la flamme d'origine
    return "sunset_flamme"
end)

-- Rechargement rapide : l'animation de recharge va plus vite, et TFA raccourcit la recharge d'autant
-- (sa durée = longueur de l'animation / vitesse). Pendant Reload() le statut n'est pas encore
-- « recharge » quand l'animation est choisie : on le marque entre TFA_Reload et TFA_PostReload.
hook.Add("TFA_Reload", "SunsetAmelio", function(wep)
    wep.SA_EnRecharge = CurTime()
end)

hook.Add("TFA_PostReload", "SunsetAmelio", function(wep)
    wep.SA_EnRecharge = nil
end)

hook.Add("TFA_AnimationRate", "SunsetAmelio", function(wep, ani, rate)
    local a = AmeliosArme(wep)
    local p = a and a.recharge
    if not p then return end

    local marque = wep.SA_EnRecharge
    if not (marque and CurTime() - marque < 0.5) then
        local rs = TFA and TFA.Enum and TFA.Enum.ReloadStatus
        if not (rs and wep.GetStatus and rs[wep:GetStatus()]) then return end
    end

    return rate / (1 - math.Clamp(p, 0, 50) / 100)
end)

