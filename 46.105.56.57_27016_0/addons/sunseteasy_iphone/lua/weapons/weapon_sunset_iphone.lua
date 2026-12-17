-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/weapons/weapon_sunset_iphone.lua
--[[
    SunsetEasyRP - iPhone
    SWEP : le telephone

    - Clic gauche : ouvre / ferme l'ecran du telephone (client)
    - Aucun viewmodel pour le porteur (pas de mains) : l'ecran DHTML s'affiche en bas a droite
    - Les autres joueurs voient le modele iPhone dans la main droite du porteur
]]--

AddCSLuaFile()

local function Cfg()
    return SunsetPhone and SunsetPhone.Config or {}
end
local C = Cfg()

SWEP.PrintName    = "Téléphone"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : ouvrir le téléphone"
SWEP.Category     = "SunsetEasyRP"
SWEP.Spawnable    = true
SWEP.AdminOnly    = false

-- Categorie 2 de la roue d'armes, juste apres les cles (Slot 1, SlotPos 1)
SWEP.Slot    = 1
SWEP.SlotPos = 2

SWEP.ViewModel      = "models/weapons/c_arms.mdl"
SWEP.WorldModel     = C.WorldModel or "models/dk_props/iphonex/ipx.mdl"
SWEP.ViewModelFOV   = 62
SWEP.UseHands       = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false
SWEP.HoldType       = C.HoldType or "slam"

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"
SWEP.Primary.Delay       = 0.4

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.IsSunsetPhone = true

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    return true
end

function SWEP:Holster()
    if CLIENT and SunsetPhone and SunsetPhone.Close and self:GetOwner() == LocalPlayer() then
        if SunsetPhone.ExitCamera then SunsetPhone:ExitCamera(false) end
        SunsetPhone:Close()
    end
    return true
end

function SWEP:OnRemove()
    -- SUNSET PERF 24/09/2026 : le modele client de la main n'etait jamais supprime (fuite a
    -- chaque mort / respawn / changement de metier, chez chaque joueur qui l'avait vu)
    if CLIENT and IsValid(self.cModel) then
        self.cModel:Remove()
        self.cModel = nil
    end
    if CLIENT and SunsetPhone and SunsetPhone.Close and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
        SunsetPhone:Close()
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    if not CLIENT or not IsFirstTimePredicted() or not SunsetPhone then return end

    -- En mode photo, le clic gauche declenche la prise de vue
    if SunsetPhone.bCameraMode then
        SunsetPhone:TakePhoto()
        return
    end

    if SunsetPhone.Toggle then SunsetPhone:Toggle() end
end

-- Clic droit en mode photo : retour au telephone sans prendre de photo
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if not CLIENT or not IsFirstTimePredicted() or not SunsetPhone then return end
    if SunsetPhone.bCameraMode then SunsetPhone:ExitCamera(true) end
end

-- Recharger en mode photo : bascule entre vue normale et selfie
function SWEP:Reload()
    if not CLIENT or not IsFirstTimePredicted() or not SunsetPhone then return end
    if SunsetPhone.bCameraMode and SunsetPhone.ToggleSelfie then SunsetPhone:ToggleSelfie() end
end

if CLIENT then

    -- Pas de mains ni de modele en premiere personne
    function SWEP:PreDrawViewModel()
        return true
    end

    -- Modele dans la main droite pour les autres joueurs
    function SWEP:DrawWorldModel()
        local pOwner = self:GetOwner()

        if not IsValid(pOwner) then
            self:DrawModel()
            return
        end

        if not IsValid(self.cModel) then
            self.cModel = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if not IsValid(self.cModel) then return end
            self.cModel:SetNoDraw(true)
        end

        local iBone = pOwner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not iBone then return end
        local mBone = pOwner:GetBoneMatrix(iBone)
        if not mBone then return end

        local vPos, aAng = mBone:GetTranslation(), mBone:GetAngles()
        local tConfig = Cfg()
        local vOffset = tConfig.WorldModelPos or Vector(0, 0, 0)
        local aOffset = tConfig.WorldModelAng or Angle(0, 0, 0)

        vPos = vPos + aAng:Forward() * vOffset.x + aAng:Right() * vOffset.y + aAng:Up() * vOffset.z
        aAng:RotateAroundAxis(aAng:Up(), aOffset.y)
        aAng:RotateAroundAxis(aAng:Right(), aOffset.p)
        aAng:RotateAroundAxis(aAng:Forward(), aOffset.r)

        self.cModel:SetPos(vPos)
        self.cModel:SetAngles(aAng)
        self.cModel:SetupBones()
        self.cModel:DrawModel()
    end

    local mIcon = Material("entities/weapon_sunset_iphone.png", "smooth")

    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if mIcon:IsError() then return end
        local iSize = math.min(w, h) * 0.7
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

