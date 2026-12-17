-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_isolation.lua
--[[
    QG : isolation côté client.

    Quand on est dans une session, les joueurs qui n'en font pas partie sont passés en « NoDraw » :
    le modèle, l'ombre, le pseudo au-dessus de la tête, les cartes et le chat local s'appuient déjà
    tous sur GetNoDraw(). Leurs animaux, traînées et armes suivent. Leurs pas et les sons joués par le
    client sont coupés ; un son que le serveur joue lui-même sur un joueur ne passe pas par ici.

    Dans la pièce sans session (superadmin qui aménage), ou en mode spectateur sur quelqu'un qui n'est dans
    aucun groupe : les joueurs en session sont cachés aussi. On ne voit jamais deux groupes à la fois.

    Hors d'un QG il ne reste qu'un test de nombre 5 fois par seconde : aucun hook de dessin ni de son
    n'est posé (l'ancienne isolation de la Zone GF, qui bouclait à chaque image, avait été retirée).
]]--

local Q = SunsetQG

local iMoi = 0                                       -- ma session, ou celle du joueur que je regarde (staff)
local bActif = false                                 -- l'isolation tourne
Q.Caches = Q.Caches or {}                            -- [joueur] = true : caché par nous
Q.CachesEnt = Q.CachesEnt or {}                      -- [entité] = true : arme, traînée, animal caché par nous
local tCaches, tEnt = Q.Caches, Q.CachesEnt

-- Animaux : entités à part, avec leur propriétaire dans un champ
local ANIMAUX = { ["ashop_pet"] = "owner", ["defcon_pet"] = "Owner" }

local function Etranger(p)
    return p ~= LocalPlayer() and p:GetNWInt(Q.NW, 0) ~= iMoi
end

local function CacherEnt(e)
    if e:GetNoDraw() then return end
    e:SetNoDraw(true)
    tEnt[e] = true
end

local function Cacher(p)
    if not p:GetNoDraw() then
        p:SetNoDraw(true)
        tCaches[p] = true
    end
    for _, e in ipairs(p:GetChildren()) do CacherEnt(e) end
end

local function MontrerTout()
    for p in pairs(tCaches) do
        -- un staff en noclip est rendu invisible par le serveur : on ne le dévoile pas
        -- (un joueur assis est aussi en « noclip » pour le moteur, dans un siège ou en voiture : lui, on le remontre)
        if IsValid(p) and (p:GetMoveType() ~= MOVETYPE_NOCLIP or p:InVehicle()) then p:SetNoDraw(false) end
        tCaches[p] = nil
    end
    for e in pairs(tEnt) do
        if IsValid(e) then e:SetNoDraw(false) end
        tEnt[e] = nil
    end
end

local function ProprioAnimal(e, sChamp)
    local p = e[sChamp]
    return isentity(p) and IsValid(p) and p:IsPlayer() and p or nil
end

local function Appliquer()
    local bRemontrer = false
    for _, p in ipairs(player.GetAll()) do
        if Etranger(p) then
            Cacher(p)
        elseif tCaches[p] then
            bRemontrer = true
        end
    end
    -- un joueur vient de rejoindre ma session : on remontre tout puis on recache les autres
    if bRemontrer then
        MontrerTout()
        for _, p in ipairs(player.GetAll()) do
            if Etranger(p) then Cacher(p) end
        end
    end
    for sClasse, sChamp in pairs(ANIMAUX) do
        for _, e in ipairs(ents.FindByClass(sClasse)) do
            local p = ProprioAnimal(e, sChamp)
            if p and Etranger(p) then CacherEnt(e) end
        end
    end
end

------------------------------------------------------------------------ hooks posés seulement dans un QG
local tHooks = {
    -- filet entre deux passages : un joueur qui vient d'apparaître n'est pas encore en NoDraw
    PrePlayerDraw = function(p)
        if Etranger(p) then return true end
    end,
    PlayerFootstep = function(p)
        if Etranger(p) then return true end
    end,
    EntityEmitSound = function(t)
        local e = t.Entity
        if not IsValid(e) then return end
        if not e:IsPlayer() then
            e = e:GetOwner()
            if not IsValid(e) or not e:IsPlayer() then return end
        end
        if Etranger(e) then return false end
    end,
}

local function Changer(iSession, bIsoler)
    iMoi, bActif = iSession, bIsoler
    if not bIsoler then
        for sHook in pairs(tHooks) do hook.Remove(sHook, "SunsetQG") end
        MontrerTout()
        Q.Etat = nil
    else
        MontrerTout()
        for sHook, fn in pairs(tHooks) do hook.Add(sHook, "SunsetQG", fn) end
    end
    hook.Run("SunsetQG.Change", iSession)
end

-- La caméra est dans un QG (le joueur, ou la vue libre du mode spectateur)
local function CameraDedans()
    if not Q.Lieux[1] then return false end
    local v = EyePos()
    for _, l in ipairs(Q.Lieux) do if Q.DansLieu(l, v) then return true end end
    return false
end

function Q.Suivre()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local i = ply:GetNWInt(Q.NWVue, -1)
    if i < 0 then i = Q.SessionDe(ply) end
    local b = i ~= 0 or CameraDedans()
    if i ~= iMoi or b ~= bActif then Changer(i, b) end
    if b then Appliquer() end
end
timer.Create("SunsetQG:Suivi", 0.2, 0, Q.Suivre)

------------------------------------------------------------------------ réception
net.Receive("SunsetQG:Lieux", function()
    local s = util.Decompress(net.ReadData(net.ReadUInt(16)))
    local t = s and util.JSONToTable(s)
    if not istable(t) then return end
    local tLieux = {}
    for i, v in ipairs(t) do
        local l = { id = v.id, nom = v.nom, places = v.places, rayon = v.rayon, hauteur = v.hauteur, yaw = v.y or 0, entrees = {}, villa = v.villa }
        if v.a then l.arrivee = Vector(v.a[1], v.a[2], v.a[3]) end
        for k, e in ipairs(v.e or {}) do
            l.entrees[k] = { pos = Vector(e.p[1], e.p[2], e.p[3]), yaw = e.y or 0 }
        end
        tLieux[i] = l
    end
    Q.Lieux = tLieux
    hook.Run("SunsetQG.Lieux")
end)

-- Action vers le serveur (fEcrire ajoute les paramètres)
function Q.Envoyer(iAction, fEcrire)
    net.Start("SunsetQG:Action")
        net.WriteUInt(iAction, 4)
        if fEcrire then fEcrire() end
    net.SendToServer()
end

hook.Add("InitPostEntity", "SunsetQG", function()
    timer.Simple(3, function() Q.Envoyer(Q.ACT_PRET) end)
end)
if IsValid(LocalPlayer()) then Q.Envoyer(Q.ACT_PRET) end     -- rechargement à chaud

concommand.Add("sunset_qg", function() Q.Envoyer(Q.ACT_MENU) end)

