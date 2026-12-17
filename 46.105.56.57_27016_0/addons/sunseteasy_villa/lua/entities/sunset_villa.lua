-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/entities/sunset_villa.lua
-- Villa sur l'île (QG du job perso) : un morceau plein du décor. Posé par lua/autorun/sunset_villa_test.lua.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Villa (décor)"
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
                print("[Villa] pas de collision pour " .. self.Modele)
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
    -- Modèles posés seulement à l'écran (eau, mer, ciel) : créés au premier affichage, retirés avec l'entité
    function ENT:Morceau(nom)
        self.Morceaux = self.Morceaux or {}
        local e = self.Morceaux[nom]
        if not IsValid(e) then
            e = ClientsideModel(SunsetVilla.Dossier .. nom .. ".mdl")
            if not IsValid(e) then return end
            e:SetNoDraw(true)
            e:SetPos(self:GetPos())
            self.Morceaux[nom] = e
        end
        return e
    end

    function ENT:OnRemove()
        for _, e in pairs(self.Morceaux or {}) do
            if IsValid(e) then e:Remove() end
        end
        self.Morceaux = nil
    end

    -- Dessiné seulement quand on est dans la villa : la salle du ciel sert aussi de décor lointain à toute la map
    function ENT:Draw(flags)
        if not SunsetVilla or not SunsetVilla.Visible(self) then return end
        self:DrawModel(flags)
    end
end

