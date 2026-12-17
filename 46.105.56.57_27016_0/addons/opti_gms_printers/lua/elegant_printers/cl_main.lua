-- oink.industries
-- lua source: addons/opti_gms_printers/lua/elegant_printers/cl_main.lua
net.Receive("elegant_printers_event_announce", function()
    local mult = net.ReadFloat()
    local duration = net.ReadFloat()

    mult = (mult - 1) * 100
    mult = (mult > 0 and "+" or "") .. mult .. "%"

    chat.AddText(elegant_printers.config.CommunityColor, "[" .. elegant_printers.config.CommunityName .. "] ", color_white, "Money printers will now generate " .. mult .. " money for the next " .. string.NiceTime(duration) .. "!")
end)

elegant_printers.Print("Loaded client")

