-- oink.industries
-- lua source: addons/opti_gms_911/lua/autorun/client/cl_services.lua
include("sh_services_config.lua")

surface.CreateFont("911_font_36", { font = "DermaDefault", size = 36, weight = 600, bold = true })
surface.CreateFont("911_font_24", { font = "DermaDefault", size = 24, weight = 600, bold = true })
surface.CreateFont("911_font_20", { font = "DermaDefault", size = 20, weight = 600, bold = true })
surface.CreateFont("911_font_18", { font = "DermaDefault", size = 18, weight = 600, bold = true })
surface.CreateFont("911_font_16", { font = "DermaDefault", size = 16, weight = 600, bold = true })
surface.CreateFont("911_font_14", { font = "DermaDefault", size = 14, weight = 600, bold = true })
surface.CreateFont("911_font_11", { font = "DermaDefault", size = 11, weight = 600, bold = true })

-- Cache les Materials pour éviter de les recréer chaque frame
local cachedMaterials = {}
local function GetCachedMaterial(path)
	if not cachedMaterials[path] then
		cachedMaterials[path] = Material(path)
	end
	return cachedMaterials[path]
end

net.Receive("services_location", function(len, ply)
	local Message = net.ReadString()
	local Location = net.ReadVector()
	local Image = net.ReadString()
	local Caller = net.ReadEntity()
	local pad = 100
	local mat = GetCachedMaterial(Image)

	timer.Create("call timer", CONFIG_SERVICES.CoolDown, 1, function() end)

	hook.Add("HUDPaint", "Location", function()
		-- OPTIM : ce hook tourne à chaque frame. Une fois le marqueur expiré
		-- (timer fini) ou l'appelant parti, on retire le hook au lieu de le
		-- laisser tourner indéfiniment dans le vide. Il sera ré-ajouté au
		-- prochain appel reçu.
		if not IsValid(Caller) or not timer.Exists("call timer") then
			hook.Remove("HUDPaint", "Location")
			return
		end

		local dist = Location:Distance(LocalPlayer():GetPos())
		local screenPos = Location:ToScreen()
		local sx, sy = screenPos.x, screenPos.y

		if dist < CONFIG_SERVICES.MaxDistance and dist > CONFIG_SERVICES.MinDistance then
			draw.SimpleText(Caller:GetName() .. ": " .. Message, "911_font_16", sx + 33, sy - 160 + pad + 1, color_black)
			draw.SimpleText(Caller:GetName() .. ": " .. Message, "911_font_16", sx + 32, sy - 160 + pad, color_white)

			local timeLeft = timer.TimeLeft("call timer")
			if timeLeft then
				draw.SimpleText("Expires in: " .. math.Round(timeLeft) .. " seconds", "911_font_16", sx + 33, sy - 140 + pad + 1, color_black)
				draw.SimpleText("Expires in: " .. math.Round(timeLeft) .. " seconds", "911_font_16", sx + 32, sy - 140 + pad, color_white)
			end

			draw.SimpleText(math.Round(dist / 60) .. "m", "911_font_16", sx + 33, sy - 120 + pad + 1, color_black)
			draw.SimpleText(math.Round(dist / 60) .. "m", "911_font_16", sx + 32, sy - 120 + pad, color_white)
		end

		if dist > CONFIG_SERVICES.MinDistance then
			surface.SetDrawColor(color_white)
			surface.SetMaterial(mat)
			local xpos = math.Clamp(sx, 0, ScrW() - 32)
			local ypos = math.Clamp(sy - 162 + pad, 0, ScrH() - 32)
			surface.DrawTexturedRect(xpos, ypos, 32, 32)
		end
	end)
end)

net.Receive("serivces_notification", function(len, ply)
	surface.PlaySound("weapons/ar2/ar2_reload_push.wav")

	local Text = net.ReadString()
	local FrameW = 400

	local Frame = vgui.Create("DFrame")
	Frame:SetSize(FrameW, 40)
	Frame:SetPos(-600, 200)
	Frame:MoveTo(30, 200, 0.3)
	Frame:SetTitle("")
	Frame:ShowCloseButton(false)

	Frame.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.BackgroundColor)
		surface.DrawRect(2, 2, w - 4, h - 4)
		draw.SimpleText(Text, "911_font_16", 5, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	timer.Simple(3.5, function()
		if IsValid(Frame) then
			Frame:MoveTo(-600, 200, 0.3)
			timer.Simple(0.5, function()
				if IsValid(Frame) then Frame:Remove() end
			end)
		end
	end)
end)

net.Receive("services_open", function()
	local senderPos = net.ReadVector()
	ServiceMenu(senderPos)
end)

function ServiceMenu(senderPos)
	local Frame = vgui.Create("DFrame")
	Frame:SetSize(420, 520)
	Frame:Center()
	Frame:SetTitle("")
	Frame:MakePopup()

	local ScrollList = vgui.Create("DScrollPanel", Frame)
	ScrollList:SetPos(0, 60)
	ScrollList:SetSize(Frame:GetWide() + 20, Frame:GetTall() - 60)
	ScrollList.Paint = function() end

	Frame.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.BackgroundColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, 0, w, 40)
		surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
		surface.DrawRect(0, 40, w, 2)
		draw.SimpleText(CONFIG_SERVICES.MenuTitle, "911_font_24", w / 2, 20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local ypos = 0
	local Acceleration = 200

	for k, v in pairs(CONFIG_SERVICES.Settings) do
		local mat = GetCachedMaterial(v.icon)

		local CallPanel = vgui.Create("DPanel", ScrollList)
		CallPanel:SetSize(Frame:GetWide() - 40, 60)
		CallPanel:SetPos(20, ypos)

		local CallButton = vgui.Create("DButton", CallPanel)
		CallButton:SetSize(50, 40)
		CallButton:SetPos(CallPanel:GetWide() - 60, 10)
		CallButton:SetText("")
		CallButton.textXpos1 = CallButton:GetWide() / 2
		CallButton.textXpos2 = -50

		-- OPTIM : le prix est constant, on le formate une seule fois (au lieu
		-- d'appeler DarkRP.formatMoney() à chaque frame dans Paint).
		local priceText = (v.price > 0) and DarkRP.formatMoney(v.price) or "Free"

		CallButton.DoClick = function()
			ServicesCall(k, v.icon, senderPos)
			Frame:Close()
		end

		CallPanel.Paint = function(me, w, h)
			surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
			surface.DrawRect(10, 10, 40, 40)
			surface.SetDrawColor(color_white)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect(14, 14, 32, 32)
			surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
			surface.DrawRect(0, h - 2, w, 2)
			surface.DrawRect(0, 0, w, 2)
			draw.SimpleText(k, "911_font_18", 55, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Currently Online: " .. (v.plyOnline or 0), "911_font_16", 55, 25, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(v.Description, "911_font_16", 55, 40, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		CallButton.Paint = function(me, w, h)
			surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
			surface.DrawRect(0, h - 2, w, 2)
			surface.DrawRect(0, 0, w, 2)

			draw.SimpleText(priceText, "911_font_14", me.textXpos1, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Call", "911_font_18", me.textXpos2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			if not me:IsHovered() then
				if me.textXpos1 > w / 2 then
					me.textXpos1 = me.textXpos1 - Acceleration * FrameTime()
				end
				if me.textXpos2 > -50 then
					me.textXpos2 = me.textXpos2 - Acceleration * FrameTime()
				end
			else
				surface.SetDrawColor(CONFIG_SERVICES.HighlightColor)
				surface.DrawRect(0, 0, w, h)
				if me.textXpos1 < w + 50 then
					me.textXpos1 = me.textXpos1 + Acceleration * FrameTime()
				end
				if me.textXpos2 < w / 2 then
					me.textXpos2 = me.textXpos2 + Acceleration * FrameTime()
				end
			end
		end

		ypos = ypos + 80
	end
end

function ServicesCall(title, image, senderPos)
	local mat = GetCachedMaterial(image)

	local CallFrame = vgui.Create("DFrame")
	CallFrame:SetSize(400, 110)
	CallFrame:Center()
	CallFrame:SetTitle("")
	CallFrame:MakePopup()

	local CallPanel = vgui.Create("DPanel", CallFrame)
	CallPanel:SetSize(CallFrame:GetWide() - 40, 60)
	CallPanel:SetPos(20, 40)

	local TextEntry = vgui.Create("DTextEntry", CallPanel)
	TextEntry:SetPos(55, 20)
	TextEntry:SetSize(CallPanel:GetWide() - 110, 20)
	TextEntry:SetText("")

	local SendButton = vgui.Create("DButton", CallPanel)
	SendButton:SetSize(40, 40)
	SendButton:SetPos(CallPanel:GetWide() - 50, 10)
	SendButton:SetText("")

	SendButton.DoClick = function()
		net.Start("services_request")
		net.WriteVector(senderPos)
		net.WriteString(title)
		net.WriteString(TextEntry:GetValue())
		net.WriteString(image)
		net.SendToServer()
		CallFrame:Close()
	end

	CallFrame.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.BackgroundColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, 0, w, 30)
		surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
		surface.DrawRect(0, 30, w, 2)
		draw.SimpleText(title, "911_font_24", w / 2, 15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	CallPanel.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(10, 10, 40, 40)
		surface.SetDrawColor(color_white)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(14, 14, 32, 32)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, h - 2, w, 2)
		surface.DrawRect(0, 0, w, 2)
	end

	SendButton.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, h - 2, w, 2)
		surface.DrawRect(0, 0, w, 2)
		draw.SimpleText("Call", "911_font_18", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if me:IsHovered() then
			surface.SetDrawColor(CONFIG_SERVICES.HighlightColor)
			surface.DrawRect(0, 0, w, h)
		end
	end

	TextEntry.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(0, 2, w, h - 4)
		draw.SimpleText(TextEntry:GetValue(), "911_font_11", 5, me:GetTall() / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if TextEntry:IsHovered() then
			surface.SetDrawColor(Color(CONFIG_SERVICES.ThemeColor.r, CONFIG_SERVICES.ThemeColor.g, CONFIG_SERVICES.ThemeColor.b, 30))
			surface.DrawRect(0, 0, w, h)
		end
	end
end

-- ============================================================
-- FILE D'ATTENTE DES APPELS (côté service / flic)
-- Un seul popup à la fois ; à la fermeture (accept / decline / expiration)
-- le prochain appel en attente prend automatiquement le relais.
-- ============================================================

local callQueue = {}        -- appels en attente (FIFO)
local activeCallFrame = nil -- popup actuellement affiché

local function ShowNextCall()
	-- Un popup est déjà à l'écran : on attend qu'il se ferme
	if IsValid(activeCallFrame) then return end

	-- Dépile le prochain appel encore valide (émetteur connecté + non expiré)
	local call
	while #callQueue > 0 do
		local c = table.remove(callQueue, 1)
		if IsValid(c.sender) and CurTime() < c.expire then
			call = c
			break
		end
	end
	if not call then return end

	local message  = call.message
	local location = call.location
	local sender   = call.sender
	local image    = call.image

	local mat = GetCachedMaterial(image)
	local x = ScrW()
	local y = ScrH()

	local Frame = vgui.Create("DFrame")
	Frame:SetSize(300, 130)
	Frame:SetPos(x - Frame:GetWide() - 10, y - Frame:GetTall() - CONFIG_SERVICES.PopupYPos)
	Frame:SetTitle("")
	Frame:ShowCloseButton(false)
	activeCallFrame = Frame

	-- Relais : dès que ce popup disparaît (Close, Remove ou expiration),
	-- on libère le créneau et on affiche le suivant à la frame d'après.
	Frame.OnRemove = function()
		if activeCallFrame == Frame then
			activeCallFrame = nil
		end
		timer.Simple(0, ShowNextCall)
	end

	local CallPanel = vgui.Create("DPanel", Frame)
	CallPanel:SetSize(Frame:GetWide() - 40, 60)
	CallPanel:SetPos(20, 40)

	local AcceptButton = vgui.Create("DButton", Frame)
	AcceptButton:SetSize(60, 30)
	AcceptButton:SetPos(Frame:GetWide() - AcceptButton:GetWide() - 85, Frame:GetTall() - AcceptButton:GetTall() - 2)
	AcceptButton:SetText("")

	local DeclineButton = vgui.Create("DButton", Frame)
	DeclineButton:SetSize(60, 30)
	DeclineButton:SetPos(Frame:GetWide() - DeclineButton:GetWide() - 20, Frame:GetTall() - DeclineButton:GetTall() - 2)
	DeclineButton:SetText("")

	local MessageLabel = vgui.Create("DLabel", CallPanel)
	MessageLabel:SetPos(50, 0)
	MessageLabel:SetSize(CallPanel:GetWide() - 50, CallPanel:GetTall())
	MessageLabel:SetFont("911_font_16")
	MessageLabel:SetText(sender:GetName() .. ": " .. message)
	MessageLabel:SetWrap(true)

	DeclineButton.DoClick = function()
		Frame:Close()
	end

	AcceptButton.DoClick = function()
		net.Start("services_accept")
		net.WriteString(message)
		net.WriteVector(location)
		net.WriteString(image)
		net.WriteEntity(sender)
		net.SendToServer()
		Frame:Close()
	end

	Frame.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.BackgroundColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, 0, w, 30)
		surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
		surface.DrawRect(0, 30, w, 2)
		draw.SimpleText("Services", "911_font_24", w / 2, 15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	CallPanel.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.CallPanelColor)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(10, 10, 40, 40)
		surface.SetDrawColor(color_white)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(14, 14, 32, 32)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, h - 2, w, 2)
		surface.DrawRect(0, 0, w, 2)
	end

	AcceptButton.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, h - 2, w, 2)
		surface.DrawRect(0, 0, w, 2)
		draw.SimpleText("Accept", "911_font_18", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if me:IsHovered() then
			surface.SetDrawColor(CONFIG_SERVICES.HighlightColor)
			surface.DrawRect(0, 0, w, h)
		end
	end

	DeclineButton.Paint = function(me, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ImagePanel)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(CONFIG_SERVICES.ThemeColor)
		surface.DrawRect(0, h - 2, w, 2)
		surface.DrawRect(0, 0, w, 2)
		draw.SimpleText("Decline", "911_font_18", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if me:IsHovered() then
			surface.SetDrawColor(CONFIG_SERVICES.HighlightColor)
			surface.DrawRect(0, 0, w, h)
		end
	end

	-- Expiration : on retire le popup quand le temps de vie restant de l'appel
	-- est écoulé (compté depuis sa réception, comme avant), ce qui déclenche
	-- automatiquement le relais via OnRemove.
	local remaining = call.expire - CurTime()
	timer.Simple(remaining, function()
		if IsValid(Frame) then
			Frame:Remove()
		end
	end)
end

net.Receive("services_receive", function()
	local message = net.ReadString()
	local location = net.ReadVector()
	local sender = net.ReadEntity()
	local image = net.ReadString()

	if not IsValid(sender) then return end

	-- On met l'appel en file plutôt que d'empiler une fenêtre de plus.
	-- expire = même durée de vie qu'avant (AutoCloseTime), comptée dès la réception.
	callQueue[#callQueue + 1] = {
		message  = message,
		location = location,
		sender   = sender,
		image    = image,
		expire   = CurTime() + CONFIG_SERVICES.AutoCloseTime,
	}

	ShowNextCall()
end)

net.Receive("services_updatenums", function()
	if not istable(CONFIG_SERVICES.Settings) then return end

	-- OPTIM : on lit simplement les compteurs déjà calculés par le serveur.
	-- Avant, chaque client rebouclait sur player.GetAll() × nbGroupes à chaque
	-- broadcast (toutes les 10s) → coûteux et redondant à 100 joueurs.
	local nGroups = net.ReadUInt(8)
	for i = 1, nGroups do
		local name = net.ReadString()
		local count = net.ReadUInt(16)
		local s = CONFIG_SERVICES.Settings[name]
		if s then s.plyOnline = count end
	end
end)

concommand.Add("services", function()
	ServiceMenu()
end)

