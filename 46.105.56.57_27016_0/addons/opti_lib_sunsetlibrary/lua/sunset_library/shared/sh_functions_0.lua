-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/shared/sh_functions.lua
-- Get a const from the table Sunset.Constants
function Sunset:GetConst(sCategoryName, sValueName)
    return (Sunset.Constants[sCategoryName] or {})[sValueName]
end

-- Get a Material from the table Sunset.Constants
function Sunset:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return self.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table Sunset.Constants
function Sunset:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return self.Constants["cColors"][sColorName]

end

local tMeters = {
    
    [5] = function(iDistance)
        return "0."..string.sub(iDistance, 0, 1).."m"
    end,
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
        return string.sub(iDistance, 0, 1).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [10] = function(iDistance)
        return string.sub(iDistance, 0, 2).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [11] = function(iDistance)
        return string.sub(iDistance, 0, 3).."."..string.sub(iDistance, 3, 4).."km"
    end,
    [12] = function(iDistance)
        return string.sub(iDistance, 0, 4).."."..string.sub(iDistance, 3, 4).."km"
    end
    
}

-- Convert meters to km
function Sunset:ConvertMeters(iDistance)

    if not isnumber(iDistance) then return end

    iDistance = math.floor(iDistance)
    local sDistance = tostring(iDistance)

    if not tMeters[string.len(sDistance)] then return "0m" end
    if not isfunction(tMeters[string.len(sDistance)]) then return "0m" end
    
    return tMeters[string.len(sDistance)](iDistance)

end

-- Write and send an image to a net
function Sunset:SendNetImage(sNetName, sTotalData, pTarget)

    if not isstring(sNetName) then error("sNetName must be a string") return end
    if not isstring(sTotalData) then error("sTotalData must be a string") return end

    if self.bSendingImage then return end
    self.bSendingImage = true

    -- Divide in 32kb packets
    local tDivideData = {}
    local i = 1
    while i <= #sTotalData do
        tDivideData[#tDivideData + 1] = string.sub(sTotalData, i, i + 32000 - 1)
        i = i + 32000
    end

    for iIndex, sData in ipairs(tDivideData) do

        timer.Simple(iIndex, function()

            net.Start(sNetName)
                net.WriteUInt(iIndex, 4)
                net.WriteUInt(#tDivideData, 4)
                net.WriteUInt(#sData, 32)
                net.WriteData(sData)

            if SERVER then
                net.WriteEntity(pTarget)
                net.Send(pTarget)
            else
                net.WriteEntity(pTarget)
                net.SendToServer()
            end

            if iIndex == #tDivideData then
                self.bSendingImage = nil
            end

        end)

    end

end

-- Read an image from a net
function Sunset:ReadNetImage(sFilename, fcCallback)

    if not isstring(sFilename) then error("sFilename must be a string") return end
    if not isfunction(fcCallback) then error("fcCallback must be a string") return end

    local iIndex = net.ReadUInt(4)
    local iTotal = net.ReadUInt(4)
    local iSize = net.ReadUInt(32)

    -- Chunks are at most 32000 bytes (see SendNetImage); reject anything larger to avoid abuse
    if iSize > 65536 then return end

    local sData = net.ReadData(iSize)
    local pTarget = net.ReadEntity()

    if iIndex == 1 and file.Exists(sFilename, "DATA") then
        file.Delete(sFilename)
    end

    file.Append(sFilename, sData)
    print(("[Sunset] Receiving image (%i%%)"):format(math.Round(iIndex / iTotal * 100)))

    if isfunction(fcCallback) and iIndex == iTotal then
        fcCallback(sFilename, file.Read(sFilename, "DATA"), pTarget)
    end

    return iTotal, iIndex

end

-- Get the rest days before the next reset
function Sunset:GetRestDays(iDate, sDate)

    local sMonth = os.date("%m", iDate)
    local sYear = os.date("%Y", iDate)

    local iDaysMonth = os.time{year=sYear, month=sMonth+1, day=sDate}
    local iActualDay = os.time()
    local iDiff = os.difftime(iDaysMonth, iActualDay)

    if iDiff < 0 then
        iDiff = 0
    end

    local iRest = math.floor(iDiff / (24 * 60 * 60))
    return iRest

end

-- Convert seconds in to time string
function Sunset:SecondsToTime(iSeconds)

    if not isnumber(iSeconds) then return end

    local iDays = math.floor(iSeconds / 86400)
    local iHours = math.floor(iSeconds / 3600)
    local iMinutes = math.floor((iSeconds % 3600) / 60)
    local iRemainSeconds = iSeconds % 60

    if iHours > 0 then
        return string.format("%02d:%02d:%02d", iHours, iMinutes, iRemainSeconds)
    end

    if iDays > 0 then
        return string.format("%02d:%02d:%02d:%02d", iDays, iHours, iMinutes, iRemainSeconds)
    end

    return string.format("%02d:%02d", iMinutes, iRemainSeconds)

end

-- Check if the ENT is a door or not
function Sunset:IsEntDoor(eEnt)

    if not IsValid(eEnt) then return end
    return Sunset:GetConst("tDoorsClasses", eEnt:GetClass())

end

-- Set the first letter of a string to uppercase
function Sunset:FirstToUpper(sString)

    if not isstring(sString) then return end
    return sString:sub(1,1):upper()..sString:sub(2)

end

-- Send a table to the client
function Sunset:SendTableCompressed(tTable)

    if not istable(tTable) then return end

    local sTable = util.Compress(util.TableToJSON(tTable))
    net.WriteUInt(#sTable, 32)
    net.WriteData(sTable, #sTable)

end

-- Receive a table from a net
function Sunset:ReceiveTableCompressed()

    local iSize = net.ReadUInt(32)
    local sData = net.ReadData(iSize)

    -- Cap the decompressed size to prevent a decompression-bomb DoS from a malicious sender
    local sJSON = util.Decompress(sData, 64 * 1024 * 1024)
    if not isstring(sJSON) then return end

    return util.JSONToTable(sJSON)

end

function Sunset:FormatMoney(iMoney)

    assert(isnumber(iMoney), "iMoney must be a number")

    local sMoney = tostring(math.Round(iMoney))
    local sFinal = ""

    for i = 1, #sMoney do

        local iPos = #sMoney - i + 1
        local iChar = tonumber(sMoney[iPos])

        if iChar then
            sFinal = iChar..sFinal
        end

        if i % 3 == 0 and i ~= #sMoney then
            sFinal = ","..sFinal
        end

    end

    return sFinal.."€"

end

function Sunset:FormatCoins(iCoins)

    assert(isnumber(iCoins), "iCoins must be a number")

    local sMoney = tostring(math.Round(iCoins))
    local sFinal = ""

    for i = 1, #sMoney do

        local iPos = #sMoney - i + 1
        local iChar = tonumber(sMoney[iPos])

        if iChar then
            sFinal = iChar..sFinal
        end

        if i % 3 == 0 and i ~= #sMoney then
            sFinal = ","..sFinal
        end

    end

    return sFinal

end

local tJobNameCache
local iJobCacheCount
function Sunset:FindJobByName(sJobName)

    if not isstring(sJobName) then return end
    if not istable(RPExtraTeams) then return false end

    -- (Re)build the name -> {index, team} map lazily; rebuild only if the job count changed
    if not tJobNameCache or iJobCacheCount ~= #RPExtraTeams then
        tJobNameCache = {}
        iJobCacheCount = #RPExtraTeams
        for i, t in ipairs(RPExtraTeams) do
            tJobNameCache[t.name] = tJobNameCache[t.name] or { i, t } -- keep the first match, like the original loop
        end
    end

    local tEntry = tJobNameCache[sJobName]
    if tEntry then return tEntry[1], tEntry[2] end

    return false

end

local PLAYER = FindMetaTable("Player")

PLAYER.fcOldNick = PLAYER.fcOldNick or PLAYER.Nick
function PLAYER:Nick()
	return (DarkRP and self:getDarkRPVar("rpname") or self.fcOldNick(self))
end

PLAYER.fcOldName = PLAYER.fcOldName or PLAYER.Name
function PLAYER:Name()
	return (DarkRP and self:getDarkRPVar("rpname") or self.fcOldName(self))
end
