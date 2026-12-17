-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/sunseteasy_pub/cl_rendu.lua
--[[
    Sunset EasyRP - PUBLICITES
    Rendu (client) : structure + image, et fantome du tool.

    Pour ne pas faire laguer :
      - le moteur n'appelle ENT:Draw que pour une pub dans le champ de
        vision et dans une zone visible de la map (render bounds + PVS) :
        aucun calcul d'angle a faire de notre cote ;
      - au-dela de Config.Distance : rien ; au-dela de 45 % de cette
        distance : plus les petits details (baguettes, projecteurs) ;
      - une face vue de dos n'est pas dessinee ;
      - la structure = un seul modele cube (PHX, livre avec GMod) redessine
        a chaque piece avec une matrice d'echelle : aucun contenu a
        telecharger pour les joueurs.

    /!\ HDR : image a Config.Luminosite (pas de blanc pur).
]]--

SunsetPub = SunsetPub or {}

surface.CreateFont("SunsetPub_Titre", { font = "Montserrat", size = 96, weight = 900, antialias = true })
surface.CreateFont("SunsetPub_Sous",  { font = "Montserrat", size = 48, weight = 700, antialias = true })

local MODELE  = "models/hunter/blocks/cube025x025x025.mdl"
local MATIERE = "models/debug/debugwhite" -- blanc eclaire par la map, teinte par piece
local LARG_2D = 1024                       -- largeur du canvas 3D2D d'une image

local csCube, vCubeTaille, vCubeCentre

local function cube()
    if IsValid(csCube) then return csCube end
    -- SUNSET PERF 28/10/2026 : modele garde dans SunsetPub (un lua refresh n'en cree plus un 2e)
    csCube = SunsetPub.csCube
    if not IsValid(csCube) then
        csCube = ClientsideModel(MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(csCube) then return end
        csCube:SetNoDraw(true)
        csCube:SetMaterial(MATIERE)
        csCube:DrawShadow(false)
        SunsetPub.csCube = csCube
    end
    local mn, mx = csCube:GetModelBounds()
    vCubeTaille = mx - mn
    vCubeCentre = (mn + mx) * 0.5
    return csCube
end

-- SUNSET PERF 28/10/2026 : 240 Ko/s de dechets a la capture joueur du 28/10 (un LocalToWorld =
-- un Vector + un Angle par piece, une quinzaine d'objets par face, a chaque image et pour chaque
-- pub visible). Une pub ne bouge que si un admin la deplace : la position et l'angle de chaque
-- piece et de chaque face sont gardes sur l'entite (tCache) et recalcules seulement si sa
-- position, son angle ou sa geometrie changent. Memes valeurs, rendu identique.
local vVersOeil = Vector(0, 0, 0)

-- Dessine les pieces de la structure. cTeinte : couleur unique (fantome).
local function dessinerBoites(vPos, aAng, geo, bDetails, cTeinte, tCache)
    local cs = cube()
    if not cs then return end
    for i, b in ipairs(geo.boites) do
        if bDetails or not b.detail then
            if not b.matrice then
                local vEch = Vector(b.taille.x / vCubeTaille.x, b.taille.y / vCubeTaille.y, b.taille.z / vCubeTaille.z)
                local m = Matrix()
                m:Scale(vEch)
                b.matrice = m
                -- le centre du modele (mis a l'echelle) doit tomber sur b.pos
                local vDecal = Vector(vCubeCentre.x * vEch.x, vCubeCentre.y * vEch.y, vCubeCentre.z * vEch.z)
                vDecal:Rotate(b.ang)
                b.posModele = b.pos - vDecal
            end
            local wp, wa
            local tB = tCache and tCache[i]
            if tB then
                wp, wa = tB[1], tB[2]
            else
                wp, wa = LocalToWorld(b.posModele, b.ang, vPos, aAng)
                if tCache then tCache[i] = { wp, wa } end
            end
            local c = cTeinte or b.col
            cs:SetRenderOrigin(wp)
            cs:SetRenderAngles(wa)
            cs:EnableMatrix("RenderMultiply", b.matrice)
            render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
            cs:InvalidateBoneCache()
            cs:SetupBones()
            cs:DrawModel()
        end
    end
    render.SetColorModulation(1, 1, 1)
end

-- Ouvre un contexte 3D2D sur une face d'image et appelle fn(w, h).
-- tCache[i] = { wp, avant, angle 3D2D, origine, echelle, hauteur } de la face i.
local function dessinerFace(vPos, aAng, f, geo, fn, tCache, i, vEye)
    local tF = tCache and tCache[i]
    if not tF then
        local wp, wa = LocalToWorld(f.pos, f.ang, vPos, aAng)
        local a = Angle(wa.p, wa.y, wa.r)
        a:RotateAroundAxis(a:Up(), 90)
        a:RotateAroundAxis(a:Forward(), 90)
        local nEchelle = geo.W / LARG_2D
        local h = geo.H / nEchelle
        -- x 2D = Forward (droite vue de face), y 2D = Right (vers le bas)
        local vOrigine = wp - a:Forward() * (geo.W / 2) - a:Right() * (geo.H / 2)
        tF = { wp, wa:Forward(), a, vOrigine, nEchelle, h }
        if tCache then tCache[i] = tF end
    end
    -- face vue de dos : invisible en 3D2D de toute facon
    vVersOeil:Set(vEye or EyePos())
    vVersOeil:Sub(tF[1])
    if vVersOeil:Dot(tF[2]) <= 0 then return end

    cam.Start3D2D(tF[4], tF[3], tF[5])
        fn(LARG_2D, tF[6])
    cam.End3D2D()
end

local COL_FOND  = Color(24, 26, 34)
local COL_ORANG = Color(232, 140, 70)
local COL_TXT   = Color(196, 198, 208)

local function dessinerImage(e, w, h, nAlpha, L)
    surface.SetMaterial(e.mat)
    surface.SetDrawColor(L, L, L, nAlpha)
    surface.DrawTexturedRectUV(0, 0, w, h, e.u0, e.v0, e.u1, e.v1)
end

local function contenuPub(w, h)
    local tPretes = SunsetPub.ImagesPretes()
    if #tPretes == 0 then
        surface.SetDrawColor(COL_FOND)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText("SUNSET EASYRP", "SunsetPub_Titre", w / 2, h / 2 - 36, COL_ORANG, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Votre publicite ici", "SunsetPub_Sous", w / 2, h / 2 + 52, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local L = math.Clamp(tonumber(SunsetPub.Config.Luminosite) or 225, 0, 255)
    local cur, prev, f = SunsetPub.ImageCourante(tPretes)
    -- fond noir : une image PNG transparente ne laisse pas voir le cadre
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, w, h)
    if prev then dessinerImage(prev, w, h, 255, L) end
    dessinerImage(cur, w, h, 255 * f, L)
end

function SunsetPub.DessinerPub(ent)
    local geo = ent.PubGeo
    if not geo then return end

    local vPos = ent:GetPos()
    local tDist = SunsetPub.Config.Distance or {}
    local nMax = tonumber(tDist[ent:GetSupport()]) or 4000
    local vEye = EyePos()
    local d2 = vEye:DistToSqr(vPos)
    if d2 > nMax * nMax then return end

    SunsetPub.DemarrerImages() -- la premiere pub vue lance les telechargements

    local aAng = ent:GetAngles()
    -- geometrie monde gardee tant que la pub n'a pas bouge (comparaison exacte des flottants)
    local c = ent.PubCache
    if not c or c.geo ~= geo or c.pos.x ~= vPos.x or c.pos.y ~= vPos.y or c.pos.z ~= vPos.z
        or c.ang.p ~= aAng.p or c.ang.y ~= aAng.y or c.ang.r ~= aAng.r then
        c = { geo = geo, pos = vPos, ang = aAng, boites = {}, faces = {} }
        ent.PubCache = c
    end
    dessinerBoites(vPos, aAng, geo, d2 < (nMax * 0.45) ^ 2, nil, c.boites)
    for i, f in ipairs(geo.faces) do
        dessinerFace(vPos, aAng, f, geo, contenuPub, c.faces, i, vEye)
    end
end

-- =====================================================
--  Fantome du tool : la pub telle qu'elle sera posee
-- =====================================================

local COL_FANTOME = Color(80, 220, 140)

local function contenuFantome(w, h)
    surface.SetDrawColor(80, 220, 140, 60)
    surface.DrawRect(0, 0, w, h)
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPub_Fantome", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" or not wep.GetMode or wep:GetMode() ~= "sunset_pub" then return end
    if not SunsetPub.PeutEditer(ply) then return end

    local tr = ply:GetEyeTrace()
    if IsValid(tr.Entity) and tr.Entity:GetClass() == "sunseteasy_pub" then return end

    local sType = GetConVarString("sunset_pub_type")
    local pos, ang = SunsetPub.Placement(ply, tr, sType)
    if not pos then return end
    local geo = SunsetPub.Geometrie(sType, GetConVarNumber("sunset_pub_taille") / 100)
    if not geo then return end

    render.SetBlend(0.45)
    dessinerBoites(pos, ang, geo, true, COL_FANTOME)
    render.SetBlend(1)
    for _, f in ipairs(geo.faces) do
        dessinerFace(pos, ang, f, geo, contenuFantome)
    end
end)

