-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/cooking/cl_edible.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Edible = zgo2.Edible or {}
zgo2.Edible.List = zgo2.Edible.List or {}

/*

	Edibles can be consumed by players and could make them high

*/


function zgo2.Edible.Initialize(Edible)
	Edible:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	timer.Simple(0.5, function()
		if IsValid(Edible) then
			Edible.m_Initialized = true
		end
	end)
end

function zgo2.Edible.Think(Edible)
	if zgo2.Plant.UpdateMaterials[ Edible ] == nil then
		zgo2.Plant.UpdateMaterials[ Edible ] = true
	end
end

function zgo2.Edible.Draw(Edible)
	Edible:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Edible:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if zclib.Entity.GetLookTarget() ~= Edible then return end

	local edible_id = Edible:GetEdibleID()
	if edible_id and edible_id > 0 then
		zgo2.HUD.Draw(Edible,function()

			local id = Edible:GetWeedID()

			if id and id > 0 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

				draw.RoundedBox(20, -boxSize / 2, -370, boxSize, 60, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -340, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				local name = zgo2.Plant.GetName(id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5
				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 180, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -270, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(Edible:GetWeedAmount() .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, -220, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(Edible:GetWeedTHC() .. "%", zclib.GetFont("zclib_world_font_medium"), 0, -160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -50, zclib.colors[ "black_a200" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5

				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 100, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -250, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -150, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end,0.05)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

