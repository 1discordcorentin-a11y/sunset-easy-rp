-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/entities/sunseteasy_marketplace_npc/shared.lua
--[[
    SunsetEasyRP - Marketplace
    PNJ Marketplace (entite a placer + permaprops)

    NPC base_ai avec hull humain (collision plein corps native, comme le PNJ du
    character creator). Categorie spawnmenu : SunsetEasyRP. Au "E", ouvre le menu.
]]--

ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName      = "Marketplace (PNJ)"
ENT.Author         = "SunsetEasyRP"
ENT.Category       = "SunsetEasyRP"
ENT.Spawnable      = true
ENT.AdminSpawnable = true

ENT.RenderGroup           = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()
    self:NextThink(CurTime())
    return true
end

