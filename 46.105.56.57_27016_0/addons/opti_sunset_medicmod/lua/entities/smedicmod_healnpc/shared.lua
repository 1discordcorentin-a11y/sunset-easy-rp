-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/entities/smedicmod_healnpc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "Heal NPC"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "Sunset - MedicMod"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	self.Entity:NextThink(CurTime() + 0.5)
	return true

end
