-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/weapons/weapon_sunseteasy_pyromane.lua
--[[
    SunsetEasyRP - Pompiers
    SWEP : cocktail Molotov du pyromane

    Le meme cocktail que weapon_sunseteasy_molotov (allumer en maintenant clic
    gauche, lancer en relachant), mais sans munition : l'arme reste en main et
    un nouveau cocktail est pret toutes les Config.Pyromane.Delai secondes.
    Pendant le delai, la bouteille reste en main mais ne s'allume pas, et un
    encadre en bas de l'ecran affiche le temps restant.

    Le delai suit le joueur, pas l'arme (sh_pyromane.lua) : mourir ou changer de
    metier pour recuperer une arme neuve ne le remet pas a zero.
]]--

AddCSLuaFile()

DEFINE_BASECLASS("weapon_sunseteasy_molotov")

local C = SunsetPompier.Config

SWEP.Base         = "weapon_sunseteasy_molotov"
SWEP.PrintName    = "Cocktail Molotov"
SWEP.Instructions = "Maintenir clic gauche : allumer\nRelâcher : lancer\nUn cocktail toutes les " .. math.Round(C.Pyromane.Delai / 60) .. " minutes"
-- lus par le menu de spawn avant l'heritage de la base : a redonner ici
SWEP.Category     = "SunsetEasyRP - Pompiers"
SWEP.Spawnable    = true
SWEP.AdminOnly    = true
SWEP.IconOverride = "entities/weapon_sunseteasy_molotov.png"

SWEP.DrawAmmo = false
SWEP.KeepWhenEmpty = true     -- l'arme reste apres le lancer, le delai prend le relais

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

local function Duree(f)
    f = math.max(0, math.ceil(f))
    return string.format("%d:%02d", math.floor(f / 60), f % 60)
end

function SWEP:HasBottle()
    return SunsetPompier:PyroReady(self:GetOwner())
end

function SWEP:PrimaryAttack()
    if self:HasBottle() then return BaseClass.PrimaryAttack(self) end

    -- encore en recharge : on le dit (au plus une fois par seconde)
    self:SetNextPrimaryFire(CurTime() + 1)
    if SERVER then
        local pOwner = self:GetOwner()
        if IsValid(pOwner) and DarkRP and DarkRP.notify then
            DarkRP.notify(pOwner, 1, 4, "Prochain cocktail dans " .. Duree(SunsetPompier:PyroRemaining(pOwner)) .. ".")
        end
    end
end

if SERVER then

    -- Le delai demarre quand la bouteille quitte la main
    function SWEP:TakeBottle(pOwner)
        if not SunsetPompier:PyroReady(pOwner) then return false end
        SunsetPompier:PyroStartCooldown(pOwner)
        return true
    end

end

if CLIENT then

    -- Encadre en bas au centre : etat du cocktail et barre de recharge (charte du HUD pompiers)
    function SWEP:DrawHUD()
        local X, Police, K = SunsetPompier.X, SunsetPompier.Police, C.Couleurs
        if not X or not Police then return end

        local fReste = SunsetPompier:PyroRemaining(self:GetOwner())
        local bPret = fReste <= 0
        local colEtat = bPret and K.Vert or K.Ambre

        local w, h, iPad = X(300), X(62), X(14)
        local x, y = math.Round(ScrW() / 2 - w / 2), ScrH() - X(180)
        draw.RoundedBox(X(14), x - 1, y - 1, w + 2, h + 2, K.Trait)
        draw.RoundedBox(X(14), x, y, w, h, K.Fond)

        local ty = y + iPad + X(8)
        draw.SimpleText("COCKTAIL MOLOTOV", Police("Bold", 14), x + iPad, ty, K.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(bPret and "PRÊT" or Duree(fReste), Police("Bold", 15), x + w - iPad, ty, colEtat, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        local bx, by, bw, bh = x + iPad, y + h - iPad - X(8), w - iPad * 2, X(8)
        draw.RoundedBox(bh / 2, bx, by, bw, bh, K.Vide)
        local fPart = bPret and 1 or math.Clamp(1 - fReste / C.Pyromane.Delai, 0, 1)
        if fPart > 0 then
            draw.RoundedBox(bh / 2, bx, by, math.max(bh, math.Round(bw * fPart)), bh, bPret and K.Vert or K.Orange)
        end
    end

end

