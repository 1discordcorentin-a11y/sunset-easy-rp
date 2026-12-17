-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/weapons/sunset_villa_conso.lua
-- Villa sur l'île : boisson ou nourriture tenue en main. Clic gauche : boire ou manger. Clic droit : jeter. Voir lua/sunseteasy_villa/sh_conso.lua.
AddCSLuaFile()

SWEP.PrintName = "Consommation"
SWEP.Author = "Sunset EasyRP"
SWEP.Category = "Villa"
SWEP.Instructions = "Clic gauche : boire ou manger. Clic droit : jeter."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_grenade.mdl" -- seulement pour la pose de la main : la grenade n'est jamais dessinée
SWEP.WorldModel = "models/props_junk/popcan01a.mdl"
SWEP.ViewModelFOV = 54
SWEP.HoldType = "slam"
SWEP.Slot, SWEP.SlotPos = 0, 9
SWEP.DrawAmmo, SWEP.DrawCrosshair = false, false
SWEP.DisableDuplicator, SWEP.DoNotDuplicate = true, true
for _, n in ipairs({ "Primary", "Secondary" }) do
    SWEP[n] = SWEP[n] or {}
    SWEP[n].ClipSize, SWEP[n].DefaultClip, SWEP[n].Automatic, SWEP[n].Ammo = -1, -1, false, "none"
end

local DUREE = 1.5 -- une gorgée ou une bouchée

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Produit")
    self:NetworkVar("Int", 1, "Reste")
    self:NetworkVar("Float", 0, "Geste") -- heure de la dernière gorgée
end

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Infos() return SunsetVilla and SunsetVilla.Consos and SunsetVilla.Consos[self:GetProduit()] end

function SWEP:Remplir(i)
    self:SetProduit(i)
    self:SetReste(SunsetVilla.Consos[i].n)
    self:SetGeste(0)
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end
function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
    local c, ply = self:Infos(), self:GetOwner()
    if not c or not IsValid(ply) or self:GetReste() <= 0 then return end
    self:SetNextPrimaryFire(CurTime() + DUREE + .15)
    self:SetNextSecondaryFire(CurTime() + DUREE + .15)
    if CLIENT then return end
    self:SetGeste(CurTime())
    timer.Simple(DUREE * .5, function()
        if not IsValid(self) or not IsValid(ply) or self:GetOwner() ~= ply or ply:GetActiveWeapon() ~= self then return end
        ply:EmitSound(c.boire and "npc/barnacle/barnacle_gulp" .. math.random(2) .. ".wav" or "npc/barnacle/barnacle_crunch" .. math.random(2, 3) .. ".wav", 58, math.random(115, 130), .35)
        self:SetReste(self:GetReste() - 1)
        SunsetVilla.Nourrir(ply, c.faim / c.n)
        if c.ivre then SunsetVilla.Boire(ply, c.ivre / c.n) end
    end)
    timer.Simple(DUREE + .1, function()
        if not IsValid(self) or not IsValid(ply) or self:GetReste() > 0 then return end
        self:Finir(ply)
    end)
end

function SWEP:SecondaryAttack()
    if CLIENT or not IsValid(self:GetOwner()) then return end
    self:Finir(self:GetOwner())
end

function SWEP:Finir(ply)
    ply:StripWeapon(self:GetClass())
    if ply:HasWeapon("keys") then ply:SelectWeapon("keys") end
end

if SERVER then return end

local MODELE = "models/sunseteasy/qg_conso/conso.mdl"
local objet
local function produit()
    if IsValid(objet) then return objet end
    if not util.IsValidModel(MODELE) and not file.Exists(MODELE, "GAME") then return end
    objet = ClientsideModel(MODELE)
    if not IsValid(objet) then return end
    objet:SetNoDraw(true)
    return objet
end

-- Avancement du geste : 0 = bras baissé, 1 = à la bouche
function SWEP:Leve()
    local a = (CurTime() - self:GetGeste()) / DUREE
    if a <= 0 or a >= 1 then return 0 end
    local f = math.min(1, a / .3, (1 - a) / .3)
    return f * f * (3 - 2 * f)
end

-- Entier, entamé, presque fini : trois formes par produit
function SWEP:Etape(c)
    local f = self:GetReste() / c.n
    return f > .67 and 0 or f > .34 and 1 or 2
end

function SWEP:Dessiner(pos, ang, taille)
    local c, m = self:Infos(), produit()
    if not c or not m then return end
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetModelScale(taille or 1)
    m:SetBodygroup(0, (c.i - 1) * 3 + self:Etape(c))
    m:SetupBones()
    local V = SunsetVilla
    local d = V.Decor()
    if d and V.Eclairer then
        local p, o = self:GetPos(), d:GetPos()
        V.Eclairer(p.x - o.x, p.y - o.y, p.z - o.z)
    end
    m:DrawModel()
    if V.FinEclairer then V.FinEclairer() end
end

-- Placement dans la main droite, pareil pour soi et pour les autres. Repère de l'os : x = vers le bout des doigts,
-- y négatif = côté paume, z = de l'index (-1,3) à l'auriculaire (+1,2). Le roulis de 180 met le produit debout, pouce en haut.
-- Les doigts entourent un cylindre de rayon 1,75 centré en x 3,3 y -2,65 : c'est là que vont les verres. e = échelle.
local PRISES = {
    jus       = { p = Vector(3.3, -2.65, 2.9), a = Angle(0, -60, 180), e = 1.32 },
    biere     = { p = Vector(3.3, -2.65, 3.0), a = Angle(0, -80, 180), e = 1.27 },
    cocktail  = { p = Vector(3.3, -2.65, 4.4), a = Angle(0, -60, 180), e = 1.27 },
    eau       = { p = Vector(3.3, -2.65, 2.9), a = Angle(0, -60, 180), e = 1.32 },
    cafe      = { p = Vector(3.3, -2.65, 2.2), a = Angle(0, -80, 180), e = 1.22 },
    burger    = { p = Vector(3.4, -2.95, 1.4), a = Angle(0, -90, 180), e = 1 },
    pizza     = { p = Vector(3.5, -5.5, -1.3), a = Angle(0, 100, 180), e = .95 },
    croissant = { p = Vector(3.4, -3.2, -.3), a = Angle(0, 120, 180), e = 1.15 },
    donut     = { p = Vector(3.4, -2.9, .3), a = Angle(0, -90, 180), e = .95 },
}
SunsetVilla = SunsetVilla or {}
SunsetVilla.PrisesConso = PRISES

function SWEP:DansMain(ent)
    local b, c = ent:LookupBone("ValveBiped.Bip01_R_Hand"), self:Infos()
    local m, r = b and ent:GetBoneMatrix(b), c and PRISES[c.id]
    if not m or not r then return end
    local pos, ang = LocalToWorld(r.p, r.a, m:GetTranslation(), m:GetAngles())
    self:Dessiner(pos, ang, r.e)
end

function SWEP:PreDrawViewModel(vm) vm:SetMaterial("engine/occlusionproxy") end
function SWEP:PostDrawViewModel(vm)
    vm:SetMaterial("")
    self:DansMain(vm)
end
function SWEP:OnRemove()
    local ply = self:GetOwner()
    if IsValid(ply) and ply == LocalPlayer() and IsValid(ply:GetViewModel()) then ply:GetViewModel():SetMaterial("") end
end

function SWEP:DrawWorldModel()
    local ply, V = self:GetOwner(), SunsetVilla
    if not IsValid(ply) or V.Groupe(ply) ~= V.Groupe(LocalPlayer()) then return end -- jamais le verre d'un autre groupe
    self:DansMain(ply)
end
SWEP.DrawWorldModelTranslucent = SWEP.DrawWorldModel

-- Le verre vient à la bouche et bascule vers soi. On tourne autour de la main (devant, droite, haut, mesurés en jeu), pas autour de l'oeil :
-- l'avant-bras passe dessous et ne s'étire pas.
local MX, MY, MZ = 25.4, 5.7, -7.3
local GESTE = { boire = { 14, 2.2, -6.2, 52 }, manger = { 14.5, 2.6, -5.2, 16 } } -- où va la main, et de combien elle bascule
SunsetVilla.GesteConso = GESTE
function SWEP:GetViewModelPosition(pos, ang)
    local f, c = self:Leve(), self:Infos()
    local g = c and c.boire and GESTE.boire or GESTE.manger
    ang = Angle(ang.p, ang.y, ang.r)
    local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
    local a = math.rad(g[4] * f)
    local x, z, co, si = 1.5 - MX, 1.9 - MZ, math.cos(a), math.sin(a)
    pos = pos + av * (Lerp(f, MX, g[1]) + x * co - z * si) + dr * (Lerp(f, MY, g[2]) - MY) + ha * (Lerp(f, MZ, g[3]) + x * si + z * co)
    ang:RotateAroundAxis(av, 16) -- poignet redressé : le verre tient droit
    ang:RotateAroundAxis(dr, g[4] * f)
    return pos, ang
end

function SWEP:DrawHUD()
    local c, V = self:Infos(), SunsetVilla
    if not c or not V.UI then return end
    V.UI.Polices()
    draw.SimpleTextOutlined(c.nom .. "   " .. string.rep("●", self:GetReste()) .. string.rep("○", c.n - self:GetReste()), "SunsetVilla.MPetit", ScrW() / 2, ScrH() - V.UI.U(46), V.UI.CLAIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 150))
end

