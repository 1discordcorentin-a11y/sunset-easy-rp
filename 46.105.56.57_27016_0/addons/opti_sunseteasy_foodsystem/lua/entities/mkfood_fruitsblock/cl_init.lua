-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/entities/mkfood_fruitsblock/cl_init.lua
include("shared.lua")

function ENT:Draw()
    MKFood:RenderMachine(self, MKFood.Config.FruitsBlockConfig, 3, "MKFood:FruitsBlock:Button")
end

