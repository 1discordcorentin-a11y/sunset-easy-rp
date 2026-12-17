-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_citrouille_chasse.lua
--[[
    SunsetEasyRP - Saisons
    Entite : citrouille cachee de la chasse aux citrouilles (Halloween)

    Creee par sv_chasse.lua. Touche E = trouvee (SunsetSaisons:TrouverCitrouille). Figee,
    indestructible, ni physgun, ni gravgun, ni outil, ni poche.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Citrouille cachée"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

ENT.Modele = "models/sunseteasy_automn/citrouille_halloween_v2.mdl"

function ENT:Initialize()
    self:SetModel(self.Modele)
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end
end

function ENT:CanProperty()
    return false
end

function ENT:CanTool()
    return false
end

if SERVER then
    function ENT:Use(pActivator)
        if IsValid(pActivator) and pActivator:IsPlayer() then
            SunsetSaisons:TrouverCitrouille(pActivator, self)
        end
    end
    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:Chasse", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_citrouille_chasse" then return false, "Citrouille" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end
end

