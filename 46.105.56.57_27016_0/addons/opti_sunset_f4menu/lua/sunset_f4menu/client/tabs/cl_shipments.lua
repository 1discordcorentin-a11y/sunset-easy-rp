-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_shipments.lua
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'achat est géré par le bridge gmod.BuyShipment dans cl_interfaces.lua
-- L'onglet n'est envoyé au JS que si le métier est dans SF4.Config.JobsSeeWeapons
function TAB:BuildData()

    local iLocalTeam = LocalPlayer():Team()
    local tCats, tIndex = {}, {}

    -- Une seule passe avec filtre "allowed" appliqué directement
    for _, t in ipairs(CustomShipments or {}) do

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
            buy = t.name,
            amount = tonumber(t.amount) or nil
        }

    end

    return { cats = tCats }

end

SF4Tabs(5, "shipments", SF4.Config.TabsConfig[4].sName, SF4.Config.TabsConfig[4].sImgurOff, SF4.Config.TabsConfig[4].sImgurOn, function() return TAB:BuildData() end)

