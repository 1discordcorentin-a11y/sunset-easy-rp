-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKPoliceS:OnScreenSizeChanged", function()

    MKPoliceS.ScrW = ScrW()
    MKPoliceS.ScrH = ScrH()

    MKPoliceS.tRegistedFonts = {}
    MKPoliceS.tFontCache = {}
    MKPoliceS.tWrapCache = {}

end)
