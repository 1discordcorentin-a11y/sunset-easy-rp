-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_bin/cl_init.lua
include("shared.lua")

function ENT:DrawItems() end

function ENT:DrawLabel()
    local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 34) + 10))
    PlateUp.Billboard(pos, 0.06, function()
        draw.RoundedBox(12, -90, -44, 180, 44, Color(15, 19, 38, 200))
        draw.SimpleText("Poubelle", "PU_3D_M", 0, -22, Color(154, 160, 195), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end

