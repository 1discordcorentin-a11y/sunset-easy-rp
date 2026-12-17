-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/entities/mkcocaine_npc/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai"
 
ENT.PrintName		= "Resell NPC"
ENT.Author			= "JoeyyFrench"
ENT.Category        = "MKProd - Drogues"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true

-- SUNSET PERF 24/09/2026 : RENDERGROUP_OPAQUE. Avec BOTH, base_ai appelle Draw deux fois par frame
-- (modele opaque + texte 3D2D dessines en double).
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true

function ENT:Think()

	-- Animation is driven by AutomaticFrameAdvance; we don't need to think every tick
	self:NextThink(CurTime() + 0.1)
	return true

end
