-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/entities/sunset_easybuild.lua
--[[
    Sunset EasyRP - EASY BUILD : la plaque sur mesure

    Le modele plate2x2 est etire a l'affichage (largeur X, longueur Y, epaisseur inchangee).
    La texture est repetee a chaque case (47,45 unites) au lieu d'etre etiree, y compris
    avec un materiau pose au tool Material.
    La collision est une boite a la bonne taille, cote serveur ET client (sinon on marche
    dans le vide cote client et on est recale).
    Tailles dans TailleX / TailleY : copiees par les dupes (AdvDupe2) et par Perma Props.
]]--

AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Plaque Easy Build"
ENT.Author      = "Sunset EasyRP"
ENT.Category    = "Sunset"
ENT.Spawnable   = false
ENT.AdminOnly   = true

-- Le tool Perma Props remet TailleX / TailleY au rechargement (voir kb_permaprops.lua)
ENT.KBPermaPropsRestaurerVars = true

local EB = SunsetEB

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "TailleX")
    self:NetworkVar("Float", 1, "TailleY")
    if SERVER then
        self:NetworkVarNotify("TailleX", self.SurChangementTaille)
        self:NetworkVarNotify("TailleY", self.SurChangementTaille)
    end
end

function ENT:Tailles()
    return EB.Borner(self:GetTailleX()), EB.Borner(self:GetTailleY())
end

-- (Re)cree la collision et l'affichage a la taille actuelle
function ENT:Construire()
    local sx, sy = self:Tailles()
    local h = EB.EPAISSEUR / 2
    local mins, maxs = Vector(-sx / 2, -sy / 2, -h), Vector(sx / 2, sy / 2, h)

    self:PhysicsInitBox(mins, maxs)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:EnableCustomCollisions(true)
    self:SetCollisionBounds(mins, maxs)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMaterial("tile")
        if SERVER then
            phys:SetMass(math.Clamp(16 * sx * sy / (EB.CASE * EB.CASE), 5, 2000))
            -- toujours figee sur place (voir sv_easybuild.lua)
            phys:EnableMotion(false)
            phys:Sleep()
        else
            phys:EnableMotion(false)
            phys:SetPos(self:GetPos())
            phys:SetAngles(self:GetAngles())
            self.ebPos, self.ebAng = self:GetPos(), self:GetAngles()
        end
    end

    -- tailles brutes du reseau : le Think client compare des nombres (rien a creer)
    self.ebTX, self.ebTY = self:GetTailleX(), self:GetTailleY()
    if CLIENT then
        local m = Matrix()
        m:Scale(Vector(sx / EB.BASE, sy / EB.BASE, 1))
        self:EnableMatrix("RenderMultiply", m)
        self:SetRenderBounds(Vector(-sx / 2, -sy / 2, -h - 1), Vector(sx / 2, sy / 2, h + 1))
        self:MajMateriau(true)
    end
end

function ENT:Initialize()
    if SERVER then
        self:SetModel(EB.MODELE)
        self:SetUnFreezable(true) -- le physgun (R) ne la degele pas
    end
    self:DrawShadow(false)
    self:Construire()
    self.ebPret = true
    -- Sa place d'origine, une fois posee pour de bon (dupes et Perma Props la placent
    -- juste apres l'apparition) : si un physgun l'attrape quand meme, elle y revient
    if SERVER then
        timer.Simple(0, function()
            if IsValid(self) then self.ebPosFixe, self.ebAngFixe = self:GetPos(), self:GetAngles() end
        end)
    end
end

if SERVER then
    -- Taille changee apres l'apparition (dupe, Perma Props) : on refait la collision
    -- une fois les deux valeurs posees (le rappel arrive AVANT le changement).
    function ENT:SurChangementTaille(_, vAvant, vApres)
        if vAvant == vApres or not self.ebPret or self.ebMajPrevue then return end
        self.ebMajPrevue = true
        timer.Simple(0, function()
            if not IsValid(self) then return end
            self.ebMajPrevue = nil
            self:Construire()
        end)
    end

    -- Filet de securite : degelee par un moyen non prevu (dupe, autre addon...), elle se
    -- refige des qu'elle n'est plus tenue
    function ENT:Think()
        if not self:IsPlayerHolding() and EB.Figer then EB.Figer(self) end
        self:NextThink(CurTime() + 1)
        return true
    end

    return
end

-- ---------------------------------------------------------------------------
-- Client : tout le travail se fait dans le Think (2 fois par seconde), le dessin ne fait
-- que poser le materiau et dessiner le modele. Pas de RenderGroup : le moteur appelle Draw
-- pour une plaque opaque, et DrawTranslucent seulement si elle est transparente (tool
-- Couleur) : un seul appel par image.
-- ---------------------------------------------------------------------------

-- Materiau a texture repetee, refait si le tool Material en a change
function ENT:MajMateriau(bForcer)
    local sMat = self:GetMaterial()
    if not bForcer and sMat == self.ebMatNom then return end
    self.ebMatNom = sMat
    local sx, sy = self:Tailles()
    self.ebMat = EB.MateriauEtire and EB.MateriauEtire(sMat, sx, sy) or nil
end

function ENT:Think()
    -- Taille changee (dupe, Perma Props)
    if self:GetTailleX() ~= self.ebTX or self:GetTailleY() ~= self.ebTY then
        self:Construire()
    else
        self:MajMateriau()
    end

    -- La collision cote client suit la plaque (deplacee par un groupe autorise, Perma Props)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        local pos, ang = self:GetPos(), self:GetAngles()
        if pos ~= self.ebPos or ang ~= self.ebAng then
            self.ebPos, self.ebAng = pos, ang
            phys:SetPos(pos)
            phys:SetAngles(ang)
        end
    end

    self:SetNextClientThink(CurTime() + 0.5)
    return true
end

function ENT:Draw(flags)
    local mat = self.ebMat
    if mat then
        render.MaterialOverride(mat)
        self:DrawModel(flags)
        render.MaterialOverride()
    else
        self:DrawModel(flags)
    end
end

function ENT:DrawTranslucent(flags)
    self:Draw(flags)
end

