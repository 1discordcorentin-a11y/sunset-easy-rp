-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/weapons/gmod_tool/stools/mkfishs_config.lua
AddCSLuaFile()
TOOL.Category = "MKProd - Pèche"
TOOL.Name = "Zone Config"
TOOL.Author = "JoeyyFrench"
TOOL.iToolState = 1
TOOL.iCooldown = 0

if CLIENT then 

	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
        { name = "reload" }
	}
	
	language.Add("tool.mkfishs_config.name", "Zones Configuration")
	language.Add("tool.mkfishs_config.desc", "Configurer les zones de pèches sur le serveur")
	language.Add("tool.mkfishs_config.left", "Clique gauche pour commencer une nouvelle zone" )
	language.Add("tool.mkfishs_config.right", "Clique droit pour supprimer la zone visée" )
    language.Add("tool.mkfishs_config.reload", "Appuyez sur R pour effacer toutes les zones" )

end

function TOOL:Deploy()
end

function TOOL:Holster()

	if CLIENT and MKFishs.tToolConfig.bShouldDrawBox then
		MKFishs.tToolConfig.bShouldDrawBox = false
	end

end

function TOOL:LeftClick(tTrace)

	if SERVER then return end

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if not MKFishs.Config.AdminRanks[LocalPlayer():GetUserGroup()] then
		return notification.AddLegacy("Vous n'avez pas les permissions requises afin d'utiliser ce tool", 1, 5)
	end

	if self.iToolState == 1 then

		notification.AddLegacy("Debut de la configuration d'une nouvelle zone", 0, 5)
		notification.AddLegacy("Vous devez positionner le premier point de cette zone", 0, 5)

		self.iToolState = 2

	elseif self.iToolState == 2 then

		notification.AddLegacy("Vous devez positionner le point finale de cette zone", 0, 5)

		MKFishs.tToolConfig.bShouldDrawBox = true
		MKFishs.tToolConfig.vecStartPos = tTrace.HitPos

		self.iToolState = 3

	elseif self.iToolState == 3 then

		notification.AddLegacy("Faite 'Clique gauche' dans le vide afin de valider cette nouvelle zone", 0, 5)
		notification.AddLegacy("Si vous souhaitez l'annuler, faite 'Clique droit' dans le vide ou changez d'arme", 0, 5)

		MKFishs.tToolConfig.bShouldDrawBox = true
		MKFishs.tToolConfig.vecEndPos = tTrace.HitPos

		self.iToolState = 4

	elseif self.iToolState == 4 then

		net.Start("MKFishs:ActionsTool")
			net.WriteUInt(1, 8)
			net.WriteVector(MKFishs.tToolConfig.vecStartPos)
			net.WriteVector(MKFishs.tToolConfig.vecEndPos)
		net.SendToServer()

	end

end

function TOOL:RightClick(tTrace)

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if CLIENT then
	
		if not MKFishs.Config.AdminRanks[LocalPlayer():GetUserGroup()] then
			return notification.AddLegacy("Vous n'avez pas les permissions requises afin d'utiliser ce tool", 1, 5)
		end
	
		if self.iToolState == 4 then
			
			notification.AddLegacy("Annulation de la configuration de la zone", 0, 5)

			MKFishs.tToolConfig.bShouldDrawBox = false
			MKFishs.tToolConfig.vecStartPos = nil
			MKFishs.tToolConfig.vecEndPos = nil

			self.iToolState = 1

		end

	end

end

function TOOL:Reload(tTrace)

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if CLIENT then return end

	if not MKFishs.Config.AdminRanks[self:GetOwner():GetUserGroup()] then
		return DarkRP.notify(self:GetOwner(), 1, 5, "Vous n'avez pas les permissions requises afin d'utiliser ce tool")
	end

	local bReturn = MKFishs:RemoveAllZones()
	if bReturn then
		DarkRP.notify(self:GetOwner(), 0, 5, "Toutes les zones de pèches ont été supprimées")
	else
		DarkRP.notify(self:GetOwner(), 1, 5, "Aucune zone de pèche à supprimer")
	end

end
