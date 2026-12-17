-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/entities/sunseteasy_promo_vipboard/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Panneau Grades VIP"
ENT.Author         = "Sunset EasyRP"
ENT.Category       = "Sunset EasyRP"
ENT.Spawnable      = true  -- Q > Entites > Sunset EasyRP (admin), ou promo_vipboard
ENT.AdminOnly      = true

-- Dimensions du dessin 3D2D (px) et echelle monde. Le panneau fait donc
-- ~136 x 119 unites (un grand poster). La collision (OBB) suit ces valeurs.
-- BoardW/BoardH = W/H de cl_init.lua (1100 de large avant le 10/12/2026,
-- 1240 depuis la colonne "sans VIP").
ENT.BoardW     = 1240
ENT.BoardH     = 1080
ENT.BoardScale = 0.11

