-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/sunset_npcrobbery/shared/sh_functions.lua
-- Get all players in the police jobs
function SNR:GetPlayersPolice()

    local tPlayers = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end

        if SNR.Config.PoliceTeams[team.GetName(p:Team())] then
            tPlayers[#tPlayers + 1] = p
        end

    end

    return tPlayers

end

-- Find a NPC by ID
function SNR:FindNPCByID(iId)

    for i, e in pairs(ents.FindByClass("snr_npc")) do
        
        if not IsValid(e) then continue end

        if e:GetNWInt('SNR:NPCId') == iId then
            return e
        end

    end

end

local tMeters = {
    [6] = function(iDistance)
        return string.sub(iDistance, 0, 1).."m"
    end,
    [7] = function(iDistance)
        return string.sub(iDistance, 0, 2).."m"
    end,
    [8] = function(iDistance)
        return string.sub(iDistance, 0, 3).."m"
    end,
    [9] = function(iDistance)
        local sDistance = iDistance
        return string.sub(iDistance, 0, 1).."."..string.sub(sDistance, 2, 3).."km"
    end,
    [10] = function(iDistance)
        return string.sub(iDistance, 0, 2).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [11] = function(iDistance)
        return string.sub(iDistance, 0, 3).."."..string.sub(iDistance, 3, 4).."km"
    end
}

-- Convert meters to km
function SNR:ConvertMeters(iDistance)

    if not isnumber(iDistance) then return end

    iDistance = math.floor(iDistance)
    local sDistance = tostring(iDistance)

    if not tMeters[string.len(sDistance)] then return "0m" end
    if not isfunction(tMeters[string.len(sDistance)]) then return "0m" end
    
    return tMeters[string.len(sDistance)](iDistance)

end

-- Get distance between two vectors
function SNR:GetDistance(vecPos1, vecPos2)

    if not isvector(vecPos1) or not isvector(vecPos2) then return end
    return vecPos1:DistToSqr(vecPos2)
        
end

function ents.FindPlayersInBox( vCorner1, vCorner2 )

	local tEntities = ents.FindInBox( vCorner1, vCorner2 )
	local tPlayers = {}
	
	for i = 1, #tEntities do

		if ( tEntities[ i ]:IsPlayer() ) then
			tPlayers[ tEntities[ i ] ] = true
		end
        
	end
	
	return tPlayers

end

-- Get the persons in the zone
function SNR:GetPlayersInZone(tZone)

    if not istable(tZone) then return end

    local iInZone = 0
    for i, t in pairs(tZone) do

        if not IsValid(t.pPlayer) then continue end
        if not t.pPlayer:Alive() then continue end
 
        if t.bActive then
            iInZone = iInZone + 1
        end

    end

    return iInZone

end

-- Get the top number of the table zone
function SNR:GetIndexByPlayer(tZone, pPlayer)

    if not istable(tZone) then return nil end
    if not IsValid(pPlayer) then return nil end

    for i, t in ipairs(tZone) do

        if pPlayer == t.pPlayer then
            return i or nil
        end
    
    end

end

-- Add a new person in the zone
function SNR:AddPersonInZone(tZone)

    if not istable(tZone) then return end

    for p, i in pairs(tZone) do

        if IsValid(p) and p:Alive() then
            return p
        end

    end

end

-- Get all the active robberys
function SNR:GetActiveRobberys(tRobberys)

    if not istable(tRobberys) then return end

    local iActive = 0
    for sName, t in pairs(tRobberys) do

        if t.bBoolean then
            iActive = iActive + 1
        end

    end

    return iActive

end

-- Remove the NPC invalid from the police table
function SNR:RemoveInValidNPCTable()

    if not SNR.tRobberys then return end

    for i, t in ipairs(SNR.tRobberys) do
        
        if not t.bBool then
            table.remove(SNR.tRobberys, i)
        end

    end

end

-- Get active persons in the zone
function SNR:GetActivePersons(tZone)

    if not istable(tZone) then return end

    local tActive = {}

    for i, t in ipairs(tZone) do

        if not IsValid(t.pPlayer) then continue end
        if not t.pPlayer:Alive() then continue end

        if t.bActive then
            tActive[#tActive + 1] = t.pPlayer
        end

    end

    return tActive
    
end

-- Check if the class is in the config
function SNR:CheckClass(sClass)

    if not isstring(sClass) then return false end

    for s, b in pairs(SNR.Config.ClassWeapon) do

        if sClass:find(s) then
            return true
        end
    
    end

end

-- Get all the players weapons line on a NPC
function SNR:GetPlayersAimingNPC(tZone, eNPC)

    if not istable(tZone) then return end
    if not IsValid(eNPC) then return end

    local tActive = SNR:GetActivePersons(tZone)
    local iAiming = 0

    for i, p in ipairs(tActive) do

        if not IsValid(p) then continue end
        if SNR.Config.PoliceTeams[team.GetName(p:Team())] then continue end

        local tTrace = p:GetEyeTrace()

        if IsValid(tTrace.Entity) and tTrace.Entity == eNPC then

            if IsValid(p:GetActiveWeapon()) then
                
                local sClass = p:GetActiveWeapon():GetClass()

                if SNR:CheckClass(sClass) then
                    iAiming = iAiming + 1
                end

            end

        end
            
    end

    return iAiming

end
