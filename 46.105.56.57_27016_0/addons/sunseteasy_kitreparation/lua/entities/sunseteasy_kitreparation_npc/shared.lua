-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/entities/sunseteasy_kitreparation_npc/shared.lua
--[[
    SunsetEasyRP - Kit de reparation
    PNJ vendeur (entite a placer au garage via le spawnmenu + permaprops)

    NPC base_ai fige debout (meme recette que les PNJ PPA / Zone GF / marketplace :
    pas d'IA, sinon base_ai le fait marcher sur place jambes pliees).
    Au "E" : menu d'achat du kit.
]]--

ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName      = "Kit de réparation (PNJ)"
ENT.Author         = "SunsetEasyRP"
ENT.Category       = "SunsetEasyRP"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.AdminOnly      = true

ENT.RenderGroup           = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()
    self:NextThink(CurTime())
    return true
end

