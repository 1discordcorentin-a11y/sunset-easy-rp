-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_guirlandes.lua
--[[
    SunsetEasyRP - Saisons
    Client : guirlandes lumineuses (periode noel)

    L'ancien script dessinait chaque ampoule a chaque image. Ici tout est prepare une fois dans
    des blocs (IMesh) regroupes par zone : quelques dessins par image, quel que soit le nombre
    d'ampoules, et rien au-dela de Config.Guirlandes.Distance. Le scintillement ne change qu'une
    valeur de materiau toutes les 0,6 s. Aucune lumiere dynamique.

    Guirlandes : celles posees a l'outil + une entre les lampadaires voisins du centre-ville.
]]--

local G = SunsetSaisons.Config.Guirlandes

local MAT_CABLE = Material("sunseteasy_saisons/neige/cable")
local function MateriauHalo(sNom)
    return CreateMaterial(sNom, "UnlitGeneric", {
        ["$basetexture"] = "sunseteasy_saisons/neige/halo",
        ["$additive"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
        ["$nocull"] = "1",
    })
end
local tHalos = { MateriauHalo("sunseteasy_saisons_halo_a"), MateriauHalo("sunseteasy_saisons_halo_b") }

local tRecues = {}        -- guirlandes de l'outil
local tZones = {}         -- [cle] = { centre, cable = IMesh, halos = { IMesh, IMesh } }
local tAttente = {}       -- zones restant a construire
local bPretes = false
local iScintille = 0

-- ---------------------------------------------------------------------------
-- Construction
-- ---------------------------------------------------------------------------
local function Chainette(a, b, fFleche, fPas)
    local n = math.max(2, math.ceil(a:Distance(b) / fPas))
    local t = {}
    for i = 0, n do
        local f = i / n
        local v = LerpVector(f, a, b)
        v.z = v.z - fFleche * 4 * f * (1 - f)
        t[#t + 1] = v
    end
    return t
end

local function Decouper()
    local tSegments = {}
    for _, g in ipairs(tRecues) do
        tSegments[#tSegments + 1] = { Vector(g[1], g[2], g[3]), Vector(g[4], g[5], g[6]) }
    end
    local tCarte = SunsetSaisons:Carte()
    if tCarte and tCarte.centre and tCarte.lampadaires then
        local vC, fR, l = tCarte.centre.pos, tCarte.centre.rayon, tCarte.lampadaires
        local tLamp = {}
        for i = 1, #l - 3, 4 do
            local v = Vector(l[i], l[i + 1], l[i + 2] + G.HauteurLampadaire)
            if v:Distance2DSqr(vC) < fR * fR then tLamp[#tLamp + 1] = v end
        end
        local tTrace = { mask = MASK_SOLID_BRUSHONLY }
        local tVus = {}
        for i, a in ipairs(tLamp) do
            for j, b in ipairs(tLamp) do
                local d = a:Distance(b)
                if i < j and d > G.EcartLampadaires[1] and d < G.EcartLampadaires[2] and math.abs(a.z - b.z) < 24
                    and (tVus[i] or 0) < 2 and (tVus[j] or 0) < 2 then
                    tTrace.start, tTrace.endpos = a, b
                    if not util.TraceLine(tTrace).Hit then
                        tVus[i], tVus[j] = (tVus[i] or 0) + 1, (tVus[j] or 0) + 1
                        tSegments[#tSegments + 1] = { a, b }
                    end
                end
            end
        end
    end
    return tSegments
end

local function Regrouper(tSegments)
    local tBrut = {}
    for _, s in ipairs(tSegments) do
        local vM = (s[1] + s[2]) * 0.5
        local sCle = math.floor(vM.x / G.Zone) .. ":" .. math.floor(vM.y / G.Zone)
        local z = tBrut[sCle]
        if not z then
            z = { segments = {}, centre = Vector(0, 0, 0), n = 0 }
            tBrut[sCle] = z
        end
        z.segments[#z.segments + 1] = s
        z.centre = z.centre + vM
        z.n = z.n + 1
    end
    for _, z in pairs(tBrut) do
        z.centre = z.centre / z.n
        tAttente[#tAttente + 1] = z
    end
end

local function Quad(v1, v2, v3, v4, r, g, b)
    mesh.Position(v1) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v2) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v3) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v4) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
end

local vEpais = Vector(0, 0, 0.7)

local function ConstruireZone(z)
    local tPoints = {}
    local nCable = 0
    for _, s in ipairs(z.segments) do
        local tP = Chainette(s[1], s[2], G.Fleche, G.Pas)
        tPoints[#tPoints + 1] = tP
        nCable = nCable + #tP - 1
    end
    local mCable = Mesh(MAT_CABLE)
    mesh.Begin(mCable, MATERIAL_QUADS, nCable)
    for _, tP in ipairs(tPoints) do
        for i = 1, #tP - 1 do
            local a, b = tP[i], tP[i + 1]
            Quad(a - vEpais, b - vEpais, b + vEpais, a + vEpais, 255, 255, 255)
        end
    end
    mesh.End()

    local tAmpoules = { {}, {} }
    local iRang = 0
    for _, tP in ipairs(tPoints) do
        for i = 1, #tP do
            iRang = iRang + 1
            local t = tAmpoules[iRang % 2 + 1]
            t[#t + 1] = { tP[i], G.Couleurs[iRang % #G.Couleurs + 1] }
        end
    end
    local tMeshes = {}
    local r = G.TailleAmpoule
    for i = 1, 2 do
        local m = Mesh(tHalos[i])
        mesh.Begin(m, MATERIAL_QUADS, #tAmpoules[i] * 2)
        for _, a in ipairs(tAmpoules[i]) do
            local v, c = a[1], a[2]
            local vX, vY, vZ = Vector(r, 0, 0), Vector(0, r, 0), Vector(0, 0, r)
            Quad(v - vX - vZ, v + vX - vZ, v + vX + vZ, v - vX + vZ, c[1], c[2], c[3])
            Quad(v - vY - vZ, v + vY - vZ, v + vY + vZ, v - vY + vZ, c[1], c[2], c[3])
        end
        mesh.End()
        tMeshes[i] = m
    end
    tZones[#tZones + 1] = { centre = z.centre, cable = mCable, halos = tMeshes }
end

local function Vider()
    for _, z in ipairs(tZones) do
        z.cable:Destroy()
        z.halos[1]:Destroy()
        z.halos[2]:Destroy()
    end
    tZones, tAttente = {}, {}
    bPretes = false
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local function Dessiner(bDepth, bSky)
    if bDepth or bSky then return end
    -- une zone construite par image, jamais tout d'un coup
    local z = table.remove(tAttente)
    if z then ConstruireZone(z) end
    if not tZones[1] then return end
    local vEye = EyePos()
    local fMax = G.Distance * G.Distance
    local iEtape = math.floor(CurTime() / 0.6) % 2
    if iEtape ~= iScintille then
        iScintille = iEtape
        tHalos[1]:SetFloat("$alpha", iEtape == 0 and 1 or 0.35)
        tHalos[2]:SetFloat("$alpha", iEtape == 0 and 0.35 or 1)
    end
    for _, tZ in ipairs(tZones) do
        if tZ.centre:DistToSqr(vEye) < fMax then
            render.SetMaterial(MAT_CABLE)
            tZ.cable:Draw()
            render.SetMaterial(tHalos[1])
            tZ.halos[1]:Draw()
            render.SetMaterial(tHalos[2])
            tZ.halos[2]:Draw()
        end
    end
end

local function Reconstruire()
    Vider()
    if SunsetSaisons:Periode() ~= "noel" or not SunsetSaisons.CV.decors:GetBool() then
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Guirlandes")
        return
    end
    Regrouper(Decouper())
    bPretes = true
    hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Guirlandes", Dessiner)
end

net.Receive("SunsetSaisons:Guirlandes", function()
    local iLen = net.ReadUInt(24)
    local sData = net.ReadData(iLen)
    local sJson = sData and util.Decompress(sData)
    local t = sJson and util.JSONToTable(sJson)
    if not istable(t) then return end
    tRecues = t
    if bPretes then Reconstruire() end
end)

hook.Add("InitPostEntity", "SunsetSaisons:Guirlandes", function()
    timer.Simple(4, function()
        net.Start("SunsetSaisons:GuirlandesPret")
        net.SendToServer()
    end)
end)

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Guirlandes", Reconstruire)
cvars.AddChangeCallback("saisons_decors", function() Reconstruire() end, "SunsetSaisons:Guirlandes")

