-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/entities/mkmecanic_repair_npc/shared.lua
ENT.Type = "ai"
ENT.Base = "base_ai"

ENT.PrintName = "Réparateur de véhicule"
ENT.Author = "Sunset"
ENT.Category = "MKMecanic"

ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

-- Configuration
ENT.RepairRadius = 500   -- rayon (units) dans lequel chercher les véhicules
ENT.RepairPrice = 25000  -- prix de la réparation ($)

