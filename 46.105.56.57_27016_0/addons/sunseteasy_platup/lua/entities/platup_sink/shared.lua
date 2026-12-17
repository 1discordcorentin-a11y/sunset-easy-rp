-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_sink/shared.lua
ENT.Base = "platup_base"
ENT.Type = "anim"
ENT.PrintName = "Évier"
ENT.Spawnable = true
ENT.Category = "Sunset PlateUp"
ENT.Author = "Sunset"
ENT.AdminOnly = true
ENT.PlatupKind = "sink"
ENT.ModelKey = "sink"

-- Assiettes sales : debout dans le bac, en rangée gauche-droite (espacement DirtyStep),
-- elles dépassent de l'eau pour qu'on voie combien il y en a.
-- Assiettes propres (sortie du lave-vaisselle automatique) : posées sur le rebord droit.
ENT.DirtyStep = 2.2
ENT.CleanLocal = Vector(0, -17.5, 35)
ENT.CleanStep = 1.5

