-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/entities/mkentrep_panel/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Panel"
ENT.Category = "MKProd - PDG d'entreprise"
ENT.Author = "JoeyyFrench"
ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()

    self:NetworkVar("Float", 0, "CocaineAmount")
    
    self:NetworkVar("Int", 0, "TabletChoice")
    self:NetworkVar("Int", 1, "TabletLevel")
    self:NetworkVar("Int", 2, "BoostProducLevel")
    self:NetworkVar("Int", 3, "BoostResellLevel")
    self:NetworkVar("Int", 4, "BoostSpeedLevel")
    self:NetworkVar("Int", 5, "BoostSilentLevel")
    self:NetworkVar("Int", 6, "BoostStockLevel")

    self:NetworkVar("Int", 7, "SeedStock")
    self:NetworkVar("Int", 8, "SoilStock")
    self:NetworkVar("Int", 9, "WaterStock")
    self:NetworkVar("Int", 10, "FertilizerStock")

    self:NetworkVar("Int", 11, "TimeProduc")

    self:NetworkVar("Bool", 0, "AutoProduc")
    self:NetworkVar("Bool", 1, "ProducStarted")

    self:NetworkVar("String", 0, "PanelName")

    if SERVER then
        
        self:SetCocaineAmount(0)

        self:SetTabletChoice(0)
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

        self:SetPanelName(MKEntreP.Config.NPCName[math.random(1, #MKEntreP.Config.NPCName)])

    end

end
