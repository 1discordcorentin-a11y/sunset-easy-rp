-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKGunS:OnScreenSizeChanged", function()

    MKGunS.ScrW = ScrW()
    MKGunS.ScrH = ScrH()

    MKGunS.tRegistedFonts = {}

end)
