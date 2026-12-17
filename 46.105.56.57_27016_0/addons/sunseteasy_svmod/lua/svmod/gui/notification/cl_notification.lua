-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/gui/notification/cl_notification.lua
net.Receive("SV_Notification", function()
	notification.AddLegacy(net.ReadString(), net.ReadInt(4), net.ReadInt(4))
end)
