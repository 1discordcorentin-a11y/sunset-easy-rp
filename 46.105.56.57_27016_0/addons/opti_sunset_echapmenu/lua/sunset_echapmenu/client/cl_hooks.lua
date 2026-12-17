-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/client/cl_hooks.lua
-- Detect when the player want to open the menu
hook.Add("OnPauseMenuShow", "SEchap:OnPauseMenuShow", function()
    SEchap:Activate()
    return false
end)
