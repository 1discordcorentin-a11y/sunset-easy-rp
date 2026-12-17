-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/entities/sunset_salle_admin.lua
--[[
    Salle admin (tribunal) posée par sunset_adminsys/server/sv_salles.lua. Pas un prop_physics :
    SAM et DarkRP refusent toute place à moins de 35 u d'un prop_physics (toute la salle, vu sa taille),
    c'est ce qui sortait autrefois les joueurs de la salle au !bring.
]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Salle admin"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH       -- LED qui défilent (translucides)
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then

    function ENT:Initialize()
        self:SetModel(SAdmin.SalleGeo.Modele)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUnFreezable(true)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        end
    end

    function ENT:CanProperty() return false end
    function ENT:CanTool() return false end

else

    -- La map n'éclaire pas sous le terrain : lumière imposée (client/cl_salles.lua)
    function ENT:Draw(flags)
        if not (SAdmin and SAdmin.SalleEclairer) then return self:DrawModel(flags) end
        SAdmin:SalleEclairer(self)
        self:DrawModel(flags)
        SAdmin:SalleFinir()
    end

    ENT.DrawTranslucent = ENT.Draw

end

