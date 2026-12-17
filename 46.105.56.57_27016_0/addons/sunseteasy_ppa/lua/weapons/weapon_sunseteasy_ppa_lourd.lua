-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/weapons/weapon_sunseteasy_ppa_lourd.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Arme d'examen du PPA lourd : fusil d'assaut (AK-47 du serveur, sinon SMG HL2)
    Coup par coup : une rafale sur une cible deja touchee ferait rater l'examen.
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_ppa_base"
SWEP.PrintName = "Fusil d'examen (PPA)"
SWEP.Spawnable = false
SWEP.Slot = 2

SWEP.HoldType = "ar2"
SWEP.ViewModel = "models/weapons/tfa_v_dot_ak47.mdl"
SWEP.WorldModel = "models/weapons/tfa_w_ak47_tfa.mdl"
SWEP.ViewModelFlip = true
SWEP.UseHands = false
SWEP.ViewModelFOV = 70
SWEP.Son = "47ak.Single"
SWEP.Cadence = 0.11
SWEP.VisePos = Vector(4.394, -3.75, 1.48)      -- = IronSightsPos de tfa_ak47 (viseur point rouge)
SWEP.ViseAng = Vector(1.419, -0.35, 0)
SWEP.ViseZoom = 0.8
SWEP.Secours = {
    ViewModel = "models/weapons/c_smg1.mdl",
    WorldModel = "models/weapons/w_smg1.mdl",
    Son = "Weapon_SMG1.Single",
}

