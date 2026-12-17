-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/weapons/weapon_sunseteasy_ppa_leger.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Arme d'examen du PPA leger : pistolet (USP du serveur, sinon pistolet HL2)
]]--

AddCSLuaFile()

SWEP.Base = "weapon_sunseteasy_ppa_base"
SWEP.PrintName = "Pistolet d'examen (PPA)"
SWEP.Spawnable = false

SWEP.HoldType = "pistol"
SWEP.ViewModel = "models/weapons/tfa_v_pist_fokkususp.mdl"
SWEP.WorldModel = "models/weapons/tfa_w_pist_fokkususp.mdl"
SWEP.ViewModelFlip = false
SWEP.UseHands = false
SWEP.ViewModelFOV = 65
SWEP.Son = "Weapon_fokkususp.Single"
SWEP.Cadence = 0.13
SWEP.VisePos = Vector(-2.5944, 0, 1.1433)      -- = IronSightsPos de tfa_usp
SWEP.ViseAng = Vector(0, 0, 0)
SWEP.ViseZoom = 0.92
SWEP.Secours = {
    ViewModel = "models/weapons/c_pistol.mdl",
    WorldModel = "models/weapons/w_pistol.mdl",
    Son = "Weapon_Pistol.Single",
}

