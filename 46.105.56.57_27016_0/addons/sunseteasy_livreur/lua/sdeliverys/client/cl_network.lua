-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/client/cl_network.lua
SDeliverys.tLocalData = SDeliverys.tLocalData or {}
SDeliverys.tToolData = SDeliverys.tToolData or {}

-- When a player do a action with the menu
net.Receive("SDeliverys:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        if IsValid(SDeliverys.vToolMenu) then
            SDeliverys.vToolMenu:CustomRemove()
        end

        if IsValid(SDeliverys.vMainMenu) then
            SDeliverys.vMainMenu:CustomRemove()
        end

    elseif iAction == 2 then
        SDeliverys:OpenMainMenu(net.ReadBool() or false)
    elseif iAction == 3 then

        local tPlayerData = net.ReadTable()
        SDeliverys.tLocalData = tPlayerData

    elseif iAction == 4 then

        local tToolConfig = net.ReadTable()
        SDeliverys.tToolData = tToolConfig

    elseif iAction == 5 then

        local sBoostId = net.ReadString()

        if IsValid(SDeliverys.vMainMenu) then
            SDeliverys.vMainMenu:Remove()
        end

        SDeliverys:OpenMainMenu(true)
        SDeliverys:ShowBoostMenu(sBoostId, SDeliverys.vMainMenu)

    end

end)
