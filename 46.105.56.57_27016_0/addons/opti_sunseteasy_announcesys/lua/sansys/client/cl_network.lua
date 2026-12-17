-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/sansys/client/cl_network.lua
SAnSys.bShowAnnouncement = SAnSys.bShowAnnouncement or false
SAnSys.sAnnouncementMessage = SAnSys.sAnnouncementMessage or ""
SAnSys.sAnnouncementTitle = SAnSys.sAnnouncementTitle or ""

net.Receive("SAnSys:AnnoucementActions", function()

    local sMessage = net.ReadString()
    local sTitle = net.ReadString()
    local iDelay = net.ReadUInt(16)

    SAnSys.bShowAnnouncement = true
    SAnSys.sAnnouncementMessage = sMessage
    SAnSys.sAnnouncementTitle = sTitle

    if SAnSys.Config.EnableAnnouncementSound then
        sound.PlayFile(SAnSys.Config.SoundPath, "noplay", function(station) if IsValid(station) then station:Play() end end)
    end

    timer.Simple(iDelay, function()
        SAnSys.bShowAnnouncement = false
    end)

end)
