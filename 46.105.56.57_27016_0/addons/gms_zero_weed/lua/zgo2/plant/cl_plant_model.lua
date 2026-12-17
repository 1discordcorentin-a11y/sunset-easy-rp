-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/plant/cl_plant_model.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

	This whole system was way more complex in previous versions (500 lines of code boi :I) where we procedurally generated weedplants (BranchCount, Distripution, BranchMorph)
	Because of performance reasons (Way to many client side entities) i removed all that and now the only thing thats changed on the mesh is the model and scale.

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Updates the model of the plant
*/
function zgo2.Plant.UpdateModel(Plant)
	if not Plant.GetPlantID then return end

	local plant_id = Plant:GetPlantID()
	local plant_data = zgo2.Plant.GetData(plant_id)

	local grow_scale = (1 / zgo2.Plant.GetGrowTime(plant_id,Plant)) * (Plant.LastProgress or 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	zgo2.Plant.Update(Plant,plant_data,grow_scale)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

/*
	Updates the plants visuals
*/
local GrowColor = Color(106,181,109,255)
function zgo2.Plant.Update(Plant,PlantData,grow_scale)
	if not IsValid(Plant) then return end

	// Set the model of the plant
	Plant:SetModel(zgo2.Plant.GetMesh(PlantData))

	if not PlantData then return end

	local width, height =  zgo2.Plant.GetFinalSize(Plant,PlantData)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	// Scale the root model
	local vmat = Matrix()
	local scale = Vector(width,width,height) * grow_scale
	vmat:Scale(scale)
	Plant:EnableMatrix( "RenderMultiply", vmat )

	local PotScale = 1
	if not zgo2.Plant.InsideTent(Plant) and IsValid(Plant:GetParent()) then
		PotScale = Plant:GetParent():GetModelScale()
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	Plant:SetModelScale(PlantData.style.scale * PotScale)
	Plant:SetupBones()

	// Update grow color
	Plant:SetColor(zclib.util.LerpColor(grow_scale, GrowColor, color_white))
end

