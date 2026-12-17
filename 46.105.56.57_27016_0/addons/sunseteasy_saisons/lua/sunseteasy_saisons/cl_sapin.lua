-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_sapin.lua
--[[
    SunsetEasyRP - Saisons
    Client : decoration du grand sapin de la carte (periode noel)

    Le sapin est un prop statique de la carte (Carte().sapin : centre, profil du feuillage mesure
    dans la BSP, hauteur de l'etoile). Rien n'est cree cote serveur, tout est dessine ici :
      - trois guirlandes lumineuses en spirale qui retombent un peu entre deux branches
        (blanc chaud, multicolore, doree), deux blocs (IMesh) qui scintillent en alternance ;
      - une soixantaine de boules brillantes (rouge, or, bleu, argent), plus petites vers la cime ;
      - une grande etoile doree en relief qui tourne a la cime, avec halo, rayons et lumiere.
    Rien au-dela de DISTANCE, et tout est retire hors periode ou avec saisons_decors 0.
]]--

local DISTANCE = 5000           -- guirlandes et boules
local DISTANCE_ETOILE = 9000    -- l'etoile se voit de loin

local MAT_CABLE = Material("sunseteasy_saisons/neige/cable")
local MAT_GLOW = Material("sprites/light_glow02_add")
local function MateriauHalo(sNom)
    return CreateMaterial(sNom, "UnlitGeneric", {
        ["$basetexture"] = "sunseteasy_saisons/neige/halo",
        ["$additive"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
        ["$nocull"] = "1",
    })
end
local tHalos = { MateriauHalo("sunseteasy_saisons_sapin_a"), MateriauHalo("sunseteasy_saisons_sapin_b") }
local MAT_ETOILE = CreateMaterial("sunseteasy_saisons_etoile", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white",
    ["$vertexcolor"] = "1",
    ["$nocull"] = "1",
})

local MODELE_BOULE = "models/hunter/misc/sphere025x025.mdl"
local COULEURS_BOULES = {
    { 0.80, 0.06, 0.08 },   -- rouge
    { 0.92, 0.66, 0.14 },   -- or
    { 0.14, 0.30, 0.85 },   -- bleu
    { 0.80, 0.80, 0.86 },   -- argent
}
local GUIRLANDES = {
    { phase = 0, couleurs = { { 255, 214, 140 } } },                                              -- blanc chaud
    { phase = 2.094, couleurs = { { 255, 40, 40 }, { 40, 255, 70 }, { 60, 110, 255 }, { 255, 190, 40 } } },  -- multicolore
    { phase = 4.189, couleurs = { { 255, 180, 50 }, { 255, 150, 30 } } },                          -- doree
}

local tSapin                -- Carte().sapin
local mCable, tMeshes       -- guirlandes
local tBoules               -- { pos, echelle, couleur }
local mEtoile
local eBoule
local bActif = false

-- ---------------------------------------------------------------------------
-- Construction
-- ---------------------------------------------------------------------------
-- rayon du feuillage a la hauteur z (profil = { z1, r1, z2, r2, ... }, interpolation lineaire)
local function Rayon(z)
    local p = tSapin.profil
    if z <= p[1] then return p[2] end
    for i = 3, #p - 1, 2 do
        if z <= p[i] then
            local f = (z - p[i - 2]) / (p[i] - p[i - 2])
            return Lerp(f, p[i - 1], p[i + 1])
        end
    end
    return p[#p]
end

local function Quad(v1, v2, v3, v4, r, g, b)
    mesh.Position(v1) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v2) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v3) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v4) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
end

-- points d'une guirlande : spirale collee au feuillage, qui retombe entre deux accroches
local Z_BAS, Z_HAUT, TOURS = 165, 860, 5.5
local PAS_CABLE, PAS_AMPOULE, ACCROCHE, FLECHE = 10, 26, 64, 7

local function Spirale(fPhase)
    local vC = tSapin.centre
    local function Point(t)
        local z = Z_BAS + t * (Z_HAUT - Z_BAS)
        local a = fPhase + t * TOURS * 2 * math.pi
        local r = Rayon(z) * 0.97
        return Vector(vC.x + math.cos(a) * r, vC.y + math.sin(a) * r, vC.z + z)
    end
    local tCable, tAmpoules = {}, {}
    local vAvant = Point(0)
    local fLong, fCable, fAmpoule = 0, 0, PAS_AMPOULE * 0.5
    local function Ajouter(v, fL)
        local fAcc = (fL % ACCROCHE) / ACCROCHE
        return v - Vector(0, 0, FLECHE * math.sin(fAcc * math.pi))
    end
    tCable[1] = Ajouter(vAvant, 0)
    local n = 6000
    for i = 1, n do
        local v = Point(i / n)
        fLong = fLong + v:Distance(vAvant)
        vAvant = v
        if fLong - fCable >= PAS_CABLE or i == n then
            fCable = fLong
            tCable[#tCable + 1] = Ajouter(v, fLong)
        end
        if fLong >= fAmpoule then
            fAmpoule = fAmpoule + PAS_AMPOULE
            tAmpoules[#tAmpoules + 1] = Ajouter(v, fLong) - Vector(0, 0, 2.5)
        end
    end
    return tCable, tAmpoules
end

local vEpais = Vector(0, 0, 0.7)

local function ConstruireGuirlandes()
    local tCables, tLots = {}, { {}, {} }
    local nCable, iRang = 0, 0
    for _, g in ipairs(GUIRLANDES) do
        local tC, tA = Spirale(g.phase)
        tCables[#tCables + 1] = tC
        nCable = nCable + #tC - 1
        for i, v in ipairs(tA) do
            iRang = iRang + 1
            local t = tLots[iRang % 2 + 1]
            t[#t + 1] = { v, g.couleurs[i % #g.couleurs + 1] }
        end
    end
    mCable = Mesh(MAT_CABLE)
    mesh.Begin(mCable, MATERIAL_QUADS, nCable)
    for _, tC in ipairs(tCables) do
        for i = 1, #tC - 1 do
            local a, b = tC[i], tC[i + 1]
            Quad(a - vEpais, b - vEpais, b + vEpais, a + vEpais, 255, 255, 255)
        end
    end
    mesh.End()

    tMeshes = {}
    local r = 6
    local vX, vY, vZ = Vector(r, 0, 0), Vector(0, r, 0), Vector(0, 0, r)
    for i = 1, 2 do
        local m = Mesh(tHalos[i])
        mesh.Begin(m, MATERIAL_QUADS, #tLots[i] * 3)
        for _, a in ipairs(tLots[i]) do
            local v, c = a[1], a[2]
            Quad(v - vX - vZ, v + vX - vZ, v + vX + vZ, v - vX + vZ, c[1], c[2], c[3])
            Quad(v - vY - vZ, v + vY - vZ, v + vY + vZ, v - vY + vZ, c[1], c[2], c[3])
            Quad(v - vX - vY, v + vX - vY, v + vX + vY, v - vX + vY, c[1], c[2], c[3])
        end
        mesh.End()
        tMeshes[i] = m
    end
end

-- boules : toujours les memes places (tirage fixe), plus nombreuses en bas comme sur un vrai sapin
local function ConstruireBoules()
    tBoules = {}
    local iGraine = 20261201
    local function Hasard()
        iGraine = (iGraine * 1103515245 + 12345) % 2147483648
        return iGraine / 2147483648
    end
    local vC = tSapin.centre
    local N, Z0, Z1 = 64, 175, 820
    local fOr = math.pi * (3 - math.sqrt(5))     -- angle d'or : boules bien reparties autour
    for i = 1, N do
        local u = (i - 0.5) / N
        local z = Z0 + (1 - math.sqrt(1 - u)) * (Z1 - Z0) + (Hasard() - 0.5) * 20
        local a = i * fOr + (Hasard() - 0.5) * 0.4
        local r = Rayon(z) * (0.86 + Hasard() * 0.06)
        local fH = (z - Z0) / (Z1 - Z0)
        local fEchelle = Lerp(fH, 2.3, 1.4) * (0.9 + Hasard() * 0.2)
        local mEchelle = Matrix()        -- matrice d'echelle prete : rien a allouer au dessin
        mEchelle:Scale(Vector(fEchelle, fEchelle, fEchelle))
        tBoules[i] = {
            pos = Vector(vC.x + math.cos(a) * r, vC.y + math.sin(a) * r, vC.z + z),
            echelle = fEchelle,
            matrice = mEchelle,
            couleur = COULEURS_BOULES[(i + math.floor(Hasard() * 2)) % #COULEURS_BOULES + 1],
        }
    end
end

-- etoile en relief : dix pointes alternees dans le plan (y, z), deux sommets devant et derriere
local function ConstruireEtoile()
    local R, r, P = 56, 22, 14
    local tBord = {}
    for k = 0, 9 do
        local a = math.pi / 2 + k * math.pi / 5
        local f = (k % 2 == 0) and R or r
        tBord[k] = Vector(0, math.cos(a) * f, math.sin(a) * f)
    end
    local vLum = Vector(0.55, 0.35, 0.75):GetNormalized()
    mEtoile = Mesh(MAT_ETOILE)
    mesh.Begin(mEtoile, MATERIAL_TRIANGLES, 20)
    for _, fCote in ipairs({ 1, -1 }) do
        local vSommet = Vector(P * fCote, 0, 0)
        for k = 0, 9 do
            local a, b = tBord[k], tBord[(k + 1) % 10]
            if fCote < 0 then a, b = b, a end
            local vN = (a - vSommet):Cross(b - vSommet):GetNormalized()
            local fL = 0.55 + 0.45 * math.max(0, vN:Dot(vLum))
            local cr, cg, cb = 255 * fL, 200 * fL, 60 * fL
            for _, v in ipairs({ vSommet, a, b }) do
                mesh.Position(v) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(cr, cg, cb, 255) mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

local function Construire()
    ConstruireGuirlandes()
    ConstruireBoules()
    ConstruireEtoile()
end

local function Vider()
    if mCable then mCable:Destroy() mCable = nil end
    if tMeshes then
        for _, m in ipairs(tMeshes) do m:Destroy() end
        tMeshes = nil
    end
    if mEtoile then mEtoile:Destroy() mEtoile = nil end
    if IsValid(eBoule) then eBoule:Remove() end
    eBoule, tBoules = nil, nil
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- positions fixes calculees une fois (le sapin ne bouge pas) : pas de Vector neuf a chaque image
local vPosEtoile, vPosLueur
local function PosEtoile()
    if not vPosEtoile then vPosEtoile = tSapin.centre + Vector(0, 0, tSapin.etoile) end
    return vPosEtoile
end

local function Pret()
    if not mEtoile then Construire() end
    return true
end

local mEtoileRot = Matrix()
local aEtoileRot = Angle()
local vVers, vEtincelle = Vector(), Vector()

local function DessinerOpaque(bDepth, bSky)
    if bDepth or bSky or not tSapin then return end
    local vEye = EyePos()
    local fDist = vEye:Distance(tSapin.centre)
    if fDist > DISTANCE_ETOILE then return end
    Pret()

    -- etoile qui tourne doucement a la cime
    local m = mEtoileRot
    m:Identity()
    m:Translate(PosEtoile())
    aEtoileRot:SetUnpacked(0, CurTime() * 20 % 360, 0)
    m:Rotate(aEtoileRot)
    cam.PushModelMatrix(m)
        render.SetMaterial(MAT_ETOILE)
        mEtoile:Draw()
    cam.PopModelMatrix()

    if fDist > DISTANCE then return end
    if not IsValid(eBoule) then
        eBoule = ClientsideModel(MODELE_BOULE, RENDERGROUP_OPAQUE)
        if not IsValid(eBoule) then return end
        eBoule:SetNoDraw(true)
        eBoule:SetMaterial("models/shiny")
    end
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0.32, 0.3, 0.3)
    render.SetModelLighting(BOX_TOP, 1, 0.95, 0.85)
    render.SetModelLighting(BOX_FRONT, 0.7, 0.65, 0.6)
    for _, b in ipairs(tBoules) do
        local c = b.couleur
        render.SetColorModulation(c[1], c[2], c[3])
        eBoule:EnableMatrix("RenderMultiply", b.matrice)
        eBoule:SetPos(b.pos)
        eBoule:SetupBones()
        eBoule:DrawModel()
    end
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
end

local COUL_HALO = Color(255, 200, 80)
local COUL_COEUR = Color(255, 250, 225)
local COUL_RAYON = Color(255, 215, 120)

local function DessinerTranslucide(bDepth, bSky)
    if bDepth or bSky or not tSapin or not mEtoile then return end
    local vEye = EyePos()
    local fDist = vEye:Distance(tSapin.centre)
    if fDist > DISTANCE_ETOILE then return end
    local now = CurTime()

    -- guirlandes : les deux blocs s'allument en alternance, en douceur
    if fDist < DISTANCE then
        local f = 0.5 + 0.5 * math.sin(now * 2.4)
        tHalos[1]:SetFloat("$alpha", 0.35 + 0.65 * f)
        tHalos[2]:SetFloat("$alpha", 1 - 0.65 * f)
        render.SetMaterial(MAT_CABLE)
        mCable:Draw()
        render.SetMaterial(tHalos[1])
        tMeshes[1]:Draw()
        render.SetMaterial(tHalos[2])
        tMeshes[2]:Draw()
    end

    -- etoile : halo qui respire, coeur blanc, rayons qui tournent
    local vE = PosEtoile()
    local fPouls = 0.85 + 0.15 * math.sin(now * 3)
    render.SetMaterial(MAT_GLOW)
    render.DrawSprite(vE, 280 * fPouls, 280 * fPouls, COUL_HALO)
    render.DrawSprite(vE, 120, 120, COUL_COEUR)
    vVers:Set(vEye)
    vVers:Sub(vE)
    vVers:Normalize()
    for k = 0, 7 do
        local fLong = (k % 2 == 0) and 430 or 260
        render.DrawQuadEasy(vE, vVers, 26, fLong * fPouls, COUL_RAYON, k * 45 + now * 10)
    end
    -- petites etincelles autour de l'etoile
    for k = 1, 6 do
        local a = now * 0.7 + k * 1.047
        local f = math.max(0, math.sin(now * 4 + k * 2.1))
        if f > 0.05 then
            vEtincelle:SetUnpacked(vE.x + math.cos(a) * 70, vE.y + math.sin(a) * 70, vE.z + math.sin(a * 1.7) * 40)
            render.DrawSprite(vEtincelle, 34 * f, 34 * f, COUL_COEUR)
        end
    end
end

-- lumiere doree de l'etoile, et une lueur chaude des guirlandes sur le bas du sapin
local function Lumieres()
    if not tSapin then return end
    local vEye = EyePos()
    if vEye:DistToSqr(tSapin.centre) > 3500 * 3500 then return end
    local d = DynamicLight(31337)
    if d then
        d.pos = PosEtoile()
        d.r, d.g, d.b = 255, 190, 80
        d.brightness = 2 + 0.4 * math.sin(CurTime() * 3)
        d.decay = 1000
        d.size = 650
        d.dietime = CurTime() + 1
    end
    local d2 = DynamicLight(31338)
    if d2 then
        if not vPosLueur then vPosLueur = tSapin.centre + Vector(0, 0, 320) end
        d2.pos = vPosLueur
        d2.r, d2.g, d2.b = 255, 170, 90
        d2.brightness = 0.6
        d2.decay = 1000
        d2.size = 480
        d2.dietime = CurTime() + 1
    end
end

local function Reconstruire()
    Vider()
    vPosEtoile, vPosLueur = nil, nil
    local tCarte = SunsetSaisons:Carte()
    tSapin = tCarte and tCarte.sapin
    local bOk = tSapin ~= nil and SunsetSaisons:Periode() == "noel" and SunsetSaisons.CV.decors:GetBool()
    if not bOk then
        tSapin = nil
        if bActif then
            hook.Remove("PostDrawOpaqueRenderables", "SunsetSaisons:Sapin")
            hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Sapin")
            hook.Remove("Think", "SunsetSaisons:Sapin")
            bActif = false
        end
        return
    end
    hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Sapin", DessinerOpaque)
    hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Sapin", DessinerTranslucide)
    hook.Add("Think", "SunsetSaisons:Sapin", Lumieres)
    bActif = true
end

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Sapin", Reconstruire)
cvars.AddChangeCallback("saisons_decors", function() Reconstruire() end, "SunsetSaisons:Sapin")
-- periode deja connue a l'arrivee du joueur (le hook de changement ne repasse pas forcement)
hook.Add("InitPostEntity", "SunsetSaisons:Sapin", function() timer.Simple(2, Reconstruire) end)

