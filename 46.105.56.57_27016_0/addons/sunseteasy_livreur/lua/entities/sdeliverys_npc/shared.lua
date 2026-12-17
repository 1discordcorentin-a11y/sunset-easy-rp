-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/entities/sdeliverys_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "NPC"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "MKProd - Livraison"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	self.Entity:NextThink(CurTime())
	return true

end
