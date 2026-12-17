-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_tirbut.lua
--[[
    SunsetEasyRP - Tir au but
    Partage : deroule, posture de frappe, rotations, blocage des joueurs en scene
]]--

SunsetTirBut = SunsetTirBut or {}
local C = SunsetTirBut.Config

-- Champs de posture des pantins (cf. le squelette dans cl_tirbut.lua)
SunsetTirBut.ChampsPose = {
    "buste", "torsion", "tete",
    "brasAvG", "brasG", "coudeG",
    "brasAvD", "brasD", "coudeD",
    "hanche", "genou", "hancheG", "genouG",
}

-- SUNSET PERF 29/10/2026 : capture du 28/10 23h47 (74 joueurs) : le StartCommand
-- plus bas coute 0,065 ms/tick cote serveur (chaque commande de chaque joueur),
-- pour un GetNW2Bool presque toujours faux. Cote serveur, sv_tirbut.lua, seul a
-- ecrire ce NW2Bool, en tient une copie dans SunsetTirBut.tOccupe : lecture de
-- table. Tant que sv_tirbut.lua n'annonce pas sa copie (bMiroirOccupe), et cote
-- client, c'est le NW2Bool comme avant. Meme reponse dans tous les cas.
local TB = SunsetTirBut

-- Joueur pris dans une scene (tireur ou victime), vrai des deux cotes
function SunsetTirBut.Occupe(ply)
    if TB.bMiroirOccupe then return IsValid(ply) and TB.tOccupe[ply] == true end
    return IsValid(ply) and ply:GetNW2Bool("SunsetTirBut_Occupe", false)
end

-- Cible possible : un joueur en vie ou un PNJ (pour tester sans second joueur)
function SunsetTirBut.CibleValide(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() then return ent:Alive() end
    if not ent:IsNPC() then return false end
    -- La vie des PNJ n'est pas envoyee aux clients : seul le serveur la verifie
    return CLIENT or ent:Health() > 0
end

--------------------------------------------------------------------------------
-- Deroule d'une scene, en secondes depuis son debut
--------------------------------------------------------------------------------
function SunsetTirBut.Temps(dureeCourse)
    local T = {}
    T.course = C.Preparation
    T.frappe = T.course + dureeCourse
    T.impact = T.frappe + C.Armer + C.Frappe * C.ImpactDansFrappe
    T.finFrappe = T.frappe + C.Armer + C.Frappe + C.Accompagner + C.Retour
    T.finTireur = T.finFrappe + C.PoseApres
    return T
end

-- Posture de frappe a k secondes du debut de l'armement (images cles de la config)
local tClesPose
local function ClesPose()
    if tClesPose then return tClesPose end
    local tDurees = {
        armer = C.Armer,
        frappe = C.Armer + C.Frappe,
        accompagner = C.Armer + C.Frappe + C.Accompagner,
        retour = C.Armer + C.Frappe + C.Accompagner + C.Retour,
    }
    tClesPose = {}
    for i, cle in ipairs(C.Pose) do
        local t = isstring(cle.t) and tDurees[cle.t] or cle.t or 0
        tClesPose[i] = table.Copy(cle)
        tClesPose[i].t = t
    end
    return tClesPose
end

local tChamps = { "hanche", "genou", "genouG", "buste", "brasG", "brasD" }

function SunsetTirBut.Pose(k, tSortie)
    local cles = ClesPose()
    tSortie = tSortie or {}
    local a, b = cles[1], cles[#cles]
    if k <= a.t then b = a
    elseif k >= b.t then a = b
    else
        for i = 1, #cles - 1 do
            if k >= cles[i].t and k <= cles[i + 1].t then
                a, b = cles[i], cles[i + 1]
                break
            end
        end
    end
    local f = 0
    if b.t > a.t then
        f = (k - a.t) / (b.t - a.t)
        f = f * f * (3 - 2 * f)
    end
    for _, s in ipairs(tChamps) do
        tSortie[s] = Lerp(f, a[s] or 0, b[s] or 0)
    end
    return tSortie
end

--------------------------------------------------------------------------------
-- Images cles generiques : chaque cle { t = ..., champ = valeur } ; un champ
-- absent reprend la valeur de la cle precedente. mode sur une cle, pour le
-- segment qui y mene : "chute" accelere (gravite), "freine" part vite et
-- ralentit, "lineaire" vitesse constante ; sinon depart et arrivee adoucis.
--------------------------------------------------------------------------------
function SunsetTirBut.CompleterCles(cles, tChampsListe)
    local prec
    for _, c in ipairs(cles) do
        for _, f in ipairs(tChampsListe) do
            if c[f] == nil then c[f] = prec and prec[f] or 0 end
        end
        prec = c
    end
    return cles
end

function SunsetTirBut.Interpoler(cles, t, tChampsListe, tSortie)
    tSortie = tSortie or {}
    local a, b = cles[1], cles[#cles]
    if t <= a.t then b = a
    elseif t >= b.t then a = b
    else
        for i = 1, #cles - 1 do
            if t >= cles[i].t and t <= cles[i + 1].t then
                a, b = cles[i], cles[i + 1]
                break
            end
        end
    end
    local f = 0
    if b.t > a.t then
        f = (t - a.t) / (b.t - a.t)
        if b.mode == "chute" then f = f * f
        elseif b.mode == "freine" then f = 1 - (1 - f) * (1 - f)
        elseif b.mode ~= "lineaire" then f = f * f * (3 - 2 * f) end
    end
    for _, s in ipairs(tChampsListe) do
        tSortie[s] = Lerp(f, a[s] or 0, b[s] or 0)
    end
    return tSortie
end

--------------------------------------------------------------------------------
-- Rotations dans le monde (formule de Rodrigues), independantes des axes locaux
-- des os : on sait toujours dans quel sens tourner un membre.
--------------------------------------------------------------------------------

-- Matrice de rotation de deg degres autour de l'axe (unitaire) passant par pivot
function SunsetTirBut.MatriceRotation(axe, deg, pivot)
    local a = math.rad(deg)
    local c, s = math.cos(a), math.sin(a)
    local t = 1 - c
    local x, y, z = axe.x, axe.y, axe.z

    local r11, r12, r13 = t * x * x + c,     t * x * y - s * z, t * x * z + s * y
    local r21, r22, r23 = t * x * y + s * z, t * y * y + c,     t * y * z - s * x
    local r31, r32, r33 = t * x * z - s * y, t * y * z + s * x, t * z * z + c

    local px, py, pz = pivot.x, pivot.y, pivot.z
    local tx = px - (r11 * px + r12 * py + r13 * pz)
    local ty = py - (r21 * px + r22 * py + r23 * pz)
    local tz = pz - (r31 * px + r32 * py + r33 * pz)

    return Matrix({
        { r11, r12, r13, tx },
        { r21, r22, r23, ty },
        { r31, r32, r33, tz },
        { 0, 0, 0, 1 },
    })
end

-- Sens (+1 / -1) dans lequel tourner autour de axe pour amener la direction de
-- vers la direction vers (une rotation positive pousse de vers axe x de)
function SunsetTirBut.Sens(axe, de, vers)
    return axe:Cross(de):Dot(vers) >= 0 and 1 or -1
end

-- Rotation qui amene de vers vers, de deg degres autour de axe
function SunsetTirBut.Tourner(axe, de, vers, deg, pivot)
    return SunsetTirBut.MatriceRotation(axe, SunsetTirBut.Sens(axe, de, vers) * deg, pivot)
end

--------------------------------------------------------------------------------
-- Joueurs en scene : ni deplacement, ni tir, ni changement d'arme
--------------------------------------------------------------------------------
hook.Add("StartCommand", "SunsetTirBut_Bloquer", function(ply, cmd)
    if TB.bMiroirOccupe then
        if not TB.tOccupe[ply] then return end -- joueur toujours valide ici
    elseif not SunsetTirBut.Occupe(ply) then
        return
    end
    cmd:ClearMovement()
    cmd:ClearButtons()
end)

hook.Add("PlayerSwitchWeapon", "SunsetTirBut_Bloquer", function(ply)
    if SunsetTirBut.Occupe(ply) then return true end
end)

