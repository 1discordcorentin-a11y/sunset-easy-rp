-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_stand_chocolat.lua
--[[
    SunsetEasyRP - Saisons
    Entite : stand de chocolat chaud du marche de Noel

    Touche E : un chocolat chaud contre un peu d'argent, qui rend quelques points de vie.
    Cree par sv_noel.lua pendant la periode noel. Figee, indestructible.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Chocolat chaud"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

function ENT:Initialize()
    self:SetModel("models/sunseteasy_saisons/stand_chocolat.mdl")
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
    local function Dire(pPlayer, iType, sTexte)
        if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType, 4, sTexte) else pPlayer:ChatPrint(sTexte) end
    end

    function ENT:Use(pPlayer)
        if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
        local M = SunsetSaisons.Config.Noel.Marche
        if (pPlayer.SunsetChocolat or 0) > CurTime() then
            Dire(pPlayer, 1, "Laisse refroidir, un chocolat à la fois !")
            return
        end
        if pPlayer:Health() >= pPlayer:GetMaxHealth() then
            Dire(pPlayer, 0, "Tu es en pleine forme, garde ton argent.")
            return
        end
        if pPlayer.canAfford and not pPlayer:canAfford(M.Prix) then
            Dire(pPlayer, 1, "Pas assez d'argent pour un chocolat chaud.")
            return
        end
        pPlayer.SunsetChocolat = CurTime() + M.Delai
        if pPlayer.addMoney then pPlayer:addMoney(-M.Prix) end
        pPlayer:SetHealth(math.min(pPlayer:Health() + M.Soin, pPlayer:GetMaxHealth()))
        pPlayer:EmitSound("npc/barnacle/barnacle_gulp1.wav", 60, 110, 0.5)
        Dire(pPlayer, 0, "Un bon chocolat chaud, ça réchauffe !")
    end

    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:Chocolat", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_stand_chocolat" then return false, "Stand" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end
end

