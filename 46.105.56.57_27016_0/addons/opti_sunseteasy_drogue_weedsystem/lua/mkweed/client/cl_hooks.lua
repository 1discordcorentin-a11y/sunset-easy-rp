-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/mkweed/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKWeed:OnScreenSizeChanged", function()

    MKWeed.ScrW = ScrW()
    MKWeed.ScrH = ScrH()

    MKWeed.tRegistedFonts = {}

end)
