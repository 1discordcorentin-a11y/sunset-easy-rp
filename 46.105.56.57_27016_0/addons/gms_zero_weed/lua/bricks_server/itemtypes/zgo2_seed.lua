-- oink.industries
-- lua source: addons/gms_zero_weed/lua/bricks_server/itemtypes/zgo2_seed.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_seed")

ITEM.GetItemData = function(ent)
	if not IsValid(ent) then return end
	if not ent.GetPlantID then return end

	local itemData = { "zgo2_seed", "models/zerochain/props_growop2/zgo2_weedseeds.mdl", zgo2.Plant.GetID(ent:GetPlantID()), math.Round(ent:GetCount()) }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	return itemData, 1
end

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)

		return false
	end

	local ent = ents.Create("zgo2_seed")
	if not IsValid(ent) then return end
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	zclib.Player.SetOwner(ent, ply)
	ent:SetPlantID(zgo2.Plant.GetListID(itemData[ 3 ]))
	ent:SetCount(itemData[ 4 ])
end

ITEM.GetInfo = function(itemData)
	if not itemData then return {"",""} end
	return { zgo2.Plant.GetName(itemData[ 3 ]) .. " " .. tostring(itemData[ 4 ]) .. "x", "Some weed seeds.", "" }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

local ang = Angle(0, -45, 0)

ITEM.ModelDisplay = function(Panel, itemtable)
	if not Panel.Entity or not IsValid(Panel.Entity) then return end
	local mn, mx = Panel.Entity:GetRenderBounds()
	local size = 0
	size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
	size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
	size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
	Panel:SetFOV(20)
	Panel:SetCamPos(Vector(size, size * 3, size * 2))
	Panel:SetLookAt((mn + mx) * 0.5)
	Panel.Entity:SetAngles(ang)
	local WeedData = zgo2.Plant.GetData(itemtable[ 3 ])
	if not WeedData then return end
	zgo2.Seed.UpdateMaterial(Panel.Entity, WeedData, false)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
	BRICKS_SERVER.CONFIG.INVENTORY.Whitelist[ "zgo2_seed" ] = { true, true }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

