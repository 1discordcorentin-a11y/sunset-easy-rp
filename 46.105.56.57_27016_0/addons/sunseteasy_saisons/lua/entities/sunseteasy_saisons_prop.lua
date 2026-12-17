-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_saisons_prop.lua
--[[
    SunsetEasyRP - Saisons
    Entite : decoration solide (botte de paille, epouvantail, cagette...)

    Creee par le serveur (sv_deco.lua), jamais par un joueur : figee, indestructible, ni physgun,
    ni gravgun, ni poche DarkRP, ni proprietes. Seul l'outil "Décorations de saison" y touche.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Décoration de saison"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = { "sunseteasy_saisons" }

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "DecoID")
    self:NetworkVar("String", 0, "Nom")         -- tombes nominatives (texte ecrit en jeu)
    self:NetworkVar("String", 1, "Epitaphe")
end

function ENT:Initialize()
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end
end

function ENT:CanProperty()
    return false
end

function ENT:CanTool(pPlayer, tr, sMode)
    return sMode == "sunseteasy_saisons"
end

if SERVER then
    function ENT:OnTakeDamage() end
    function ENT:Use() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:Prop", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_saisons_prop" then return false, "Décoration" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end
end

