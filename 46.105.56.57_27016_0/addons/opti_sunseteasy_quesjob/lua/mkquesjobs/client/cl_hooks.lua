-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKQuesJobs:OnScreenSizeChanged", function()

    MKQuesJobs.ScrW = ScrW()
    MKQuesJobs.ScrH = ScrH()

    MKQuesJobs.tRegistedFonts = {}

end)
