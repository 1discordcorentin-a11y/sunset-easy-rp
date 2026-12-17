-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/entities/mkmeth_panel/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Meth - Panel"
ENT.Category = "MKProd - Drogues"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

-- RENDERGROUP_OPAQUE : le modèle est opaque et le menu 3D2D est dessiné une seule fois par frame.
-- (RENDERGROUP_BOTH + DrawTranslucent = ENT.Draw dessinait tout deux fois par frame.)
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()

    self:NetworkVar("Float", 0, "MethAmount")
    
    self:NetworkVar("Int", 0, "TabletLevel")
    self:NetworkVar("Int", 1, "BoostProducLevel")
    self:NetworkVar("Int", 2, "BoostResellLevel")
    self:NetworkVar("Int", 3, "BoostSpeedLevel")
    self:NetworkVar("Int", 4, "BoostSilentLevel")
    self:NetworkVar("Int", 5, "BoostStockLevel")

    self:NetworkVar("Int", 6, "SeedStock")
    self:NetworkVar("Int", 7, "SoilStock")
    self:NetworkVar("Int", 8, "WaterStock")
    self:NetworkVar("Int", 9, "FertilizerStock")

    self:NetworkVar("Int", 10, "TimeProduc")

    self:NetworkVar("Bool", 0, "AutoProduc")
    self:NetworkVar("Bool", 1, "ProducStarted")

    if SERVER then
        
        self:SetMethAmount(0)
        self:SetTabletLevel(0)

        self:SetBoostProducLevel(0)
        self:SetBoostResellLevel(0)
        self:SetBoostSpeedLevel(0)
        self:SetBoostSilentLevel(0)
        self:SetBoostStockLevel(0)

        self:SetAutoProduc(false)
        self:SetProducStarted(false)

        self:SetSeedStock(0)
        self:SetSoilStock(0)
        self:SetWaterStock(0)
        self:SetFertilizerStock(0)

        self.tPackagesFuncs = {
            ["boost_produc"] = function(iStatut) self:SetBoostProducLevel(iStatut) end,
            ["boost_resell"] = function(iStatut) self:SetBoostResellLevel(iStatut) end,
            ["boost_speed"] = function(iStatut) self:SetBoostSpeedLevel(iStatut) end,
            ["boost_silent"] = function(iStatut) self:SetBoostSilentLevel(iStatut) end,
            ["produc_auto"] = function(bBoolean) self:SetAutoProduc(bBoolean) end,
            ["boost_stock"] = function(iStatut) self:SetBoostStockLevel(iStatut) end
        }

    end

end
