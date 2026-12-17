-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/client/cl_network.lua
-- When a giveaway started
net.Receive("SGW:StartGiveaway", function()
    if not IsValid(LocalPlayer()) then return end
    SGW.RegisterHUD()
    SGW:OpenGiveawayMenu()
end)

-- When a giveaway ended
net.Receive("SGW:EndingGiveaway", function()

    if not IsValid(LocalPlayer()) then return end

    if IsValid(SGW.vGW) then
        SGW.vGW:Remove()
    end

    local pWinner = net.ReadEntity()
    if not IsValid(pWinner) then return end

    SGW.RegisterHUD()
    LocalPlayer().eWinner = pWinner

    timer.Simple(SGW.Config.WinnerDisplayTime, function()
        local ply = LocalPlayer()
        if IsValid(ply) then ply.eWinner = nil end
        SGW.UnregisterHUD()
    end)

end)

