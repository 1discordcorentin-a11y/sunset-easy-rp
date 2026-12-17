-- oink.industries
-- lua source: lua/autorun/fortnite_spawnlist.lua

if SERVER then
    AddCSLuaFile()

    AddCSLuaFile( "fortnite/fortnite_custom_spawnlist.lua" )
    AddCSLuaFile( "fortnite/vgui/fortnite_layout.lua" )
    AddCSLuaFile( "fortnite/vgui/fortnite_content.lua" )

end

if CLIENT then

	-- 
	include( "fortnite/vgui/fortnite_layout.lua" )
	include( "fortnite/vgui/fortnite_content.lua" )
	include( "fortnite/fortnite_custom_spawnlist.lua" )

	spawnmenu.AddCustomSpawnlistNode( "fortnite", "materials/settings/spawnlist/fortnite/", "materials/icon16/fortnite.png", {
	    OnNodeSelected = function( self )
	        local parent = self:GetParentNode()

	        if parent.LastActiveNode then
	            parent.LastActiveNode:SetIcon( "icon16/plugin_disabled.png" )
	        end

	        self:SetIcon( "icon16/plugin.png" )
	        parent.LastActiveNode = self
	    end
	} )

end

