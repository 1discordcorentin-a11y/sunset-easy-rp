-- oink.industries
-- lua source: addons/darkrpmodification/lua/entities/custom_moneyprinter/shared.lua
--[[---------------------------------------------------------------------------
Exemple d'entité personnalisée (non utilisée sur le serveur).
---------------------------------------------------------------------------]]
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Imprimante à billets"
ENT.Author = "Développeurs de DarkRP et <votre nom>"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "price")
    self:NetworkVar("Entity", 0, "owning_ent")
end

