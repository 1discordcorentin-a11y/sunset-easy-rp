-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/client/cl_network.lua
-- When a EMS need to open a stage
net.Receive("SMedicMod:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        local eDeadRagdoll = net.ReadEntity()

        if eDeadRagdoll:IsPlayer() then eDeadRagdoll = eDeadRagdoll:GetCurrentRagdoll() end
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageOne(eDeadRagdoll)

    elseif iAction == 2 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end
        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:Remove() end

        local eDeadRagdoll = net.ReadEntity()
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageTwo(eDeadRagdoll)

    elseif iAction == 3 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end
        
        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:Remove() end
        if IsValid(SMedicMod.vStageTwo) then SMedicMod.vStageTwo:Remove() end

        local eDeadRagdoll = net.ReadEntity()
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageThree(eDeadRagdoll)

    elseif iAction == 4 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:CustomRemove() end
        if IsValid(SMedicMod.vStageTwo) then SMedicMod.vStageTwo:CustomRemove() end
        if IsValid(SMedicMod.vStageThree) then SMedicMod.vStageThree:CustomRemove() end

    elseif iAction == 5 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        local pVictim = net.ReadEntity()
        if not IsValid(pVictim) then return end

        SMedicMod:OpenWaitMenu(pVictim)

    elseif iAction == 6 then

        local pMedic = net.ReadEntity()
        if not IsValid(pMedic) then return end

        SMedicMod:OpenAskMenu(pMedic)

    elseif iAction == 7 then

        if IsValid(SMedicMod.vAskMenu) then SMedicMod.vAskMenu:Remove() end
        if IsValid(SMedicMod.vWaitMenu) then SMedicMod.vWaitMenu:Remove() end

    end

end)

-- When a player press E on the NPC
net.Receive("SMedicMod:ActionsNPC", function()

    local iAction = net.ReadUInt(8)
    if iAction == 2 then
        SMedicMod:OpenHealMenu()
    elseif iAction == 3 then
        if IsValid(SMedicMod.vHealMenu) then SMedicMod.vHealMenu:Remove() end
    end

end)

