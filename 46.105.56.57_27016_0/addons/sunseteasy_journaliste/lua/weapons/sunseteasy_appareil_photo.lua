-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/weapons/sunseteasy_appareil_photo.lua
--[[
    SunsetEasyRP - Journaliste
    SWEP : appareil photo de presse (reflex + flash cobra, modeles faits maison)

    - Clic gauche : prendre une photo (elle part dans la pellicule, sur le serveur)
    - Clic droit  : viseur (molette = zoom, R = filtre couleur / noir et blanc / sepia)
    - R           : ouvrir la redaction (hors viseur)

    Premiere personne : modele de vue c_appareil_photo (les mains du joueur s'y
    accrochent, animations sortie / respiration / declenchement). Le viseur
    masque le modele de vue : la photo est exactement ce qu'on voit.
    Troisieme personne : l'appareil est place dans la main droite ; le decalage a
    ete calcule sur l'animation "camera" du joueur (les deux mains devant le visage).
]]--

AddCSLuaFile()

local C = SunsetJournal.Config

SWEP.PrintName    = "Appareil photo"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : photo - Clic droit : viseur (molette : zoom, R : filtre) - R : rédaction"
SWEP.Category     = "SunsetEasyRP - Journaliste"
SWEP.Spawnable    = true
SWEP.AdminOnly    = false

SWEP.Slot    = 4
SWEP.SlotPos = 1

SWEP.ViewModel     = SunsetJournal.MODEL_APPAREIL_V
SWEP.WorldModel    = SunsetJournal.MODEL_APPAREIL_W
SWEP.ViewModelFOV  = C.ViewModelFOV
SWEP.UseHands      = true
SWEP.HoldType      = "camera"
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

SWEP.IsSunsetAppareil = true

-- Appareil dans la main droite (pose "camera" du joueur)
local W_POS, W_ANG = Vector(1.62, -5.19, -0.80), Angle(-11.8, -7.0, -166.7)
local FLASH_LOCAL = Vector(1.4, 0, 5.75)    -- devant du flash, dans le repere du modele

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Viseur")
    self:NetworkVar("Float", 0, "DernierFlash")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if CLIENT then
        self.fZoom, self.fZoomCible, self.iFiltre = 1, 1, 1
    end
end

-- Animation du modele de vue, puis retour a la respiration une fois finie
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
    self:SetViseur(false)
    self:Anim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if CLIENT then SunsetJournal.DemanderPellicule() end
    return true
end

function SWEP:Holster()
    self:SetViseur(false)
    return true
end

function SWEP:OnRemove()
    if CLIENT and IsValid(self.cModeleMonde) then self.cModeleMonde:Remove() end
end

function SWEP:PelliculePleine()
    if SERVER then
        return SunsetJournal.Index ~= nil and #SunsetJournal:Pellicule(self:GetOwner():SteamID()) >= C.PhotosMax
    end
    local t = SunsetJournal.MaPellicule
    return t ~= nil and #t >= C.PhotosMax
end

function SWEP:PrimaryAttack()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end
    self:SetNextPrimaryFire(CurTime() + C.PhotoDelai)
    local bPremier = IsFirstTimePredicted()

    if not SunsetJournal.IsJournalist(pOwner) then
        if CLIENT and bPremier then SunsetJournal.Notifier("Seuls les journalistes peuvent prendre des photos.", true) end
        return
    end
    if self:PelliculePleine() then
        if CLIENT and bPremier then
            SunsetJournal.Notifier(("Pellicule pleine (%d photos) : supprimez-en dans la rédaction (R)."):format(C.PhotosMax), true)
        end
        return
    end

    self:Anim(ACT_VM_PRIMARYATTACK)
    pOwner:SetAnimation(PLAYER_ATTACK1)
    if bPremier then self:EmitSound("npc/scanner/scanner_photo1.wav", 65, math.random(97, 104), 0.75) end
    if C.Flash then self:SetDernierFlash(CurTime()) end
    if CLIENT and bPremier then self:Photographier() end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.35)
    self:SetViseur(not self:GetViseur())
    if IsFirstTimePredicted() then self:EmitSound("buttons/lightswitch2.wav", 40, self:GetViseur() and 135 or 110, 0.35) end
end

function SWEP:Reload()
    if not IsFirstTimePredicted() or (self.fNextReload or 0) > CurTime() then return end
    self.fNextReload = CurTime() + 0.4
    if SERVER then return end
    if self:GetViseur() then
        self.iFiltre = (self.iFiltre or 1) % #C.Filtres + 1
        surface.PlaySound("buttons/lightswitch2.wav")
    else
        SunsetJournal.OuvrirRedaction()
    end
end

-- Zoom du viseur (le champ de vision est divise par le zoom)
function SWEP:TranslateFOV(fFov)
    if not self:GetViseur() then return fFov end
    if CLIENT then
        self.fZoom = Lerp(math.min(RealFrameTime() * 10, 1), self.fZoom or 1, self.fZoomCible or 1)
    end
    return fFov / (self.fZoom or 1)
end

function SWEP:AdjustMouseSensitivity()
    if self:GetViseur() then return 1 / (self.fZoom or 1) end
end

if CLIENT then

    -- Prise de vue : un eclair eclaire la scene, la photo est prise a l'image suivante
    function SWEP:Photographier()
        if SunsetJournal.EnvoiEnCours() then
            return SunsetJournal.Notifier("Envoi de la photo précédente…", true)
        end
        if C.Flash then
            local dl = DynamicLight(self:EntIndex())
            if dl then
                dl.pos = EyePos() + EyeAngles():Forward() * 24
                dl.r, dl.g, dl.b = 255, 250, 240
                dl.brightness = 4
                dl.Decay = 3000
                dl.Size = 600
                dl.DieTime = CurTime() + 0.2
            end
        end
        SunsetJournal.Capturer(C.Filtres[self.iFiltre or 1], function(sData)
            SunsetJournal.fEclair = RealTime()
            if not sData then return SunsetJournal.Notifier("La photo a échoué.", true) end
            if #sData > C.PhotoTailleMax then return SunsetJournal.Notifier("Photo trop lourde.", true) end
            SunsetJournal.EnvoyerPhoto(sData)
        end)
    end

    -- molette dans le viseur = zoom (au lieu de changer d'arme)
    hook.Add("PlayerBindPress", "SunsetJournal:Zoom", function(_, sBind, bPressed)
        if not bPressed then return end
        local wep = SunsetJournal.AppareilEnMain()
        if not wep or not wep:GetViseur() then return end
        if sBind == "invprev" then
            wep.fZoomCible = math.min((wep.fZoomCible or 1) * 1.2, C.ZoomMax)
            return true
        elseif sBind == "invnext" then
            wep.fZoomCible = math.max((wep.fZoomCible or 1) / 1.2, 1)
            return true
        end
    end)

    function SWEP:ShouldDrawViewModel()
        return not self:GetViseur()
    end

    function SWEP:PostDrawViewModel(vm)
        local iAtt = vm:LookupAttachment("flash")
        if iAtt and iAtt > 0 then
            local tAtt = vm:GetAttachment(iAtt)
            if tAtt then SunsetJournal.EclairFlash(self, tAtt.Pos) end
        end
    end

    function SWEP:DrawWorldModel()
        local vPos, aAng = SunsetJournal.ModeleEnMain(self, W_POS, W_ANG)
        if vPos then SunsetJournal.EclairFlash(self, LocalToWorld(FLASH_LOCAL, angle_zero, vPos, aAng)) end
    end

    -------------------------------------------------------------------------
    -- HUD
    -------------------------------------------------------------------------
    local FontUI = SunsetJournal.FontUI
    local colBlanc, colOmbre, colVoile = Color(255, 255, 255, 225), Color(0, 0, 0, 160), Color(0, 0, 0, 200)
    local colGrille = Color(255, 255, 255, 38)
    local colRouge = Color(230, 60, 50)

    local function Coin(x, y, dx, dy, l, e)
        surface.DrawRect(dx > 0 and x or x - l, y - (dy > 0 and 0 or e), l, e)
        surface.DrawRect(x - (dx > 0 and 0 or e), dy > 0 and y or y - l, e, l)
    end

    function SWEP:DessinerViseur()
        local sw, sh = ScrW(), ScrH()
        local k = sh / 1080
        -- cadre de la photo (format 16:9)
        local fRatio = C.PhotoLargeur / C.PhotoHauteur
        local fw, fh = sw, sw / fRatio
        if fh > sh then fh, fw = sh, sh * fRatio end
        local fx, fy = (sw - fw) / 2, (sh - fh) / 2
        surface.SetDrawColor(colVoile)
        if fx > 0 then surface.DrawRect(0, 0, fx, sh) surface.DrawRect(fx + fw, 0, sw - fx - fw, sh) end
        if fy > 0 then surface.DrawRect(0, 0, sw, fy) surface.DrawRect(0, fy + fh, sw, sh - fy - fh) end

        -- regle des tiers
        surface.SetDrawColor(colGrille)
        for i = 1, 2 do
            surface.DrawRect(fx + fw * i / 3, fy, 1, fh)
            surface.DrawRect(fx, fy + fh * i / 3, fw, 1)
        end

        -- coins et mise au point
        local m = math.Round(34 * k)
        local l, e = math.Round(46 * k), math.max(math.Round(3 * k), 2)
        surface.SetDrawColor(colBlanc)
        Coin(fx + m, fy + m, 1, 1, l, e)
        Coin(fx + fw - m, fy + m, -1, 1, l, e)
        Coin(fx + m, fy + fh - m, 1, -1, l, e)
        Coin(fx + fw - m, fy + fh - m, -1, -1, l, e)
        local cx, cy = sw / 2, sh / 2
        local fc, lc = math.Round(40 * k), math.Round(14 * k)
        Coin(cx - fc, cy - fc * 0.7, 1, 1, lc, 2)
        Coin(cx + fc, cy - fc * 0.7, -1, 1, lc, 2)
        Coin(cx - fc, cy + fc * 0.7, 1, -1, lc, 2)
        Coin(cx + fc, cy + fc * 0.7, -1, -1, lc, 2)
        surface.DrawRect(cx - 1, cy - 1, 3, 3)

        -- informations
        local fTxt = FontUI(18, true)
        local tx, ty, bx, by = fx + m + 6 * k, fy + m + l + 14 * k, fx + fw - m - 6 * k, fy + fh - m - l - 14 * k
        draw.SimpleTextOutlined("SUNSET EOS", fTxt, tx, ty, colBlanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, colOmbre)
        local tFiltre = C.Filtres[self.iFiltre or 1]
        draw.SimpleTextOutlined("FILTRE : " .. SunsetJournal.Majuscules(tFiltre and tFiltre.nom or "Couleur"), fTxt, bx, ty, colBlanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, colOmbre)
        draw.SimpleTextOutlined("1/125   F5.6   ISO 400", fTxt, tx, by, colBlanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, colOmbre)
        local tPell = SunsetJournal.MaPellicule
        local sPell = tPell and ("[%d]"):format(math.max(C.PhotosMax - #tPell, 0)) or "[?]"
        draw.SimpleTextOutlined(sPell, fTxt, bx, by, (tPell and #tPell >= C.PhotosMax) and colRouge or colBlanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, colOmbre)
        if SunsetJournal.EnvoiEnCours() and (RealTime() % 0.8) < 0.5 then
            draw.SimpleTextOutlined("• ENVOI DE LA PHOTO", fTxt, bx, ty + 30 * k, colRouge, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, colOmbre)
        end

        -- zoom
        local fZoom = self.fZoom or 1
        local zw = math.Round(260 * k)
        local zx, zy = cx - zw / 2, by
        surface.SetDrawColor(colGrille)
        surface.DrawRect(zx, zy, zw, 2)
        surface.SetDrawColor(colBlanc)
        surface.DrawRect(zx + zw * (fZoom - 1) / math.max(C.ZoomMax - 1, 0.01) - 2, zy - 7, 4, 16)
        draw.SimpleTextOutlined(("x%.1f"):format(fZoom), fTxt, cx, zy - 22 * k, colBlanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colOmbre)

        draw.SimpleTextOutlined("Clic gauche : déclencher     Molette : zoom     R : filtre     Clic droit : quitter le viseur",
            FontUI(15), cx, fy + fh - 12 * k, colBlanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, colOmbre)
    end

    -- hors viseur, les commandes sont dans le recapitulatif en haut a gauche (cl_hud.lua)
    function SWEP:DrawHUD()
        if self:GetViseur() then self:DessinerViseur() end
    end

    function SWEP:HUDShouldDraw(sName)
        if sName == "CHudWeaponSelection" then return true end
        if self:GetViseur() and (sName == "CHudCrosshair" or sName == "CHudHealth" or sName == "CHudBattery") then return false end
        return true
    end

    local matIcone = Material("entities/sunseteasy_appareil_photo.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if matIcone:IsError() then return end
        local iSize = math.min(w, h) * 0.9
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(matIcone)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

