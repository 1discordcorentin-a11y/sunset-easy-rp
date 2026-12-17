-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/entities/sunseteasy_ppa_npc/shared.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    PNJ de l'examen (entite a placer via le spawnmenu + permaprops)

    NPC base_ai fige debout (meme recette que les PNJ Zone GF / marketplace :
    pas d'IA, sinon base_ai le fait marcher sur place jambes pliees).
    Au "E" : menu des permis.
]]--

ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName      = "Permis de port d'arme (PNJ)"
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

