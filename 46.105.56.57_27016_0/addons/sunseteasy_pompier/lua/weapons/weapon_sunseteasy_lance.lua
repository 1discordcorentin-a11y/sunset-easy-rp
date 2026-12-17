-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/weapons/weapon_sunseteasy_lance.lua
--[[
    SunsetEasyRP - Pompiers
    SWEP : lance a incendie (LDV a poignee pistolet, raccord Guillemin DN45)

    - Clic gauche maintenu : arroser en jet diffuse (la manette s'ouvre)
    - La lance ne s'ouvre que si un foyer est a moins de Config.NozzleFireRange

    Premiere personne : modele de vue c_smg1 de HL2 (les mains du joueur), dont
    l'arme est masquee ; la lance est dessinee a sa place, calee sur la poignee.
    Troisieme personne : le modele possede l'os ValveBiped.Bip01_R_Hand, il se
    fixe donc tout seul dans la main droite, comme les armes de HL2.

    Le serveur calcule la trajectoire du jet toutes les Config.NozzleTick
    secondes (plus lentement s'il n'y a aucun foyer) et eteint ce qu'elle
    traverse. Aucun message reseau par jet : les autres joueurs dessinent le
    jet a partir de l'etat Spraying de l'arme.
]]--

AddCSLuaFile()

local C = SunsetPompier.Config

SWEP.PrintName    = "Lance à incendie"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : arroser (uniquement près d'un feu)"
SWEP.Category     = "SunsetEasyRP - Pompiers"
SWEP.Spawnable    = true
SWEP.AdminOnly    = false

SWEP.Slot    = 2
SWEP.SlotPos = 1

SWEP.ViewModel     = "models/weapons/c_smg1.mdl"
SWEP.WorldModel    = SunsetPompier.LANCE_MODEL
SWEP.ViewModelFOV  = 54
SWEP.UseHands      = true
SWEP.HoldType      = "smg"
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true
SWEP.BounceWeaponIcon = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = true
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.IsSunsetLance = true

local BAIL_OPEN = 62   -- degres d'ouverture de la manette

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Spraying")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if CLIENT then SunsetPompier.Lances[self] = true end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    self:SetSpraying(false)
    return true
end

function SWEP:Holster()
    self:SetSpraying(false)
    if CLIENT then self:ResetViewModel() end
    return true
end

function SWEP:OnRemove()
    if CLIENT then
        SunsetPompier.Lances[self] = nil
        SunsetPompier:StopLanceEffects(self)
        self:ResetViewModel()
        if IsValid(self.cViewLance) then self.cViewLance:Remove() end
    end
end

function SWEP:OwnerChanged()
    self:SetSpraying(false)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.1)   -- le jet est gere dans Think
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    local bWant = pOwner:KeyDown(IN_ATTACK) and pOwner:WaterLevel() < 3
    if bWant then
        -- la lance reste fermee loin de tout foyer (verifie 4 fois par seconde)
        local fNow = CurTime()
        if fNow >= (self.fNextFireCheck or 0) then
            self.fNextFireCheck = fNow + 0.25
            self.bFireNear = SunsetPompier:HasFireNear(pOwner:GetPos(), C.NozzleFireRange)
        end
        bWant = self.bFireNear == true
    end
    if bWant ~= self:GetSpraying() then
        self:SetSpraying(bWant)
        if IsFirstTimePredicted() then
            self:EmitSound(bWant and "buttons/lever7.wav" or "buttons/lever8.wav", 55, bWant and 120 or 110, 0.35)
        end
    end

    if SERVER and bWant then self:ServerWater(pOwner) end
end

if SERVER then

    function SWEP:ServerWater(pOwner)
        local fNow = CurTime()
        if fNow < (self.fNextWater or 0) then return end

        local iFires = SunsetPompier:GetFireCount()
        -- sans aucun foyer, seules les entites en feu comptent : on calcule moins souvent
        self.fNextWater = fNow + (iFires > 0 and C.NozzleTick or 0.3)
        if iFires == 0 and not C.ExtinguishEntities then return end

        local vOrigin, vDir = SunsetPompier:StreamStart(pOwner)
        self.tPath = self.tPath or {}
        local n, bHit, _, eHit = SunsetPompier:WaterPath(vOrigin, vDir, pOwner, self.tPath)

        if iFires > 0 then
            SunsetPompier:ApplyWater(self.tPath, n, bHit, pOwner)
        end

        if bHit and C.ExtinguishEntities then
            if IsValid(eHit) and eHit:IsOnFire() then eHit:Extinguish() end
            if fNow >= (self.fNextExtinguish or 0) then
                self.fNextExtinguish = fNow + 0.3
                for _, ent in ipairs(ents.FindInSphere(self.tPath[n], C.Jet.impact)) do
                    if ent:IsOnFire() then ent:Extinguish() end
                end
            end
        end
    end

end

if CLIENT then

    -- Manette : s'ouvre quand on arrose (anime localement, sur le modele de vue
    -- comme sur le modele du monde)
    function SWEP:AnimateBail(ent)
        if not IsValid(ent) then return end
        local iBone = ent.iSunsetBail
        if iBone == nil then
            iBone = ent:LookupBone("lance_manette") or -1
            ent.iSunsetBail = iBone
        end
        if iBone < 0 then return end

        local fTarget = self:GetSpraying() and 1 or 0
        local fOpen = ent.fSunsetBail or 0
        if fOpen ~= fTarget then
            fOpen = math.Approach(fOpen, fTarget, FrameTime() * 7)
            ent.fSunsetBail = fOpen
            ent:ManipulateBoneAngles(iBone, Angle(fOpen * BAIL_OPEN, 0, 0))
        end
    end

    function SWEP:ResetViewModel()
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) or pOwner ~= LocalPlayer() then return end
        local vm = pOwner:GetViewModel()
        if IsValid(vm) and vm.SunsetPompierBone then
            vm:ManipulateBoneScale(vm.SunsetPompierBone, Vector(1, 1, 1))
            vm.SunsetPompierBone = nil
        end
    end

    local vHide = Vector(0.01, 0.01, 0.01)

    -- Le SMG du modele de vue est ecrase sur son os racine : seules les mains restent
    function SWEP:PreDrawViewModel(vm)
        local iBone = vm.SunsetPompierBone
        if not iBone then
            iBone = vm:LookupBone("ValveBiped.base")
            if not iBone then return end
            vm.SunsetPompierBone = iBone
        end
        if vm:GetManipulateBoneScale(iBone) ~= vHide then
            vm:ManipulateBoneScale(iBone, vHide)
        end
    end

    function SWEP:PostDrawViewModel(vm)
        local iBone = vm.SunsetPompierBone
        if not iBone then return end
        local m = vm:GetBoneMatrix(iBone)
        if not m then return end

        local cLance = self.cViewLance
        if not IsValid(cLance) then
            cLance = ClientsideModel(self.WorldModel, RENDERGROUP_VIEWMODEL)
            if not IsValid(cLance) then return end
            cLance:SetNoDraw(true)
            self.cViewLance = cLance
        end

        -- os ecrase : on reconstruit un angle propre depuis ses axes
        local vF, vU = m:GetForward(), m:GetUp()
        vF:Normalize()
        vU:Normalize()
        local vPos, aAng = LocalToWorld(SunsetPompier.VMPos, SunsetPompier.VMAng, m:GetTranslation(), vF:AngleEx(vU))

        cLance:SetPos(vPos)
        cLance:SetAngles(aAng)
        self:AnimateBail(cLance)
        cLance:SetupBones()
        cLance:DrawModel()

        SunsetPompier:StoreViewModelMuzzle(self, cLance:LocalToWorld(SunsetPompier.MUZZLE_LOCAL))
        SunsetPompier:DrawHoseViewModel(cLance)
    end

    function SWEP:DrawWorldModel(iFlags)
        self:AnimateBail(self)
        self:DrawModel(iFlags)
    end

    -- Sous le reticule : rappel quand aucun foyer n'est assez proche pour ouvrir la lance
    local colText, colShadow = Color(255, 255, 255), Color(0, 0, 0)
    function SWEP:DrawHUD()
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) then return end
        local fNow = CurTime()
        if fNow >= (self.fNextHudCheck or 0) then
            self.fNextHudCheck = fNow + 0.25
            self.bHudFireNear = SunsetPompier:HasFireNear(pOwner:GetPos(), C.NozzleFireRange)
        end
        if self.bHudFireNear then return end

        local bPress = pOwner:KeyDown(IN_ATTACK)
        local a = bPress and 255 or 110
        colText.r, colText.g, colText.b = 255, bPress and 150 or 255, bPress and 110 or 255
        colText.a, colShadow.a = a, a * 0.6
        draw.SimpleTextOutlined("Aucun feu à proximité : lance fermée", "SunsetPompier.HUD", ScrW() / 2, ScrH() / 2 + 34,
            colText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colShadow)
    end

    local mIcon = Material("entities/weapon_sunseteasy_lance.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if mIcon:IsError() then return end
        local iSize = math.min(w, h) * 0.9
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

end

