-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/sh_salles.lua
--[[
    Salles admin (tribunal) : géométrie commune au serveur et au client.

    Repère « salle » : origine au centre de la salle, x vers l'estrade du juge, y à gauche, z dans le
    repère du modèle (sol à -187.5, tapis central à -185.5, estrade à -171.5, plafond à 128.5).
    Mesures tirées du modèle (_outils/salle_admin) : centre (0.775, 0.385), pan « avant » à 11.071°.
]]

SAdmin = SAdmin or {}
SAdmin.SalleGeo = {
    Classe = "sunset_salle_admin",
    Modele = "models/props/sunset/salle_admin_v2.mdl",
    CX = 0.77468, CY = 0.38479,       -- centre de la salle dans le repère du modèle
    Avant = 11.0713,                  -- angle du pan avant (estrade) dans le repère du modèle
    Sol = -187.5,
    RayonInterieur = 362,             -- les murs sont à 360-365 du centre
    ZMin = -205, ZMax = 195,
}

local G = SAdmin.SalleGeo
local cos, sin, rad = math.cos, math.sin, math.rad
local cA, sA = cos(rad(G.Avant)), sin(rad(G.Avant))

-- Repère salle -> monde
function SAdmin:SalleVersMonde(eSalle, x, y, z)
    return eSalle:LocalToWorld(Vector(G.CX + x * cA - y * sA, G.CY + x * sA + y * cA, z))
end

-- Monde -> repère salle (x, y, z)
function SAdmin:MondeVersSalle(eSalle, vPos)
    local l = eSalle:WorldToLocal(vPos)
    local dx, dy = l.x - G.CX, l.y - G.CY
    return dx * cA + dy * sA, -dx * sA + dy * cA, l.z
end

-- Angle de vue tourné vers l'estrade du juge
function SAdmin:SalleAngleJuge(eSalle)
    return Angle(0, eSalle:GetAngles().y + G.Avant, 0)
end

-- La position est-elle à l'intérieur de cette salle ?
function SAdmin:DansSalle(eSalle, vPos)
    local x, y, z = self:MondeVersSalle(eSalle, vPos)
    return z > G.ZMin and z < G.ZMax and x * x + y * y < G.RayonInterieur * G.RayonInterieur
end

-- Liste des salles : serveur = SAdmin.Salles (dans l'ordre de la config) ; client = entités connues
local tCacheClient, fCacheClient = {}, 0
function SAdmin:ListeSallesEnt()
    if SERVER then
        local t = {}
        for i, s in ipairs(self.Salles or {}) do
            if IsValid(s.ent) then t[i] = s.ent end
        end
        return t
    end
    if CurTime() > fCacheClient then
        tCacheClient, fCacheClient = ents.FindByClass(G.Classe), CurTime() + 1
    end
    return tCacheClient
end

-- Salle qui contient cette position : index (serveur) ou entité (client), puis l'entité
function SAdmin:SalleDePos(vPos)
    for i, e in pairs(self:ListeSallesEnt()) do
        if IsValid(e) and self:DansSalle(e, vPos) then return i, e end
    end
end

-- Zone safe : les salles admin comptent comme une zone « Disable Weapons » du script de zone
-- (opti_gms_zone/lua/customzones/sh_zones.lua : armes bloquées, aucun dégât, badge SAFEZONE),
-- toujours active, même pendant la purge. La boucle des zones passe sur tous les joueurs 4 fois par
-- seconde : même test que DansSalle, mais sans créer de Vector (les salles ne sont tournées
-- qu'autour de la verticale). Centre de chaque salle relu une fois par seconde.
local R2 = G.RayonInterieur * G.RayonInterieur
local function DansXYZ(e, px, py, pz)
    local t = CurTime()
    if not e.SAdminCentreT or e.SAdminCentreT < t then
        local c = SAdmin:SalleVersMonde(e, 0, 0, 0)
        e.SAdminCx, e.SAdminCy, e.SAdminCz, e.SAdminCentreT = c.x, c.y, c.z, t + 1
    end
    local dz = pz - e.SAdminCz
    if dz <= G.ZMin or dz >= G.ZMax then return false end
    local dx, dy = px - e.SAdminCx, py - e.SAdminCy
    return dx * dx + dy * dy < R2
end

function SAdmin:ZoneSafeXYZ(px, py, pz)
    if SERVER then
        local tSalles = self.Salles
        if not tSalles then return false end
        for _, s in pairs(tSalles) do
            local e = s.ent
            if IsValid(e) and DansXYZ(e, px, py, pz) then return true end
        end
        return false
    end
    for _, e in pairs(self:ListeSallesEnt()) do
        if IsValid(e) and DansXYZ(e, px, py, pz) then return true end
    end
    return false
end

