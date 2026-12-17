-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/cl_ambiance.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : nuit, brouillard, ciel, filtre, sons

    De l'annonce a la fin des resultats (SPurge:Ambiance), en fondu :
      - nuit : le serveur assombrit l'eclairage de la carte (engine.LightStyle), ici on recharge les
        lightmaps une fois a chaque changement (petit a-coup voulu, a l'annonce et a la fin) ;
      - brouillard epais et sombre (remplace celui d'Halloween de sunseteasy_automn, qui s'efface) ;
      - ciel assombri, filtre de couleur terne et un peu rouge ;
      - sirene, cris de zombies au loin de temps en temps.
]]--

local P = SunsetPurge
local A = P.Config.Ambiance
local S = P.Config.Sons
local L = P.Config.LuneDeSang

local fFondu = 0
local fLune = 0          -- fondu de la lune de sang (0 = nuit normale, 1 = tout rouge)
local bNuitAppliquee = false
local sStyleVu = "m"

-- ---------------------------------------------------------------------------
-- Nuit : les lightmaps sont recalculees avec le style de lumiere pose par le serveur
-- ---------------------------------------------------------------------------
local function RechargerLumieres()
    if not A.Nuit then return end
    render.RedownloadAllLightmaps(true)
end

-- ---------------------------------------------------------------------------
-- Ciel : $color des 6 faces du ciel de la carte (remis a l'identique a la fin)
-- Les couleurs d'origine sont gardees dans SunsetPurge (survivent a un rechargement du fichier en
-- pleine purge : sinon on relevait le ciel deja assombri comme « origine » et il restait noir).
-- Un $color absent se lit (0, 0, 0) : on le traite comme (1, 1, 1), la couleur normale.
-- ---------------------------------------------------------------------------
P.CielOrig = P.CielOrig or {}
local tCielOrig = P.CielOrig
local function MateriauxCiel()
    local cv = GetConVar("sv_skyname")
    local sSky = cv and cv:GetString() or ""
    if sSky == "" then return {} end
    local tOut = {}
    for _, sBase in ipairs({ sSky, sSky .. "_hdr" }) do
        for _, sFace in ipairs({ "bk", "dn", "ft", "lf", "rt", "up" }) do
            local m = Material("skybox/" .. sBase .. sFace)
            if m and not m:IsError() then tOut[#tOut + 1] = m end
        end
    end
    return tOut
end

local tCielMats = {}
-- couleur du ciel : nuit (A.Ciel), qui vire au rouge pendant la lune de sang (L.Ciel)
local function TeinterCiel()
    local fx, fy, fz = Lerp(fLune, A.Ciel.x, L.Ciel.x), Lerp(fLune, A.Ciel.y, L.Ciel.y), Lerp(fLune, A.Ciel.z, L.Ciel.z)
    for _, m in ipairs(tCielMats) do
        local o = tCielOrig[m:GetName()]
        if o then m:SetVector("$color", Vector(o.x * fx, o.y * fy, o.z * fz)) end
    end
end

local function AssombrirCiel(b)
    if b then
        tCielMats = MateriauxCiel()
        for _, m in ipairs(tCielMats) do
            local sNom = m:GetName()
            if not tCielOrig[sNom] then
                local v = m:GetVector("$color")
                tCielOrig[sNom] = (v and not v:IsZero()) and v or Vector(1, 1, 1)
            end
        end
        TeinterCiel()
    else
        for _, m in ipairs(MateriauxCiel()) do
            m:SetVector("$color", tCielOrig[m:GetName()] or Vector(1, 1, 1))
        end
        for k in pairs(tCielOrig) do tCielOrig[k] = nil end
        tCielMats = {}
    end
end

-- fichier recharge apres la fin d'une purge alors que le ciel etait encore assombri : on le rend
if not P:Ambiance() and next(tCielOrig) then AssombrirCiel(false) end

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
local cvVolume = CreateClientConVar("sunset_purge_sons", "1", true, false, "Sons de la purge (sirene, cris) : 0 = coupes", 0, 1)

function P:JouerSon(sQuel)
    if not cvVolume:GetBool() then return end
    if sQuel == "sirene" then
        if S.SireneURL and S.SireneURL ~= "" then
            sound.PlayURL(S.SireneURL, "noblock", function(st) if IsValid(st) then st:SetVolume(0.8) st:Play() end end)
        else
            surface.PlaySound(S.Sirene)
        end
    elseif sQuel == "fin" then
        surface.PlaySound(S.Fin)
    elseif sQuel == "boss" then
        surface.PlaySound(S.Boss)
    elseif sQuel == "ravito" then
        surface.PlaySound(S.Ravitaillement)
    elseif sQuel == "lune" then
        surface.PlaySound(S.Sirene)
        surface.PlaySound(S.Lune)
    elseif sQuel == "cible" then
        surface.PlaySound(S.Cible)
    end
end

local fProchainCri = 0
local function Cris()
    if not cvVolume:GetBool() or #S.Cris == 0 then return end
    if CurTime() < fProchainCri then return end
    fProchainCri = CurTime() + math.Rand(S.CrisIntervalle[1], S.CrisIntervalle[2])
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- un cri qui vient d'une direction au hasard, assez loin
    local v = ply:GetPos() + Angle(0, math.random(0, 359), 0):Forward() * math.random(600, 1400) + Vector(0, 0, 60)
    sound.Play(S.Cris[math.random(#S.Cris)], v, 90, math.random(85, 105), 0.7)
end

-- ---------------------------------------------------------------------------
-- Dehors / dedans (comme StormFox 2) : le filtre de nuit s'adoucit a l'interieur
-- 4 fois par seconde, un trait vers le haut depuis les yeux : le ciel = dehors
-- ---------------------------------------------------------------------------
local fDehors, bDehors, fProchainDehors = 1, true, 0
local tTrCiel = { mask = MASK_SOLID_BRUSHONLY }
local vCiel = Vector(0, 0, 4000)
local function Dehors()
    local fNow = CurTime()
    if fNow >= fProchainDehors then
        fProchainDehors = fNow + 0.25
        local v = EyePos()
        tTrCiel.start, tTrCiel.endpos = v, v + vCiel
        local tr = util.TraceLine(tTrCiel)
        bDehors = tr.HitSky or not tr.Hit
    end
    fDehors = math.Approach(fDehors, bDehors and 1 or 0, FrameTime() * 1.5)
end

-- ---------------------------------------------------------------------------
-- Boucle
-- ---------------------------------------------------------------------------
local fProchainCiel = 0
hook.Add("Think", "SunsetPurge:Ambiance", function()
    local bAmb = P:Ambiance()
    local fCible = bAmb and 1 or 0
    if bAmb ~= bNuitAppliquee then
        bNuitAppliquee = bAmb
        AssombrirCiel(bAmb)
    end
    -- eclairage general de la carte change (debut, fin, purge_nuit) : on le recharge, un peu plus
    -- tard car le style de lumiere du serveur peut arriver apres la variable globale. Avec un
    -- light_environment, le serveur ne touche que la lumiere du ciel : rien a recharger.
    local sStyle = GetGlobalString("SPurge:Style", "m")
    if sStyle ~= sStyleVu then
        sStyleVu = sStyle
        timer.Simple(1, RechargerLumieres)
    end
    if bAmb then Dehors() end
    if bAmb and P:Phase() == P.PHASE_PURGE then Cris() end
    -- lune de sang : fondu en 2 s, ciel recolore 10 fois par seconde pendant le fondu seulement
    local fLuneCible = (bAmb and P:Lune()) and 1 or 0
    if fLune ~= fLuneCible then
        fLune = math.Approach(fLune, fLuneCible, FrameTime() * 0.5)
        if bAmb and (fLune == fLuneCible or CurTime() >= fProchainCiel) then
            fProchainCiel = CurTime() + 0.1
            TeinterCiel()
        end
    end
    if fFondu == fCible then return end
    fFondu = math.Approach(fFondu, fCible, FrameTime() * A.Fondu)
end)

-- Arrivee en pleine purge : lightmaps faites avec la nuit (le Think s'en charge au 1er passage)
hook.Add("InitPostEntity", "SunsetPurge:Ambiance", function()
    bNuitAppliquee = false
end)

-- ---------------------------------------------------------------------------
-- Brouillard
-- ---------------------------------------------------------------------------
local B = A.Brouillard
local function Brume(fScale)
    if fFondu <= 0.001 then return end
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(B.debut * fScale)
    render.FogEnd(Lerp(fFondu, 12000, B.fin) * fScale)
    render.FogMaxDensity(B.densite * fFondu)
    local LB = L.Brouillard
    render.FogColor(Lerp(fLune, B.couleur[1], LB[1]), Lerp(fLune, B.couleur[2], LB[2]), Lerp(fLune, B.couleur[3], LB[3]))
    return true
end

hook.Add("SetupWorldFog", "SunsetPurge:Brume", function()
    return Brume(1)
end)

hook.Add("SetupSkyboxFog", "SunsetPurge:Brume", function(fScale)
    return Brume(fScale)
end)

-- Ciel noye dans la brume (facon Silent Hill) : le ciel de la carte est recouvert de la couleur du
-- brouillard (C.Ambiance.CielBrume = 1 : entierement, 0 : ciel de nuit visible). Sans ca, le
-- brouillard clair efface le decor lointain mais laisse un ciel sombre au-dessus : ca jure.
hook.Add("PostDraw2DSkyBox", "SunsetPurge:CielBrume", function()
    local fA = fFondu * (A.CielBrume or 0)
    if fA <= 0.01 then return end
    local LB = L.Brouillard
    render.OverrideDepthEnable(true, false)
    cam.Start2D()
        surface.SetDrawColor(Lerp(fLune, B.couleur[1], LB[1]), Lerp(fLune, B.couleur[2], LB[2]), Lerp(fLune, B.couleur[3], LB[3]), 255 * fA)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    cam.End2D()
    render.OverrideDepthEnable(false, false)
end)

-- ---------------------------------------------------------------------------
-- Filtre de couleur (une table reutilisee)
-- ---------------------------------------------------------------------------
local tMod = {}
hook.Add("RenderScreenspaceEffects", "SunsetPurge:Filtre", function()
    if fFondu <= 0.01 then return end
    -- a l'interieur, filtre a 45 % : les pieces eclairees ne sont pas noyees dans la nuit
    local fForce = fFondu * (0.45 + 0.55 * fDehors)
    for k, v in pairs(A.Filtre) do
        local fBase = (k == "$pp_colour_contrast" or k == "$pp_colour_colour") and 1 or 0
        tMod[k] = Lerp(fForce, fBase, v)
    end
    if fLune > 0 then tMod["$pp_colour_addr"] = tMod["$pp_colour_addr"] + L.Rouge * fLune end
    DrawColorModify(tMod)
end)

function P:FonduAmbiance()
    return fFondu
end

