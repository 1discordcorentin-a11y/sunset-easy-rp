-- oink.industries
-- lua source: addons/gms_gprotect_1.12.98/lua/g_protect/client/cl_gprotect.lua
gProtect = gProtect or {}
gProtect.TouchPermission = gProtect.TouchPermission or {}
gProtect.LoadedModules = gProtect.LoadedModules or {}
gProtect.CachedPlayers = gProtect.CachedPlayers or {}
gProtect.NetworkOwnershipQueue = gProtect.NetworkOwnershipQueue or {}

local highLighted = {}
local highlightedPlys = {}

local function doPlayerAction(ply, channel, int)
	net.Start("gP:Networking")
	net.WriteUInt(1, 2)
	net.WriteUInt(channel, 2)
	net.WriteUInt(int, 3)
	if ply then
		net.WriteEntity(ply)
	end
	net.SendToServer()
end

local generalActions = {
	["ghost-everyones-props"] = {zpos = -99, option = function() doPlayerAction(nil, 2, 1) end},
	["freeze-everyones-props"] = {zpos = -98, option = function() doPlayerAction(nil, 2, 2) end},
	["remove-disconnected-entities"] = {zpos = -97, option = function() doPlayerAction(nil, 2, 3) end}
}

local cmds = {
	["gprotect_ghostprops"] = function() doPlayerAction(nil, 2, 1) end,
	["gprotect_freezeprops"] = function() doPlayerAction(nil, 2, 2) end,
	["gprotect_removedisc_props"] = function() doPlayerAction(nil, 2, 3) end,
}

for k,v in pairs(cmds) do
	concommand.Add(k, v)
end

local playerActions = {
	[1] = {name = "ghost-props", option = function(ply) doPlayerAction(ply, 1, 3) end},
	[2] = {name = "freeze-props", option = function(ply) doPlayerAction(ply, 1, 1) end},
	[3] = {name = "remove-props", option = function(ply) doPlayerAction(ply, 1, 2) end},
	[4] = {name = "remove-entities", option = function(ply) doPlayerAction(ply, 1, 4) end}
}

local function openSettingsMenu()
	local gprotect_menu = vgui.Create("SFrame")
	:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "title"))
	:SetSize(slib.getScaledSize(gProtect.config.FrameSize.x, "x"),slib.getScaledSize(gProtect.config.FrameSize.y, "y"))
    :Center()
    :addCloseButton()
	:MakePopup()

	for k, v in pairs(gProtect.config.modules) do
		local _, tab = gprotect_menu:addTab(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k), "gprotect/tabs/"..k..".png")
		tab:SetZPos(gProtect.config.ModuleCoordination[k])

		if isfunction(gProtect.config.ModuleShouldDisplay[k]) and gProtect.config.ModuleShouldDisplay[k]() == false then
			tab:SetVisible(false)
		end
		
		local scroller = vgui.Create("SScrollPanel", tab:getFrame())
		:Dock(FILL)

		scroller:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))

		for option, data in pairs(v) do

			if gProtect.LoadedModules[k] and gProtect.LoadedModules[k][option] ~= nil then
				data = gProtect.LoadedModules[k][option]
			else
				data = gProtect.config.modules[k][option]
			end

			if data == nil then continue end
			if isbool(gProtect.config.modules[k][option]) then data = tobool(data) end
			local setting = vgui.Create("SStatement", scroller)
            local _, element = setting:SetZPos(gProtect.config.sortOrders[k][option])
			:addStatement(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k.."_"..option), data)

			local statement = slib.getStatement(data)

			if statement == "int" then
				if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] and gProtect.config.valueRules[k][option].intLimit then
					element:SetMin(gProtect.config.valueRules[k][option].intLimit.min)
					element:SetMax(gProtect.config.valueRules[k][option].intLimit.max)
				end
			end

			if statement == "table" then
					element.onElementOpen = function(s)
						if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then slib.notify(gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, "insufficient-permission")) s:Remove() return end
						local tbl
						if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] and gProtect.config.valueRules[k][option].tableAlternatives then
							tbl = gProtect.config.valueRules[k][option].tableAlternatives
							if isfunction(gProtect.config.valueRules[k][option].tableAlternatives) then
								tbl = gProtect.config.valueRules[k][option].tableAlternatives()
							end
						end

						s:addSuggestions(tbl)
						s:sortValues(s.viewer)
						s:sortValues(s.suggestions)
						s:addEntry()
						s:addSearch(s.viewbox, s.viewer)
						s:addSearch(s.suggestionbox, s.suggestions)
						s:setIdentifiers(k, option)
						if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] then
							if gProtect.config.valueRules[k][option].toggleableValue then
								s:setToggleable(k, option, gProtect.config.valueRules[k][option].toggleableValue)
							end

							if gProtect.config.valueRules[k][option].onlymodifytable then
								s:setOnlyModifyTable(true)
							end

							if gProtect.config.valueRules[k][option].undeleteableTable then
								s:setundeleteableTable(k, option, gProtect.config.valueRules[k][option].undeleteableTable)
							end

							if gProtect.config.valueRules[k][option].addRules then
								s:setAddRules(gProtect.config.valueRules[k][option].addRules)
							end

							if gProtect.config.valueRules[k][option].tableDeletable then
								s:setTableDeletable(true)
							end

							if gProtect.config.valueRules[k][option].customTable == "int" then
								s:setCustomValues(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "submit"), slib.getLang("gprotect", gProtect.config.SelectedLanguage, "input_number"), true)
							end
						end

						s.OnRemove = function()
							if s.modified then
								element.onValueChange(s.viewer.tbl)
							end
						end
					end

			end
			
			element.onValueChange = function(value)
				if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then slib.notify(gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, "insufficient-permission")) return false end

				net.Start("gP:Networking")
				net.WriteUInt(3, 2)
				net.WriteString(k)
				net.WriteString(option)

				local statement = slib.getStatement(value)

				if statement == "bool" then
					net.WriteBool(value)
				elseif statement == "int" then
					net.WriteInt(value, 18)
				elseif statement == "color" or statement == "table" then
					value = util.Compress(util.TableToJSON(value))
					net.WriteUInt(#value, 32)
					net.WriteData(value, #value)
				end
				
				net.SendToServer()
			end

			local tooltip = slib.getLang("gprotect", gProtect.config.SelectedLanguage, k.."_"..option.."_tooltip")

			if tooltip then
				slib.createTooltip(tooltip, setting)
			end
		end
		
		if k ~= "general" then
			local search = vgui.Create("SSearchBar", tab:getFrame())
			search:addIcon()
			
			search.entry.onValueChange = function(newval)
				for k,v in pairs(scroller:GetCanvas():GetChildren()) do
					if !v.name then continue end
					if !string.find(string.lower(v.name), string.lower(newval)) then
						v:SetVisible(false)
					else
						v:SetVisible(true)
					end
		
					scroller:GetCanvas():InvalidateLayout(true)
				end
			end
		end
	end

	gprotect_menu:setActiveTab(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "general"))

	local generalScroller = gprotect_menu.tab[slib.getLang("gprotect", gProtect.config.SelectedLanguage, "general")]:GetChildren()[1]

	local player_list = vgui.Create("SListPanel", generalScroller)
	player_list:SetZPos(-100)
    player_list:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "player-list"))
    :addSearchbar()
	:SetZPos(-200)

	for k, v in ipairs(playerActions) do
		player_list:addButton(slib.getLang("gprotect", gProtect.config.SelectedLanguage, v.name), function(s)
			if !s.selected or !IsValid(s.selected) then return end
			v.option(s.selected)
		end)
	end

	player_list:addButton(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents"), function(s)
		if !s.selected or !IsValid(s.selected) then return end
		highlightedPlys[s.selected] = !highlightedPlys[s.selected]
		for k,v in pairs(ents.GetAll()) do
			if gProtect.GetOwner(v) == s.selected then
				if highlightedPlys[s.selected] then
					table.insert(highLighted, v)
				else
					table.RemoveByValue(highLighted, v)
				end
			end
		end
	end,
    function(s, bttn)
        if !s.selected or !IsValid(s.selected) then
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents"))    
        return end
		if highlightedPlys[s.selected] then 
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "unhighlight-ents")) 
        else 
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents")) 
        end
    end)

    for k,v in ipairs(player.GetAll()) do
        if v:IsBot() then continue end
        player_list:addEntry(v)
	end
	
	for k,v in pairs(generalActions) do
		local action = vgui.Create("SStatement", generalScroller)
		local _, element = action:SetZPos(v.zpos)
		:addStatement(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k), v.option)
	end
end

local ent

timer.Create("gP:updateLookAt", .05, 0, function()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local detected

	local trace = ply:GetEyeTraceNoCursor()
	local foundent = trace and trace.Entity

	if foundent and IsValid(foundent) and !foundent:IsPlayer() then
		detected = foundent
	elseif !gProtect.config.DisableOwnershipRayDetection then
		local raytrace = ents.FindAlongRay(trace.StartPos, trace.HitPos)
		if raytrace then
			for k, v in ipairs(raytrace) do
				if !IsValid(v) or v:IsWeapon() or v:IsPlayer() or gProtect.config.IgnoreEntitiesHUD[v] then continue end
				
				detected = v
			end
		end
	end

	ent = detected
end)

hook.Add("OnEntityCreated", "gP:CachePlayerNames", function(ent)
	if ent:IsPlayer() then
		gProtect.CachedPlayers[ent:SteamID()] = ent:Nick()
	end

	timer.Simple(.1, function()
		if highlightedPlys[gProtect.GetOwner(ent)] then
			table.insert(highLighted, ent)
		end
	end)
end )

local permissionColor = slib.getTheme("successcolor")

// SUNSET PERF 29/10/2026 : capture joueur du 28/10 23h47 : gP:EntInfo 96 Ko/s et 0,077 ms par image. A chaque
// image, slib.getTheme copiait 3 couleurs (table.Copy : table neuve + metatable + hash agrandi 3 fois),
// slib.lerpColor en copiait une 4e et slib.getLang creait une table {...}. Memes calculs ici, faits dans
// des tables reutilisees (le resultat est lu tout de suite par le dessin) : memes valeurs, meme ordre.
// Seulement si ces 4 fonctions sont bien celles de slib (empreinte de leur code relu dans
// slib/sh_util.lua) ; sinon elles sont appelees telles quelles, comme avant.
local tSlibEmpreintes = {
	getLang = "323:1507329813",
	createFont = "467:3514032308",
	lerpColor = "545:3529319389",
	getTheme = "250:649182364",
}

// Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans les espaces)
local function gP_empreinte(fn)
	if !isfunction(fn) then return end
	local info = debug.getinfo(fn, "S")
	if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
	local sChemin = info.source:sub(2)
	local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
	local sTexte = (sLua and file.Read(sLua, "LUA")) or file.Read(sChemin, "LUA") or file.Read(sChemin, "GAME")
	if !sTexte then return end
	local t, i = {}, 0
	for sLigne in (sTexte .. "\n"):gmatch("(.-)\n") do
		i = i + 1
		if i > info.lastlinedefined then break end
		if i >= info.linedefined then t[#t + 1] = sLigne end
	end
	local s, h = table.concat(t):gsub("%s", ""), 0
	for k = 1, #s do h = (h * 31 + s:byte(k)) % 4294967296 end
	return #s .. ":" .. h
end

local tSlibVerifiees = setmetatable({}, { __mode = "k" }) // [fonction] = empreinte bonne ou non
local fOkLang, fOkFont, fOkLerp, fOkTheme // dernieres fonctions verifiees bonnes
local function gP_slibOrigine()
	if !slib then return false end
	local fLang, fFont, fLerp, fTheme = slib.getLang, slib.createFont, slib.lerpColor, slib.getTheme
	if fLang ~= nil and fLang == fOkLang and fFont == fOkFont and fLerp == fOkLerp and fTheme == fOkTheme then return true end
	for sNom, sEmpreinte in pairs(tSlibEmpreintes) do
		local fn = slib[sNom]
		if !isfunction(fn) then return false end
		local b = tSlibVerifiees[fn]
		if b == nil then
			b = gP_empreinte(fn) == sEmpreinte
			tSlibVerifiees[fn] = b
		end
		if !b then return false end
	end
	fOkLang, fOkFont, fOkLerp, fOkTheme = fLang, fFont, fLerp, fTheme
	return true
end

// = slib.getTheme(sVar, iOffset), dans tDst au lieu d'une copie neuve
local function gP_theme(tDst, sVar, iOffset)
	local val = slib.theme[sVar]
	if !istable(val) then return val end

	for k, v in pairs(val) do
		if istable(v) then return slib.getTheme(sVar, iOffset) end // copie profonde : on laisse faire slib
	end

	for k in pairs(tDst) do
		if val[k] == nil then tDst[k] = nil end
	end
	local mt = debug.getmetatable(val)
	if debug.getmetatable(tDst) ~= mt then setmetatable(tDst, mt) end

	for k, v in pairs(val) do
		tDst[k] = v
	end

	if iOffset then
		for k, v in pairs(tDst) do
			tDst[k] = v + iOffset
		end

		if tDst.r and tDst.g and tDst.b and tDst.a then
			for k, v in pairs(tDst) do
				tDst[k] = math.Clamp(v, 0, 255)
			end
		end
	end

	return tDst
end

// = slib.lerpColor(sId, tWanted) ; tWanted n'est que lu (slib en faisait une copie)
local function gP_lerpColor(sId, tWanted)
	local tCached = slib.colorCached[sId]
	if !tCached or !istable(tWanted) then return slib.lerpColor(sId, tWanted) end

	local multiplier = 1
	local basespeed = (RealFrameTime() * 3)
	local speed = basespeed * multiplier

	if minspeed then speed = minspeed > speed and minspeed or speed end

	for k,v in pairs(tCached) do
		local percentageleft = math.abs(tWanted[k] - v)

		tCached[k] = math.Approach(v, tWanted[k], speed * percentageleft)
	end

	return tCached
end

local tColSuccess, tColFail, tColText, tMargin = {}, {}, {}, {}

hook.Add("HUDPaint", "gP:EntInfo", function()
	if !gProtect.config.EnableOwnershipHUD or !ent or !IsValid(ent) then return end
	local ply = LocalPlayer()

	local bSlib = gP_slibOrigine()

	local info = gProtect.GetOwner(ent)
	if !info then
		local result = gProtect.GetOwnerString(ent)
		info = string.sub(result, 1, 5) == "STEAM" and "Disconnected" or "World"
	end

	if isstring(info) then
		local translation
		if bSlib then
			// = slib.getLang("gprotect", langue, id) sans argument de format
			local addon, lang, id = "gprotect", gProtect.config.SelectedLanguage, string.lower(info)
			translation = slib.lang[addon] and slib.lang[addon][lang] and slib.lang[addon][lang][id]
			if !translation then translation = slib.lang[addon] and slib.lang[addon]["en"] and slib.lang[addon]["en"][id] or id end
		else
			translation = slib.getLang("gprotect", gProtect.config.SelectedLanguage, string.lower(info))
		end
		if !translation then return end
		info = translation
		local cachedPly = gProtect.CachedPlayers[gProtect.GetOwnerString(ent)]

		if cachedPly then
			info = info.." ("..cachedPly..")"
		end
	end

	if !bSlib then
		local wantedcolor = gProtect.HandlePermissions(ply, ent) and slib.getTheme("successcolor", -60) or slib.getTheme("failcolor", -60)
		draw.SimpleTextOutlined( !isstring(info) and info:Nick() or info, slib.createFont("Roboto", 16), slib.getTheme("margin"), ScrH() * .5, slib.getTheme("textcolor"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, slib.lerpColor("gP:PermissionDisplay", wantedcolor))
		return
	end

	local wantedcolor = gProtect.HandlePermissions(ply, ent) and gP_theme(tColSuccess, "successcolor", -60) or gP_theme(tColFail, "failcolor", -60)
	local sFont = "slib.Roboto16.500" // = slib.createFont("Roboto", 16), une fois la police creee
	if !slib.cachedFonts[sFont] then sFont = slib.createFont("Roboto", 16) end
	draw.SimpleTextOutlined( !isstring(info) and info:Nick() or info, sFont, gP_theme(tMargin, "margin"), ScrH() * .5, gP_theme(tColText, "textcolor"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, gP_lerpColor("gP:PermissionDisplay", wantedcolor))
end)

net.Receive("gP:Networking", function()
	local action = net.ReadUInt(2)

	if action == 0 then
		local data = net.ReadString()
		data = util.JSONToTable(data)
	
		local exclusive = net.ReadString()

		gProtect.TouchPermission[exclusive] = data
	elseif action == 1 then
		local len = net.ReadUInt(32)
		local data = net.ReadData(len)
		local module = net.ReadString()
		
		data = util.JSONToTable(util.Decompress(data))
		if module and module ~= "" then
			gProtect.LoadedModules[module] = gProtect.LoadedModules[module] or {}

			for k,v in pairs(data) do
				gProtect.LoadedModules[module][k] = v
			end
		else
			gProtect.LoadedModules = data
		end

		hook.Run("gP:ConfigUpdated", module)
	elseif action == 2 then
		local entIndex = net.ReadUInt(14)
		local owner = net.ReadString()

		owner = owner != "" and owner or nil

		local ent = Entity(entIndex)

		if IsValid(ent) then
			ent.gPOwner = owner
			gProtect.NetworkOwnershipQueue[entIndex] = nil
		else
			gProtect.NetworkOwnershipQueue[entIndex] = owner
		end	
	end
end)

hook.Add("OnEntityCreated", "gP:EntOwnershipQueue", function(ent)
	if !IsValid(ent) then return end

	local entIndex = ent:EntIndex()
	local owner = gProtect.NetworkOwnershipQueue[entIndex]

	if owner then
		ent.gPOwner = owner

		gProtect.NetworkOwnershipQueue[entIndex] = nil
	end
end)

local grn_col = Color(0, 200, 0)

hook.Add("PreDrawHalos", "gP:HighLightPlyEnts", function()
	halo.Add(highLighted, grn_col, 5, 5, 2)
end)

concommand.Add("gprotect_settings", function( ply, cmd, args )
	if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") and !gProtect.HasPermission(LocalPlayer(), "gProtect_DashboardAccess") then return end
	if !gProtect.InitialLoaded then gProtect.InitialLoaded = true RunConsoleCommand("say", "!gprotect") return end

    openSettingsMenu()
end)
