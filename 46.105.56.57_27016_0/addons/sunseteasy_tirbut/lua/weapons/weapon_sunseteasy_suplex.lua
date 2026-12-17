-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_suplex.lua
--[[
    SunsetEasyRP - Suplex, l'arme

    Par derriere, pont arriere : tete plantee dans le sol, la victime rebondit au loin.
    Meme arme que le tir au but (visee, force au clic droit, cartouche), seule
    l'animation change : cf. lua/sunseteasy_tirbut/sh_combo_suplex.lua
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_tirbut"

SWEP.PrintName = "Suplex"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"   -- le menu Q ne la reprend pas de la base
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : suplex.\nClic droit : force (x1 a x10)."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SlotPos = 16

SWEP.TypeAnimation = "suplex"
SWEP.TitreHUD = "SUPLEX"

