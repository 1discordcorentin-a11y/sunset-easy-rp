-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/marketplace/sh_mule.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Mule = zgo2.Mule or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function zgo2.Mule.GetData(MuleID)
	return zgo2.config.Mules[MuleID]
end

function zgo2.Mule.GetCost(MuleID)
	return zgo2.config.Mules[MuleID].cost
end

function zgo2.Mule.CanUse(MuleID,ply)
	local MuleData = zgo2.Mule.GetData(MuleID)
	if not MuleData then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	// Does the player have the correct job to use this mule?
	if MuleData.jobs and table.Count(MuleData.jobs) > 0 and not MuleData.jobs[zclib.Player.GetJob(ply)] then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongJob" ], 1)
		zclib.Notify(ply, zclib.table.JobToString(MuleData.jobs), 1)
		return false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	// Does the player have the correct rank to use this mule?
	if MuleData.ranks and table.Count(MuleData.ranks) > 0 and not zclib.Player.RankCheck(ply, MuleData.ranks) then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongRank" ], 1)
		zclib.Notify(ply, zclib.table.ToString(MuleData.ranks), 1)
		return false
	end

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

