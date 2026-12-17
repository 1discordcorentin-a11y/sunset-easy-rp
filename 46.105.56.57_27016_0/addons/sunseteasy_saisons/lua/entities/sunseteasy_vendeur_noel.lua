-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_vendeur_noel.lua
--[[
    SunsetEasyRP - Saisons
    Entite : vendeur d'un chalet du marche de Noel

    Cree par sv_repas.lua derriere le comptoir de chaque chalet du marche (periode noel). Touche E :
    commande le plat du stand (ou fait parler le vendeur d'un stand rigolo). Cote client : bonnet de
    Pere Noel, tete qui suit le joueur proche, plat expose sur le comptoir et enseigne du stand par-dessus
    le panneau "Marche de Noel" du chalet. Figee, indestructible.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vendeur du marche de Noel"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

-- reperes en coordonnees du vendeur (= chalet decale de (26, 0, 5)) : plat sur le comptoir, enseigne
ENT.PosPlat = Vector(25, 0, 36.5)
ENT.PosEnseigne = Vector(38.4, 0, 74)

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Stand")
end

function ENT:Stand()
    local M = SunsetSaisons and SunsetSaisons.Config and SunsetSaisons.Config.Noel.Marche
    return M and M.Stands[self:GetStand()]
end

function ENT:Initialize()
    if SERVER then
        local tS = self:Stand()
        self:SetModel(tS and tS.vendeur or "models/player/group01/male_07.mdl")
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-12, -12, 0), Vector(12, 12, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
        local iSeq = self:LookupSequence("idle_all_01")
        if iSeq and iSeq >= 0 then self:ResetSequence(iSeq) end
        self:SetPlaybackRate(1)
    else
        self:SetRenderBounds(Vector(-20, -50, 0), Vector(46, 50, 92))
    end
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

if SERVER then
    function ENT:Think()
        if self.Chalet ~= nil and not IsValid(self.Chalet) then    -- chalet retire a l'outil
            self:Remove()
            return
        end
        self:NextThink(CurTime())
        return true
    end

    function ENT:Use(pPlayer)
        if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
        if SunsetSaisons.CommanderRepas then SunsetSaisons:CommanderRepas(pPlayer, self:GetStand()) end
    end

    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:Vendeur", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_vendeur_noel" then return false, "Vendeur" end
    end)
    return
end

-- ---------------------------------------------------------------------------
-- Client
-- ---------------------------------------------------------------------------
surface.CreateFont("SunsetSaisons.StandNom", { font = "Roboto", size = 78, weight = 900, extended = true })
surface.CreateFont("SunsetSaisons.StandPlat", { font = "Roboto", size = 50, weight = 600, extended = true })
surface.CreateFont("SunsetSaisons.StandAide", { font = "Roboto", size = 38, weight = 700, extended = true })

local eBonnet
local COUL_FOND = Color(120, 16, 22, 245)
local COUL_BORD = Color(230, 185, 80)
local COUL_PRIX = Color(255, 215, 110)
local COUL_AIDE = Color(190, 240, 255)

local function Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return n .. " $"
end

function ENT:DessinerBonnet()
    local B = SunsetSaisons.Config.Noel.Bonnet
    local iAtt = self:LookupAttachment("eyes")
    if not iAtt or iAtt <= 0 then return end
    local tAtt = self:GetAttachment(iAtt)
    if not tAtt then return end
    if not IsValid(eBonnet) then
        eBonnet = ClientsideModel(B.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(eBonnet) then return end
        eBonnet:SetNoDraw(true)
        if B.Echelle ~= 1 then eBonnet:SetModelScale(B.Echelle, 0) end
    end
    local a = tAtt.Ang
    eBonnet:SetPos(tAtt.Pos + a:Up() * B.Haut - a:Forward() * B.Arriere)
    eBonnet:SetAngles(a)
    eBonnet:SetupBones()
    eBonnet:DrawModel()
end

-- la tete suit le joueur local quand il approche du comptoir
function ENT:TournerTete()
    if self.iTete == nil then self.iTete = self:LookupPoseParameter("head_yaw") or -1 end
    if self.iTete < 0 then return end
    local fCible = 0
    local pLocal = LocalPlayer()
    local bProche = IsValid(pLocal) and pLocal:GetPos():DistToSqr(self:GetPos()) < 250 * 250
    -- joueur loin et tete deja revenue au centre : rien a recalculer (ni os a invalider)
    if not bProche and self.fTete == 0 then return end
    if bProche then
        local v = self:WorldToLocal(pLocal:EyePos())
        fCible = math.Clamp(math.deg(math.atan2(v.y, v.x)), -55, 55)
    end
    self.fTete = Lerp(math.min(FrameTime() * 4, 1), self.fTete or 0, fCible)
    if not bProche and math.abs(self.fTete) < 0.2 then self.fTete = 0 end
    self:SetPoseParameter("head_yaw", self.fTete)
    self:InvalidateBoneCache()
end

function ENT:DessinerPlat(tS)
    if not tS.modele then return end
    if not IsValid(self.ePlat) or self.ePlat:GetModel() ~= tS.modele then
        if IsValid(self.ePlat) then self.ePlat:Remove() end
        self.ePlat = ClientsideModel(tS.modele, RENDERGROUP_OPAQUE)
        if not IsValid(self.ePlat) then return end
        self.ePlat:SetNoDraw(true)
    end
    self.ePlat:SetPos(self:LocalToWorld(self.PosPlat))
    self.ePlat:SetAngles(self:GetAngles())
    self.ePlat:SetupBones()
    self.ePlat:DrawModel()
end

function ENT:Draw()
    self:TournerTete()
    self:DrawModel()
    -- bonnet et plat : petits details, inutiles de loin
    if EyePos():DistToSqr(self:GetPos()) > 1500 * 1500 then return end
    self:DessinerBonnet()
    local tS = self:Stand()
    if tS then self:DessinerPlat(tS) end
end

-- enseigne du stand (920 x 230 px a l'echelle 0.1), plaquee sur le panneau du chalet
function ENT:DrawTranslucent()
    local tS = self:Stand()
    if not tS then return end
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local fDist = pLocal:EyePos():DistToSqr(self:GetPos())
    if fDist > 1600 * 1600 then return end
    local vF = self:GetForward()
    if (pLocal:EyePos() - self:LocalToWorld(self.PosEnseigne)):Dot(vF) < 0 then return end   -- vu de derriere
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    local vCoin = self:LocalToWorld(self.PosEnseigne) + self:GetRight() * 46 + self:GetUp() * 11.5
    cam.Start3D2D(vCoin, ang, 0.1)
        draw.RoundedBox(18, 0, 0, 920, 230, COUL_BORD)
        draw.RoundedBox(14, 8, 8, 904, 214, COUL_FOND)
        draw.SimpleText(tS.nom, "SunsetSaisons.StandNom", 460, 62, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if tS.prix then
            draw.SimpleText(tS.plat .. "  -  " .. Argent(tS.prix), "SunsetSaisons.StandPlat", 460, 140, COUL_PRIX,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif tS.sousTitre then
            draw.SimpleText(tS.sousTitre, "SunsetSaisons.StandPlat", 460, 140, COUL_PRIX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if fDist < 220 * 220 then
            draw.SimpleText(tS.prix and "[E] Commander" or "[E] Parler", "SunsetSaisons.StandAide", 460, 196, COUL_AIDE,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

function ENT:OnRemove()
    if IsValid(self.ePlat) then self.ePlat:Remove() end
end

