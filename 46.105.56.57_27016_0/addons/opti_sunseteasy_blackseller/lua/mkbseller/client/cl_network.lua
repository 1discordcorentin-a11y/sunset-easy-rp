-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/client/cl_network.lua
-- When a player want to open the NPC menu
net.Receive("MKBSeller:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        MKBSeller:OpenMainMenu()
    elseif iAction == 2 then
        if IsValid(MKBSeller.vMainMenu) then MKBSeller.vMainMenu:CustomRemove() end
    end

end)
