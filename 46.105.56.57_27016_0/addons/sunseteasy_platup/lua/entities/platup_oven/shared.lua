-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_oven/shared.lua
ENT.Base = "platup_base"
ENT.Type = "anim"
ENT.PrintName = "Four"
ENT.Spawnable = true
ENT.Category = "Sunset PlateUp"
ENT.Author = "Sunset"
ENT.AdminOnly = true
ENT.PlatupKind = "oven"
ENT.ModelKey = "oven"

-- l'aliment cuit DANS le four : sur la grille de la cavité (repère modèle : x 6, z 12.4),
-- dessiné avant le modèle pour être visible à travers la vitre
ENT.SlotOffset = Vector(6, 0, -23.6)
ENT.ItemsBeforeModel = true
ENT.LabelHeight = 34

