-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/tent/sh_tent.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Tent = zgo2.Tent or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*

	Tents are used to provide the Tents with light, depending on the Tent it can have diffrent colors, muliply bulbs and a wider light cone
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*
	Get the UniqueID
*/
function zgo2.Tent.GetID(ListID)
    return zgo2.Tent.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Tent.GetListID(UniqueID)
    return zgo2.config.Tents_ListID[UniqueID] or 0
end

/*
	Get the Tent config data
*/
function zgo2.Tent.GetData(UniqueID)
    if UniqueID == nil then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

    // If its a list id then lets return its data
    if zgo2.config.Tents[UniqueID] then return zgo2.config.Tents[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Tent.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Tents[id] then
        return zgo2.config.Tents[id]
    end
end

/*
	Returns true if the provided position is inside the model bounds (Inside the tent itself)
*/
function zgo2.Tent.IsInside(Tent,Pos)
	local min,max = Tent:GetModelBounds()

	local lPos = Tent:WorldToLocal(Pos)
	if lPos.x < max.x and lPos.x > min.x and lPos.y < max.y and lPos.y > min.y and lPos.z < max.z and lPos.z > min.z then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*
	Returns the height of the tent
*/
function zgo2.Tent.GetHeight(Tent)
	local _,max = Tent:GetModelBounds()
	return max.z
end

/*
	Returns the plant name
*/
function zgo2.Tent.GetName(UniqueID)
    local dat = zgo2.Tent.GetData(UniqueID)
	if not dat then return "Unknown" end
	return dat.name or "Unknown"
end

