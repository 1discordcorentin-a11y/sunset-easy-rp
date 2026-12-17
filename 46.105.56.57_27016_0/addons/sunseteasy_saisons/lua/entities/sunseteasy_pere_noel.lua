-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_pere_noel.lua
--[[
    SunsetEasyRP - Saisons
    Entite : Pere Noel sur son trone, au coin photo

    Touche E : le joueur s'assoit sur ses genoux, le temps d'une photo. Un seul a la fois. Le
    reste du temps il respire et fait signe de venir, avec un "ho ho ho" de temps en temps.
    Creee par sv_loisirs.lua pendant la periode noel. Figee, indestructible.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Père Noël"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.AutomaticFrameAdvance = true
ENT.m_tblToolsAllowed = {}

function ENT:Initialize()
    self:SetModel(SunsetSaisons.Config.Photo.PereNoel.modele)
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        self:Jouer("idle")
        self.fProchain = CurTime() + 15
    end
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

if SERVER then
    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    function ENT:Jouer(sSeq)
        local i = self:LookupSequence(sSeq)
        if i and i >= 0 then
            self:ResetSequence(i)
            self:SetCycle(0)
            self:SetPlaybackRate(1)
        end
    end

    function ENT:Ho()
        local t = SunsetSaisons.Config.Photo.PereNoel.Sons
        self:EmitSound(t[math.random(#t)], 65, 100, 0.6, CHAN_VOICE)   -- porte courte : on l'entend autour du coin photo
    end

    function ENT:Use(pPlayer)
        if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
        if self.fOccupe and self.fOccupe > CurTime() then return end
        local PN = SunsetSaisons.Config.Photo.PereNoel
        if not SunsetSaisons:EntrerGenoux(pPlayer, self) then return end
        self.fOccupe = CurTime() + PN.Duree
        self.fProchain = self.fOccupe + 4
        self:Jouer("genoux")
        self:Ho()
        timer.Simple(3, function()
            if IsValid(self) and self.fOccupe > CurTime() then
                self:Jouer("hoho")
                self:Ho()
            end
        end)
        timer.Simple(PN.Duree - 2.5, function()
            if IsValid(self) and self.fOccupe > CurTime() then self:Jouer("genoux") end
        end)
        timer.Simple(PN.Duree + 0.5, function()
            if IsValid(self) then self:Jouer("idle") end
        end)
    end

    -- deux gestes de temps en temps, inutile d'y penser plus souvent
    function ENT:Think()
        local t = CurTime()
        if t > (self.fProchain or 0) and (self.fOccupe or 0) < t then
            self.fProchain = t + math.Rand(18, 35)
            local bHo = math.random() < 0.4
            self:Jouer(bHo and "hoho" or "accueil")
            if bHo then self:Ho() end
            timer.Simple(3.5, function()
                if IsValid(self) and (self.fOccupe or 0) < CurTime() then self:Jouer("idle") end
            end)
        end
        self:NextThink(t)     -- chaque tick : c'est ce qui fait avancer l'animation
        return true
    end

    hook.Add("canPocket", "SunsetSaisons:PereNoel", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_pere_noel" then return false, "Père Noël" end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end
end

