-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/weapons/weapon_sunseteasy_kitreparation.lua
--[[
    SunsetEasyRP - Kit de reparation
    La caisse a outils tenue en main

    Viser SON vehicule (proprietaire ou cles DarkRP), vide, a portee de main, et
    maintenir clic gauche C.DureeReparation secondes : reparation complete (SVMod,
    flammes eteintes). Le serveur decide de tout (Think), le client affiche la
    progression (NetworkVar Debut). Le kit disparait apres C.Utilisations reparations.

      - vue subjective : viewmodel c_medkit de GMod, la trousse est ecrasee sur son
        os (medkit_bone) et la caisse est dessinee a sa place, tenue a deux mains ;
      - troisieme personne : la caisse pend dans la main droite par sa poignee
        (holdtype "normal"), cf. DrawWorldModel ;
      - au sol (spawnmenu) : le modele de la caisse. Il ne se lache pas (/drop,
        ItemStore : voir sv_kitreparation.lua).
    Calage calcule hors jeu (_sources/sunseteasy_kitreparation/apercus.py) ; recalage
    en jeu sans upload : kitrepa_vm / kitrepa_main "x y z pitch yaw roll".
]]--

AddCSLuaFile()

SWEP.PrintName = "Kit de réparation"
SWEP.Author = "SunsetEasyRP"
SWEP.Category = "SunsetEasyRP"
SWEP.Instructions = "Visez votre véhicule et maintenez clic gauche pour le réparer."
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.HoldType = "normal"
SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = "models/sunseteasy_kitreparation/caisse_outils.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.SunsetKitRepa = true

local SONS = {
    "weapons/crowbar/crowbar_impact1.wav",
    "weapons/crowbar/crowbar_impact2.wav",
    "physics/metal/metal_solid_impact_soft1.wav",
    "physics/metal/metal_solid_impact_soft2.wav",
    "physics/metal/metal_solid_impact_soft3.wav",
    "weapons/357/357_spin1.wav",
}
local SON_FIN = "vehicles/Crane/crane_magnet_release.wav"

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")          -- CurTime() du debut de la reparation, 0 = au repos
    self:NetworkVar("Entity", 0, "Vehicule")
    self:NetworkVar("Int", 0, "Utilisations")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then
        local C = SunsetKitRepa and SunsetKitRepa.Config
        self:SetUtilisations(C and C.Utilisations or 1)
    end
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self.fRetourRepos = nil
    if SERVER then self:Arreter() end
    return true
end

function SWEP:Holster()
    self.fRetourRepos = nil
    if SERVER then self:Arreter() end
    if CLIENT then self:RemettreVM() end
    return true
end

function SWEP:OnRemove()
    if CLIENT then
        self:RemettreVM()
        if IsValid(self.cCaisseVM) then self.cCaisseVM:Remove() end
    end
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

-- ---------------------------------------------------------------------------
-- Serveur : la reparation
-- ---------------------------------------------------------------------------
if SERVER then
    local function Notif(p, iType, s)
        if IsValid(p) and DarkRP and DarkRP.notify then DarkRP.notify(p, iType, 4, s) end
    end

    function SWEP:Arreter(sRaison)
        if self:GetDebut() == 0 then return end
        self:SetDebut(0)
        self:SetVehicule(NULL)
        if sRaison then Notif(self:GetOwner(), 1, sRaison) end
    end

    function SWEP:Terminer(p, veh)
        local K = SunsetKitRepa
        self:SetDebut(0)
        self:SetVehicule(NULL)
        self.bMessage = true -- s'il garde le clic, pas de "deja en parfait etat" juste apres

        K:Reparer(veh)
        veh:EmitSound(SON_FIN, 75, 100, 1, CHAN_AUTO)
        hook.Run("SunsetKitRepa:Repare", p, veh)

        local n = self:GetUtilisations() - 1
        if n > 0 then
            self:SetUtilisations(n)
            Notif(p, 0, ("Véhicule réparé ! Il reste %d utilisation%s à votre kit."):format(n, n > 1 and "s" or ""))
            return
        end
        Notif(p, 0, "Véhicule réparé ! Votre kit de réparation est vide.")
        local sClasse = self:GetClass()
        timer.Simple(0, function()
            if IsValid(p) then p:StripWeapon(sClasse) end
        end)
    end

    function SWEP:Think()
        -- fin du geste du medkit (comme weapon_medkit de GMod : il ne revient pas seul au repos)
        if self.fRetourRepos and CurTime() >= self.fRetourRepos then
            self.fRetourRepos = nil
            self:SendWeaponAnim(ACT_VM_IDLE)
        end

        local p = self:GetOwner()
        if not IsValid(p) or not p:Alive() or p:GetActiveWeapon() ~= self then return end
        local K = SunsetKitRepa
        local C = K and K.Config
        if not C then return end

        local fDebut = self:GetDebut()
        if fDebut == 0 then
            if not p:KeyDown(IN_ATTACK) then
                self.bMessage = false
                return
            end
            if self.bMessage then return end -- un seul message par appui

            local veh, sErr = K:Cible(p)
            local bOk = false
            if veh then bOk, sErr = K:PeutReparer(p, veh) end
            if not bOk then
                self.bMessage = true
                Notif(p, 1, sErr)
                return
            end
            self:SetVehicule(veh)
            self:SetDebut(CurTime())
            self.fProchainSon = 0
            self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
            self.fRetourRepos = CurTime() + 1.7 -- anim_fire du c_medkit : 51 images
            return
        end

        -- reparation en cours : clic maintenu, meme vehicule vise, toujours reparable
        local veh = self:GetVehicule()
        if not IsValid(veh) then return self:Arreter() end
        if not p:KeyDown(IN_ATTACK) then return self:Arreter("Réparation interrompue.") end
        if K:Cible(p) ~= veh then return self:Arreter("Réparation interrompue : gardez votre véhicule en visée.") end
        local bOk, sErr = K:PeutReparer(p, veh)
        if not bOk then
            self.bMessage = true
            return self:Arreter(sErr)
        end

        local t = CurTime()
        if t >= (self.fProchainSon or 0) then
            self.fProchainSon = t + math.Rand(0.8, 1.3)
            p:EmitSound(SONS[math.random(#SONS)], 65, math.random(92, 110), 0.6, CHAN_AUTO)
        end
        if t - fDebut >= C.DureeReparation then
            self:Terminer(p, veh)
        end
    end

    return
end

-- ---------------------------------------------------------------------------
-- Client : caisse en main, HUD
-- ---------------------------------------------------------------------------
local MODELE = "models/sunseteasy_kitreparation/caisse_outils.mdl"
-- valeurs donnees par _sources/sunseteasy_kitreparation/apercus.py
local VM_POS, VM_ANG = Vector(-0.700, -2.792, 0.000), Angle(-90.00, -90.00, 0.00)
local VM_ECHELLE = Vector(0.32, 0.43, 0.43)
local WM_POS, WM_ANG = Vector(17.467, 0.658, 2.231), Angle(-15.40, 99.31, -100.67)

local cvVM = CreateClientConVar("kitrepa_vm", "", true, false,
    "Kit de reparation en vue subjective : x y z pitch yaw roll (repere de l'os de la trousse, vide = reglage d'origine)")
local cvMain = CreateClientConVar("kitrepa_main", "", true, false,
    "Kit de reparation dans la main (3e personne) : x y z pitch yaw roll (repere de la main, vide = reglage d'origine)")

local function Reglage(cv, vDef, aDef)
    local s = string.Trim(cv:GetString())
    if s == "" then return vDef, aDef end
    local t = string.Explode(" ", s)
    local n = {}
    for i = 1, 6 do n[i] = tonumber(t[i]) end
    if not n[6] then return vDef, aDef end
    return Vector(n[1], n[2], n[3]), Angle(n[4], n[5], n[6])
end

local mEchelle = Matrix()
mEchelle:Scale(VM_ECHELLE)
local vEcrase = Vector(0.01, 0.01, 0.01)
local vUn = Vector(1, 1, 1)

-- La trousse du medkit (et elle seule : son os n'a pas d'enfant) est ecrasee
function SWEP:PreDrawViewModel(vm)
    local iOs = vm.SunsetKitRepaOs
    if not iOs then
        iOs = vm:LookupBone("medkit_bone")
        if not iOs then return end
        vm.SunsetKitRepaOs = iOs
    end
    if vm:GetManipulateBoneScale(iOs) ~= vEcrase then
        vm:ManipulateBoneScale(iOs, vEcrase)
    end
end

-- ... et la caisse est dessinee a sa place (avant les mains : le gamemode les
-- dessine juste apres, elles passent devant les flancs)
function SWEP:PostDrawViewModel(vm)
    local iOs = vm.SunsetKitRepaOs
    if not iOs then return end
    local m = vm:GetBoneMatrix(iOs)
    if not m then return end

    local c = self.cCaisseVM
    if not IsValid(c) then
        c = ClientsideModel(MODELE, RENDERGROUP_VIEWMODEL)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        c:EnableMatrix("RenderMultiply", mEchelle)
        self.cCaisseVM = c
    end

    -- os ecrase : angle reconstruit depuis ses axes normalises
    local vF, vU = m:GetForward(), m:GetUp()
    vF:Normalize()
    vU:Normalize()
    local vPos, aAng = Reglage(cvVM, VM_POS, VM_ANG)
    if self:GetDebut() > 0 then -- on s'active sur la caisse : elle tremble
        local t = CurTime() * 24
        vPos = vPos + Vector(math.sin(t) * 0.1, math.sin(t * 1.7) * 0.16, 0)
    end
    local vMonde, aMonde = LocalToWorld(vPos, aAng, m:GetTranslation(), vF:AngleEx(vU))
    c:SetPos(vMonde)
    c:SetAngles(aMonde)
    c:SetupBones()
    c:DrawModel()
end

function SWEP:RemettreVM()
    local p = self:GetOwner()
    if not IsValid(p) or p ~= LocalPlayer() then return end
    local vm = p:GetViewModel()
    if IsValid(vm) and vm.SunsetKitRepaOs then
        vm:ManipulateBoneScale(vm.SunsetKitRepaOs, vUn)
        vm.SunsetKitRepaOs = nil
    end
end

-- Filet de securite : une autre arme au viewmodel c_medkit retrouve sa trousse
hook.Add("PreDrawViewModel", "SunsetKitRepa:RemetVM", function(vm, _, w)
    if vm.SunsetKitRepaOs and not (IsValid(w) and w.SunsetKitRepa) then
        vm:ManipulateBoneScale(vm.SunsetKitRepaOs, vUn)
        vm.SunsetKitRepaOs = nil
    end
end)

-- Troisieme personne : la poignee dans la main droite
function SWEP:DrawWorldModel(iFlags)
    local p = self:GetOwner()
    if not IsValid(p) then
        self:DrawModel(iFlags)
        return
    end
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = iOs and p:GetBoneMatrix(iOs)
    if not m then return end
    local vPos, aAng = Reglage(cvMain, WM_POS, WM_ANG)
    local vMonde, aMonde = LocalToWorld(vPos, aAng, m:GetTranslation(), m:GetAngles())
    self:SetRenderOrigin(vMonde)
    self:SetRenderAngles(aMonde)
    self:SetupBones()
    self:DrawModel(iFlags)
    self:SetRenderOrigin()
    self:SetRenderAngles()
end

-- ---------------------------------------------------------------------------
-- HUD (theme Sunset : bleu nuit + degrade orange / rose)
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetKitRepa_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetKitRepa:Polices", function() tPolices = {} end)

local function X(v) return math.Round(v / 1920 * ScrW()) end

local cFond = Color(13, 16, 36, 225)
local cTexte = Color(238, 240, 255)
local cGris = Color(154, 160, 195)
local cOr = Color(255, 177, 85)
local cOrange = Color(255, 122, 72)
local cRose = Color(255, 77, 109)
local cRouge = Color(255, 93, 108)
local cVert = Color(46, 230, 168)
local cVide = Color(52, 55, 72)
local mDegrade = Material("vgui/gradient-r")

local function CouleurEtat(f)
    if f < 25 then return cRouge end
    if f < 60 then return cOr end
    return cVert
end

function SWEP:DrawHUD()
    local K = SunsetKitRepa
    local C = K and K.Config
    local p = LocalPlayer()
    if not C or not IsValid(p) then return end
    local W, H = ScrW(), ScrH()
    local y = math.Round(H * 0.72)

    local fDebut = self:GetDebut()
    if fDebut > 0 then
        local fTemps = CurTime() - fDebut
        local f = math.Clamp(fTemps / C.DureeReparation, 0, 1)
        local w, h, pad = X(560), X(100), X(24)
        local x = math.Round(W / 2 - w / 2)
        draw.RoundedBox(X(16), x, y, w, h, cFond)
        draw.SimpleText("RÉPARATION DU VÉHICULE", Police("Bold", 22), x + pad, y + X(28), cOr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(math.floor(f * 100) .. " %", Police("Bold", 22), x + w - pad, y + X(28), cTexte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local bx, by, bw, bh = x + pad, y + X(50), w - pad * 2, X(12)
        draw.RoundedBox(math.floor(bh / 2), bx, by, bw, bh, cVide)
        local fw = math.floor(bw * f)
        if fw > 0 then
            surface.SetDrawColor(cOrange)
            surface.DrawRect(bx, by, fw, bh)
            surface.SetMaterial(mDegrade)
            surface.SetDrawColor(cRose)
            surface.DrawTexturedRect(bx, by, fw, bh)
        end
        local iReste = math.max(0, math.ceil(C.DureeReparation - fTemps))
        draw.SimpleText(("Garde le clic gauche enfoncé · encore %d s"):format(iReste), Police("Medium", 17), x + pad, y + X(80), cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return
    end

    -- aide quand on vise un vehicule
    local veh = K:Cible(p)
    if not veh then return end
    local bOk, sErr = K:PeutReparer(p, veh)
    local fEtat = K:Etat(veh)
    local sEtat = ("ÉTAT DU VÉHICULE  %d %%"):format(math.floor(fEtat))
    local sAction = bOk and "Maintiens CLIC GAUCHE pour réparer" or sErr
    local iUtil = self:GetUtilisations()
    local sKit = ("Kit de réparation · %d utilisation%s"):format(iUtil, iUtil > 1 and "s" or "")

    local fT, fA, fK = Police("Bold", 20), Police("SemiBold", 18), Police("Medium", 15)
    surface.SetFont(fT)
    local w1 = surface.GetTextSize(sEtat)
    surface.SetFont(fA)
    local w2 = surface.GetTextSize(sAction)
    surface.SetFont(fK)
    local w3 = surface.GetTextSize(sKit)
    local pad = X(22)
    local w = math.max(w1, w2, w3) + pad * 2
    local h = X(92)
    local x = math.Round(W / 2 - w / 2)
    draw.RoundedBox(X(14), x, y, w, h, cFond)
    draw.SimpleText(sEtat, fT, W / 2, y + X(24), CouleurEtat(fEtat), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sAction, fA, W / 2, y + X(50), bOk and cTexte or cRouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sKit, fK, W / 2, y + X(73), cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local mIcone = Material("entities/weapon_sunseteasy_kitreparation.png", "smooth")
function SWEP:DrawWeaponSelection(x, y, w, h, iAlpha)
    if mIcone:IsError() then return end
    local iTaille = math.min(w, h) * 0.95
    surface.SetDrawColor(255, 255, 255, iAlpha)
    surface.SetMaterial(mIcone)
    surface.DrawTexturedRect(x + (w - iTaille) / 2, y + (h - iTaille) / 2, iTaille, iTaille)
end

