-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/weapons/sunseteasy_journal.lua
--[[
    SunsetEasyRP - Journaliste
    SWEP : le journal achete a un journaliste

    - Clic gauche : lire le journal (son edition est memorisee dans le SWEP)
    - Clic droit  : mes numeros (tous les journaux achetes, a relire)
    - R           : jeter le journal (apres confirmation)

    Ne se lache pas (/drop, ItemStore... : voir sv_reseau.lua). En troisieme personne,
    le journal pend dans la main droite, le long du corps (pose "normal" : elle ne
    bouge pas quand on regarde en haut ou en bas, contrairement a "slam").
]]--

AddCSLuaFile()

local C = SunsetJournal.Config

SWEP.PrintName    = "Journal"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : lire - Clic droit : mes numéros - R : jeter"
SWEP.Category     = "SunsetEasyRP - Journaliste"
SWEP.Spawnable    = true
SWEP.AdminOnly    = true

SWEP.Slot    = 4
SWEP.SlotPos = 3

SWEP.ViewModel     = SunsetJournal.MODEL_JOURNAL_V
SWEP.WorldModel    = SunsetJournal.MODEL_JOURNAL_W
SWEP.ViewModelFOV  = C.ViewModelFOV
SWEP.UseHands      = true
SWEP.HoldType      = "normal"
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false
SWEP.BounceWeaponIcon = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- Journal tenu par le haut dans la main droite, la une tournee vers l'exterieur
local W_POS, W_ANG = Vector(5.92, 0.13, -0.07), Angle(-5.8, 174.6, 72.2)

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Edition")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Anim(iAct)
    self:SendWeaponAnim(iAct)
    local pOwner = self:GetOwner()
    local vm = IsValid(pOwner) and pOwner:GetViewModel()
    self.fIdle = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.5)
end

function SWEP:Think()
    if self.fIdle and CurTime() >= self.fIdle then
        self.fIdle = nil
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    self:Anim(ACT_VM_DRAW)
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.8)
    self:Anim(ACT_VM_PRIMARYATTACK)
    if CLIENT and IsFirstTimePredicted() then
        local id = self:GetEdition()
        if id > 0 then
            SunsetJournal.OuvrirLecteur(id)
        else
            SunsetJournal.Notifier("Ce journal est vierge.", true)
        end
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    if CLIENT and IsFirstTimePredicted() then SunsetJournal.OuvrirMesEditions() end
end

function SWEP:Reload()
    if not IsFirstTimePredicted() or (self.fNextReload or 0) > CurTime() then return end
    self.fNextReload = CurTime() + 0.6
    if SERVER or SunsetJournal.ModaleOuverte() then return end
    SunsetJournal.Confirmer("JETER LE JOURNAL", "Jeter ce journal ? Vous pourrez toujours relire vos numéros achetés avec !journaux.",
        "Jeter", function()
            net.Start("SunsetJournal:Jeter")
            net.SendToServer()
        end, SunsetJournal.Theme.rouge)
end

function SWEP:OnRemove()
    if CLIENT and IsValid(self.cModeleMonde) then self.cModeleMonde:Remove() end
end

if CLIENT then

    function SWEP:PreDrawViewModel(vm)
        if vm:GetBodygroup(1) ~= 0 then vm:SetBodygroup(1, 0) end
    end

    function SWEP:DrawWorldModel()
        SunsetJournal.ModeleEnMain(self, W_POS, W_ANG, 0)
    end

    local matIcone = Material("entities/sunseteasy_journal.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if matIcone:IsError() then return end
        local iSize = math.min(w, h) * 0.9
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(matIcone)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

