-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/entities/sunseteasy_ppa_stand.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Stand de tir : salle fermee (modele maison), posee par sv_stand.lua

    L'eclairage de la map a cet endroit (en plein ciel) ne veut rien dire pour
    une salle fermee : le client eclaire le modele lui-meme (lumiere ambiante
    + 3 lampes le long du plafond).
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Stand de tir (PPA)"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.RenderGroup = RENDERGROUP_OPAQUE

local MODELE = "models/sunseteasy_ppa/stand_tir_v3.mdl"

function ENT:Initialize()
    self:SetModel(MODELE)
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        self:SetUnFreezable(true)
    end
end

if SERVER then
    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
    return
end

-- Eclairage maison (repere local du modele)
local tLampes = { Vector(-470, 0, 270), Vector(-20, 0, 270), Vector(400, 0, 270) }
local vCouleur = Vector(1.0, 0.96, 0.9) * 1.1

function ENT:Draw()
    render.SuppressEngineLighting(true)
    render.SetModelLighting(BOX_TOP, 0.42, 0.42, 0.44)
    render.SetModelLighting(BOX_BOTTOM, 0.10, 0.10, 0.11)
    render.SetModelLighting(BOX_FRONT, 0.24, 0.24, 0.26)
    render.SetModelLighting(BOX_BACK, 0.24, 0.24, 0.26)
    render.SetModelLighting(BOX_LEFT, 0.24, 0.24, 0.26)
    render.SetModelLighting(BOX_RIGHT, 0.24, 0.24, 0.26)

    local tLumieres = self.tLumieres
    if not tLumieres or self.vDernierePos ~= self:GetPos() then
        tLumieres = {}
        for i, v in ipairs(tLampes) do
            tLumieres[i] = { type = MATERIAL_LIGHT_POINT, color = vCouleur, pos = self:LocalToWorld(v),
                             fiftyPercentDistance = 380, zeroPercentDistance = 1000 }
        end
        self.tLumieres = tLumieres
        self.vDernierePos = self:GetPos()
    end
    render.SetLocalModelLights(tLumieres)

    self:DrawModel()

    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

