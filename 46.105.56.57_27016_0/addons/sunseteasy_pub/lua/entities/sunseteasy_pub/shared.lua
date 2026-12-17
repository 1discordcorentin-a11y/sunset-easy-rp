-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/entities/sunseteasy_pub/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Publicite"
ENT.Author         = "Sunset EasyRP"
ENT.Category       = "Sunset EasyRP"
ENT.Spawnable      = false -- se pose uniquement avec le tool sunset_pub
ENT.AdminSpawnable = false
ENT.RenderGroup    = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Support")
    self:NetworkVar("Float", 0, "Taille")
end

-- Collision = les pieces pleines de la structure (poteau, panneau,
-- passerelle), construite pareil cote client : sinon le joueur
-- "saccade" contre le poteau (prediction).
function ENT:InitCollisions()
    local geo = SunsetPub.Geometrie(self:GetSupport(), self:GetTaille())
    if not geo then return false end

    local tConvexes = {}
    for _, c in ipairs(geo.convexes) do
        local a, b = c[1], c[2]
        tConvexes[#tConvexes + 1] = {
            Vector(a.x, a.y, a.z), Vector(b.x, a.y, a.z), Vector(a.x, b.y, a.z), Vector(b.x, b.y, a.z),
            Vector(a.x, a.y, b.z), Vector(b.x, a.y, b.z), Vector(a.x, b.y, b.z), Vector(b.x, b.y, b.z),
        }
    end
    self:PhysicsInitMultiConvex(tConvexes)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:EnableCustomCollisions(true)

    local phys = self:GetPhysicsObject()
    if not IsValid(phys) then return false end
    phys:SetMaterial("metal")
    phys:EnableMotion(false) -- gelee : ne bouge qu'au physgun admin
    phys:EnableGravity(false)
    return true
end

