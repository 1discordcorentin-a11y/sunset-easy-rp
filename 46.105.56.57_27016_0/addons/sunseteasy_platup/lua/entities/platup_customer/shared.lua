-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_customer/shared.lua
--[[
    Client PNJ assis à une table.
    États (NWInt pu_state) : 1 réfléchit  2 veut commander  3 attend son plat  4 mange  5 s'en va
]]--

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Client"
ENT.Author = "Sunset"
ENT.Category = "Sunset PlateUp"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true
ENT.PlatupKind = "customer"

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "CState")       -- 1 réfléchit 2 veut commander 3 attend 4 mange 5 s'en va
    self:NetworkVar("Int", 1, "Seat")
    self:NetworkVar("String", 0, "OrderStr")
    self:NetworkVar("Entity", 0, "TableEnt")   -- (pas "Table" : masquerait Entity:GetTable())
    self:NetworkVar("Float", 0, "P0")         -- fenêtre de patience
    self:NetworkVar("Float", 1, "P1")
    self:NetworkVar("Float", 2, "Eat0")       -- fenêtre du repas
    self:NetworkVar("Float", 3, "Eat1")
    self:NetworkVar("Float", 4, "SpawnAt")
    self:NetworkVar("Float", 5, "LeaveAt")
end

function ENT:GetState()
    return self:GetCState()
end

function ENT:GetOrder()
    return PlateUp.OrderFromString(self:GetOrderStr())
end

function ENT:Think()
    if CLIENT then self:SetNextClientThink(CurTime()) end
    self:NextThink(CurTime())
    return true
end

