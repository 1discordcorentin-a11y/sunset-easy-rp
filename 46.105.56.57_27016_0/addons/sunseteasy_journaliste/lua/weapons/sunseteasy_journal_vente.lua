-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/weapons/sunseteasy_journal_vente.lua
--[[
    SunsetEasyRP - Journaliste
    SWEP : la pile de journaux du journaliste (vente de sa derniere edition)

    - Clic gauche : proposer le journal au joueur vise (il accepte ou refuse)
    - Clic droit  : mes editions (relire, choisir celle que l'on vend)
    - R           : ouvrir la redaction

    Troisieme personne : pile portee a deux mains devant soi (pose "passive", qui
    ne bouge pas avec le regard).

    Modele de vue et du monde : c_journal / w_journal avec le groupe "pile" active.
]]--

AddCSLuaFile()

local C = SunsetJournal.Config

SWEP.PrintName    = "Journaux à vendre"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche sur un joueur : vendre - Clic droit : choisir l'édition - R : rédaction"
SWEP.Category     = "SunsetEasyRP - Journaliste"
SWEP.Spawnable    = true
SWEP.AdminOnly    = false

SWEP.Slot    = 4
SWEP.SlotPos = 2

SWEP.ViewModel     = SunsetJournal.MODEL_JOURNAL_V
SWEP.WorldModel    = SunsetJournal.MODEL_JOURNAL_W
SWEP.ViewModelFOV  = C.ViewModelFOV
SWEP.UseHands      = true
SWEP.HoldType      = "passive"
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true
SWEP.BounceWeaponIcon = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- Pile posee sur les deux avant-bras (pose "passive" du joueur), reperee sur la main droite
local W_POS, W_ANG = Vector(4.26, -0.96, -4.30), Angle(23.5, 78.9, -158.4)

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self:SetBodygroup(1, 1)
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

-- Joueur vise a portee de vente
function SWEP:Cible()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end
    local vStart = pOwner:GetShootPos()
    local tr = util.TraceLine({
        start = vStart,
        endpos = vStart + pOwner:GetAimVector() * C.VenteDistance,
        filter = pOwner,
        mask = MASK_SHOT,
    })
    local e = tr.Entity
    if IsValid(e) and e:IsPlayer() and e:Alive() then return e end
end

function SWEP:PrimaryAttack()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end
    self:SetNextPrimaryFire(CurTime() + 1)
    if SERVER then pOwner:LagCompensation(true) end
    local pCible = self:Cible()
    if SERVER then pOwner:LagCompensation(false) end
    if not pCible then
        if CLIENT and IsFirstTimePredicted() then SunsetJournal.Notifier("Visez un joueur proche pour lui proposer le journal.") end
        return
    end
    self:Anim(ACT_VM_PRIMARYATTACK)
    if SERVER then SunsetJournal:ProposerVente(pOwner, pCible) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    if CLIENT and IsFirstTimePredicted() then SunsetJournal.OuvrirMesEditions(true) end
end

function SWEP:Reload()
    if not IsFirstTimePredicted() or (self.fNextReload or 0) > CurTime() then return end
    self.fNextReload = CurTime() + 0.6
    if CLIENT then SunsetJournal.OuvrirRedaction() end
end

local function RemettreVM(self)
    local pOwner = self:GetOwner()
    local vm = IsValid(pOwner) and pOwner.GetViewModel and pOwner:GetViewModel()
    if IsValid(vm) then vm:SetBodygroup(1, 0) end
end

function SWEP:Holster()
    if CLIENT then RemettreVM(self) end
    return true
end

function SWEP:OnRemove()
    if CLIENT then
        RemettreVM(self)
        if IsValid(self.cModeleMonde) then self.cModeleMonde:Remove() end
    end
end

if CLIENT then

    function SWEP:PreDrawViewModel(vm)
        if vm:GetBodygroup(1) ~= 1 then vm:SetBodygroup(1, 1) end
    end

    function SWEP:DrawWorldModel()
        SunsetJournal.ModeleEnMain(self, W_POS, W_ANG, 1)
    end

    local T = SunsetJournal.Theme
    local FontUI = SunsetJournal.FontUI
    local colOmbre = Color(0, 0, 0, 180)

    -- les commandes et l'edition en vente sont dans le recapitulatif en haut a gauche (cl_hud.lua)
    function SWEP:DrawHUD()
        local pLocal = LocalPlayer()
        local id = pLocal:GetNW2Int("SJ_Edition", 0)
        local tr = pLocal:GetEyeTrace()
        local e = tr.Entity
        if id > 0 and IsValid(e) and e:IsPlayer() and tr.StartPos:Distance(tr.HitPos) <= C.VenteDistance then
            draw.SimpleTextOutlined("Clic gauche : proposer le journal à " .. e:Nick(), FontUI(19, true), ScrW() / 2, ScrH() / 2 + 40,
                T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colOmbre)
        end
    end

    local matIcone = Material("entities/sunseteasy_journal_vente.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if matIcone:IsError() then return end
        local iSize = math.min(w, h) * 0.9
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(matIcone)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

