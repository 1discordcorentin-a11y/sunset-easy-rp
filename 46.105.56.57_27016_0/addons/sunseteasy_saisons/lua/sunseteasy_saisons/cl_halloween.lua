-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_halloween.lua
--[[
    SunsetEasyRP - Saisons
    Client : effets de la periode Halloween

    - Halos (citrouilles sculptees, lanternes, chaudron, fantomes) et auto-illumination qui
      vacille comme une bougie ;
    - chaudron : bulles vertes, vapeur, glougloutement ;
    - fantomes qui flottent et se balancent ;
    - chauves-souris qui tournoient au-dessus du joueur quand il est dehors ;
    - sons lugubres de temps en temps (hibou, loup lointain, craquements, glas) ; pas de vent.
    Tout est local (aucun reseau) et plafonne par l'option "feuilles" du joueur (0 = rien).
]]--

local C = SunsetSaisons.Config
local H = C.Halloween
local MAT_HALO = Material("sprites/light_glow02_add")
local MAT_BULLE = Material("effects/bubble")
local MAT_VAPEUR = Material("particle/smokesprites_0001")

local function Halloween()
    return SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween"
end

local function Qualite()
    return SunsetSaisons.CV.feuilles:GetInt()
end

local function VolumeJoueur()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
end

-- ---------------------------------------------------------------------------
-- Objets lumineux : modeles clients + entites serveur (chaudron solide, citrouilles de la chasse)
-- ---------------------------------------------------------------------------
local LUEURS = {   -- position locale (echelle 1), taille, couleur, alpha
    citrouille = { Vector(9.2, 0, 6.5), 30, Color(255, 150, 40), 120 },
    lanterne = { Vector(0, 0, 11), 48, Color(255, 196, 110), 130 },
    chaudron = { Vector(0, 0, 24.5), 90, Color(110, 255, 120), 90 },
    fantome = { Vector(0, 0, 30), 120, Color(200, 220, 255), 40 },
}
local tServeur = {}         -- entites serveur lumineuses : { ent, lueur }
local tChaudrons = {}       -- positions des chaudrons proches (effets)

timer.Create("SunsetSaisons:HalloweenScan", 1, 0, function()
    tServeur = {}
    if not Halloween() then return end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        local sProp = SunsetSaisons.PropParModele[ent:GetModel() or ""]
        local t = sProp and SunsetSaisons.Props[sProp]
        if t and t.lueur then tServeur[#tServeur + 1] = { ent, t.lueur } end
    end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_citrouille_chasse")) do
        tServeur[#tServeur + 1] = { ent, "citrouille" }
    end
end)

local function Scintillement(fPhase)
    local t = CurTime() * 7 + fPhase
    return 0.82 + 0.1 * math.sin(t) + 0.08 * math.sin(t * 2.3 + 1.7)
end

-- SUNSET PERF 28/10/2026 : 634 Ko/s de dechets a la capture joueur du 28/10 (un Vector par
-- GetPos, un pour L[1] * echelle, un pour LocalToWorld et une Color neuve, pour chaque halo a
-- chaque image), avec des pics a 77 ms quand le ramasse-miettes tombait dedans. Les decors
-- clients ne bougent jamais apres leur creation (sauf les fantomes, deplaces dans le Think) :
-- leur position et le point du halo sont calcules une fois et gardes dans tHaloFixe (cles
-- faibles : un modele detruit en sort tout seul ; une table plutot que des champs sur l'entite,
-- qui passeraient chacun par le __index des entites). Une seule couleur reutilisee (memes
-- valeurs que Color(), plafonnees a 255). Rendu identique.
local colHalo = Color(255, 255, 255, 255)
local tHaloFixe = setmetatable({}, { __mode = "k" })   -- [modele] = false | true (fantome) | { pos, lueur, echelle, phase, point }

local function Halo(ent, sLueur, fEchelle, fPhase, vMonde)
    local L = LUEURS[sLueur]
    if not L then return end
    local v = vMonde or ent:LocalToWorld(fEchelle == 1 and L[1] or L[1] * fEchelle)
    local f = (sLueur == "fantome") and 1 or Scintillement(fPhase)
    local s = L[2] * fEchelle * (0.9 + 0.1 * f)
    local c = L[3]
    colHalo.r, colHalo.g, colHalo.b, colHalo.a = c.r, c.g, c.b, math.min(L[4] * f, 255)
    render.DrawSprite(v, s, s, colHalo)
end

hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Halos", function(bDepth, bSky)
    if bDepth or bSky or not Halloween() then return end
    local vEye = EyePos()
    render.SetMaterial(MAT_HALO)
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) then
            local h = tHaloFixe[ent]
            if h == nil then
                -- 1re fois : sans halo (false), fantome qui bouge (true) ou decor fixe (calcule une fois)
                h = false
                local t = ent.AutomnProp and SunsetSaisons.Props[ent.AutomnProp]
                if t and t.lueur then
                    if ent.AutomnProp == "fantome" then
                        h = true
                    else
                        local fEchelle = ent.AutomnScale or 1
                        local L = LUEURS[t.lueur]
                        h = { ent:GetPos(), t.lueur, fEchelle, ent.AutomnPhase or 0,
                              L and ent:LocalToWorld(fEchelle == 1 and L[1] or L[1] * fEchelle) }
                    end
                end
                tHaloFixe[ent] = h
            end
            if h == true then
                local t = SunsetSaisons.Props[ent.AutomnProp]
                if t and t.lueur and ent:GetPos():DistToSqr(vEye) < 2200 * 2200 then
                    Halo(ent, t.lueur, ent.AutomnScale or 1, ent.AutomnPhase or 0)
                end
            elseif h and h[1]:DistToSqr(vEye) < 2200 * 2200 then
                Halo(ent, h[2], h[3], h[4], h[5])
            end
        end
    end
    for i, x in ipairs(tServeur) do
        if IsValid(x[1]) and x[1]:GetPos():DistToSqr(vEye) < 2200 * 2200 then
            Halo(x[1], x[2], 1, i * 1.3)
        end
    end
end)

-- auto-illumination qui vacille (materiaux partages)
-- Material() renvoie DEUX valeurs (materiau, temps de chargement) : jamais en fin de
-- constructeur de table, sinon le temps devient un element de la liste. Une affectation par ligne.
local tMatsBougie = {}
for i, sMat in ipairs({ "citrouille_h1", "citrouille_h2", "citrouille_h3", "lanterne" }) do
    tMatsBougie[i] = Material("models/sunseteasy_automn/" .. sMat)
end
local matChaudron = Material("models/sunseteasy_automn/chaudron")
local vTeinte = Vector(1, 1, 1)
-- SUNSET PERF 28/10/2026 : 45 Ko/s a la capture du 28/10 (un Vector pour le chaudron, un
-- Vector et un Angle par fantome, a chaque image) : objets reutilises. SetVector, SetPos et
-- SetAngles copient la valeur ; base + decalage donne le meme flottant dans les deux sens.
local vTeinteChaudron = Vector(1, 1, 1)
local vFantome, aFantome = Vector(0, 0, 0), Angle(0, 0, 0)

hook.Add("Think", "SunsetSaisons:Halloween", function()
    if not Halloween() then return end
    local t = CurTime()
    local f = Scintillement(0)
    vTeinte.x, vTeinte.y, vTeinte.z = f, f, f
    for _, m in ipairs(tMatsBougie) do m:SetVector("$selfillumtint", vTeinte) end
    local g = 0.85 + 0.15 * math.sin(t * 2.1)
    vTeinteChaudron:SetUnpacked(g, g, g)
    matChaudron:SetVector("$selfillumtint", vTeinteChaudron)

    -- fantomes : flottent et se balancent
    local vEye = EyePos()
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) and ent.AutomnProp == "fantome" and ent.AutomnBase and ent.AutomnBase:DistToSqr(vEye) < 3000 * 3000 then
            local ph = ent.AutomnPhase or 0
            local s = ent.AutomnScale or 1
            vFantome:SetUnpacked(math.sin(t * 0.4 + ph) * 6 * s, math.cos(t * 0.33 + ph) * 6 * s, math.sin(t * 1.3 + ph) * 5 * s)
            vFantome:Add(ent.AutomnBase)
            ent:SetPos(vFantome)
            aFantome:SetUnpacked(0, (ent.AutomnYaw or 0) + math.sin(t * 0.6 + ph) * 12, math.sin(t * 1.1 + ph) * 4)
            ent:SetAngles(aFantome)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Chaudron : bulles, vapeur, glougloutement
-- ---------------------------------------------------------------------------
local pEmBulles
local fProchainSon = 0

timer.Create("SunsetSaisons:Chaudron", 0.12, 0, function()
    if not Halloween() or Qualite() == 0 then return end
    local vEye = EyePos()
    tChaudrons = {}
    for _, x in ipairs(tServeur) do
        if IsValid(x[1]) and x[2] == "chaudron" and x[1]:GetPos():DistToSqr(vEye) < 900 * 900 then
            tChaudrons[#tChaudrons + 1] = x[1]:GetPos()
        end
    end
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) and ent.AutomnProp == "chaudron" and ent:GetPos():DistToSqr(vEye) < 900 * 900 then
            tChaudrons[#tChaudrons + 1] = ent:GetPos()
        end
    end
    if #tChaudrons == 0 then return end
    pEmBulles = pEmBulles or ParticleEmitter(vEye)
    pEmBulles:SetPos(vEye)
    local t = CurTime()
    for _, v in ipairs(tChaudrons) do
        local a, r = math.Rand(0, 6.28), math.Rand(0, 10)
        local p = pEmBulles:Add(MAT_BULLE, v + Vector(math.cos(a) * r, math.sin(a) * r, 23))
        if p then
            p:SetVelocity(Vector(0, 0, math.Rand(6, 14)))
            p:SetDieTime(math.Rand(0.4, 0.9))
            p:SetStartSize(math.Rand(0.8, 2.0))
            p:SetEndSize(math.Rand(2.2, 3.2))
            p:SetStartAlpha(220)
            p:SetEndAlpha(0)
            p:SetColor(150, 255, 140)
        end
        if math.random() < 0.35 then
            local s = pEmBulles:Add(MAT_VAPEUR, v + Vector(math.Rand(-6, 6), math.Rand(-6, 6), 26))
            if s then
                s:SetVelocity(Vector(math.Rand(-5, 5), math.Rand(-5, 5), math.Rand(14, 26)))
                s:SetDieTime(math.Rand(2, 3.5))
                s:SetStartSize(6)
                s:SetEndSize(math.Rand(24, 34))
                s:SetStartAlpha(45)
                s:SetEndAlpha(0)
                s:SetRoll(math.Rand(0, 360))
                s:SetRollDelta(math.Rand(-0.5, 0.5))
                s:SetColor(120, 200, 120)
            end
        end
    end
    if t > fProchainSon and VolumeJoueur() > 0 then
        fProchainSon = t + 3.1
        for _, v in ipairs(tChaudrons) do
            if v:DistToSqr(vEye) < 700 * 700 then
                sound.Play("sunseteasy_automn/chaudron.wav", v + Vector(0, 0, 20), 62, math.random(92, 108), 0.6 * VolumeJoueur())
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Chauves-souris (nuee qui tourne autour d'un point qui se deplace pres du joueur)
-- ---------------------------------------------------------------------------
local tMatsBat = {}
for i = 1, 4 do tMatsBat[i] = Material("sunseteasy_automn/halloween/chauvesouris" .. i) end
local tBats = {}
local vAncre, vAncreCible, fProchaineAncre = nil, nil, 0
local tTraceSol = { mask = MASK_SOLID_BRUSHONLY }
local vBat, colBat = Vector(0, 0, 0), Color(40, 32, 40)

local function NouvelleAncre()
    local vEye = EyePos()
    local a = math.Rand(0, 6.28)
    local d = math.Rand(300, 1100)
    local v = vEye + Vector(math.cos(a) * d, math.sin(a) * d, 0)
    tTraceSol.start = v + Vector(0, 0, 400)
    tTraceSol.endpos = v - Vector(0, 0, 1500)
    local tr = util.TraceLine(tTraceSol)
    local z = (tr.Hit and not tr.StartSolid) and tr.HitPos.z or vEye.z
    return Vector(v.x, v.y, z + math.Rand(320, 650))
end

local function PreparerBats(n)
    if #tBats == n then return end
    tBats = {}
    for i = 1, n do
        tBats[i] = { r = math.Rand(70, 230), w = math.Rand(0.9, 1.8) * (math.random() < 0.5 and -1 or 1), ph = math.Rand(0, 6.28),
                     h = math.Rand(-60, 60), taille = math.Rand(13, 20), frame = math.Rand(0, 4), vit = math.Rand(11, 16) }
    end
end

hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:ChauvesSouris", function(bDepth, bSky)
    if bDepth or bSky or not Halloween() then return end
    local q = Qualite()
    local n = H.ChauvesSouris[q] or 0
    if n == 0 or not SunsetSaisons:Dehors() then return end
    PreparerBats(n)
    local t = CurTime()
    if not vAncre or t > fProchaineAncre then
        fProchaineAncre = t + math.Rand(18, 35)
        vAncreCible = NouvelleAncre()
        vAncre = vAncre or vAncreCible
    end
    vAncre = LerpVector(FrameTime() * 0.15, vAncre, vAncreCible)
    local vNormal = -EyeVector()
    for _, b in ipairs(tBats) do
        local a = t * b.w + b.ph
        -- SUNSET PERF 28/10/2026 : 167 Ko/s a la capture du 28/10 (2 Vector et 1 Color par
        -- chauve-souris et par image) : un Vector et une couleur reutilises (DrawQuadEasy les lit
        -- tout de suite). decalage + ancre = ancre + decalage au flottant pres : rendu identique.
        vBat:SetUnpacked(math.cos(a) * b.r, math.sin(a * 1.1) * b.r, b.h + math.sin(t * 2.3 + b.ph) * 25)
        vBat:Add(vAncre)
        local iFrame = math.floor(t * b.vit + b.frame) % 4 + 1
        render.SetMaterial(tMatsBat[iFrame])
        render.DrawQuadEasy(vBat, vNormal, b.taille, b.taille * 0.5, colBat, 180)
    end
end)

-- ---------------------------------------------------------------------------
-- Sons lugubres
-- ---------------------------------------------------------------------------
local fProchainSonH, fProchaineCloche = 0, 0
local tProches = {}

local function PointAutour(fMin, fMax, fHaut)
    local a = math.Rand(0, 6.28)
    local d = math.Rand(fMin, fMax)
    return EyePos() + Vector(math.cos(a) * d, math.sin(a) * d, fHaut or 0)
end

timer.Create("SunsetSaisons:SonsHalloween", 1, 0, function()
    if not Halloween() then return end
    local fVol = VolumeJoueur()
    local t = CurTime()
    if fVol <= 0 then return end
    if fProchainSonH == 0 then fProchainSonH = t + math.Rand(H.SonDelai[1], H.SonDelai[2]) end
    if fProchaineCloche == 0 then fProchaineCloche = t + math.Rand(60, 180) end
    if not SunsetSaisons:Dehors() then return end

    if t > fProchaineCloche then
        fProchaineCloche = t + math.Rand(H.ClocheDelai[1], H.ClocheDelai[2])
        local v = PointAutour(3000, 4500, 600)
        for k = 0, 2 do
            timer.Simple(k * 3.2, function() sound.Play("sunseteasy_automn/cloche.wav", v, 100, 100, 0.45 * fVol) end)
        end
    end
    if t < fProchainSonH then return end
    fProchainSonH = t + math.Rand(H.SonDelai[1], H.SonDelai[2])

    local _, n = SunsetSaisons:ArbresProches(EyePos(), 1500, tProches)
    local r = math.random()
    if r < 0.5 then
        local v = PointAutour(500, 1100, 350)
        if n > 0 then
            local tA = SunsetSaisons:Arbres()[tProches[math.random(n)]]
            local tT = tA and SunsetSaisons:TypeArbre(tA.type)
            if tT then v = tA.pos + Vector(0, 0, tT.houppier[2] * 0.8) end
        end
        sound.Play("sunseteasy_automn/hibou.wav", v, 85, math.random(94, 104), 0.55 * fVol)
    elseif r < 0.75 then
        sound.Play("sunseteasy_automn/loup.wav", PointAutour(2500, 4000, 200), 100, math.random(92, 104), 0.4 * fVol)
    else
        sound.Play("ambient/materials/wood_creak" .. math.random(1, 6) .. ".wav", PointAutour(200, 600, 60), 75, math.random(80, 100), 0.4 * fVol)
    end
end)

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Halloween", function(sPeriode)
    if sPeriode ~= "halloween" then
        tServeur = {}
        tBats = {}
        vAncre = nil
        if pEmBulles then pEmBulles:Finish() pEmBulles = nil end
    end
end)

