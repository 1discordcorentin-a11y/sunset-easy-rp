-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/entities/sunseteasy_conteneur/shared.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Entite du conteneur (partage)

    Pose par le serveur (sv_conteneur.lua), jamais par le spawnmenu. Toujours
    transmis aux clients (une seule entite) : le HUD et le GPS connaissent sa
    position meme de l'autre cote de la ville.

    Collision faite en Lua (PhysicsInitMultiConvex) des deux cotes : conteneur
    creux, portes pleines tant que le cadenas tient, entree libre une fois ouvert.
]]--

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Conteneur"
ENT.Category = "SunsetEasy"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH       -- Draw (modele) + DrawTranslucent (halo du lot)
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Etat")
    self:NetworkVar("Int", 1, "Rarete")            -- 0 tant que la mallette n'est pas ouverte
    self:NetworkVar("Entity", 0, "Decoupeur")
    self:NetworkVar("Entity", 1, "Ouvreur")
    self:NetworkVar("Float", 0, "DebutDecoupe")
    self:NetworkVar("Float", 1, "Acquis")          -- decoupe deja faite (0..1) avant la prise en cours
    self:NetworkVar("Float", 2, "OuvertA")         -- instant de la coupe du cadenas
    self:NetworkVar("Float", 3, "DebutMallette")
    self:NetworkVar("Float", 4, "PilleA")
    self:NetworkVar("Float", 5, "Fin")             -- instant de disparition (0 = pas encore decide)
    self:NetworkVar("String", 0, "Lieu")
end

-- Collision selon l'etat (portes pleines tant que le cadenas tient).
-- MOVETYPE_NONE : l'entite ne suit JAMAIS son objet physique (retour en jeu du 25/09/2026 : en
-- entrant dans le conteneur ouvert, le joueur l'a pousse et il s'est enfonce dans le sol ; la
-- physique simulee cote client deplacait le modele). L'objet physique ne sert qu'aux collisions.
function ENT:Collisions(bPortes)
    self.bCollisionPortes = bPortes
    self:PhysicsInitMultiConvex(SunsetConteneur.Convexes(bPortes))
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:EnableCustomCollisions(true)
    self:Figer()
end

-- Fige l'objet physique a la place de l'entite
function ENT:Figer()
    local phys = self:GetPhysicsObject()
    if not IsValid(phys) then return end
    phys:EnableMotion(false)
    phys:SetPos(self:GetPos())
    phys:SetAngles(self:GetAngles())
    phys:SetMaterial("metal")
    phys:Sleep()
end

function ENT:Initialize()
    self:SetModel(SunsetConteneur.Config.Modele)
    self:Collisions(self:GetEtat() == SunsetConteneur.FERME)
    self:DrawShadow(false)
    SunsetConteneur.Liste[self] = true
    if SERVER then
        self:SetUseType(SIMPLE_USE)
        self:SetUnFreezable(true)
        self.vPlace, self.aPlace = self:GetPos(), self:GetAngles()
    else
        self:SetRenderBounds(Vector(-50, -118, -2), Vector(150, 118, 100))
    end
end

function ENT:OnRemove()
    SunsetConteneur.Liste[self] = nil
    if CLIENT and self.OnRemoveClient then self:OnRemoveClient() end
end

