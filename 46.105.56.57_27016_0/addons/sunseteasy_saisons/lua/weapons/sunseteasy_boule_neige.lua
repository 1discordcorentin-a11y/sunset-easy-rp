-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/weapons/sunseteasy_boule_neige.lua
--[[
    SunsetEasyRP - Saisons
    SWEP : boules de neige (sans degats)

    Personne ne l'a au depart : touche E en regardant l'herbe ou la neige, une boule arrive dans la
    main (sv_hiver.lua). La derniere lancee, le joueur reprend son arme d'avant.
    - Clic gauche : lancer une boule
    - Clic droit (les pieds sur la neige) : ramasser une boule
    - R (les pieds sur la neige) : commencer une grosse boule a pousser pour faire un bonhomme

    Premiere personne : modele de vue c_grenade de HL2 (les mains du joueur), la grenade est
    masquee et la boule dessinee a sa place (comme le cocktail Molotov).
]]--

AddCSLuaFile()

local MODEL = "models/sunseteasy_saisons/boule_neige.mdl"

SWEP.PrintName    = "Boule de neige"
SWEP.Author       = "SunsetEasyRP"
SWEP.Instructions = "Clic gauche : lancer\nClic droit : ramasser de la neige\nR : commencer une grosse boule"
SWEP.Category     = "SunsetEasyRP - Saisons"
SWEP.Spawnable    = false
SWEP.AdminOnly    = true

SWEP.Slot    = 4
SWEP.SlotPos = 7

SWEP.ViewModel     = "models/weapons/c_grenade.mdl"
SWEP.WorldModel    = MODEL
SWEP.ViewModelFOV  = 54
SWEP.UseHands      = true
SWEP.HoldType      = "grenade"
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true
SWEP.BounceWeaponIcon = false
SWEP.DrawWeaponInfoBox = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Boules")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.4)
    return true
end

function SWEP:Holster()
    if CLIENT then self:ResetViewModel() end
    return true
end

local function SurNeige(pOwner)
    local v = pOwner:GetPos()
    local tr = util.TraceLine({ start = v + Vector(0, 0, 8), endpos = v - Vector(0, 0, 24), filter = pOwner, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and SunsetSaisons:SurNeige(tr)
end

function SWEP:PrimaryAttack()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) or self:GetBoules() <= 0 then return end
    local B = SunsetSaisons.Config.Hiver.Boule
    self:SetNextPrimaryFire(CurTime() + B.Delai)
    self:SendWeaponAnim(ACT_VM_THROW)
    pOwner:SetAnimation(PLAYER_ATTACK1)
    if CLIENT then return end
    self:SetBoules(self:GetBoules() - 1)
    if self:GetBoules() <= 0 then
        timer.Simple(0.5, function()
            if IsValid(self) and IsValid(pOwner) and self:GetBoules() <= 0 then SunsetSaisons:RangerBoule(pOwner) end
        end)
    end
    local ent = ents.Create("sunseteasy_boule_projectile")
    if IsValid(ent) then
        local vDir = pOwner:GetAimVector()
        ent:SetPos(pOwner:GetShootPos() + vDir * 18)
        ent:SetOwner(pOwner)
        ent:Spawn()
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then phys:SetVelocity(vDir * B.Vitesse + Vector(0, 0, 90)) end
    end
    timer.Simple(0.45, function()
        if IsValid(self) and IsValid(self:GetOwner()) and self:GetOwner():GetActiveWeapon() == self then
            self:SendWeaponAnim(ACT_VM_DRAW)
        end
    end)
end

function SWEP:SecondaryAttack()
    local pOwner = self:GetOwner()
    local B = SunsetSaisons.Config.Hiver.Boule
    self:SetNextSecondaryFire(CurTime() + B.Ramasse)
    if CLIENT or not IsValid(pOwner) or self:GetBoules() >= B.Max then return end
    if not SurNeige(pOwner) then return end
    self:SetBoules(self:GetBoules() + 1)
    pOwner:EmitSound(SunsetSaisons.Config.Hiver.Sons.Pas[1], 60, 120, 0.5)
end

function SWEP:Reload()
    if CLIENT then return end
    local pOwner = self:GetOwner()
    if (self.fProchaineGrosse or 0) > CurTime() or not IsValid(pOwner) then return end
    self.fProchaineGrosse = CurTime() + 2
    if not SurNeige(pOwner) then
        if DarkRP and DarkRP.notify then DarkRP.notify(pOwner, 1, 3, "Il faut être sur la neige.") end
        return
    end
    SunsetSaisons:CommencerBoule(pOwner)
end

if CLIENT then
    local BONE = "ValveBiped.Grenade_body"
    local CLASSE = "sunseteasy_boule_neige"
    local eBoule
    -- Le modele de vue est partage par toutes les armes : l'os de la grenade reduit garde son
    -- numero quand on reprend une autre arme, et ecrase un os de celle-ci (arme blanche, pieces
    -- detachees). On retient donc l'os reduit pour le remettre a sa taille des qu'on change d'arme,
    -- meme quand le serveur retire la boule sans que Holster tourne cote client.
    -- Le numero est garde sur le modele de vue lui-meme : il survit a un lua refresh de ce fichier.
    local function RemettreOs(vm)
        if IsValid(vm) and vm.iSunsetBouleOs then
            vm:ManipulateBoneScale(vm.iSunsetBouleOs, Vector(1, 1, 1))
            vm.iSunsetBouleOs = nil
        end
    end

    local function RemettreTout()
        local pLocal = LocalPlayer()
        if not IsValid(pLocal) then return end
        for i = 0, 2 do RemettreOs(pLocal:GetViewModel(i)) end
    end

    function SWEP:ResetViewModel()
        RemettreTout()
    end

    function SWEP:OnRemove()
        RemettreTout()
    end

    hook.Add("PreDrawViewModel", "SunsetSaisons:BouleOs", function(vm, pPlayer, wArme)
        if vm.iSunsetBouleOs and (not IsValid(wArme) or wArme:GetClass() ~= CLASSE) then RemettreOs(vm) end
    end)

    function SWEP:ViewModelDrawn(vm)
        local iBone = vm:LookupBone(BONE)
        if not iBone then return end
        vm:ManipulateBoneScale(iBone, Vector(0.01, 0.01, 0.01))
        vm.iSunsetBouleOs = iBone
        if self:GetBoules() <= 0 then return end
        if not IsValid(eBoule) then
            eBoule = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
            if not IsValid(eBoule) then return end
            eBoule:SetNoDraw(true)
        end
        local m = vm:GetBoneMatrix(iBone)
        if not m then return end
        eBoule:SetPos(m:GetTranslation())
        eBoule:SetupBones()
        eBoule:DrawModel()
    end

    -- -----------------------------------------------------------------------
    -- Panneau des touches en bas a droite
    -- -----------------------------------------------------------------------
    surface.CreateFont("SunsetSaisons.BouleTitre", { font = "Roboto", size = 21, weight = 800, extended = true })
    surface.CreateFont("SunsetSaisons.BouleTouche", { font = "Roboto", size = 15, weight = 800, extended = true })
    surface.CreateFont("SunsetSaisons.BouleTexte", { font = "Roboto", size = 17, weight = 600, extended = true })

    local NOMS = { MOUSE1 = "Clic gauche", MOUSE2 = "Clic droit", MOUSE3 = "Clic molette" }
    local COUL_FOND = Color(14, 26, 40, 215)
    local COUL_BORD = Color(170, 220, 255)
    local COUL_TOUCHE = Color(235, 245, 255)
    local COUL_TOUCHE_OFF = Color(110, 120, 130)
    local COUL_TEXTE = Color(255, 255, 255)
    local COUL_OFF = Color(160, 170, 180, 200)
    local COUL_PLEIN = Color(235, 248, 255)
    local COUL_VIDE = Color(255, 255, 255, 35)

    local function Touche(sBind, sDefaut)
        local s = input.LookupBinding(sBind)
        if not s then return sDefaut end
        s = string.upper(s)
        return NOMS[s] or s
    end

    -- une ligne : touche dans un cadre, puis ce qu'elle fait (grisee si impossible pour l'instant)
    local function Ligne(x, y, sTouche, sTexte, bActif)
        surface.SetFont("SunsetSaisons.BouleTouche")
        local w = math.max(surface.GetTextSize(sTouche) + 14, 26)
        draw.RoundedBox(5, x, y, w, 22, bActif and COUL_TOUCHE or COUL_TOUCHE_OFF)
        draw.SimpleText(sTouche, "SunsetSaisons.BouleTouche", x + w / 2, y + 11, Color(20, 30, 45), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sTexte, "SunsetSaisons.BouleTexte", x + w + 10, y + 11, bActif and COUL_TEXTE or COUL_OFF, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    function SWEP:DrawHUD()
        local pOwner = self:GetOwner()
        if not IsValid(pOwner) then return end
        local iMax = SunsetSaisons.Config.Hiver.Boule.Max
        local iBoules = self:GetBoules()
        local bNeige = SurNeige(pOwner)

        local W, H = 330, 122
        local X, Y = ScrW() - W - 24, ScrH() - H - 24
        draw.RoundedBox(12, X - 2, Y - 2, W + 4, H + 4, COUL_BORD)
        draw.RoundedBox(10, X, Y, W, H, COUL_FOND)

        -- titre et boules en main
        draw.SimpleText("Boules de neige", "SunsetSaisons.BouleTitre", X + 12, Y + 16, COUL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local fPas = 13
        local x0 = X + W - 12 - iMax * fPas
        for i = 1, iMax do
            draw.RoundedBox(5, x0 + (i - 1) * fPas, Y + 11, 10, 10, i <= iBoules and COUL_PLEIN or COUL_VIDE)
        end

        local sRamasser = "Ramasser de la neige"
        if iBoules >= iMax then sRamasser = "Ramasser (mains pleines)"
        elseif not bNeige then sRamasser = "Ramasser (va sur la neige)" end
        local sGrosse = bNeige and "Commencer un bonhomme de neige" or "Bonhomme (va sur la neige)"

        Ligne(X + 12, Y + 36, Touche("+attack", "Clic gauche"), "Lancer une boule", iBoules > 0)
        Ligne(X + 12, Y + 64, Touche("+attack2", "Clic droit"), sRamasser, bNeige and iBoules < iMax)
        Ligne(X + 12, Y + 92, Touche("+reload", "R"), sGrosse, bNeige)
    end
end

