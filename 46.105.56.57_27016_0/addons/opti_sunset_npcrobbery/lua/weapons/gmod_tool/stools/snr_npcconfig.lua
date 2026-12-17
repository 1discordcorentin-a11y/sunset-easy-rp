-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/weapons/gmod_tool/stools/snr_npcconfig.lua
AddCSLuaFile()
TOOL.Category = "Sunset - NPC Robberies"
TOOL.Name = "Configuration"
TOOL.Author = "JoeyyFrench"
TOOL.iState = 0

local bDraw = false
local vecStartPos = nil
local vecEndPos = nil

if CLIENT then 

	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
	}
	language.Add("tool.snr_npcconfig.name", "Configuration des NPCs")
	language.Add("tool.snr_npcconfig.desc", "Ajouter ou supprimer un NPC braquable sur la map")
	language.Add("tool.snr_npcconfig.left", "Clique gauche pour commencer l'ajout d'un nouveau NPC" )
	language.Add("tool.snr_npcconfig.right", "Clique droit pour supprimer le NPC que vous visée" )

end

local matren = Material("debug/debugdrawflatpolygons")
hook.Add("PostDrawOpaqueRenderables", "SNR:PostDrawOpaqueRenderables", function()

	if bDraw then

		render.SetMaterial(matren)
		render.DrawBox(Vector(0, 0, 0), angle_zero, vecStartPos, (isvector(vecEndPos) and vecEndPos or LocalPlayer():GetEyeTrace().HitPos), ColorAlpha(color_white, 100))

	end
		
end)

function TOOL:CreateGhostEntity(sModel)

	if CLIENT and not IsValid(self.eGhost) then

		self.eGhost = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
		self.eGhost:SetModel(sModel)
		self.eGhost:SetMaterial("models/wireframe")
		self.eGhost:SetPos(Vector(0, 0, 0))
		self.eGhost:SetAngles(self:GetOwner():GetAngles())
		self.eGhost:Spawn()
		self.eGhost:Activate()	
		self.eGhost.Ang = self:GetOwner():GetAngles()
		self.eGhost.bNoMove = false
		self.eGhost:SetRenderMode(RENDERMODE_TRANSALPHA)
		self.eGhost:SetColor(color_white)

	end

end

function TOOL:Think()

	if SERVER then return end
	if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

	self:CreateGhostEntity("models/Humans/Group01/male_02.mdl")

	if IsValid(self.eGhost) then
		
		if self.eGhost.bNoMove then return end

		local tTrace = util.TraceLine(util.GetPlayerTrace(self:GetOwner()))

		local angPos = self:GetOwner():GetAimVector():Angle()
		local angPos1 = Angle(0, angPos.yaw + 180, 0) 
		local vecPos = Vector(tTrace.HitPos.X, tTrace.HitPos.Y, tTrace.HitPos.Z)

		self.eGhost:SetPos(vecPos)
		self.eGhost:SetAngles(angPos1)

		self.eGhost:SetModel("models/Humans/Group01/male_02.mdl")

	end
		
end

function TOOL:Holster()

	if CLIENT and IsValid(self.eGhost) then
		self.eGhost:Remove()
	end

end

function TOOL:LeftClick(tTrace)
	
	if SERVER then return end
	if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

	if not IsFirstTimePredicted() then return end

	if self.iState == 0 then
	
		notification.AddLegacy("Faite clique gauche pour placer le NPC", NOTIFY_GENERIC, 5)
		
		timer.Simple(0.1, function()
			self.iState = 1
		end)
		
	elseif self.iState == 1 then
		
		self.eGhost.bNoMove = true

		local angPos = self:GetOwner():GetAimVector():Angle()
		local angPos1 = Angle(0, angPos.yaw + 180, 0) 

		self.eGhost:SetPos(tTrace.HitPos)
		self.eGhost:SetAngles(angPos1)

		notification.AddLegacy("Maintenant, il faut mettre le premier point pour la zone", NOTIFY_GENERIC, 5)

		timer.Simple(0.1, function()
			self.iState = 2
		end)

	elseif self.iState == 2 then

		bDraw = true
		vecStartPos = tTrace.HitPos

		notification.AddLegacy("Maintenant, mettez le dernier point pour la zone", NOTIFY_GENERIC, 5)

		timer.Simple(0.1, function()
			self.iState = 3
		end)

	elseif self.iState == 3 then

		vecEndPos = tTrace.HitPos
		SNR:OpenCreationMenu(self.eGhost:GetPos(), self.eGhost:GetAngles(), {vecStart = vecStartPos, vecEnd = vecEndPos})

		self.eGhost.bNoMove = false

		self.iState = 0
		bDraw = false

		vecStartPos = nil
		vecEndPos = nil
			
	end

end

function TOOL:RightClick(tTrace)

	if CLIENT then return end
	if not SNR.Config.AdminRanks[self:GetOwner():GetUserGroup()] then return end
	
	if not IsFirstTimePredicted() then return end

	if not IsValid(tTrace.Entity) or not tTrace.Entity:GetClass() == "snr_npc" then
		DarkRP.notify(self:GetOwner(), 1, 4, "Vous devez visée un NPC pour le supprimer")
		return
	end

	SNR:RemoveNPC(tTrace.Entity:GetNWInt("SNR:NPCId"), self:GetOwner())

end
