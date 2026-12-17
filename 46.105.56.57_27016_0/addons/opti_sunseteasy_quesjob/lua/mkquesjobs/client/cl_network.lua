-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/client/cl_network.lua
-- When a player want to pass a test
net.Receive("MKQuesJobs:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        
        local sTestName = net.ReadString()
        MKQuesJobs:OpenMainMenu(sTestName, 1, false)

    elseif iAction == 2 then

        local sTestName = net.ReadString()
        local iStageQuestion = net.ReadUInt(8) 

        MKQuesJobs:OpenMainMenu(sTestName, (iStageQuestion or 1), true)

    elseif iAction == 3 then
        
        if IsValid(MKQuesJobs.vMainMenu) then
            MKQuesJobs.vMainMenu:CustomRemove()
        end

    end

end)
