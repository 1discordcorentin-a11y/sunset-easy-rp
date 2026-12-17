-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/weapons/weapon_sunseteasy_ppa_carte.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Carte du permis, tenue en main

    Donnee automatiquement a tout joueur qui a au moins un permis (a l'obtention
    et a chaque apparition), retiree s'il n'en a plus. Impossible a jeter.
      - les autres joueurs voient la carte dans sa main droite (nom RP + permis),
        cf. cl_carte.lua (PostPlayerDraw) ;
      - en vue subjective, le joueur la tient : viewmodel du medkit de GMod dont
        la trousse est masquee, la carte est dessinee a sa place ;
]]--

AddCSLuaFile()

SWEP.PrintName = "Permis de port d'arme"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 10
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

-- La trousse du medkit est invisible : le viewmodel est dessine a opacite nulle
-- (l'os qui la porte reste anime), puis l'opacite revient AVANT les mains, que
-- le gamemode dessine juste apres (GM:PostDrawViewModel -> PreDrawPlayerHands).
function SWEP:PreDrawViewModel(vm)
    render.SetBlend(0)
    self.bMasque = true
end

hook.Add("PreDrawPlayerHands", "SunsetPPA:Carte", function(_, _, _, w)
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
    if m and SunsetPPA and SunsetPPA.CarteVueSubjective then
        SunsetPPA:CarteVueSubjective(p, m)
    end
end

function SWEP:DrawWorldModel() end


