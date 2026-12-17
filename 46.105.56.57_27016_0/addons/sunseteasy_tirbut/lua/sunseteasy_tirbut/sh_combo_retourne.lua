-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combo_retourne.lua
--[[
    SunsetEasyRP - Combo : coup de pied retourne
    Saisie par les epaules, deux genoux dans le ventre, lancer juste au-dessus
    du tireur, retourne acrobatique : la victime part derriere lui.
]]--

local K = SunsetTirBut.Combo
local CR = SunsetTirBut.Config.Retourne
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.genou1 = T.saisie + CR.Saisie
    T.genou2 = T.genou1 + CR.Genou
    T.soulever = T.genou2 + CR.Genou
    T.lacher = T.soulever + CR.Soulever
    T.impact = T.lacher + CR.Vol
    T.saut = math.max(T.lacher, T.impact - CR.Saut)
    T.chute = T.impact + CR.Accompagner
    T.sol = T.chute + CR.Chute
    T.releve = T.sol + CR.AuSol
    T.debout = T.releve + CR.Releve
    T.finTireur = T.debout + CR.PoseApres
    T.impactsGenou = { T.genou1 + CR.GenouImpact, T.genou2 + CR.GenouImpact }
    return T
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)

    -- Saisie puis deux coups de genou droit, les mains sur les epaules
    for _, Tg in ipairs({ T.genou1, T.genou2 }) do
        local Ti = Tg + CR.GenouImpact
        Cle(c, Tg, { hz = HB, hanche = 0, genou = 0, genouG = 5, buste = -8, brasAv = 60, coude = 30 })
        Cle(c, Ti, { hz = HB + 2, hanche = 95, genou = 115, genouG = 12, buste = 4, brasAv = 50, coude = 45 })
        Cle(c, Ti + 0.06, {})
        Cle(c, Tg + CR.Genou, { hz = HB, hanche = 0, genou = 0, genouG = 5, buste = -8, brasAv = 60, coude = 30 })
    end

    -- Flexion, puis lancer au-dessus de la tete
    Cle(c, T.soulever + CR.Soulever * 0.4, { hz = HB - 6, jambes = { 30, 60 }, brasAv = 55, coude = 60, buste = -12 })
    Cle(c, T.lacher, { hz = HB + 2, jambes = { 0, 0 }, brasAv = 165, coude = 10, buste = 12 })

    -- Appel, saut en basculant en arriere : jambe gauche d'abord, puis la droite
    -- fouette par-dessus (ciseau)
    Cle(c, T.saut, { hz = HB - 6, jambes = { 35, 70 }, brasAv = 25, bras = 30, coude = 30, buste = -10 })
    Cle(c, T.saut + (T.impact - T.saut) * 0.5, { hx = -3, hz = HB + 16, p = -45, hanche = 5, genou = 30,
        hancheG = 100, genouG = 25, brasAv = 20, bras = 60, coude = 20, buste = 0 })
    Cle(c, T.impact, { hx = -6, hz = HB + 24, p = -95, hanche = 125, genou = 5, hancheG = 40, genouG = 30,
        brasAv = 0, bras = 80, coude = 15, buste = 5 })
    Cle(c, T.chute, { hx = -8, hz = HB + 21, p = -100, hanche = 145, genou = 5, hancheG = 25, genouG = 20 })

    -- Retombe sur le dos, puis se releve d'un coup de reins
    Cle(c, T.sol, { mode = "chute", hx = -10, hz = 10, p = -90, jambes = { 25, 30 }, bras = 65, buste = 0 })
    Cle(c, T.releve, {})
    Cle(c, T.releve + CR.Releve * 0.4, { hz = 14, p = -110, jambes = { 115, 110 }, brasAv = 150, bras = 20, coude = 60 })
    Cle(c, T.releve + CR.Releve * 0.75, { hz = HB + 4, p = -20, jambes = { 45, 80 }, brasAv = 40, bras = 30, coude = 30 })
    Cle(c, T.debout, { hz = HB, p = 0, jambes = { 0, 0 }, brasAv = 0, bras = 0, coude = 0, buste = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime tournee vers le tireur : pour elle, p > 0 = penchee vers lui
local function ClesVictime(T)
    local D = CR.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})

    -- Tiree vers le tireur et pliee en avant ; chaque genou la souleve et la plie
    Cle(c, T.genou1, { hx = D - 1, buste = -40, tete = 15, brasAv = 15, coude = 10 })
    for _, Tg in ipairs({ T.genou1, T.genou2 }) do
        local Ti = Tg + CR.GenouImpact
        Cle(c, Ti - 0.02, {})
        Cle(c, Ti + 0.05, { hx = D + 1, hz = HB + 5, buste = -62, tete = 25, jambes = { 25, 45 }, brasAv = 45, coude = 85 })
        Cle(c, Tg + CR.Genou, { hx = D - 1, hz = HB, buste = -48, tete = 18, jambes = { 10, 20 }, brasAv = 35, coude = 75 })
    end

    -- Soulevee puis lancee : elle bascule tete la premiere au-dessus du tireur
    Cle(c, T.soulever + CR.Soulever * 0.4, { hz = HB - 2, p = 5 })
    Cle(c, T.lacher, { hx = 14, hz = 72, p = 35, buste = -20, tete = 10, brasAv = 20, coude = 40, jambes = { 15, 30 } })
    -- Au moment du retourne : a plat, face vers le sol, corps droit (c'est la
    -- pose que reprend le ragdoll)
    Cle(c, T.impact, { p = 90, buste = 0, tete = 0, brasAv = 0, bras = 30, coude = 10, jambes = { 0, 0 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- Le pied du tireur, d'apres sa pose au moment du retourne
local function PointFrappe(s)
    local e = K.Etat(s.clesT, s.T.impact)
    local bassin = K.Point(s, e.hx, e.hy, e.hz, 0)
    return bassin + K.DirectionJambe(s, e) * CR.LongueurJambe + Vector(0, 0, CR.EpaisseurVictime)
end

K.Enregistrer("retourne", {
    cfg = CR,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    vol = "lacher",
    PointFrappe = PointFrappe,
    Vitesse = function(s) return K.Vecteur(s, -CR.ForceArriere, 0, CR.ForceHaut) end,
    Place = {
        { av = -CR.PlaceDerriere, haut = 100, depuis = 90, msg = "Pas assez de place derriere toi." },
    },
    Evenements = function(T)
        local tEv = {}
        for _, Ti in ipairs(T.impactsGenou) do
            tEv[#tEv + 1] = { t = Ti, son = CR.SonsGenou[math.random(#CR.SonsGenou)], qui = "V", volume = 80, ton = math.random(95, 105), secousse = 3 }
        end
        tEv[#tEv + 1] = { t = T.lacher, son = CR.SonLancer, qui = "V", ton = 90 }
        tEv[#tEv + 1] = { t = T.impact - 0.08, son = SunsetTirBut.Config.SonFrappe, qui = "T", ton = 90 }
        tEv[#tEv + 1] = { t = T.sol, son = CR.SonChute, qui = "T", secousse = 2 }
        return tEv
    end,
})

