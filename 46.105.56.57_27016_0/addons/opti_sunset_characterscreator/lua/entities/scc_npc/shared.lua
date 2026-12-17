-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/entities/scc_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "PNJ Personnage"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "Sunset - Création de personnage"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	self.Entity:NextThink(CurTime())
	return true

end
