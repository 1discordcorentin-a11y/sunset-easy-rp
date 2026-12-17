-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/client/cl_network.lua
-- When a player do a action with a menu and receive a response
net.Receive("MKEntreP:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        ePanel.iMenuId = -1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        MKEntreP:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKEntreP:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 4 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        ePanel.iMenuId = 1

    end

end)
