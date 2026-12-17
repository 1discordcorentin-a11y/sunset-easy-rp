-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/client/cl_network.lua
-- When a player open a menu
net.Receive("MKPoliceS:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    local tPlayerData = (net.ReadTable() or {})

    local bNoAnim = (net.ReadBool() or false)
    local iConfigId = (net.ReadUInt(16) or 1)
        
    if iAction == 1 then
        MKPoliceS:OpenWeaponMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 2 then
        MKPoliceS:OpenClothesMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 3 then
        MKPoliceS:OpenEquipsMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 4 then
        MKPoliceS:OpenVehiclesMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 5 then

        if IsValid(MKPoliceS.vVehicleMenu) then
            MKPoliceS.vVehicleMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vWeaponMenu) then
            MKPoliceS.vWeaponMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vClothesMenu) then
            MKPoliceS.vClothesMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vEquipsMenu) then
            MKPoliceS.vEquipsMenu:CustomRemove()
        end

    end

end)
