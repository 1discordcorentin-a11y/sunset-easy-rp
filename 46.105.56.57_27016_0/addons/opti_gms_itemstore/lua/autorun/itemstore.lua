-- oink.industries
-- lua source: addons/opti_gms_itemstore/lua/autorun/itemstore.lua
hook.Add( "PostGamemodeLoaded", "ItemStoreInitialize", function()
	itemstore = {}

	if SERVER then
		include( "itemstore/sv_init.lua" )
	else
		include( "itemstore/cl_init.lua" )
	end
end )
