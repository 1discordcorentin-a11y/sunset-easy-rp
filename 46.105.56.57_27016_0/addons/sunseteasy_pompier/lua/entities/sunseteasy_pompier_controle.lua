-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/entities/sunseteasy_pompier_controle.lua
--[[
    SunsetEasyRP - Pompiers
    Entite : objet d'un point de ronde (extincteur, borne d'incendie, bloc de
    secours, alarme). Posee par le serveur a chaque point de ronde (sv_points.lua),
    fixe, sans physique, sans Think. Touche E dessus pendant une ronde = controle.

    Personne ne peut la deplacer ni la modifier (physgun, gravgun, outils, menu
    contextuel) : elle est recreee a l'identique au redemarrage de toute facon.
]]--

AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Point de ronde (pompiers)"
ENT.Author      = "SunsetEasyRP"
ENT.Spawnable   = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

local CLASSE = "sunseteasy_pompier_controle"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Libelle")
end

if SERVER then

    function ENT:Initialize()
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        self:SetUseType(SIMPLE_USE)
    end

    function ENT:Use(pActivator)
        if IsValid(pActivator) and pActivator:IsPlayer() and SunsetPompier.ControlerPoint then
            SunsetPompier:ControlerPoint(pActivator, self:GetPos())
        end
    end

    function ENT:OnTakeDamage() end

end

if CLIENT then

    function ENT:Draw(iFlags)
        self:DrawModel(iFlags)
    end

end

-- Intouchable (hooks partages : la prediction du client refuse aussi)
local function EstControle(ent) return IsValid(ent) and ent:GetClass() == CLASSE end

hook.Add("PhysgunPickup", "SunsetPompier:Controle", function(_, ent) if EstControle(ent) then return false end end)
hook.Add("GravGunPickupAllowed", "SunsetPompier:Controle", function(_, ent) if EstControle(ent) then return false end end)
hook.Add("GravGunPunt", "SunsetPompier:Controle", function(_, ent) if EstControle(ent) then return false end end)
hook.Add("CanProperty", "SunsetPompier:Controle", function(_, _, ent) if EstControle(ent) then return false end end)
hook.Add("CanTool", "SunsetPompier:Controle", function(_, tr, sTool)
    if tr and EstControle(tr.Entity) and sTool ~= "sunseteasy_pompier" then return false end
end)

