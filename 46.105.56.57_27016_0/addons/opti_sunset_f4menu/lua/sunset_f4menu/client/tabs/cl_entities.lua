-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_entities.lua
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'achat est géré par le bridge gmod.BuyEntity dans cl_interfaces.lua
function TAB:BuildData()

    local iLocalTeam = LocalPlayer():Team()
    local tCats, tIndex = {}, {}

    -- Une seule passe avec filtre "allowed" appliqué directement
    for _, t in ipairs(DarkRPEntities or {}) do

        if istable(t.allowed) and not table.HasValue(t.allowed, iLocalTeam) then continue end

        local tCat = tIndex[t.category]
        if not tCat then
            tCat = { name = t.category, items = {} }
            tIndex[t.category] = tCat
            tCats[#tCats + 1] = tCat
        end

        tCat.items[#tCat.items + 1] = {
            name = t.name,
            price = Sunset:FormatMoney(t.price or 0),
            buy = t.cmd
        }

    end

    return { cats = tCats }

end

SF4Tabs(4, "entities", SF4.Config.TabsConfig[3].sName, SF4.Config.TabsConfig[3].sImgurOff, SF4.Config.TabsConfig[3].sImgurOn, function() return TAB:BuildData() end)

