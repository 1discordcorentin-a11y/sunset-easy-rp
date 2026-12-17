-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/weapons/gmod_tool/stools/sunseteasy_saisons_placement.lua
--[[
    SunsetEasyRP - Saisons
    Outil "Installations de saison" (staff : Config.RangsEdition)

    Deplace les installations d'hiver et de Noel (sh_placements.lua) avec un fantome vert qui
    montre exactement ou l'objet sera pose.
    Clic gauche : poser l'objet choisi ici. Clic droit : tourner (+15°, Sprint : -15°).
    Recharger : objet suivant. Le panneau de l'outil remet un objet, ou tout, a sa place d'origine.

    Mode trace (choisi dans le panneau) : le chemin du traineau du Pere Noel (plusieurs routes, une
    tiree au hasard a chaque passage) ou la piste de la course de luge (depart, portes, arrivee).
    Clic gauche : ajouter un point. Clic droit : retirer le dernier. Recharger : route suivante.
]]--

TOOL.Category = "SunsetEasy"
TOOL.Name = "#tool.sunseteasy_saisons_placement.name"
TOOL.ClientConVar = { objet = "lettres", lacet = "90", hauteur = "0", trace = "", route = "1", altitude = "500" }
TOOL.Information = { { name = "left" }, { name = "right" }, { name = "reload" } }

local MODE = "sunseteasy_saisons_placement"

if CLIENT then
    language.Add("tool." .. MODE .. ".name", "Installations de saison")
    language.Add("tool." .. MODE .. ".desc", "Déplace les installations de Noël et d'hiver (staff)")
    language.Add("tool." .. MODE .. ".left", "Poser l'installation ici")
    language.Add("tool." .. MODE .. ".right", "Tourner de 15° (Sprint : dans l'autre sens)")
    language.Add("tool." .. MODE .. ".reload", "Installation suivante")
end

local function Notifier(pPlayer, sTexte, iType)
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType or 0, 4, sTexte) else pPlayer:ChatPrint(sTexte) end
end

local function Objet(self)
    return SunsetSaisons and SunsetSaisons.ObjetPlacement and SunsetSaisons:ObjetPlacement(self:GetClientInfo("objet"))
end

-- Place visee : sol touche + hauteur reglee
local function Cible(self, tr)
    return tr.HitPos + Vector(0, 0, math.Clamp(self:GetClientNumber("hauteur"), -200, 500))
end

-- Mode trace : "traineau", "luge", ou nil pour deplacer les objets
local function Trace(self)
    local s = self:GetClientInfo("trace")
    return (s == "traineau" or s == "luge") and s or nil
end

-- Point du trace vise. Luge : au sol. Traineau : en l'air, a l'altitude reglee au-dessus du sol vise,
-- sans traverser un plafond ni le ciel de la carte (viser le ciel pose le point juste en dessous).
local function PointTrace(self, tr, sTrace)
    if sTrace == "luge" then
        return not tr.HitSky and tr.HitPos or nil
    end
    if tr.HitSky then return tr.HitPos - tr.Normal * 80 end
    local v = tr.HitPos + Vector(0, 0, math.Clamp(self:GetClientNumber("altitude"), 100, 1500))
    local tH = util.TraceLine({ start = tr.HitPos + Vector(0, 0, 4), endpos = v, mask = MASK_SOLID_BRUSHONLY })
    if tH.Hit then v = tH.HitPos - Vector(0, 0, 60) end
    return v
end

local function RoutesTraineau()
    local t = SunsetSaisons.tPlacements and SunsetSaisons.tPlacements.traineau
    return istable(t) and t or nil
end

function TOOL:LeftClick(tr)
    local sTrace = Trace(self)
    if not tr.Hit or (tr.HitSky and sTrace ~= "traineau") then return false end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then
        if SERVER then Notifier(pPlayer, "Outil réservé au staff.", 1) end
        return false
    end
    if sTrace then
        local v = PointTrace(self, tr, sTrace)
        if not v then return false end
        if CLIENT then return true end
        local bOk, n, iRoute = SunsetSaisons:AjouterPoint(sTrace, self:GetClientNumber("route"), v)
        if not bOk then Notifier(pPlayer, n or "Point impossible.", 1) return false end
        if sTrace == "luge" then
            Notifier(pPlayer, "Luge : point " .. n .. (n == 1 and " = départ." or " posé (le dernier sera l'arrivée, ceux du milieu les portes)."))
        else
            if iRoute ~= self:GetClientNumber("route") then pPlayer:ConCommand(MODE .. "_route " .. iRoute) end
            Notifier(pPlayer, "Traîneau, route " .. iRoute .. " : point " .. n .. (n < 2 and " (il en faut au moins 2)." or "."))
        end
        return true
    end
    local d = Objet(self)
    if not d then return false end
    if CLIENT then return true end
    SunsetSaisons:Placer(d.id, Cible(self, tr), self:GetClientNumber("lacet"))
    Notifier(pPlayer, d.nom .. " : déplacé(e).")
    return true
end

function TOOL:RightClick()
    if CLIENT then return false end
    local pPlayer = self:GetOwner()
    local sTrace = Trace(self)
    if sTrace then
        if not SunsetSaisons:PeutEditer(pPlayer) then return false end
        local bOk, n = SunsetSaisons:RetirerPoint(sTrace, self:GetClientNumber("route"))
        Notifier(pPlayer, bOk and ("Dernier point retiré, il en reste " .. n .. ".") or "Aucun point à retirer.", bOk and 0 or 1)
        return false
    end
    local d = Objet(self)
    local fPas = d and d.pas or 15
    if pPlayer:KeyDown(IN_SPEED) then fPas = -fPas end
    local a = math.NormalizeAngle(self:GetClientNumber("lacet") + fPas)
    if d then a = SunsetSaisons:LacetPlacement(d.id, a) end
    pPlayer:ConCommand(MODE .. "_lacet " .. a)
    return false
end

function TOOL:Reload()
    if CLIENT then return false end
    local sTrace = Trace(self)
    if sTrace == "luge" then return false end
    if sTrace == "traineau" then
        local n = #(RoutesTraineau() or {})
        local iMax = math.min(n + 1, SunsetSaisons.TRACE_ROUTES)
        local iRoute = math.floor(self:GetClientNumber("route")) % iMax + 1
        self:GetOwner():ConCommand(MODE .. "_route " .. iRoute)
        Notifier(self:GetOwner(), "Traîneau : route " .. iRoute .. (iRoute > n and " (nouvelle)" or ""))
        return false
    end
    local t = SunsetSaisons.PlacementsListe
    if not t then return false end
    local sId, iSuivant = self:GetClientInfo("objet"), 1
    for i, d in ipairs(t) do
        if d.id == sId then iSuivant = i % #t + 1 break end
    end
    local d = t[iSuivant]
    local _, a = d.lire()
    local pPlayer = self:GetOwner()
    pPlayer:ConCommand(MODE .. "_objet " .. d.id)
    pPlayer:ConCommand(MODE .. "_lacet " .. math.Round(a))
    Notifier(pPlayer, "Installation : " .. d.nom)
    return false
end

if SERVER then return end

-- ---------------------------------------------------------------------------
-- Fantome (client) : modeles invisibles dessines en vert transparent la ou l'objet ira
-- ---------------------------------------------------------------------------
local tModeles, sModelesId = {}, nil
local fDernier, vCible, fLacet, dObjet = 0, nil, 0, nil

local function Retirer()
    for _, t in ipairs(tModeles) do
        if IsValid(t.ent) then t.ent:Remove() end
    end
    tModeles, sModelesId = {}, nil
end

local function Preparer(d)
    if sModelesId == d.id then return end
    Retirer()
    sModelesId = d.id
    for _, m in ipairs(d.fantome()) do
        local ent = ClientsideModel(m[1], RENDERGROUP_TRANSLUCENT)
        if IsValid(ent) then
            ent:SetNoDraw(true)
            tModeles[#tModeles + 1] = { ent = ent, v = m[2] or Vector(0, 0, 0), a = m[3] or 0 }
        end
    end
end

local sTraceActif, fDernierTrace, vPoint, iRouteActive = nil, 0, nil, 1

function TOOL:Think()
    local sTrace = Trace(self)
    if sTrace then
        Retirer()
        dObjet = nil
        sTraceActif, fDernierTrace = sTrace, CurTime()
        local tr = self:GetOwner():GetEyeTrace()
        vPoint = tr.Hit and PointTrace(self, tr, sTrace) or nil
        iRouteActive = math.Clamp(math.floor(self:GetClientNumber("route")), 1, SunsetSaisons.TRACE_ROUTES or 15)
        return
    end
    sTraceActif = nil
    local d = Objet(self)
    if not d then return end
    Preparer(d)
    fDernier = CurTime()
    dObjet = d
    local tr = self:GetOwner():GetEyeTrace()
    vCible = (tr.Hit and not tr.HitSky) and Cible(self, tr) or nil
    fLacet = SunsetSaisons:LacetPlacement(d.id, self:GetClientNumber("lacet"))
end

function TOOL:Holster()
    if CLIENT then Retirer() end
end

local cVert = Color(90, 255, 120)
hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Placement", function(bProf, bCiel)
    if bCiel or sModelesId == nil then return end
    if CurTime() - fDernier > 0.3 then Retirer() return end   -- outil range sans Holster
    if not vCible then return end

    local aObjet = Angle(0, fLacet, 0)
    render.SetBlend(0.45)
    render.SetColorModulation(0.35, 1, 0.45)
    for _, t in ipairs(tModeles) do
        local v = Vector(t.v.x, t.v.y, t.v.z)
        v:Rotate(aObjet)
        t.ent:SetPos(vCible + v)
        t.ent:SetAngles(Angle(0, fLacet + t.a, 0))
        t.ent:SetupBones()
        t.ent:DrawModel()
    end
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)

    -- trait depuis la place actuelle, et fleche du sens de l'objet
    local vAct = dObjet.lire()
    vAct = Vector(vAct.x, vAct.y, vAct.z == 0 and vCible.z or vAct.z)
    render.DrawLine(vAct + Vector(0, 0, 10), vCible + Vector(0, 0, 10), color_white, false)
    render.DrawLine(vCible + Vector(0, 0, 12), vCible + Vector(0, 0, 12) + aObjet:Forward() * 120, cVert, false)
end)

-- ---------------------------------------------------------------------------
-- Traces (client) : lignes et points, la route en cours en jaune, l'ancien trace en gris
-- ---------------------------------------------------------------------------
local cJaune, cBlanc, cGris, cCyan = Color(255, 220, 60), Color(235, 235, 235), Color(140, 140, 140), Color(80, 220, 255)

local function Vec(p)
    return isvector(p) and p or Vector(p[1] or 0, p[2] or 0, p[3] or 0)
end

local function Ligne(t, c)
    local vAvant
    for _, p in ipairs(t) do
        local v = Vec(p)
        render.DrawWireframeSphere(v, 22, 6, 6, c, false)
        if vAvant then render.DrawLine(vAvant, v, c, false) end
        vAvant = v
    end
    return vAvant
end

-- liste des points en cours d'edition (pour la ligne d'apercu et les numeros)
local function PointsEdites()
    local P = SunsetSaisons.tPlacements or {}
    if sTraceActif == "luge" then return istable(P.luge) and P.luge or {} end
    local t = RoutesTraineau()
    return t and istable(t[iRouteActive]) and t[iRouteActive] or {}
end

hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:PlacementTrace", function(bProf, bCiel)
    if bCiel or not sTraceActif or CurTime() - fDernierTrace > 0.3 then return end
    render.SetColorMaterial()
    local vDernier
    if sTraceActif == "traineau" then
        local t = RoutesTraineau()
        if t and #t > 0 then
            for i, r in ipairs(t) do
                local v = Ligne(r, i == iRouteActive and cJaune or cBlanc)
                if i == iRouteActive then vDernier = v end
            end
        else
            for _, r in ipairs(SunsetSaisons.Config.Noel.Traineau.Routes) do Ligne(r, cGris) end
        end
    else
        local t = PointsEdites()
        if #t > 0 then
            vDernier = Ligne(t, cCyan)
        else
            local L = SunsetSaisons.Config.Luge
            Ligne(L.Axe or { L.Depart, L.Arrivee }, cGris)
        end
    end
    if vPoint then
        local c = sTraceActif == "luge" and cCyan or cJaune
        render.DrawWireframeSphere(vPoint, 16, 6, 6, c, false)
        if vDernier then render.DrawLine(vDernier, vPoint, c, false) end
        if sTraceActif == "traineau" then render.DrawLine(vPoint, vPoint - Vector(0, 0, 4000), cGris, true) end
    end
end)

local function TexteHUD(s, y, c)
    draw.SimpleTextOutlined(s, "DermaLarge", ScrW() * 0.5, y, c or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
end

local function HUDTrace(self)
    local t = PointsEdites()
    -- numero de chaque point a l'ecran
    for i, p in ipairs(t) do
        local s = Vec(p):ToScreen()
        if s.visible then
            local sNom = tostring(i)
            if sTraceActif == "luge" then
                sNom = i == 1 and "Départ" or (i == #t and #t >= 2) and "Arrivée" or ("Porte " .. (i - 1))
            end
            draw.SimpleTextOutlined(sNom, "DermaDefaultBold", s.x, s.y - 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        end
    end
    local y = ScrH() * 0.62
    if sTraceActif == "traineau" then
        TexteHUD("Tracé du traîneau   ·   route " .. iRouteActive .. " (" .. #t .. " points)   ·   altitude " ..
            math.Round(self:GetClientNumber("altitude")), y, cJaune)
        if not RoutesTraineau() or #RoutesTraineau() == 0 then
            TexteHUD("En gris : les routes d'origine. Ta route les remplacera dès qu'elle aura 2 points.", y + 34)
        elseif #t < 2 then
            TexteHUD("Il faut au moins 2 points pour que cette route serve.", y + 34)
        end
        TexteHUD("Clic gauche : point   ·   Clic droit : retirer le dernier   ·   Recharger : route suivante", y + 68, cGris)
    else
        TexteHUD("Tracé de la luge   ·   " .. #t .. " points (départ, " .. math.max(#t - 2, 0) .. " porte(s), arrivée)", y, cCyan)
        if #t < 2 then TexteHUD("Moins de 2 points : la course garde l'ancien tracé (en gris).", y + 34) end
        TexteHUD("Clic gauche : point   ·   Clic droit : retirer le dernier   ·   pour recommencer : panneau de l'outil", y + 68, cGris)
    end
end

function TOOL:DrawHUD()
    if sTraceActif then HUDTrace(self) return end
    if not dObjet then return end
    local s = dObjet.nom .. "   ·   lacet " .. math.Round(fLacet) .. "°   ·   hauteur " .. math.Round(self:GetClientNumber("hauteur"))
    draw.SimpleTextOutlined(s, "DermaLarge", ScrW() * 0.5, ScrH() * 0.62, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
end

function TOOL.BuildCPanel(pPanel)
    pPanel:AddControl("Header", { Description = "Déplace les installations de Noël et d'hiver. Le fantôme vert montre où l'objet sera posé, la flèche verte son avant. Les places sont gardées pour la carte, même après un redémarrage." })
    local function Envoyer(sAction, sTrace)
        net.Start("SunsetSaisons:Trace")
        net.WriteString(sAction)
        net.WriteString(sTrace)
        net.WriteUInt(math.Clamp(math.floor(GetConVarNumber(MODE .. "_route")), 1, 31), 5)
        net.SendToServer()
    end
    local function Confirmer(sQuestion, f)
        Derma_Query(sQuestion, "Installations de saison", "Oui", f, "Non")
    end

    pPanel:Help("— Tracés —")
    local bTraineau = pPanel:Button("Tracer le chemin du traîneau du Père Noël")
    bTraineau.DoClick = function() RunConsoleCommand(MODE .. "_trace", "traineau") end
    pPanel:NumSlider("Route du traîneau", MODE .. "_route", 1, SunsetSaisons.TRACE_ROUTES or 15, 0)
    pPanel:NumSlider("Altitude du traîneau", MODE .. "_altitude", 100, 1500, 0)
    local bNouvelle = pPanel:Button("Nouvelle route du traîneau")
    bNouvelle.DoClick = function()
        RunConsoleCommand(MODE .. "_trace", "traineau")
        RunConsoleCommand(MODE .. "_route", math.min(#(RoutesTraineau() or {}) + 1, SunsetSaisons.TRACE_ROUTES or 15))
    end
    local bSuppr = pPanel:Button("Supprimer cette route du traîneau")
    bSuppr.DoClick = function()
        Confirmer("Supprimer la route " .. GetConVarNumber(MODE .. "_route") .. " du traîneau ?", function() Envoyer("supprimer", "traineau") end)
    end
    local bTOrig = pPanel:Button("Remettre les routes d'origine du traîneau")
    bTOrig.DoClick = function()
        Confirmer("Effacer toutes tes routes et remettre celles d'origine ?", function() Envoyer("reinit", "traineau") end)
    end
    pPanel:Help("Le traîneau prend une de ses routes au hasard à chaque passage et file d'un point à l'autre. Ses cadeaux tombent dans les cachettes de la chasse aux cadeaux, pas sous son chemin.")

    local bLuge = pPanel:Button("Tracer la piste de la course de luge")
    bLuge.DoClick = function() RunConsoleCommand(MODE .. "_trace", "luge") end
    local bLVide = pPanel:Button("Recommencer le tracé de la luge")
    bLVide.DoClick = function()
        Confirmer("Effacer le tracé de la luge pour le refaire ? Les joueurs en pleine descente seront sortis.", function() Envoyer("vider", "luge") end)
    end
    local bLOrig = pPanel:Button("Remettre la piste de luge d'origine")
    bLOrig.DoClick = function()
        Confirmer("Remettre la piste de luge d'origine ?", function() Envoyer("reinit", "luge") end)
    end
    pPanel:Help("Luge : clique au départ, puis à chaque porte dans l'ordre, puis à l'arrivée. Chaque point repose la piste et sort les joueurs en pleine activité : à faire quand c'est calme.")

    pPanel:Help("— Installations —")
    local bObjets = pPanel:Button("Revenir au déplacement des installations")
    bObjets.DoClick = function() RunConsoleCommand(MODE .. "_trace", "") end
    for _, d in ipairs(SunsetSaisons.PlacementsListe or {}) do
        local b = pPanel:Button(d.nom)
        b.DoClick = function()
            local _, a = d.lire()
            RunConsoleCommand(MODE .. "_trace", "")
            RunConsoleCommand(MODE .. "_objet", d.id)
            RunConsoleCommand(MODE .. "_lacet", math.Round(a))
        end
    end
    pPanel:NumSlider("Rotation (lacet)", MODE .. "_lacet", -180, 180, 0)
    pPanel:NumSlider("Hauteur au-dessus du sol", MODE .. "_hauteur", -200, 500, 0)
    pPanel:Help("La patinoire tourne par quarts de tour (ses bandes restent droites). Pour la luge, la hauteur suit le relief.")

    local bUn = pPanel:Button("Remettre cette installation à sa place d'origine")
    bUn.DoClick = function()
        net.Start("SunsetSaisons:PlacementsReinit")
        net.WriteString(GetConVarString(MODE .. "_objet"))
        net.SendToServer()
    end
    local bTout = pPanel:Button("Tout remettre à la place d'origine")
    bTout.DoClick = function()
        Derma_Query("Remettre toutes les installations à leur place d'origine ?", "Installations de saison",
            "Oui", function()
                net.Start("SunsetSaisons:PlacementsReinit")
                net.WriteString("")
                net.SendToServer()
            end, "Non")
    end
end

