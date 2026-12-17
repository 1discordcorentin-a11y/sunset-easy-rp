-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_ambiance.lua
--[[
    SunsetEasyRP - Saisons
    Client : brume, filtre de couleur, ciel teinte

    Reglages melanges en fondu (Config.Fondu) :
      - automne : brume chaude, filtre leger, ciel dore (fin de brume calee juste avant la
        coupure d'affichage (farz) de rp_rockford_v2b pour l'adoucir) ;
      - halloween (par-dessus) : brume grise-verte plus epaisse, filtre plus sombre et
        desature, ciel crepusculaire violet ;
      - hiver : brume froide, ciel gris clair, couleurs un peu lavees ;
      - tempete de neige (par-dessus l'hiver) : brume blanche tres proche ;
      - crepuscule (le temps d'un feu d'artifice) : ciel, brume et filtre tombent vers la nuit.
]]--

local C = SunsetSaisons.Config
local H = C.Halloween
local fFondu = 0          -- 0 = decor eteint, 1 = actif
local fNuit = 0           -- 0 = automne, 1 = halloween
local fTempete = 0        -- 0 = temps normal, 1 = tempete de neige (hiver)
local fCrep = 0           -- 0 = jour, 1 = crepuscule (feu d'artifice)
local fFinCrep = 0
local CR = C.Noel.Crepuscule
local tCielOrig = {}
local tMod = {}
local SIDES = { "bk", "dn", "ft", "lf", "rt", "up" }
local tBrume = { couleur = { 0, 0, 0 } }

local function BrouillardAutomne()
    if SunsetSaisons.bHiver then return C.Hiver.Brouillard end
    local tCarte = SunsetSaisons:Carte()
    return (tCarte and tCarte.brouillard) or C.Brouillard
end

local function TeinteAutomne()
    if SunsetSaisons.bHiver then return C.Hiver.Ciel.teinte end
    local tCarte = SunsetSaisons:Carte()
    return (tCarte and tCarte.ciel and tCarte.ciel.teinte) or C.Ciel.teinte
end

-- reglages du moment (melange automne / halloween)
local function Brouillard()
    local a, h = BrouillardAutomne(), H.Brouillard
    tBrume.debut = Lerp(fNuit, a.debut, h.debut)
    tBrume.fin = Lerp(fNuit, a.fin, h.fin)
    tBrume.densite = Lerp(fNuit, a.densite, h.densite)
    for i = 1, 3 do tBrume.couleur[i] = Lerp(fNuit, a.couleur[i], h.couleur[i]) end
    if fTempete > 0 then
        local b = C.Hiver.Tempete.Brouillard
        tBrume.debut = Lerp(fTempete, tBrume.debut, b.debut)
        tBrume.fin = Lerp(fTempete, tBrume.fin, b.fin)
        tBrume.densite = Lerp(fTempete, tBrume.densite, b.densite)
        for i = 1, 3 do tBrume.couleur[i] = Lerp(fTempete, tBrume.couleur[i], b.couleur[i]) end
    end
    if fCrep > 0 then
        local b = CR.Brouillard
        tBrume.debut = Lerp(fCrep, tBrume.debut, b.debut)
        tBrume.fin = Lerp(fCrep, tBrume.fin, b.fin)
        tBrume.densite = Lerp(fCrep, tBrume.densite, b.densite)
        for i = 1, 3 do tBrume.couleur[i] = Lerp(fCrep, tBrume.couleur[i], b.couleur[i]) end
    end
    return tBrume
end

local function Teinte()
    local a, h = TeinteAutomne(), H.Ciel.teinte
    local n = CR.Ciel
    return Vector(Lerp(fCrep, Lerp(fNuit, a.x, h.x), n.x), Lerp(fCrep, Lerp(fNuit, a.y, h.y), n.y), Lerp(fCrep, Lerp(fNuit, a.z, h.z), n.z))
end

local tCielCache
local function MateriauxCiel()
    if tCielCache and next(tCielCache) then return tCielCache end
    local cv = GetConVar("sv_skyname")
    local sSky = cv and cv:GetString() or ""
    if sSky == "" then return {} end
    local tNoms = { sSky }
    if string.EndsWith(sSky, "_hdr") then
        tNoms[2] = string.sub(sSky, 1, -5)
    else
        tNoms[2] = sSky .. "_hdr"
    end
    local tOut = {}
    for _, sBase in ipairs(tNoms) do
        for _, sSide in ipairs(SIDES) do
            local sName = "skybox/" .. sBase .. sSide
            local mat = Material(sName)
            if mat and not mat:IsError() then tOut[sName] = mat end
        end
    end
    tCielCache = tOut
    return tOut
end

-- ---------------------------------------------------------------------------
-- Skybox Halloween : on echange les textures des 6 faces du ciel de la carte (meme convention
-- bk/dn/ft/lf/rt/up), on retire la version HDR compressee de la carte (sinon le moteur l'utilise
-- en HDR) et on etire les faces laterales comme le VMT d'origine du skybox ("scale 1 2").
-- Tout est remis a l'identique en sortant d'Halloween. Skybox absent (pas telecharge) : on
-- garde le ciel de la carte, teinte en violet.
-- ---------------------------------------------------------------------------
local tSkyOrig = {}
local bSkybox = false
local fProchainEssai = 0

local function SkyboxDisponible()
    local sNom = H.Ciel.skybox
    return sNom and sNom ~= "" and file.Exists("materials/skybox/" .. sNom .. "bk.vtf", "GAME")
end

local function PoserSkybox()
    local sNom = H.Ciel.skybox
    for sName, mat in pairs(MateriauxCiel()) do
        local sFace = string.sub(sName, -2)
        tSkyOrig[sName] = {
            base = mat:GetTexture("$basetexture"),
            hdrb = mat:GetTexture("$hdrbasetexture"),
            hdrc = mat:GetTexture("$hdrcompressedtexture"),
            m = mat:GetMatrix("$basetexturetransform"),
        }
        local sTex = "skybox/" .. sNom .. sFace
        mat:SetTexture("$basetexture", sTex)
        mat:SetTexture("$hdrbasetexture", sTex)
        if tSkyOrig[sName].hdrc then mat:SetUndefined("$hdrcompressedtexture") end
        local m = Matrix()
        if sFace ~= "up" and sFace ~= "dn" then m:Scale(Vector(1, 2, 1)) end
        mat:SetMatrix("$basetexturetransform", m)
    end
    bSkybox = true
end

local function RetirerSkybox()
    for sName, t in pairs(tSkyOrig) do
        local mat = Material(sName)
        if t.base then mat:SetTexture("$basetexture", t.base) end
        if t.hdrb then mat:SetTexture("$hdrbasetexture", t.hdrb) end
        if t.hdrc then mat:SetTexture("$hdrcompressedtexture", t.hdrc) end
        mat:SetMatrix("$basetexturetransform", t.m or Matrix())
    end
    tSkyOrig = {}
    bSkybox = false
end

local function AppliquerCiel()
    local vT = Teinte()
    for sName, mat in pairs(MateriauxCiel()) do
        if not tCielOrig[sName] then
            tCielOrig[sName] = mat:GetVector("$color") or Vector(1, 1, 1)
        end
        local o = tCielOrig[sName]
        if bSkybox then
            mat:SetVector("$color", H.Ciel.couleur or Vector(1, 1, 1))
        else
            mat:SetVector("$color", Vector(o.x * Lerp(fFondu, 1, vT.x), o.y * Lerp(fFondu, 1, vT.y), o.z * Lerp(fFondu, 1, vT.z)))
        end
    end
end

hook.Add("Think", "SunsetSaisons:Ambiance", function()
    local fCible = SunsetSaisons.bActif and 1 or 0
    local bHalloween = SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween"
    local fCibleNuit = bHalloween and 1 or 0
    -- le skybox change d'un coup (la brume, elle, arrive en fondu)
    local bVeutSkybox = bHalloween and fNuit >= 0.5
    if bVeutSkybox and not bSkybox and CurTime() > fProchainEssai then
        fProchainEssai = CurTime() + 10
        if SkyboxDisponible() then
            PoserSkybox()
            AppliquerCiel()
        end
    elseif not bVeutSkybox and bSkybox then
        RetirerSkybox()
        AppliquerCiel()
    end
    local fCibleTempete = (SunsetSaisons.bHiver and GetGlobalBool("SunsetSaisons.Tempete", false)) and 1 or 0
    local fCibleCrep = (SunsetSaisons.bHiver and CurTime() < fFinCrep) and 1 or 0
    if fFondu == fCible and fNuit == fCibleNuit and fTempete == fCibleTempete and fCrep == fCibleCrep then return end
    fFondu = math.Approach(fFondu, fCible, FrameTime() * C.Fondu)
    fNuit = math.Approach(fNuit, fCibleNuit, FrameTime() * C.Fondu)
    fTempete = math.Approach(fTempete, fCibleTempete, FrameTime() * C.Fondu * 0.4)
    fCrep = math.Approach(fCrep, fCibleCrep, FrameTime() / CR.Fondu)
    AppliquerCiel()
end)

function SunsetSaisons:Nuit()
    return fNuit * fFondu
end

function SunsetSaisons:Tempete()
    return fTempete
end

-- La nuit tombe jusqu'a l'instant fFin (CurTime), puis le jour revient en fondu
function SunsetSaisons:Crepuscule(fFin)
    fFinCrep = fFin
end

-- ---------------------------------------------------------------------------
-- Brume
-- ---------------------------------------------------------------------------
-- Purge d'Halloween (sunseteasy_purge) en cours : son brouillard remplace celui-ci
local function PurgeAmbiance()
    return SunsetPurge and SunsetPurge.Ambiance and SunsetPurge:Ambiance()
end

local function Brume(fScale)
    if fFondu <= 0.001 or not SunsetSaisons.CV.brouillard:GetBool() or PurgeAmbiance() then return end
    local b = Brouillard()
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(b.debut * fScale)
    render.FogEnd(b.fin * fScale)
    render.FogMaxDensity(b.densite * fFondu)
    render.FogColor(b.couleur[1], b.couleur[2], b.couleur[3])
    return true
end

hook.Add("SetupWorldFog", "SunsetSaisons:Brume", function()
    return Brume(1)
end)

hook.Add("SetupSkyboxFog", "SunsetSaisons:Brume", function(fScale)
    return Brume(fScale)
end)

-- ---------------------------------------------------------------------------
-- Filtre de couleur
-- ---------------------------------------------------------------------------
hook.Add("RenderScreenspaceEffects", "SunsetSaisons:Filtre", function()
    if fFondu <= 0.01 or not SunsetSaisons.CV.filtre:GetBool() or PurgeAmbiance() then return end
    local tFiltre = SunsetSaisons.bHiver and C.Hiver.Filtre or C.Filtre
    for k, v in pairs(tFiltre) do
        local fBase = (k == "$pp_colour_contrast" or k == "$pp_colour_colour") and 1 or 0
        local fSaison = Lerp(fNuit, v, H.Filtre[k] or v)
        tMod[k] = Lerp(fCrep, Lerp(fFondu, fBase, fSaison), CR.Filtre[k] or v)
    end
    DrawColorModify(tMod)
end)

