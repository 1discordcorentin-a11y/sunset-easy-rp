-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_bonhomme_joueur.lua
--[[
    SunsetEasyRP - Saisons
    Entite : bonhomme de neige construit par des joueurs

    Cree par sv_hiver.lua quand trois boules sont empilees. Fond tout seul apres
    Config.Hiver.Bonhomme.DureeBonhomme. Le nom de son auteur s'affiche de pres.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bonhomme de neige"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Auteur")
end

function ENT:Initialize()
    self:SetModel("models/sunseteasy_saisons/bonhomme_neige.mdl")
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        self.fFin = CurTime() + SunsetSaisons.Config.Hiver.Bonhomme.DureeBonhomme
    end
end

if SERVER then
    function ENT:Think()
        if CurTime() > self.fFin then self:Remove() end
        self:NextThink(CurTime() + 5)
        return true
    end

    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:Bonhomme", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_bonhomme_joueur" then return false, "Bonhomme de neige" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
        local vEye = EyePos()
        local vPos = self:GetPos() + Vector(0, 0, 88)
        if vPos:DistToSqr(vEye) > 300 * 300 then return end
        local a = (vEye - vPos):Angle()
        a:RotateAroundAxis(a:Forward(), 90)
        a:RotateAroundAxis(a:Right(), -90)
        cam.Start3D2D(vPos, Angle(0, a.y, 90), 0.12)
            draw.SimpleTextOutlined("Fait par " .. self:GetAuteur(), "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200))
        cam.End3D2D()
    end
end

