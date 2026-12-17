-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/sh_placements.lua
--[[
    SunsetEasyRP - Saisons
    Placement des installations (partage)

    Les installations d'hiver et de Noel (lettres du coin photo, Pere Noel, stand de chocolat,
    patinoire, grande roue, chalet et borne de la luge) se deplacent en jeu avec l'outil
    "Installations de saison" (staff : Config.RangsEdition). Le serveur enregistre les places pour
    la carte (data/sunseteasy_automn/placements_<carte>.json) et les envoie a tout le monde.
    Ici, elles sont ecrites dans la config, que les autres fichiers relisent, avec les points qui
    suivent l'objet (entree / sortie de la patinoire, centre du carillon...), puis le hook
    "SunsetSaisons.Placements" (id de l'objet, nil = tous) fait reposer les installations.
]]--

local C = SunsetSaisons.Config
local P, R, PH, L, MA = C.Patinoire, C.Roue, C.Photo, C.Luge, C.Noel.Marche

local function Copie(v) return Vector(v.x, v.y, v.z) end

-- Point vOrig accroche a un objet passe de (vA0, fY0) a (vA, fY)
local function Suivre(vOrig, vA0, fY0, vA, fY)
    local v = vOrig - vA0
    v:Rotate(Angle(0, fY - fY0, 0))
    return vA + v
end

-- Places d'origine (config), gardees au lua refresh tant que la config est la meme
local O = SunsetSaisons._tPlacementsOrig
if not O or O.cfg ~= C then
    O = {
        cfg = C,
        lettres = { Copie(PH.Lettres.pos), PH.Lettres.ang.y },
        perenoel = { Copie(PH.PereNoel.pos), PH.PereNoel.ang.y },
        chocolat = { Copie(MA.Stand.pos), MA.Stand.ang.y, Copie(MA.Pos) },
        patinoire = { Copie(P.Pos), P.Ang.y, Copie(P.Borne.pos), P.Borne.ang.y, Copie(P.Entree), Copie(P.Sortie), P.DemiX, P.DemiY },
        roue = { Copie(R.Pos), R.Yaw, Copie(R.Sortie) },
        chalet = { Vector(L.Stand.Chalet.x, L.Stand.Chalet.y, 0), L.Stand.Chalet.yaw },
        borneluge = { Vector(L.Stand.Borne.x, L.Stand.Borne.y, 0), L.Stand.Borne.yaw, Copie(L.Retour) },
    }
    SunsetSaisons._tPlacementsOrig = O
end
-- traces d'origine : routes du traineau, depart / portes / arrivee de la luge
local T = C.Noel.Traineau
if not O.traineau then
    O.traineau = {}
    for i, tR in ipairs(T.Routes) do
        O.traineau[i] = {}
        for j, v in ipairs(tR) do O.traineau[i][j] = Copie(v) end
    end
end
if not O.luge then O.luge = { Copie(L.Depart), Copie(L.Arrivee), table.Copy(L.Portes) } end

-- Traces dessines a l'outil : t.traineau = { route = { {x, y, z}, ... }, ... }, t.luge = { {x, y, z}, ... }
SunsetSaisons.TRACE_ROUTES, SunsetSaisons.TRACE_POINTS = 15, 40

local function Points(t)
    local r = {}
    if not istable(t) then return r end
    for _, p in ipairs(t) do
        if istable(p) and tonumber(p[1]) and tonumber(p[2]) and tonumber(p[3]) then
            r[#r + 1] = Vector(tonumber(p[1]), tonumber(p[2]), tonumber(p[3]))
        end
    end
    return r
end

local function AppliquerTraces(t)
    local tRoutes = {}
    if istable(t.traineau) then
        for _, tR in ipairs(t.traineau) do
            local r = Points(tR)
            if #r >= 2 then tRoutes[#tRoutes + 1] = r end
        end
    end
    if #tRoutes == 0 then
        for i, tR in ipairs(O.traineau) do
            tRoutes[i] = {}
            for j, v in ipairs(tR) do tRoutes[i][j] = Copie(v) end
        end
    end
    T.Routes = tRoutes

    local r = Points(t.luge)
    if #r >= 2 then
        L.Depart, L.Arrivee = Copie(r[1]), Copie(r[#r])
        L.Portes = {}
        for i = 2, #r - 1 do L.Portes[#L.Portes + 1] = { r[i].x, r[i].y } end
        L.Axe = r
    else
        L.Depart, L.Arrivee, L.Portes = Copie(O.luge[1]), Copie(O.luge[2]), table.Copy(O.luge[3])
        L.Axe = nil
    end
    -- au premier chargement sh_loisirs n'est pas encore lu : il construit l'axe lui-meme
    if SunsetSaisons.ConstruireAxeLuge then SunsetSaisons:ConstruireAxeLuge() end
end

-- Objets deplacables. lire() : place actuelle ; ecrire(v, a, o, bDefaut) ; sol : hauteur lue sur le
-- relief par le serveur (luge) ; pas : lacet par crans (la patinoire reste alignee sur les axes,
-- ses bandes sont un rectangle droit) ; fantome : modeles { modele, decalage local, lacet local }
local tObjets = {
    { id = "lettres", nom = "Lettres « Noël » (coin photo)",
      lire = function() return PH.Lettres.pos, PH.Lettres.ang.y end,
      ecrire = function(v, a) PH.Lettres.pos, PH.Lettres.ang = v, Angle(0, a, 0) end,
      fantome = function() return { { PH.Lettres.modele } } end },
    { id = "perenoel", nom = "Père Noël (coin photo)",
      lire = function() return PH.PereNoel.pos, PH.PereNoel.ang.y end,
      ecrire = function(v, a) PH.PereNoel.pos, PH.PereNoel.ang = v, Angle(0, a, 0) end,
      fantome = function() return { { PH.PereNoel.modele } } end },
    { id = "chocolat", nom = "Stand de chocolat chaud",
      lire = function() return MA.Stand.pos, MA.Stand.ang.y end,
      ecrire = function(v, a, o)
          MA.Stand.pos, MA.Stand.ang = v, Angle(0, a, 0)
          MA.Pos = Suivre(o[3], o[1], o[2], v, a)          -- centre du carillon
      end,
      fantome = function() return { { "models/sunseteasy_saisons/stand_chocolat.mdl" } } end },
    { id = "patinoire", nom = "Patinoire (et sa borne)", pas = 90,
      lire = function() return P.Pos, P.Ang.y end,
      ecrire = function(v, a, o)
          P.Pos, P.Ang = v, Angle(0, a, 0)
          P.Borne.pos = Suivre(o[3], o[1], o[2], v, a)
          P.Borne.ang = Angle(0, o[4] + a - o[2], 0)
          P.Entree = Suivre(o[5], o[1], o[2], v, a)
          P.Sortie = Suivre(o[6], o[1], o[2], v, a)
          local bTourne = math.Round((a - o[2]) / 90) % 2 == 1
          P.DemiX, P.DemiY = bTourne and o[8] or o[7], bTourne and o[7] or o[8]
      end,
      fantome = function()
          local o = O.patinoire
          local vB = o[3] - o[1]
          vB:Rotate(Angle(0, -o[2], 0))
          return { { P.Modele }, { P.Borne.modele, vB, o[4] - o[2] } }
      end },
    { id = "roue", nom = "Grande roue",
      lire = function() return R.Pos, R.Yaw end,
      ecrire = function(v, a, o)
          R.Pos, R.Yaw = v, a
          R.Sortie = Suivre(o[3], o[1], o[2], v, a)
      end,
      fantome = function() return { { R.ModeleBase }, { R.ModeleRotor, Vector(0, 0, R.Axe) } } end },
    { id = "chalet", nom = "Chalet de la luge", sol = true,
      lire = function() return Vector(L.Stand.Chalet.x, L.Stand.Chalet.y, 0), L.Stand.Chalet.yaw end,
      ecrire = function(v, a) L.Stand.Chalet.x, L.Stand.Chalet.y, L.Stand.Chalet.yaw = v.x, v.y, a end,
      fantome = function() return { { L.Stand.Chalet.modele } } end },
    { id = "borneluge", nom = "Borne de la luge", sol = true,
      lire = function() return Vector(L.Stand.Borne.x, L.Stand.Borne.y, 0), L.Stand.Borne.yaw end,
      ecrire = function(v, a, o, bDefaut)
          L.Stand.Borne.x, L.Stand.Borne.y, L.Stand.Borne.yaw = v.x, v.y, a
          if bDefaut then
              L.Retour = Copie(o[3])
          else
              L.Retour = Suivre(o[3], o[1], o[2], v, a)       -- retour au pied de la borne
              L.Retour.z = v.z + 8
          end
      end,
      fantome = function() return { { L.Stand.Borne.modele } } end },
}
local tParId = {}
for i, t in ipairs(tObjets) do tParId[t.id] = t end
SunsetSaisons.PlacementsListe = tObjets
SunsetSaisons.tPlacements = SunsetSaisons.tPlacements or {}

function SunsetSaisons:ObjetPlacement(sId) return tParId[sId] end

-- Lacet ramene aux crans de l'objet
function SunsetSaisons:LacetPlacement(sId, a)
    local t = tParId[sId]
    if t and t.pas then a = math.Round(a / t.pas) * t.pas end
    return math.NormalizeAngle(a)
end

-- t = { [id] = { x, y, z, a } } : les objets absents reviennent a leur place d'origine
function SunsetSaisons:AppliquerPlacements(t, sId)
    self.tPlacements = t
    for _, d in ipairs(tObjets) do
        local o, p = O[d.id], t[d.id]
        if istable(p) and tonumber(p[4]) then
            d.ecrire(Vector(p[1], p[2], p[3]), self:LacetPlacement(d.id, p[4]), o, false)
        else
            d.ecrire(Copie(o[1]), o[2], o, true)
        end
    end
    AppliquerTraces(t)
    hook.Run("SunsetSaisons.Placements", sId)
end

if SERVER then
    util.AddNetworkString("SunsetSaisons:Placements")
    util.AddNetworkString("SunsetSaisons:PlacementsPret")
    util.AddNetworkString("SunsetSaisons:PlacementsReinit")

    local function Fichier()
        return "sunseteasy_automn/placements_" .. game.GetMap() .. ".json"
    end

    local function Envoyer(pCible)
        net.Start("SunsetSaisons:Placements")
        net.WriteString(util.TableToJSON(SunsetSaisons.tPlacements))
        if pCible then net.Send(pCible) else net.Broadcast() end
    end

    local function Changer(t, sId)
        file.CreateDir("sunseteasy_automn")
        file.Write(Fichier(), util.TableToJSON(t))
        SunsetSaisons:AppliquerPlacements(t, sId)
        Envoyer()
    end

    function SunsetSaisons:Placer(sId, v, a)
        if not tParId[sId] then return false end
        local t = table.Copy(self.tPlacements)
        t[sId] = { math.Round(v.x, 1), math.Round(v.y, 1), math.Round(v.z, 1), math.Round(self:LacetPlacement(sId, a), 1) }
        Changer(t, sId)
        self:Log("placement : %s en %d %d %d, lacet %d", sId, math.Round(v.x), math.Round(v.y), math.Round(v.z), math.Round(a))
        return true
    end

    -- sId vide : tout revient a la config
    function SunsetSaisons:ReinitPlacement(sId)
        local t = {}
        if sId ~= "" then
            t = table.Copy(self.tPlacements)
            t[sId] = nil
        else      -- les traces ont leurs propres boutons
            t.traineau, t.luge = self.tPlacements.traineau, self.tPlacements.luge
        end
        Changer(t, sId ~= "" and sId or nil)
    end

    -- Traces : sTrace = "traineau" (iRoute = numero de route, #routes + 1 = nouvelle) ou "luge"
    local function Liste(t, sTrace, iRoute)
        if sTrace == "luge" then
            t.luge = istable(t.luge) and t.luge or {}
            return t.luge
        end
        t.traineau = istable(t.traineau) and t.traineau or {}
        iRoute = math.Clamp(math.floor(tonumber(iRoute) or 1), 1, math.min(#t.traineau + 1, SunsetSaisons.TRACE_ROUTES))
        t.traineau[iRoute] = istable(t.traineau[iRoute]) and t.traineau[iRoute] or {}
        return t.traineau[iRoute], iRoute
    end

    function SunsetSaisons:AjouterPoint(sTrace, iRoute, v)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return false end
        local t = table.Copy(self.tPlacements)
        local l, i = Liste(t, sTrace, iRoute)
        if #l >= SunsetSaisons.TRACE_POINTS then return false, "Maximum " .. SunsetSaisons.TRACE_POINTS .. " points." end
        l[#l + 1] = { math.Round(v.x, 1), math.Round(v.y, 1), math.Round(v.z, 1) }
        Changer(t, sTrace)
        return true, #l, i
    end

    function SunsetSaisons:RetirerPoint(sTrace, iRoute)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return false end
        local t = table.Copy(self.tPlacements)
        local l, i = Liste(t, sTrace, iRoute)
        if #l == 0 then return false end
        l[#l] = nil
        if sTrace == "traineau" and #l == 0 then table.remove(t.traineau, i) end
        Changer(t, sTrace)
        return true, #l
    end

    util.AddNetworkString("SunsetSaisons:Trace")
    net.Receive("SunsetSaisons:Trace", function(_, pPlayer)
        if not SunsetSaisons:PeutEditer(pPlayer) then return end
        local sAction, sTrace, iRoute = net.ReadString(), net.ReadString(), net.ReadUInt(5)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return end
        local t = table.Copy(SunsetSaisons.tPlacements)
        local sMsg
        if sAction == "reinit" then
            t[sTrace] = nil
            sMsg = sTrace == "luge" and "Course de luge : retour au tracé d'origine." or "Traîneau : retour aux routes d'origine."
        elseif sAction == "vider" and sTrace == "luge" then
            t.luge = {}
            sMsg = "Tracé de la luge effacé : clique au départ, puis sur chaque porte, puis à l'arrivée. Tant qu'il y a moins de 2 points, la course garde le tracé d'origine."
        elseif sAction == "supprimer" and sTrace == "traineau" and istable(t.traineau) and t.traineau[iRoute] then
            table.remove(t.traineau, iRoute)
            sMsg = "Route " .. iRoute .. " du traîneau supprimée."
        else
            return
        end
        Changer(t, sTrace)
        SunsetSaisons:Log("trace : %s %s (%s)", sAction, sTrace, pPlayer:Nick())
        pPlayer:ChatPrint(sMsg)
    end)

    net.Receive("SunsetSaisons:PlacementsReinit", function(_, pPlayer)
        if not SunsetSaisons:PeutEditer(pPlayer) then return end
        local sId = net.ReadString()
        if sId ~= "" and not tParId[sId] then return end
        SunsetSaisons:ReinitPlacement(sId)
        pPlayer:ChatPrint(sId == "" and "Toutes les installations sont revenues à leur place d'origine." or
            (tParId[sId].nom .. " : revenu(e) à sa place d'origine."))
    end)

    local tPret = {}
    net.Receive("SunsetSaisons:PlacementsPret", function(_, pPlayer)
        if tPret[pPlayer] then return end
        tPret[pPlayer] = true
        Envoyer(pPlayer)
    end)
    hook.Add("PlayerDisconnected", "SunsetSaisons:Placements", function(pPlayer) tPret[pPlayer] = nil end)

    -- au chargement, avant les loisirs qui lisent la config
    local s = file.Read(Fichier(), "DATA")
    local t = s and util.JSONToTable(s)
    SunsetSaisons:AppliquerPlacements(istable(t) and t or {})
else
    net.Receive("SunsetSaisons:Placements", function()
        local t = util.JSONToTable(net.ReadString())
        if istable(t) then SunsetSaisons:AppliquerPlacements(t) end
    end)

    hook.Add("InitPostEntity", "SunsetSaisons:Placements", function()
        timer.Simple(3, function()
            net.Start("SunsetSaisons:PlacementsPret")
            net.SendToServer()
        end)
    end)
end

