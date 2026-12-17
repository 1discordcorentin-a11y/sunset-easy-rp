-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/entities/mkfishs_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "NPC Reseller"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "MKProd - Pèche"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

-- SUNSET PERF 24/09/2026 : RENDERGROUP_OPAQUE. Avec BOTH, base_ai appelle Draw deux fois par frame
-- (modele opaque + texte 3D2D dessines en double).
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	-- SUNSET PERF 24/09/2026 : 10 Hz au lieu de chaque tick (comme le PNJ cocaine) : la pose est figee.
	self.Entity:NextThink(CurTime() + 0.1)
	return true

end
