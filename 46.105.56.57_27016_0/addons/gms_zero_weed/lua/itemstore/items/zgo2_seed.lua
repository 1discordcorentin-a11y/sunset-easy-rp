-- oink.industries
-- lua source: addons/gms_zero_weed/lua/itemstore/items/zgo2_seed.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Weed Seeds"
ITEM.Description = "Seeds of weed."
ITEM.Model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetPlantID()))
	self:SetData("Count", math.Round(ent:GetCount()))
end

function ITEM:LoadData(ent)
	ent:SetPlantID(zgo2.Plant.GetListID(self:GetData("WeedID")))
	ent:SetCount(self:GetData("Count"))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ITEM:CanMerge(item)
	return false
end

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end
	zclib.Player.SetOwner(ent, ply)
end

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID")) .. " " .. (self:GetData("Count") or 1) .. "x"
	return self:GetData("Name", name)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

