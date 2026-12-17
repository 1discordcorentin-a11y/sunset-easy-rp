-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/entities/mkentrep_tent/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Bureau"
ENT.Category = "MKProd - PDG d'entreprise"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "BodyEntity")
    self:NetworkVar("Entity", 1, "PanelEntity")
end
