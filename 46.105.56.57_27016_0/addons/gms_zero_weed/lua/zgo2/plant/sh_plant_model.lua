-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/plant/sh_plant_model.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

	Setsup all the diffrent plant shapes
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/
zgo2.Plant.Shapes = {}
local function AddPlantShape(data) return table.insert(zgo2.Plant.Shapes,data) end
AddPlantShape("models/zerochain/props_growop2/zgo2_plant01.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant02.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant03.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant04.mdl")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	Small system to force update the plants model if requested by the SERVER

*/
if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateModel")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	function zgo2.Plant.UpdateModel(Plant)
		net.Start("zgo2.Plant.UpdateModel", true)
		net.WriteEntity(Plant)
		net.Broadcast()
	end
else
	net.Receive("zgo2.Plant.UpdateModel", function(len)
		zclib.Debug_Net("zgo2.Plant.UpdateModel", len)
		local Plant = net.ReadEntity()
		if not IsValid(Plant) then return end
		if not Plant:IsValid() then return end
		zgo2.Plant.UpdateModel(Plant)
	end)
end

