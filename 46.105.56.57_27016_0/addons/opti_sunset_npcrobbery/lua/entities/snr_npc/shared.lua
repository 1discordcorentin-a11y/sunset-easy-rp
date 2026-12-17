-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/entities/snr_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "PNJ Robbery"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "Sunset - NPC Robberies"
ENT.Spawnable       = true
ENT.AdminOnly       = true

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	self.Entity:NextThink( CurTime() )
	return true

end
