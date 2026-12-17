-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_borne_loisir.lua
--[[
    SunsetEasyRP - Saisons
    Entite : borne de la patinoire et de la course de luge

    Touche E : envoie sur la glace ou au depart. Creee par sv_loisirs.lua (modele et genre poses avant le Spawn).
    Figee, indestructible.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Borne"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

function ENT:Initialize()
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

if SERVER then
    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    function ENT:Use(pPlayer)
        if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
        if (pPlayer.LoisirBorne or 0) > CurTime() then return end
        pPlayer.LoisirBorne = CurTime() + 1
        if self.Genre == "patinoire" then
            SunsetSaisons:EntrerPatinoire(pPlayer)
        elseif self.Genre == "luge" then
            SunsetSaisons:EntrerLuge(pPlayer)
        end
    end

    hook.Add("canPocket", "SunsetSaisons:Borne", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_borne_loisir" then return false, "Borne" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end
end

