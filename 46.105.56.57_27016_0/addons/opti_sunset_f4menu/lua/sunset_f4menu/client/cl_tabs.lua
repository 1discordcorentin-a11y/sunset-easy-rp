-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/cl_tabs.lua
SF4Tabs = SF4Tabs or {}
SF4Tabs.__index = SF4Tabs
SF4Tabs.tRegisteredTabs = SF4Tabs.tRegisteredTabs or {}

-- Register a new tab in the F4
-- UI DHTML: chaque onglet fournit ses données (fcBuildData) + ses icônes imgur
-- (off = repos, on = survol/actif), le rendu est fait côté JS dans cl_interfaces.lua
function SF4Tabs:Register(iOrder, sTabId, sTabName, sTabIconOff, sTabIconOn, fcBuildData)

    if not isnumber(iOrder) then
        return false, error("iOrder is not a number")
    end

    if not isstring(sTabId) then
        return false, error("sTabId is not a string")
    end

    if not isstring(sTabName) then
        return false, error("sTabName is not a string")
    end

    if not isfunction(fcBuildData) then
        return false, error("fcBuildData is not a function")
    end

    local tInstance = {
        iOrder = iOrder,
        sTabId = sTabId,
        sTabName = sTabName,
        sTabIconOff = (isstring(sTabIconOff) and sTabIconOff or nil),
        sTabIconOn = (isstring(sTabIconOn) and sTabIconOn or nil),
        fcBuildData = fcBuildData,
    }

    for i, t in ipairs(self.tRegisteredTabs) do

        if t.sTabId == sTabId then
            self.tRegisteredTabs[i] = tInstance
            return tInstance
        end

    end

    table.insert(self.tRegisteredTabs, tInstance)
    return tInstance

end

setmetatable(SF4Tabs, {__call = SF4Tabs.Register})

