-- oink.industries
-- lua source: addons/gms_zero_meth/lua/zmlab2/storage/cl_storage_vgui.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
net.Receive("zmlab2_Storage_OpenInterface", function(len)
    zclib.Debug_Net("zmlab2_Storage_OpenInterface",len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    LocalPlayer().zmlab2_Storage = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    zmlab2.Interface.Create(600,365,zmlab2.language["Storage"],function(pnl)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        zmlab2.Interface.AddModelList(pnl,zmlab2.config.Storage.Shop,function(id)
            // IsLocked
            return zmlab2.Storage.BuyCheck(LocalPlayer(),id) == false
        end,
        function(id)
            // IsSelected
            return false
        end,
        function(id)
            // OnClick
            if LocalPlayer().zmlab2_Storage:GetNextPurchase() > CurTime() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            net.Start("zmlab2_Storage_Buy")
            net.WriteEntity(LocalPlayer().zmlab2_Storage)
            net.WriteUInt(id,16)
            net.SendToServer()
        end,
        function(raw_data)
            return {model = raw_data.model,render = {FOV = 35},color = raw_data.color,bodygroup = {[0] = 5}} , raw_data.name , zclib.Money.Display(raw_data.price)
        end)
    end)
end)

