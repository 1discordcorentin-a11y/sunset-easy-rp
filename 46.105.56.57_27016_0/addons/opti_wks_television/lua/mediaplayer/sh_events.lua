-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/sh_events.lua
MP.EVENTS = {
	MEDIA_CHANGED = "mediaChanged",
	QUEUE_CHANGED = "mp.events.queueChanged",
	PLAYER_STATE_CHANGED = "mp.events.playerStateChanged",
	VOTESKIP_CHANGED = "mp.events.voteskipChanged"
}

if CLIENT then

	table.Merge( MP.EVENTS, {
		VOLUME_CHANGED = "mp.events.volumeChanged"
	} )

end

