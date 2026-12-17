-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_tombes.lua
--[[
    SunsetEasyRP - Saisons
    Client : noms graves sur les tombes nominatives (objet "tombe_nom", periode halloween)

    Un seul modele de pierre tombale (4e face, vierge avec un filet grave) : le texte
    ("R.I.P.", le nom, une epitaphe, l'annee) est dessine en 3D2D sur la face, avec un effet de
    gravure et la luminosite de l'endroit. Noms et epitaphes : Config.Tombes (sh_config.lua),
    attribues dans l'ordre par sh_props.lua (SunsetSaisons:NomsTombes), identiques pour tous.
]]--

local C = SunsetSaisons.Config
local LARGEUR = 225        -- largeur utile de la face, en pixels 3D2D (echelle 0,1)

surface.CreateFont("SunsetSaisons:TombeRIP", { font = "Roboto", size = 58, weight = 900, extended = true })
surface.CreateFont("SunsetSaisons:TombeNom", { font = "Roboto", size = 36, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons:TombeNomP", { font = "Roboto", size = 27, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons:TombeEpi", { font = "Roboto", size = 21, weight = 600, italic = true, extended = true })

local colClair, colFonce = Color(0, 0, 0), Color(0, 0, 0)

local function Grave(sTexte, sFont, y, fLum)
    colClair.r, colClair.g, colClair.b, colClair.a = 200 * fLum, 198 * fLum, 190 * fLum, 110
    colFonce.r, colFonce.g, colFonce.b, colFonce.a = 36 * fLum, 34 * fLum, 32 * fLum, 235
    draw.SimpleText(sTexte, sFont, 0, y + 2, colClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sTexte, sFont, 0, y, colFonce, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- coupe un texte trop large en deux lignes, a l'espace le plus proche du milieu
local function Couper(sTexte)
    local iMilieu, iBest = #sTexte / 2, nil
    for i = 1, #sTexte do
        if string.sub(sTexte, i, i) == " " and (not iBest or math.abs(i - iMilieu) < math.abs(iBest - iMilieu)) then iBest = i end
    end
    if not iBest then return sTexte end
    return string.sub(sTexte, 1, iBest - 1), string.sub(sTexte, iBest + 1)
end

-- SUNSET PERF 28/10/2026 : 67 Ko/s a la capture du 28/10. Les largeurs de texte (polices fixes)
-- et la geometrie des tombes qui ne bougent pas (modeles clients) sont gardees au lieu d'etre
-- recalculees a chaque image (une dizaine de Vector/Angle par tombe). Rendu identique.
local tLargeurs = {}       -- [police][texte] = largeur
-- [modele client] = { position, avant, angle 3D2D, origine 3D2D, point de lumiere } (cles faibles)
local tTombeFixe = setmetatable({}, { __mode = "k" })

local function Largeur(sTexte, sFont)
    local t = tLargeurs[sFont]
    if not t then t = {} tLargeurs[sFont] = t end
    local w = t[sTexte]
    if not w then
        surface.SetFont(sFont)
        w = (surface.GetTextSize(sTexte))
        t[sTexte] = w
    end
    return w
end

local function Ecrire(ent, sNom, sEpi, g)
    local ang, pos, vLum
    if g and g[3] then       -- modele client fixe : geometrie deja calculee
        ang, pos, vLum = g[3], g[4], g[5]
    else
        ang = ent:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        pos = ent:LocalToWorld(Vector(3.06, 0, 39))
        vLum = ent:LocalToWorld(Vector(10, 0, 25))
        if g then g[3], g[4], g[5] = ang, pos, vLum end
    end
    local l = render.GetLightColor(vLum)
    local fLum = math.Clamp(((l.x + l.y + l.z) / 3) ^ 0.45, 0.35, 1)
    cam.Start3D2D(pos, ang, 0.1)
        Grave("R.I.P.", "SunsetSaisons:TombeRIP", 42, fLum)
        if Largeur(sNom, "SunsetSaisons:TombeNom") <= LARGEUR then
            Grave(sNom, "SunsetSaisons:TombeNom", 112, fLum)
        elseif Largeur(sNom, "SunsetSaisons:TombeNomP") <= LARGEUR then
            Grave(sNom, "SunsetSaisons:TombeNomP", 112, fLum)
        else
            local a, b = Couper(sNom)
            Grave(a, "SunsetSaisons:TombeNomP", 98, fLum)
            if b then Grave(b, "SunsetSaisons:TombeNomP", 126, fLum) end
        end
        local yAnnee = 205
        if sEpi and sEpi ~= "" then
            if Largeur(sEpi, "SunsetSaisons:TombeEpi") <= LARGEUR then
                Grave(sEpi, "SunsetSaisons:TombeEpi", 162, fLum)
            else
                local a, b = Couper(sEpi)
                Grave(a, "SunsetSaisons:TombeEpi", 156, fLum)
                if b then Grave(b, "SunsetSaisons:TombeEpi", 178, fLum) end
                yAnnee = 212
            end
        end
        Grave(C.Tombes.Annee or "", "SunsetSaisons:TombeEpi", yAnnee, fLum)
    cam.End3D2D()
end

-- tombes serveur (solides) : liste rafraichie chaque seconde
local tServeur = {}
timer.Create("SunsetSaisons:Tombes", 1, 0, function()
    tServeur = {}
    if not (SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween") then return end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        if IsValid(ent) and ent.GetNom and ent:GetNom() ~= "" then tServeur[#tServeur + 1] = ent end
    end
end)

local vVersOeil = Vector(0, 0, 0)

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : 497 Ko/s de dechets. Pour chaque tombe SERVEUR
-- visible, chaque image refaisait GetForward, GetAngles + 2 rotations (Up, Forward), 2 Vector et 2
-- LocalToWorld (~10 Vector/Angle). Ces tombes peuvent etre deplacees : leur geometrie est gardee avec
-- la position et l'angle qui l'ont donnee, et refaite des que l'une ou l'autre change (comparaison
-- exacte). Restent GetPos (distance), GetAngles (controle) et la lumiere. Rendu identique.
local tGeoServeur = setmetatable({}, { __mode = "k" }) -- [tombe serveur] = { [2]=avant, [3]=ang, [4]=pos, [5]=lumiere, x, y, z, p, ya, r }

local function GeoServeur(ent, v)
    local a = ent:GetAngles()
    local g = tGeoServeur[ent]
    if g and g.x == v.x and g.y == v.y and g.z == v.z and g.p == a.p and g.ya == a.y and g.r == a.r then return g end
    g = g or {}
    g.x, g.y, g.z, g.p, g.ya, g.r = v.x, v.y, v.z, a.p, a.y, a.r
    g[2] = ent:GetForward()
    a:RotateAroundAxis(a:Up(), 90)          -- memes operations que Ecrire, sur ce meme angle
    a:RotateAroundAxis(a:Forward(), 90)
    g[3] = a
    g[4] = ent:LocalToWorld(Vector(3.06, 0, 39))
    g[5] = ent:LocalToWorld(Vector(10, 0, 25))
    tGeoServeur[ent] = g
    return g
end

-- g : cache du modele client fixe (tTombeFixe), nil pour une tombe serveur (peut etre deplacee).
-- Renvoie aussi la geometrie a passer a Ecrire (celle du cache, ou celle de la tombe serveur).
local function Visible(ent, vEye, d2Max, g)
    local v
    if g then
        v = g[1]
        if not v then v = ent:GetPos() g[1] = v end
    else
        v = ent:GetPos()
    end
    if v:DistToSqr(vEye) > d2Max then return false end
    if not g then g = GeoServeur(ent, v) end
    local vAvant = g[2]
    if not vAvant then
        vAvant = ent:GetForward()
        g[2] = vAvant
    end
    vVersOeil:Set(vEye)
    vVersOeil:Sub(v)
    return vVersOeil:Dot(vAvant) > 0, g   -- seulement de face
end

hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Tombes", function(bDepth, bSky)
    if bDepth or bSky or not (SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween") then return end
    local vEye = EyePos()
    local d2 = C.Tombes.Distance * C.Tombes.Distance
    for _, ent in ipairs(tServeur) do
        if IsValid(ent) then
            local bVu, gGeo = Visible(ent, vEye, d2)
            if bVu then Ecrire(ent, ent:GetNom(), ent:GetEpitaphe(), gGeo) end
        end
    end
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) then
            -- nom et epitaphe poses a la creation du modele : lus une fois (false = pas une tombe)
            local g = tTombeFixe[ent]
            if g == nil then
                g = ent.AutomnNom and { nom = ent.AutomnNom, epi = ent.AutomnEpi } or false
                tTombeFixe[ent] = g
            end
            if g and Visible(ent, vEye, d2, g) then Ecrire(ent, g.nom, g.epi, g) end
        end
    end
end)

