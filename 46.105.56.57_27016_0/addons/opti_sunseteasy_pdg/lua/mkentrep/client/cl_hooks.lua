-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKEntreP:OnScreenSizeChanged", function()

    MKEntreP.ScrW = ScrW()
    MKEntreP.ScrH = ScrH()

    MKEntreP.tRegistedFonts = {}
    MKEntreP.tFont3D2DKeys = {}
    MKEntreP.tWrapCache = {}

end)
