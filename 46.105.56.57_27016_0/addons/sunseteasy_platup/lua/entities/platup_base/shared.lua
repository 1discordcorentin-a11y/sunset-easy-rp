-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_base/shared.lua
--[[
    Sunset EasyRP - PlateUp
    Entite de base de tous les appareils de la cuisine.
    Les appareils concrets heritent (ENT.Base = "platup_base") et definissent :
      PlatupKind   "provider" | "counter" | "hob" | "oven" | "sink" | "platestack" | "bin" | "table" | "board"
      ModelKey     cle de PlateUp.Config.Models
]]--

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "PlateUp (base)"
ENT.Author = "Sunset"
ENT.Category = "Sunset PlateUp"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.PlatupKind = "base"
ENT.ModelKey = "counter"
ENT.SlotOffset = Vector(0, 0, 0)   -- decalage de l'objet pose par rapport au dessus
ENT.LabelHeight = 14               -- hauteur de l'etiquette au-dessus du dessus

-- État réseau : variables DT (synchronisées avec l'entité par le moteur, donc fiables
-- pour un joueur qui se connecte après coup ou qui arrive dans la zone plus tard).
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ItemStr")   -- objet posé (sérialisé)
    self:NetworkVar("String", 1, "PType")     -- cook | burn | act | wash | done | ""
    self:NetworkVar("String", 2, "Ing")       -- caisse : ingrédient ou "auto:N"
    self:NetworkVar("String", 3, "Seats")     -- table : objets des 4 places, séparés par ";"
    self:NetworkVar("Float", 0, "Prog")
    self:NetworkVar("Bool", 0, "Fire")
    self:NetworkVar("Int", 0, "FireHits")
    self:NetworkVar("Int", 1, "Dirty")        -- évier : sales / table : assiettes sales
    self:NetworkVar("Int", 2, "Clean")        -- évier : propres
    self:NetworkVar("Int", 3, "Count")        -- pile d'assiettes
    self:NetworkVar("Int", 4, "TState")       -- table : état du groupe de clients
end

function ENT:SetupModelData()
    local m = PlateUp.Model(self.ModelKey)
    self.ModelData = m
    self.ZOff = m.zoff or 0
    self.TopZ = m.top or 36
end

-- Repere "au sol" : les modeles compiles ont l'origine au sol, les blocs de
-- repli l'ont au centre -> on corrige avec ZOff.
function ENT:FloorLocal(v)
    return Vector(v.x, v.y, v.z - (self.ZOff or 0))
end

function ENT:FloorToWorld(v)
    return self:LocalToWorld(self:FloorLocal(v))
end

function ENT:GetTopPos()
    if not self.ModelData then self:SetupModelData() end
    return self:FloorToWorld(Vector(0, 0, self.TopZ) + self.SlotOffset)
end

function ENT:GetItem()
    return PlateUp.GetEntItem(self)
end

-- Donnees supplementaires sauvegardees (ingredient d'une caisse...)
function ENT:GetPersistData() return "" end
function ENT:SetPersistData(s) end

