-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/weapons/weapon_sunseteasy_molotov.lua
--[[
    SunsetEasyRP - Pompiers
    SWEP : cocktail Molotov

    - Maintenir clic gauche : allumer le chiffon (bras arme)
    - Relacher : lancer. La bouteille se brise a l'impact et declenche un
      incendie (foyer principal + essence repandue autour), que les pompiers
      recoivent en alerte.

    Munition "sunseteasy_molotov" : plusieurs cocktails s'empilent, l'arme
    disparait apres le dernier lancer.

    Premiere personne : modele de vue c_grenade de HL2 (les mains du joueur),
    la grenade est masquee et la bouteille dessinee a sa place.

    Sert de base a weapon_sunseteasy_pyromane (HasBottle, TakeBottle, KeepWhenEmpty) :
    meme cocktail, mais un delai a la place des munitions.
]]--

AddCSLuaFile()

local C = SunsetPompier.Config
local M = C.Molotov

local MODEL = "models/props_junk/garbage_glassbottle003a.mdl"
local AMMO = "sunseteasy_molotov"
local TIP = Vector(0, 0, 8.4)            -- haut du goulot (repere de la bouteille)

local STATE_IDLE, STATE_LIT, STATE_THROWING, STATE_THROWN = 0, 1, 2, 3

SWEP.PrintName    = "Cocktail Molotov"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Maintenir clic gauche : allumer\nRelâcher : lancer"
SWEP.Category     = "SunsetEasyRP - Pompiers"
SWEP.Spawnable    = true
SWEP.AdminOnly    = true

SWEP.Slot    = 4
SWEP.SlotPos = 6

SWEP.ViewModel     = "models/weapons/c_grenade.mdl"
SWEP.WorldModel    = MODEL
SWEP.ViewModelFOV  = 54
SWEP.UseHands      = true
SWEP.HoldType      = "grenade"
SWEP.DrawAmmo      = true
SWEP.DrawCrosshair = true
SWEP.BounceWeaponIcon = false
SWEP.RenderGroup   = RENDERGROUP_BOTH

SWEP.SunsetMolotov = true     -- repere de ce SWEP et de ses derives (modele de vue c_grenade)
SWEP.KeepWhenEmpty = false    -- plus de bouteille apres un lancer : l'arme disparait

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = AMMO

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "State")
    self:NetworkVar("Float", 0, "StateTime")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SetState(STATE_IDLE)
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.5)
    return true
end

function SWEP:Holster()
    -- bras deja lance : on ne range pas la bouteille en plein geste
    if self:GetState() == STATE_THROWING then return false end
    if self:GetState() == STATE_LIT then self:SetState(STATE_IDLE) end
    if CLIENT then self:ResetViewModel() end
    return true
end

function SWEP:OnDrop()
    self:SetState(STATE_IDLE)
end

function SWEP:HasBottle()
    local pOwner = self:GetOwner()
    return IsValid(pOwner) and pOwner:GetAmmoCount(AMMO) > 0
end

function SWEP:PrimaryAttack()
    if self:GetState() ~= STATE_IDLE or not self:HasBottle() then return end
    self:SetState(STATE_LIT)
    self:SetStateTime(CurTime() + 0.45)   -- temps minimum avant de pouvoir lancer
    self:SendWeaponAnim(ACT_VM_PULLBACK_HIGH)
    if IsFirstTimePredicted() then self:EmitSound("ambient/fire/ignite.wav", 65, 125, 0.7) end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end
    local iState, fNow = self:GetState(), CurTime()

    if iState == STATE_LIT then
        if not pOwner:KeyDown(IN_ATTACK) and fNow >= self:GetStateTime() then
            self:SetState(STATE_THROWING)
            self:SetStateTime(fNow + 0.12)
            self:SendWeaponAnim(ACT_VM_THROW)
            pOwner:SetAnimation(PLAYER_ATTACK1)
        end
    elseif iState == STATE_THROWING then
        if fNow >= self:GetStateTime() then
            self:SetState(STATE_THROWN)
            self:SetStateTime(fNow + 0.55)
            if SERVER then self:Throw(pOwner) end
        end
    elseif iState == STATE_THROWN then
        if fNow >= self:GetStateTime() then
            if self:HasBottle() or self.KeepWhenEmpty then
                self:SetState(STATE_IDLE)
                self:SendWeaponAnim(ACT_VM_DRAW)
                self:SetNextPrimaryFire(fNow + 0.5)
            elseif SERVER then
                pOwner:StripWeapon(self:GetClass())
            end
        end
    end
end

if SERVER then

    -- Retire la bouteille lancee ; false = plus rien a lancer
    function SWEP:TakeBottle(pOwner)
        if pOwner:GetAmmoCount(AMMO) <= 0 then return false end
        pOwner:RemoveAmmo(1, AMMO)
        return true
    end

    function SWEP:Throw(pOwner)
        if not self:TakeBottle(pOwner) then return end

        local aEye = pOwner:EyeAngles()
        local vEye = pOwner:GetShootPos()
        -- depart devant l'epaule droite, sans traverser un mur tout proche
        local tr = util.TraceHull({
            start = vEye,
            endpos = vEye + aEye:Forward() * 18 + aEye:Right() * 7 - aEye:Up() * 5,
            mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3),
            filter = pOwner, mask = MASK_SOLID,
        })

        local ent = ents.Create("sunseteasy_molotov")
        if not IsValid(ent) then return end
        ent:SetPos(tr.HitPos)
        ent:SetAngles(aEye)
        ent:SetOwner(pOwner)            -- ne heurte pas le lanceur
        ent.pThrower = pOwner
        ent:Spawn()
        if ent.CPPISetOwner then ent:CPPISetOwner(pOwner) end

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetVelocity(aEye:Forward() * M.ThrowForce + aEye:Up() * 160 + pOwner:GetVelocity())
            phys:AddAngleVelocity(Vector(math.Rand(-200, 200), 700, 0))
        end
    end

end

if CLIENT then

    local MAT_FLAME = {}
    for i = 1, 5 do MAT_FLAME[i] = Material("particles/flamelet" .. i) end
    local colFlame = Color(255, 230, 200, 255)

    -- Flamme du chiffon : quelques sprites qui vacillent (dessines dans le repere
    -- courant : fonctionne aussi pendant le rendu du modele de vue)
    function SunsetPompier.DrawRagFlame(vTip, fScale)
        local fNow = CurTime()
        for i = 1, 3 do
            local fFlick = 0.75 + 0.25 * math.sin(fNow * (17 + i * 5) + i * 2)
            render.SetMaterial(MAT_FLAME[(math.floor(fNow * 12) + i) % 5 + 1])
            local fW, fH = (2.6 - i * 0.5) * fScale * fFlick, (4.2 - i * 0.7) * fScale * fFlick
            render.DrawSprite(Vector(vTip.x, vTip.y, vTip.z + fH * 0.45 + i * 0.4 * fScale), fW, fH, colFlame)
        end
    end

    function SWEP:ResetViewModel()
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) or pOwner ~= LocalPlayer() then return end
        local vm = pOwner:GetViewModel()
        if IsValid(vm) and vm.SunsetMolotovBone then
            vm:ManipulateBoneScale(vm.SunsetMolotovBone, Vector(1, 1, 1))
            vm.SunsetMolotovBone = nil
        end
    end

    function SWEP:OnRemove()
        self:ResetViewModel()
        if IsValid(self.cViewBottle) then self.cViewBottle:Remove() end
        if self.emitter then self.emitter:Finish() self.emitter = nil end
    end

    local vHide = Vector(0.01, 0.01, 0.01)

    -- La grenade (et sa goupille, enfant du meme os) est ecrasee sur son os
    function SWEP:PreDrawViewModel(vm)
        local iBone = vm.SunsetMolotovBone
        if not iBone then
            iBone = vm:LookupBone("ValveBiped.Grenade_body")
            if not iBone then return end
            vm.SunsetMolotovBone = iBone
        end
        if vm:GetManipulateBoneScale(iBone) ~= vHide then
            vm:ManipulateBoneScale(iBone, vHide)
        end
    end

    -- Bouteille a la place de la grenade : goulot vers le haut du poing
    local VM_POS, VM_ANG = Vector(0.1, 0.14, -3.65), Angle(0, 0, 180)

    function SWEP:PostDrawViewModel(vm)
        local iState = self:GetState()
        if iState == STATE_THROWN then return end
        local iBone = vm.SunsetMolotovBone
        if not iBone then return end
        local m = vm:GetBoneMatrix(iBone)
        if not m then return end

        local cBottle = self.cViewBottle
        if not IsValid(cBottle) then
            cBottle = ClientsideModel(MODEL, RENDERGROUP_VIEWMODEL)
            if not IsValid(cBottle) then return end
            cBottle:SetNoDraw(true)
            self.cViewBottle = cBottle
        end

        -- os ecrase : angle reconstruit depuis ses axes normalises
        local vF, vU = m:GetForward(), m:GetUp()
        vF:Normalize()
        vU:Normalize()
        local vPos, aAng = LocalToWorld(VM_POS, VM_ANG, m:GetTranslation(), vF:AngleEx(vU))
        cBottle:SetPos(vPos)
        cBottle:SetAngles(aAng)
        cBottle:SetupBones()
        cBottle:DrawModel()

        if iState ~= STATE_IDLE then SunsetPompier.DrawRagFlame(cBottle:LocalToWorld(TIP), 1) end
    end

    -- Troisieme personne : bouteille dans la main droite
    local WM_POS, WM_ANG = Vector(3.5, -2.3, -3), Angle(0, 0, 180)

    function SWEP:DrawWorldModel(iFlags)
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) then
            self:DrawModel(iFlags)
            return
        end
        if self:GetState() == STATE_THROWN then return end

        local iBone = pOwner:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = iBone and pOwner:GetBoneMatrix(iBone)
        if not m then return end
        local vPos, aAng = LocalToWorld(WM_POS, WM_ANG, m:GetTranslation(), m:GetAngles())
        self:SetRenderOrigin(vPos)
        self:SetRenderAngles(aAng)
        self:SetupBones()
        self:DrawModel(iFlags)
        self:SetRenderOrigin()
        self:SetRenderAngles()
        self.vWorldTip = LocalToWorld(TIP, angle_zero, vPos, aAng)
        self.iWorldTipFrame = FrameNumber()
    end

    -- la flamme se dessine avec les objets translucides (apres le decor)
    function SWEP:DrawWorldModelTranslucent()
        if self:GetState() == STATE_IDLE or self:GetState() == STATE_THROWN then return end
        if self.iWorldTipFrame ~= FrameNumber() then return end
        SunsetPompier.DrawRagFlame(self.vWorldTip, 1.4)
    end

    local mIcon = Material("entities/weapon_sunseteasy_molotov.png", "smooth")
    function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
        if mIcon:IsError() then return end
        local iSize = math.min(w, h) * 0.9
        surface.SetDrawColor(255, 255, 255, iAlpha)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRect(x + (w - iSize) / 2, y + (h - iSize) / 2, iSize, iSize)
    end

    -- Filet de securite : une autre arme au modele c_grenade (grenade HL2) retrouve sa grenade
    local vOne = Vector(1, 1, 1)
    hook.Add("PreDrawViewModel", "SunsetPompier:ResetMolotovVM", function(vm, _, wep)
        if vm.SunsetMolotovBone and not (IsValid(wep) and wep.SunsetMolotov) then
            vm:ManipulateBoneScale(vm.SunsetMolotovBone, vOne)
            vm.SunsetMolotovBone = nil
        end
    end)

end

