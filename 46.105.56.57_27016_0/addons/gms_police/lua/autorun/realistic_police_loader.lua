-- oink.industries
-- lua source: addons/gms_police/lua/autorun/realistic_police_loader.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if SERVER then 
    include("realistic_police/server/sv_rpt_function.lua")
    include("realistic_police/server/sv_rpt_hook.lua")
    include("realistic_police/server/sv_rpt_net.lua")
    include("realistic_police/server/sv_rpt_tool.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

    AddCSLuaFile("realistic_police/client/cl_rpt_main.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fonts.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

    AddCSLuaFile("realistic_police/client/cl_rpt_criminal.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_listreport.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_report.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_firefox.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_camera.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_license.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_cmd.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fining.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_handcuff.lua")

    AddCSLuaFile("realistic_police/client/cl_rpt_notify.lua")
    
    AddCSLuaFile("realistic_police/languages/sh_language_en.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_tr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_cn.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_fr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ptbr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ru.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_es.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_de.lua")
    AddCSLuaFile("realistic_police/shared/sh_functions.lua")
    AddCSLuaFile("realistic_police/sh_rpt_materials.lua")
    AddCSLuaFile("realistic_police/sh_rpt_advanced.lua")
    AddCSLuaFile("realistic_police/sh_rpt_config.lua")
else 
    include("realistic_police/client/cl_rpt_criminal.lua")
    include("realistic_police/client/cl_rpt_listreport.lua")
    include("realistic_police/client/cl_rpt_report.lua")
    include("realistic_police/client/cl_rpt_firefox.lua")
    include("realistic_police/client/cl_rpt_camera.lua")
    include("realistic_police/client/cl_rpt_license.lua")
    include("realistic_police/client/cl_rpt_cmd.lua")
    include("realistic_police/client/cl_rpt_fining.lua")
    include("realistic_police/client/cl_rpt_handcuff.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
    
    include("realistic_police/client/cl_rpt_notify.lua")

    include("realistic_police/client/cl_rpt_main.lua")
    include("realistic_police/client/cl_rpt_fonts.lua")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

include("realistic_police/languages/sh_language_en.lua")
include("realistic_police/languages/sh_language_tr.lua")
include("realistic_police/languages/sh_language_cn.lua")
include("realistic_police/languages/sh_language_fr.lua")
include("realistic_police/languages/sh_language_ru.lua")
include("realistic_police/languages/sh_language_es.lua")
include("realistic_police/languages/sh_language_ptbr.lua")
include("realistic_police/languages/sh_language_de.lua")
include("realistic_police/shared/sh_functions.lua")
include("realistic_police/sh_rpt_materials.lua")
include("realistic_police/sh_rpt_advanced.lua")
include("realistic_police/sh_rpt_config.lua")

