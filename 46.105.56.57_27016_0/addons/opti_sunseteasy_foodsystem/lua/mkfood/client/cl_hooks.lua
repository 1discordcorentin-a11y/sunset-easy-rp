-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/mkfood/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKFood:OnScreenSizeChanged", function()

    MKFood.ScrW = ScrW()
    MKFood.ScrH = ScrH()

    MKFood.tRegistedFonts = {}

end)
