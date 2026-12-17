-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_hiver.lua
--[[
    SunsetEasyRP - Saisons
    Client : neige qui tombe, bruit des pas dans la neige

    Pense pour couter presque rien (joueurs en 32 bits, PC modestes) :
      - la neige est faite de deux blocs de flocons (IMesh) prepares une fois, deplaces d'un bloc
        pour suivre la camera : 8 dessins par image, aucun calcul par flocon, aucune trace ;
      - dehors / dedans : un seul test partage, deux fois par seconde (SunsetSaisons:Dehors) ;
      - hors de l'hiver, les hooks de ce fichier sont retires.
]]--

local C = SunsetSaisons.Config
local H = C.Hiver
local N = H.Neige
local fDistPas = H.Pas.Distance

local MAT_FLOCON = Material("sunseteasy_saisons/neige/flocons")

local tCouches = {}       -- { mesh, bloc, hauteur, chute }
local fVisible = 0        -- 0 = dedans, 1 = dehors
local fAlphaPosee = -1

-- ---------------------------------------------------------------------------
-- Blocs de flocons
-- ---------------------------------------------------------------------------
local function Detruire()
    for _, c in ipairs(tCouches) do
        if c.mesh then c.mesh:Destroy() end
    end
    tCouches = {}
end

-- Un flocon = deux carres en croix (visibles de tous les cotes sans avoir a les tourner vers la
-- camera). Le bloc contient deux fois la hauteur : le bas est la copie du haut, la chute boucle
-- sans raccord en decalant simplement le bloc.
local function Construire(tR, iQualite)
    local n = tR.Flocons[iQualite]
    if not n or n <= 0 then return end
    local fTuile = 1 / N.Atlas
    local v = Vector()
    local m = Mesh(MAT_FLOCON)
    mesh.Begin(m, MATERIAL_QUADS, n * 4)
    for _ = 1, n do
        local x, y, z = math.Rand(0, tR.Bloc), math.Rand(0, tR.Bloc), math.Rand(0, tR.Hauteur)
        local r = math.Rand(tR.Taille[1], tR.Taille[2])
        local a = math.Rand(0, 3.14)
        local cx, cy = math.cos(a) * r, math.sin(a) * r
        local u = math.random(0, N.Atlas - 1) * fTuile
        local w = math.random(0, N.Atlas - 1) * fTuile
        local iAlpha = math.random(150, 255)
        for iEtage = 0, 1 do
            local zz = z + iEtage * tR.Hauteur
            for iSens = 0, 1 do
                local dx, dy = cx, cy
                if iSens == 1 then dx, dy = -cy, cx end
                v:SetUnpacked(x - dx, y - dy, zz - r)
                mesh.Position(v) mesh.TexCoord(0, u, w + fTuile) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x + dx, y + dy, zz - r)
                mesh.Position(v) mesh.TexCoord(0, u + fTuile, w + fTuile) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x + dx, y + dy, zz + r)
                mesh.Position(v) mesh.TexCoord(0, u + fTuile, w) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x - dx, y - dy, zz + r)
                mesh.Position(v) mesh.TexCoord(0, u, w) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    tCouches[#tCouches + 1] = { mesh = m, bloc = tR.Bloc, hauteur = tR.Hauteur, chute = tR.Chute }
end

local function Reconstruire()
    Detruire()
    if not SunsetSaisons.bHiver then return end
    local iQualite = SunsetSaisons.CV.feuilles:GetInt()
    if iQualite <= 0 then return end
    -- une couche par image : l'ecriture d'un IMesh ne peut pas etre coupee en plusieurs images
    Construire(N.Pres, iQualite)
    timer.Simple(0, function()
        if SunsetSaisons.bHiver and #tCouches == 1 then Construire(N.Loin, iQualite) end
    end)
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local mBloc = Matrix()
local vDecal = Vector()
local fDxVent, fDyVent, fDernier = 0, 0, 0

local function DessinerNeige(vEye, t)
    local fTempete = SunsetSaisons:Tempete()
    fVisible = math.Approach(fVisible, SunsetSaisons:Dehors() and 1 or 0, FrameTime() * 1.6)
    if fVisible <= 0.01 then return end
    local fAlpha = fVisible * Lerp(fTempete, N.Alpha, N.AlphaTempete)
    if math.abs(fAlpha - fAlphaPosee) > 0.01 then
        fAlphaPosee = fAlpha
        MAT_FLOCON:SetFloat("$alpha", fAlpha)
    end
    -- le vent s'accumule pour que changer de vitesse (tempete) ne fasse pas sauter les flocons
    local vVent = SunsetSaisons:Vent(t)
    local fDt = math.min(t - fDernier, 0.2)
    fDernier = t
    local fForce = Lerp(fTempete, 1, H.Tempete.Vent)
    fDxVent = fDxVent + vVent.x * fForce * fDt
    fDyVent = fDyVent + vVent.y * fForce * fDt

    render.SetMaterial(MAT_FLOCON)
    for _, c in ipairs(tCouches) do
        local L, fH = c.bloc, c.hauteur
        local fChute = t * c.chute * Lerp(fTempete, 1, 1.5)
        local ox, oy = fDxVent % L, fDyVent % L
        local ix = math.floor((vEye.x - ox) / L + 0.5)
        local iy = math.floor((vEye.y - oy) / L + 0.5)
        local z = math.floor((vEye.z + fChute) / fH) * fH - fChute - fH * 0.5
        for a = -1, 0 do
            for b = -1, 0 do
                vDecal:SetUnpacked((ix + a) * L + ox, (iy + b) * L + oy, z)
                mBloc:SetTranslation(vDecal)
                cam.PushModelMatrix(mBloc)
                c.mesh:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

local function Dessiner(bDepth, bSky)
    if bDepth or bSky then return end
    local t = CurTime()
    if tCouches[1] then DessinerNeige(EyePos(), t) end
end

-- ---------------------------------------------------------------------------
-- Pas dans la neige (son), seulement autour de la camera
-- ---------------------------------------------------------------------------
local tTracePas = { mask = MASK_SOLID_BRUSHONLY }
local vBas, vHaut = Vector(0, 0, -24), Vector(0, 0, 6)

local function Pas(pPlayer, vPos)
    if vPos:DistToSqr(EyePos()) > fDistPas * fDistPas then return end
    tTracePas.start = vPos + vHaut
    tTracePas.endpos = vPos + vBas
    local tr = util.TraceLine(tTracePas)
    if not tr.Hit or not SunsetSaisons:SurNeige(tr) then return end
    local fVol = math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1) * H.Sons.Volume
    if fVol > 0 then
        sound.Play(H.Sons.Pas[math.random(#H.Sons.Pas)], tr.HitPos, 62, math.random(92, 108), fVol)
    end
end

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local function Etat()
    if SunsetSaisons.bHiver then
        hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Neige", Dessiner)
        hook.Add("PlayerFootstep", "SunsetSaisons:Neige", Pas)
        Reconstruire()
    else
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Neige")
        hook.Remove("PlayerFootstep", "SunsetSaisons:Neige")
        Detruire()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Neige", Etat)
cvars.AddChangeCallback("saisons_qualite", function() Reconstruire() end, "SunsetSaisons:Neige")

-- ---------------------------------------------------------------------------
-- Boule de neige recue : l'ecran se voile de blanc un court instant
-- ---------------------------------------------------------------------------
local fFinVoile = 0
local function Voile()
    local fReste = fFinVoile - CurTime()
    if fReste <= 0 then
        hook.Remove("HUDPaint", "SunsetSaisons:VoileNeige")
        return
    end
    surface.SetDrawColor(255, 255, 255, math.min(fReste, 0.5) * 220)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

net.Receive("SunsetSaisons:BouleTouche", function()
    fFinVoile = CurTime() + 0.7
    hook.Add("HUDPaint", "SunsetSaisons:VoileNeige", Voile)
end)

