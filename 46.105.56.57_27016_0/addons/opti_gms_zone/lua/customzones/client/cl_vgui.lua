-- oink.industries
-- lua source: addons/opti_gms_zone/lua/customzones/client/cl_vgui.lua
// Multiple Customizable Zone Areas
// The Commander
--------------------------------------------------------
function CZ_ShowMenu( ply, com, args )
	if IsValid(czmenu) then czmenu:Remove() end
	czmenu = vgui.Create( "cz_zonemenu" )
	czmenu:MakePopup()
end

concommand.Add("CZ_Options", function(ply)
	if ply:IsModerator()then
		if IsValid(czmenu) then czmenu:Remove() end
		czmenu = vgui.Create( "cz_zonemenu" )
		czmenu:MakePopup()
	else
		if IsValid(OptionsMenu) then OptionsMenu:Remove() end
		OptionsMenu = vgui.Create("cz_optionsmenu")
		OptionsMenu:MakePopup()
	end
end)
--[[
	Zone Edit Menu
]]--

local PANEL = {}

function PANEL:Init()
	self:SetSize( 800, 600 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("Custom Zones - Zone Edit Tool")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	self.selected = 0
	local t_panel = vgui.Create( "DPanel", self )
	t_panel:SetHeight( 38 )
	t_panel:Dock( TOP )
	t_panel:DockMargin( 4, 4, 4, 4 )
	t_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, t_panel:GetWide(), t_panel:GetTall() )
	end
	local btn_create = vgui.Create( "menu_button", t_panel )
	btn_create:SetText( "CREATE ZONE" )
	btn_create:DockMargin( 4, 4, 0, 4 )
	btn_create:Dock( LEFT )
	btn_create.OnMousePressed = function()
		if IsValid(czcreatemenu) then czcreatemenu:Remove() end
		czcreatemenu = vgui.Create( "cz_createzone" )
		czcreatemenu:MakePopup()
	end
	
	local btn_options = vgui.Create( "menu_button", t_panel )
	btn_options:SetText( "Options" )
	btn_options:DockMargin( 0, 4, 4, 4 )
	btn_options:Dock( RIGHT )
	btn_options.OnMousePressed = function()
		CZ_ShowOptions()
	end
	
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 0, 0, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
		for k, v in pairs(Zones) do
		draw.DrawText(self.toptext or "", "Menu1", r_panel:GetWide() / 2, 5, Color( v.TopTextColour.r, v.TopTextColour.g, v.TopTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		draw.DrawText(self.printname or "", "Menu2", r_panel:GetWide() / 2, 15, Color( v.MiddleTextColour.r, v.MiddleTextColour.g, v.MiddleTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		draw.DrawText(self.bottomtext or "", "Menu1", r_panel:GetWide() / 2, 35, Color( v.BottomTextColour.r, v.BottomTextColour.g, v.BottomTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		end
		
		if self.selected ~= 0 then
			draw.DrawText("Top Text", "Menu3", 5, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Name", "Menu3", 5, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Bottom Text", "Menu3", 5, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Text Glow", "Menu3", 5, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 5, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Music", "Menu3", 5, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("e.g. music/hl2_song29.mp3", "Menu4", 80, 210, Color(230,230,230,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Music Duration", "Menu3", 5, 250, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("e.g. 120", "Menu4", 140, 250, Color(230,230,230,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Start Position", "Menu3", 250, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("X:", "Menu3", 250, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Y:", "Menu3", 330, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Z:", "Menu3", 410, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone End Position", "Menu3", 250, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("X:", "Menu3", 250, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Y:", "Menu3", 330, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Z:", "Menu3", 410, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Gravity Zone", "Menu3", 250, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 147, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Admin Only", "Menu3", 250, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("VIP Only", "Menu3", 350, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("God Mode", "Menu3", 450, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 450, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Death Zone", "Menu3", 250, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 227, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Death Zone Silent", "Menu3", 350, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 227, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Restore Max Health", "Menu3", 250, 250, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 267, Color(210,210,210,255), TEXT_ALIGN_LEFT)

			draw.DrawText("Cant Spawn Props", "Menu3", 250, 290, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 307, Color(210,210,210,255), TEXT_ALIGN_LEFT)

			draw.DrawText("Disable Weapons", "Menu3", 350, 290, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 307, Color(210,210,210,255), TEXT_ALIGN_LEFT)
		end
	end
	local l_panel = vgui.Create( "DScrollPanel", self )
	l_panel:SetWidth( 200 )
	l_panel:Dock( LEFT )
	l_panel:DockMargin( 4, 0, 4, 4 )
	l_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, l_panel:GetWide(), l_panel:GetTall() )
	end
	
	for k, v in pairs(Zones) do
		local zone_button = vgui.Create( "DPanel", l_panel )
		zone_button:SetHeight( 30 )
		zone_button.Paint = function()
			if not ( self.selected == k ) then
				surface.SetDrawColor( 80, 80, 80, 210 )
			else
				surface.SetDrawColor( 80, 110, 80, 210 )
			end
			surface.DrawRect( 0, 0, zone_button:GetWide(), zone_button:GetTall() )
			draw.DrawText(k, "Menu1", zone_button:GetWide() / 2, 7, Color(210,210,210,255), TEXT_ALIGN_CENTER)
		end
		zone_button.OnMousePressed = function()
			self.selected = k
			self.toptext = v.TopText
			self.printname = v.PrintName
			self.bottomtext = v.BottomText
			
			if IsValid(self.arbutton) then self.arbutton:Remove() end
			self.arbutton = vgui.Create( "menu_button", r_panel )
			self.arbutton:SetText( "Remove" )
			self.arbutton:SetPos( r_panel:GetWide() - self.arbutton:GetWide() - 10, r_panel:GetTall() - 40 )
			self.arbutton.OnMousePressed = function()
				print( "Removing Zone: " .. self.selected )
				RemoveZone( self.selected )
				self:Remove()
			end
			
			if IsValid(self.savebutton) then self.savebutton:Remove() end
			self.savebutton = vgui.Create( "menu_button", r_panel )
			self.savebutton:SetPos( 5, r_panel:GetTall() - 40 )
			self.savebutton:SetText( "SAVE" )
			self.savebutton.OnMousePressed = function()
				local StartPos = Vector( tonumber( self.startposxtextbox:GetValue() ), tonumber( self.startposytextbox:GetValue() ), tonumber( self.startposztextbox:GetValue() ) )
				local EndPos = Vector( tonumber( self.endposxtextbox:GetValue() ), tonumber( self.endposytextbox:GetValue() ), tonumber( self.endposztextbox:GetValue() ) )
				local TopText = self.toptexttextbox:GetValue()
				local ZoneName = self.zonenametextbox:GetValue()
				local BottomText = self.bottomtexttextbox:GetValue()
				local ZoneMusic = self.zonemusictextbox:GetValue()
				local ZoneMusicDuration = tonumber(self.zonemusicdurationtextbox:GetValue())
				local adminonly = self.adminonlycheckbox:GetChecked()
				local viponly = self.viponlycheckbox:GetChecked()
				local godmode = self.godmodecheckbox:GetChecked()
				local gravity = self.gravitycheckbox:GetChecked()
				local CantSpawnProps = self.cantspawnpropcheckbox:GetChecked()
				local NoWeapons = self.noweaponscheckbox:GetChecked()
				local GravityAmount = tonumber( self.gravityamounttextbox:GetValue() )
				local deathzone = self.deathzonecheckbox:GetChecked()
				local deathzonesilent = self.deathzonesilentcheckbox:GetChecked()
				local maxhealth = self.maxhealthcheckbox:GetChecked()
				local TopTextColour = Color( tonumber( self.toptextcolourtextboxr:GetValue() ), tonumber( self.toptextcolourtextboxg:GetValue() ), tonumber( self.toptextcolourtextboxb:GetValue() ) ) or color2
				local MiddleTextColour = Color( tonumber( self.middletextcolourtextboxr:GetValue() ), tonumber( self.middletextcolourtextboxg:GetValue() ), tonumber( self.middletextcolourtextboxb:GetValue() ) )
				local BottomTextColour = Color( tonumber( self.bottomtextcolourtextboxr:GetValue() ), tonumber( self.bottomtextcolourtextboxg:GetValue() ), tonumber( self.bottomtextcolourtextboxb:GetValue() ) )
				
				local TextGlow = self.textglowcheckbox:GetChecked()
				local TextGlowColour = Color( tonumber( self.textglowcolourtextboxr:GetValue() ), tonumber( self.textglowcolourtextboxg:GetValue() ), tonumber( self.textglowcolourtextboxb:GetValue() ) )
				
				ModifyZone( self.selected, StartPos, EndPos, TopText, ZoneName, BottomText, ZoneMusic, ZoneMusicDuration, adminonly, viponly, godmode, gravity, CantSpawnProps, GravityAmount, maxhealth, deathzone, deathzonesilent, TopTextColour, MiddleTextColour, BottomTextColour, TextGlow, TextGlowColour, NoWeapons )
				
				self:Remove()
			end
			
			if IsValid( self.toptexttextbox ) then self.toptexttextbox:Remove() end
			self.toptexttextbox = vgui.Create( "DTextEntry", r_panel )
			self.toptexttextbox:SetPos( 5, 65 )
			self.toptexttextbox:SetSize( 90, 20 )
			self.toptexttextbox:SetText( v.TopText )
				-- Top Text Colour
				if IsValid( self.toptextcolourtextboxr ) then self.toptextcolourtextboxr:Remove() end
				self.toptextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxr:SetPos( 100, 65 )
				self.toptextcolourtextboxr:SetSize( 40, 20 )
				self.toptextcolourtextboxr:SetMin( 0 )
				self.toptextcolourtextboxr:SetMax( 255 )
				self.toptextcolourtextboxr:SetText( v.TopTextColour.r )
				
				if IsValid( self.toptextcolourtextboxg ) then self.toptextcolourtextboxg:Remove() end
				self.toptextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxg:SetPos( 140, 65 )
				self.toptextcolourtextboxg:SetSize( 40, 20 )
				self.toptextcolourtextboxg:SetMin( 0 )
				self.toptextcolourtextboxg:SetMax( 255 )
				self.toptextcolourtextboxg:SetText( v.TopTextColour.g )
				
				if IsValid( self.toptextcolourtextboxb ) then self.toptextcolourtextboxb:Remove() end
				self.toptextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxb:SetPos( 180, 65 )
				self.toptextcolourtextboxb:SetSize( 40, 20 )
				self.toptextcolourtextboxb:SetMin( 0 )
				self.toptextcolourtextboxb:SetMax( 255 )
				self.toptextcolourtextboxb:SetText( v.TopTextColour.b )
				--
					if IsValid(self.colourbutton1) then self.colourbutton1:Remove() end
					self.colourbutton1 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton1:SetPos( 225, 67 )
					self.colourbutton1:SetImage( "icon16/color_wheel.png" )
					self.colourbutton1:SizeToContents()
					self.colourbutton1.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Top Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.TopTextColour.r, v.TopTextColour.g, v.TopTextColour.b ) )
					end
				--
				
			if IsValid( self.zonenametextbox ) then self.zonenametextbox:Remove() end
			self.zonenametextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonenametextbox:SetPos( 5, 105 )
			self.zonenametextbox:SetSize( 90, 20 )
			self.zonenametextbox:SetText( v.PrintName )
				-- Middle Text Colour
				if IsValid( self.middletextcolourtextboxr ) then self.middletextcolourtextboxr:Remove() end
				self.middletextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxr:SetPos( 100, 105 )
				self.middletextcolourtextboxr:SetSize( 40, 20 )
				self.middletextcolourtextboxr:SetMin( 0 )
				self.middletextcolourtextboxr:SetMax( 255 )
				self.middletextcolourtextboxr:SetText( v.MiddleTextColour.r )
				
				if IsValid( self.middletextcolourtextboxg ) then self.middletextcolourtextboxg:Remove() end
				self.middletextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxg:SetPos( 140, 105 )
				self.middletextcolourtextboxg:SetSize( 40, 20 )
				self.middletextcolourtextboxg:SetMin( 0 )
				self.middletextcolourtextboxg:SetMax( 255 )
				self.middletextcolourtextboxg:SetText( v.MiddleTextColour.g )
				
				if IsValid( self.middletextcolourtextboxb ) then self.middletextcolourtextboxb:Remove() end
				self.middletextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxb:SetPos( 180, 105 )
				self.middletextcolourtextboxb:SetSize( 40, 20 )
				self.middletextcolourtextboxb:SetMin( 0 )
				self.middletextcolourtextboxb:SetMax( 255 )
				self.middletextcolourtextboxb:SetText( v.MiddleTextColour.b )
				--
					if IsValid(self.colourbutton2) then self.colourbutton2:Remove() end
					self.colourbutton2 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton2:SetPos( 225, 107 )
					self.colourbutton2:SetImage( "icon16/color_wheel.png" )
					self.colourbutton2:SizeToContents()
					self.colourbutton2.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Middle Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.MiddleTextColour.r, v.MiddleTextColour.g, v.MiddleTextColour.b ) )
					end
				--
				
			if IsValid( self.bottomtexttextbox ) then self.bottomtexttextbox:Remove() end
			self.bottomtexttextbox = vgui.Create( "DTextEntry", r_panel )
			self.bottomtexttextbox:SetPos( 5, 145 )
			self.bottomtexttextbox:SetSize( 90, 20 )
			self.bottomtexttextbox:SetText( v.BottomText )
				-- Bottom Text Colour
				if IsValid( self.bottomtextcolourtextboxr ) then self.bottomtextcolourtextboxr:Remove() end
				self.bottomtextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxr:SetPos( 100, 145 )
				self.bottomtextcolourtextboxr:SetSize( 40, 20 )
				self.bottomtextcolourtextboxr:SetMin( 0 )
				self.bottomtextcolourtextboxr:SetMax( 255 )
				self.bottomtextcolourtextboxr:SetText( v.BottomTextColour.r )
				
				if IsValid( self.bottomtextcolourtextboxg ) then self.bottomtextcolourtextboxg:Remove() end
				self.bottomtextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxg:SetPos( 140, 145 )
				self.bottomtextcolourtextboxg:SetSize( 40, 20 )
				self.bottomtextcolourtextboxg:SetMin( 0 )
				self.bottomtextcolourtextboxg:SetMax( 255 )
				self.bottomtextcolourtextboxg:SetText( v.BottomTextColour.g )
				
				if IsValid( self.bottomtextcolourtextboxb ) then self.bottomtextcolourtextboxb:Remove() end
				self.bottomtextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxb:SetPos( 180, 145 )
				self.bottomtextcolourtextboxb:SetSize( 40, 20 )
				self.bottomtextcolourtextboxb:SetMin( 0 )
				self.bottomtextcolourtextboxb:SetMax( 255 )
				self.bottomtextcolourtextboxb:SetText( v.BottomTextColour.b )
				--
					if IsValid(self.colourbutton3) then self.colourbutton3:Remove() end
					self.colourbutton3 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton3:SetPos( 225, 147 )
					self.colourbutton3:SetImage( "icon16/color_wheel.png" )
					self.colourbutton3:SizeToContents()
					self.colourbutton3.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Bottom Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.BottomTextColour.r, v.BottomTextColour.g, v.BottomTextColour.b ) )
					end
				--
			if IsValid( self.textglowcheckbox ) then self.textglowcheckbox:Remove() end
			self.textglowcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.textglowcheckbox:SetPos( 65, 187 )
			if v.TextGlow then
				self.textglowcheckbox:SetValue(1)
			end
				-- Text Glow Colour
				if IsValid( self.textglowcolourtextboxr ) then self.textglowcolourtextboxr:Remove() end
				self.textglowcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxr:SetPos( 100, 187 )
				self.textglowcolourtextboxr:SetSize( 40, 20 )
				self.textglowcolourtextboxr:SetMin( 0 )
				self.textglowcolourtextboxr:SetMax( 255 )
				self.textglowcolourtextboxr:SetText( v.TextGlowColour.r )
				
				if IsValid( self.textglowcolourtextboxg ) then self.textglowcolourtextboxg:Remove() end
				self.textglowcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxg:SetPos( 140, 187 )
				self.textglowcolourtextboxg:SetSize( 40, 20 )
				self.textglowcolourtextboxg:SetMin( 0 )
				self.textglowcolourtextboxg:SetMax( 255 )
				self.textglowcolourtextboxg:SetText( v.TextGlowColour.g )
				
				if IsValid( self.textglowcolourtextboxb ) then self.textglowcolourtextboxb:Remove() end
				self.textglowcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxb:SetPos( 180, 187 )
				self.textglowcolourtextboxb:SetSize( 40, 20 )
				self.textglowcolourtextboxb:SetMin( 0 )
				self.textglowcolourtextboxb:SetMax( 255 )
				self.textglowcolourtextboxb:SetText( v.TextGlowColour.b )
				--
			if IsValid( self.zonemusictextbox ) then self.zonemusictextbox:Remove() end
			self.zonemusictextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonemusictextbox:SetPos( 5, 225 )
			self.zonemusictextbox:SetSize( 200, 20 )
			self.zonemusictextbox:SetText( v.ZoneMusic )
			
			if IsValid( self.zonemusicdurationtextbox ) then self.zonemusicdurationtextbox:Remove() end
			self.zonemusicdurationtextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonemusicdurationtextbox:SetPos( 5, 265 )
			self.zonemusicdurationtextbox:SetSize( 200, 20 )
			self.zonemusicdurationtextbox:SetText( v.ZoneMusicDuration )
			
			if IsValid( self.startposxtextbox ) then self.startposxtextbox:Remove() end
			self.startposxtextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposxtextbox:SetPos( 265, 65 )
			self.startposxtextbox:SetSize( 60, 20 )
			self.startposxtextbox:SetText( v.StartVector.x )
			
			if IsValid( self.startposytextbox ) then self.startposytextbox:Remove() end
			self.startposytextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposytextbox:SetPos( 345, 65 )
			self.startposytextbox:SetSize( 60, 20 )
			self.startposytextbox:SetText( v.StartVector.y )
			
			if IsValid( self.startposztextbox ) then self.startposztextbox:Remove() end
			self.startposztextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposztextbox:SetPos( 425, 65 )
			self.startposztextbox:SetSize( 60, 20 )
			self.startposztextbox:SetText( v.StartVector.z )
			
			if IsValid( self.endposxtextbox ) then self.endposxtextbox:Remove() end
			self.endposxtextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposxtextbox:SetPos( 265, 105 )
			self.endposxtextbox:SetSize( 60, 20 )
			self.endposxtextbox:SetText( v.EndVector.x )
			
			if IsValid( self.endposytextbox ) then self.endposytextbox:Remove() end
			self.endposytextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposytextbox:SetPos( 345, 105 )
			self.endposytextbox:SetSize( 60, 20 )
			self.endposytextbox:SetText( v.EndVector.y )
			
			if IsValid( self.endposztextbox ) then self.endposztextbox:Remove() end
			self.endposztextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposztextbox:SetPos( 425, 105 )
			self.endposztextbox:SetSize( 60, 20 )
			self.endposztextbox:SetText( v.EndVector.z )
		
			if IsValid( self.gravitycheckbox ) then self.gravitycheckbox:Remove() end
			self.gravitycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.gravitycheckbox:SetPos( 305, 147 )
			if v.Gravity then
				self.gravitycheckbox:SetValue(1)
			end
			
			if IsValid( self.gravityamounttextbox ) then self.gravityamounttextbox:Remove() end
			self.gravityamounttextbox = vgui.Create( "DNumSlider", r_panel )
			self.gravityamounttextbox:SetPos( 330, 145 )
			self.gravityamounttextbox:SetSize( 200, 20 )
			self.gravityamounttextbox:SetText( "Amount:" )
			self.gravityamounttextbox.TextArea:SetTextColor( Color( 255, 255, 255, 255 ) )
			self.gravityamounttextbox:SetMin( 0.1 )
			self.gravityamounttextbox:SetMax( 1 )
			self.gravityamounttextbox:SetDecimals( 1 )
			self.gravityamounttextbox:GetValue( v.GravityAmount )
			self.gravityamounttextbox:SetValue( v.GravityAmount )
			
			if IsValid( self.adminonlycheckbox ) then self.adminonlycheckbox:Remove() end
			self.adminonlycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.adminonlycheckbox:SetPos( 305, 187 )
			if v.Admin then
				self.adminonlycheckbox:SetValue(1)
			end
			
			if IsValid( self.viponlycheckbox ) then self.viponlycheckbox:Remove() end
			self.viponlycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.viponlycheckbox:SetPos( 405, 187 )
			if v.VIP then
				self.viponlycheckbox:SetValue(1)
			end
			
			if IsValid( self.godmodecheckbox ) then self.godmodecheckbox:Remove() end
			self.godmodecheckbox = vgui.Create( "DCheckBox", r_panel )
			self.godmodecheckbox:SetPos( 505, 187 )
			if v.GodMode then
				self.godmodecheckbox:SetValue(1)
			end

			if IsValid( self.deathzonecheckbox ) then self.deathzonecheckbox:Remove() end
			self.deathzonecheckbox = vgui.Create( "DCheckBox", r_panel )
			self.deathzonecheckbox:SetPos( 305, 227 )
			if v.deathzone then
				self.deathzonecheckbox:SetValue(1)
			end

			if IsValid( self.deathzonesilentcheckbox ) then self.deathzonesilentcheckbox:Remove() end
			self.deathzonesilentcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.deathzonesilentcheckbox:SetPos( 405, 227 )
			if v.deathzonesilent then
				self.deathzonesilentcheckbox:SetValue(1)
			end
			
			if IsValid( self.maxhealthcheckbox ) then self.maxhealthcheckbox:Remove() end
			self.maxhealthcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.maxhealthcheckbox:SetPos( 305, 267 )
			if v.maxhealth then
				self.maxhealthcheckbox:SetValue(1)
			end

			if IsValid( self.cantspawnpropcheckbox ) then self.cantspawnpropcheckbox:Remove() end
			self.cantspawnpropcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.cantspawnpropcheckbox:SetPos( 305, 307 )
			if v.CantSpawnProps then
				self.cantspawnpropcheckbox:SetValue(1)
			end

			if IsValid( self.noweaponscheckbox ) then self.noweaponscheckbox:Remove() end
			self.noweaponscheckbox = vgui.Create( "DCheckBox", r_panel )
			self.noweaponscheckbox:SetPos( 405, 307 )
			if v.NoWeapons then
				self.noweaponscheckbox:SetValue(1)
			end


		end
		zone_button:Dock( TOP )
		zone_button:DockMargin( 2, 2, 2, 0 )
	end
end
vgui.Register("cz_zonemenu", PANEL, "DFrame")

local BUTTON = {}
function BUTTON:Init()
	self:SetTall( 30 )
	self.btxt = ""
	self.enabled = true
end
function BUTTON:Paint()
	if self.enabled then
		surface.SetDrawColor( 100, 100, 100, 210 )
		surface.DrawRect( 0, 0, self:GetWide(), self:GetTall() )
		draw.DrawText(self.btxt, "Menu1", self:GetWide() / 2, 6, Color(220,220,220,255), TEXT_ALIGN_CENTER)
	else
		surface.SetDrawColor( 65, 65, 65, 210 )
		surface.DrawRect( 0, 0, self:GetWide(), self:GetTall() )
		draw.DrawText(self.btxt, "Menu1", self:GetWide() / 2, 6, Color(150,150,150,255), TEXT_ALIGN_CENTER)
	end
end
function BUTTON:SetText( txt )
	self.btxt = txt
	surface.SetFont( "Menu1" )
	local w, h = surface.GetTextSize( txt )
	if w < 85 then w = 85 end
	self:SetWide( w + 15 )
end
function BUTTON:Disable( bool )
	if bool then
		self.enabled = false
	else
		self.enabled = true
	end
end
vgui.Register("menu_button", BUTTON, "DPanel")


--[[
	Small Zone Creation Menu
]]--

local PANEL = {}
function PANEL:Init()
	self:SetSize( 200, 150 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("New Zone")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 4, 4, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
		draw.DrawText("Zone ID:", "Menu3", 10, 10, Color(210,210,210,255), TEXT_ALIGN_LEFT)
		draw.DrawText("zone_", "Menu3", 10, 28, Color(210,210,210,255), TEXT_ALIGN_LEFT)
	end
	local zidtextbox = vgui.Create( "DTextEntry", r_panel )
	zidtextbox:SetPos( 50, 25 )
	zidtextbox:SetSize( 120, 20 )
	
	local createbutton = vgui.Create( "menu_button", r_panel )
	createbutton:SetText( "Create Zone" )
	createbutton:SetPos( 42 , 65 )
	createbutton.OnMousePressed = function()
		StartCreateZone( zidtextbox:GetValue() )
		self:Remove()
		if IsValid(czmenu) then	czmenu:Remove() end
	end
end
vgui.Register("cz_createzone", PANEL, "DFrame")

--[[
	Options Menu
]]--

OptionsMenu = nil

local PANEL = {}
function PANEL:Init()
	self:SetSize( 320, 180 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("Custom Zones: Options")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 4, 4, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
	end
	
	local label1 = vgui.Create( "DLabel", r_panel )
	label1:SetFont("Menu1")
	label1:SetText("Area Options")
	label1:SetTextColor( Color(255,0,0,255) )
	label1:Dock( TOP )
	label1:DockMargin( 100, 2, 2, 2 )
	
	local option1 = vgui.Create( "DCheckBoxLabel", r_panel )
	option1:SetText("Disable Zone Notifications")
	option1:Dock( TOP )
	option1:DockMargin( 2, 2, 2, 2 )
	option1:SetConVar( "cz_notificationtoggle" )
	
	local option2 = vgui.Create( "DCheckBoxLabel", r_panel )
	option2:SetText("Disable Zone Music")
	option2:Dock( TOP )
	option2:DockMargin( 2, 2, 2, 2 )
	option2:SetConVar( "cz_musictoggle" )
	
	local option3 = vgui.Create( "DCheckBoxLabel", r_panel )
	option3:SetText("Show Zone Boundries (Admin Only)")
	option3:Dock( TOP )
	option3:DockMargin( 2, 2, 2, 2 )
	option3:SetConVar( "cz_showzones" )
	
	local option4 = vgui.Create( "DNumSlider", r_panel )
	option4:SetText( "Zone Music Volume" )
	option4:SetMin( 0 )
	option4:SetMax( 1 )
	option4:SetDecimals( 1 )
	option4:SetConVar( "cz_musicvolume" )
	option4:Dock( TOP )
	option4:DockMargin( 2, 2, 2, 2 )
end
vgui.Register("cz_optionsmenu", PANEL, "DFrame")

function CZ_ShowOptions( ply, com, args )
	if IsValid(OptionsMenu) then OptionsMenu:Remove() end
	OptionsMenu = vgui.Create("cz_optionsmenu")
	OptionsMenu:MakePopup()
end
