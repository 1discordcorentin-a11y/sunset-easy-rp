-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/entities/sunseteasy_pub/cl_init.lua
--[[
    Sunset EasyRP - PUBLICITES
    Entite de pub (client)

    Le dessin est dans sunseteasy_pub/cl_rendu.lua. Les render bounds
    couvrent toute la structure : le moteur n'appelle ENT:Draw que si la
    pub est dans le champ de vision ET dans une zone visible de la map.
]]--

include("shared.lua")

function ENT:MajGeometrie()
    local geo = SunsetPub.Geometrie(self:GetSupport(), self:GetTaille())
    if not geo then return end
    self.PubGeo = geo
    self:SetRenderBounds(geo.mins, geo.maxs)
end

function ENT:Initialize()
    self:MajGeometrie()
    if self.PubGeo then self.PubCollisionsOK = self:InitCollisions() end
end

function ENT:Think()
    -- valeurs reseau arrivees apres l'init (rare) : on rattrape
    if not self.PubGeo then self:MajGeometrie() end
    if self.PubGeo and not self.PubCollisionsOK then
        self.PubCollisionsOK = self:InitCollisions()
    end

    -- la physique client suit l'entite si un admin l'a deplacee
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        local p, a = self:GetPos(), self:GetAngles()
        if phys:GetPos():DistToSqr(p) > 1 or math.abs(math.AngleDifference(phys:GetAngles().y, a.y)) > 0.5 then
            phys:SetPos(p)
            phys:SetAngles(a)
        end
    end

    self:SetNextClientThink(CurTime() + 0.5)
    return true
end

function ENT:Draw()
    SunsetPub.DessinerPub(self)
end

