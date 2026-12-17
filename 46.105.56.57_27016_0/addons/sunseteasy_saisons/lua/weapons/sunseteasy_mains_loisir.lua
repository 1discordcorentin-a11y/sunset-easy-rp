-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/weapons/sunseteasy_mains_loisir.lua
--[[
    SunsetEasyRP - Saisons
    Arme vide tenue sur la patinoire, dans la grande roue et sur les genoux du Pere Noel

    Donnee et retiree par sv_loisirs.lua : les vraies armes restent dans l'inventaire, le joueur
    ne peut simplement pas en changer (sh_loisirs.lua).
]]--

AddCSLuaFile()

SWEP.PrintName = "Mains libres"
SWEP.Author = "SunsetEasyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
end

