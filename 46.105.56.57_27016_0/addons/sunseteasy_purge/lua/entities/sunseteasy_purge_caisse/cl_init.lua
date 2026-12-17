-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/entities/sunseteasy_purge_caisse/cl_init.lua
include("shared.lua")

-- Lueur rouge qui pulse (une lumiere dynamique, la seule de l'addon)
function ENT:Think()
    local d = DynamicLight(self:EntIndex())
    if d then
        d.pos = self:GetPos() + Vector(0, 0, 40)
        d.r, d.g, d.b = 255, 60, 30
        d.brightness = 2 + math.sin(CurTime() * 4)
        d.decay = 1000
        d.size = 220
        d.dietime = CurTime() + 0.2
    end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

