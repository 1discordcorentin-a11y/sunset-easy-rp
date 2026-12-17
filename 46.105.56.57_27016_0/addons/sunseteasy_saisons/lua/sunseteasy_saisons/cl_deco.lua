-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_deco.lua
--[[
    SunsetEasyRP - Saisons
    Client : decorations non solides (modeles clients) + decorations automatiques

    - La liste vient du serveur (sv_deco.lua). Les decorations solides sont des entites serveur
      et ne passent pas par ici ; les autres sont des ClientsideModel crees seulement a moins de
      Config.Deco.Rayon du joueur et detruits au-dela (aucun cout reseau).
    - Decorations automatiques du centre-ville (Config.Deco.Auto) : une gerbe de mais autour du
      pied de chaque lampadaire et une citrouille au bout des bancs exterieurs. Chaque objet est
      verifie en jeu (sol trouve, dehors, place libre) avant d'etre affiche.
    - Tas de feuilles : un joueur qui le traverse en courant fait voler des feuilles (bruit de
      froissement).
]]--

local C = SunsetSaisons.Config
local tListe = {}          -- decorations du serveur
local tAuto                -- decorations automatiques (generees une fois)
local tModeles = {}        -- [cle] = ClientsideModel
local tTas = {}            -- [cle] = { pos, r2, prochain }
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
local tNoms = {}           -- [id] = { nom, epitaphe } des tombes nominatives

-- SUNSET 30/10/2026 : lua refresh de ce fichier. La liste recue du serveur et les noms des tombes
-- sont repris de la version precedente (sinon plus aucune decoration du serveur jusqu'au prochain
-- envoi), et ses modeles clients sont retires (sinon ils resteraient en double avec les nouveaux,
-- recrees au passage suivant). Au premier chargement, rien de tout cela n'existe encore.
if istable(SunsetSaisons._tListeDeco) then tListe = SunsetSaisons._tListeDeco end
if istable(SunsetSaisons._tNomsDeco) then tNoms = SunsetSaisons._tNomsDeco end
if SunsetSaisons.ModelesClients then
    for _, ent in pairs(SunsetSaisons:ModelesClients() or {}) do
        if IsValid(ent) then ent:Remove() end
    end
end

local function SolAu(x, y, z, fHaut, fBas)
    tTrace.start = Vector(x, y, z + (fHaut or 64))
    tTrace.endpos = Vector(x, y, z - (fBas or 256))
    local tr = util.TraceLine(tTrace)
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z, tr.HitNormal end
end

local function Dehors(v)
    local tr = util.TraceLine({ start = v + Vector(0, 0, 8), endpos = v + Vector(0, 0, 3000), mask = MASK_SOLID_BRUSHONLY })
    return tr.HitSky or not tr.Hit
end

local function PlaceLibre(v, fRayon, fHaut)
    local tr = util.TraceHull({ start = v + Vector(0, 0, fHaut * 0.5 + 2), endpos = v + Vector(0, 0, fHaut * 0.5 + 2),
        mins = Vector(-fRayon, -fRayon, -fHaut * 0.5), maxs = Vector(fRayon, fRayon, fHaut * 0.5), mask = MASK_SOLID })
    return not tr.Hit and not tr.StartSolid
end

-- ---------------------------------------------------------------------------
-- Reception de la liste
-- ---------------------------------------------------------------------------
local function Vider(sPrefixe)
    for k, ent in pairs(tModeles) do
        if not sPrefixe or string.StartWith(k, sPrefixe) then
            if IsValid(ent) then ent:Remove() end
            tModeles[k] = nil
            tTas[k] = nil
        end
    end
end

net.Receive("SunsetSaisons:Deco", function()
    local iLen = net.ReadUInt(32)
    local sData = net.ReadData(iLen)
    local sJson = sData and util.Decompress(sData)
    local t = sJson and util.JSONToTable(sJson)
    if not istable(t) then return end
    tListe = {}
    for _, d in ipairs(t) do
        tListe[#tListe + 1] = { cle = "s" .. d[1], graine = d[1], p = d[2], x = d[3], y = d[4], z = d[5], a = d[6], s = d[7],
            k = d[8], d = d[9], n = d[10], e = (d[11] and d[11] > 0) and d[11] or nil,
            t = (isstring(d[12]) and d[12] ~= "") and d[12] or nil }
    end
    tNoms = SunsetSaisons:NomsTombes(tListe, "graine")
    SunsetSaisons._tListeDeco, SunsetSaisons._tNomsDeco = tListe, tNoms -- repris au lua refresh
    Vider("s")
end)

hook.Add("InitPostEntity", "SunsetSaisons:Deco", function()
    timer.Simple(3, function()
        net.Start("SunsetSaisons:Pret")
        net.SendToServer()
    end)
end)

-- ---------------------------------------------------------------------------
-- Decorations automatiques du centre-ville
-- ---------------------------------------------------------------------------
local function Hash(n)
    local x = math.sin(n * 91.345 + 47.853) * 43758.5453
    return x - math.floor(x)
end

local LUMIERES = { "lumiere_etoile", "lumiere_flocon", "lumiere_boule", "lumiere_sucre", "lumiere_comete" }

local function GenererAuto()
    tAuto = {}
    local tCarte = SunsetSaisons:Carte()
    if not C.Deco.Auto or not tCarte or not tCarte.centre then return end
    local vC, fR = tCarte.centre.pos, tCarte.centre.rayon
    local l = tCarte.lampadaires or {}
    if SunsetSaisons.bHiver then
        -- une couronne au mat de chaque lampadaire du centre-ville, tournee vers la rue
        for i = 1, #l - 3, 4 do
            local x, y, z, fYaw = l[i], l[i + 1], l[i + 2], l[i + 3]
            local vF = Angle(0, fYaw, 0):Forward()
            if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
                tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "couronne", x = x + vF.x * 9, y = y + vF.y * 9,
                    z = z, e = C.Hiver.CouronneHauteur, a = fYaw, s = 0.8, k = 0, n = 1, auto = "lampadaire" }
            end
            -- decors lumineux : tous les lampadaires de la carte, vus deux fois plus loin (loin = true)
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = LUMIERES[(i - 1) / 4 % #LUMIERES + 1],
                x = x + vF.x * 9, y = y + vF.y * 9, z = z, e = C.Hiver.LumiereHauteur, a = fYaw, s = 1, k = 0, n = 1, auto = "lampadaire", loin = true }
        end
        -- poteaux et mats de feux : leur propre liste (cartes/rp_rockford_v2b_noel.lua)
        local tP = tCarte.poteaux or {}
        for i = 1, #tP - 3, 4 do
            local x, y, z, fYaw = tP[i], tP[i + 1], tP[i + 2], tP[i + 3]
            local vF = Angle(0, fYaw, 0):Forward()
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = LUMIERES[(i + 2) / 4 % #LUMIERES + 1],
                x = x + vF.x * 10, y = y + vF.y * 10, z = z, e = C.Hiver.PoteauHauteur, a = fYaw, s = 0.85, k = 0, n = 1, auto = "lampadaire", loin = true }
        end
        return
    end
    for i = 1, #l - 3, 4 do
        local x, y, z = l[i], l[i + 1], l[i + 2]
        if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "bottes_mais", x = x, y = y, z = z, a = Hash(x + y) * 360,
                s = 1, k = 0, n = 1, auto = "lampadaire" }
        end
    end
    local b = tCarte.bancs or {}
    for i = 1, #b - 4, 5 do
        local x, y, z, fYaw, fLong = b[i], b[i + 1], b[i + 2], b[i + 3], b[i + 4]
        if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
            local vRight = Angle(0, fYaw, 0):Right()
            local fSens = Hash(x * 3 + y) > 0.5 and 1 or -1
            local v = Vector(x, y, z) + vRight * fSens * (fLong * 0.5 + 16)
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "citrouille", x = v.x, y = v.y, z = z, a = Hash(y) * 360,
                s = 0.9 + Hash(x) * 0.35, k = math.floor(Hash(x + 1) * 3), n = 1, auto = "banc" }
        end
    end
end

-- ---------------------------------------------------------------------------
-- Creation / destruction selon la distance
-- ---------------------------------------------------------------------------
local function Resoudre(e)
    if e.pos ~= nil then return e.pos end
    local z = e.z
    if e.n == 1 then
        local zSol = SolAu(e.x, e.y, e.z)
        if not zSol then e.pos = false return false end
        z = zSol + (e.e or 0)
    end
    local v = Vector(e.x, e.y, z)
    if e.auto then
        -- decoration automatique : dehors, pres du sol attendu, place libre (sauf la gerbe
        -- qui entoure volontairement le lampadaire)
        if math.abs(z - (e.e or 0) - e.z) > 24 or not Dehors(v) or (e.auto == "banc" and not PlaceLibre(v, 8, 12)) then
            e.pos = false
            return false
        end
    end
    e.pos = v
    return v
end

local function Creer(e)
    local tProp = SunsetSaisons.Props[e.p]
    if not tProp then return end
    local v = Resoudre(e)
    if not v then return end
    local sModele, iSkin, sEffectif = SunsetSaisons:ModeleDeco(e.p, e.graine, e.k or 0)
    local tEff = SunsetSaisons.Props[sEffectif] or tProp
    local ent = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    local fEchelle = e.s or 1
    local vBase = v
    if tEff.flotte then vBase = v + Vector(0, 0, tEff.flotte * fEchelle) end
    ent:SetPos(vBase)
    ent:SetAngles(Angle(0, e.a or 0, 0))
    ent:SetSkin(iSkin)
    if fEchelle ~= 1 then ent:SetModelScale(fEchelle, 0) end
    -- infos pour les effets (halos, fantomes qui flottent) de cl_halloween.lua
    ent.AutomnProp = sEffectif
    ent.AutomnBase = vBase
    ent.AutomnYaw = e.a or 0
    ent.AutomnScale = fEchelle
    ent.AutomnPhase = Hash(e.graine or 0) * 6.28
    if tEff.nomme and tNoms[e.graine] then
        ent.AutomnNom, ent.AutomnEpi = tNoms[e.graine][1], tNoms[e.graine][2]
    end
    tModeles[e.cle] = ent
    if tProp.bruisse then
        tTas[e.cle] = { pos = v, r2 = (tProp.bruisse * fEchelle) ^ 2, prochain = 0 }
    end
end

function SunsetSaisons:ModelesClients()
    return tModeles
end

local function Visible()
    return SunsetSaisons.bActif and SunsetSaisons.CV.decors:GetBool()
end

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : en arrivant en ville (teleporteur du spawn),
-- toutes les decorations a portee etaient creees dans la meme image : 147 ms (modeles clients,
-- chargement des modeles). Au plus MAX_CREATIONS par image ; s'il en reste, le passage reprend a
-- l'image suivante au lieu d'attendre la seconde suivante. Memes decorations aux memes places, elles
-- apparaissent sur quelques images. Les suppressions (decors hors de portee) ne sont pas limitees.
-- (2) capture joueur du 30/10 14h37 : 28 a 50 ms par image avec 3 creations (chaque decoration charge
-- son modele la 1re fois, 10 a 15 ms) et parfois deux passages dans la meme image (celui de la
-- seconde + la suite) : 1 creation par image au plus, tous passages confondus.
local MAX_CREATIONS = 1
local iCreations, bReste = 0, false
local iImageCreation = -1 -- image de la derniere creation

local function Parcourir(tL, vEye, r2)
    for _, e in ipairs(tL) do
        if e.d ~= 1 then
            local d2 = (e.x - vEye.x) ^ 2 + (e.y - vEye.y) ^ 2
            local ent = tModeles[e.cle]
            if d2 < (e.loin and r2 * 4 or r2) and SunsetSaisons:PropVisible(e.p) then
                if not IsValid(ent) and e.pos ~= false then
                    if iCreations < MAX_CREATIONS then
                        iCreations = iCreations + 1
                        tModeles[e.cle] = nil
                        Creer(e)
                    else
                        bReste = true
                    end
                end
            elseif ent then
                if IsValid(ent) then ent:Remove() end
                tModeles[e.cle] = nil
                tTas[e.cle] = nil
            end
        end
    end
end

local function Passage()
    if not IsValid(LocalPlayer()) then return end
    if not Visible() then
        if next(tModeles) then Vider() end
        return
    end
    if not tAuto then GenererAuto() end
    local vEye = EyePos()
    local r2 = C.Deco.Rayon * C.Deco.Rayon
    local iImage = FrameNumber()
    iCreations = (iImage == iImageCreation) and MAX_CREATIONS or 0 -- deja une creation dans cette image
    bReste = false
    Parcourir(tListe, vEye, r2)
    Parcourir(tAuto, vEye, r2)
    if iCreations > 0 and iImage ~= iImageCreation then iImageCreation = iImage end
    if bReste then timer.Create("SunsetSaisons:DecoSuite", 0, 1, Passage) end
end

timer.Create("SunsetSaisons:Deco", 1, 0, Passage)

-- ---------------------------------------------------------------------------
-- Tas de feuilles qu'on traverse
-- ---------------------------------------------------------------------------
local tPas = C.Sons.Pas
-- SUNSET PERF 28/10/2026 : 99 Ko/s de dechets a la capture joueur du 28/10 : pour CHAQUE tas proche,
-- player.GetAll() (une table) et un GetPos() (un Vector) par joueur, 7 fois par seconde. Les
-- positions sont maintenant lues une seule fois par passage (a la 1re tas proche) et servent a
-- toutes les tas : memes valeurs (rien ne bouge pendant le passage), memes joueurs dans le meme
-- ordre (player.Iterator), memes effets dans le meme ordre. JaillirFeuilles ne modifie pas v.
local tJoueurs, tPositions = {}, {}
timer.Create("SunsetSaisons:Tas", 0.15, 0, function()
    if not next(tTas) or not Visible() then return end
    local vEye = EyePos()
    local t = CurTime()
    local fVol = math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
    local nJ
    for _, tT in pairs(tTas) do
        if t > tT.prochain and tT.pos:DistToSqr(vEye) < 1500 * 1500 then
            if not nJ then
                nJ = 0
                for _, ply in player.Iterator() do
                    nJ = nJ + 1
                    tJoueurs[nJ], tPositions[nJ] = ply, ply:GetPos()
                end
            end
            for i = 1, nJ do
                local ply, v = tJoueurs[i], tPositions[i]
                local dx, dy = v.x - tT.pos.x, v.y - tT.pos.y
                if dx * dx + dy * dy < tT.r2 and math.abs(v.z - tT.pos.z) < 40 and ply:GetVelocity():Length2DSqr() > 3600 then
                    tT.prochain = t + 0.35
                    SunsetSaisons:JaillirFeuilles(v, 8, 1)
                    if fVol > 0 then
                        sound.Play(tPas[math.random(#tPas)], v, 65, math.random(90, 110), 0.7 * fVol)
                    end
                    break
                end
            end
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Deco", function()
    Vider()
    tAuto = nil
end)

-- automne <-> halloween, hiver <-> noel : on reconstruit (objets de la periode, citrouilles sculptees)
hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Deco", function()
    Vider()
    tAuto = nil
end)

cvars.AddChangeCallback("saisons_decors", function(_, _, sNew)
    if sNew == "0" then Vider() end
end, "SunsetSaisons:Deco")

