-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/sunset_f5menu/client/cl_hooks.lua
hook.Add("OnContextMenuOpen", "SF5Menu:OnContextMenuOpen", function()
    --SF5Menu:OpenMainMenu(false)
end)

-- Open/close the F5 menu (detected fully client-side).
-- Doing this client-side instead of routing the keypress through the server
-- avoids running a global PlayerButtonDown hook on the server for every key of
-- every player (huge load at 100 players) and removes the net round-trip that
-- could be spammed by a malicious client.
hook.Add("PlayerButtonDown", "SF5Menu:OpenMenu", function(pPlayer, iButton)

    -- PlayerButtonDown is a predicted hook: it fires several times for a single
    -- physical key press. Without this guard the open/close toggle below runs an
    -- even number of times and cancels out, so the menu flashes open then closes
    -- again and looks like it never opened.
    if not IsFirstTimePredicted() then return end

    if iButton ~= SF5Menu.Config.ButtonMenu then return end
    if pPlayer ~= LocalPlayer() then return end
    if not pPlayer:Alive() then return end
    -- Purge d'Halloween (sunseteasy_purge) : la meme touche ouvre le menu de la purge
    if GetGlobalInt("SPurge:Phase", 0) ~= 0 and SunsetPurge and SunsetPurge.Config and SunsetPurge.Config.ToucheMenu == iButton then return end

    if IsValid(Sunset.vGTAMenu) then
        return Sunset.vGTAMenu:CustomRemove()
    end

    SF5Menu:OpenMainMenu(false)

end)

