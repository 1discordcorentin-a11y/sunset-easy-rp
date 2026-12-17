-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/sh_combos.lua
--[[
    SunsetEasyRP - Combos (retourne, lancer du marteau, Shoryuken, suplex, home run)
    Partage : moteur commun des animations a deux pantins

    Chaque combo (fichiers sh_combo_*.lua) decrit seulement son deroule et ses
    images cles ; ce moteur en tire, a partir de la meme horloge et des memes
    donnees des deux cotes, la place et la posture des deux pantins. Le serveur
    sait donc ou se trouve la victime au moment du coup et y pose son ragdoll,
    identique au pantin que voient les joueurs.

    Reperes : A = pied du tireur pendant l'action (au sol), av = du tireur vers
    la victime, gauche = sa gauche. Une cle donne le bassin (hx en avant de A,
    hy a gauche, hz au-dessus du sol), l'orientation du corps (p : + = penche en
    avant, - = en arriere ; y : tourne a gauche ; r : roulis) et la posture
    (SunsetTirBut.ChampsPose, en degres).

    Definition d'un combo (SunsetTirBut.Combo.Enregistrer) :
      cfg            table de reglages (sh_config.lua) : DistancePrise,
                     VitesseApproche, camera, HauteurLibre...
      yawVictime     orientation de la victime par rapport au tireur (180 = face
                     a lui, 0 = dos a lui)
      Temps(dA)      deroule ; doit donner T.saisie (fin de l'approche),
                     T.impact (le ragdoll part) et T.finTireur
      ClesTireur(T), ClesVictime(T)
      vol            nom d'un instant de T : de la jusqu'a T.impact, la victime
                     suit une parabole jusqu'a PointFrappe(s)
      Tour(T, t)     rotation sur place (degres) ajoutee au tireur, et a la
                     victime si victimeTourne (elle tourne alors autour de A)
      Vitesse(s)     vitesse du ragdoll au coup, pour une force x1
      Evenements(T)  sons { t, son, qui = "T"/"V", volume, ton, secousse }
      Place          traces a verifier { av, gauche, haut, msg } depuis A
      Accessoire     objet dans la main droite { modele, de, a, prise }
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.Combo = SunsetTirBut.Combo or {}
local K = SunsetTirBut.Combo
K.Types = K.Types or {}

local vHaut = Vector(0, 0, 1)
local HB = 38 -- hauteur du bassin d'un joueur debout

local tChamps = { "hx", "hy", "hz", "p", "y", "r" }
for _, s in ipairs(SunsetTirBut.ChampsPose) do tChamps[#tChamps + 1] = s end
K.Champs = tChamps
K.HauteurBassin = HB

function K.Enregistrer(sType, def)
    def.type = sType
    def.yawVictime = def.yawVictime or 180
    K.Types[sType] = def
end

-- Ajoute une cle ; raccourcis : brasAv / bras / coude = les deux bras,
-- jambes = { hanches, genoux } des deux cotes. Une valeur donnee pour un seul
-- cote (brasAvG...) l'emporte sur le raccourci.
local tRaccourcis = {
    brasAv = { "brasAvG", "brasAvD" },
    bras = { "brasG", "brasD" },
    coude = { "coudeG", "coudeD" },
}
function K.Cle(tCles, t, v)
    v.t = t
    for sCourt, tCotes in pairs(tRaccourcis) do
        if v[sCourt] ~= nil then
            for _, s in ipairs(tCotes) do
                if v[s] == nil then v[s] = v[sCourt] end
            end
            v[sCourt] = nil
        end
    end
    if v.jambes then
        if v.hanche == nil then v.hanche = v.jambes[1] end
        if v.hancheG == nil then v.hancheG = v.jambes[1] end
        if v.genou == nil then v.genou = v.jambes[2] end
        if v.genouG == nil then v.genouG = v.jambes[2] end
        v.jambes = nil
    end
    tCles[#tCles + 1] = v
end

-- Cle de depart : debout, bras le long du corps
function K.Debout(tCles, t, hx, v)
    v = v or {}
    v.hx, v.hy, v.hz, v.p, v.y, v.r = hx or 0, 0, HB, 0, 0, 0
    for _, s in ipairs(SunsetTirBut.ChampsPose) do
        if v[s] == nil then v[s] = 0 end
    end
    K.Cle(tCles, t, v)
end

function K.Completer(tCles)
    return SunsetTirBut.CompleterCles(tCles, tChamps)
end

function K.Etat(tCles, t, tSortie)
    return SunsetTirBut.Interpoler(tCles, t, tChamps, tSortie)
end

-- Point du repere de la scene, tourne de fOrbite degres autour de A
local function Point(s, hx, hy, hz, fOrbite)
    local x, y = hx, hy
    if fOrbite ~= 0 then
        local a = math.rad(fOrbite)
        local c, si = math.cos(a), math.sin(a)
        x, y = hx * c - hy * si, hx * si + hy * c
    end
    return s.prise + s.av * x + s.gauche * y + vHaut * hz
end
K.Point = Point

--------------------------------------------------------------------------------
-- Scene : s.type, s.prise, s.yaw, s.dureeApproche doivent etre remplis
--------------------------------------------------------------------------------
function K.Preparer(s)
    local def = K.Types[s.type]
    s.def = def
    local ang = Angle(0, s.yaw, 0)
    s.av = ang:Forward()
    s.gauche = -ang:Right()
    s.T = def.Temps(s.dureeApproche)
    s.clesT = K.Completer(def.ClesTireur(s.T))
    s.clesV = K.Completer(def.ClesVictime(s.T))
    if def.vol then
        local e = K.Etat(s.clesV, s.T[def.vol])
        local fOrbite = def.victimeTourne and def.Tour and def.Tour(s.T, s.T[def.vol]) or 0
        s.posLacher = Point(s, e.hx, e.hy, e.hz, fOrbite)
        s.posFrappe = def.PointFrappe(s)
    end
    local eFin = K.Etat(s.clesT, s.T.finTireur)
    s.posFinTireur = Point(s, eFin.hx, eFin.hy, 0, 0)
end

local function Tour(s, t)
    return s.def.Tour and s.def.Tour(s.T, t) or 0
end

-- Bassin, angles et posture du tireur a l'instant t
function K.Tireur(s, t, tSortie)
    local e = K.Etat(s.clesT, t, tSortie)
    local bassin = Point(s, e.hx, e.hy, e.hz, 0)
    return bassin, Angle(e.p, s.yaw + e.y + Tour(s, t), e.r), e
end

-- Bassin, angles et posture de la victime a l'instant t (en vol : parabole
-- jusqu'au point de frappe)
function K.Victime(s, t, tSortie)
    local def, T = s.def, s.T
    local e = K.Etat(s.clesV, t, tSortie)
    local fOrbite = def.victimeTourne and Tour(s, math.min(t, T.impact)) or 0
    local ang = Angle(e.p, s.yaw + def.yawVictime + e.y + fOrbite, e.r)
    if not def.vol or t < T[def.vol] then
        return Point(s, e.hx, e.hy, e.hz, fOrbite), ang, e
    end
    local D = T.impact - T[def.vol]
    if D <= 0 then return s.posFrappe, ang, e end
    local tau = math.min(t, T.impact) - T[def.vol]
    local g = def.cfg.Gravite or 600
    local v0 = (s.posFrappe - s.posLacher) / D + vHaut * (0.5 * g * D)
    return s.posLacher + v0 * tau - vHaut * (0.5 * g * tau * tau), ang, e
end

-- Origine du modele pour un bassin et des angles donnes (pivot au bassin)
function K.Origine(bassin, ang)
    return bassin - ang:Up() * HB
end

-- Direction de la jambe droite du tireur (bassin -> pied) pour une cle
function K.DirectionJambe(s, e)
    local p, h = math.rad(e.p), math.rad(e.hanche)
    local avCorps = s.av * math.cos(p) - vHaut * math.sin(p)
    local hautCorps = s.av * math.sin(p) + vHaut * math.cos(p)
    return -hautCorps * math.cos(h) + avCorps * math.sin(h)
end

-- Vitesse dans le repere de la scene (av, gauche, haut)
function K.Vecteur(s, fAv, fGauche, fHaut)
    return s.av * (fAv or 0) + s.gauche * (fGauche or 0) + vHaut * (fHaut or 0)
end

