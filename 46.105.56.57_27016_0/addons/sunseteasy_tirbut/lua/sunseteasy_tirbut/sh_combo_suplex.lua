-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combo_suplex.lua
--[[
    SunsetEasyRP - Combo : suplex allemand
    Le tireur passe derriere la victime (elle lui tourne le dos), la ceinture
    par la taille, flechit, la souleve et bascule en pont arriere : la tete de
    la victime est plantee dans le sol derriere lui, et elle rebondit au loin
    comme une balle. Il tient le pont un instant, puis se releve.
]]--

local K = SunsetTirBut.Combo
local CX = SunsetTirBut.Config.Suplex
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.ceinture = T.saisie + CX.Ceinture
    T.flexion = T.ceinture + CX.Flexion
    T.p1 = T.flexion + CX.Pont / 3
    T.p2 = T.p1 + CX.Pont / 3
    T.impact = T.p2 + CX.Pont / 3             -- la tete touche le sol
    T.tenu = T.impact + CX.Tenu
    T.debout = T.tenu + CX.Releve
    T.finTireur = T.debout + CX.PoseApres
    return T
end

-- Pour garder les pieds a plat quand le corps bascule de p degres, la hanche
-- se plie d'autant (jambes a la verticale)
local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Bras autour de la taille
    Cle(c, T.ceinture, { brasAv = 45, coude = 15, bras = -8, buste = -5 })
    Cle(c, T.flexion, { hz = HB - 6, jambes = { 35, 70 }, buste = -10 })
    -- Souleve (sur la pointe des pieds), puis cambre en arriere jusqu'au sol
    Cle(c, T.p1, { mode = "lineaire", hz = HB + 6, p = -15, hanche = -15, hancheG = -15, genou = 0, genouG = 0, buste = 5 })
    Cle(c, T.p2, { mode = "lineaire", hz = HB + 4, p = -60, hanche = -60, hancheG = -60, genou = 20, genouG = 20, buste = 30 })
    Cle(c, T.impact, { mode = "lineaire", hx = -5, hz = HB - 8, p = -120, hanche = -95, hancheG = -95, genou = 60, genouG = 60, buste = 45 })
    -- Tient le pont, lache, puis se redresse
    Cle(c, T.tenu, { brasAv = 20, bras = 30, coude = 10 })
    Cle(c, T.tenu + CX.Releve * 0.5, { hx = -3, hz = HB - 4, p = -55, hanche = -50, hancheG = -50, genou = 30, genouG = 30, buste = 20 })
    Cle(c, T.debout, { hx = 0, hz = HB, p = 0, jambes = { 0, 0 }, buste = 0, brasAv = 0, bras = 0, coude = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime dos au tireur (meme orientation que lui) : p < 0 = basculee en
-- arriere, par-dessus lui
local function ClesVictime(T)
    local c = {}
    K.Debout(c, 0, CX.DistancePrise)
    Cle(c, T.saisie, {})
    Cle(c, T.ceinture, { brasAv = 25, coude = 40, tete = -10 })
    Cle(c, T.flexion, {})
    -- Arc au-dessus du tireur, dos en premier, jusqu'a la tete au sol
    Cle(c, T.p1, { mode = "lineaire", hx = CX.DistancePrise - 2, hz = HB + 14, p = -12, jambes = { 10, 25 }, brasAv = 50, bras = 30 })
    Cle(c, T.p2, { mode = "lineaire", hx = 0, hz = HB + 34, p = -75, brasAv = 100, bras = 40 })
    Cle(c, T.impact, { mode = "lineaire", hx = -30, hz = HB - 7, p = -150, brasAv = 150, bras = 30, jambes = { 10, 20 }, tete = 0 })
    Cle(c, T.finTireur + 1, {})
    return c
end

K.Enregistrer("suplex", {
    cfg = CX,
    yawVictime = 0,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    -- Rebondit vers l'arriere du tireur, et vers le haut
    Vitesse = function(s) return K.Vecteur(s, CX.Vitesse.av, CX.Vitesse.gauche, CX.Vitesse.haut) end,
    Place = {
        { av = -CX.PlaceDerriere, haut = 20, msg = "Pas assez de place derriere toi pour le suplex." },
    },
    Evenements = function(T)
        return {
            { t = T.ceinture, son = CX.SonCeinture, qui = "V" },
            { t = T.p1, son = CX.SonSouleve, qui = "V", ton = 90 },
            { t = T.impact, son = CX.SonSol, qui = "T", volume = 90, ton = 90, secousse = 6 },
        }
    end,
})

