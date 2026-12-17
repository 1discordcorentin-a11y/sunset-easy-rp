-- oink.industries
-- lua source: addons/opti_sunset_lockpick/lua/sunset_lockpick/client/cl_hooks.lua
-- Check if the player press his mouse when his lockpicking
hook.Add("VGUIMousePressed", "SLP:VGUIMousePressed", function(vPanel, iMouse)

    if not IsValid(SLP.vLockpickMenu) then return end
    local vFrame = SLP.vLockpickMenu

    if iMouse == MOUSE_LEFT then
        vFrame:CheckPosition()
    elseif iMouse == MOUSE_RIGHT then
        vFrame:Fail()
    end

end)
