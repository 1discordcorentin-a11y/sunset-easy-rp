-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/weapons/weapon_sunseteasy_tirbut.lua
--[[
    SunsetEasyRP - Tir au but, l'arme

    Clic gauche sur un joueur ou un PNJ (a portee) : lance la scene du tir au
    but, cf. lua/sunseteasy_tirbut/. Clic droit : force du tir, de x1 a x10
    (revient a x1 apres x10). Rien en main.
]]--

AddCSLuaFile()

SWEP.PrintName = "Tir au but"
SWEP.Author = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche sur un joueur ou un PNJ : tir au but.\nClic droit : force du tir (x1 a x10)."
SWEP.Category = "SunsetEasyRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 12
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.HoldType = "normal"
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Animation lancee au clic gauche, et titre du cartouche (repris par les armes
-- qui derivent de celle-ci, cf. weapon_sunseteasy_retourne)
SWEP.TypeAnimation = "tirbut"
SWEP.TitreHUD = "TIR AU BUT"

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Force")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    local C = SunsetTirBut and SunsetTirBut.Config
    self:SetForce(C and C.ForceDefaut or 5)
end

function SWEP:Reload() end

-- Force suivante : x1 -> x2 -> ... -> x10 -> x1
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.15)
    local C = SunsetTirBut and SunsetTirBut.Config
    local iMax = C and C.ForceMax or 10
    local iForce = self:GetForce() + 1
    if iForce > iMax then iForce = 1 end
    self:SetForce(iForce)
    if CLIENT and IsFirstTimePredicted() then
        surface.PlaySound("buttons/lightswitch2.wav")
    end
end

-- Joueur ou PNJ vise, a portee
function SWEP:Cible()
    local own = self:GetOwner()
    if not IsValid(own) then return end
    local C = SunsetTirBut and SunsetTirBut.Config
    local fPortee = C and C.Portee or 140
    local tr = util.TraceLine({
        start = own:GetShootPos(),
        endpos = own:GetShootPos() + own:GetAimVector() * fPortee,
        filter = own,
        mask = MASK_SHOT,
    })
    local ent = tr.Entity
    if SunsetTirBut and SunsetTirBut.CibleValide(ent) then return ent end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if CLIENT or not SunsetTirBut or not SunsetTirBut.Lancer then return end

    local own = self:GetOwner()
    if not IsValid(own) then return end
    if (own.SunsetTirBut_Prochain or 0) > CurTime() then
        SunsetTirBut.Notifier(own, "Attends encore " .. math.ceil(own.SunsetTirBut_Prochain - CurTime()) .. " s.", true)
        return
    end

    own:LagCompensation(true)
    local cible = self:Cible()
    own:LagCompensation(false)

    local bOk, sRaison = SunsetTirBut:Lancer(own, cible, self:GetForce(), self.TypeAnimation)
    if bOk then
        own.SunsetTirBut_Prochain = CurTime() + SunsetTirBut.Config.Recharge
    else
        SunsetTirBut.Notifier(own, sRaison, true)
    end
end

if SERVER then return end

function SWEP:PreDrawViewModel()
    return true
end

local colFond = Color(14, 22, 44, 225)
local colTitre = Color(255, 145, 40)
local colTexte = Color(235, 238, 245)

-- Cartouche sous le viseur : joueur vise ou consigne, et force choisie
function SWEP:DrawHUD()
    if SunsetTirBut and SunsetTirBut.Occupe(LocalPlayer()) then return end
    local cible = self:Cible()
    local sTitre = self.TitreHUD .. "  -  FORCE x" .. self:GetForce()
    local sNom = cible and (cible:IsPlayer() and cible:Nick() or language.GetPhrase(cible:GetClass()))
    local sTexte = cible and ("Clic gauche : " .. sNom) or "Vise un joueur ou un PNJ de pres"
    local sAide = "Clic droit : changer la force"

    surface.SetFont("SunsetTirBut_Titre")
    local wT, hT = surface.GetTextSize(sTitre)
    surface.SetFont("SunsetTirBut_Texte")
    local wX, hX = surface.GetTextSize(sTexte)
    local wA = surface.GetTextSize(sAide)
    local w = math.max(wT, wX, wA) + 28
    local h = hT + hX * 2 + 18
    local x = math.floor(ScrW() / 2 - w / 2)
    local y = math.floor(ScrH() / 2 + 40)

    draw.RoundedBox(8, x, y, w, h, colFond)
    draw.SimpleText(sTitre, "SunsetTirBut_Titre", ScrW() / 2, y + 7, colTitre, TEXT_ALIGN_CENTER)
    draw.SimpleText(sTexte, "SunsetTirBut_Texte", ScrW() / 2, y + 8 + hT, cible and colTexte or ColorAlpha(colTexte, 150), TEXT_ALIGN_CENTER)
    draw.SimpleText(sAide, "SunsetTirBut_Texte", ScrW() / 2, y + 9 + hT + hX, ColorAlpha(colTexte, 110), TEXT_ALIGN_CENTER)
end

