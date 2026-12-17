-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/gamemodes/logs_integration_name/sh_darkrp.lua
hook.Add("DarkRPFinishedLoading", "AShop_Name_DRP", function()
    hook.Add("onPlayerChangedName", "AShop_Name_DRP", function(ply, oldName, newName)
        ashop.Logs.RefreshName(ply, newName)
    end)

    hook.Remove("DarkRPFinishedLoading", "AShop_Name_DRP")
    hook.Remove("player_changename", "ashop_Name")
end)
