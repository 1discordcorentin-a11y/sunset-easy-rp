-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/weapons/weapon_sunseteasy_ppa_base.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Base des armes d'examen (prete par le stand, retiree a la fin de l'epreuve)

    Precision parfaite (aucune dispersion, aucun recul), pas de munitions, aucun
    degat : c'est un exercice de visee. Clic droit maintenu : visee dans l'axe
    (positions reprises des armes TFA d'origine) avec un leger zoom. Chaque tir est juge par le SERVEUR
    (SunsetPPA:Tir) d'apres ce que la balle a touche.
    Modeles TFA du serveur si presents, sinon armes de HL2 (toujours la).
]]--

AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Arme d'examen (PPA)"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.m_WeaponDeploySpeed = 1.6

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- a redefinir dans les armes filles
SWEP.HoldType = "pistol"
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.Son = "Weapon_Pistol.Single"
SWEP.Cadence = 0.13
SWEP.Secours = {
    ViewModel = "models/weapons/c_pistol.mdl",
    WorldModel = "models/weapons/w_pistol.mdl",
    Son = "Weapon_Pistol.Single",
}
-- Visee (clic droit) : decalage du viewmodel (x droite, y avant, z haut), rotation, zoom
SWEP.VisePos = nil
SWEP.ViseAng = nil
SWEP.ViseZoom = 0.9

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)

    -- modeles TFA absents (contenu non monte) : armes de HL2
    if not util.IsValidModel(self.ViewModel) then
        self.ViewModel = self.Secours.ViewModel
        self.UseHands = true
        self.ViewModelFlip = false
        self.VisePos, self.ViseAng = nil, nil      -- positions calees pour les modeles TFA seulement
    end
    if not util.IsValidModel(self.WorldModel) then
        self.WorldModel = self.Secours.WorldModel
        self:SetModel(self.WorldModel)
    end
    if not sound.GetProperties(self.Son) then
        self.Son = self.Secours.Son
    end
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.3)
    return true
end

function SWEP:PrimaryAttack()
    local p = self:GetOwner()
    if not IsValid(p) or not p:IsPlayer() then return end
    self:SetNextPrimaryFire(CurTime() + self.Cadence)

    self:EmitSound(self.Son)
    self:ShootEffects()

    local eTouchee
    p:FireBullets({
        Num = 1,
        Src = p:GetShootPos(),
        Dir = p:GetAimVector(),
        Spread = vector_origin,
        Tracer = 1,
        TracerName = "Tracer",
        Force = 0,
        Damage = 0,
        AmmoType = "",
        Callback = function(_, tr)
            if IsValid(tr.Entity) and tr.Entity:GetClass() == "sunseteasy_ppa_cible" then
                eTouchee = tr.Entity
            end
        end,
    })

    if SERVER and SunsetPPA and SunsetPPA.Tir then
        SunsetPPA:Tir(p, eTouchee)
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

-- Hors epreuve, l'arme n'a rien a faire dans les mains d'un joueur
function SWEP:Think()
    if CLIENT then return end
    local p = self:GetOwner()
    if IsValid(p) and p:IsPlayer() and not p:GetNWBool("SunsetPPA:Epreuve", false) then
        p:StripWeapon(self:GetClass())
    end
end

function SWEP:OnDrop()
    self:Remove()
end

if CLIENT then
    -- Avancement de la visee (0 = hanche, 1 = dans l'axe), mis a jour une fois par image
    function SWEP:Visee()
        local t = RealTime()
        if self.fViseeMaj ~= t then
            local dt = math.min(t - (self.fViseeMaj or t), 0.1)
            self.fViseeMaj = t
            local p = self:GetOwner()
            local bVise = IsValid(p) and p == LocalPlayer() and p:KeyDown(IN_ATTACK2) and not vgui.CursorVisible()
            self.fVisee = math.Approach(self.fVisee or 0, bVise and 1 or 0, dt * 6)
        end
        return self.fVisee or 0
    end

    function SWEP:GetViewModelPosition(pos, ang)
        local f = self:Visee()
        if f <= 0 or not self.VisePos then return pos, ang end
        local m = math.sin(f * math.pi / 2)
        if self.ViseAng then
            ang = ang * 1
            ang:RotateAroundAxis(ang:Right(), self.ViseAng.x * m)
            ang:RotateAroundAxis(ang:Up(), self.ViseAng.y * m)
            ang:RotateAroundAxis(ang:Forward(), self.ViseAng.z * m)
        end
        pos = pos + ang:Right() * (self.VisePos.x * m) + ang:Forward() * (self.VisePos.y * m) + ang:Up() * (self.VisePos.z * m)
        return pos, ang
    end

    function SWEP:TranslateFOV(fov)
        return fov * Lerp(self:Visee(), 1, self.ViseZoom or 1)
    end

    function SWEP:AdjustMouseSensitivity()
        local f = self:Visee()
        if f <= 0 then return nil end
        return Lerp(f, 1, self.ViseZoom or 1)
    end

    -- Viseur fin (croix a trou central, comme dans un entrainement de visee),
    -- efface en visant dans l'axe
    local cCroix = Color(120, 255, 140, 235)
    local cOmbre = Color(0, 0, 0, 170)

    function SWEP:DoDrawCrosshair(x, y)
        local fA = 1 - self:Visee()
        if fA <= 0.05 then return true end
        cCroix.a, cOmbre.a = 235 * fA, 170 * fA
        local g, l = 4, 7
        for _, t in ipairs({ { cOmbre, 1 }, { cCroix, 0 } }) do
            surface.SetDrawColor(t[1])
            local o = t[2]
            surface.DrawRect(x - g - l - o, y - 1 - o, l + 2 * o, 2 + 2 * o)
            surface.DrawRect(x + g + 1 - o, y - 1 - o, l + 2 * o, 2 + 2 * o)
            surface.DrawRect(x - 1 - o, y - g - l - o, 2 + 2 * o, l + 2 * o)
            surface.DrawRect(x - 1 - o, y + g + 1 - o, 2 + 2 * o, l + 2 * o)
        end
        surface.SetDrawColor(cCroix)
        surface.DrawRect(x - 1, y - 1, 2, 2)
        return true
    end
end

