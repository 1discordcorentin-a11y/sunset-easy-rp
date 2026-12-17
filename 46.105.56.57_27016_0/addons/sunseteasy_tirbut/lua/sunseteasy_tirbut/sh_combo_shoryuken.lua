-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combo_shoryuken.lua
--[[
    SunsetEasyRP - Combo : Shoryuken
    Garde, direct du gauche, direct du droit (la tete de la victime part en
    arriere a chaque coup), puis accroupi et uppercut saute en vrille, genou
    gauche leve : la victime part a la verticale et retombe du ciel plus loin.
]]--

local K = SunsetTirBut.Combo
local CS = SunsetTirBut.Config.Shoryuken
local HB = K.HauteurBassin
local Cle = K.Cle

local GARDE = { hz = HB - 2, brasAv = 55, coude = 115, bras = 10, buste = -5, jambes = { 15, 25 }, torsion = 0 }
local function Garde(v)
    local t = table.Copy(GARDE)
    for k, x in pairs(v or {}) do t[k] = x end
    return t
end

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.coup1 = T.saisie + CS.Garde
    T.coup2 = T.coup1 + CS.Coup
    T.accroupi = T.coup2 + CS.Coup
    T.impact = T.accroupi + CS.Accroupi       -- le poing touche le menton
    T.sommet = T.impact + CS.Montee
    T.sol = T.sommet + CS.Chute
    T.debout = T.sol + CS.Reception
    T.finTireur = T.debout + CS.PoseApres
    T.impactsCoups = { T.coup1 + CS.CoupImpact, T.coup2 + CS.CoupImpact }
    return T
end

-- Vrille : un tour complet pendant la montee
local function Tour(T, t)
    if t <= T.impact then return 0 end
    if t >= T.sommet then return 360 end
    local f = (t - T.impact) / (T.sommet - T.impact)
    return 360 * (1 - (1 - f) * (1 - f))
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    Cle(c, T.coup1, Garde())
    -- Direct du gauche : l'epaule droite recule
    Cle(c, T.coup1 + CS.CoupImpact, Garde({ brasAvG = 100, coudeG = 0, brasG = -10, torsion = -15 }))
    Cle(c, T.coup2, Garde())
    -- Direct du droit
    Cle(c, T.coup2 + CS.CoupImpact, Garde({ brasAvD = 100, coudeD = 0, brasD = -10, torsion = 25 }))
    Cle(c, T.accroupi, Garde())
    -- Accroupi, bras droit arme en bas, buste tourne pour prendre de l'elan
    Cle(c, T.impact - 0.06, { hz = HB - 11, jambes = { 55, 95 }, brasAvD = -25, coudeD = 30, torsion = -35, buste = -18 })
    -- Le poing monte dans le menton, genou gauche leve
    Cle(c, T.impact, { hz = HB + 6, hanche = 5, genou = 10, hancheG = 70, genouG = 100,
        brasAvD = 80, coudeD = 10, brasD = -15, torsion = 0, buste = 0 })
    -- Sommet : bras droit tendu vers le ciel
    Cle(c, T.sommet, { mode = "freine", hz = HB + 45, brasAvD = 178, coudeD = 0, brasD = 0, brasAvG = 20, coudeG = 90,
        hanche = 10, genou = 15, hancheG = 80, genouG = 110 })
    -- Retombe accroupi
    Cle(c, T.sol, { mode = "chute", hz = HB - 6, jambes = { 40, 70 }, brasAvD = 40, coudeD = 30, brasAvG = 20, coudeG = 60 })
    Cle(c, T.debout, { hz = HB, jambes = { 0, 0 }, brasAv = 0, bras = 0, coude = 0 })
    Cle(c, T.finTireur, {})
    return c
end

local function ClesVictime(T)
    local D = CS.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})
    Cle(c, T.coup1, { brasAv = 20, coude = 50 })
    -- Chaque coup : la tete part en arriere, le buste suit
    for _, Tc in ipairs({ T.coup1, T.coup2 }) do
        local Ti = Tc + CS.CoupImpact
        Cle(c, Ti - 0.02, {})
        Cle(c, Ti + 0.05, { hx = D + 2, tete = -35, buste = 12 })
        Cle(c, Tc + CS.Coup, { hx = D + 1, tete = -8, buste = 3 })
    end
    -- Sonnee, bras baisses : c'est cette pose que reprend le ragdoll
    Cle(c, T.impact - 0.06, { tete = -10, buste = 0, brasAv = 10, coude = 30, jambes = { 5, 10 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

K.Enregistrer("shoryuken", {
    cfg = CS,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    Tour = Tour,
    Vitesse = function(s) return K.Vecteur(s, CS.Vitesse.av, CS.Vitesse.gauche, CS.Vitesse.haut) end,
    Place = {},
    Evenements = function(T)
        local tEv = {}
        for _, Ti in ipairs(T.impactsCoups) do
            tEv[#tEv + 1] = { t = Ti, son = CS.SonsCoup[math.random(#CS.SonsCoup)], qui = "V", volume = 80, ton = math.random(100, 115), secousse = 2 }
        end
        tEv[#tEv + 1] = { t = T.impact - 0.1, son = CS.SonUppercut, qui = "T", ton = 120 }
        tEv[#tEv + 1] = { t = T.sol, son = CS.SonReception, qui = "T" }
        return tEv
    end,
})

