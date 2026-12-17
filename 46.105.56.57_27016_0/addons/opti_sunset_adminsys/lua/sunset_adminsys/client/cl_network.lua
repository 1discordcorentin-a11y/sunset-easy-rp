-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/client/cl_network.lua
-- F7 (ou mode staff changé) : ouvre le menu staff, ou le ferme s'il est déjà
-- ouvert (cf. SAdmin:OpenAdminMenu)
net.Receive("SAdmin:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local bIsAdmin = net.ReadBool()
        local bNoAnim = (net.ReadBool() or false)

        SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)

    elseif iAction == 2 then
        SAdmin:OpenTicketMenu()
    end

end)

-- Liste des reports (envoyée au staff à chaque report créé, pris ou clôturé)
SAdmin.tTickets = SAdmin.tTickets or {}
net.Receive("SAdmin:SyncInfos", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local tOld = SAdmin.tTickets
        local tTickets = net.ReadTable()
        SAdmin.tTickets = (tTickets or {})
        SAdmin:OnTicketsUpdated(tOld)

    elseif iAction == 2 then
        SAdmin:ShowReportMenu(true, Sunset.vGTAMenu)
    elseif iAction == 3 then
        SAdmin:ShowTicketMenu(true, Sunset.vGTAMenu, net.ReadUInt(16))
    end

end)

