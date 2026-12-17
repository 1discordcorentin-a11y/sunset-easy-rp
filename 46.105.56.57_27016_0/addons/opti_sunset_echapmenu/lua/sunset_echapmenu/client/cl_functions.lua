-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/client/cl_functions.lua
-- Open the echap menu
function SEchap:Open()

	self:Close(true)

	-- L'animation d'ouverture (fade + pop) est jouée par le JS du DHTML
	-- (ou par le SUI.Menu en version Lua, cf. cl_interface_lua.lua)
	self.vFrame = self:Create()

end

-- Close the echap menu (anim JS puis suppression du panel)
function SEchap:Close(bForce)

	local vFrame = self.vFrame
	if not IsValid(vFrame) then return end

	if bForce then
		return vFrame:Remove()
	end

	-- Version Lua (clients 32 bits) : fondu du SUI.Menu puis suppression
	if vFrame.bSunsetLua then
		return vFrame:Close()
	end

	if vFrame.bClosing then return end
	vFrame.bClosing = true

	-- L'avatar est un panel Lua dessiné AU-DESSUS du HTML : il ne suit pas le
	-- fondu JS, on le retire donc dès le début de la fermeture pour qu'il ne
	-- reste pas affiché seul pendant/après la disparition du menu.
	if IsValid(vFrame.vAvatarPanel) then
		vFrame.vAvatarPanel:Remove()
	end

	if IsValid(vFrame.vHTML) then
		vFrame.vHTML:QueueJavascript("window.SEchapClose && SEchapClose();")
	end

	timer.Simple(0.25, function()
		if IsValid(vFrame) then vFrame:Remove() end
	end)

end

-- Activate the echap menu
function SEchap:Activate()

	-- Version Lua (clients 32 bits) : Échap ferme d'abord le menu Lua du
	-- dessus (F4, boutique, confirmation AFK... ou ce menu lui-même, inscrit
	-- dans SunsetUI.tOpen) au lieu d'empiler le menu Échap par-dessus.
	if SunsetUI and SunsetUI.UseLua() then

		if SunsetUI.CloseTop() then return end

		-- Menu HTML encore ouvert (convar changée en cours de partie)
		if IsValid(self.vFrame) and not self.vFrame.bSunsetLua and not self.vFrame.bClosing then
			return self:Close()
		end

		return self:Open()

	end

	if IsValid(self.vFrame) then
		self:Close()
	else
		self:Open()
	end

end

