-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/mkcocaine/client/cl_network.lua
-- When a player do a action with a menu and receive a response
net.Receive("MKCocaine:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkcocaine_panel" then return end

        ePanel.iMenuId = 1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkcocaine_panel" then return end

        MKCocaine:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKCocaine:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)
