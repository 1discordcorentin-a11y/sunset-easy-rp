-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/marketplace/cl_marketplace.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Marketplace = zgo2.Marketplace or {}

/*

	The Marketplace manages which players has what weed in which Marketplace in the world
	Players can sell large amounts of weed from here

*/

/*
	Updates buy_rate of the marketplaces
*/
zgo2.Marketplace.LastUpdateRate = CurTime()
net.Receive("zgo2.Marketplace.UpdateRate", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateRate", len)
	local MarketID = net.ReadUInt(10)
	local BuyRate = net.ReadUInt(10)

	zgo2.Marketplace.List[MarketID].buy_rate = BuyRate

	zgo2.Marketplace.LastUpdateRate = net.ReadUInt(32)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

/*
	Updates what cargo the player has in the specified marketplace
*/
net.Receive("zgo2.Marketplace.UpdateCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateCargo", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local id = net.ReadUInt(10)

	local dataLength = net.ReadUInt(16)
    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
    local list = util.JSONToTable(dataDecompressed)

	zgo2.Marketplace.List[id].Cargo = list or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	hook.Run("zgo2.Marketplace.OnCargoUpdate",id)
end)

/*
	Adds a newly created transfer to the transfer list
*/
zgo2.Marketplace.Transfers = {
	/*
		[TransferID] = {StartID = NUMBER,DestinationID = NUMBER, WeedList = TABLE}
	*/
}
net.Receive("zgo2.Marketplace.SendCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.SendCargo", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local Ply64 = net.ReadString()
	local TransferID = net.ReadString()
	local StartID = net.ReadUInt(10)
	local DestinationID = net.ReadUInt(10)

	local TravelDuration = net.ReadUInt(32)
	local MuleID = net.ReadUInt(32)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	zgo2.Marketplace.Transfers[TransferID] = {
		PlayerName = PlyName,
		Player64 = Ply64,
		MuleID = MuleID,
		StartID = StartID,
		DestinationID = DestinationID,
		TravelDuration = TravelDuration,
		TravelStart = CurTime(),
		// This will be used to auto remove the transfer item later
		ArivalTime = CurTime() + TravelDuration
	}

	zclib.Avatar.GetMaterial(Ply64, function(mat)
		zgo2.Marketplace.Transfers[ TransferID ].PlayerAvatar = mat
	end)

	steamworks.RequestPlayerInfo(Ply64, function(steamName)
		zgo2.Marketplace.Transfers[ TransferID ].PlayerName = steamName
	end)

	hook.Run("zgo2.Marketplace.OnTransferCreated",TransferID)
end)

