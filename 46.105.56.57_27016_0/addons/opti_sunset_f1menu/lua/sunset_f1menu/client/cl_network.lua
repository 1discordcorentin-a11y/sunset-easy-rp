-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/client/cl_network.lua
-- Called when the server want to notify a player
net.Receive("SBuy:SendNotification", function()

    if not IsValid(LocalPlayer()) then return end

    local tNotifyType = {
        ["general"] = 0,
        ["error"] = 1,
        ["undo"] = 2,
        ["hint"] = 3,
        ["cleanup"] = 4
    }

    local sMessage = net.ReadString()
    local iTime = net.ReadUInt(16)
    local sType = net.ReadString()

    notification.AddLegacy(sMessage, tNotifyType[sType], iTime)
    
end)

-- Called when a player want to reset all his notifys
net.Receive("SBuy:ResetNotifys", function()
    if not IsValid(LocalPlayer()) then return end
    SBuy.Notifys = {}
end)

-- Called when the server send the promos of the day
SBuy.tPromosDay = SBuy.tPromosDay or {}
SBuy.tWeaponsInventory = SBuy.tWeaponsInventory or {}
SBuy.tEquipedWeapons = SBuy.tEquipedWeapons or {}

net.Receive("SBuy:StoreActions", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then -- Receive the promo of the day

        local tPromos = net.ReadTable()
        SBuy.tPromosDay = tPromos

        for iTableId, iPackageId in ipairs(tPromos) do
            
            if not SBuy.Config.ListPackages[iPackageId] then continue end
            local tPackage = SBuy.Config.ListPackages[iPackageId]

            tPackage.bDayPromo = true
            tPackage.sType = "promo"
            tPackage.iDiscountPrice = SBuy.Config.PromoPackageOfTheDay

        end

    elseif iAction == 2 then -- Receive the Weapons Inventory and Equiped Weapons

        local tWepInventory = net.ReadTable()
        local tEquiped = net.ReadTable()

        SBuy.tWeaponsInventory = tWepInventory
        SBuy.tEquipedWeapons = tEquiped
        SBuy.bWeaponsReceived = true -- le menu DHTML sait que l'inventaire est arrivé

        -- Le menu boutique DHTML (gms_ashop, skin SunsetShop) se rafraîchit via ce hook
        hook.Run("SBuy_WeaponsInventoryUpdated")

        if table.Count(tWepInventory) == 0 then

            -- Le nouveau menu DHTML affiche son propre état vide dans l'onglet armes
            if SunsetShop and IsValid(SunsetShop.vFrame) then return end

            ashop.ui.popAskbox("Vous n'avez pas d'armes permanentes", "Cliquer en dessous pour en acheter une", function()
                return gui.OpenURL(ashop.Config.StoreLink)
            end, nil, false, "Acheter des suncoins")

            return

        end

        -- if ashop.menu then
        --     ashop.menu:Remove()
        -- end

        -- if not IsValid(SBuy.vMainMenu) then
        --     SBuy:OpenMainMenu()
        -- end
        
        -- SBuy:ShowWeaponMenu()

    end

end)

-- Called when the server need to open the menu to a player
net.Receive("SBuy:OpenMenu", function()

    if not IsValid(LocalPlayer()) then return end

    -- The compressed table is still read to consume the bytes sent by the server
    Sunset:ReceiveTableCompressed()

    local tStoreInv = net.ReadTable()
    SBuy.tStoreInventory = tStoreInv

    local iAction = net.ReadUInt(16)

    if iAction == 1 then -- Open the Main Menu
        SBuy:OpenMainMenu()
    elseif iAction == 4 then -- Open the store package

        SBuy:OpenMainMenu()
        SBuy:ShowStoreMenu()

    elseif iAction == 5 then -- Open the store inventory

        SBuy:OpenMainMenu()
        SBuy:ShowStoreInvMenu()

    end

end)
