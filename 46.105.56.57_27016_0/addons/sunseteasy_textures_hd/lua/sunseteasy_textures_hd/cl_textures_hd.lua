-- oink.industries
-- lua source: addons/sunseteasy_textures_hd/lua/sunseteasy_textures_hd/cl_textures_hd.lua
--[[
    SunsetEasyRP - Textures HD
    Client : remplacement des textures de la carte

    Pour chaque materiau liste dans cartes/<carte>.lua, la texture d'origine ($basetexture /
    $basetexture2) est remplacee en memoire par sa version plus nette, et remise a l'identique si
    le joueur coupe l'option (sunset_textures_hd 0).
    Une texture absente du jeu du joueur n'est jamais appliquee (pas de damier violet).

    Cohabitation avec sunseteasy_saisons : la saison pose ses textures d'hiver, on remplace
    ensuite celle qu'elle a posee par notre version (la table de la carte a donc deux sortes de
    cles : textures d'origine et textures d'hiver des saisons). Depuis le 13/12/2026 notre version
    d'hiver des trottoirs et du parking est la meme image que hors saison, sans neige (choix de
    Maxime) ; elle garde un fichier a part pour qu'on reconnaisse l'etat de la saison a son nom.
    Quand la saison rend la texture, on repasse. Pour que la saison reconnaisse nos textures, on
    les declare dans ses tables comme des synonymes de l'origine.

    Une texture dont l'aspect change est livree sous un nouveau nom (suffixe _v2, _v3...) : on garde
    donc la trace de tous nos noms deja poses pour savoir revenir a la texture de depart.

    Textures : aucun hook par image, on ne travaille qu'a l'arrivee du joueur et aux changements
    d'option. Les passages pietons et les bordures de trottoir (fin du fichier) ont chacun un hook
    de dessin, pose seulement s'il y a quelque chose a dessiner.
]]--

SunsetTexturesHD = SunsetTexturesHD or {}

local CLES = { "$basetexture", "$basetexture2" }
local cvActif = CreateClientConVar("sunset_textures_hd", "1", true, false, "Routes et trottoirs plus nets (0 = carte d'origine)", 0, 1)

-- Gardes d'un rechargement a chaud a l'autre (lua refresh) :
SunsetTexturesHD.Depart = SunsetTexturesHD.Depart or {}     -- [materiau][cle][nom] = ITexture qu'on a remplacee
SunsetTexturesHD.Inverse = SunsetTexturesHD.Inverse or {}   -- [une de nos textures, version actuelle ou ancienne] = texture de depart
local tDepart, tInverse = SunsetTexturesHD.Depart, SunsetTexturesHD.Inverse
local tPresent = {}     -- [texture de remplacement] = le fichier existe chez ce joueur

local function Normaliser(s)
    return string.lower(string.gsub(s or "", "\\", "/"))
end

local function Carte()
    return SunsetTexturesHD.Cartes and SunsetTexturesHD.Cartes[game.GetMap()]
end

-- Essai (herbe, terre, gravier, falaises, murs) : tout l'essai se coupe d'un coup, ou groupe par groupe ;
-- on revient alors a la version d'avant l'essai. Les groupes viennent du fichier de carte.
local cvEssai = CreateClientConVar("sunset_textures_hd_essai", "1", true, false, "Essai des textures du pack hors routes et trottoirs (0 = sans)", 0, 1)
local tCvGroupes = {}
do
    local tC = Carte()
    for _, sGroupe in pairs(tC and tC.essai or {}) do
        if not tCvGroupes[sGroupe] then
            tCvGroupes[sGroupe] = CreateClientConVar("sunset_textures_hd_essai_" .. sGroupe, "1", true, false, "Essai : " .. sGroupe .. " (0 = version d'avant)", 0, 1)
        end
    end
end

-- La texture (ou le materiau) peut-elle etre remplacee selon les reglages d'essai ?
local function EssaiOK(tCarte, sCle)
    local sGroupe = tCarte.essai and tCarte.essai[sCle]
    if not sGroupe then return true end
    local cv = tCvGroupes[sGroupe]
    return cvEssai:GetBool() and (not cv or cv:GetBool())
end

-- On ne retient que les fichiers trouves : un fichier arrive en cours de partie sera vu au passage suivant
local function Present(sTex)
    if tPresent[sTex] then return true end
    if file.Exists("materials/" .. sTex .. ".vtf", "GAME") then
        tPresent[sTex] = true
        return true
    end
    return false
end

-- Les tables de saison sont indexees par la texture d'origine : on y ajoute nos textures comme
-- synonymes, sinon la neige ne se poserait plus sur un trottoir deja remplace.
local function DeclarerAuxSaisons(tCarte)
    if not SunsetSaisons or not SunsetSaisons.Cartes then return end
    local tSaison = SunsetSaisons.Cartes[game.GetMap()]
    if not tSaison then return end
    for _, t in ipairs({ tSaison.textures, tSaison.hiver and tSaison.hiver.textures }) do
        for sOrigine, sHD in pairs(tCarte.textures) do
            if t[sOrigine] and not t[sHD] then t[sHD] = t[sOrigine] end
        end
    end
end

-- Relief, reflets et grain de detail de certains materiaux de trottoir (briques, dalles) : ils restaient sous nos
-- paves et les rendaient plus clairs et bosseles que les autres trottoirs. On les neutralise quand l'option est
-- active, et on rend les valeurs d'origine quand elle est coupee.
SunsetTexturesHD.Plats = SunsetTexturesHD.Plats or {}     -- [materiau] = { bump = ITexture, tint = Vector, detail = nombre }
local tPlats = SunsetTexturesHD.Plats
local VNUL

local function AplatirListe(tCarte, tListe, sPlat, bVoulu)
    if not tListe or not sPlat then return end
    local bPresent = bVoulu and Present(sPlat)
    VNUL = VNUL or Vector(0, 0, 0)
    for _, sNom in ipairs(tListe) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            local t = tPlats[sNom]
            local bPlat = bPresent and EssaiOK(tCarte, sNom)
            if bPlat then
                if not t then
                    local tex = mat:GetTexture("$bumpmap")
                    t = { bump = (tex and not tex:IsError()) and tex or nil, tint = mat:GetVector("$envmaptint"), detail = mat:GetFloat("$detailblendfactor") }
                    tPlats[sNom] = t
                end
                if t.bump and Normaliser(t.bump:GetName()) ~= sPlat then mat:SetTexture("$bumpmap", sPlat) end
                if t.tint then mat:SetVector("$envmaptint", VNUL) end
                if t.detail then mat:SetFloat("$detailblendfactor", 0) end
            elseif t then
                if t.bump then mat:SetTexture("$bumpmap", t.bump) end
                if t.tint then mat:SetVector("$envmaptint", t.tint) end
                if t.detail then mat:SetFloat("$detailblendfactor", t.detail) end
                tPlats[sNom] = nil
            end
        end
    end
end

local function Aplatir(tCarte, bVoulu)
    -- un materiau aplati qui n'est plus dans les listes (mise a jour en direct) : on lui rend son relief
    local tListe = {}
    for _, s in ipairs(tCarte.aplatir or {}) do tListe[s] = true end
    for _, s in ipairs(tCarte.aplatir_n or {}) do tListe[s] = true end
    for sNom, t in pairs(tPlats) do
        if not tListe[sNom] then
            local mat = Material(sNom)
            if mat and not mat:IsError() then
                if t.bump then mat:SetTexture("$bumpmap", t.bump) end
                if t.tint then mat:SetVector("$envmaptint", t.tint) end
                if t.detail then mat:SetFloat("$detailblendfactor", t.detail) end
            end
            tPlats[sNom] = nil
        end
    end
    AplatirListe(tCarte, tCarte.aplatir, tCarte.plat, bVoulu)
    AplatirListe(tCarte, tCarte.aplatir_n, tCarte.plat_n, bVoulu)
end

local function MettreAJour()
    local tCarte = Carte()
    if not tCarte then return end
    for sDepart, sHD in pairs(tCarte.textures) do tInverse[sHD] = sDepart end
    for sAncien, sDepart in pairs(tCarte.anciens or {}) do
        if not tInverse[sAncien] then tInverse[sAncien] = sDepart end
    end
    DeclarerAuxSaisons(tCarte)

    local bVoulu = cvActif:GetBool()
    local iPoses, iRendus = 0, 0
    for _, sNom in ipairs(tCarte.materiaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for _, sCle in ipairs(CLES) do
                local tex = mat:GetTexture(sCle)
                if tex and not tex:IsError() then
                    local sActuelle = Normaliser(tex:GetName())
                    -- texture de depart : celle en place, ou celle qu'une de nos textures remplace
                    local sDepart = tInverse[sActuelle] or sActuelle
                    local sHD = tCarte.textures[sDepart]
                    if bVoulu and sHD and Present(sHD) and EssaiOK(tCarte, sDepart) then
                        if sActuelle ~= sHD then
                            if sActuelle == sDepart then    -- on memorise la vraie texture, pas une des notres
                                tDepart[sNom] = tDepart[sNom] or {}
                                tDepart[sNom][sCle] = tDepart[sNom][sCle] or {}
                                tDepart[sNom][sCle][sDepart] = tex
                            end
                            mat:SetTexture(sCle, sHD)
                            iPoses = iPoses + 1
                        end
                    elseif sActuelle ~= sDepart then
                        -- une de nos textures en place alors que l'option est coupee (ou que le
                        -- fichier n'existe plus) : on rend la texture de depart
                        local texDepart = tDepart[sNom] and tDepart[sNom][sCle] and tDepart[sNom][sCle][sDepart]
                        mat:SetTexture(sCle, texDepart or sDepart)
                        iRendus = iRendus + 1
                    end
                    -- sinon : deja la bonne, ou une texture qu'on ne remplace pas
                end
            end
        end
    end
    Aplatir(tCarte, bVoulu)
    if iPoses > 0 or iRendus > 0 then
        print(string.format("[Textures HD] %d texture(s) posee(s), %d rendue(s)", iPoses, iRendus))
    end
    return iPoses, iRendus
end

-- Plusieurs passages groupes : la saison applique ou rend ses textures de son cote, on repasse apres elle
local function Planifier(nDelai)
    timer.Create("SunsetTexturesHD:MAJ", nDelai or 0.5, 1, MettreAJour)
end

local PreparerPassages, PreparerBordures   -- definis plus bas

cvars.AddChangeCallback("sunset_textures_hd", function() MettreAJour() PreparerPassages() PreparerBordures() end, "SunsetTexturesHD")
cvars.AddChangeCallback("saisons_textures", function() Planifier(0.5) end, "SunsetTexturesHD")
cvars.AddChangeCallback("sunset_textures_hd_essai", function() MettreAJour() end, "SunsetTexturesHD")
for sGroupe in pairs(tCvGroupes) do
    cvars.AddChangeCallback("sunset_textures_hd_essai_" .. sGroupe, function() MettreAJour() end, "SunsetTexturesHD")
end
hook.Add("SunsetSaisons.Etat", "SunsetTexturesHD", function() Planifier(0.5) end)

hook.Add("InitPostEntity", "SunsetTexturesHD", function()
    MettreAJour()
    PreparerPassages()
    PreparerBordures()
    timer.Simple(20, MettreAJour)   -- apres le second passage des textures de saison (15 s)
end)

--[[------------------------------------------------------------------------------------------
    Passages pietons

    Bandes blanches dessinees au sol la ou le trottoir s'interrompt (entree d'un parking...).
    Chaque passage va d'un bout A a un bout B, donnes au milieu de sa largeur. Il est pose sur le
    sol par des traces, reduit tout seul aux parties basses (entre les bordures de trottoir, entre
    les jardinieres : une ligne peut donc donner plusieurs troncons) et eclaire comme le sol : lumiere lue a chaque sommet, meme formule que les tags.
    Un maillage fixe par passage, refait de temps en temps pour suivre la lumiere ; rien n'est
    calcule ni dessine tant que le joueur est loin.

    Passages de la carte : cartes/<carte>.lua (champs passage et passages).
    Passages poses par le joueur avec la commande sunset_passage : fichier
    data/sunset_textures_hd/passages_<carte>.json de son PC (lui seul les voit).
]]--

local PERIODE = 48          -- une bande + un vide, en unites (environ 90 cm)
local DISTANCE = 6000       -- au-dela, le passage n'est pas dessine
local RAFRAICHIR = 12       -- secondes entre deux lectures de la lumiere d'un passage proche
local cvPassages = CreateClientConVar("sunset_textures_hd_passages", "1", true, false, "Passages pietons ajoutes sur la carte (0 = sans)", 0, 1)

SunsetTexturesHD.PassagesActifs = SunsetTexturesHD.PassagesActifs or {}   -- garde pour detruire les maillages au lua refresh
local tAFaire = {}          -- passages demandes, pas encore poses sur le sol : { ax, ay, az, bx, by, bz, largeur }
local tPassages = {}        -- troncons poses : { pts, n, centre, mesh, lum }
local matPassage, sMatPassage, vHaut, vDecalage, mDecalage
local vPremierBout

local function FichierPassages()
    return "sunset_textures_hd/passages_" .. game.GetMap() .. ".json"
end

local function PassagesPerso()
    local s = file.Read(FichierPassages(), "DATA")
    local t = s and util.JSONToTable(s)
    return istable(t) and t or {}
end

-- lumiere lineaire -> ecran : x2 comme les lightmaps du moteur, puis gamma (comme sunseteasy_tags)
local function Canal(v)
    return math.Clamp((math.max(v, 0) * 2) ^ (1 / 2.2), 0.06, 1) * 255
end

-- Hauteur du sol : la carte seulement (ni barriere, ni porte, ni voiture)
local function SansEntite() return false end
local function Sol(x, y, zHaut)
    local tr = util.TraceLine({ start = Vector(x, y, zHaut), endpos = Vector(x, y, zHaut - 160), mask = MASK_SOLID_BRUSHONLY, filter = SansEntite })
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
end

-- Pose un passage sur le sol. On suit son axe tous les 4 unites et on garde chaque troncon qui reste
-- au niveau le plus bas : les bouts qui montent sur le trottoir sont retires, et une ligne qui longe
-- tout le devant d'un parking donne un passage dans chaque ouverture (entre les jardinieres...).
-- Chaque troncon : grille de (n + 1) x 3 points.
local function Poser(d)
    local ax, ay, bx, by = d[1], d[2], d[4], d[5]
    local nLargeur = d[7] or 128
    local zHaut = math.max(d[3], d[6]) + 40
    local dx, dy = bx - ax, by - ay
    local nLong = math.sqrt(dx * dx + dy * dy)
    if nLong < 16 then return end
    dx, dy = dx / nLong, dy / nLong

    local tZ, zBas = {}, math.huge
    local iPas = math.floor(nLong / 4)
    for i = 0, iPas do
        local z = Sol(ax + dx * i * 4, ay + dy * i * 4, zHaut)
        tZ[i] = z
        if z and z < zBas then zBas = z end
    end
    if zBas == math.huge then return end

    local iCourant
    for i = 0, iPas + 1 do
        if i <= iPas and tZ[i] and tZ[i] <= zBas + 3 then
            iCourant = iCourant or i
        elseif iCourant then
            local t0, t1 = iCourant * 4, (i - 1) * 4
            iCourant = nil
            if t1 - t0 >= PERIODE then
                local n = math.max(1, math.floor((t1 - t0) / PERIODE + 0.5))
                local tPts = {}
                for k = 0, n do
                    tPts[k] = {}
                    local t = t0 + (t1 - t0) * k / n
                    for j = 0, 2 do
                        local s = (j - 1) * nLargeur * 0.5
                        local x, y = ax + dx * t - dy * s, ay + dy * t + dx * s
                        local z = Sol(x, y, zHaut)
                        if not z or z > zBas + 3 then z = zBas end
                        tPts[k][j] = Vector(x, y, z + 0.3)
                    end
                end
                tPassages[#tPassages + 1] = { pts = tPts, n = n,
                    centre = Vector(ax + dx * (t0 + t1) * 0.5, ay + dy * (t0 + t1) * 0.5, zBas) }
            end
        end
    end
end

-- (Re)construit le maillage avec la lumiere du moment. A appeler pendant le rendu.
local function Construire(p)
    if p.mesh then p.mesh:Destroy() p.mesh = nil end
    local tPts, n = p.pts, p.n
    local tCol = {}
    for i = 0, n do
        tCol[i] = {}
        for j = 0, 2 do
            local l = render.GetLightColor(tPts[i][j] + vHaut)
            tCol[i][j] = { Canal(l.x), Canal(l.y), Canal(l.z) }
        end
    end
    local function Sommet(i, j)
        local c = tCol[i][j]
        mesh.Position(tPts[i][j])
        mesh.TexCoord(0, i, j * 0.5)        -- une bande par case dans la longueur, toute l'image dans la largeur
        mesh.Color(c[1], c[2], c[3], 255)
        mesh.AdvanceVertex()
    end
    local m = Mesh(matPassage)
    mesh.Begin(m, MATERIAL_TRIANGLES, n * 4)
    for i = 0, n - 1 do
        for j = 0, 1 do
            Sommet(i, j) Sommet(i + 1, j) Sommet(i + 1, j + 1)
            Sommet(i, j) Sommet(i + 1, j + 1) Sommet(i, j + 1)
        end
    end
    mesh.End()
    p.mesh = m
end

local function DessinerPassages(bDepth, bSkybox, bSky3D)
    if bDepth or bSkybox or bSky3D then return end
    if not matPassage then
        matPassage = CreateMaterial("sunset_passage_" .. string.gsub(sMatPassage, "[^%w]", "_"), "UnlitGeneric", {
            ["$basetexture"] = sMatPassage,
            ["$translucent"] = 1,
            ["$vertexcolor"] = 1,
            ["$vertexalpha"] = 1,
            ["$nocull"] = 1
        })
        vHaut, vDecalage, mDecalage = Vector(0, 0, 4), Vector(0, 0, 0), Matrix()
    end
    if tAFaire[1] then     -- premiere image : on pose tout sur le sol, une fois
        for _, d in ipairs(tAFaire) do Poser(d) end
        tAFaire = {}
        print(string.format("[Textures HD] passages pietons : %d troncon(s) pose(s) sur le sol", #tPassages))
    end
    local vOeil, nMaintenant = EyePos(), RealTime()
    for i = 1, #tPassages do
        local p = tPassages[i]
        local nDist = vOeil:Distance(p.centre)
        if nDist < DISTANCE then
            if not p.mesh or nMaintenant > p.lum then
                Construire(p)
                p.lum = nMaintenant + RAFRAICHIR + math.random() * 4
            end
            -- decolle du sol, un peu plus de loin (precision du z-buffer)
            vDecalage.z = nDist * 0.0006
            mDecalage:SetTranslation(vDecalage)
            render.SetMaterial(matPassage)
            cam.PushModelMatrix(mDecalage)
            p.mesh:Draw()
            cam.PopModelMatrix()
        end
    end
end

function PreparerPassages()
    for _, p in ipairs(SunsetTexturesHD.PassagesActifs) do
        if p.mesh then p.mesh:Destroy() p.mesh = nil end
    end
    tPassages, tAFaire = {}, {}
    SunsetTexturesHD.PassagesActifs = tPassages
    hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Passages")

    local tCarte = Carte()
    if not tCarte or not tCarte.passage or not cvActif:GetBool() or not cvPassages:GetBool() then return end
    if not Present(tCarte.passage) then return end
    for _, d in ipairs(tCarte.passages or {}) do tAFaire[#tAFaire + 1] = d end
    for _, d in ipairs(PassagesPerso()) do tAFaire[#tAFaire + 1] = d end
    if #tAFaire == 0 then return end
    if sMatPassage ~= tCarte.passage then sMatPassage, matPassage = tCarte.passage, nil end
    hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Passages", DessinerPassages)
    return #tAFaire
end

cvars.AddChangeCallback("sunset_textures_hd_passages", function() PreparerPassages() end, "SunsetTexturesHD")

local function DirePassage(sTexte)
    print("[Passages] " .. sTexte)
    if chat and chat.AddText then chat.AddText(Color(255, 255, 255), "[Passages] " .. sTexte) end
end

-- Pose d'un passage par le joueur : la commande une fois a chaque bout (debout au milieu du trottoir).
-- sunset_passage [largeur] ; la largeur ne compte qu'au second appel (128 par defaut = un trottoir).
concommand.Add("sunset_passage", function(_, _, tArgs)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local v = ply:GetPos()
    if not vPremierBout then
        vPremierBout = v
        DirePassage("premier bout note. Va a l'autre bout et refais sunset_passage (sunset_passage_annuler pour abandonner).")
        return
    end
    local a, b = vPremierBout, v
    vPremierBout = nil
    -- presque dans l'axe de la carte : on aligne
    local dx, dy = math.abs(b.x - a.x), math.abs(b.y - a.y)
    if dx < dy * 0.2 then b.x = a.x elseif dy < dx * 0.2 then b.y = a.y end
    local t = PassagesPerso()
    t[#t + 1] = { math.Round(a.x), math.Round(a.y), math.Round(a.z), math.Round(b.x), math.Round(b.y), math.Round(b.z),
        math.Clamp(math.Round(tonumber(tArgs[1]) or 128), 32, 512) }
    file.CreateDir("sunset_textures_hd")
    file.Write(FichierPassages(), util.TableToJSON(t))
    PreparerPassages()
    DirePassage("passage n " .. #t .. " pose (sunset_passage_annuler pour retirer le dernier).")
end)

concommand.Add("sunset_passage_annuler", function()
    if vPremierBout then
        vPremierBout = nil
        DirePassage("premier bout oublie.")
        return
    end
    local t = PassagesPerso()
    if #t == 0 then DirePassage("aucun passage pose par toi sur cette carte.") return end
    t[#t] = nil
    file.Write(FichierPassages(), util.TableToJSON(t))
    PreparerPassages()
    DirePassage("dernier passage retire, il en reste " .. #t .. ".")
end)


--[[------------------------------------------------------------------------------------------
    Bordures beton des trottoirs

    Les trottoirs sont en paves (texture remplacee). La bordure beton est une bande de 11 unites
    dessinee le long du vrai contour des trottoirs (calcule hors jeu dans la BSP : champ bordures
    du fichier de carte), y compris dans les angles arrondis et autour des comblages, ou une
    bordure mise dans la texture tombait en travers du trottoir.
    Bandes regroupees par cases de 1024 unites : un maillage par case, fait et eclaire seulement
    pres du joueur (lumiere relue de temps en temps, comme les passages).
]]--

local BORD_LARGEUR = 11
local BORD_PAS = 64           -- un point tous les 64 unites au plus (lumiere par sommet)
local BORD_CASE = 1024
local BORD_DISTANCE = 4000
local BORD_PAR_IMAGE = 2      -- maillages refaits au plus par image

SunsetTexturesHD.BorduresActives = SunsetTexturesHD.BorduresActives or {}
local tBordLignes             -- lignes a poser (premiere image), puis nil
local tBordCases = {}         -- { quads = { {p1,p2,p3,p4,u1,u2} ... }, centre, mesh, lum }
local matBordure, sMatBordure

local function Gauche(ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.001 then return 0, 0 end
    return -dy / l, dx / l
end

local function PoserBordures(tLignes)
    local tCases = {}
    local nQuads = 0
    for _, t in ipairs(tLignes) do
        -- points de la ligne, recoupes tous les BORD_PAS
        local tP = {}
        local nPts = math.floor(#t / 3)
        for i = 0, nPts - 1 do
            local x, y, z = t[i * 3 + 1], t[i * 3 + 2], t[i * 3 + 3]
            local q = tP[#tP]
            if q then
                local dx, dy, dz = x - q.x, y - q.y, z - q.z
                local l = math.sqrt(dx * dx + dy * dy)
                local n = math.ceil(l / BORD_PAS)
                for k = 1, n - 1 do
                    tP[#tP + 1] = Vector(q.x + dx * k / n, q.y + dy * k / n, q.z + dz * k / n)
                end
            end
            tP[#tP + 1] = Vector(x, y, z)
        end
        local bFermee = #tP > 2 and tP[1]:DistToSqr(tP[#tP]) < 1
        if bFermee then tP[#tP] = nil end
        local n = #tP
        if n >= 2 then
            -- point interieur de chaque sommet : onglet entre les deux cotes voisins
            local tI = {}
            for j = 1, n do
                local a = tP[j - 1] or (bFermee and tP[n]) or nil
                local c = tP[j + 1] or (bFermee and tP[1]) or nil
                local b = tP[j]
                local n1x, n1y, n2x, n2y = 0, 0, 0, 0
                if a then n1x, n1y = Gauche(a.x, a.y, b.x, b.y) end
                if c then n2x, n2y = Gauche(b.x, b.y, c.x, c.y) end
                if not a then n1x, n1y = n2x, n2y end
                if not c then n2x, n2y = n1x, n1y end
                local mx, my = n1x + n2x, n1y + n2y
                local ml = math.sqrt(mx * mx + my * my)
                if ml < 0.01 then mx, my, ml = n2x, n2y, 1 end
                mx, my = mx / ml, my / ml
                local k = BORD_LARGEUR / math.max(mx * n2x + my * n2y, 0.35)
                local ix, iy = b.x + mx * k, b.y + my * k
                local z = Sol(ix, iy, b.z + 12)
                if not z or math.abs(z - b.z) > 6 then z = b.z end
                tI[j] = Vector(ix, iy, z)
            end
            local s = 0
            local iDer = bFermee and n or n - 1
            for j = 1, iDer do
                local j2 = j % n + 1
                local a, b = tP[j], tP[j2]
                local l = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
                local cx, cy = (a.x + b.x) * 0.5, (a.y + b.y) * 0.5
                local sCle = math.floor(cx / BORD_CASE) .. ":" .. math.floor(cy / BORD_CASE) .. ":" .. math.floor(a.z / 256)
                local tC = tCases[sCle]
                if not tC then
                    tC = { quads = {}, sx = 0, sy = 0, sz = 0 }
                    tCases[sCle] = tC
                end
                tC.quads[#tC.quads + 1] = { a, b, tI[j2], tI[j], s / 128, (s + l) / 128 }
                tC.sx, tC.sy, tC.sz = tC.sx + cx, tC.sy + cy, tC.sz + a.z
                s = s + l
                nQuads = nQuads + 1
            end
        end
    end
    for _, tC in pairs(tCases) do
        local n = #tC.quads
        tC.centre = Vector(tC.sx / n, tC.sy / n, tC.sz / n)
        tBordCases[#tBordCases + 1] = tC
    end
    print(string.format("[Textures HD] bordures : %d morceau(x) en %d case(s)", nQuads, #tBordCases))
end

local function ConstruireBordure(tC)
    if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
    local tCache = {}
    local function Lum(v)
        local c = tCache[v]
        if not c then
            local l = render.GetLightColor(v + vHaut)
            c = { Canal(l.x), Canal(l.y), Canal(l.z) }
            tCache[v] = c
        end
        return c
    end
    local m = Mesh(matBordure)
    mesh.Begin(m, MATERIAL_QUADS, #tC.quads)
    for _, q in ipairs(tC.quads) do
        -- ordre exterieur A, interieur A, interieur B, exterieur B : sens horaire vu de dessus = face visible
        local tOrdre = { 1, 4, 3, 2 }
        local tUV = { { q[5], 0 }, { q[6], 0 }, { q[6], 1 }, { q[5], 1 } }
        for _, k in ipairs(tOrdre) do
            local c = Lum(q[k])
            mesh.Position(q[k])
            mesh.TexCoord(0, tUV[k][1], tUV[k][2])
            mesh.Color(c[1], c[2], c[3], 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
    tC.mesh = m
end

local function DessinerBordures(bDepth, bSkybox, bSky3D)
    if bDepth or bSkybox or bSky3D then return end
    if not matBordure then
        matBordure = CreateMaterial("sunset_bordure_" .. string.gsub(sMatBordure, "[^%w]", "_"), "UnlitGeneric", {
            ["$basetexture"] = sMatBordure,
            ["$vertexcolor"] = 1
        })
        vHaut, vDecalage, mDecalage = vHaut or Vector(0, 0, 4), vDecalage or Vector(0, 0, 0), mDecalage or Matrix()
    end
    if tBordLignes then
        PoserBordures(tBordLignes)
        tBordLignes = nil
    end
    local vOeil, nMaintenant = EyePos(), RealTime()
    local iRefaits = 0
    render.SetMaterial(matBordure)
    for i = 1, #tBordCases do
        local tC = tBordCases[i]
        local nDist = vOeil:Distance(tC.centre)
        if nDist < BORD_DISTANCE then
            if (not tC.mesh or nMaintenant > tC.lum) and iRefaits < BORD_PAR_IMAGE then
                ConstruireBordure(tC)
                tC.lum = nMaintenant + RAFRAICHIR + math.random() * 4
                iRefaits = iRefaits + 1
            end
            if tC.mesh then
                vDecalage.z = 0.25 + nDist * 0.0006
                mDecalage:SetTranslation(vDecalage)
                cam.PushModelMatrix(mDecalage)
                tC.mesh:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

function PreparerBordures()
    for _, tC in ipairs(SunsetTexturesHD.BorduresActives) do
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
    end
    tBordCases, tBordLignes = {}, nil
    SunsetTexturesHD.BorduresActives = tBordCases
    hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Bordures")

    local tCarte = Carte()
    if not tCarte or not tCarte.bordure or not tCarte.bordures or not cvActif:GetBool() then return end
    if not Present(tCarte.bordure) then return end
    tBordLignes = tCarte.bordures
    if sMatBordure ~= tCarte.bordure then sMatBordure, matBordure = tCarte.bordure, nil end
    hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Bordures", DessinerBordures)
    return #tBordLignes
end

-- Rechargement a chaud du fichier (lua refresh) : on repasse tout de suite
if IsValid(LocalPlayer()) then
    Planifier(0.2)
    print(string.format("[Textures HD] %d passage(s) pieton(s) a dessiner", PreparerPassages() or 0))
    print(string.format("[Textures HD] %d ligne(s) de bordure a dessiner", PreparerBordures() or 0))
end

concommand.Add("sunset_textures_hd_etat", function()
    local tCarte = Carte()
    if not tCarte then print("[Textures HD] rien de prevu pour cette carte") return end
    local iPresentes, iTotal = 0, 0
    for _, sHD in pairs(tCarte.textures) do
        iTotal = iTotal + 1
        tPresent[sHD] = nil
        if Present(sHD) then iPresentes = iPresentes + 1 end
    end
    local iPoses, iRendus = MettreAJour()
    print(string.format("[Textures HD] option %s, %d/%d textures presentes sur ce PC, %d posee(s) et %d rendue(s) a l'instant",
        cvActif:GetBool() and "active" or "coupee", iPresentes, iTotal, iPoses or 0, iRendus or 0))
    local tG = {}
    for sGroupe, cv in pairs(tCvGroupes) do tG[#tG + 1] = sGroupe .. "=" .. (cv:GetBool() and "1" or "0") end
    table.sort(tG)
    print(string.format("[Textures HD] essai %s (%s)", cvEssai:GetBool() and "actif" or "coupe", table.concat(tG, ", ")))
    local iMesh = 0
    for _, p in ipairs(tPassages) do
        if p.mesh then iMesh = iMesh + 1 end
    end
    print(string.format("[Textures HD] passages pietons : %d troncon(s) pose(s) sur le sol, %d dessine(s) pres de toi", #tPassages, iMesh))
    local iCases = 0
    for _, tC in ipairs(tBordCases) do
        if tC.mesh then iCases = iCases + 1 end
    end
    print(string.format("[Textures HD] bordures : %d case(s), %d dessinee(s) pres de toi", #tBordCases, iCases))
end)


--[[------------------------------------------------------------------------------------------
    Congeres de deneigement (essai sur le DEV du 13/12/2026, pour l'event de Noel)

    En hiver, la route reste propre mais un bourrelet de neige longe les trottoirs, comme apres le
    passage des chasse-neige : neige poussee contre la bordure et un peu sur le bord du trottoir
    (trottoir deblaye a la pelle), voile de neige qui s'efface sur le trottoir, et neige grise et
    tassee du cote de la chaussee.
    Ligne de depart : le contour des trottoirs (champ bordures du fichier de carte), seulement
    la ou le sol est plus bas a droite du sens de parcours (la route) ; rien contre un mur, une
    pelouse ou un parking au meme niveau. La neige s'ouvre aux passages pietons (ceux d'origine de
    la carte, ceux du fichier de carte et ceux poses par le joueur).
    Purement visuel : aucune collision, rien cote serveur. Bosses tirees sans hasard (a partir de la
    position) : tout le monde voit la meme neige.
    Couts : les traces sont faites une seule fois, en tache de fond (2 ms par image au plus), les
    lignes proches du joueur d'abord. Maillages par morceaux d'environ 1000 unites, faits et
    eclaires seulement pres du joueur, detruits quand il s'eloigne.
    Ne depend pas de l'option sunset_textures_hd : convar sunset_congeres (0 = sans), et suit
    saisons_textures (sols de saison). Commande sunset_congeres_etat.
]]--

do
    local CG_PAS = 24              -- un profil tous les 24 unites le long du trottoir
    local CG_MORCEAU = 40          -- profils par maillage
    local CG_DISTANCE = 3500       -- au-dela, rien n'est dessine
    local CG_LIBERER = 5500        -- au-dela, le maillage est detruit (refait en revenant)
    local CG_PAR_IMAGE = 2         -- maillages faits au plus par image
    local CG_BUDGET = 0.002        -- secondes de preparation (traces) par image
    local CG_FONDU = 40            -- les bouts s'amincissent sur cette longueur
    local CG_RAFRAICHIR = 20       -- secondes entre deux lectures de la lumiere
    -- Neiges de Half-Life 2 (presentes chez tous les joueurs) : blanches et neutres. Bourrelet = neige grumeleuse,
    -- voile = neige fine. (La neige des pelouses des saisons, essayee d'abord, est bleutee et tachee d'herbe.)
    local CG_TEX_CORPS = "nature/snowfloor003a"
    local CG_TEX_VOILE = "nature/snowfloor002a"
    local CG_TUILE = 128           -- taille de la texture au sol, en unites (echelle des sols de HL2)
    local CG_AMBIANT, CG_DIRECT = 0.68, 0.44   -- ombrage : part fixe + part qui suit l'angle du soleil
    local CG_COULEUR = 0.3         -- part de la couleur de la lumiere gardee (0 = gris pur) : le ciel bleu ne bleuit pas la neige
    -- assombrissement par point du profil : voile trottoir, pied trottoir, flanc, sommet, flanc route, pied route, voile route
    local CG_SALE = { 1, 1, 1, 1, 0.96, 0.88, 0.82 }
    local CG_ALPHA = { 0, 185, 255, 255, 255, 150, 0 }
    -- passages pietons d'origine de la carte (overlays concrete/roadcrosswalk_overlay et _2) : centre de chaque dalle,
    -- sortis de la BSP par _sources/sunseteasy_textures_hd/overlays.py. La neige s'ouvre a moins de CG_RAYON d'une dalle.
    local CG_RAYON = 85
    local CG_PASSAGES = {
        rp_rockford_v2b = {
            -9397, -1936, 0, -9248, -1936, 0, -9098, -1936, 0, -9640, -2176, 0, -9640, -2304, 0, -9640, -2560, 0,
            -9640, -2432, 0, -8856, -2560, 0, -8856, -2432, 0, -8856, -2304, 0, -8856, -2176, 0, -8989, -2792, 0,
            -9127, -2792, 0, -9265, -2792, 0, -9403, -2792, 0, -6296, -2176, 0, -6296, -2304, 0, -6296, -2432, 0,
            -6296, -2560, 0, -7144, -2574, 0, -7144, -2442, 0, -7144, -2310, 0, -7144, -2178, 0, -6528, -1944, 0,
            -6656, -1944, 0, -6784, -1944, 0, -6912, -1944, 0, -6989, -2792, 0, -6839, -2792, 0, -6689, -2792, 0,
            -6539, -2792, 0, -4032, -2176, 0, -4032, -2304, 0, -4032, -2560, 0, -4032, -2432, 0, -736, 4576, 536,
            -928, 4384, 536, -832, 4480, 536, -2144, 4576, 536, -2048, 4480, 536, -1952, 4384, 536, -2528, -4416, 2,
            -2400, -4416, 2, -2272, -4416, 2,
        },
    }

    -- true = seulement sur le serveur DEV (nom du serveur qui contient "dev", comme les autres addons). Essai sur le DEV
    -- le 13/12/2026, ouvert a la prod (false) a la demande de Maxime pour le reboot du 14/12 a 6 h.
    local CG_DEV_SEULEMENT = false

    local cvCongeres = CreateClientConVar("sunset_congeres", "1", true, false, "Neige poussee le long des trottoirs en hiver (0 = sans)", 0, 1)

    SunsetTexturesHD.CongeresActives = SunsetTexturesHD.CongeresActives or {}
    local tCgCases = {}            -- morceaux prets : { prof = { profils }, centre, mesh, voile, lum }
    local coCg                     -- preparation en cours (coroutine)
    local fCgFin = 0
    local iCgLignes, iCgFaites = 0, 0
    local matCorps, matVoile, mCgDecalage, vCgDecalage
    local vSoleil

    -- Bruit doux et sans hasard le long d'une ligne : une valeur tiree tous les nPas unites, lissee entre deux
    local function Hache(a, b)
        local v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
        return v - math.floor(v)
    end
    local function Bruit(iLigne, s, nPas, iCanal)
        local k = s / nPas
        local k0 = math.floor(k)
        local f = k - k0
        f = f * f * (3 - 2 * f)
        local g = iLigne * 7.13 + iCanal * 31.7
        local a, b = Hache(g, k0), Hache(g, k0 + 1)
        return a + (b - a) * f
    end

    -- Zones ou la neige s'ouvre : dalles de passage (cercles) et passages ajoutes (rectangles, parties basses seulement)
    local function Ouvertures(tCarte)
        local tO = { cercles = {}, rects = {} }
        local t = CG_PASSAGES[game.GetMap()] or {}
        for i = 1, #t, 3 do tO.cercles[#tO.cercles + 1] = { t[i], t[i + 1], t[i + 2] } end
        local tListe = {}
        for _, d in ipairs(tCarte.passages or {}) do tListe[#tListe + 1] = d end
        for _, d in ipairs(PassagesPerso()) do tListe[#tListe + 1] = d end
        for _, d in ipairs(tListe) do
            -- comme le dessin des passages : on ne garde que les troncons au niveau le plus bas (la chaussee)
            local ax, ay, bx, by = d[1], d[2], d[4], d[5]
            local nDemi = (d[7] or 128) * 0.5
            local zHaut = math.max(d[3], d[6]) + 40
            local dx, dy = bx - ax, by - ay
            local nLong = math.sqrt(dx * dx + dy * dy)
            if nLong >= 16 then
                dx, dy = dx / nLong, dy / nLong
                local tZ, zBas = {}, math.huge
                local iPas = math.floor(nLong / 8)
                for i = 0, iPas do
                    local z = Sol(ax + dx * i * 8, ay + dy * i * 8, zHaut)
                    tZ[i] = z
                    if z and z < zBas then zBas = z end
                end
                local iCourant
                for i = 0, iPas + 1 do
                    if i <= iPas and tZ[i] and tZ[i] <= zBas + 3 then
                        iCourant = iCourant or i
                    elseif iCourant then
                        tO.rects[#tO.rects + 1] = { ax, ay, dx, dy, iCourant * 8, (i - 1) * 8, nDemi, zBas }
                        iCourant = nil
                    end
                end
            end
        end
        return tO
    end

    local function Ouvert(tO, x, y, z)
        local r2 = CG_RAYON * CG_RAYON
        for _, c in ipairs(tO.cercles) do
            local dx, dy = x - c[1], y - c[2]
            if dx * dx + dy * dy < r2 and math.abs(z - c[3]) < 80 then return true end
        end
        for _, r in ipairs(tO.rects) do
            local px, py = x - r[1], y - r[2]
            local u = px * r[3] + py * r[4]            -- le long du passage
            local v = -px * r[4] + py * r[3]           -- en travers
            if u > r[5] - 24 and u < r[6] + 24 and math.abs(v) < r[7] + 24 and math.abs(z - r[8]) < 80 then return true end
        end
        return false
    end

    -- Profil en travers d'un point de la ligne. f : 1 = plein, 0 = bout aminci.
    -- Points de gauche (trottoir) a droite (route) : voile, pied, flanc, sommet, flanc, pied, voile.
    local function Profil(p, f, iLigne, u)
        local s = p.s
        local H = (6 + 7 * Bruit(iLigne, s, 64, 3) + 2.5 * (Bruit(iLigne, s, 17, 4) - 0.5)) * f   -- sommet au-dessus du trottoir
        local S = p.S * (0.3 + 0.7 * f)
        local R = 8 + (p.R - 8) * f
        local cr = 5 * f                       -- sommet un peu cote route
        local zs, zr = p.z, p.zr
        local zc = zs + H
        local tR = {
            -S - (8 + 22 * Bruit(iLigne, s, 56, 5)) * f - 2,
            -S,
            -S * 0.45,
            cr,
            cr + (R - cr) * 0.5,
            R,
            R + (6 + 14 * Bruit(iLigne, s, 48, 6)) * f + 2,
        }
        local tZ = {
            zs + 0.5,
            zs + 0.6,
            zs + 0.6 + H * (0.5 + 0.25 * Bruit(iLigne, s, 40, 7)),
            zc + 0.6,
            zr + (zc - zr) * (0.45 + 0.2 * Bruit(iLigne, s, 40, 8)),
            zr + 0.6,
            zr + 0.5,
        }
        local tPts = {}
        for j = 1, 7 do tPts[j] = Vector(p.x + p.rx * tR[j], p.y + p.ry * tR[j], tZ[j]) end
        -- normales du corps (points 2 a 6) : moyenne des pentes voisines, dans le plan en travers
        local tN = {}
        local tPente = {}
        for j = 2, 5 do
            local dr, dz = tR[j + 1] - tR[j], tZ[j + 1] - tZ[j]
            local l = math.sqrt(dr * dr + dz * dz)
            if l < 0.001 then tPente[j] = { 0, 1 } else tPente[j] = { -dz / l, dr / l } end
        end
        for j = 2, 6 do
            local a, b = tPente[j - 1] or { 0, 1 }, tPente[j] or { 0, 1 }
            local nr, nz = a[1] + b[1], a[2] + b[2]
            local l = math.sqrt(nr * nr + nz * nz)
            if l < 0.001 then nr, nz, l = 0, 1, 1 end
            nr, nz = nr / l, nz / l
            tN[j] = { p.rx * nr, p.ry * nr, nz }
        end
        return { pts = tPts, r = tR, n = tN, u = u, lum = Vector(p.x + p.rx * cr, p.y + p.ry * cr, zc + 8) }
    end

    -- Une suite de points cote route sans coupure -> profils, puis morceaux a dessiner
    local function Troncon(tSuite, bBoucle, iLigne)
        local n = #tSuite
        if n < 2 then return end
        local tD = { 0 }
        for k = 2, n do
            local a, b = tSuite[k - 1], tSuite[k]
            tD[k] = tD[k - 1] + math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        end
        local nTotal = tD[n]
        if not bBoucle and nTotal < 40 then return end
        local tProf = {}
        for k = 1, n do
            local f = 1
            if not bBoucle then
                f = math.Clamp(math.min(tD[k], nTotal - tD[k]) / CG_FONDU, 0, 1)
                f = f * f * (3 - 2 * f)
            end
            tProf[k] = Profil(tSuite[k], f, iLigne, tD[k] / CG_TUILE)
        end
        local k = 1
        while k < n do
            local k2 = math.min(n, k + CG_MORCEAU)
            local tC = { prof = {} }
            local sx, sy, sz = 0, 0, 0
            for q = k, k2 do
                tC.prof[#tC.prof + 1] = tProf[q]
                local v = tProf[q].lum
                sx, sy, sz = sx + v.x, sy + v.y, sz + v.z
            end
            local m = #tC.prof
            tC.centre = Vector(sx / m, sy / m, sz / m)
            tCgCases[#tCgCases + 1] = tC
            k = k2
        end
    end

    -- Une ligne de bordure : points tous les CG_PAS, cote route ou non, puis troncons
    local function TraiterLigne(t, iLigne, tO)
        local tP = {}
        local s = 0
        for i = 0, math.floor(#t / 3) - 1 do
            local x, y, z = t[i * 3 + 1], t[i * 3 + 2], t[i * 3 + 3]
            local q = tP[#tP]
            if q then
                local dx, dy, dz = x - q.x, y - q.y, z - q.z
                local l = math.sqrt(dx * dx + dy * dy)
                local nc = math.ceil(l / CG_PAS)
                for k = 1, nc - 1 do
                    tP[#tP + 1] = { x = q.x + dx * k / nc, y = q.y + dy * k / nc, z = q.z + dz * k / nc, s = s + l * k / nc }
                end
                s = s + l
            end
            tP[#tP + 1] = { x = x, y = y, z = z, s = s }
        end
        local bFermee = #tP > 2 and math.abs(tP[1].x - tP[#tP].x) + math.abs(tP[1].y - tP[#tP].y) < 1
        if bFermee then tP[#tP] = nil end
        local n = #tP
        if n < 2 then return end

        for i = 1, n do
            local p = tP[i]
            local a = tP[i - 1] or (bFermee and tP[n]) or p
            local c = tP[i + 1] or (bFermee and tP[1]) or p
            local tx, ty = c.x - a.x, c.y - a.y
            local l = math.sqrt(tx * tx + ty * ty)
            if l > 0.001 and not Ouvert(tO, p.x, p.y, p.z) then
                tx, ty = tx / l, ty / l
                local rx, ry = ty, -tx                 -- a droite du sens de parcours : la route
                local zr = Sol(p.x + rx * 14, p.y + ry * 14, p.z + 12)
                if zr and zr < p.z - 3 and zr > p.z - 48 then
                    local R = 24 + 16 * Bruit(iLigne, p.s, 80, 1)
                    local z2 = Sol(p.x + rx * R, p.y + ry * R, p.z + 12)
                    if not z2 or math.abs(z2 - zr) > 3 then R = 16 end
                    local S = 14 + 12 * Bruit(iLigne, p.s, 72, 2)
                    local z3 = Sol(p.x - rx * S, p.y - ry * S, p.z + 12)
                    if not z3 or math.abs(z3 - p.z) > 3 then S = 6 end
                    p.rx, p.ry, p.zr, p.R, p.S, p.ok = rx, ry, zr, R, S, true
                end
            end
            if SysTime() > fCgFin then coroutine.yield() end
        end

        -- troncons : suites de points valides (une ligne fermee repart juste apres un point non valide)
        local iDebut = 1
        if bFermee then
            local k
            for i = 1, n do
                if not tP[i].ok then k = i break end
            end
            if not k then
                local tSuite = {}
                for i = 1, n do tSuite[i] = tP[i] end
                tSuite[n + 1] = tP[1]
                Troncon(tSuite, true, iLigne)
                return
            end
            iDebut = k
        end
        local tSuite = {}
        for m = 0, n - 1 do
            local p = tP[(iDebut - 1 + m) % n + 1]
            if p.ok then
                tSuite[#tSuite + 1] = p
            elseif #tSuite > 0 then
                Troncon(tSuite, false, iLigne)
                tSuite = {}
            end
        end
        if #tSuite > 0 then Troncon(tSuite, false, iLigne) end
    end

    local function Travail(tLignes, tO)
        -- lignes les plus proches du joueur d'abord (centre de chaque ligne)
        local ply = LocalPlayer()
        local vJ = IsValid(ply) and ply:GetPos() or Vector(0, 0, 0)
        local tOrdre = {}
        for i, t in ipairs(tLignes) do
            local sx, sy, nb = 0, 0, 0
            for k = 1, #t - 2, 3 do sx, sy, nb = sx + t[k], sy + t[k + 1], nb + 1 end
            local d = nb > 0 and ((sx / nb - vJ.x) ^ 2 + (sy / nb - vJ.y) ^ 2) or 0
            tOrdre[#tOrdre + 1] = { i = i, d = d }
        end
        table.sort(tOrdre, function(a, b) return a.d < b.d end)
        for _, o in ipairs(tOrdre) do
            TraiterLigne(tLignes[o.i], o.i, tO)
            iCgFaites = iCgFaites + 1
        end
    end

    local function Canal01(v) return math.Clamp((math.max(v, 0) * 2) ^ (1 / 2.2), 0.06, 1) end

    local function Construire(tC)
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
        if tC.voile then tC.voile:Destroy() tC.voile = nil end
        local tProf = tC.prof
        local n = #tProf
        local sx, sy, sz = vSoleil.x, vSoleil.y, vSoleil.z
        local tCol = {}
        for k = 1, n do
            local pr = tProf[k]
            local l = render.GetLightColor(pr.lum)
            local br, bg, bb = Canal01(l.x), Canal01(l.y), Canal01(l.z)
            local nMoy = (br + bg + bb) / 3
            br = (nMoy + (br - nMoy) * CG_COULEUR) * 255
            bg = (nMoy + (bg - nMoy) * CG_COULEUR) * 255
            bb = (nMoy + (bb - nMoy) * CG_COULEUR) * 255
            local c = {}
            for j = 1, 7 do
                local nv = pr.n[j]
                local d = nv and math.max(0, nv[1] * sx + nv[2] * sy + nv[3] * sz) or math.max(0, sz)
                local k2 = (CG_AMBIANT + CG_DIRECT * d) * CG_SALE[j]
                c[j] = { math.min(255, br * k2), math.min(255, bg * k2), math.min(255, bb * k2) }
            end
            tCol[k] = c
        end
        local function Sommet(k, j)
            local pr = tProf[k]
            local c = tCol[k][j]
            mesh.Position(pr.pts[j])
            mesh.TexCoord(0, pr.u, pr.r[j] / CG_TUILE)
            mesh.Color(c[1], c[2], c[3], CG_ALPHA[j])
            mesh.AdvanceVertex()
        end
        -- ordre (k, j) (k+1, j) (k+1, j+1) : sens horaire vu de dessus = face visible
        local m = Mesh(matCorps)
        mesh.Begin(m, MATERIAL_TRIANGLES, (n - 1) * 8)
        for k = 1, n - 1 do
            for j = 2, 5 do
                Sommet(k, j) Sommet(k + 1, j) Sommet(k + 1, j + 1)
                Sommet(k, j) Sommet(k + 1, j + 1) Sommet(k, j + 1)
            end
        end
        mesh.End()
        tC.mesh = m
        local v = Mesh(matVoile)
        mesh.Begin(v, MATERIAL_TRIANGLES, (n - 1) * 4)
        for k = 1, n - 1 do
            for _, j in ipairs({ 1, 6 }) do
                Sommet(k, j) Sommet(k + 1, j) Sommet(k + 1, j + 1)
                Sommet(k, j) Sommet(k + 1, j + 1) Sommet(k, j + 1)
            end
        end
        mesh.End()
        tC.voile = v
    end

    local function Liberer(tC)
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
        if tC.voile then tC.voile:Destroy() tC.voile = nil end
        tC.lum = nil
    end

    local function Dessiner(bDepth, bSkybox, bSky3D)
        if bDepth or bSkybox or bSky3D then return end
        if not matCorps then
            matCorps = CreateMaterial("sunset_congere_" .. string.gsub(CG_TEX_CORPS, "[^%w]", "_"), "UnlitGeneric", {
                ["$basetexture"] = CG_TEX_CORPS,
                ["$vertexcolor"] = 1
            })
            matVoile = CreateMaterial("sunset_congere_voile_" .. string.gsub(CG_TEX_VOILE, "[^%w]", "_"), "UnlitGeneric", {
                ["$basetexture"] = CG_TEX_VOILE,
                ["$vertexcolor"] = 1,
                ["$vertexalpha"] = 1,
                ["$translucent"] = 1
            })
            mCgDecalage, vCgDecalage = Matrix(), Vector(0, 0, 0)
        end
        if not vSoleil then
            local tSoleil = util.GetSunInfo and util.GetSunInfo()
            vSoleil = (tSoleil and tSoleil.direction) and tSoleil.direction:GetNormalized() or Vector(0.45, 0.3, 0.84):GetNormalized()
            if vSoleil.z < 0.2 then vSoleil = Vector(vSoleil.x, vSoleil.y, 0.2):GetNormalized() end
        end
        local vOeil, nMaintenant = EyePos(), RealTime()
        local iFaits = 0
        render.SetMaterial(matCorps)
        for i = 1, #tCgCases do
            local tC = tCgCases[i]
            local nDist = vOeil:Distance(tC.centre)
            tC.vu = nil
            if nDist < CG_DISTANCE then
                if (not tC.mesh or nMaintenant > tC.lum) and iFaits < CG_PAR_IMAGE then
                    Construire(tC)
                    tC.lum = nMaintenant + CG_RAFRAICHIR + math.random() * 6
                    iFaits = iFaits + 1
                end
                if tC.mesh then
                    tC.vu = nDist
                    vCgDecalage.z = 0.2 + nDist * 0.0006
                    mCgDecalage:SetTranslation(vCgDecalage)
                    cam.PushModelMatrix(mCgDecalage)
                    tC.mesh:Draw()
                    cam.PopModelMatrix()
                end
            elseif tC.mesh and nDist > CG_LIBERER then
                Liberer(tC)
            end
        end
        render.SetMaterial(matVoile)
        for i = 1, #tCgCases do
            local tC = tCgCases[i]
            if tC.vu and tC.voile then
                vCgDecalage.z = 0.2 + tC.vu * 0.0006
                mCgDecalage:SetTranslation(vCgDecalage)
                cam.PushModelMatrix(mCgDecalage)
                tC.voile:Draw()
                cam.PopModelMatrix()
            end
        end
    end

    local function Voulu()
        if not cvCongeres:GetBool() then return false end
        if CG_DEV_SEULEMENT and not string.find(string.lower(GetHostName and GetHostName() or ""), "dev", 1, true) then return false end
        if not (SunsetSaisons and SunsetSaisons.bHiver) then return false end
        local cv = GetConVar("saisons_textures")
        if cv and not cv:GetBool() then return false end
        local tCarte = Carte()
        if not tCarte or not tCarte.bordures then return false end
        return file.Exists("materials/" .. CG_TEX_CORPS .. ".vtf", "GAME") and file.Exists("materials/" .. CG_TEX_VOILE .. ".vtf", "GAME")
    end

    local function Arreter()
        for _, tC in ipairs(SunsetTexturesHD.CongeresActives) do Liberer(tC) end
        tCgCases, coCg = {}, nil
        SunsetTexturesHD.CongeresActives = tCgCases
        hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Congeres")
        hook.Remove("Think", "SunsetTexturesHD:Congeres")
    end

    local function Preparer()
        if not Voulu() then
            Arreter()
            return false
        end
        if coCg or #tCgCases > 0 then return true end    -- deja prete ou en cours
        Arreter()
        local tCarte = Carte()
        local tO = Ouvertures(tCarte)
        iCgLignes, iCgFaites = #tCarte.bordures, 0
        local nDebut = SysTime()
        coCg = coroutine.create(function() Travail(tCarte.bordures, tO) end)
        hook.Add("Think", "SunsetTexturesHD:Congeres", function()
            if not coCg then hook.Remove("Think", "SunsetTexturesHD:Congeres") return end
            fCgFin = SysTime() + CG_BUDGET
            local bOk, sErreur = coroutine.resume(coCg)
            if not bOk then
                ErrorNoHalt("[Congeres] " .. tostring(sErreur) .. "\n")
                coCg = nil
            elseif coroutine.status(coCg) == "dead" then
                coCg = nil
                print(string.format("[Congeres] %d morceau(x) de neige le long des trottoirs (%d ligne(s), %.1f s)",
                    #tCgCases, iCgLignes, SysTime() - nDebut))
            end
        end)
        hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Congeres", Dessiner)
        return true
    end

    -- tout refaire (passage ajoute, option remise...)
    local function Refaire()
        Arreter()
        Preparer()
    end

    cvars.AddChangeCallback("sunset_congeres", Refaire, "SunsetTexturesHD:Congeres")
    cvars.AddChangeCallback("saisons_textures", function() timer.Simple(0.5, Preparer) end, "SunsetTexturesHD:Congeres")
    hook.Add("SunsetSaisons.Etat", "SunsetTexturesHD:Congeres", function() timer.Simple(1, Preparer) end)
    hook.Add("InitPostEntity", "SunsetTexturesHD:Congeres", function() timer.Simple(5, Preparer) end)

    concommand.Add("sunset_congeres_etat", function()
        local iMesh = 0
        for _, tC in ipairs(tCgCases) do
            if tC.mesh then iMesh = iMesh + 1 end
        end
        print(string.format("[Congeres] %s ; hiver %s, option %s ; preparation %s (%d/%d lignes) ; %d morceau(x), %d dessine(s) pres de toi",
            Voulu() and "actives" or "coupees", (SunsetSaisons and SunsetSaisons.bHiver) and "oui" or "non",
            cvCongeres:GetBool() and "1" or "0", coCg and "en cours" or "finie", iCgFaites, iCgLignes, #tCgCases, iMesh))
    end)
    concommand.Add("sunset_congeres_refaire", Refaire)

    -- Rechargement a chaud (lua refresh) : on detruit les anciens maillages et on repart
    if IsValid(LocalPlayer()) then Refaire() end
end

