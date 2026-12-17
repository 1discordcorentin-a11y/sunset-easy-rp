-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combo_homerun.lua
--[[
    SunsetEasyRP - Combo : home run
    Le tireur attrape la victime par les epaules, flechit et la lance en l'air
    devant lui (elle fait un salto arriere). Un pied-de-biche apparait dans sa
    main (modele seul, aucune arme donnee) : il arme sur l'epaule, frappe a
    l'horizontale quand elle redescend, et l'envoie en cloche sur sa gauche.
]]--

local K = SunsetTirBut.Combo
local CH = SunsetTirBut.Config.HomeRun
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.empoigne = T.saisie + CH.Empoigne
    T.lacher = T.empoigne + CH.Soulever
    T.impact = T.lacher + CH.Vol               -- la batte touche la victime
    T.garde = T.lacher + 0.25                  -- batte armee sur l'epaule
    T.elan = math.max(T.garde, T.impact - CH.Elan)
    T.finSwing = T.impact + CH.Accompagner
    T.pose = T.finSwing + CH.Pose
    T.debout = T.pose + CH.Retour
    T.finTireur = T.debout + CH.PoseApres
    return T
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Empoigne les epaules, flechit, lance vers le haut
    Cle(c, T.empoigne, { brasAv = 60, coude = 30, buste = -8 })
    Cle(c, T.empoigne + CH.Soulever * 0.4, { hz = HB - 6, jambes = { 30, 60 }, brasAv = 55, coude = 60, buste = -12 })
    Cle(c, T.lacher, { hz = HB + 2, jambes = { 0, 0 }, brasAv = 150, coude = 10, buste = 8 })
    -- Garde : buste tourne a droite, batte sur l'epaule droite, bras gauche en travers
    Cle(c, T.garde, { hz = HB - 2, jambes = { 15, 25 }, buste = -5, torsion = -80,
        brasAvD = 60, coudeD = 110, brasD = 0, brasAvG = 70, coudeG = 100, brasG = -35 })
    Cle(c, T.elan, {})
    -- Frappe : le buste pivote, les bras se tendent devant
    Cle(c, T.impact, { mode = "lineaire", torsion = 0, brasAvD = 90, coudeD = 0, brasAvG = 85, coudeG = 10, brasG = -20, buste = 0 })
    -- Accompagne vers la gauche, puis admire son coup
    Cle(c, T.finSwing, { mode = "freine", torsion = 100, brasAvD = 75, coudeD = 20, brasAvG = 70, coudeG = 30, brasG = -10, buste = 5 })
    Cle(c, T.pose, {})
    Cle(c, T.debout, { hz = HB, torsion = 0, brasAv = 0, bras = 0, coude = 0, jambes = { 0, 0 }, buste = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime face au tireur : lancee en l'air, salto arriere, redescend sur la batte
local function ClesVictime(T)
    local D = CH.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})
    Cle(c, T.empoigne, { hx = D - 1, buste = -15, brasAv = 25, coude = 30 })
    Cle(c, T.empoigne + CH.Soulever * 0.4, { hz = HB - 2 })
    Cle(c, T.lacher, { hx = D + 2, hz = HB + 24, p = -15, buste = 0, brasAv = 60, bras = 30, jambes = { 10, 30 } })
    -- En boule au moment de la frappe, apres un tour complet
    Cle(c, T.impact, { p = -360, brasAv = 40, bras = 50, coude = 20, jambes = { 30, 60 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- La batte (bras droit tendu devant, depuis l'epaule droite) passe la
local function PointFrappe(s)
    return K.Point(s, CH.PointFrappe.av, CH.PointFrappe.gauche, CH.PointFrappe.haut, 0)
end

K.Enregistrer("homerun", {
    cfg = CH,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    vol = "lacher",
    PointFrappe = PointFrappe,
    -- La batte balaie de droite a gauche : la victime part sur la gauche, en cloche
    Vitesse = function(s) return K.Vecteur(s, CH.Vitesse.av, CH.Vitesse.gauche, CH.Vitesse.haut) end,
    Place = {},
    Accessoire = { modele = CH.Batte, de = "garde", a = "debout", prise = CH.PriseBatte },
    Evenements = function(T)
        return {
            { t = T.empoigne, son = CH.SonEmpoigne, qui = "V" },
            { t = T.lacher, son = CH.SonLancer, qui = "V", ton = 90 },
            { t = T.impact - 0.12, son = SunsetTirBut.Config.SonFrappe, qui = "T", ton = 80 },
            { t = T.impact, son = CH.SonBatte, qui = "V", volume = 90, ton = 95, secousse = 4 },
        }
    end,
})

