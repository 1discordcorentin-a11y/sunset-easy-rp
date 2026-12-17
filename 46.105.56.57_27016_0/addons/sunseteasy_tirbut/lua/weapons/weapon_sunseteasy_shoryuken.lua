-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_shoryuken.lua
--[[
    SunsetEasyRP - Shoryuken, l'arme

    Deux directs au visage, puis uppercut saute en vrille : la victime part a la verticale.
    Meme arme que le tir au but (visee, force au clic droit, cartouche), seule
    l'animation change : cf. lua/sunseteasy_tirbut/sh_combo_shoryuken.lua
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_tirbut"

SWEP.PrintName = "Shoryuken"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"   -- le menu Q ne la reprend pas de la base
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : shoryuken.\nClic droit : force (x1 a x10)."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SlotPos = 15

SWEP.TypeAnimation = "shoryuken"
SWEP.TitreHUD = "SHORYUKEN"

