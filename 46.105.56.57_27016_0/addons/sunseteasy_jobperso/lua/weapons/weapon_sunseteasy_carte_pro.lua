-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/weapons/weapon_sunseteasy_carte_pro.lua
--[[
    Sunset EasyRP - Carte pro d'un job perso
    Donnée par le métier (option « Carte pro »), impossible à jeter. Le dessin est dans
    sunseteasy_jobperso/cl_carte.lua. Comme la carte de police : viewmodel du medkit de GMod dont la
    trousse est masquée, la carte est dessinée à sa place.
]]--

AddCSLuaFile()

SWEP.PrintName = "Carte pro"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 12
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.HoldType = "pistol"
SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end

function SWEP:Reload() end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

function SWEP:OnDrop()
    self:Remove()
end

if SERVER then return end

-- La trousse est dessinée à opacité nulle, puis l'opacité revient avant les mains
function SWEP:PreDrawViewModel()
    render.SetBlend(0)
    self.bMasque = true
end

hook.Add("PreDrawPlayerHands", "SunsetJobPerso:Carte", function(_, _, _, w)
    if IsValid(w) and w.bMasque then
        render.SetBlend(1)
        w.bMasque = false
    end
end)

function SWEP:PostDrawViewModel(vm)
    render.SetBlend(1)
    self.bMasque = false
    local p = self:GetOwner()
    if not IsValid(vm) or not IsValid(p) or not SunsetCartePolice then return end
    self.iOsTrousse = self.iOsTrousse or vm:LookupBone("medkit_bone")
    local m = self.iOsTrousse and vm:GetBoneMatrix(self.iOsTrousse)
    if m then SunsetJobPerso.Carte:CarteVueSubjective(p, m) end
end

function SWEP:DrawWorldModel() end

