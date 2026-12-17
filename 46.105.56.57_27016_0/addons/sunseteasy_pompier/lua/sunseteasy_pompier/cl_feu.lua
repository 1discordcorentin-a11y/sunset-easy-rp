-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_feu.lua
--[[
    SunsetEasyRP - Pompiers
    Client : rendu des foyers

    Tout est dessine avec des particules Lua et les textures HL2 fournies avec
    GMod (flammes, braises, fumee, vapeur). Pour tenir a 100 joueurs :
      - niveau de detail par distance, recalcule toutes les 0,2 s seulement ;
      - budget global de particules (Config.ParticleBudget), reparti entre les
        foyers visibles ; un foyer hors champ emet 3 fois moins ;
      - au-dela de FireDrawDistance on ne garde que la colonne de fumee ;
      - lumieres dynamiques et sons limites aux foyers les plus proches ;
      - convar client "pompier_qualite" (0 bas, 1 moyen, 2 haut) pour les petites machines.
]]--

local C = SunsetPompier.Config
local FireRadius, FireHeight = SunsetPompier.FireRadius, SunsetPompier.FireHeight

local Fires = {}
SunsetPompier.ClientFires = Fires
local iFireCount = 0

-- nom de l'attaquant des brulures (fil des morts)
if language and language.Add then language.Add("sunseteasy_incendie", "Incendie") end

local cvQuality = CreateClientConVar("pompier_qualite", "2", true, false,
    "Qualite des effets de feu : 0 bas, 1 moyen, 2 haut", 0, 2)
local QUALITY = { [0] = 0.35, [1] = 0.65, [2] = 1 }
local LIGHTS = { [0] = 0, [1] = 1, [2] = C.MaxLights }

-- Textures HL2 (presentes chez tous les joueurs)
local MAT_FLAME = {}
for i = 1, 5 do MAT_FLAME[i] = Material("particles/flamelet" .. i) end
local MAT_SMOKE = {}
for i = 1, 9 do MAT_SMOKE[i] = Material("particle/smokesprites_000" .. i) end
local MAT_CLOUD = { Material("effects/fire_cloud1"), Material("effects/fire_cloud2") }
local MAT_EMBER = Material("particle/particle_glow_04_additive")

local SND_FIRE = "ambient/fire/fire_med_loop1.wav"
local SND_FIRE_BIG = "ambient/fire/fire_big_loop1.wav"
local SND_SIZZLE = {
    "ambient/levels/canals/toxic_slime_sizzle1.wav", "ambient/levels/canals/toxic_slime_sizzle2.wav",
    "ambient/levels/canals/toxic_slime_sizzle3.wav", "ambient/levels/canals/toxic_slime_sizzle4.wav",
}
local SOUND_PROXY = "models/hunter/blocks/cube025x025x025.mdl"

local vFlameGravity = Vector(0, 0, 60)
local vEmberGravity = Vector(0, 0, -15)
local vSmokeGravity = Vector(0, 0, 18)
local vSteamGravity = Vector(0, 0, 40)
local vWind = Vector(0, 0, 0)

local math_random, math_Rand, math_sqrt, math_min, math_max = math.random, math.Rand, math.sqrt, math.min, math.max
local math_cos, math_sin, math_floor = math.cos, math.sin, math.floor

local LIGHT_BASE = 9100           -- index des DynamicLight (hors plage des entites)
local fBudgetScale, fSmokeScale = 1, 1

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 15h17 : 18 a 38 FPS pres du feu en ville (environ 100
-- ailleurs), alors que le Lua du feu ne coute que 0,04 ms par image : c'est la carte graphique qui
-- redessine les memes pixels a travers des centaines de grosses particules translucides (fumee jusqu'a
-- ~200 unites de large et 4 a 7 s de vie, flammes, vapeur), plus 3 lumieres dynamiques.
-- 1) Fumee : budget global ramene a SMOKE_BUDGET (au lieu de C.SmokeBudget = 150) ; quand le budget
--    reduit la fumee, chaque nuage est un peu plus opaque (SmokeAlphaComp) : la colonne garde son aspect
--    avec moins de couches empilees.
-- 2) Qualite adaptative (fAdapt, de ADAPT_MIN a 1) : si l'image moyenne depasse ADAPT_LENT pendant
--    qu'un foyer est proche, flammes / halos / braises / vapeur / fumee / lumieres baissent pas a pas ;
--    elles remontent quand l'image repasse sous ADAPT_RAPIDE. Un PC qui tient le coup garde le feu
--    comme avant (fAdapt reste a 1).
local SMOKE_BUDGET = math_min(C.SmokeBudget, 60)
local ADAPT_MIN, ADAPT_LENT, ADAPT_RAPIDE = 0.3, 0.025, 0.018   -- secondes par image (40 / 55 FPS)
local fAdapt, fImageMoy, fProchainAdapt, fRapideDepuis = 1, 0.016, 0, 0
local fSmokeAlphaComp = 1
local tSorted, nSorted = {}, 0    -- foyers tries par distance (lumieres, sons)
local tLit = {}

-- ---------------------------------------------------------------------------
-- Creation / destruction cote client
-- ---------------------------------------------------------------------------
local function Tangents(vN)
    local vRef = math.abs(vN.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
    local t1 = vN:Cross(vRef) t1:Normalize()
    local t2 = vN:Cross(t1) t2:Normalize()
    return t1, t2
end

local function NewFire(id, vPos, vN, iLevel, bWet)
    local t1, t2 = Tangents(vN)
    local f = {
        id = id, pos = vPos, normal = vN, t1 = t1, t2 = t2,
        level = iLevel, cur = math_max(iLevel * 0.3, 4),   -- demarre petit : effet d'embrasement
        wetT = bWet and CurTime() or -10,
        seed = math_Rand(0, 100), lod = 0, dist = math.huge, inView = true, shade = 1,
        aF = math_random(), aG = 0, aE = 0, aS = math_random(), aW = 0, nextSizzle = 0,
        base = vPos + vN * 2,
        vLight = vPos + vN * 14 + Vector(0, 0, 18),
    }
    return f
end

local function ReleaseSound(f)
    local s = f.soundSlot
    if s then
        if s.patch then s.patch:FadeOut(0.4) end
        s.fire = nil
        f.soundSlot = nil
    end
end

local function DestroyFire(f)
    if f.emitter then f.emitter:Finish() f.emitter = nil end
    ReleaseSound(f)
    if Fires[f.id] == f then
        Fires[f.id] = nil
        iFireCount = iFireCount - 1
    end
end

-- ---------------------------------------------------------------------------
-- Particules
-- ---------------------------------------------------------------------------
local function RandInDisk(f, fR)
    local a = math_random() * 6.2832
    local d = math_sqrt(math_random()) * fR
    local c, s = math_cos(a) * d, math_sin(a) * d
    local b, t1, t2 = f.base, f.t1, f.t2
    return Vector(b.x + t1.x * c + t2.x * s, b.y + t1.y * c + t2.y * s, b.z + t1.z * c + t2.z * s)
end

local function Flame(em, f, r, h, fSize)
    local p = em:Add(MAT_FLAME[math_random(5)], RandInDisk(f, r * 0.55))
    if not p then return end
    p:SetVelocity(Vector(math_Rand(-10, 10), math_Rand(-10, 10), h * math_Rand(0.65, 1.05)))
    p:SetDieTime(math_Rand(0.5, 0.85))
    p:SetStartAlpha(math_random(190, 255))
    p:SetEndAlpha(0)
    p:SetStartSize(r * math_Rand(0.45, 0.75) * fSize)
    p:SetEndSize(r * math_Rand(0.08, 0.2) * fSize)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-2, 2))
    local g = math_random(215, 250)
    p:SetColor(255, g, g - 50)
    p:SetAirResistance(35)
    p:SetGravity(vFlameGravity)
end

local function Glow(em, f, r)
    local p = em:Add(MAT_CLOUD[math_random(2)], RandInDisk(f, r * 0.3))
    if not p then return end
    p:SetVelocity(Vector(0, 0, math_Rand(10, 25)))
    p:SetDieTime(math_Rand(0.7, 1.1))
    p:SetStartAlpha(55)
    p:SetEndAlpha(0)
    p:SetStartSize(r * 0.9)
    p:SetEndSize(r * 1.3)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-0.5, 0.5))
    p:SetColor(255, 180, 120)
end

local function Ember(em, f, r, h)
    local v = RandInDisk(f, r * 0.5)
    v.z = v.z + h * 0.2
    local p = em:Add(MAT_EMBER, v)
    if not p then return end
    p:SetVelocity(Vector(math_Rand(-35, 35), math_Rand(-35, 35), math_Rand(90, 220)))
    p:SetDieTime(math_Rand(1.2, 2.6))
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(1.2, 2.4))
    p:SetEndSize(0)
    p:SetColor(255, math_random(120, 170), 40)
    p:SetAirResistance(70)
    p:SetGravity(vEmberGravity)
end

local function Smoke(em, f, r, h, bFar)
    local v = RandInDisk(f, r * 0.3)
    v.z = v.z + h * 0.7
    local p = em:Add(MAT_SMOKE[math_random(9)], v)
    if not p then return end
    local L = f.cur
    p:SetVelocity(Vector(vWind.x * math_Rand(0.6, 1.2), vWind.y * math_Rand(0.6, 1.2), math_Rand(45, 85)))
    p:SetDieTime(math_Rand(4, 7) * (bFar and 1.3 or 1))
    local g = math_floor((62 - L * 0.32) * f.shade)          -- plus noire pour un gros feu, assombrie la nuit
    p:SetColor(g, g, g)
    p:SetStartAlpha(math_min(255, (math_random(70, 110) + L * 0.4) * fSmokeAlphaComp))
    p:SetEndAlpha(0)
    p:SetStartSize(r * math_Rand(0.6, 0.9))
    p:SetEndSize(r * math_Rand(2.6, 3.6) * (bFar and 1.3 or 1))
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-0.4, 0.4))
    p:SetAirResistance(12)
    p:SetGravity(vSmokeGravity)
end

local function Steam(em, f, r, fScale)
    local p = em:Add(MAT_SMOKE[math_random(9)], RandInDisk(f, r * 0.6))
    if not p then return end
    p:SetVelocity(Vector(math_Rand(-20, 20), math_Rand(-20, 20), math_Rand(90, 160)))
    p:SetDieTime(math_Rand(1.0, 2.0) * fScale)
    local g = math_floor(225 * math_max(f.shade, 0.35))
    p:SetColor(g, g, g)
    p:SetStartAlpha(70)
    p:SetEndAlpha(0)
    p:SetStartSize(r * 0.35 * fScale)
    p:SetEndSize(r * math_Rand(1.6, 2.4) * fScale)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-1, 1))
    p:SetAirResistance(40)
    p:SetGravity(vSteamGravity)
end

-- Grand nuage de vapeur quand un foyer est eteint par l'eau
local function SteamBurst(f)
    if f.dist > 3000 * 3000 then return end
    local em = f.emitter or ParticleEmitter(f.pos, false)
    if not em then return end
    local r = FireRadius(math_max(f.cur, 30))
    for _ = 1, 10 do Steam(em, f, r, 1.5) end
    if not f.emitter then em:Finish() end
    if f.dist < 1500 * 1500 then
        sound.Play(SND_SIZZLE[math_random(4)], f.vLight, 72, math_random(85, 100), 0.8)
    end
end

-- ---------------------------------------------------------------------------
-- Emission d'un foyer pour cette image
-- ---------------------------------------------------------------------------
local iSizzleBudget, fSizzleRefill = 5, 0

local function Emit(f, fDt, fNow, fQuality)
    local em = f.emitter
    if not em then
        em = ParticleEmitter(f.pos, false)
        if not em then return end
        f.emitter = em
    end

    local L = f.cur
    local r, h = FireRadius(L), FireHeight(L)
    local fVis = f.inView and 1 or 0.3
    local lod = f.lod

    if lod >= 2 then
        local bNear = lod == 3
        -- flammes : moins nombreuses mais plus grosses de loin
        f.aF = f.aF + (10 + 0.26 * L) * fDt * fBudgetScale * fVis * (bNear and 1 or 0.35)
        local n = 0
        while f.aF >= 1 and n < 6 do
            f.aF = f.aF - 1
            n = n + 1
            Flame(em, f, r, h, bNear and 1 or 1.6)
        end
        if f.aF > 1 then f.aF = 1 end

        f.aG = f.aG + (1.5 + 0.025 * L) * fDt * fBudgetScale * fVis
        if f.aG >= 1 then f.aG = f.aG - 1 Glow(em, f, r) end

        if bNear then
            f.aE = f.aE + (1.5 + 0.07 * L) * fDt * fBudgetScale * fVis
            if f.aE >= 1 then f.aE = f.aE - 1 Ember(em, f, r, h) end

            -- vapeur et gresillement tant que le foyer est arrose
            if fNow - f.wetT < 0.9 then
                f.aW = f.aW + 12 * fDt * fQuality * fAdapt
                while f.aW >= 1 do f.aW = f.aW - 1 Steam(em, f, r, 1) end
                if fNow >= f.nextSizzle and iSizzleBudget > 0 and f.dist < 1200 * 1200 then
                    f.nextSizzle = fNow + math_Rand(0.9, 1.6)
                    iSizzleBudget = iSizzleBudget - 1
                    sound.Play(SND_SIZZLE[math_random(4)], f.vLight, 68, math_random(90, 115), 0.5)
                end
            end
        end
    end

    -- fumee : visible de loin, c'est elle qui signale l'incendie
    f.aS = f.aS + (0.8 + 0.028 * L) * fDt * fSmokeScale * (lod == 1 and 0.6 or 1)
    if f.aS >= 1 then
        f.aS = f.aS - 1
        Smoke(em, f, r, h, lod <= 2)
    end
end

-- ---------------------------------------------------------------------------
-- Sons : quelques emplacements reutilises, attribues aux foyers les plus proches
-- ---------------------------------------------------------------------------
local tSlots = {}

local function StopAllSounds()
    for i, s in pairs(tSlots) do
        if s.patch then s.patch:Stop() end
        if IsValid(s.ent) then s.ent:Remove() end
        if s.fire then s.fire.soundSlot = nil end
        tSlots[i] = nil
    end
end

local function AssignSounds()
    local iMax = C.MaxSounds
    local tWant = {}
    for i = 1, math_min(nSorted, iMax) do
        local f = tSorted[i]
        if f.dist < 1500 * 1500 then tWant[f] = true end
    end

    for i = 1, iMax do
        local s = tSlots[i]
        if s and s.fire and not tWant[s.fire] then
            ReleaseSound(s.fire)
        end
    end

    for f in pairs(tWant) do
        if not f.soundSlot then
            for i = 1, iMax do
                local s = tSlots[i]
                if not s then s = {} tSlots[i] = s end
                if not s.fire then
                    if not IsValid(s.ent) then
                        s.ent = ClientsideModel(SOUND_PROXY, RENDERGROUP_OTHER)
                        s.patch = nil
                        if IsValid(s.ent) then s.ent:SetNoDraw(true) end
                    end
                    if IsValid(s.ent) then
                        s.ent:SetPos(f.vLight)
                        local bBig = f.level >= 70
                        if not s.patch or s.big ~= bBig then
                            if s.patch then s.patch:Stop() end
                            s.patch = CreateSound(s.ent, bBig and SND_FIRE_BIG or SND_FIRE)
                            s.patch:SetSoundLevel(bBig and 80 or 75)
                            s.big = bBig
                        end
                        if not s.patch:IsPlaying() then s.patch:PlayEx(0.05, 96 + i * 3) end
                        s.fire = f
                        f.soundSlot = s
                    end
                    break
                end
            end
        end
    end

    for i = 1, iMax do
        local s = tSlots[i]
        if s and s.fire and s.patch then
            s.patch:ChangeVolume(math.Clamp(0.3 + s.fire.cur * 0.007, 0.3, 1), 0.4)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Niveau de detail (toutes les 0,2 s)
-- ---------------------------------------------------------------------------
local function SortByDist(a, b) return a.dist < b.dist end

local function UpdateLOD()
    local vEye, vFwd = EyePos(), EyeVector()
    local ex, ey, ez = vEye.x, vEye.y, vEye.z
    local fQ = QUALITY[cvQuality:GetInt()] or 1
    local fDrawF2, fDrawS2, fNear2 = C.FireDrawDistance ^ 2, C.SmokeDrawDistance ^ 2, 2500 * 2500
    local fDemand, fSmokeDemand = 0, 0
    nSorted = 0

    for _, f in pairs(Fires) do
        local p = f.pos
        local dx, dy, dz = p.x - ex, p.y - ey, p.z - ez
        local d2 = dx * dx + dy * dy + dz * dz
        f.dist = d2

        local lod
        if d2 > fDrawS2 then lod = 0
        elseif d2 > fDrawF2 then lod = 1
        elseif d2 > fNear2 then lod = 2
        else lod = 3 end
        f.lod = lod

        local d = math_sqrt(d2)
        f.inView = d < 350 or (dx * vFwd.x + dy * vFwd.y + dz * vFwd.z) / d > -0.25

        if lod == 0 then
            if f.emitter then f.emitter:Finish() f.emitter = nil end
        else
            if lod >= 2 then
                fDemand = fDemand + (10 + 0.26 * f.cur) * (f.inView and 1 or 0.3) * (lod == 2 and 0.35 or 1)
            end
            fSmokeDemand = fSmokeDemand + (0.8 + 0.028 * f.cur) * (lod == 1 and 0.6 or 1)
            -- eclairage ambiant : la fumee ne doit pas briller en pleine nuit
            local lc = render.GetLightColor(f.vLight)
            f.shade = math.Clamp(0.25 + (lc.x + lc.y + lc.z) * 0.6, 0.25, 1)
        end

        nSorted = nSorted + 1
        tSorted[nSorted] = f
    end
    for i = nSorted + 1, #tSorted do tSorted[i] = nil end

    fBudgetScale = math_min(1, C.ParticleBudget * fQ / math_max(fDemand, 1)) * fAdapt
    fSmokeScale = math_min(1, SMOKE_BUDGET * fQ / math_max(fSmokeDemand, 0.1)) * fAdapt
    -- moins de nuages -> chacun un peu plus opaque (au plus x1,6), pour garder une colonne aussi dense
    fSmokeAlphaComp = math_min(1.6, 1 / math_sqrt(math_max(fSmokeScale, 0.01)))

    table.sort(tSorted, SortByDist)

    -- lumieres : les plus proches, visibles ou tout pres
    local iMax = LIGHTS[cvQuality:GetInt()] or C.MaxLights
    if fAdapt < 1 then iMax = math_floor(iMax * fAdapt + 0.5) end -- 3 lumieres -> 2 puis 1 si ca rame
    local n = 0
    for i = 1, nSorted do
        if n >= iMax then break end
        local f = tSorted[i]
        if f.dist > 2500 * 2500 then break end
        if f.inView or f.dist < 600 * 600 then
            n = n + 1
            tLit[n] = f
        end
    end
    for i = n + 1, #tLit do tLit[i] = nil end

    AssignSounds()
end

local function UpdateLights(fNow)
    for i = 1, #tLit do
        local f = tLit[i]
        if Fires[f.id] == f then
            local dl = DynamicLight(LIGHT_BASE + i)
            if dl then
                local L = f.cur
                local fl = math_sin(fNow * 13 + f.seed) * 0.18 + math_sin(fNow * 31 + f.seed * 3) * 0.12
                dl.pos = f.vLight
                dl.r, dl.g, dl.b = 255, 120 + math_floor(fl * 40), 35
                dl.brightness = (1.2 + L * 0.018) * (1 + fl)
                dl.decay = 2000
                dl.size = 160 + L * 3.4
                dl.dietime = fNow + 0.15
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Boucle
-- ---------------------------------------------------------------------------
local fNextLOD = 0
local bSoundsActive = false

hook.Add("Think", "SunsetPompier:Feux", function()
    if iFireCount == 0 then
        if bSoundsActive then StopAllSounds() bSoundsActive = false end
        return
    end
    bSoundsActive = true

    local fNow = CurTime()
    local fDt = math_min(FrameTime(), 0.1)
    if fDt <= 0 then return end   -- jeu en pause

    vWind:SetUnpacked(math_cos(fNow * 0.05) * 22, math_sin(fNow * 0.037) * 22, 0)
    if fNow >= fSizzleRefill then fSizzleRefill = fNow + 1 iSizzleBudget = 5 end

    -- SUNSET PERF 30/10/2026 : qualite adaptative (voir fAdapt en haut). Image moyenne lissee ; un pas
    -- toutes les 0,5 s : -15 % si ca rame avec un foyer proche (lod 2 ou 3) ; +5 % seulement apres 3 s
    -- d'images rapides (la fumee deja emise met plusieurs secondes a disparaitre : remonter trop vite
    -- ferait pomper la qualite). Sans foyer proche : +10 % par pas, retour a 1.
    local fReel = RealFrameTime()
    if fReel > 0 and fReel < 1 then fImageMoy = fImageMoy + (fReel - fImageMoy) * 0.05 end
    local fReelNow = RealTime()
    if fReelNow >= fProchainAdapt then
        fProchainAdapt = fReelNow + 0.5
        local bProche = tSorted[1] ~= nil and tSorted[1].lod >= 2
        if not bProche then
            fAdapt = math_min(1, fAdapt + 0.1)
            fRapideDepuis = fReelNow
        elseif fImageMoy > ADAPT_LENT then
            fAdapt = math_max(ADAPT_MIN, fAdapt * 0.85)
            fRapideDepuis = fReelNow
        elseif fImageMoy >= ADAPT_RAPIDE then
            fRapideDepuis = fReelNow
        elseif fReelNow - fRapideDepuis >= 3 then
            fAdapt = math_min(1, fAdapt + 0.05)
        end
    end

    if fNow >= fNextLOD then
        fNextLOD = fNow + 0.2
        UpdateLOD()
    end

    local fQ = QUALITY[cvQuality:GetInt()] or 1
    for _, f in pairs(Fires) do
        -- l'intensite affichee rejoint doucement celle recue du serveur
        local fTarget = f.level
        if f.cur < fTarget then f.cur = math_min(fTarget, f.cur + fDt * 20)
        elseif f.cur > fTarget then f.cur = math_max(fTarget, f.cur - fDt * 30) end

        if f.lod > 0 then Emit(f, fDt, fNow, fQ) end
    end

    UpdateLights(fNow)
end)

-- ---------------------------------------------------------------------------
-- Reseau
-- ---------------------------------------------------------------------------
net.Receive("SunsetPompier:Feux", function()
    if net.ReadBool() then
        for _, f in pairs(Fires) do DestroyFire(f) end
        iFireCount = 0
    end

    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local vPos = net.ReadVector()
        local vN = net.ReadNormal()
        local iLevel = net.ReadUInt(7)
        local bWet = net.ReadBool()
        local fOld = Fires[id]
        if fOld then DestroyFire(fOld) end
        Fires[id] = NewFire(id, vPos, vN, iLevel, bWet)
        iFireCount = iFireCount + 1
    end

    local fNow = CurTime()
    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local iLevel = net.ReadUInt(7)
        local bWet = net.ReadBool()
        local f = Fires[id]
        if f then
            f.level = iLevel
            if bWet then f.wetT = fNow end
        end
    end

    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local bExtinguished = net.ReadBool()
        local f = Fires[id]
        if f then
            if bExtinguished then SteamBurst(f) end
            DestroyFire(f)
        end
    end
end)

-- Le serveur n'envoie rien tant que le client n'est pas pret
local function Ready()
    net.Start("SunsetPompier:Pret")
    net.SendToServer()
end
hook.Add("InitPostEntity", "SunsetPompier:Pret", Ready)
if IsValid(LocalPlayer()) then timer.Simple(1, Ready) end   -- rechargement du fichier en jeu

function SunsetPompier:GetClientFireCount() return iFireCount end

