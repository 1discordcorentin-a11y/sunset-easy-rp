-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/mkcocaine/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKCocaine:OnScreenSizeChanged", function()

    MKCocaine.ScrW = ScrW()
    MKCocaine.ScrH = ScrH()

    MKCocaine.tRegistedFonts = {}

    -- The wrapped-text result depends on the rendered font size (resolution-dependent)
    MKCocaine.tWrapCache = {}

end)
