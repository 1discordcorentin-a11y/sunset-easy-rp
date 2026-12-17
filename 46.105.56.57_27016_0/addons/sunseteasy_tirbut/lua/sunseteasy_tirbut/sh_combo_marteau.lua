-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combo_marteau.lua
--[[
    SunsetEasyRP - Combo : lancer du marteau
    Le tireur se baisse, attrape la victime par les chevilles et la bascule tete
    en bas, puis tourne sur lui-meme de plus en plus vite : la victime monte a
    l'horizontale autour de lui. Il la lache : elle part en spirale, sur sa
    gauche (sens de rotation).
]]--

local K = SunsetTirBut.Combo
local CM = SunsetTirBut.Config.Marteau
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.attrape = T.saisie + CM.Attrape
    T.bascule = T.attrape + CM.Bascule
    T.impact = T.bascule + CM.DureeTours       -- lacher
    T.finTours = T.impact + CM.Freinage
    T.finTireur = T.finTours + CM.PoseApres
    return T
end

-- Rotation sur place : acceleree jusqu'au lacher, puis un dernier tour freine
-- qui le ramene face a son axe de depart
local function Tour(T, t)
    local fTours = 360 * CM.Tours
    if t <= T.bascule then return 0 end
    if t <= T.impact then
        local f = (t - T.bascule) / CM.DureeTours
        return fTours * f * f
    end
    if t <= T.finTours then
        local f = (t - T.impact) / CM.Freinage
        return fTours + 360 * (1 - (1 - f) * (1 - f))
    end
    return fTours + 360
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Accroupi, les mains aux chevilles
    Cle(c, T.attrape, { hx = 8, hz = HB - 8, buste = -45, brasAv = 35, coude = 0, jambes = { 40, 70 } })
    -- Se redresse en levant les chevilles au-dessus de ses epaules
    Cle(c, T.bascule, { hx = 0, hz = HB, buste = 8, brasAv = 110, jambes = { 0, 0 } })
    -- Pendant les tours : bras tendus, penche en arriere pour faire contrepoids
    Cle(c, T.bascule + CM.DureeTours * 0.4, { brasAv = 85, buste = 15, p = -5, jambes = { 10, 20 } })
    Cle(c, T.impact, { brasAv = 80, buste = 18, p = -8 })
    -- Lacher : bras qui s'ouvrent, puis retour au calme
    Cle(c, T.impact + 0.15, { brasAv = 60, bras = 50, buste = 5, p = 0 })
    Cle(c, T.finTours, { brasAv = 0, bras = 0, buste = 0, jambes = { 0, 0 } })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime face au tireur ; basculee en arriere elle a la tete vers l'exterieur,
-- les pieds dans les mains du tireur
local function ClesVictime(T)
    local c = {}
    K.Debout(c, 0, CM.DistancePrise)
    Cle(c, T.saisie, {})
    Cle(c, T.attrape, { brasAv = 40, coude = 30, buste = -5 })
    -- Pendue tete en bas
    Cle(c, T.bascule, { hx = 33, hz = HB - 8, p = -160, brasAv = 160, bras = 20, coude = 10, buste = 0, tete = -20 })
    -- Monte a l'horizontale avec la vitesse
    Cle(c, T.bascule + CM.DureeTours * 0.4, { hx = 52, hz = HB + 14, p = -105, brasAv = 170 })
    Cle(c, T.impact, { hx = 52, hz = HB + 22, p = -90, brasAv = 175, bras = 15 })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- Place autour de lui pour faire tourner la victime
local tPlace = {}
for i = 0, 7 do
    local a = math.rad(i * 45)
    tPlace[#tPlace + 1] = { av = math.cos(a) * CM.Rayon, gauche = math.sin(a) * CM.Rayon, haut = 50,
        msg = "Pas assez de place autour de toi pour faire tourner ce joueur." }
end

K.Enregistrer("marteau", {
    cfg = CM,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    Tour = Tour,
    victimeTourne = true,
    -- Au lacher, la rotation est revenue a l'axe de depart : la victime est
    -- devant et file vers la gauche
    Vitesse = function(s) return K.Vecteur(s, CM.Vitesse.av, CM.Vitesse.gauche, CM.Vitesse.haut) end,
    Place = tPlace,
    Evenements = function(T)
        local tEv = { { t = T.attrape, son = CM.SonAttrape, qui = "V" } }
        for n = 1, CM.Tours - 1 do
            tEv[#tEv + 1] = { t = T.bascule + CM.DureeTours * math.sqrt(n / CM.Tours), son = CM.SonTour, qui = "V", ton = 85 + n * 10 }
        end
        tEv[#tEv + 1] = { t = T.impact - 0.05, son = CM.SonLacher, qui = "V", volume = 80, ton = 110 }
        return tEv
    end,
})

