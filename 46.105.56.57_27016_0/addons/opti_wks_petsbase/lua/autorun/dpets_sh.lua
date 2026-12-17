-- oink.industries
-- lua source: addons/opti_wks_petsbase/lua/autorun/dpets_sh.lua
DPets = DPets or {}
DPets.ConVars = DPets.ConVars or {}

if SERVER then
	DPets.ConVars.Disabled = CreateConVar("dpets_disabled", 1, FCVAR_ARCHIVE)

	return
end

DPets.ConVars.DisableRandomIdle = CreateConVar("dpets_disablerandomidle", 0, FCVAR_ARCHIVE)
DPets.ConVars.HidePets = CreateConVar("dpets_hide", 0, FCVAR_ARCHIVE)
DPets.ConVars.Pet = CreateConVar("dpets_curpet", "", FCVAR_ARCHIVE)
DPets.ConVars.PetName = CreateConVar("dpets_petname", "", FCVAR_ARCHIVE)

DPets.Funny = {
	Jumping = 1,
	Spinning = 2,
	RunningAround = 3
}

DPets.AFKtime = 5 -- if pet isn't moving for this time, then it would do something (Play random idle animations or DPets.Funny, if set)
 
DPets.List = {


	
} 

hook.Add("DoPopulatePets", "adasdasdasd", function(pnlContent, tree, node)
	local cats = {} -- Not kittens!
	for k, v in pairs(DPets.List) do
		v.Category = v.Category or "Other"
		v.Name = v.Name or string.sub(k, 1, 1):upper() .. string.sub(k, 2)

		cats[v.Category] = cats[v.Category] or {}
		cats[v.Category][#cats[v.Category] + 1] = k
	end

	for cat, pets in pairs(cats) do
		local node = tree:AddNode( cat, "icon16/bricks.png" )
		
		node.DoPopulate = function( self )
			if self.PropPanel then return end
			
			self.PropPanel = vgui.Create( "ContentContainer", pnlContent )
			self.PropPanel:SetVisible( false )
			self.PropPanel:SetTriggerSpawnlistChange( false )

			spawnmenu.CreateContentIcon("dpets", self.PropPanel, {
				name	= "None",
				spawnname	= "",
				material	= "entities/pet_none.png",
				admin		= false
			})
			
			for i, k in pairs(pets) do
				local pet = DPets.List[k]
				spawnmenu.CreateContentIcon("dpets", self.PropPanel, {
					name	= pet.Name or k,
					spawnname	= k,
					material	= "entities/" .. k .. ".png",
					admin		= false
				})
			end
		end

		node.DoClick = function(self)
			self:DoPopulate()
			pnlContent:SwitchPanel(self.PropPanel)
		end
	end

	local node = tree:AddNode( "Settings", "icon16/wrench.png" )
	node.DoPopulate = function( self )
		if self.PropPanel then return end
		
		self.PropPanel = vgui.Create( "ContentContainer", pnlContent )
		self.PropPanel:SetVisible( false )
		self.PropPanel:SetTriggerSpawnlistChange( false )
		
		local pnl = vgui.Create( "DPanel", self.PropPanel)
		pnl:SetPos( 20, 20 )
		pnl:SetSize( 350, 180 )
		pnl:DockPadding(10, 10, 10, 10)
		pnl.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(0,0,0,200))
		end

		local l = vgui.Create("DLabel", pnl)
		l:Dock(TOP)
		l:DockMargin(0, 0, 0, 15)
		l:SetText("SERVER SETTINGS")
		l:SizeToContents()

		local dis = vgui.Create("DCheckBoxLabel", pnl)
		dis:Dock(TOP)
		dis:SetText("Disable pets")
		dis:SetTooltip("Disallows everyone from using pets")
		dis:SizeToContents()
		dis:SetConVar("dpets_disabled")


		local l = vgui.Create("DLabel", pnl)
		l:Dock(TOP)
		l:DockMargin(0, 20, 0, 15)
		l:SetText("CLIENT SETTINGS")
		l:SizeToContents()

		local dis = vgui.Create("DCheckBoxLabel", pnl)
		dis:Dock(TOP)
		dis:SetText("Hide pets")
		dis:SetTooltip("Hides all pets, including yours")
		dis:SizeToContents()
		dis:SetConVar("dpets_hide")

		local dis = vgui.Create("DCheckBoxLabel", pnl)
		dis:Dock(TOP)
		dis:SetText("Disable Random Animations")
		dis:SetTooltip("Doesn't play the random animations when sitting still or the random one when moving")
		dis:SizeToContents()
		dis:SetConVar("dpets_disablerandomidle")

		local b = vgui.Create("DButton", pnl)
		b:SetText("Change pet's name")
		b:Dock(TOP)
		b:SizeToContents()
		b.DoClick = function()
			local frm = vgui.Create("DFrame")
			frm:MakePopup()
			frm:SetSize(250,60)
			frm:Center()
			frm:SetTitle("Enter a name")
			frm.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0,0,0,200))
			end

			local t = vgui.Create("DTextEntry", frm)
			t:Dock(FILL)
			t:SetPlaceholderText("Pet's name")
			t:SetText(DPets.ConVars.PetName:GetString())

			local function confirm()
				local name = string.sub(t:GetText(), 1, 32)

				net.Start("DPets_UpdatePetName")
					net.WriteString(name)
				net.SendToServer()

				-- so gmod here says "Fuck you" and we're going to save fucking name in a fucking file, great
				--DPets.ConVars.PetName:SetString(name)
				--RunConsoleCommand("dpets_petname", name)
				file.Write("petname.txt", name)
			end
			t.OnEnter = confirm
			t.OnLoseFocus = confirm
		end

		local lbl = vgui.Create( "DLabelURL", pnl )
		lbl:Dock(TOP)
		lbl:SetColor(color_white)
		lbl:SetText("Pets Mod Version 1.0.0 (Click to support us!)") 
		lbl:SetURL("https://tera.gg/")
		lbl:SizeToContents()
	end
	node.DoClick = function( self )
		self:DoPopulate()
		pnlContent:SwitchPanel( self.PropPanel )
	end

	local FirstNode = tree:Root():GetChildNode( 0 )
	if IsValid( FirstNode ) then
		FirstNode:InternalDoClick()
	end
end)

spawnmenu.AddCreationTab("Pets", function()
	local ctrl = vgui.Create( "SpawnmenuContentPanel" )
	
	ctrl:CallPopulateHook( "DoPopulatePets" )

	return ctrl
end, "icon16/bug.png", 60, "Choose your pet here!")

spawnmenu.AddContentType( "dpets", function( container, obj )
	if not obj.material then return end
	if not obj.spawnname then return end

	local icon = vgui.Create( "ContentIcon", container )
	icon:SetContentType( "dpets" )
	icon:SetSpawnName( obj.spawnname )
	icon:SetName( obj.name )
	icon:SetMaterial( obj.material )
	icon:SetAdminOnly( obj.admin )
	icon:SetColor( Color( 0, 0, 0, 255 ) )
	icon.DoClick = function()
		RunConsoleCommand( "dpets_choose", obj.spawnname )
		DPets.ConVars.Pet:SetString(obj.spawnname)
		surface.PlaySound( "ui/buttonclickrelease.wav" )
	end
	icon.OpenMenu = function( icon )
		local menu = DermaMenu()
			menu:AddOption( "Copy to Clipboard", function() SetClipboardText( obj.spawnname ) end )
		menu:Open()
	end
	
	if IsValid( container ) then
		container:Add( icon )
	end

	return icon
end)

hook.Add("InitPostEntity", "LoadLastPet", function()
	RunConsoleCommand("dpets_choose", DPets.ConVars.Pet:GetString())

	local name = file.Read("petname.txt")
	if name then
		net.Start("DPets_UpdatePetName")
			net.WriteString(name)
		net.SendToServer()
	end
end)
