-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/entities/mkmeth_resellbox/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Meth - Boîte de revente"
ENT.Category = "MKProd - Drogues"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetupDataTables()

    self:NetworkVar("Float", 0, "MethAmount")

    if SERVER then
        self:SetMethAmount(0)
    end

end
