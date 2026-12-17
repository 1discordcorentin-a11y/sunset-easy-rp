-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/util/player/sh_player.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Player = zgo2.Player or {}

/*
	Checks if the player is a weed grower
*/
function zgo2.Player.IsWeedGrower(ply)
	local job = zclib.Player.GetJob(ply)
	local CorrectJob = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	if (zgo2.config.Jobs.Pro and table.Count(zgo2.config.Jobs.Pro) > 0 and zgo2.config.Jobs.Pro[ job ] ~= true) and (zgo2.config.Jobs.Basic and table.Count(zgo2.config.Jobs.Basic) > 0 and zgo2.config.Jobs.Basic[ job ] ~= true) and (zgo2.config.Jobs.Amateur and table.Count(zgo2.config.Jobs.Amateur) > 0 and zgo2.config.Jobs.Amateur[ job ] ~= true) then
		CorrectJob = false
	end

	return CorrectJob
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
	Performs a rank and job check for the provided player and data
*/
function zgo2.Player.CanUse(ply,data)

	// Does the player have the correct job to buy this item?
	if data.jobs and table.Count(data.jobs) > 0 and not data.jobs[zclib.Player.GetJob(ply)] then return false , true , false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// Does the player have the correct rank to buy this item?
	if data.ranks and table.Count(data.ranks) > 0 and not zclib.Player.RankCheck(ply, data.ranks) then return false , false ,true end
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

