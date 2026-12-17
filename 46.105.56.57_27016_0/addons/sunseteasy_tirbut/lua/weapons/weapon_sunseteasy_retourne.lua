-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_retourne.lua
--[[
    SunsetEasyRP - Coup de pied retourne, l'arme

    Meme arme que le tir au but (visee, force au clic droit, cartouche), seule
    l'animation change : saisie, deux genoux, lancer, retourne acrobatique.
    cf. lua/sunseteasy_tirbut/sh_combo_retourne.lua
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_tirbut"

SWEP.PrintName = "Coup de pied retourne"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"   -- le menu Q ne la reprend pas de la base
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : coup de pied retourne.\nClic droit : force du tir (x1 a x10)."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SlotPos = 13

SWEP.TypeAnimation = "retourne"
SWEP.TitreHUD = "COUP DE PIED RETOURNE"

