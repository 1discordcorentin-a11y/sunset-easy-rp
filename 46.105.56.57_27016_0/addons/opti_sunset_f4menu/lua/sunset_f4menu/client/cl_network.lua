-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/cl_network.lua
-- When a player want to open/close the F4 menu
net.Receive("SF4:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        SF4:OpenMainMenu()
    elseif iAction == 2 then
        SF4:CloseMainMenu()
    end

end)

