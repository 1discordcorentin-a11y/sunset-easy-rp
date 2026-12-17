-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/entities/sunseteasy_zonegf_npc/shared.lua
--[[
    SunsetEasyRP - Zone GF
    PNJ d'entree (entite a placer + permaprops)

    NPC base_ai avec hull humain (collision plein corps, comme le character creator
    / le marketplace). Categorie spawnmenu : SunsetEasyRP. Au "E", ouvre le menu
    Zone GF. Remplace l'ancien totem 3D au sol.
]]--

ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName      = "Zone Gunfight (PNJ)"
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

