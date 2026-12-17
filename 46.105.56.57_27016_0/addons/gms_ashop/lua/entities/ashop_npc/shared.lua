-- oink.industries
-- lua source: addons/gms_ashop/lua/entities/ashop_npc/shared.lua
ENT.Base = "base_ai"
ENT.Type = "ai"
ENT.PrintName = "AShop"
ENT.Category        = "AShop"
ENT.Author          = "Akulla"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true
ENT.AdminOnly = true
ENT.ViewOffset = Vector(0,0,70)

-- Comme le PNJ Marketplace : rendu dans les 2 passes (opaque + translucide).
-- Le panneau 3D2D (fond navy translucide) est donc composité 2x -> même
-- niveau de "foncé" que le marketplace, au lieu d'un fond plus clair.
ENT.RenderGroup = RENDERGROUP_BOTH
