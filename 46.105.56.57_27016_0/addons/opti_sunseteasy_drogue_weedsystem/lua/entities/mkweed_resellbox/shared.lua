-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/entities/mkweed_resellbox/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Weed - Boîte de revente"
ENT.Category = "MKProd - Drogues"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetupDataTables()

    self:NetworkVar("Float", 0, "WeedAmount")

    if SERVER then
        self:SetWeedAmount(0)
    end

end
