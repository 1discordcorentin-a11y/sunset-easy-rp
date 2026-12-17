-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_sol.lua
--[[
    SunsetEasyRP - Saisons
    Client : tapis de feuilles au pied des arbres

    Pour chaque arbre a feuilles caduques, des feuilles (atlas de 16 feuilles dessinees) sont
    posees au sol, denses pres du tronc et de plus en plus rares vers le bord du houppier.
    Chaque feuille est posee par un trace vers le bas (elle suit trottoirs, pelouses, marches,
    toits d'abribus, et flotte sur l'eau). Tirage deterministe : tout le monde voit les memes.

    Les feuilles d'une meme zone (Config.Sol.Cellule) sont regroupees dans des IMesh d'au plus
    MAX_QUADS feuilles : construits en tache de fond (budget par image) quand la zone entre
    dans le rayon d'affichage, detruits quand elle en sort.
]]--

local C = SunsetSaisons.Config
local S = C.Sol
local MAT = Material("sunseteasy_automn/feuilles/sol")
-- Un IMesh s'ecrit d'un bloc dans une seule image (pas de pause possible entre mesh.Begin
-- et mesh.End) : on le garde petit. Sur rp_rockford_v2b une zone a au plus ~2200 feuilles.
local MAX_QUADS = 500                  -- par IMesh (4 sommets par feuille)
-- Les traces + render.GetLightColor coutent selon l'endroit : en plus du nombre de feuilles
-- par image (Config.Sol.FeuillesParImage), la construction rend la main apres ce temps.
-- Mesure en jeu le 26/10/2026 : pics de 52-59 ms a chaque capture avant ces limites.
local TEMPS_PAR_IMAGE = 0.002          -- secondes
local MASK = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER)
local UP = Vector(0, 0, 1)

-- SUNSET PERF 29/10/2026 : lua refresh : on reprend les zones (et leurs IMesh deja construits), la file et la
-- construction en cours de la version deja chargee (upvalues de son Think). Avant, le tapis disparaissait
-- et se reconstruisait, et les anciens IMesh n'etaient jamais detruits.
local tAncien = {}
do
    local tThink = hook.GetTable().Think
    local fn = tThink and tThink["SunsetSaisons:Sol"]
    for _ = 1, 2 do
        if not isfunction(fn) then break end
        local fMesure
        for i = 1, 255 do
            local sNom, v = debug.getupvalue(fn, i)
            if sNom == nil then break end
            tAncien[sNom] = v
            if sNom == "fn" and isfunction(v) then fMesure = v end
        end
        if tAncien.tCellules ~= nil then break end
        tAncien, fn = {}, fMesure   -- enveloppe du profileur : on regarde la fonction mesuree
    end
end

local tCellules = istable(tAncien.tCellules) and tAncien.tCellules or {}   -- [cle] = { arbres = {idx}, meshes = {}, etat = 0/1/2, visible }
local bPrepare = next(tCellules) ~= nil
local tFile = istable(tAncien.tFile) and tAncien.tFile or {}               -- cles a construire
local coTravail = type(tAncien.coTravail) == "thread" and tAncien.coTravail or nil   -- coroutine de construction en cours

-- generateur pseudo-aleatoire (Park-Miller) : meme tirage chez tout le monde
local function Rng(iSeed)
    local s = iSeed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function()
        s = (s * 16807) % 2147483647
        return s / 2147483647
    end
end

local function Preparer()
    if bPrepare then return end
    bPrepare = true
    for idx, tA in ipairs(SunsetSaisons:Arbres()) do
        local k = math.floor(tA.pos.x / S.Cellule) * 1000 + math.floor(tA.pos.y / S.Cellule)
        tCellules[k] = tCellules[k] or { arbres = {}, meshes = {}, etat = 0,
            centre = Vector((math.floor(tA.pos.x / S.Cellule) + 0.5) * S.Cellule, (math.floor(tA.pos.y / S.Cellule) + 0.5) * S.Cellule, tA.pos.z) }
        table.insert(tCellules[k].arbres, idx)
    end
end

local function Detruire(tCell)
    for _, m in ipairs(tCell.meshes) do
        if m and m.Destroy then m:Destroy() end
    end
    tCell.meshes = {}
    tCell.etat = 0
end

local function DetruireTout()
    for _, tCell in pairs(tCellules) do Detruire(tCell) end
    tFile = {}
    coTravail = nil
end

-- ---------------------------------------------------------------------------
-- Construction d'une zone (dans une coroutine)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : capture du 28/10 : Think SunsetSaisons:Sol 44 Ko/s, tout en construction de zones
-- (~1 Ko par feuille tentee : table de resultat de trace + table de feuille). Les feuilles sont rangees a plat, 13 nombres par
-- feuille, dans un tableau garde d'une zone a l'autre (une seule construction a la fois) : plus de
-- table par feuille. Et la trace ecrit son resultat dans une table reutilisee (champ output).
local QS = 13
local tQuads = {}

local function Construire(tCell)
    local nQuads = 0
    local fDensite = S.Densite[SunsetSaisons.CV.feuilles:GetInt()] or 0
    -- vecteurs reutilises : la trace et GetLightColor ne gardent pas ceux qu'on leur passe
    local vStart, vFin, vLum = Vector(), Vector(), Vector()
    local tRes = {}
    local tTrace = { mask = MASK, start = vStart, endpos = vFin, output = tRes }
    local iBudget = S.FeuillesParImage
    local iFait, fFin = 0, SysTime() + TEMPS_PAR_IMAGE
    for _, idx in ipairs(tCell.arbres) do
        local tA = SunsetSaisons:Arbres()[idx]
        local tT = SunsetSaisons:TypeArbre(tA.type)
        if tT and tT.sol then
            local R, N = tT.sol[1], math.floor(tT.sol[2] * fDensite)
            local rnd = Rng(idx * 7919 + 17)
            local ox, oy, oz = tA.pos.x, tA.pos.y, tA.pos.z
            for _ = 1, N do
                local u, v = rnd(), rnd()
                local r = R * u ^ 0.8
                local th = v * 6.2831853
                local x, y = ox + r * math.cos(th), oy + r * math.sin(th)
                local s = 4.2 + rnd() * 3.4
                local fYaw = rnd() * 6.2831853
                local iCase = math.floor(rnd() * 16)
                local fTeinte = 0.72 + rnd() * 0.28
                local fTilt = (rnd() - 0.5) * 0.8
                vStart:SetUnpacked(x, y, oz + 150)
                vFin:SetUnpacked(x, y, oz - 250)
                local tr = util.TraceLine(tTrace) or tRes   -- resultat ecrit dans tRes (output)
                if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6 and math.abs(tr.HitPos.z - oz) < 140 then
                    local z = tr.HitPos.z + 0.35
                    vLum:SetUnpacked(x, y, z + 6)
                    local col = render.GetLightColor(vLum)
                    local k = 255 * fTeinte * S.Luminosite
                    local nrm = tr.HitNormal
                    local b = nQuads * QS
                    nQuads = nQuads + 1
                    tQuads[b + 1], tQuads[b + 2], tQuads[b + 3], tQuads[b + 4] = x, y, z, s
                    tQuads[b + 5], tQuads[b + 6], tQuads[b + 7] = fYaw, iCase, fTilt
                    tQuads[b + 8] = math.min(255, math.floor((col.x ^ 0.4545) * k))
                    tQuads[b + 9] = math.min(255, math.floor((col.y ^ 0.4545) * k))
                    tQuads[b + 10] = math.min(255, math.floor((col.z ^ 0.4545) * k))
                    tQuads[b + 11], tQuads[b + 12], tQuads[b + 13] = nrm.x, nrm.y, nrm.z   -- relus 4 fois par feuille a l'ecriture
                end
                iFait = iFait + 1
                if iFait >= iBudget or SysTime() > fFin then
                    coroutine.yield()
                    iFait, fFin = 0, SysTime() + TEMPS_PAR_IMAGE
                end
            end
        end
    end

    -- ecriture des IMesh (plusieurs si la zone est tres boisee), chacun sur sa propre image
    -- et sans aucune allocation par feuille : tables et vecteur reutilises
    coroutine.yield()
    local tMeshes = {}
    local px, py, tu, tv, dz = {}, {}, {}, {}, {}
    local vPos = Vector()
    local i = 1
    while i <= nQuads do
        local n = math.min(MAX_QUADS, nQuads - i + 1)
        local m = Mesh()
        mesh.Begin(m, MATERIAL_QUADS, n)
        for j = i, i + n - 1 do
            local q = (j - 1) * QS
            local x, y, z, s, fYaw, iCase = tQuads[q + 1], tQuads[q + 2], tQuads[q + 3], tQuads[q + 4] * 0.5, tQuads[q + 5], tQuads[q + 6]
            local c, sn = math.cos(fYaw) * s, math.sin(fYaw) * s
            local nx, ny, nz = tQuads[q + 11], tQuads[q + 12], tQuads[q + 13]
            -- penche legerement la feuille (pas toutes parfaitement a plat)
            local fTilt = tQuads[q + 7]
            local dzA, dzB = fTilt * s * 0.35, -fTilt * s * 0.35
            local u0, v0 = (iCase % 4) * 0.25, math.floor(iCase / 4) * 0.25
            local u1, v1 = u0 + 0.25, v0 + 0.25
            local r, g, b = tQuads[q + 8], tQuads[q + 9], tQuads[q + 10]
            -- sommets : (-s,-s) (s,-s) (s,s) (-s,s) tournes de fYaw, projetes sur le plan du sol
            px[1], px[2], px[3], px[4] = -c + sn, c + sn, c - sn, -c - sn
            py[1], py[2], py[3], py[4] = -sn - c, sn - c, sn + c, -sn + c
            tu[1], tu[2], tu[3], tu[4] = u0, u1, u1, u0
            tv[1], tv[2], tv[3], tv[4] = v1, v1, v0, v0
            dz[1], dz[2], dz[3], dz[4] = dzA, dzA, dzB, dzB
            for k = 1, 4 do
                local vx, vy = x + px[k], y + py[k]
                -- suit la pente : z = z0 - (n.x*dx + n.y*dy)/n.z
                local vz = z - (nx * px[k] + ny * py[k]) / nz + dz[k]
                vPos:SetUnpacked(vx, vy, vz)   -- mesh.Position copie le vecteur
                mesh.Position(vPos)
                mesh.Normal(UP)
                mesh.TexCoord(0, tu[k], tv[k])
                mesh.Color(r, g, b, 255)
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
        tMeshes[#tMeshes + 1] = m
        i = i + n
        coroutine.yield()
    end
    return tMeshes
end

-- ---------------------------------------------------------------------------
-- Gestion des zones (toutes les 0,5 s) et construction (chaque image)
-- ---------------------------------------------------------------------------
local fProchain = isnumber(tAncien.fProchain) and tAncien.fProchain or 0

hook.Add("Think", "SunsetSaisons:Sol", function()
    if not SunsetSaisons.bAutomne or SunsetSaisons.CV.feuilles:GetInt() == 0 then return end
    local t = CurTime()
    if t > fProchain then
        fProchain = t + 0.5
        Preparer()
        local vEye = EyePos()
        local r2 = (S.Rayon + S.Cellule * 0.75) ^ 2
        local r2Garde = (S.Rayon + S.Cellule * 1.5) ^ 2
        for k, tCell in pairs(tCellules) do
            local dx, dy = tCell.centre.x - vEye.x, tCell.centre.y - vEye.y
            local d2 = dx * dx + dy * dy
            tCell.visible = d2 < r2
            if tCell.visible and tCell.etat == 0 then
                tCell.etat = 1
                tFile[#tFile + 1] = k
            elseif d2 > r2Garde and tCell.etat == 2 then
                Detruire(tCell)
            end
        end
    end

    -- construction en cours
    if not coTravail and #tFile > 0 then
        -- la zone la plus proche d'abord
        local vEye, iBest, fBest = EyePos(), 1, math.huge
        for i, kk in ipairs(tFile) do
            local c = tCellules[kk] and tCellules[kk].centre
            local d = c and ((c.x - vEye.x) ^ 2 + (c.y - vEye.y) ^ 2) or math.huge
            if d < fBest then iBest, fBest = i, d end
        end
        local k = table.remove(tFile, iBest)
        local tCell = tCellules[k]
        if tCell and tCell.etat == 1 then
            coTravail = coroutine.create(function()
                local tMeshes = Construire(tCell)
                tCell.meshes = tMeshes
                tCell.etat = 2
            end)
        end
    end
    if coTravail then
        local bOk, sErr = coroutine.resume(coTravail)
        if not bOk then
            ErrorNoHalt("[Automne] tapis de feuilles : " .. tostring(sErr) .. "\n")
            coTravail = nil
        elseif coroutine.status(coTravail) == "dead" then
            coTravail = nil
        end
    end
end)

hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Sol", function(bDepth, bSky, bSky3D)
    if bDepth or bSky or bSky3D then return end
    if not SunsetSaisons.bAutomne then return end
    render.SetMaterial(MAT)
    for _, tCell in pairs(tCellules) do
        if tCell.etat == 2 and tCell.visible then
            for _, m in ipairs(tCell.meshes) do m:Draw() end
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Sol", function()
    if not SunsetSaisons.bAutomne then DetruireTout() end
end)

-- changer la qualite reconstruit tout (densite differente)
cvars.AddChangeCallback("saisons_qualite", function() DetruireTout() end, "SunsetSaisons:Sol")

