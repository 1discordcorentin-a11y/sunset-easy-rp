-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/weapons/gmod_tool/stools/sdeliverys_config.lua
AddCSLuaFile()
TOOL.Category = "Sunset"
TOOL.Name = "Deliverys Config"
TOOL.Author = "JoeyyFrench"
TOOL.iToolState = 1
TOOL.iCooldown = 0

if CLIENT then 

	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
        { name = "reload" }
	}
	
	language.Add("tool.sdeliverys_config.name", "Deliverys Configuration")
	language.Add("tool.sdeliverys_config.desc", "Configurer les endroits de livraisons sur le serveur")
	language.Add("tool.sdeliverys_config.left", "Clique gauche pour ajouter un nouveau point de livraison" )
	language.Add("tool.sdeliverys_config.right", "Clique droit pour supprimer le point de livraison visée" )
    language.Add("tool.sdeliverys_config.reload", "Appuyez sur R pour supprimer tout les points de livraisons" )

end

function TOOL:Deploy()

	if SERVER then
		
		net.Start("SDeliverys:ActionsMenu")
			net.WriteUInt(4, 8)
			net.WriteTable(SDeliverys:GetDeliveryPoints())
		net.Send(self:GetOwner())

	end

end

function TOOL:Holster()
end

function TOOL:LeftClick(tTrace)

	if SERVER then return end
	local pToolOwner = self:GetOwner()

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if not SDeliverys.Config.AdminRanks[pToolOwner:GetUserGroup()] then
		return notification.AddLegacy("Vous n'avez pas la permission de faire cela", 1, 5)
	end

	local vecPos = tTrace.HitPos
	SDeliverys:OpenToolMenu(vecPos)

end

function TOOL:RightClick(tTrace)

	if CLIENT then return end	
	local pToolOwner = self:GetOwner()

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if not SDeliverys.Config.AdminRanks[pToolOwner:GetUserGroup()] then
		return DarkRP.notify(pToolOwner, 1, 5, "Vous n'avez pas la permission de faire cela")
	end

	local tNearestPoint, iPointID = SDeliverys:FindPoint(tTrace.HitPos)
	if not tNearestPoint then return DarkRP.notify(pToolOwner, 1, 5, "Aucun point de livraison trouvé") end

	local bReturn = SDeliverys:RemovePoint(iPointID)
	if bReturn then

		DarkRP.notify(pToolOwner, 0, 5, "Vous avez supprimer le point de livraison") 

		net.Start("SDeliverys:ActionsMenu")
			net.WriteUInt(4, 8)
			net.WriteTable(SDeliverys:GetDeliveryPoints())
		net.Send(self:GetOwner())

	end

end

function TOOL:Reload(tTrace)

	if CLIENT then return end
	local pToolOwner = self:GetOwner()

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if not SDeliverys.Config.AdminRanks[pToolOwner:GetUserGroup()] then
		return DarkRP.notify(pToolOwner, 1, 5, "Vous n'avez pas la permission de faire cela")
	end

	local bReturn = SDeliverys:RemoveAllPoints()
	if bReturn then DarkRP.notify(pToolOwner, 0, 5, "Vous avez supprimer tout les points configurés") end

end
