-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/mkmeth/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKMeth:OnScreenSizeChanged", function()

    MKMeth.ScrW = ScrW()
    MKMeth.ScrH = ScrH()

    MKMeth.tRegistedFonts = {}

end)
