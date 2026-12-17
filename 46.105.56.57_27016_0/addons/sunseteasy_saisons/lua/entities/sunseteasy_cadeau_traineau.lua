-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_cadeau_traineau.lua
--[[
    SunsetEasyRP - Saisons
    Entite : cadeau lache par le traineau du Pere Noel

    Cree par sv_noel.lua, disparait tout seul apres Config.Noel.Traineau.Duree. Touche E = ouvert
    par le premier arrive. Pose au sol des sa creation ; le client dessine sa chute depuis le
    traineau (ChuteDebut / ChuteHaut), sans physique.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunseteasy_citrouille_chasse"
ENT.PrintName = "Cadeau du Père Noël"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.Modele = "models/sunseteasy_saisons/cadeau.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "ChuteDebut")
    self:NetworkVar("Float", 1, "ChuteHaut")
end

-- duree de la chute (s) pour une hauteur donnee : assez lente pour etre vue
function ENT:DureeChute(fHaut)
    return math.Clamp((fHaut or 0) / 350, 0.6, 3)
end

if SERVER then
    function ENT:Use(pActivator)
        if IsValid(pActivator) and pActivator:IsPlayer() then
            SunsetSaisons:OuvrirCadeauTraineau(pActivator, self)
        end
    end

    hook.Add("canPocket", "SunsetSaisons:ChasseTraineau", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_cadeau_traineau" then return false, "Cadeau" end
    end)
else
    function ENT:Think()
        -- le cadeau est dessine au-dessus de sa position pendant la chute : elargir ses bornes
        if not self.bBornes and self:GetChuteHaut() > 0 then
            self.bBornes = true
            self:SetRenderBounds(self:OBBMins() - Vector(8, 8, 0), self:OBBMaxs() + Vector(8, 8, self:GetChuteHaut()))
        end
    end

    function ENT:Draw()
        local fHaut = self:GetChuteHaut()
        local dt = CurTime() - self:GetChuteDebut()
        local fDuree = self:DureeChute(fHaut)
        if fHaut <= 0 or dt >= fDuree then
            self:DrawModel()
            return
        end
        local f = math.max(dt, 0) / fDuree
        local ang = self:GetAngles()
        ang:RotateAroundAxis(ang:Up(), dt * 240)
        self:SetRenderOrigin(self:GetPos() + Vector(0, 0, fHaut * (1 - f * f)))
        self:SetRenderAngles(ang)
        self:DrawModel()
        self:SetRenderOrigin()
        self:SetRenderAngles()
    end
end

