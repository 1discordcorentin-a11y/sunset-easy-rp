-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKBSeller:OnScreenSizeChanged", function()

    MKBSeller.ScrW = ScrW()
    MKBSeller.ScrH = ScrH()

    MKBSeller.tRegistedFonts = {}

end)
