-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_eau.lua
--[[
    SunsetEasyRP - Pompiers
    Client : jet d'eau, tuyau, aides du modele de vue

    Le jet (diffuse) de CHAQUE joueur qui arrose est dessine localement a partir
    de son etat reseau (GetSpraying) et de ses angles de vue : aucun
    message reseau par jet. La trajectoire est recalculee 60 fois/s pour soi,
    30 fois/s pour un joueur proche, 15 fois/s au-dela, et rien au-dela de
    Config.StreamDrawDistance.

    Le tuyau descend du raccord de la lance jusqu'au sol, derriere le porteur,
    et n'y traine que sur Config.HoseGroundLength unites.
]]--

local C = SunsetPompier.Config
local Lances = SunsetPompier.Lances

-- Placement du modele de la lance sur l'os "ValveBiped.base" du modele de vue
-- c_smg1 (calcule a partir de la poignee du SMG, reglable en jeu : pompier_vm)
SunsetPompier.VMPos = SunsetPompier.VMPos or Vector(-1.25, -2.617, -5.008)
SunsetPompier.VMAng = SunsetPompier.VMAng or Angle(-77.521, -90, 180)
-- Points du modele (repere du modele)
SunsetPompier.MUZZLE_LOCAL = Vector(13.342, -1.3, -5.326)
SunsetPompier.HOSE_LOCAL = Vector(-1.616, -1.3, -2.016)
SunsetPompier.HOSE_DIR_LOCAL = Vector(-0.976, 0, 0.216)

local matJet = Material("sunseteasy_pompier/eau_jet")
local matHose = Material("sunseteasy_pompier/tuyau")
local MAT_DROP = Material("particle/water/waterdrop_001a")
local MAT_SPLASH = { Material("effects/splash4"), Material("effects/splash2") }
local MAT_MIST = {}
for i = 1, 9 do MAT_MIST[i] = Material("particle/smokesprites_000" .. i) end

local SND_FLOW = "ambient/water/water_flow_loop1.wav"
local SND_HISS = "ambient/gas/steam_loop1.wav"
local SND_SPLASH = { "ambient/water/water_spray1.wav", "ambient/water/water_spray2.wav", "ambient/water/water_spray3.wav" }

local cvQuality = GetConVar("pompier_qualite")
local QUALITY = { [0] = 0.35, [1] = 0.65, [2] = 1 }

local vGravDrop = Vector(0, 0, -520)
local vGravMist = Vector(0, 0, -60)
local vGravSplash = Vector(0, 0, -300)
local vUp = Vector(0, 0, 1)

local colHalo = Color(200, 220, 255, 70)
local colHose = Color(255, 255, 255, 255)

local math_random, math_Rand, math_min, math_max, math_floor = math.random, math.Rand, math.min, math.max, math.floor

surface.CreateFont("SunsetPompier.HUD", { font = "Roboto", size = 18, weight = 600, extended = true })

-- ---------------------------------------------------------------------------
-- Bout de la lance
-- ---------------------------------------------------------------------------

-- Point du modele de vue (dessine avec son propre FOV) ramene dans le FOV du
-- monde, a partir de ses composantes dans le repere de l'oeil.
local function ViewModelPoint(fF, fR, fU)
    local vs = render.GetViewSetup and render.GetViewSetup()
    local vEye, aEye, fW, fV
    if vs and vs.fov and vs.fovviewmodel then
        vEye, aEye, fW, fV = vs.origin, vs.angles, vs.fov, vs.fovviewmodel
    else
        vEye, aEye, fW, fV = EyePos(), EyeAngles(), LocalPlayer():GetFOV(), 54
    end
    local k = math.tan(math.rad(fW) * 0.5) / math.max(math.tan(math.rad(fV) * 0.5), 0.01)
    return vEye + aEye:Forward() * fF + aEye:Right() * (fR * k) + aEye:Up() * (fU * k)
end

-- Appele par le SWEP en dessinant le modele de vue : memorise le bout de la
-- lance dans le repere de l'oeil (pas de retard quand on tourne la tete)
function SunsetPompier:StoreViewModelMuzzle(w, vMuzzle)
    local vEye, aEye = EyePos(), EyeAngles()
    local vOff = vMuzzle - vEye
    w.fVMF, w.fVMR, w.fVMU = vOff:Dot(aEye:Forward()), vOff:Dot(aEye:Right()), vOff:Dot(aEye:Up())
    w.iVMFrame = FrameNumber()
end

local function GetMuzzle(w, pOwner, bFirstPerson)
    if bFirstPerson and w.iVMFrame and FrameNumber() - w.iVMFrame <= 2 then
        return ViewModelPoint(w.fVMF, w.fVMR, w.fVMU)
    end
    if not bFirstPerson then
        local iAtt = w.iMuzzleAtt
        if iAtt == nil then iAtt = w:LookupAttachment("muzzle") or 0 w.iMuzzleAtt = iAtt end
        if iAtt > 0 then
            local a = w:GetAttachment(iAtt)
            if a then return a.Pos end
        end
    end
    return (SunsetPompier:StreamStart(pOwner))
end

local function IsFirstPerson(pOwner)
    return pOwner == LocalPlayer() and not pOwner:ShouldDrawLocalPlayer()
end

-- ---------------------------------------------------------------------------
-- Particules du jet
-- ---------------------------------------------------------------------------
local function Drop(em, tPath, n, P)
    local i = math_random(math_max(2, math_floor(n * 0.3)), n)
    local a, b = tPath[i - 1], tPath[i]
    local p = em:Add(MAT_DROP, LerpVector(math_random(), a, b))
    if not p then return end
    local vVel = (b - a) * (0.85 / P.dt)
    vVel:Add(VectorRand() * 35)
    p:SetVelocity(vVel)
    p:SetDieTime(math_Rand(0.25, 0.45))
    p:SetStartAlpha(200)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(1.2, 2.2))
    p:SetEndSize(0.6)
    p:SetColor(220, 230, 255)
    p:SetGravity(vGravDrop)
end

local function Mist(em, vFrom, vDir, P)
    local vSpread = VectorRand()
    vSpread:Sub(vDir * vSpread:Dot(vDir))
    local p = em:Add(MAT_MIST[math_random(9)], vFrom + vDir * math_Rand(4, 20))
    if not p then return end
    p:SetVelocity(vDir * math_Rand(450, 750) + vSpread * (math_random() * 750 * (P.cone or 0.3)))
    p:SetDieTime(math_Rand(0.45, 0.8))
    p:SetStartAlpha(45)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(3, 6))
    p:SetEndSize(math_Rand(45, 70))
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-1, 1))
    p:SetColor(215, 225, 240)
    p:SetAirResistance(220)
    p:SetGravity(vGravMist)
end

local function Splash(em, vHit, vN)
    local p = em:Add(MAT_SPLASH[math_random(2)], vHit + vN * 2)
    if p then
        p:SetVelocity(vN * math_Rand(50, 120) + VectorRand() * 60)
        p:SetDieTime(math_Rand(0.3, 0.55))
        p:SetStartAlpha(140)
        p:SetEndAlpha(0)
        p:SetStartSize(math_Rand(3, 6))
        p:SetEndSize(math_Rand(18, 30))
        p:SetRoll(math_Rand(0, 360))
        p:SetRollDelta(math_Rand(-2, 2))
        p:SetColor(230, 235, 245)
        p:SetAirResistance(30)
        p:SetGravity(vGravSplash)
    end
    if math_random() < 0.5 then
        local d = em:Add(MAT_DROP, vHit + vN * 2)
        if d then
            d:SetVelocity(vN * math_Rand(80, 180) + VectorRand() * 90)
            d:SetDieTime(math_Rand(0.4, 0.7))
            d:SetStartAlpha(200)
            d:SetEndAlpha(0)
            d:SetStartSize(math_Rand(1, 2))
            d:SetEndSize(0.5)
            d:SetColor(220, 230, 255)
            d:SetGravity(vGravDrop)
        end
    end
end

local function Particles(w, pOwner, fDt, fNow, d2)
    if d2 > 2500 * 2500 then return end
    local tPath, n = w.tPath, w.nPath
    if not tPath or not n or n < 2 then return end

    local em = w.emitter
    if not em then
        em = ParticleEmitter(pOwner:GetPos(), false)
        if not em then return end
        w.emitter = em
    end
    em:SetPos(tPath[math_floor((n + 1) / 2)])

    local fQ = QUALITY[cvQuality and cvQuality:GetInt() or 2] or 1
    local fRate = fDt * fQ * (d2 < 1000 * 1000 and 1 or 0.45)
    local P = C.Jet

    local vMz = GetMuzzle(w, pOwner, IsFirstPerson(pOwner))
    w.aMist = (w.aMist or 0) + 45 * fRate
    while w.aMist >= 1 do w.aMist = w.aMist - 1 Mist(em, vMz, w.vDir, P) end
    w.aDrop = (w.aDrop or 0) + 20 * fRate
    while w.aDrop >= 1 do w.aDrop = w.aDrop - 1 Drop(em, tPath, n, P) end

    if w.bHit then
        local vHit = tPath[n]
        w.aSplash = (w.aSplash or 0) + 18 * fRate
        while w.aSplash >= 1 do w.aSplash = w.aSplash - 1 Splash(em, vHit, w.vHitN) end
        if fNow >= (w.fNextSplashSnd or 0) and d2 < 1800 * 1800 then
            w.fNextSplashSnd = fNow + math_Rand(0.3, 0.45)
            sound.Play(SND_SPLASH[math_random(3)], vHit, 70, math_random(90, 110), 0.6)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Sons de la lance
-- ---------------------------------------------------------------------------
local function Sounds(w, bSpray)
    if bSpray then
        if not w.sndFlow then
            w.sndFlow = CreateSound(w, SND_FLOW)
            w.sndFlow:SetSoundLevel(72)
        end
        if not w.sndHiss then
            w.sndHiss = CreateSound(w, SND_HISS)
            w.sndHiss:SetSoundLevel(68)
        end
        if not w.sndFlow:IsPlaying() or not w.sndHiss:IsPlaying() then
            w.sndFlow:PlayEx(0.55, 150)
            w.sndHiss:PlayEx(0.45, 95)
        end
    else
        if w.sndFlow and w.sndFlow:IsPlaying() then w.sndFlow:FadeOut(0.2) end
        if w.sndHiss and w.sndHiss:IsPlaying() then w.sndHiss:FadeOut(0.2) end
    end
end

function SunsetPompier:StopLanceEffects(w)
    if w.sndFlow then w.sndFlow:Stop() w.sndFlow = nil end
    if w.sndHiss then w.sndHiss:Stop() w.sndHiss = nil end
    if w.emitter then w.emitter:Finish() w.emitter = nil end
end

-- ---------------------------------------------------------------------------
-- Boucle : etat, trajectoires, particules, sons
-- ---------------------------------------------------------------------------
hook.Add("Think", "SunsetPompier:Eau", function()
    if next(Lances) == nil then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local vEye = EyePos()
    local fNow = CurTime()
    local fDt = math_min(FrameTime(), 0.1)
    local fStream2 = C.StreamDrawDistance * C.StreamDrawDistance
    local fHose2 = C.HoseDrawDistance * C.HoseDrawDistance

    for w in pairs(Lances) do
        if not IsValid(w) then
            Lances[w] = nil
        else
            local pOwner = w:GetOwner()
            local bActive = IsValid(pOwner) and not w:IsDormant() and pOwner:Alive() and pOwner:GetActiveWeapon() == w
            local d2 = bActive and vEye:DistToSqr(pOwner:GetPos()) or math.huge
            local bSpray = bActive and w:GetSpraying() and d2 < fStream2

            w.bDrawStream = bSpray
            w.bDrawHose = bActive and C.DrawHose and d2 < fHose2
            Sounds(w, bSpray)

            if bSpray then
                if fNow >= (w.fNextPath or 0) then
                    w.fNextPath = fNow + (pOwner == lp and 1 / 60 or (d2 < 1500 * 1500 and 1 / 30 or 1 / 15))
                    local vOrigin, vDir = SunsetPompier:StreamStart(pOwner)
                    w.tPath = w.tPath or {}
                    w.nPath, w.bHit, w.vHitN = SunsetPompier:WaterPath(vOrigin, vDir, pOwner, w.tPath)
                    w.vDir = vDir
                end
                if fDt > 0 then Particles(w, pOwner, fDt, fNow, d2) end
                w.fLastSpray = fNow
            elseif w.emitter and fNow - (w.fLastSpray or 0) > 3 then
                w.emitter:Finish()
                w.emitter = nil
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin du jet
-- ---------------------------------------------------------------------------
local function DrawFogCone(w, vMz)
    local vDir = w.vDir
    if not vDir then return end
    local fScroll = CurTime() * 6
    render.SetMaterial(matJet)
    render.StartBeam(3)
    colHalo.a = 60 render.AddBeam(vMz, 3, -fScroll, colHalo)
    colHalo.a = 35 render.AddBeam(vMz + vDir * 25, 16, 0.4 - fScroll, colHalo)
    colHalo.a = 0 render.AddBeam(vMz + vDir * 60, 34, 0.9 - fScroll, colHalo)
    render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPompier:Eau", function(bDepth, bSky)
    if bDepth or bSky or next(Lances) == nil then return end
    for w in pairs(Lances) do
        if IsValid(w) and w.bDrawStream and w.nPath and w.nPath >= 2 then
            local pOwner = w:GetOwner()
            if IsValid(pOwner) then
                local vMz = GetMuzzle(w, pOwner, IsFirstPerson(pOwner))
                DrawFogCone(w, vMz)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin du tuyau
-- ---------------------------------------------------------------------------
local tHose = {}
local tHoseTrace = { mask = MASK_SOLID_BRUSHONLY }

local function Bezier(t, a, b, c, d, v)
    local u = 1 - t
    local k0, k1, k2, k3 = u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t
    v:SetUnpacked(a.x * k0 + b.x * k1 + c.x * k2 + d.x * k3,
                  a.y * k0 + b.y * k1 + c.y * k2 + d.y * k3,
                  a.z * k0 + b.z * k1 + c.z * k2 + d.z * k3)
end

local function HoseColor(vPos)
    local lc = render.GetLightColor(vPos)
    colHose.r = math_min(255, 60 + lc.x * 300)
    colHose.g = math_min(255, 60 + lc.y * 300)
    colHose.b = math_min(255, 60 + lc.z * 300)
    return colHose
end

local function DrawBeamList(n, fWidth, col)
    render.SetMaterial(matHose)
    render.StartBeam(n)
    local s = 0
    for i = 1, n do
        if i > 1 then s = s + tHose[i]:Distance(tHose[i - 1]) end
        render.AddBeam(tHose[i], fWidth, s / 8, col)
    end
    render.EndBeam()
end

local function HosePoint(i)
    local v = tHose[i]
    if not v then v = Vector() tHose[i] = v end
    return v
end

-- Tuyau du monde : du raccord de la lance jusqu'au sol derriere les pieds, puis
-- un court bout qui traine (Config.HoseGroundLength)
local function DrawHoseWorld(w, pOwner, bFromFeet)
    local vFeet = pOwner:GetPos()
    local vBack = pOwner:GetForward()
    vBack.z = 0
    vBack:Normalize()
    vBack:Mul(-1)

    -- point de contact au sol, un peu derriere et a droite des pieds
    local vGround = vFeet + vBack * 18 + pOwner:GetRight() * 7
    tHoseTrace.start = vGround + vUp * 30
    tHoseTrace.endpos = vGround - vUp * 60
    local tr = util.TraceLine(tHoseTrace)
    if tr.Hit and not tr.StartSolid then vGround = tr.HitPos + vUp * 1.2 end

    local n = 0
    if not bFromFeet then
        local iAtt = w.iHoseAtt
        if iAtt == nil then iAtt = w:LookupAttachment("tuyau") or 0 w.iHoseAtt = iAtt end
        local a = iAtt > 0 and w:GetAttachment(iAtt)
        if not a then return end
        local vStart, vOut = a.Pos, a.Ang:Forward()
        local b = vStart + vOut * 14
        local c = vGround + vUp * 22 - vBack * 2
        for i = 0, 8 do
            n = n + 1
            Bezier(i / 8, vStart, b, c, vGround, HosePoint(n))
        end
    else
        n = n + 1
        HosePoint(n):Set(vGround)
    end

    local fTail = C.HoseGroundLength or 0
    if fTail > 1 then
        local vEnd = vGround + vBack * fTail + pOwner:GetRight() * (fTail * 0.25)
        tHoseTrace.start = vEnd + vUp * 30
        tHoseTrace.endpos = vEnd - vUp * 60
        local trEnd = util.TraceLine(tHoseTrace)
        if trEnd.Hit and not trEnd.StartSolid then vEnd = trEnd.HitPos + vUp * 1.2 end
        n = n + 1
        HosePoint(n):SetUnpacked((vGround.x + vEnd.x) * 0.5, (vGround.y + vEnd.y) * 0.5, (vGround.z + vEnd.z) * 0.5)
        n = n + 1
        HosePoint(n):Set(vEnd)
    end
    if n < 2 then return end
    DrawBeamList(n, 2.4, HoseColor(vGround + vUp * 20))
end

hook.Add("PostDrawOpaqueRenderables", "SunsetPompier:Tuyau", function(bDepth, bSky)
    if bSky or next(Lances) == nil then return end
    for w in pairs(Lances) do
        if IsValid(w) and w.bDrawHose then
            local pOwner = w:GetOwner()
            if IsValid(pOwner) then DrawHoseWorld(w, pOwner, IsFirstPerson(pOwner)) end
        end
    end
end)

-- Tuyau en premiere personne : part du raccord et plonge hors de l'ecran.
-- Dessine pendant le rendu du modele de vue, donc dans son repere.
function SunsetPompier:DrawHoseViewModel(cModel)
    if not C.DrawHose then return end
    local vStart = cModel:LocalToWorld(SunsetPompier.HOSE_LOCAL)
    local vOut = cModel:LocalToWorld(SunsetPompier.HOSE_LOCAL + SunsetPompier.HOSE_DIR_LOCAL) - vStart
    local aEye = EyeAngles()
    local vDown = -aEye:Up() * 0.5 - vUp * 0.5
    local b = vStart + vOut * 10
    local c = vStart + vOut * 18 + vDown * 24
    local d = vStart + vOut * 12 - aEye:Forward() * 4 + vDown * 75
    for i = 0, 7 do Bezier(i / 7, vStart, b, c, d, HosePoint(i + 1)) end
    DrawBeamList(8, 2.4, HoseColor(vStart))
end

-- ---------------------------------------------------------------------------
-- Modele de vue : le SMG est masque en ecrasant son os. Filet de securite :
-- si une autre arme utilise le meme modele de vue, on remet l'os a sa taille.
-- ---------------------------------------------------------------------------
local vOne = Vector(1, 1, 1)
hook.Add("PreDrawViewModel", "SunsetPompier:ResetVM", function(vm, pPlayer, wep)
    if vm.SunsetPompierBone and not (IsValid(wep) and wep:GetClass() == SunsetPompier.LANCE_CLASS) then
        vm:ManipulateBoneScale(vm.SunsetPompierBone, vOne)
        vm.SunsetPompierBone = nil
    end
end)

-- Reglage en jeu du placement de la lance en premiere personne
concommand.Add("pompier_vm", function(_, _, tArgs)
    local n = tonumber
    if #tArgs >= 3 then
        SunsetPompier.VMPos = Vector(n(tArgs[1]) or 0, n(tArgs[2]) or 0, n(tArgs[3]) or 0)
    end
    if #tArgs >= 6 then
        SunsetPompier.VMAng = Angle(n(tArgs[4]) or 0, n(tArgs[5]) or 0, n(tArgs[6]) or 0)
    end
    local p, a = SunsetPompier.VMPos, SunsetPompier.VMAng
    print(string.format("pompier_vm %.3f %.3f %.3f %.3f %.3f %.3f", p.x, p.y, p.z, a.p, a.y, a.r))
end)

