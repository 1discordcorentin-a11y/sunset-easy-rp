-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/entities/mkcocaine_resellbox/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Cocaine - Boîte de revente"
ENT.Category = "MKProd - Drogues"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetupDataTables()

    self:NetworkVar("Float", 0, "CocaineAmount")

    if SERVER then
        self:SetCocaineAmount(0)
    end

end
