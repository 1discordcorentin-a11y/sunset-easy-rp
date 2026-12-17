-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/client/cl_network.lua
-- When a player fishing a new fish in his inventory
net.Receive("MKFishs:ActionsPlayer", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local iCount = net.ReadUInt(16)
        local tFishInventory = {}
        local tTypes = MKFishs.Config.FishsTypes

        -- Rebuild per-type counts/totals once, here, instead of every HUD frame.
        local tCounts = {}

        for i = 1, iCount do

            local tFish = tTypes[net.ReadUInt(8)]
            if tFish then

                tFishInventory[#tFishInventory + 1] = tFish

                local c = tCounts[tFish.sFishName]
                if c then
                    c.count = c.count + 1
                    c.total = c.total + tFish.iFishPrice
                else
                    tCounts[tFish.sFishName] = { count = 1, total = tFish.iFishPrice }
                end

            end

        end

        MKFishs.tPlayerInventory = tFishInventory
        MKFishs.tInventoryCounts = tCounts

    elseif iAction == 2 then

        local tFishingZones = net.ReadTable()
        if not tFishingZones then return end

        MKFishs.tFishingZones = tFishingZones

    elseif iAction == 3 then

        MKFishs:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)

-- When a administrator use the tool config
net.Receive("MKFishs:ActionsTool", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        MKFishs.tToolConfig.bShouldDrawBox = false
        MKFishs.tToolConfig.vecStartPos = nil
        MKFishs.tToolConfig.vecEndPos = nil

        local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
        local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})
    
        local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "mkfishs_config")       

        if bIsUsingTool then
            tSelectedTool.iToolState = 1
        end

    end

end)
