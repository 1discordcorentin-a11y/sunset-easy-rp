-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/entities/sunseteasy_ppa_cible.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Cible jaune de l'epreuve (une seule, deplacee a chaque touche)

    Boite de collision = boule de la cible : les balles de l'arme d'examen la
    touchent, le serveur decide (SunsetPPA:Tir). Cote client : petite animation
    d'apparition a chaque nouvelle cible (changement de "Numero") + halo.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cible (PPA)"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.RenderGroup = RENDERGROUP_BOTH

local MODELE = "models/sunseteasy_ppa/cible_v2.mdl"
local RAYON = 8

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Echelle")
    self:NetworkVar("Int", 0, "Numero")
end

function ENT:Initialize()
    self:SetModel(MODELE)
    self:DrawShadow(false)
    if SERVER then
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionGroup(COLLISION_GROUP_NONE)
        self:Regler(1, 0)
    end
end

if SERVER then
    function ENT:Regler(fEchelle, iNumero)
        self:SetEchelle(fEchelle)
        self:SetNumero(iNumero)
        self:SetModelScale(fEchelle, 0)
        local r = RAYON * fEchelle * 0.92
        self:SetCollisionBounds(Vector(-r, -r, -r), Vector(r, r, r))
    end
    function ENT:OnTakeDamage() end
    return
end

local matHalo = Material("sprites/light_glow02_add")
local cHalo = Color(255, 200, 30, 90)

function ENT:Draw()
    local iNum = self:GetNumero()
    if iNum ~= self.iNumVu then
        self.iNumVu = iNum
        self.fApparition = CurTime()
    end
    local fEch = self:GetEchelle()
    if fEch <= 0 then fEch = 1 end
    local t = math.Clamp((CurTime() - (self.fApparition or 0)) / 0.09, 0, 1)
    local fPop = fEch * (0.35 + 0.65 * t)

    local m = Matrix()
    m:Scale(Vector(fPop, fPop, fPop) / fEch)   -- SetModelScale deja applique par le serveur
    self:EnableMatrix("RenderMultiply", m)

    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0.6, 0.58, 0.5)
    render.SetModelLighting(BOX_TOP, 1, 0.95, 0.95)
    self:DrawModel()
    render.SuppressEngineLighting(false)
end

function ENT:DrawTranslucent()
    local fEch = self:GetEchelle()
    if fEch <= 0 then fEch = 1 end
    render.SetMaterial(matHalo)
    local s = 44 * fEch
    render.DrawSprite(self:GetPos(), s, s, cHalo)
end

