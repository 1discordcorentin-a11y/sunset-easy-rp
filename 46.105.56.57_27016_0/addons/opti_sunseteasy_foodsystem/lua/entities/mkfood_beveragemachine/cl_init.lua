-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/entities/mkfood_beveragemachine/cl_init.lua
include("shared.lua")

function ENT:Draw()
    MKFood:RenderMachine(self, MKFood.Config.BeverageMachineConfig, 4, "MKFood:BeverageMachine:Button")
end

