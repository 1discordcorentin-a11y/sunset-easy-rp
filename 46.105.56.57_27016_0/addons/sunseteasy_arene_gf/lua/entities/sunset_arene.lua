-- oink.industries
-- lua source: addons/sunseteasy_arene_gf/lua/entities/sunset_arene.lua
-- Arène GF : un morceau du décor. Posé par lua/autorun/sunset_arene.lua.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Arène GF (décor)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
    -- self.Modele et self.Solide sont donnés avant Spawn()
    function ENT:Initialize()
        self:SetModel(self.Modele)
        self:DrawShadow(false)
        if self.Solide then
            self:PhysicsInit(SOLID_VPHYSICS)
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_VPHYSICS)
            local phys = self:GetPhysicsObject()
            if IsValid(phys) then
                phys:EnableMotion(false)
                phys:Sleep()
            else
                print("[Arène] pas de collision pour " .. self.Modele)
            end
        else
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_NONE)
        end
    end

    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
    function ENT:CanProperty() return false end
    function ENT:CanTool() return false end
else
    function ENT:Draw(flags)
        if not SunsetArene or not SunsetArene.Visible(self) then return end
        self:DrawModel(flags)
    end
end

