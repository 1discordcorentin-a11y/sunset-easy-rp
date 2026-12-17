-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/entities/bricks_server_familynpc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "Familly NPC"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "Easy RP - Familles"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	self.Entity:NextThink(CurTime())
	return true

end
