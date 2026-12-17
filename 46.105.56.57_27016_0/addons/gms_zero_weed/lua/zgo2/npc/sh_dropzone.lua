-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/npc/sh_dropzone.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.DropZone = zgo2.DropZone or {}
zgo2.DropZone.List = zgo2.DropZone.List or {}

// Package Drop System
/*

	The player need to deliver the weed to the specified location and the Package need to idle at the location for 60 seconds or so

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if SERVER then
    file.CreateDir("zgo2")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

    concommand.Add("zgo2_DropZone_remove", function(ply, cmd, args)
        if zclib.Player.IsAdmin(ply) then
            zclib.Zone.Remove("zgo2_drop_zone")
			zclib.Notify(ply, "Removed all dropzones for " .. string.lower(game.GetMap()) .. "!", 0)
        end
    end)
end

zclib.Zone.Setup("zgo2_drop_zone",{
    script = "Zero´s GrowOP 2",

    // The path of the save file
    path =  "zgo2/" .. string.lower(game.GetMap()) .. "_dropzones" .. ".txt",

    // Return the var we store the data in
    GetData = function() return zgo2.DropZone.List end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

    // Gets called when the zone data loads
    Load = function(data)
        zgo2.DropZone.List = data
        zgo2.Print("Updated DropZones!")
    end,

    // Gets called when the zone data gets removed
    Remove = function()
        zgo2.DropZone.List = {}
    end,

    // The name of the toolgun lua file
    ToolName = "zgo2_dropzone",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

    // Draw the name of the zone in the pewview
    DrawZone = function(zoneID, zoneData)
        draw.SimpleText("DropZone", zclib.GetFont("zclib_font_medium"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end,

    // Gets called when a zone is about to get removed
    //OnZoneRemoved = function(zone_id, zone_data) end,

    // If set then the zones will snap
    //SnapSize = 10,

    // The default height of the zone
    BaseHeight = 50,

    // Overwrites how much extra height will be added when drawing the Zone Box
    ExtraHeight = 25,

    // If set then the drawn zones will be filled
    FillZone = true,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// Makes the zones visible through the map
	WriteZ = false,
})

// If the provided position is inside one of the zones then we return true
function zgo2.DropZone.Overlap(pos)
    return zclib.Zone.CheckAll("zgo2_drop_zone",pos)
end

if CLIENT then
    // Highlights the problem zone
    function zgo2.DropZone.HighlightZone(zoneid)
        zclib.Zone.DrawSingle("zgo2_drop_zone",zoneid)
    end
end

/*
	Returns the first zone which is not in use currently by a player
*/
function zgo2.DropZone.GetFree()
	local list = {}
	for k,v in pairs(zgo2.DropZone.List) do
		if not IsValid(v.User) then
			table.insert(list,k)
		end
	end
	return list[math.random(#list)]
end

