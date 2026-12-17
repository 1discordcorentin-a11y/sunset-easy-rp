-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_marteau.lua
--[[
    SunsetEasyRP - Lancer du marteau, l'arme

    Par les chevilles, trois tours sur lui-meme, puis lachee en spirale.
    Meme arme que le tir au but (visee, force au clic droit, cartouche), seule
    l'animation change : cf. lua/sunseteasy_tirbut/sh_combo_marteau.lua
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_tirbut"

SWEP.PrintName = "Lancer du marteau"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"   -- le menu Q ne la reprend pas de la base
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : lancer du marteau.\nClic droit : force (x1 a x10)."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SlotPos = 14

SWEP.TypeAnimation = "marteau"
SWEP.TitreHUD = "LANCER DU MARTEAU"

