-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/entities/mkfood_spawnfood/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Nourriture"
ENT.Category = "MKFood"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "FoodAmount")
end
