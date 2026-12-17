-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/entities/mkbseller_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "Black Seller"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "MKProd - BSeller"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	-- This NPC is static and does nothing in Think: no need to run it every
	-- tick. A slower interval keeps the idle animation while cutting the
	-- per-tick server cost (animation frames are advanced client-side via
	-- AutomaticFrameAdvance, independently of this server Think rate).
	self.Entity:NextThink(CurTime() + 0.25)
	return true

end
