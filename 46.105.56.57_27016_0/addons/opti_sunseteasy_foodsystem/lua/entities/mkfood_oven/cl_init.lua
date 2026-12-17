-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/entities/mkfood_oven/cl_init.lua
include("shared.lua")

function ENT:Draw()
    MKFood:RenderMachine(self, MKFood.Config.OvenConfig, 1, "MKFood:Oven:Button")
end

