-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_commands.lua
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'exécution passe par le bridge gmod.RunCommand dans cl_interfaces.lua
function TAB:BuildData()

    local tList = {}
    for _, t in ipairs(SF4.Config.Shortcuts or {}) do

        local tFields = {}
        for _, f in ipairs(t.tFields or {}) do
            tFields[#tFields + 1] = {
                label = f.sLabel or "",
                placeholder = f.sPlaceholder or "",
                area = f.bArea and true or false,
                optional = f.bOptional and true or false
            }
        end

        tList[#tList + 1] = {
            name = t.sName or t.sCmd or "",
            desc = t.sDesc or "",
            icon = t.sIcon,
            cmd = t.sCmd or "",
            console = t.bConsole and true or false,
            fields = tFields
        }

    end

    return { shortcuts = tList }

end

SF4Tabs(2, "commands", SF4.Config.TabsConfig[5].sName, SF4.Config.TabsConfig[5].sImgurOff, SF4.Config.TabsConfig[5].sImgurOn, function() return TAB:BuildData() end)

