-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/shared/sh_functions.lua
-- Get the amount of administrators online
function SAdmin:GetAdminsPlayers()

    local iReturn = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] then iReturn = iReturn + 1 end

    end

    return iReturn

end

-- Get the administrators online
function SAdmin:GetAdminsPlayersList()

    local tReturn = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] then table.insert(tReturn, p) end

    end

    return tReturn

end

-- Get the amount of administrators in the adminmod
function SAdmin:GetAdminModPlayers()

    local iReturn = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] and p:IsInAdminMod() then iReturn = iReturn + 1 end

    end

    return iReturn

end

-- Get the administrators in the adminmod
function SAdmin:GetAdminModPlayersList()

    local tReturn = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] and p:IsInAdminMod() then table.insert(tReturn, p) end

    end

    return tReturn

end

-- Get the list of tickets
function SAdmin:GetTicketsList()
    return SAdmin.tTickets or {}
end

-- Get a ticket by its id
function SAdmin:GetTicket(iTicketId)
    return SAdmin.tTickets[iTicketId] or {}
end

-- Get the current amount of tickets available
function SAdmin:GetTicketsCount()
    return #SAdmin.tTickets or 0
end

-- Find the vehicle from a player
function SAdmin:FindValidVehicle(pPlayer)

    assert(IsValid(pPlayer), "pPlayer is not valid !")

    for i, e in ipairs(ents.GetAll()) do
        
        if not IsValid(e) or not e:IsVehicle() then continue end

        if RCD and e.RCDOwner == pPlayer then return e end
        if e:GetOwner() == pPlayer then return e end
        if e:CPPIGetOwner() == pPlayer then return e end
 
    end

    return false

end
