-- oink.industries
-- lua source: addons/sunseteasy_cartepolice/lua/weapons/weapon_sunseteasy_carte_police.lua
--[[
    SunsetEasyRP - Carte de police, tenue en main

    Donnee automatiquement aux metiers de police (a chaque apparition), retiree
    quand on quitte la police. Impossible a jeter.
      - les autres joueurs voient la carte dans sa main droite, cf. cl_carte.lua ;
      - en vue subjective, le joueur la tient : viewmodel du medkit de GMod dont
        la trousse est masquee, la carte est dessinee a sa place (comme la carte PPA).
]]--

AddCSLuaFile()

SWEP.PrintName = "Carte de police"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 11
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
function SWEP:SecondaryAttack() end
function SWEP:PrimaryAttack() end

function SWEP:OnDrop()
    self:Remove()
end

if SERVER then return end

-- La trousse du medkit est invisible : viewmodel dessine a opacite nulle, puis
-- l'opacite revient AVANT les mains (GM:PostDrawViewModel -> PreDrawPlayerHands)
function SWEP:PreDrawViewModel(vm)
    render.SetBlend(0)
    self.bMasque = true
end

hook.Add("PreDrawPlayerHands", "SunsetCartePolice:Carte", function(_, _, _, w)
    if IsValid(w) and w.bMasque then
        render.SetBlend(1)
        w.bMasque = false
    end
end)

function SWEP:PostDrawViewModel(vm)
    render.SetBlend(1)
    self.bMasque = false
    local p = self:GetOwner()
    if not IsValid(vm) or not IsValid(p) then return end
    local iOs = self.iOsTrousse or vm:LookupBone("medkit_bone")
    self.iOsTrousse = iOs
    if not iOs then return end
    local m = vm:GetBoneMatrix(iOs)
    if m and SunsetCartePolice and SunsetCartePolice.CarteVueSubjective then
        SunsetCartePolice:CarteVueSubjective(p, m)
    end
end

function SWEP:DrawWorldModel() end

