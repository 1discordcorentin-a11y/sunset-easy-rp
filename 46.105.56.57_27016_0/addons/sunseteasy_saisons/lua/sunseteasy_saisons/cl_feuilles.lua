-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_feuilles.lua
--[[
    SunsetEasyRP - Saisons
    Client : vent, arbres proches, feuilles qui tombent

    - Vent : calcule depuis CurTime (synchronise), donc identique chez tous les joueurs,
      avec des rafales regulieres (plus de feuilles, son de rafale, tourbillon au sol).
    - Les feuilles tombent des houppiers des arbres a feuilles caduques de la carte (positions
      dans cartes/<carte>.lua), seulement autour du joueur, en particules 3D qui tournoient puis
      se posent a plat quelques secondes. Plafond de particules selon l'option du joueur.
]]--

local C = SunsetSaisons.Config
local F = C.Feuilles

-- ---------------------------------------------------------------------------
-- Arbres de la carte (grille pour trouver vite les plus proches)
-- ---------------------------------------------------------------------------
local CELL = 1024
local tArbres, tGrille, bIndexe = {}, {}, false

local function Cle(ix, iy)
    return ix * 4096 + iy
end

local function Indexer()
    if bIndexe then return end
    bIndexe = true
    local tCarte = SunsetSaisons:Carte()
    if not tCarte or not tCarte.arbres then return end
    local a = tCarte.arbres
    for i = 1, #a - 3, 4 do
        tArbres[#tArbres + 1] = { pos = Vector(a[i], a[i + 1], a[i + 2]), type = a[i + 3], idx = #tArbres + 1 }
        local k = Cle(math.floor(a[i] / CELL) + 64, math.floor(a[i + 1] / CELL) + 64)
        tGrille[k] = tGrille[k] or {}
        table.insert(tGrille[k], #tArbres)
    end
end

function SunsetSaisons:Arbres()
    Indexer()
    return tArbres
end

function SunsetSaisons:TypeArbre(iType)
    local tCarte = self:Carte()
    return tCarte and tCarte.types_arbres and tCarte.types_arbres[iType]
end

-- Indices des arbres a moins de fRayon (plan horizontal) ; tOut est reutilise
function SunsetSaisons:ArbresProches(vPos, fRayon, tOut)
    Indexer()
    tOut = tOut or {}
    local n = 0
    local r2 = fRayon * fRayon
    local x0, x1 = math.floor((vPos.x - fRayon) / CELL) + 64, math.floor((vPos.x + fRayon) / CELL) + 64
    local y0, y1 = math.floor((vPos.y - fRayon) / CELL) + 64, math.floor((vPos.y + fRayon) / CELL) + 64
    for ix = x0, x1 do
        for iy = y0, y1 do
            local l = tGrille[Cle(ix, iy)]
            if l then
                for _, idx in ipairs(l) do
                    local p = tArbres[idx].pos
                    local dx, dy = p.x - vPos.x, p.y - vPos.y
                    if dx * dx + dy * dy < r2 and math.abs(p.z - vPos.z) < 2000 then
                        n = n + 1
                        tOut[n] = idx
                    end
                end
            end
        end
    end
    for i = n + 1, #tOut do tOut[i] = nil end
    return tOut, n
end

-- ---------------------------------------------------------------------------
-- Vent (deterministe : meme vent pour tout le monde)
-- ---------------------------------------------------------------------------
local function Hash(n)
    local x = math.sin(n * 127.1 + 311.7) * 43758.5453
    return x - math.floor(x)
end

function SunsetSaisons:Vent(t)
    t = t or CurTime()
    local V = C.Vent
    local fDir = math.rad(V.Direction + 55 * math.sin(t / 211) + 20 * math.sin(t / 47))
    local fBase = V.Vitesse * (0.8 + 0.25 * math.sin(t / 37) + 0.1 * math.sin(t / 11))
    local R = V.Rafale
    local k = math.floor(t / R.Periode)
    local t0 = k * R.Periode + Hash(k + 7) * (R.Periode - R.Duree)
    local fRafale = 0
    if Hash(k) < R.Chance and t >= t0 and t <= t0 + R.Duree then
        fRafale = math.sin((t - t0) / R.Duree * math.pi) ^ 2
    end
    local f = fBase * (1 + R.Force * fRafale)
    return Vector(math.cos(fDir) * f, math.sin(fDir) * f, 0), fRafale
end

-- ---------------------------------------------------------------------------
-- Dehors ? (ciel au-dessus de la camera, verifie toutes les 0,5 s)
-- ---------------------------------------------------------------------------
local bDehors, fProchainDehors = true, 0
local tTraceDehors = { mask = MASK_SOLID_BRUSHONLY }

function SunsetSaisons:Dehors()
    local t = CurTime()
    if t > fProchainDehors then
        fProchainDehors = t + 0.5
        local v = EyePos()
        tTraceDehors.start = v
        tTraceDehors.endpos = v + Vector(0, 0, 3000)
        local tr = util.TraceLine(tTraceDehors)
        bDehors = tr.HitSky or not tr.Hit
        -- lieux couverts qui ne sont pas des brushes de la map (ex. salles admin sous le terrain,
        -- opti_sunset_adminsys/client/cl_salles.lua) : pas de neige ni de feuilles dedans
        if bDehors and hook.Run("SunsetSaisons.Abrite", v) then bDehors = false end
    end
    return bDehors
end

-- ---------------------------------------------------------------------------
-- Particules
-- ---------------------------------------------------------------------------
local tMats = {}
for i = 1, 8 do tMats[i] = Material("sunseteasy_automn/feuilles/feuille" .. i) end

-- SUNSET PERF 29/10/2026 : lua refresh : on reprend l'etat de la version deja chargee (upvalues de son
-- Think) : les feuilles en vol gardent leur emetteur et suivent toujours le vent (vVent est mis a jour
-- sur place), la rafale en cours n'est pas rejouee, les accumulateurs continuent.
local tAncien = {}
do
    local tThink = hook.GetTable().Think
    local fn = tThink and tThink["SunsetSaisons:Feuilles"]
    for _ = 1, 2 do
        if not isfunction(fn) then break end
        local fMesure
        for i = 1, 255 do
            local sNom, v = debug.getupvalue(fn, i)
            if sNom == nil then break end
            tAncien[sNom] = v
            if sNom == "fn" and isfunction(v) then fMesure = v end
        end
        if tAncien.vVent ~= nil then break end
        tAncien, fn = {}, fMesure   -- enveloppe du profileur : on regarde la fonction mesuree
    end
end

local pEmitter = IsValid(tAncien.pEmitter) and tAncien.pEmitter or nil
local vVent, fRafale = isvector(tAncien.vVent) and tAncien.vVent or Vector(0, 0, 0), 0
local vZero, aZero = Vector(0, 0, 0), Angle(0, 0, 0)
local vVitesse, vOndule = Vector(0, 0, 0), Vector(0, 0, 0)

local function Emetteur()
    if not pEmitter then pEmitter = ParticleEmitter(EyePos(), true) end
    return pEmitter
end

local function Qualite()
    return SunsetSaisons.CV.feuilles:GetInt()
end

-- feuille posee : a plat, immobile, puis retrecit avant de disparaitre
local function Poser(p, vHit, vNormal)
    if p.pose then return end
    p.pose = true
    p:SetVelocity(vZero)
    p:SetGravity(vZero)
    p:SetAngleVelocity(aZero)
    local ang = vNormal:Angle()
    ang:RotateAroundAxis(vNormal, math.Rand(0, 360))
    p:SetAngles(ang)
    p:SetPos(vHit + vNormal * 0.4)
    p:SetCollide(false)
    p:SetDieTime(p:GetLifeTime() + F.AuSol * math.Rand(0.7, 1.3))
end

local function Penser(p)
    if p.pose then
        local fReste = p:GetDieTime() - p:GetLifeTime()
        if fReste < 1 then
            local s = p.taille * math.max(fReste, 0)
            p:SetStartSize(s)
            p:SetEndSize(s)
        end
        p:SetNextThink(CurTime() + 0.1)
        return
    end
    if not p.jet then
        local t = CurTime() * p.freq + p.phase
        -- SUNSET PERF 29/10/2026 : appele par le moteur pour chaque feuille en vol toutes les 0,12 s (jusqu'a
        -- 120 feuilles : ~1 000 appels/s, invisibles au profileur) : 3 Vector par appel -> 0. Meme somme en
        -- float que vVent * p.prise + Vector(...) (Mul puis Add du moteur), SetVelocity copie le vecteur.
        vVitesse:Set(vVent)
        vVitesse:Mul(p.prise)
        vOndule:SetUnpacked(math.cos(t) * p.amp, math.sin(t * 1.3) * p.amp, -p.chute + math.sin(t * 2.1) * 6)
        vVitesse:Add(vOndule)
        p:SetVelocity(vVitesse)
    end
    p:SetNextThink(CurTime() + 0.12)
end

local function NouvelleFeuille(vPos)
    local em = Emetteur()
    local p = em:Add(tMats[math.random(#tMats)], vPos)
    if not p then return nil end
    local s = math.Rand(F.Taille[1], F.Taille[2])
    p.taille = s
    p:SetStartSize(s)
    p:SetEndSize(s)
    p:SetStartAlpha(255)
    p:SetEndAlpha(255)
    p:SetDieTime(math.Rand(F.DureeVie[1], F.DureeVie[2]))
    p:SetAngles(AngleRand())
    p:SetAngleVelocity(Angle(math.Rand(-140, 140), math.Rand(-140, 140), math.Rand(-140, 140)))
    p:SetLighting(true)
    p:SetCollide(true)
    p:SetBounce(0)
    p:SetCollideCallback(Poser)
    p.phase = math.Rand(0, 6.28)
    p.freq = math.Rand(1.2, 2.2)
    p.amp = math.Rand(8, 22)
    p.prise = math.Rand(0.45, 0.9)
    p.chute = math.Rand(F.Chute[1], F.Chute[2])
    p:SetThinkFunction(Penser)
    p:SetNextThink(CurTime())
    return p
end

local function Plafond()
    local q = Qualite()
    return F.MaxParticules[q] or 0
end

local function PeutEmettre()
    return pEmitter == nil or pEmitter:GetNumActiveParticles() < Plafond()
end

-- Feuilles projetees (quelqu'un traverse un tas de feuilles)
function SunsetSaisons:JaillirFeuilles(vPos, n, fForce)
    if not self.bActif or Qualite() == 0 then return end
    fForce = fForce or 1
    for _ = 1, n do
        if not PeutEmettre() then return end
        local p = NouvelleFeuille(vPos + Vector(math.Rand(-12, 12), math.Rand(-12, 12), math.Rand(2, 8)))
        if not p then return end
        p.jet = true
        p:SetVelocity(Vector(math.Rand(-70, 70), math.Rand(-70, 70), math.Rand(90, 170)) * fForce)
        p:SetGravity(Vector(0, 0, -300))
        p:SetAirResistance(25)
        p:SetDieTime(math.Rand(5, 8))
    end
end

-- ---------------------------------------------------------------------------
-- Emission depuis les arbres
-- ---------------------------------------------------------------------------
local tProches = istable(tAncien.tProches) and tAncien.tProches or {}
local fProchainScan = isnumber(tAncien.fProchainScan) and tAncien.fProchainScan or 0
if next(tProches) ~= nil then Indexer() end   -- indices repris : tArbres doit etre rempli avant le prochain Think
local tAccu = istable(tAncien.tAccu) and tAncien.tAccu or {}
local bRafaleEnCours = tAncien.bRafaleEnCours == true
local tTraceSol = { mask = MASK_SOLID_BRUSHONLY }

local function Tourbillon()
    -- rafale : des feuilles balayees au ras du sol, en amont du joueur
    if not SunsetSaisons:Dehors() or #tProches == 0 then return end
    local vEye = EyePos()
    local vDir = vVent:GetNormalized()
    local vCote = Vector(-vDir.y, vDir.x, 0)
    local n = Qualite() == 2 and 22 or 10
    for _ = 1, n do
        if not PeutEmettre() then return end
        local vP = vEye - vDir * math.Rand(150, 520) + vCote * math.Rand(-320, 320)
        tTraceSol.start = vP + Vector(0, 0, 60)
        tTraceSol.endpos = vP - Vector(0, 0, 300)
        local tr = util.TraceLine(tTraceSol)
        if tr.Hit and not tr.StartSolid then
            local p = NouvelleFeuille(tr.HitPos + Vector(0, 0, math.Rand(4, 36)))
            if p then
                p.prise = math.Rand(1.2, 1.8)
                p.chute = math.Rand(4, 12)
                p:SetDieTime(math.Rand(6, 10))
            end
        end
    end
end

hook.Add("Think", "SunsetSaisons:Feuilles", function()
    if not SunsetSaisons.bAutomne then return end
    -- SUNSET PERF 29/10/2026 : capture du 28/10 : 31 Ko/s. vVent garde le meme objet (lu par Penser et par les
    -- feuilles d'avant un lua refresh), l'oeil est lu une fois par image (2 EyePos -> 1)
    local vNouveau
    vNouveau, fRafale = SunsetSaisons:Vent()
    vVent:Set(vNouveau)
    local vEye = EyePos()
    if pEmitter then pEmitter:SetPos(vEye) end

    -- debut de rafale : son + tourbillon (une fois par rafale)
    if fRafale > 0.35 and not bRafaleEnCours then
        bRafaleEnCours = true
        hook.Run("SunsetSaisons.Rafale", vVent)
        if Qualite() > 0 then Tourbillon() end
    elseif fRafale < 0.1 then
        bRafaleEnCours = false
    end

    local q = Qualite()
    if q == 0 then return end
    local t = CurTime()
    if t > fProchainScan then
        fProchainScan = t + 0.5
        SunsetSaisons:ArbresProches(vEye, F.Rayon, tProches)
    end
    if #tProches == 0 or not PeutEmettre() then return end

    local dt = FrameTime()
    local fMult = (1 + fRafale * 2.5) * (q == 2 and 1 or 0.45)
    local vFwd = EyeVector()
    for _, idx in ipairs(tProches) do
        local tA = tArbres[idx]
        local tT = SunsetSaisons:TypeArbre(tA.type)
        if tT then
            local a = (tAccu[idx] or math.random()) + tT.chute * dt * fMult
            if a >= 1 then
                a = a - 1
                -- seulement les arbres dans le champ de vision (ou tout pres)
                local vTo = tA.pos - vEye
                local fDist = vTo:Length()
                if fDist < 700 or vTo:Dot(vFwd) > fDist * 0.2 then
                    local h = tT.houppier
                    local r = h[3] * math.sqrt(math.random()) * 0.9
                    local th = math.random() * 6.2832
                    NouvelleFeuille(tA.pos + Vector(math.cos(th) * r, math.sin(th) * r, math.Rand(h[1], h[2])))
                    if not PeutEmettre() then tAccu[idx] = a return end
                end
            end
            tAccu[idx] = a
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Feuilles", function()
    if not SunsetSaisons.bAutomne and pEmitter then
        pEmitter:Finish()
        pEmitter = nil
    end
end)

hook.Add("ShutDown", "SunsetSaisons:Feuilles", function()
    if pEmitter then pEmitter:Finish() pEmitter = nil end
end)

