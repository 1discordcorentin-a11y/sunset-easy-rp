-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/sh_periode.lua
--[[
    SunsetEasyRP - Saisons
    Periode active (partage)

    Le serveur calcule la periode et la publie dans une GlobalString ; les clients la lisent.
]]--

local C = SunsetSaisons.Config

local function Parse(sDate)
    local j, m = string.match(sDate or "", "^(%d+)%-(%d+)$")
    if not j then return nil end
    return tonumber(m) * 100 + tonumber(j)
end

-- Periode correspondant a une date (table os.date("*t")), nil hors periode
function SunsetSaisons:PeriodeDate(tDate)
    local iNow = tDate.month * 100 + tDate.day
    local sBest
    for _, tP in ipairs(C.Periodes) do
        local iDebut, iFin = Parse(tP.debut), Parse(tP.fin)
        if iDebut and iFin then
            local bDedans
            if iDebut <= iFin then
                bDedans = iNow >= iDebut and iNow <= iFin
            else   -- a cheval sur le nouvel an
                bDedans = iNow >= iDebut or iNow <= iFin
            end
            if bDedans then sBest = tP.id end
        end
    end
    return sBest
end

-- Date et heure francaises (table comme os.date("*t")), quel que soit le fuseau du serveur :
-- heure d'ete du dernier dimanche de mars au dernier dimanche d'octobre, a 1 h UTC.
local function DernierDimanche(iAnnee, iMois)
    local d = os.date("!*t", os.time({ year = iAnnee, month = iMois, day = 31, hour = 12 }))
    return 31 - (d.wday - 1)
end

function SunsetSaisons:Maintenant()
    local t = os.time()
    local u = os.date("!*t", t)
    local iCode = u.month * 10000 + u.day * 100 + u.hour
    local iEte = 30000 + DernierDimanche(u.year, 3) * 100 + 1
    local iHiver = 100000 + DernierDimanche(u.year, 10) * 100 + 1
    return os.date("!*t", t + ((iCode >= iEte and iCode < iHiver) and 7200 or 3600))
end

function SunsetSaisons:PeriodeValide(sId)
    for _, tP in ipairs(C.Periodes) do
        if tP.id == sId then return true end
    end
    return false
end

-- "" hors periode
function SunsetSaisons:Periode()
    return GetGlobalString("SunsetSaisons.Periode", "")
end

function SunsetSaisons:Actif()
    return self:Periode() ~= ""
end

-- Saison du decor : "automne", "hiver" ou nil hors periode
function SunsetSaisons:Saison()
    local sId = self:Periode()
    if sId == "" then return nil end
    for _, tP in ipairs(C.Periodes) do
        if tP.id == sId then return tP.saison end
    end
end

-- Sol enneige ? (resultat d'une trace vers le sol) Herbe, terre, sable et trottoirs.
-- Marche aussi cote serveur, ou les textures de saison n'existent pas : on lit le type du sol.
local tSols = { [MAT_GRASS] = true, [MAT_DIRT] = true, [MAT_SAND] = true, [MAT_SNOW] = true, [MAT_FOLIAGE] = true }

function SunsetSaisons:SurNeige(tr)
    if tr.HitNormal.z < 0.7 then return false end
    if tSols[tr.MatType] then return true end
    local s = string.lower(tr.HitTexture or "")
    return string.find(s, "sidewalk", 1, true) ~= nil or string.find(s, "pavement", 1, true) ~= nil
end

-- Herbe, terre ou neige, sans les trottoirs : le sol ou l'on fabrique une boule avec la touche E.
-- En plus (10/12/2026) :
--  * dehors seulement : le ciel doit etre au-dessus du point vise (pas de boule dans un batiment,
--    meme sur un sol dont le type est mal regle dans la carte) ;
--  * rien sur le trajet du regard : E sur une caisse, un meuble, un PNJ... sert a l'objet, meme
--    quand il n'a pas de collision (modele manquant) et que la trace file jusqu'au sol derriere.
local vCiel = Vector(0, 0, 4000)
local vBoiteMin, vBoiteMax = Vector(-8, -8, -8), Vector(8, 8, 8)
local tIgnores = { gmod_hands = true, predicted_viewmodel = true, viewmodel = true }

function SunsetSaisons:SurHerbe(tr)
    if tr.HitNormal.z < 0.7 or tSols[tr.MatType] ~= true then return false end

    local vSol = tr.HitPos + tr.HitNormal * 4
    local trCiel = util.TraceLine({ start = vSol, endpos = vSol + vCiel, mask = MASK_SOLID_BRUSHONLY })
    if trCiel.Hit and not trCiel.HitSky then return false end

    for _, e in ipairs(ents.FindAlongRay(tr.StartPos, tr.HitPos, vBoiteMin, vBoiteMax)) do
        if IsValid(e) and not e:IsPlayer() and not e:IsWeapon() and not tIgnores[e:GetClass()] then
            local sMdl = e:GetModel()
            if sMdl and string.sub(sMdl, -4) == ".mdl" then return false end
        end
    end

    return true
end

function SunsetSaisons:Carte()
    return self.Cartes[game.GetMap()]
end

function SunsetSaisons:PeutEditer(pPlayer)
    if not IsValid(pPlayer) then return true end   -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.RangsEdition[string.lower(pPlayer:GetUserGroup() or "")] == true
end

function SunsetSaisons:Log(sFmt, ...)
    MsgC(Color(230, 140, 40), "[Automne] ", color_white, string.format(sFmt, ...) .. "\n")
end

