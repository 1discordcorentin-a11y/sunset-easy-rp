-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_hob/cl_init.lua
include("shared.lua")

-- Plaque incandescente pendant la cuisson : disque rouge pulsant rendu sans éclairage
function ENT:DrawExtra()
    local sType = self:GetPType()
    local bFire = self:GetFire()
    local bHot = sType == "cook" or sType == "burn" or sType == "done" or bFire
    if not bHot then return end

    local fPulse = 0.5 + 0.5 * math.sin(CurTime() * 3)
    local col
    if sType == "burn" or bFire then
        col = Color(235, 40 + 30 * fPulse, 15)
    else
        col = Color(225, 55 + 45 * fPulse, 20)
    end
    PlateUp.DrawPartUnlit("glow", col, self:FloorToWorld(Vector(0, 0, 37.22)), self:GetAngles(), 1)

    local dl = DynamicLight(self:EntIndex())
    if dl then
        dl.pos = self:GetTopPos() + Vector(0, 0, 6)
        dl.r = 255
        dl.g = (sType == "burn" or bFire) and 60 or 140
        dl.b = 30
        dl.brightness = 1.2 + 0.4 * fPulse
        dl.decay = 1000
        dl.size = 90
        dl.dietime = CurTime() + 0.2
    end
end

