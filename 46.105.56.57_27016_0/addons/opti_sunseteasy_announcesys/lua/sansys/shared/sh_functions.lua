-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/sansys/shared/sh_functions.lua
-- Get a const from the table SAnSys.Constants
function SAnSys:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not SAnSys.Constants[sCategoryName] then
        return false, error("SAnSys.Constants[sCategory] is not a valid category")
    end

    return SAnSys.Constants[sCategoryName][sValueName]

end

-- Get a Material from the table SAnSys.Constants
function SAnSys:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return SAnSys.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table SAnSys.Constants
function SAnSys:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return SAnSys.Constants["cColors"][sColorName]

end

-- Return the correct current hour of the date
function SAnSys:GetCorrectHour()

    local iOsTime = os.time()
    local sHourReturn = os.date("%H", iOsTime)

    return (tonumber(sHourReturn) + SAnSys.Config.AddedHoursReturn)

end

-- Check if the text is the same hours (and minutes) has the text
function SAnSys:CheckTimeText(sTimeText)

    sTimeText = sTimeText:Trim():lower()

    local iOsTime, bIsEqual = os.time(), false
    local sCurrentHour, sCurrentMins = SAnSys:GetCorrectHour(), os.date("%M", iOsTime)

    if sTimeText:find("h") then
        
        local tReturnArgs = string.Explode("h", sTimeText)

        if (tonumber(tReturnArgs[1]) == sCurrentHour) and (tonumber(tReturnArgs[2]) == tonumber(sCurrentMins)) then
            bIsEqual = true
        end

    end

    return bIsEqual

end
