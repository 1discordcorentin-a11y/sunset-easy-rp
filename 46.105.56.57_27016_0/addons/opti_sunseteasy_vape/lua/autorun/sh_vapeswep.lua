-- oink.industries
-- lua source: addons/opti_sunseteasy_vape/lua/autorun/sh_vapeswep.lua
-- autorun/client/cl_vapeswep.lua
-- Defines shared globals for Vape SWEP

-- Vape SWEP by Swamp Onions - http://steamcommunity.com/id/swamponions/

CreateConVar("vape_block_sounds", "0", FCVAR_REPLICATED, "Set to 1 to disable Vape SWEP speech sounds")

--override Entity:SetMaterial to make sure vape shows for ponies
local meta = FindMetaTable("Entity")
if meta.VapeOrigSetMaterial == nil then
	meta.VapeOrigSetMaterial = meta.SetMaterial
	meta.SetMaterial = function(self, materialName, forceMaterial)
		--cheap material check first so unrelated SetMaterial calls don't pay GetClass()+sub
		if materialName=="Models/effects/vol_light001" and self:IsWeapon() and self:GetClass():sub(1,11)=="weapon_vape" then return end
		self:VapeOrigSetMaterial(materialName, forceMaterial)
	end
end
