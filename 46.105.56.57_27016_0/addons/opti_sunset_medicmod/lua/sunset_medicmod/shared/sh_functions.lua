-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/shared/sh_functions.lua
-- Get the nums of EMS available
function SMedicMod:GetEMSNum()

    local iCount = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SMedicMod.Config.MedicTeams[team.GetName(p:Team())] then
            iCount = iCount + 1
        end

    end

    return iCount

end

-- Find the nearest NPC Medic
function SMedicMod:FindNearestNPCMedic(pPlayer)

    local iDistance = SMedicMod.Config.NPCDistanceHeal
    local eFindedNPC = nil

    for i, eEntity in ipairs(ents.FindByClass("smedicmod_healnpc")) do

        if not IsValid(eEntity) then continue end
        local iDist = pPlayer:GetPos():DistToSqr(eEntity:GetPos())

        if iDist < iDistance then
            iDistance = iDist
            eFindedNPC = eEntity
        end

    end

    return eFindedNPC

end
