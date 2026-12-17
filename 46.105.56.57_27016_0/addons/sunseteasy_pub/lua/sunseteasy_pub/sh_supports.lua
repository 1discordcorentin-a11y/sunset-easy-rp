-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/sunseteasy_pub/sh_supports.lua
--[[
    Sunset EasyRP - PUBLICITES
    Supports (partage) : dimensions, structure, collisions, placement,
    liens imgur, droits.

    Repere local d'une pub : +X = cote affiche (vers les passants),
    +Y = gauche vue de face, +Z = haut. Origine :
      mur  -> sur le mur, au centre de l'image
      mat  -> au sol, au pied du mat
      toit -> sur le toit, au pied de la structure
    Toutes les images sont en 16:9 : un meme lien va sur tous les supports.

    /!\ Les emplacements de sv_emplacements.lua ont ete calcules avec ces
    dimensions (volume libre, pas d'arbre ni de fenetre) : si tu les
    agrandis, verifie les pubs deja posees.
]]--

SunsetPub = SunsetPub or {}

SunsetPub.Supports = {
    mat  = { Nom = "Mat au sol",       W = 256, H = 144, Bas = 150, Epaisseur = 12, Marge = 6 },
    mur  = { Nom = "Support mural",    W = 160, H = 90,  Epaisseur = 4,  Marge = 5 },
    toit = { Nom = "Panneau sur toit", W = 420, H = 236, Bas = 110, Epaisseur = 10, Marge = 8 },
}
SunsetPub.Ordre = { "mat", "mur", "toit" }

-- Couleurs de la structure (gris neutres : jamais de blanc pur, HDR)
local COL_CADRE  = Color(38, 40, 46)
local COL_ALU    = Color(150, 153, 160)
local COL_POTEAU = Color(105, 108, 114)
local COL_SOMBRE = Color(62, 64, 70)
local COL_SPOT   = Color(30, 31, 35)

local ANG0 = Angle(0, 0, 0)

-- Echelle par pub (slider du tool) : 50 % a 150 %, par pas de 5 %.
function SunsetPub.Taille(n)
    n = math.Clamp(tonumber(n) or 1, 0.5, 1.5)
    return math.Round(n * 20) / 20
end

-- =====================================================
--  Geometrie
-- =====================================================

local function boite(t, x, y, z, sx, sy, sz, col, bDetail, ang)
    t[#t + 1] = {
        pos = Vector(x, y, z), taille = Vector(sx, sy, sz),
        col = col, detail = bDetail, ang = ang or ANG0,
    }
end

-- Cadre alu en relief autour d'une image de centre (x, 0, cz).
-- nSens = 1 : face vers +X, -1 : face vers -X.
local function baguettes(t, x, cz, W, H, m, nSens)
    local e = 2
    local px = x + nSens * e / 2
    boite(t, px, 0, cz + H / 2 + m / 2, e, W + 2 * m, m, COL_ALU, true)
    boite(t, px, 0, cz - H / 2 - m / 2, e, W + 2 * m, m, COL_ALU, true)
    boite(t, px,  W / 2 + m / 2, cz, e, m, H, COL_ALU, true)
    boite(t, px, -W / 2 - m / 2, cz, e, m, H, COL_ALU, true)
end

-- Bras horizontal (de x0 a x1, a la hauteur z) termine par un projecteur
-- incline de nPitch degres.
local function spot(t, x0, x1, y, z, s, nPitch)
    boite(t, (x0 + x1) / 2, y, z, math.abs(x1 - x0), 2.5 * s, 2.5 * s, COL_SOMBRE, true)
    boite(t, x1, y, z - 2 * s, 8 * s, 12 * s, 5 * s, COL_SPOT, true, Angle(nPitch, 0, 0))
end

local function construire(sType, s)
    local def = SunsetPub.Supports[sType]
    local W, H, m = def.W * s, def.H * s, def.Marge * s
    local T = def.Epaisseur * s
    local g = { W = W, H = H, boites = {}, faces = {}, convexes = {} }
    local b = g.boites

    if sType == "mur" then
        boite(b, T / 2, 0, 0, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T, 0, W, H, m, 1)
        for _, y in ipairs({ -W / 4, W / 4 }) do
            spot(b, 0, 26 * s, y, H / 2 + m + 8 * s, s, -35)
        end
        g.faces[1] = { pos = Vector(T + 0.8, 0, 0), ang = Angle(0, 0, 0) }
        g.convexes[1] = { Vector(0, -(W / 2 + m), -(H / 2 + m)), Vector(T + 2, W / 2 + m, H / 2 + m) }
        g.mins = Vector(-1, -(W / 2 + m + 2), -(H / 2 + m + 2))
        g.maxs = Vector(32 * s, W / 2 + m + 2, H / 2 + m + 16 * s)

    elseif sType == "mat" then
        local PB = def.Bas * s
        local cz = PB + H / 2
        local haut = PB + H + m
        boite(b, 0, 0, 1.5 * s, 36 * s, 36 * s, 3 * s, COL_SOMBRE)
        boite(b, 0, 0, (PB + 4) / 2, 12 * s, 12 * s, PB + 4, COL_POTEAU)
        boite(b, 0, 0, cz, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T / 2, cz, W, H, m, 1)
        baguettes(b, -T / 2, cz, W, H, m, -1)
        -- deux projecteurs au-dessus de chaque face
        for _, nSens in ipairs({ 1, -1 }) do
            for _, y in ipairs({ -W / 4, W / 4 }) do
                spot(b, nSens * T / 2, nSens * (T / 2 + 30 * s), y, haut + 1.5 * s, s, -35 * nSens)
            end
        end
        g.faces[1] = { pos = Vector(T / 2 + 0.8, 0, cz), ang = Angle(0, 0, 0) }
        g.faces[2] = { pos = Vector(-(T / 2 + 0.8), 0, cz), ang = Angle(0, 180, 0) }
        g.convexes[1] = { Vector(-7 * s, -7 * s, 0), Vector(7 * s, 7 * s, PB) }
        g.convexes[2] = { Vector(-(T / 2 + 2), -(W / 2 + m), PB - m), Vector(T / 2 + 2, W / 2 + m, haut) }
        g.mins = Vector(-(T / 2 + 40 * s), -(W / 2 + m + 4), 0)
        g.maxs = Vector(T / 2 + 40 * s, W / 2 + m + 4, haut + 12 * s)

    elseif sType == "toit" then
        local PB = def.Bas * s
        local cz = PB + H / 2
        local haut = PB + H + m
        local xp = -(T / 2 + 5 * s) -- poteaux juste derriere le panneau
        boite(b, 0, 0, cz, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T / 2, cz, W, H, m, 1)
        -- structure arriere : 3 poteaux + 2 traverses + jambes de force
        local hj = PB + H * 0.35
        local lj = math.sqrt((45 * s) ^ 2 + hj ^ 2)
        local aj = Angle(-math.deg(math.asin(hj / lj)), 0, 0)
        for _, y in ipairs({ -(W / 2 - 24 * s), 0, W / 2 - 24 * s }) do
            boite(b, xp, y, haut / 2, 10 * s, 10 * s, haut, COL_POTEAU)
            boite(b, xp - 22.5 * s, y, hj / 2, lj, 6 * s, 6 * s, COL_POTEAU, false, aj)
        end
        for _, z in ipairs({ PB + 15 * s, haut - 15 * s }) do
            boite(b, xp, 0, z, 8 * s, W - 40 * s, 6 * s, COL_POTEAU)
        end
        -- passerelle d'entretien devant + 3 projecteurs vers le haut
        boite(b, T / 2 + 17 * s, 0, PB - 10 * s, 34 * s, W + 2 * m, 3 * s, COL_SOMBRE)
        for _, y in ipairs({ -W / 3, 0, W / 3 }) do
            spot(b, T / 2 + 34 * s, T / 2 + 42 * s, y, PB - 7 * s, s, 40)
        end
        g.faces[1] = { pos = Vector(T / 2 + 0.8, 0, cz), ang = Angle(0, 0, 0) }
        g.convexes[1] = { Vector(-(T / 2 + 2), -(W / 2 + m), PB - m), Vector(T / 2 + 2, W / 2 + m, haut) }
        g.convexes[2] = { Vector(T / 2, -(W / 2 + m), PB - 12 * s), Vector(T / 2 + 34 * s, W / 2 + m, PB - 8 * s) }
        g.convexes[3] = { Vector(xp - 5 * s, -(W / 2 - 19 * s), 0), Vector(xp + 5 * s, W / 2 - 19 * s, haut) }
        g.mins = Vector(xp - 55 * s, -(W / 2 + m + 4), 0)
        g.maxs = Vector(T / 2 + 50 * s, W / 2 + m + 4, haut + 4)
    end

    return g
end

local tCache = {}

-- Geometrie d'un support a une taille donnee (cachee : la meme table sert
-- a toutes les pubs identiques).
function SunsetPub.Geometrie(sType, nTaille)
    if not SunsetPub.Supports[sType] then return nil end
    local s = SunsetPub.Taille(nTaille)
    local sCle = sType .. ":" .. s
    if not tCache[sCle] then tCache[sCle] = construire(sType, s) end
    return tCache[sCle]
end

-- =====================================================
--  Placement (tool + fantome client)
-- =====================================================

-- Renvoie pos, ang (ou nil, nil, raison) pour poser sType la ou vise ply.
function SunsetPub.Placement(ply, tr, sType)
    if not SunsetPub.Supports[sType] then return nil, nil, "Support inconnu." end
    if not tr or not tr.Hit or tr.HitSky then return nil, nil, "Vise une surface." end

    local n = tr.HitNormal
    if sType == "mur" then
        if math.abs(n.z) > 0.3 then return nil, nil, "Vise un mur." end
        local nh = Vector(n.x, n.y, 0)
        nh:Normalize()
        return tr.HitPos + nh * 0.2, Angle(0, nh:Angle().y, 0)
    end

    if n.z < 0.7 then return nil, nil, "Vise le sol ou le toit." end
    -- la pub se tourne vers l'admin qui la pose (pas de 5 degres)
    local nYaw = (ply:GetPos() - tr.HitPos):Angle().y
    return tr.HitPos, Angle(0, math.Round(nYaw / 5) * 5, 0)
end

-- =====================================================
--  Liens imgur
-- =====================================================

-- Lien imgur (ou lien direct .png/.jpg) -> lien direct vers l'image,
-- ou nil + raison.
function SunsetPub.NormaliserLien(sBrut)
    local s = string.Trim(tostring(sBrut or ""))
    if s == "" then return nil, "lien vide" end
    if not string.find(s, "^https?://") then s = "https://" .. s end

    local sHote, sChemin = string.match(s, "^https?://([^/]+)(/.*)$")
    if not sHote then return nil, "lien invalide" end
    sHote = string.lower(sHote)
    -- sans ?parametres ni #ancre (gsub renvoie 2 valeurs : passer par un local)
    local sPropre = string.gsub(sChemin, "[%?#].*$", "")
    sChemin = sPropre

    if sHote == "imgur.com" or sHote == "www.imgur.com" or sHote == "m.imgur.com" or sHote == "i.imgur.com" then
        if string.find(sChemin, "^/a/") or string.find(sChemin, "^/gallery/") or string.find(sChemin, "^/t/") then
            return nil, "album ou galerie imgur : ouvre l'image et copie l'adresse de l'image"
        end
        local sId, sExt = string.match(sChemin, "^/(%w+)%.?(%w*)$")
        if not sId then return nil, "lien imgur non reconnu" end
        sExt = string.lower(sExt)
        if sExt ~= "png" and sExt ~= "jpg" and sExt ~= "jpeg" then sExt = "png" end
        return "https://i.imgur.com/" .. sId .. "." .. sExt
    end

    local sBas = string.lower(sChemin)
    if not string.find(sBas, "%.png$") and not string.find(sBas, "%.jpe?g$") then
        return nil, "le lien doit finir par .png ou .jpg"
    end
    return "https://" .. sHote .. sChemin
end

-- =====================================================
--  Droits
-- =====================================================

function SunsetPub.PeutEditer(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    local tGroupes = SunsetPub.Config and SunsetPub.Config.Groupes or {}
    return tGroupes[ply:GetUserGroup()] == true
end

