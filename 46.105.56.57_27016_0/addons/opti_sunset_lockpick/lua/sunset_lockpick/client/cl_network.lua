-- oink.industries
-- lua source: addons/opti_sunset_lockpick/lua/sunset_lockpick/client/cl_network.lua
-- When a player want to lockpick a door
net.Receive("SLP:ActionsLockpick", function()

    local iAction = net.ReadUInt(8)
    local eEntity = net.ReadEntity()

    if iAction == 1 then -- Open the menu
        SLP:OpenLockpickMenu(eEntity)
    end

end)
