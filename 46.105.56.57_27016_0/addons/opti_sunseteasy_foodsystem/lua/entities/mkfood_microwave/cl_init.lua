-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/entities/mkfood_microwave/cl_init.lua
include("shared.lua")

function ENT:Draw()
    MKFood:RenderMachine(self, MKFood.Config.MicrowaveConfig, 2, "MKFood:Microwave:Button")
end

