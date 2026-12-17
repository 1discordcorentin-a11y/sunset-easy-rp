-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_boule_projectile.lua
--[[
    SunsetEasyRP - Saisons
    Entite : boule de neige lancee

    Aucun degat. Elle ne touche que le decor de la carte : les voitures et les objets ne la voient
    pas (aucun choc physique possible). Les joueurs sont cherches a la main pendant son vol. Elle se
    brise au premier contact et disparait toute seule au bout de 4 s si elle n'a rien touche.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Boule de neige"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

function ENT:Initialize()
    self:SetModel("models/sunseteasy_saisons/boule_neige.mdl")
    if SERVER then
        self:PhysicsInitSphere(4, "ice")
        self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMass(1)
            phys:Wake()
        end
        self.fFin = CurTime() + 4
    end
end

if SERVER then
    function ENT:Briser(vPos, vNormale, eHit)
        if self.bBrisee then return end
        self.bBrisee = true
        local eff = EffectData()
        eff:SetOrigin(vPos)
        eff:SetNormal(vNormale)
        eff:SetScale(1)
        util.Effect("WheelDust", eff, true, true)
        sound.Play("sunseteasy_saisons/boule_impact_v2.wav", vPos, 65, math.random(90, 115), 0.7)
        if IsValid(eHit) and eHit:IsPlayer() then
            net.Start("SunsetSaisons:BouleTouche")
            net.Send(eHit)
        end
        timer.Simple(0, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    function ENT:PhysicsCollide(tData)
        self:Briser(tData.HitPos, -tData.HitNormal)
    end

    function ENT:Think()
        local t = CurTime()
        if t > self.fFin then self:Remove() return end
        if not self.bBrisee then
            local v = self:GetPos()
            for _, e in ipairs(ents.FindInSphere(v, 26)) do
                if e:IsPlayer() and e ~= self:GetOwner() and e:Alive() and not e:InVehicle() then
                    self:Briser(v, vector_up, e)
                    break
                end
            end
        end
        self:NextThink(t + 0.05)
        return true
    end

    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end
else
    function ENT:Draw()
        self:DrawModel()
    end
end

