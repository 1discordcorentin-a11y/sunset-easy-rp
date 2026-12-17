-- oink.industries
-- lua source: addons/sunseteasy_megaphone/lua/weapons/weapon_sunseteasy_megaphone.lua
--[[
    SunsetEasyRP - Megaphone
    SWEP : le megaphone

    - Clic gauche : allume / eteint (etat visible de tous, garde si on le range)
    - Allume et en main : la voix porte jusqu'a Config.Range et traverse les murs
      (voir sv_megaphone.lua), anneau au sol pour le porteur

    Premiere personne : modele de vue fait maison sur le squelette du c_pistol de
    GMod (memes animations), les mains du joueur s'y accrochent (UseHands). Quand
    le porteur parle, GetViewModelPosition amene le micro a la bouche.
    Troisieme personne : le modele possede l'os ValveBiped.Bip01_R_Hand, il se
    fixe tout seul dans la main droite ; tenue HoldTypeIdle / HoldTypeTalk.
]]--

AddCSLuaFile()

local C = SunsetMegaphone.Config

SWEP.PrintName    = "Mégaphone"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : allumer / éteindre\nAllumé, votre voix porte loin et traverse les murs"
SWEP.Category     = "SunsetEasyRP"
SWEP.Spawnable    = true
SWEP.AdminOnly    = false

SWEP.Slot    = 1
SWEP.SlotPos = 4

SWEP.ViewModel     = "models/sunseteasy_megaphone/c_megaphone.mdl"
SWEP.WorldModel    = "models/sunseteasy_megaphone/w_megaphone.mdl"
SWEP.ViewModelFOV  = 54
SWEP.UseHands      = true
SWEP.HoldType      = C.HoldTypeIdle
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

SWEP.IsSunsetMegaphone = true

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Enabled")
    self:NetworkVar("Bool", 1, "Talking")   -- allume ET en train de parler (serveur)
end

-- Tenue vue par les autres : au repos / en parlant
function SWEP:UpdateHoldType()
    local sWant = self:GetTalking() and C.HoldTypeTalk or C.HoldTypeIdle
    if self.sHold ~= sWant then
        self.sHold = sWant
        self:SetHoldType(sWant)
    end
end

function SWEP:Initialize()
    self.sHold = nil
    self:UpdateHoldType()
end

function SWEP:Deploy()
    self.sHold = nil
    self:UpdateHoldType()
    self:SendWeaponAnim(ACT_VM_DRAW)
    local pOwner = self:GetOwner()
    local vm = IsValid(pOwner) and pOwner:GetViewModel()
    self.fIdleAt = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.8)
    if SERVER and IsValid(pOwner) then
        SunsetMegaphone:SetActive(pOwner, self:GetEnabled() and self or nil)
    end
    return true
end

function SWEP:Holster()
    if SERVER then
        self:SetTalking(false)
        local pOwner = self:GetOwner()
        if IsValid(pOwner) then SunsetMegaphone:SetActive(pOwner, nil) end
    end
    return true
end

function SWEP:OnRemove()
    if SERVER then SunsetMegaphone:Forget(self) end
end

function SWEP:OwnerChanged()
    if SERVER then
        SunsetMegaphone:Forget(self)
        self:SetTalking(false)
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.45)
    local bOn = not self:GetEnabled()
    self:SetEnabled(bOn)

    -- Son d'allumage / extinction : entendu par le porteur seulement (joue cote
    -- client, jamais emis par le serveur). En solo, pas de prediction : le
    -- serveur demande au client de le jouer.
    if CLIENT and IsFirstTimePredicted() then
        self:PlayToggleSound(bOn)
    elseif SERVER and game.SinglePlayer() then
        self:CallOnClient("PlayToggleSound", bOn and "1" or "0")
    end

    if SERVER then
        local pOwner = self:GetOwner()
        if IsValid(pOwner) then SunsetMegaphone:SetActive(pOwner, bOn and self or nil) end
        if not bOn then self:SetTalking(false) end
    end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    if SERVER then
        local bTalk = self:GetEnabled() and pOwner:IsSpeaking()
        if bTalk ~= self:GetTalking() then self:SetTalking(bTalk) end
    end
    self:UpdateHoldType()

    -- fin de l'animation de sortie : retour a l'attente
    if self.fIdleAt and CurTime() >= self.fIdleAt then
        self.fIdleAt = nil
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end

if CLIENT then

    -- bOn : booleen (prediction) ou "1" / "0" (CallOnClient en solo)
    function SWEP:PlayToggleSound(bOn)
        if bOn == "1" or bOn == "0" then bOn = bOn == "1" end
        -- EmitSound cote client : joue seulement chez ce joueur
        LocalPlayer():EmitSound(bOn and C.Sounds.On or C.Sounds.Off, 0, 100, 0.75, CHAN_AUTO)
    end

    local cvForceTalk = CreateClientConVar("sunset_megaphone_vm_talk", "0", false, false,
        "1 = force la pose 'micro a la bouche' (reglage du modele de vue)")

    -- Premiere personne : micro amene a la bouche quand on parle (megaphone allume)
    function SWEP:GetViewModelPosition(vPos, aAng)
        local pOwner = self:GetOwner()
        local bTalk = cvForceTalk:GetBool()
            or (self:GetEnabled() and IsValid(pOwner) and pOwner:IsSpeaking())
        self.fTalk = math.Approach(self.fTalk or 0, bTalk and 1 or 0, FrameTime() * C.VMTalkSpeed)
        local f = self.fTalk
        f = f * f * (3 - 2 * f)   -- depart et arrivee en douceur

        local vOff = LerpVector(f, C.VMIdlePos, C.VMTalkPos)
        local aOff = LerpAngle(f, C.VMIdleAng, C.VMTalkAng)
        return LocalToWorld(vOff, aOff, vPos, aAng)
    end

    function SWEP:DrawWorldModel(iFlags)
        self:UpdateHoldType()   -- les autres joueurs n'executent pas Think pour cette arme
        self:DrawModel(iFlags)
    end

    surface.CreateFont("SunsetMegaphone.HUD", { font = "Roboto", size = 19, weight = 700, extended = true })
    surface.CreateFont("SunsetMegaphone.HUDSmall", { font = "Roboto", size = 15, weight = 500, extended = true })

    local colBack = Color(15, 15, 18, 200)
    local colOn, colOff = Color(255, 85, 60), Color(170, 170, 175)
    local colText, colSub = Color(255, 255, 255), Color(200, 200, 205)

    -- Etat du megaphone, en bas au centre
    function SWEP:DrawHUD()
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) then return end
        local bOn = self:GetEnabled()
        local bTalk = bOn and pOwner:IsSpeaking()

        local sTitle = bOn and (bTalk and "MÉGAPHONE — EN DIRECT" or "MÉGAPHONE ALLUMÉ") or "MÉGAPHONE ÉTEINT"
        local sSub = bOn and string.format("Portée ~%d m, à travers les murs — clic gauche pour éteindre",
            math.Round(C.Range * 0.0254)) or "Clic gauche pour l'allumer"

        surface.SetFont("SunsetMegaphone.HUD")
        local w1 = surface.GetTextSize(sTitle)
        surface.SetFont("SunsetMegaphone.HUDSmall")
        local w2 = surface.GetTextSize(sSub)
        local w = math.max(w1, w2) + 48
        local h = 52
        local x, y = ScrW() / 2 - w / 2, ScrH() - h - 120

        draw.RoundedBox(8, x, y, w, h, colBack)
        local col = bOn and colOn or colOff
        local fPulse = bTalk and (0.6 + 0.4 * math.abs(math.sin(CurTime() * 6))) or 1
        draw.RoundedBox(4, x + 14, y + 13, 8, 8, ColorAlpha(col, 255 * fPulse))
        draw.SimpleText(sTitle, "SunsetMegaphone.HUD", x + 30, y + 8, bOn and col or colText)
        draw.SimpleText(sSub, "SunsetMegaphone.HUDSmall", x + 30, y + 29, colSub)
    end

    local mIcon = Material("entities/weapon_sunseteasy_megaphone.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if mIcon:IsError() then return end
        local iSize = math.min(w, h) * 0.95
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

