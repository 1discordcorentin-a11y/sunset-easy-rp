-- oink.industries
-- lua source: addons/gms_zero_meth/lua/bricks_server/itemtypes/zmlab2_item_meth.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType( "zmlab2_item_meth" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

ITEM.GetItemData = function(ent)
    if (not IsValid(ent)) then return end
    local itemData = {"zmlab2_item_meth", "models/zerochain/props_methlab/zmlab2_bag.mdl", ent:GetMethType(),ent:GetMethQuality(),ent:GetMethAmount()}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    return itemData, 1
end


ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
    local ent = ents.Create("zmlab2_item_meth")
    if not IsValid(ent) then return end
    ent:SetPos(pos)
    ent:Spawn()
    ent:Activate()
    ent:SetMethType(itemData[3])
    ent:SetMethQuality(itemData[4])
    ent:SetMethAmount(itemData[5])
    zclib.Player.SetOwner(ent, ply)
end

ITEM.CanUse = function( ply, itemData )
    return true
end

ITEM.OnUse = function( ply, itemData )
    if SERVER then
        zmlab2.Meth.Consum(itemData[3],itemData[4],ply,function()

            local meth_dur = math.Round(itemData[5] / zmlab2.config.Meth.Amount) * zmlab2.config.Meth.Duration

            // Start or increase the meth duration
            if ply.zmlab2_MethStart == nil then
                ply.zmlab2_MethDuration = math.min(meth_dur,zmlab2.config.Meth.MaxDuration) -- SUNSET : plafond aussi a la 1re prise
            else
                // Here we clamp to make sure the effect cant be longer then zmlab2.config.Meth.MaxDuration seconds
                ply.zmlab2_MethDuration = math.Clamp(ply.zmlab2_MethDuration + meth_dur,0,zmlab2.config.Meth.MaxDuration)
            end
            return true
        end)
    end
end

ITEM.GetInfo = function( itemData )
    local itemDescription = ""
    local itemtitle = ""

    local MethType = itemData[3]
    local MethQuality = itemData[4]
    if zmlab2.config.MethTypes[MethType] and zmlab2.config.MethTypes[MethType].desc then
        itemDescription = zmlab2.config.MethTypes[MethType].desc
    end

    if zmlab2.config.MethTypes[MethType] and zmlab2.config.MethTypes[MethType].name then
        itemtitle = zmlab2.config.MethTypes[MethType].name .. " " .. (MethQuality or 0) .. "%" .. " " .. itemData[5] .. zmlab2.config.UoM
    end

    return { itemtitle, itemDescription, "" }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

ITEM.ModelDisplay = function( Panel, itemtable )
    if ( not Panel.Entity or not IsValid( Panel.Entity ) ) then return end

    local mn, mx = Panel.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    Panel:SetFOV( 50 )
    Panel:SetCamPos( Vector( size, size, size * 0.4 ) )
    Panel:SetLookAt( (mn + mx) * 0.5 )
    Panel.Entity:SetAngles(Angle(0,100,-90))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    if itemtable[5] and itemtable[5] > 0 then
        local MethMat = zmlab2.Meth.GetMaterial(itemtable[3], itemtable[4])
        if MethMat then
            Panel.Entity:SetSubMaterial(0, "!" .. MethMat)
        end
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

ITEM.CanCombine = function(itemData1, itemData2)
    //if itemData1[3] == itemData2[3]
    return false
end

ITEM:Register()

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
    BRICKS_SERVER.CONFIG.INVENTORY.Whitelist["zmlab2_item_meth"] = {false,true}
end

