-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_homerun.lua
--[[
    SunsetEasyRP - Home run, l'arme

    Lancee en l'air puis frappee au pied-de-biche (simple modele en main, aucune arme donnee).
    Meme arme que le tir au but (visee, force au clic droit, cartouche), seule
    l'animation change : cf. lua/sunseteasy_tirbut/sh_combo_homerun.lua
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_tirbut"

SWEP.PrintName = "Home run"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"   -- le menu Q ne la reprend pas de la base
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : home run.\nClic droit : force (x1 a x10)."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SlotPos = 17

SWEP.TypeAnimation = "homerun"
SWEP.TitreHUD = "HOME RUN"

