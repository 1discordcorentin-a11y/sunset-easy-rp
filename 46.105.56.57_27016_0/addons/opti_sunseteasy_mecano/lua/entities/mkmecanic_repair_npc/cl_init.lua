-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/entities/mkmecanic_repair_npc/cl_init.lua
include("shared.lua")

surface.CreateFont("MKRepairNPC", { font = "Tahoma", size = 30, weight = 800 })
surface.CreateFont("MKRepairNPCSmall", { font = "Tahoma", size = 22, weight = 600 })
surface.CreateFont("MKRepairMenuTitle", { font = "Tahoma", size = 26, weight = 800 })
surface.CreateFont("MKRepairMenu", { font = "Tahoma", size = 20, weight = 600 })
surface.CreateFont("MKRepairMenuBtn", { font = "Tahoma", size = 19, weight = 700 })

function ENT:Draw()
	-- SUNSET PERF 24/09/2026 : jambes droites (pose figee), pas d'IK des pieds
	if not self.bSansIK then
		self:SetIK(false)
		self.bSansIK = true
	end
	self:DrawModel()
end

-- ---------------------------------------------------------------------
--  Panneau flottant au-dessus du/des PNJ (proche uniquement)
--  [OPTIM] L'original refaisait FindByClass + mesure de texte + couleurs
--  a CHAQUE passe de rendu (2x/frame) : ~0.4 ms/frame mesures a 85 joueurs.
--  Cache des PNJ (2s), geometrie precalculee, passe de profondeur ignoree.
-- ---------------------------------------------------------------------
surface.SetFont("MKRepairNPC")
local TITLE_W = surface.GetTextSize("RÉPARATEUR DE VÉHICULE")
local BOX_W   = math.max(TITLE_W + 70, 320)
local COL_BG    = Color(16, 20, 38, 225)
local COL_BAR   = Color(255, 122, 72)
local COL_TITLE = Color(255, 177, 85)

local npcCache, npcCacheExpire = {}, 0

hook.Add("PostDrawTranslucentRenderables", "MKRepair_Label", function(bDepth, bSky)
	if bDepth or bSky then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local now = RealTime()
	if now >= npcCacheExpire then
		npcCacheExpire = now + 2
		npcCache = ents.FindByClass("mkmecanic_repair_npc")
	end
	if #npcCache == 0 then return end

	local plyPos = ply:GetPos()
	local yaw = ply:EyeAngles().y - 90

	for _, npc in ipairs(npcCache) do
		if IsValid(npc) and plyPos:DistToSqr(npc:GetPos()) <= 400 * 400 then
			local pos = npc:GetPos() + npc:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(npc, 84) or 84)

			cam.Start3D2D(pos, Angle(0, yaw, 90), 0.1)
				draw.RoundedBox(10, -BOX_W / 2, -56, BOX_W, 104, COL_BG)
				draw.RoundedBox(10, -BOX_W / 2, -56, BOX_W, 6, COL_BAR)
				draw.SimpleText("RÉPARATEUR DE VÉHICULE", "MKRepairNPC", 0, -22, COL_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Appuyez sur E", "MKRepairNPCSmall", 0, 24, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end)

-- ---------------------------------------------------------------------
--  Menu de réparation
-- ---------------------------------------------------------------------
local function money(v)
	return (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(v)) or (string.Comma(v) .. "$")
end

local function OpenRepairMenu(npc, price, vehs)
	if IsValid(MKRepairFrame) then MKRepairFrame:Remove() end

	local rowH = 58
	local h = 120 + math.max(#vehs, 1) * (rowH + 6)
	h = math.min(h, 520)

	local frame = vgui.Create("DFrame")
	frame:SetSize(430, h)
	frame:Center()
	frame:SetTitle("")
	frame:ShowCloseButton(false)
	frame:MakePopup()
	frame.Paint = function(self, w, hh)
		draw.RoundedBox(12, 0, 0, w, hh, Color(14, 18, 34, 250))
		draw.RoundedBox(12, 0, 0, w, 6, Color(255, 122, 72))
		draw.SimpleText("RÉPARATEUR DE VÉHICULE", "MKRepairMenuTitle", 20, 26, Color(255, 177, 85), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Prix : " .. money(price), "MKRepairMenu", 20, 54, Color(200, 205, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	MKRepairFrame = frame

	-- Bouton fermer
	local close = vgui.Create("DButton", frame)
	close:SetText("")
	close:SetSize(28, 28)
	close:SetPos(frame:GetWide() - 38, 14)
	close.Paint = function(self, w, hh)
		draw.RoundedBox(6, 0, 0, w, hh, self:IsHovered() and Color(255, 93, 108) or Color(40, 46, 70))
		draw.SimpleText("X", "MKRepairMenu", w / 2, hh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	close.DoClick = function() frame:Remove() end

	local list = vgui.Create("DScrollPanel", frame)
	list:SetPos(14, 80)
	list:SetSize(frame:GetWide() - 28, frame:GetTall() - 94)

	if #vehs == 0 then
		local lbl = vgui.Create("DLabel", list)
		lbl:Dock(TOP)
		lbl:SetTall(40)
		lbl:SetText("Aucun véhicule à proximité.")
		lbl:SetFont("MKRepairMenu")
		lbl:SetContentAlignment(5)
		return
	end

	for i, data in ipairs(vehs) do
		local veh, hp, name = data.veh, data.hp, data.name
		if not IsValid(veh) then continue end

		local row = vgui.Create("DPanel", list)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, 6)
		row:SetTall(rowH)
		row.Paint = function(self, w, hh)
			draw.RoundedBox(8, 0, 0, w, hh, Color(24, 29, 52))
			draw.SimpleText(name ~= "" and name or ("Véhicule " .. i), "MKRepairMenu", 14, 16, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			-- barre de vie
			local col = (hp >= 100 and Color(46, 230, 168)) or (hp >= 40 and Color(255, 194, 75)) or Color(255, 93, 108)
			draw.SimpleText("État : " .. hp .. "%", "MKRepairMenu", 14, 40, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local btn = vgui.Create("DButton", row)
		btn:SetText("")
		btn:SetSize(150, 38)
		btn:Dock(RIGHT)
		btn:DockMargin(0, 10, 10, 10)

		local repaired = hp >= 100
		btn.Paint = function(self, w, hh)
			local c
			if repaired then
				c = Color(40, 46, 70)
			else
				c = self:IsHovered() and Color(255, 138, 90) or Color(255, 122, 72)
			end
			draw.RoundedBox(8, 0, 0, w, hh, c)
			draw.SimpleText(repaired and "En bon état" or ("Réparer " .. money(price)), "MKRepairMenuBtn", w / 2, hh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		btn:SetEnabled(not repaired)
		btn.DoClick = function()
			if not IsValid(npc) or not IsValid(veh) then frame:Remove() return end
			net.Start("MKRepair_Do")
			net.WriteEntity(npc)
			net.WriteEntity(veh)
			net.SendToServer()
			frame:Remove()
		end
	end
end

net.Receive("MKRepair_OpenMenu", function()
	local npc = net.ReadEntity()
	local price = net.ReadUInt(32)
	local count = net.ReadUInt(8)

	local vehs = {}
	for i = 1, count do
		local veh = net.ReadEntity()
		local name = net.ReadString()
		local hp = net.ReadUInt(7)
		vehs[#vehs + 1] = { veh = veh, name = name, hp = hp }
	end

	OpenRepairMenu(npc, price, vehs)
end)

