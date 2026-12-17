-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/weapons/weapon_sunseteasy_feu.lua
--[[
    SunsetEasyRP - Pompiers
    SWEP : allume-feu de test (staff uniquement)

    - Clic gauche : allume un foyer la ou l'on vise (il grandit puis se propage)
    - Clic droit  : depart d'incendie (un gros foyer + 4 a 6 autour)
    - Recharger   : eteint tous les foyers de la map

    Reserve aux rangs de Config.FireStarterRanks (verifie cote serveur).
]]--

AddCSLuaFile()

local C = SunsetPompier.Config

SWEP.PrintName    = "Allume-feu (test)"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : allumer un foyer\nClic droit : départ d'incendie\nRecharger : tout éteindre"
SWEP.Category     = "SunsetEasyRP - Pompiers"
SWEP.Spawnable    = true
SWEP.AdminOnly    = true

SWEP.Slot    = 5
SWEP.SlotPos = 9

SWEP.ViewModel     = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel    = "models/weapons/w_toolgun.mdl"
SWEP.ViewModelFOV  = 54
SWEP.UseHands      = true
SWEP.HoldType      = "revolver"
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Aim()
    local pOwner = self:GetOwner()
    local vStart = pOwner:GetShootPos()
    return util.TraceLine({
        start = vStart,
        endpos = vStart + pOwner:GetAimVector() * C.FireStarterRange,
        filter = pOwner,
        mask = MASK_SOLID,
    })
end

function SWEP:ShootEffect(tr)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    if not IsFirstTimePredicted() then return end
    local ed = EffectData()
    ed:SetOrigin(tr.HitPos)
    ed:SetStart(self:GetOwner():GetShootPos())
    ed:SetAttachment(1)
    ed:SetEntity(self)
    util.Effect("ToolTracer", ed)
end

local function Notify(pPlayer, sText)
    if DarkRP and DarkRP.notify then
        DarkRP.notify(pPlayer, 1, 4, sText)
    else
        pPlayer:ChatPrint(sText)
    end
end

-- Verification serveur : renvoie vrai si le joueur a le droit
function SWEP:Allowed()
    if CLIENT then return true end
    local pOwner = self:GetOwner()
    if SunsetPompier:IsStaff(pOwner) then return true end
    Notify(pOwner, "L'allume-feu est réservé au staff.")
    return false
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    local tr = self:Aim()
    if not tr.Hit or tr.HitSky then return end
    self:ShootEffect(tr)
    self:EmitSound("ambient/fire/ignite.wav", 70, 110, 0.6)

    if SERVER and self:Allowed() then
        if not SunsetPompier:StartIncident(tr.HitPos, tr.HitNormal, C.StartIntensity, "Départ de feu (exercice)", self:GetOwner(),
            0, nil, { exercice = true }) then
            Notify(self:GetOwner(), "Impossible d'allumer ici (eau ou limite de foyers atteinte).")
        end
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    local tr = self:Aim()
    if not tr.Hit or tr.HitSky then return end
    self:ShootEffect(tr)
    self:EmitSound("ambient/fire/gascan_ignite1.wav", 75, 100, 0.8)

    if not SERVER or not self:Allowed() then return end

    if not SunsetPompier:StartIncident(tr.HitPos, tr.HitNormal, C.BigIntensity, "Incendie (exercice)",
        self:GetOwner(), math.random(4, 6), 110, { exercice = true }) then
        Notify(self:GetOwner(), "Impossible d'allumer ici (eau ou limite de foyers atteinte).")
    end
end

function SWEP:Reload()
    if CurTime() < (self.fNextReload or 0) then return end
    self.fNextReload = CurTime() + 1
    if not SERVER or not self:Allowed() then return end
    local n = SunsetPompier:ExtinguishAll()
    Notify(self:GetOwner(), n .. " foyer(s) éteint(s).")
end

if CLIENT then

    -- Ecran du toolgun : nombre de foyers en cours
    local matScreen = Material("models/weapons/v_toolgun/screen")
    local rtScreen = GetRenderTarget("GModToolgunScreen", 256, 256)
    surface.CreateFont("SunsetPompier.Screen", { font = "Roboto", size = 64, weight = 900, extended = true })
    surface.CreateFont("SunsetPompier.ScreenSmall", { font = "Roboto", size = 30, weight = 700, extended = true })

    function SWEP:RenderScreen()
        matScreen:SetTexture("$basetexture", rtScreen)
        render.PushRenderTarget(rtScreen)
        cam.Start2D()
            local fPulse = 0.75 + math.sin(CurTime() * 4) * 0.25
            surface.SetDrawColor(120 * fPulse, 22, 10, 255)
            surface.DrawRect(0, 0, 256, 256)
            draw.SimpleText("FEU", "SunsetPompier.Screen", 128, 92, Color(255, 200, 80), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local n = SunsetPompier.GetClientFireCount and SunsetPompier:GetClientFireCount() or 0
            draw.SimpleText(n .. " foyer" .. (n > 1 and "s" or ""), "SunsetPompier.ScreenSmall", 128, 170, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End2D()
        render.PopRenderTarget()
    end

    local mIcon = Material("entities/weapon_sunseteasy_feu.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if mIcon:IsError() then return end
        local iSize = math.min(w, h) * 0.8
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

